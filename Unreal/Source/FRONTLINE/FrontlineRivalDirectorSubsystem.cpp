#include "FrontlineRivalDirectorSubsystem.h"

#include "FrontlineRelayBeacon.h"
#include "FrontlineUnit.h"

#include "Engine/World.h"
#include "EngineUtils.h"

TStatId UFrontlineRivalDirectorSubsystem::GetStatId() const
{
    RETURN_QUICK_DECLARE_CYCLE_STAT(UFrontlineRivalDirectorSubsystem, STATGROUP_Tickables);
}

void UFrontlineRivalDirectorSubsystem::RequestImmediateReplan()
{
    bPlanRequested = true;
}

void UFrontlineRivalDirectorSubsystem::Tick(const float DeltaTime)
{
    if (DeltaTime <= 0.0f || !GetWorld())
    {
        return;
    }

    AccumulatedTime += DeltaTime;
    if (bPlanRequested || AccumulatedTime >= FMath::Max(0.5f, ReplanIntervalSeconds))
    {
        AccumulatedTime = 0.0f;
        bPlanRequested = false;
        ReplanRivalObjectives();
    }
}

void UFrontlineRivalDirectorSubsystem::ReplanRivalObjectives()
{
    UWorld* World = GetWorld();
    if (!World)
    {
        return;
    }

    TArray<AFrontlineUnit*> RivalUnits;
    TArray<AFrontlineRelayBeacon*> Relays;

    for (TActorIterator<AFrontlineUnit> It(World); It; ++It)
    {
        AFrontlineUnit* Unit = *It;
        if (IsValid(Unit) && Unit->IsOperational() && !Unit->IsFriendly())
        {
            RivalUnits.Add(Unit);
        }
    }

    for (TActorIterator<AFrontlineRelayBeacon> It(World); It; ++It)
    {
        AFrontlineRelayBeacon* Relay = *It;
        if (IsValid(Relay))
        {
            Relays.Add(Relay);
        }
    }

    if (RivalUnits.IsEmpty() || Relays.IsEmpty())
    {
        return;
    }

    // Track friendly/rival unit assignments this pass so a whole squad does not
    // stack on one exact point. A small offset is applied to each assigned slot.
    TMap<AFrontlineRelayBeacon*, int32> AssignedUnits;
    TSet<AFrontlineUnit*> UnitsAlreadyHolding;

    // First keep one rival unit on each secured Relay, when available.
    for (AFrontlineRelayBeacon* Relay : Relays)
    {
        if (!IsValid(Relay) || Relay->GetOwnerTeam() != EFrontlineRelayOwner::Rival || Relay->IsContested())
        {
            continue;
        }

        AFrontlineUnit* ClosestUnit = nullptr;
        float BestDistanceSquared = TNumericLimits<float>::Max();

        for (AFrontlineUnit* Unit : RivalUnits)
        {
            if (!IsValid(Unit) || UnitsAlreadyHolding.Contains(Unit))
            {
                continue;
            }

            const float DistanceSquared = FVector::DistSquared2D(
                Unit->GetActorLocation(),
                Relay->GetActorLocation());

            if (DistanceSquared < BestDistanceSquared)
            {
                BestDistanceSquared = DistanceSquared;
                ClosestUnit = Unit;
            }
        }

        if (IsValid(ClosestUnit))
        {
            const float HoldRadius = Relay->GetCaptureRadius() * 0.75f;
            if (FVector::Dist2D(ClosestUnit->GetActorLocation(), Relay->GetActorLocation()) <= HoldRadius)
            {
                if (ClosestUnit->GetCurrentOrder() != EFrontlineUnitOrder::Hold)
                {
                    ClosestUnit->HoldPosition();
                }
                UnitsAlreadyHolding.Add(ClosestUnit);
                AssignedUnits.Add(Relay, 1);
            }
        }
    }

    // Remaining units choose the nearest neutral or friendly Relay. Neutral
    // locations receive a small priority bonus; friendly-controlled sites are
    // still valid objectives. Contested objectives are preferred over safe
    // rival-owned sites, but not over an unclaimed Relay.
    for (AFrontlineUnit* Unit : RivalUnits)
    {
        if (!IsValid(Unit) || UnitsAlreadyHolding.Contains(Unit))
        {
            continue;
        }

        AFrontlineRelayBeacon* BestRelay = nullptr;
        float BestScore = TNumericLimits<float>::Max();

        for (AFrontlineRelayBeacon* Relay : Relays)
        {
            if (!IsValid(Relay))
            {
                continue;
            }

            const EFrontlineRelayOwner Owner = Relay->GetOwnerTeam();
            if (Owner == EFrontlineRelayOwner::Rival && !Relay->IsContested())
            {
                continue;
            }

            const int32 CurrentAssignments = AssignedUnits.FindRef(Relay);
            const float Distance = FVector::Dist2D(Unit->GetActorLocation(), Relay->GetActorLocation());

            float OwnershipPenalty = 0.0f;
            if (Owner == EFrontlineRelayOwner::Friendly)
            {
                OwnershipPenalty = 900.0f;
            }
            else if (Relay->IsContested())
            {
                OwnershipPenalty = 400.0f;
            }

            const float AssignmentPenalty = static_cast<float>(CurrentAssignments) * AssignmentSpacing;
            const float Score = Distance + OwnershipPenalty + AssignmentPenalty;

            if (Score < BestScore)
            {
                BestScore = Score;
                BestRelay = Relay;
            }
        }

        if (!IsValid(BestRelay))
        {
            // If all sites are secured, reinforce the nearest rival-held Relay.
            float BestDistanceSquared = TNumericLimits<float>::Max();
            for (AFrontlineRelayBeacon* Relay : Relays)
            {
                if (!IsValid(Relay) || Relay->GetOwnerTeam() != EFrontlineRelayOwner::Rival)
                {
                    continue;
                }

                const float DistanceSquared = FVector::DistSquared2D(
                    Unit->GetActorLocation(),
                    Relay->GetActorLocation());
                if (DistanceSquared < BestDistanceSquared)
                {
                    BestDistanceSquared = DistanceSquared;
                    BestRelay = Relay;
                }
            }
        }

        if (!IsValid(BestRelay))
        {
            continue;
        }

        const int32 Slot = AssignedUnits.FindRef(BestRelay);
        const float SlotSide = (Slot % 2 == 0) ? -1.0f : 1.0f;
        const float SlotDepth = static_cast<float>(Slot / 2);
        const FVector RallyOffset(0.0f, SlotSide * AssignmentSpacing * (1.0f + SlotDepth), 0.0f);
        const FVector DesiredLocation = BestRelay->GetActorLocation() + RallyOffset;

        const float DistanceToRelay = FVector::Dist2D(Unit->GetActorLocation(), BestRelay->GetActorLocation());
        if (DistanceToRelay <= BestRelay->GetCaptureRadius() * 0.75f)
        {
            if (Unit->GetCurrentOrder() != EFrontlineUnitOrder::Hold)
            {
                Unit->HoldPosition();
            }
        }
        else
        {
            const bool bAlreadyHeadingThere =
                Unit->GetCurrentOrder() == EFrontlineUnitOrder::Move &&
                FVector::Dist2D(Unit->GetMoveDestination(), DesiredLocation) <= UnitArrivalBuffer;

            if (!bAlreadyHeadingThere)
            {
                Unit->IssueMoveOrder(DesiredLocation);
            }
        }

        AssignedUnits.FindOrAdd(BestRelay)++;
    }
}
