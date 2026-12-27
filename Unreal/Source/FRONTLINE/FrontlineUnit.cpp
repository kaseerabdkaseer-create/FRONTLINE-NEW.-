#include "FrontlineUnit.h"

#include "FrontlineBuilding.h"
#include "FrontlineDurabilityComponent.h"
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
        VisualMesh->SetStaticMesh(BlockoutMesh.Object);
    }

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
            const float Restored = TargetDurability->RestoreIntegrity(RepairRatePerSecond * DeltaSeconds);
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

    FVector ToDestination = MoveDestination - GetActorLocation();
    ToDestination.Z = 0.0f;

    const float DistanceRemaining = ToDestination.Size();
    if (DistanceRemaining <= ArrivalRadius)
    {
        bMoveOrderActive = false;
        CurrentOrder = EFrontlineUnitOrder::Idle;
        return;
    }

    const FVector Direction = ToDestination.GetSafeNormal();
    const float StepDistance = FMath::Min(MoveSpeed * DeltaSeconds, DistanceRemaining);
    const FRotator DesiredRotation = Direction.Rotation();

    SetActorRotation(FMath::RInterpTo(GetActorRotation(), DesiredRotation, DeltaSeconds, 3.2f));

    FHitResult Hit;
    AddActorWorldOffset(Direction * StepDistance, true, &Hit);

    if (Hit.IsValidBlockingHit())
    {
        // This blockout slice stops safely at an obstruction. The dedicated
        // navigation subsystem will replace this with obstacle-aware routing.
        bMoveOrderActive = false;
        CurrentOrder = EFrontlineUnitOrder::Idle;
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
    MoveDestination = FVector(Destination.X, Destination.Y, GetActorLocation().Z);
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
    case EFrontlineUnitRole::Surveyor:
        BaseVisualScale = FVector(1.70f, 1.00f, 0.42f);
        break;
    case EFrontlineUnitRole::Engineer:
        BaseVisualScale = FVector(1.55f, 1.15f, 0.58f);
        break;
    case EFrontlineUnitRole::Sentinel:
        BaseVisualScale = FVector(2.00f, 1.40f, 0.60f);
        break;
    case EFrontlineUnitRole::Bulwark:
        BaseVisualScale = FVector(2.70f, 1.80f, 0.68f);
        break;
    case EFrontlineUnitRole::Aegis:
        BaseVisualScale = FVector(2.00f, 1.50f, 0.85f);
        break;
    case EFrontlineUnitRole::Vanguard:
        BaseVisualScale = FVector(2.40f, 1.70f, 0.85f);
        break;
    case EFrontlineUnitRole::Skyguard:
        BaseVisualScale = FVector(2.20f, 1.60f, 0.70f);
        break;
    case EFrontlineUnitRole::Wraith:
        BaseVisualScale = FVector(2.50f, 1.20f, 0.30f);
        break;
    default:
        BaseVisualScale = FVector(2.00f, 1.25f, 0.48f);
        break;
    }

    if (VisualMesh)
    {
        VisualMesh->SetRelativeScale3D(bSelected ? BaseVisualScale * 1.14f : BaseVisualScale);
    }
}

void AFrontlineUnit::StopMovement()
{
    bMoveOrderActive = false;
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
