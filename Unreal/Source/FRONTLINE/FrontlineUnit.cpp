#include "FrontlineUnit.h"

#include "FrontlineBuilding.h"
#include "FrontlineDurabilityComponent.h"
#include "FrontlineGeneralSubsystem.h"
#include "Engine/GameInstance.h"
#include "FrontlineNavigationSubsystem.h"
#include "Components/StaticMeshComponent.h"
#include "UObject/ConstructorHelpers.h"

AFrontlineUnit::AFrontlineUnit()
{
    PrimaryActorTick.bCanEverTick = true;

    VisualMesh = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("UnitBlockoutMesh"));
    SetRootComponent(VisualMesh);
    VisualMesh->SetCollisionProfileName(TEXT("BlockAll"));

    Durability = CreateDefaultSubobject<UFrontlineDurabilityComponent>(TEXT("Durability"));
    VisualMesh->SetGenerateOverlapEvents(false);

    static ConstructorHelpers::FObjectFinder<UStaticMesh> BlockoutMesh(
        TEXT("/Engine/BasicShapes/Cube.Cube"));

    if (BlockoutMesh.Succeeded())
    {
        this->BlockoutMesh = BlockoutMesh.Object;
        VisualMesh->SetStaticMesh(BlockoutMesh.Object);
    }

    static ConstructorHelpers::FObjectFinder<UStaticMesh> SurveyorAsset(TEXT("/Game/FRONTLINE/Vehicles/SM_Surveyor.SM_Surveyor"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> EngineerAsset(TEXT("/Game/FRONTLINE/Vehicles/SM_Engineer.SM_Engineer"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> SentinelAsset(TEXT("/Game/FRONTLINE/Vehicles/SM_Sentinel.SM_Sentinel"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> BulwarkAsset(TEXT("/Game/FRONTLINE/Vehicles/SM_Bulwark.SM_Bulwark"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> AegisAsset(TEXT("/Game/FRONTLINE/Vehicles/SM_Aegis.SM_Aegis"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> VanguardAsset(TEXT("/Game/FRONTLINE/Vehicles/SM_Vanguard.SM_Vanguard"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> SkyguardAsset(TEXT("/Game/FRONTLINE/Vehicles/SM_Skyguard.SM_Skyguard"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> WraithAsset(TEXT("/Game/FRONTLINE/Vehicles/SM_Wraith.SM_Wraith"));

    if (SurveyorAsset.Succeeded()) UnitVisuals.Add(EFrontlineUnitRole::Surveyor, SurveyorAsset.Object);
    if (EngineerAsset.Succeeded()) UnitVisuals.Add(EFrontlineUnitRole::Engineer, EngineerAsset.Object);
    if (SentinelAsset.Succeeded()) UnitVisuals.Add(EFrontlineUnitRole::Sentinel, SentinelAsset.Object);
    if (BulwarkAsset.Succeeded()) UnitVisuals.Add(EFrontlineUnitRole::Bulwark, BulwarkAsset.Object);
    if (AegisAsset.Succeeded()) UnitVisuals.Add(EFrontlineUnitRole::Aegis, AegisAsset.Object);
    if (VanguardAsset.Succeeded()) UnitVisuals.Add(EFrontlineUnitRole::Vanguard, VanguardAsset.Object);
    if (SkyguardAsset.Succeeded()) UnitVisuals.Add(EFrontlineUnitRole::Skyguard, SkyguardAsset.Object);
    if (WraithAsset.Succeeded()) UnitVisuals.Add(EFrontlineUnitRole::Wraith, WraithAsset.Object);

    VisualMesh->SetRelativeScale3D(BaseVisualScale);
}

void AFrontlineUnit::Tick(const float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);

    if (DeltaSeconds <= 0.0f || !IsOperational())
    {
        return;
    }

    if (CurrentOrderTarget.IsValid() && (CurrentOrder == EFrontlineUnitOrder::AttackTarget || CurrentOrder == EFrontlineUnitOrder::RepairTarget))
    {
        AActor* Target = CurrentOrderTarget.Get();
        if (AFrontlineUnit* TargetUnit = Cast<AFrontlineUnit>(Target); IsValid(TargetUnit) && TargetUnit->IsFriendly() == bFriendly && !bRepairOrderActive)
        {
            StopMovement();
            CurrentOrderTarget.Reset();
            bRepairOrderActive = false;
            return;
        }

        if (AFrontlineBuilding* TargetBuilding = Cast<AFrontlineBuilding>(Target); IsValid(TargetBuilding) && TargetBuilding->IsFriendly() == bFriendly && !bRepairOrderActive)
        {
            StopMovement();
            CurrentOrderTarget.Reset();
            return;
        }

        UFrontlineDurabilityComponent* TargetDurability = nullptr;
        if (AFrontlineUnit* TargetUnit = Cast<AFrontlineUnit>(Target))
        {
            TargetDurability = TargetUnit->GetDurability();
        }
        else if (AFrontlineBuilding* TargetBuilding = Cast<AFrontlineBuilding>(Target))
        {
            TargetDurability = TargetBuilding->GetDurability();
        }

        if (!IsValid(Target) || !IsValid(TargetDurability) || TargetDurability->IsDisabled())
        {
            StopMovement();
            CurrentOrderTarget.Reset();
            bRepairOrderActive = false;
            return;
        }

        const FVector ToTarget = Target->GetActorLocation() - GetActorLocation();
        const float DistanceToTarget = ToTarget.Size2D();
        const float DesiredRange = bRepairOrderActive ? 240.0f : AbstractEngagementRadius;

        if (DistanceToTarget > DesiredRange)
        {
            const FVector Direction = ToTarget.GetSafeNormal2D();
            const float VeterancySpeedMultiplier = 1.0f + static_cast<float>(VeterancyRank) * 0.03f;
            const float MoveDistance = FMath::Min(MoveSpeed * VeterancySpeedMultiplier * DeltaSeconds, DistanceToTarget - DesiredRange);
            const FVector MoveDelta = Direction * FMath::Max(0.0f, MoveDistance);
            SetActorRotation(FMath::RInterpTo(GetActorRotation(), Direction.Rotation(), DeltaSeconds, 3.2f));
            AddActorWorldOffset(MoveDelta, true);
            return;
        }

        bMoveOrderActive = false;
        ActionIntervalAccumulator += DeltaSeconds;
        if (bRepairOrderActive)
        {
            const UFrontlineGeneralSubsystem* General =
                GetWorld() && GetWorld()->GetGameInstance()
                    ? GetWorld()->GetGameInstance()->GetSubsystem<UFrontlineGeneralSubsystem>()
                    : nullptr;
            const float RepairMultiplier = General ? General->GetRepairEfficiencyMultiplier() : 1.0f;
            const float Restored = TargetDurability->RestoreIntegrity(RepairRatePerSecond * RepairMultiplier * DeltaSeconds);
            if (Restored > 0.0f)
            {
                AddExperience(Restored * 0.10f);
            }
            if (TargetDurability->GetIntegrityFraction() >= 0.999f)
            {
                StopMovement();
                CurrentOrderTarget.Reset();
                bRepairOrderActive = false;
            }
        }
        else if (ActionIntervalAccumulator >= ImpactIntervalSeconds)
        {
            ActionIntervalAccumulator = 0.0f;
            const float RankImpactMultiplier = 1.0f + static_cast<float>(VeterancyRank) * 0.05f;
            const float AppliedImpact = TargetDurability->ApplyImpact(AbstractImpactPower * RankImpactMultiplier);
            if (AppliedImpact > 0.0f)
            {
                AddExperience(AppliedImpact);
            }
        }
        return;
    }

    if (!bMoveOrderActive)
    {
        return;
    }

    if (!MovePathPoints.IsValidIndex(MovePathIndex))
    {
        StopMovement();
        return;
    }

    FVector ToWaypoint = MovePathPoints[MovePathIndex] - GetActorLocation();
    const float DistanceToWaypoint = ToWaypoint.Size2D();
    if (DistanceToWaypoint <= 90.0f)
    {
        ++MovePathIndex;
        if (!MovePathPoints.IsValidIndex(MovePathIndex))
        {
            StopMovement();
            return;
        }
        ToWaypoint = MovePathPoints[MovePathIndex] - GetActorLocation();
    }

    const float VeterancySpeedMultiplier = 1.0f + static_cast<float>(VeterancyRank) * 0.03f;
    const FVector Direction = ToWaypoint.GetSafeNormal2D();
    const float MoveDistance = FMath::Min(
        ToWaypoint.Size2D(),
        MoveSpeed * VeterancySpeedMultiplier * DeltaSeconds);
    const FVector MoveDelta = Direction * FMath::Max(0.0f, MoveDistance);

    SetActorRotation(FMath::RInterpTo(GetActorRotation(), Direction.Rotation(), DeltaSeconds, 3.2f));

    FHitResult MovementHit;
    AddActorWorldOffset(MoveDelta, true, &MovementHit);

    if (MovementHit.IsValidBlockingHit())
    {
        PathRetryAccumulator += DeltaSeconds;
        if (PathRetryAccumulator >= 0.65f)
        {
            PathRetryAccumulator = 0.0f;
            if (UFrontlineNavigationSubsystem* Navigation = GetWorld()->GetSubsystem<UFrontlineNavigationSubsystem>())
            {
                TArray<FVector> NewPath;
                if (Navigation->FindPath(GetActorLocation(), MoveDestination, NewPath, this))
                {
                    MovePathPoints = MoveTemp(NewPath);
                    MovePathIndex = 0;
                }
                else
                {
                    StopMovement();
                }
            }
        }
    }
    else
    {
        PathRetryAccumulator = 0.0f;
    }

}

int32 AFrontlineUnit::CalculateVeterancyRank(const float InExperience)
{
    if (InExperience >= 600.0f) return 3;
    if (InExperience >= 300.0f) return 2;
    if (InExperience >= 100.0f) return 1;
    return 0;
}

void AFrontlineUnit::AddExperience(const float Amount)
{
    if (Amount <= 0.0f || !IsOperational())
    {
        return;
    }

    Experience = FMath::Max(0.0f, Experience + Amount);
    VeterancyRank = CalculateVeterancyRank(Experience);
}

void AFrontlineUnit::RestoreVeterancy(const float InExperience, const int32 InRank)
{
    Experience = FMath::Max(0.0f, InExperience);
    VeterancyRank = FMath::Clamp(CalculateVeterancyRank(Experience), 0, 3);

    // Saved ranks are never allowed to exceed the rank justified by the XP.
    VeterancyRank = FMath::Min(VeterancyRank, FMath::Clamp(InRank, 0, 3));
}

bool AFrontlineUnit::IsOperational() const
{
    return IsValid(Durability) && !Durability->IsDisabled();
}

float AFrontlineUnit::GetCurrentIntegrity() const
{
    return Durability ? Durability->GetCurrentIntegrity() : 0.0f;
}

float AFrontlineUnit::GetMaximumIntegrity() const
{
    return Durability ? Durability->GetMaximumIntegrity() : 0.0f;
}

void AFrontlineUnit::IssueMoveOrder(const FVector& Destination)
{
    CurrentOrderTarget.Reset();
    bRepairOrderActive = false;
    ActionIntervalAccumulator = 0.0f;
    PathRetryAccumulator = 0.0f;

    const FVector RequestedDestination(Destination.X, Destination.Y, GetActorLocation().Z);
    if (UFrontlineNavigationSubsystem* Navigation = GetWorld() ? GetWorld()->GetSubsystem<UFrontlineNavigationSubsystem>() : nullptr)
    {
        TArray<FVector> NewPath;
        if (!Navigation->FindPath(GetActorLocation(), RequestedDestination, NewPath, this) || NewPath.IsEmpty())
        {
            StopMovement();
            return;
        }

        MovePathPoints = MoveTemp(NewPath);
        MovePathIndex = 0;
        MoveDestination = MovePathPoints.Last();
    }
    else
    {
        MovePathPoints.Reset();
        MovePathIndex = 0;
        MoveDestination = RequestedDestination;
        MovePathPoints.Add(MoveDestination);
    }

    bMoveOrderActive = true;
    CurrentOrder = EFrontlineUnitOrder::Move;
}

void AFrontlineUnit::IssueAttackOrder(AActor* Target)
{
    if (!IsValid(Target) || !IsOperational())
    {
        return;
    }

    bool bOpposingTeam = false;
    if (const AFrontlineUnit* TargetUnit = Cast<AFrontlineUnit>(Target))
    {
        bOpposingTeam = TargetUnit->IsFriendly() != bFriendly;
    }
    else if (const AFrontlineBuilding* TargetBuilding = Cast<AFrontlineBuilding>(Target))
    {
        bOpposingTeam = TargetBuilding->IsFriendly() != bFriendly;
    }

    if (!bOpposingTeam)
    {
        return;
    }

    CurrentOrderTarget = Target;
    bRepairOrderActive = false;
    bMoveOrderActive = false;
    ActionIntervalAccumulator = 0.0f;
    CurrentOrder = EFrontlineUnitOrder::AttackTarget;
}

void AFrontlineUnit::IssueRepairOrder(AActor* Target)
{
    if (!IsValid(Target) || !IsOperational() || UnitRole != EFrontlineUnitRole::Engineer)
    {
        return;
    }

    bool bFriendlyTarget = false;
    UFrontlineDurabilityComponent* TargetDurability = nullptr;
    if (AFrontlineBuilding* TargetBuilding = Cast<AFrontlineBuilding>(Target))
    {
        bFriendlyTarget = TargetBuilding->IsFriendly() == bFriendly;
        TargetDurability = TargetBuilding->GetDurability();
    }
    else if (AFrontlineUnit* TargetUnit = Cast<AFrontlineUnit>(Target))
    {
        bFriendlyTarget = TargetUnit->IsFriendly() == bFriendly;
        TargetDurability = TargetUnit->GetDurability();
    }

    if (!bFriendlyTarget || !IsValid(TargetDurability) || TargetDurability->IsDisabled())
    {
        return;
    }

    CurrentOrderTarget = Target;
    bRepairOrderActive = true;
    bMoveOrderActive = false;
    ActionIntervalAccumulator = 0.0f;
    CurrentOrder = EFrontlineUnitOrder::RepairTarget;
}

void AFrontlineUnit::SetFriendly(const bool bInFriendly)
{
    bFriendly = bInFriendly;
    if (VisualMesh)
    {
        VisualMesh->SetCustomDepthStencilValue(bFriendly ? 1 : 2);
    }
}

void AFrontlineUnit::SetUnitRole(const EFrontlineUnitRole InRole)
{
    UnitRole = InRole;

    switch (UnitRole)
    {
    case EFrontlineUnitRole::Surveyor: BaseVisualScale = FVector(1.70f, 1.00f, 0.42f); break;
    case EFrontlineUnitRole::Engineer: BaseVisualScale = FVector(1.55f, 1.15f, 0.58f); break;
    case EFrontlineUnitRole::Sentinel: BaseVisualScale = FVector(2.00f, 1.40f, 0.60f); break;
    case EFrontlineUnitRole::Bulwark: BaseVisualScale = FVector(2.70f, 1.80f, 0.68f); break;
    case EFrontlineUnitRole::Aegis: BaseVisualScale = FVector(2.00f, 1.50f, 0.85f); break;
    case EFrontlineUnitRole::Vanguard: BaseVisualScale = FVector(2.40f, 1.70f, 0.85f); break;
    case EFrontlineUnitRole::Skyguard: BaseVisualScale = FVector(2.20f, 1.60f, 0.70f); break;
    case EFrontlineUnitRole::Wraith: BaseVisualScale = FVector(2.50f, 1.20f, 0.30f); break;
    default: BaseVisualScale = FVector(2.00f, 1.25f, 0.48f); break;
    }

    if (!VisualMesh)
    {
        return;
    }

    if (const TObjectPtr<UStaticMesh>* Asset = UnitVisuals.Find(UnitRole);
        Asset && IsValid(*Asset))
    {
        VisualMesh->SetStaticMesh(*Asset);

        const FVector LocalSize = (*Asset)->GetBoundingBox().GetSize();
        FVector TargetSize(520.0f, 280.0f, 280.0f);
        switch (UnitRole)
        {
        case EFrontlineUnitRole::Surveyor: TargetSize = FVector(520.0f, 260.0f, 260.0f); break;
        case EFrontlineUnitRole::Engineer: TargetSize = FVector(480.0f, 270.0f, 300.0f); break;
        case EFrontlineUnitRole::Sentinel: TargetSize = FVector(630.0f, 310.0f, 320.0f); break;
        case EFrontlineUnitRole::Bulwark: TargetSize = FVector(660.0f, 380.0f, 360.0f); break;
        case EFrontlineUnitRole::Aegis: TargetSize = FVector(580.0f, 320.0f, 330.0f); break;
        case EFrontlineUnitRole::Vanguard: TargetSize = FVector(650.0f, 350.0f, 350.0f); break;
        case EFrontlineUnitRole::Skyguard: TargetSize = FVector(600.0f, 320.0f, 360.0f); break;
        case EFrontlineUnitRole::Wraith: TargetSize = FVector(620.0f, 260.0f, 220.0f); break;
        default: break;
        }

        if (LocalSize.X > KINDA_SMALL_NUMBER &&
            LocalSize.Y > KINDA_SMALL_NUMBER &&
            LocalSize.Z > KINDA_SMALL_NUMBER)
        {
            BaseVisualScale = TargetSize / LocalSize;
            // GLB unit pivots are at ground level; the actor root is placed on the battlefield plane.
            VisualMesh->SetRelativeLocation(FVector::ZeroVector);
        }
    }
    else
    {
        if (BlockoutMesh)
        {
            VisualMesh->SetStaticMesh(BlockoutMesh);
        }
        FVector FallbackTargetSize(520.0f, 280.0f, 280.0f);
        switch (UnitRole)
        {
        case EFrontlineUnitRole::Surveyor: FallbackTargetSize = FVector(520.0f, 260.0f, 260.0f); break;
        case EFrontlineUnitRole::Engineer: FallbackTargetSize = FVector(480.0f, 270.0f, 300.0f); break;
        case EFrontlineUnitRole::Sentinel: FallbackTargetSize = FVector(630.0f, 310.0f, 320.0f); break;
        case EFrontlineUnitRole::Bulwark: FallbackTargetSize = FVector(660.0f, 380.0f, 360.0f); break;
        case EFrontlineUnitRole::Aegis: FallbackTargetSize = FVector(580.0f, 320.0f, 330.0f); break;
        case EFrontlineUnitRole::Vanguard: FallbackTargetSize = FVector(650.0f, 350.0f, 350.0f); break;
        case EFrontlineUnitRole::Skyguard: FallbackTargetSize = FVector(600.0f, 320.0f, 360.0f); break;
        case EFrontlineUnitRole::Wraith: FallbackTargetSize = FVector(620.0f, 260.0f, 220.0f); break;
        default: break;
        }
        BaseVisualScale = FallbackTargetSize / 100.0f;
        // The blockout cube is center-pivoted, so lift half its height above the ground-level root.
        VisualMesh->SetRelativeLocation(FVector(0.0f, 0.0f, FallbackTargetSize.Z * 0.5f));
    }

    VisualMesh->SetRelativeScale3D(bSelected ? BaseVisualScale * 1.14f : BaseVisualScale);
}

void AFrontlineUnit::StopMovement()
{
    bMoveOrderActive = false;
    MovePathPoints.Reset();
    MovePathIndex = 0;
    PathRetryAccumulator = 0.0f;
    CurrentOrderTarget.Reset();
    bRepairOrderActive = false;
    ActionIntervalAccumulator = 0.0f;
    CurrentOrder = EFrontlineUnitOrder::Idle;
}

void AFrontlineUnit::RestorePersistentOrder(
    const EFrontlineUnitOrder InOrder,
    const FVector& InDestination)
{
    switch (InOrder)
    {
    case EFrontlineUnitOrder::Move:
        IssueMoveOrder(InDestination);
        break;
    case EFrontlineUnitOrder::Hold:
        HoldPosition();
        break;
    case EFrontlineUnitOrder::ReturnToBase:
        StopMovement();
        CurrentOrder = EFrontlineUnitOrder::ReturnToBase;
        break;
    case EFrontlineUnitOrder::AttackTarget:
    case EFrontlineUnitOrder::RepairTarget:
        // Targets are actor references and are not persisted in the first
        // save schema. Resume these orders as idle rather than targeting stale actors.
        StopMovement();
        break;
    case EFrontlineUnitOrder::Idle:
    default:
        StopMovement();
        break;
    }
}

void AFrontlineUnit::HoldPosition()
{
    bMoveOrderActive = false;
    MovePathPoints.Reset();
    MovePathIndex = 0;
    PathRetryAccumulator = 0.0f;
    CurrentOrderTarget.Reset();
    bRepairOrderActive = false;
    ActionIntervalAccumulator = 0.0f;
    CurrentOrder = EFrontlineUnitOrder::Hold;
}

void AFrontlineUnit::SetSelected(const bool bInSelected)
{
    bSelected = bInSelected;

    if (VisualMesh)
    {
        VisualMesh->SetRelativeScale3D(bSelected ? BaseVisualScale * 1.14f : BaseVisualScale);
        VisualMesh->SetRenderCustomDepth(bSelected);
        VisualMesh->SetCustomDepthStencilValue(bFriendly ? 1 : 2);
    }
}
