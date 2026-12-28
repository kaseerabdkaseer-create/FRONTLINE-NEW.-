#include "FrontlineSurveyorUnit.h"

#include "FrontlineBuilding.h"
#include "FrontlineEconomySubsystem.h"
#include "FrontlineGeneralSubsystem.h"
#include "FrontlinePlayerResearchSubsystem.h"
#include "FrontlineRivalEconomySubsystem.h"
#include "Engine/GameInstance.h"
#include "FrontlineResourceDeposit.h"

#include "Components/StaticMeshComponent.h"
#include "Engine/World.h"
#include "EngineUtils.h"
#include "Engine/GameInstance.h"
#include "UObject/ConstructorHelpers.h"

AFrontlineSurveyorUnit::AFrontlineSurveyorUnit()
{
    SetUnitRole(EFrontlineUnitRole::Surveyor);

    CargoVisual = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("AlloyCargoVisual"));
    CargoVisual->SetupAttachment(GetRootComponent());
    CargoVisual->SetCollisionEnabled(ECollisionEnabled::NoCollision);
    CargoVisual->SetRelativeLocation(FVector(0.0f, 0.0f, 95.0f));
    CargoVisual->SetRelativeScale3D(FVector(0.42f, 0.42f, 0.32f));
    CargoVisual->SetVisibility(false);

    static ConstructorHelpers::FObjectFinder<UStaticMesh> CargoMesh(
        TEXT("/Engine/BasicShapes/Cube.Cube"));

    if (CargoMesh.Succeeded())
    {
        CargoVisual->SetStaticMesh(CargoMesh.Object);
    }
}

bool AFrontlineSurveyorUnit::BeginSupplyRun(AFrontlineResourceDeposit* Deposit)
{
    if (!IsValid(Deposit) || Deposit->IsDepleted())
    {
        return false;
    }

    AFrontlineBuilding* Dropoff = nullptr;
    if (!FindNearestValidDropoff(Dropoff))
    {
        return false;
    }

    AssignedDeposit = Deposit;
    CurrentDropoff = nullptr;
    FractionalGatheredAlloy = 0.0f;
    LogisticsState = EFrontlineLogisticsState::MovingToDeposit;
    MoveToDeposit();
    return true;
}

void AFrontlineSurveyorUnit::CancelSupplyRun()
{
    AssignedDeposit.Reset();
    CurrentDropoff.Reset();
    LogisticsState = EFrontlineLogisticsState::Idle;
    FractionalGatheredAlloy = 0.0f;
    if (CargoAlloy <= 0)
    {
        StopMovement();
        UpdateCargoVisual();
        return;
    }

    // Existing cargo is preserved. The unit must still deliver it before it
    // can be assigned another supply run.
    MoveToDropoff();
}

void AFrontlineSurveyorUnit::Tick(const float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);

    if (DeltaSeconds <= 0.0f)
    {
        return;
    }

    switch (LogisticsState)
    {
    case EFrontlineLogisticsState::MovingToDeposit:
        if (!AssignedDeposit.IsValid() || AssignedDeposit->IsDepleted())
        {
            if (CargoAlloy > 0)
            {
                MoveToDropoff();
            }
            else
            {
                StopMovement();
                LogisticsState = EFrontlineLogisticsState::Idle;
            }
        }
        else if (FVector::Dist2D(GetActorLocation(), AssignedDeposit->GetActorLocation()) <= 2500.0f)
        {
            LogisticsState = EFrontlineLogisticsState::Gathering;
        }
        break;

    case EFrontlineLogisticsState::Gathering:
        TickGathering(DeltaSeconds);
        break;

    case EFrontlineLogisticsState::MovingToDropoff:
    case EFrontlineLogisticsState::WaitingForStorage:
        TickDropoff(DeltaSeconds);
        break;

    case EFrontlineLogisticsState::Idle:
    default:
        if (CargoAlloy > 0)
        {
            MoveToDropoff();
        }
        break;
    }
}

void AFrontlineSurveyorUnit::TickGathering(const float DeltaSeconds)
{
    AFrontlineResourceDeposit* Deposit = AssignedDeposit.Get();
    if (!IsValid(Deposit) || Deposit->IsDepleted() || CargoAlloy >= CargoCapacity)
    {
        MoveToDropoff();
        return;
    }

    const UFrontlineGeneralSubsystem* General =
        GetWorld() && GetWorld()->GetGameInstance()
            ? GetWorld()->GetGameInstance()->GetSubsystem<UFrontlineGeneralSubsystem>()
            : nullptr;
    // The player's General progression must never affect rival-side logistics.
    const UFrontlinePlayerResearchSubsystem* Research = IsFriendly() && GetWorld()
        ? GetWorld()->GetSubsystem<UFrontlinePlayerResearchSubsystem>()
        : nullptr;
    const float GeneralMultiplier = IsFriendly() && General
        ? General->GetSurveyorEfficiencyMultiplier()
        : 1.0f;
    const float ResearchMultiplier = Research
        ? Research->GetSurveyorEfficiencyMultiplier()
        : 1.0f;
    const float LogisticsMultiplier = GeneralMultiplier * ResearchMultiplier;
    FractionalGatheredAlloy += GatherRatePerSecond * LogisticsMultiplier * DeltaSeconds;
    const int64 WholeRequested = static_cast<int64>(FractionalGatheredAlloy);
    if (WholeRequested <= 0)
    {
        return;
    }

    const int64 Requested = FMath::Min<int64>(WholeRequested, CargoCapacity - CargoAlloy);
    const int64 Gathered = Deposit->TakeAlloy(Requested);
    FractionalGatheredAlloy -= static_cast<float>(WholeRequested);
    CargoAlloy += Gathered;
    UpdateCargoVisual();

    if (CargoAlloy >= CargoCapacity || Deposit->IsDepleted())
    {
        MoveToDropoff();
    }
}

void AFrontlineSurveyorUnit::TickDropoff(const float DeltaSeconds)
{
    StateRetryTimer -= DeltaSeconds;
    if (StateRetryTimer > 0.0f)
    {
        return;
    }
    StateRetryTimer = 0.75f;

    AFrontlineEconomySubsystem* Economy = IsFriendly()
        ? (GetGameInstance() ? GetGameInstance()->GetSubsystem<UFrontlineEconomySubsystem>() : nullptr)
        : nullptr;
    UFrontlineRivalEconomySubsystem* RivalEconomy = !IsFriendly() && GetWorld()
        ? GetWorld()->GetSubsystem<UFrontlineRivalEconomySubsystem>()
        : nullptr;

    if ((IsFriendly() && !Economy) || (!IsFriendly() && !RivalEconomy))
    {
        LogisticsState = EFrontlineLogisticsState::WaitingForStorage;
        return;
    }

    AFrontlineBuilding* Dropoff = nullptr;
    if (!FindNearestValidDropoff(Dropoff))
    {
        LogisticsState = EFrontlineLogisticsState::WaitingForStorage;
        CurrentDropoff.Reset();
        return;
    }

    CurrentDropoff = Dropoff;
    const FIntPoint DropoffFootprint = Dropoff->GetFootprintCells();
    const float DropoffInteractionRadius =
        FMath::Max(1800.0f, static_cast<float>(FMath::Max(DropoffFootprint.X, DropoffFootprint.Y)) * 500.0f + 1000.0f);

    if (FVector::Dist2D(GetActorLocation(), Dropoff->GetActorLocation()) > DropoffInteractionRadius)
    {
        if (LogisticsState != EFrontlineLogisticsState::MovingToDropoff)
        {
            LogisticsState = EFrontlineLogisticsState::MovingToDropoff;
            IssueMoveOrder(Dropoff->GetActorLocation());
        }
        else if (FVector::Dist2D(GetMoveDestination(), Dropoff->GetActorLocation()) > 5.0f)
        {
            IssueMoveOrder(Dropoff->GetActorLocation());
        }
        return;
    }

    const int64 Accepted = IsFriendly()
        ? Economy->AddResource(EFrontlineResource::Alloy, CargoAlloy)
        : RivalEconomy->AddRivalAlloy(CargoAlloy);
    CargoAlloy -= Accepted;
    UpdateCargoVisual();

    if (CargoAlloy > 0)
    {
        LogisticsState = EFrontlineLogisticsState::WaitingForStorage;
        return;
    }

    if (AssignedDeposit.IsValid() && !AssignedDeposit->IsDepleted())
    {
        MoveToDeposit();
    }
    else
    {
        LogisticsState = EFrontlineLogisticsState::Idle;
        CurrentDropoff.Reset();
    }
}

bool AFrontlineSurveyorUnit::FindNearestValidDropoff(AFrontlineBuilding*& OutBuilding) const
{
    OutBuilding = nullptr;
    const UGameInstance* GameInstance = GetGameInstance();
    const UFrontlineEconomySubsystem* Economy = IsFriendly()
        ? (GameInstance ? GameInstance->GetSubsystem<UFrontlineEconomySubsystem>() : nullptr)
        : nullptr;
    const UFrontlineRivalEconomySubsystem* RivalEconomy = !IsFriendly() && GetWorld()
        ? GetWorld()->GetSubsystem<UFrontlineRivalEconomySubsystem>()
        : nullptr;
    const int64 AvailableStorage = IsFriendly()
        ? (Economy ? Economy->GetAvailableStorage(EFrontlineResource::Alloy) : 0)
        : (RivalEconomy ? RivalEconomy->GetAvailableAlloyStorage() : 0);

    if (!GetWorld() || AvailableStorage <= 0)
    {
        return false;
    }

    float BestDistanceSquared = TNumericLimits<float>::Max();

    for (TActorIterator<AFrontlineBuilding> It(GetWorld()); It; ++It)
    {
        AFrontlineBuilding* Building = *It;
        if (!IsValid(Building) || Building->IsFriendly() != IsFriendly() ||
            !Building->IsOperational() || !Building->IsConstructionComplete())
        {
            continue;
        }

        const EFrontlineBuildingType Type = Building->GetBuildingType();
        if (Type != EFrontlineBuildingType::CommandHub && Type != EFrontlineBuildingType::Warehouse)
        {
            continue;
        }

        const float DistanceSquared = FVector::DistSquared2D(GetActorLocation(), Building->GetActorLocation());
        if (DistanceSquared < BestDistanceSquared)
        {
            BestDistanceSquared = DistanceSquared;
            OutBuilding = Building;
        }
    }

    return IsValid(OutBuilding);
}

void AFrontlineSurveyorUnit::MoveToDeposit()
{
    if (!AssignedDeposit.IsValid() || AssignedDeposit->IsDepleted())
    {
        LogisticsState = CargoAlloy > 0
            ? EFrontlineLogisticsState::MovingToDropoff
            : EFrontlineLogisticsState::Idle;
        return;
    }

    LogisticsState = EFrontlineLogisticsState::MovingToDeposit;
    IssueMoveOrder(AssignedDeposit->GetActorLocation());
}

void AFrontlineSurveyorUnit::MoveToDropoff()
{
    if (CargoAlloy <= 0)
    {
        StopMovement();
        LogisticsState = EFrontlineLogisticsState::Idle;
        CurrentDropoff.Reset();
        return;
    }

    AFrontlineBuilding* Dropoff = nullptr;
    if (!FindNearestValidDropoff(Dropoff))
    {
        LogisticsState = EFrontlineLogisticsState::WaitingForStorage;
        CurrentDropoff.Reset();
        return;
    }

    CurrentDropoff = Dropoff;
    LogisticsState = EFrontlineLogisticsState::MovingToDropoff;
    IssueMoveOrder(Dropoff->GetActorLocation());
}

void AFrontlineSurveyorUnit::RestoreCargoAlloy(const int64 InCargoAlloy)
{
    CargoAlloy = FMath::Clamp<int64>(InCargoAlloy, 0, CargoCapacity);
    AssignedDeposit.Reset();
    CurrentDropoff.Reset();
    LogisticsState = CargoAlloy > 0
        ? EFrontlineLogisticsState::WaitingForStorage
        : EFrontlineLogisticsState::Idle;
    StopMovement();
    UpdateCargoVisual();
}

void AFrontlineSurveyorUnit::UpdateCargoVisual()
{
    if (CargoVisual)
    {
        CargoVisual->SetVisibility(CargoAlloy > 0);
        const float CargoFraction = CargoCapacity > 0
            ? static_cast<float>(CargoAlloy) / static_cast<float>(CargoCapacity)
            : 0.0f;
        CargoVisual->SetRelativeScale3D(FVector(0.35f, 0.35f, 0.2f + CargoFraction * 0.55f));
    }
}
