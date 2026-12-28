#include "FrontlineCapacitySubsystem.h"

#include "FrontlineProductionSubsystem.h"
#include "FrontlinePlayerResearchSubsystem.h"

#include "Engine/World.h"
#include "EngineUtils.h"

int32 UFrontlineCapacitySubsystem::GetUnitSupplyCost(const EFrontlineUnitRole Role) const
{
    switch (Role)
    {
    case EFrontlineUnitRole::Surveyor:
    case EFrontlineUnitRole::Engineer:
        return 1;
    case EFrontlineUnitRole::Sentinel:
    case EFrontlineUnitRole::Aegis:
    case EFrontlineUnitRole::Skyguard:
        return 2;
    case EFrontlineUnitRole::Bulwark:
    case EFrontlineUnitRole::Vanguard:
        return 3;
    case EFrontlineUnitRole::Wraith:
        return 4;
    default:
        return 1;
    }
}

int32 UFrontlineCapacitySubsystem::GetActiveFriendlyArmySupply() const
{
    int32 Total = 0;
    if (!GetWorld())
    {
        return Total;
    }

    for (TActorIterator<AFrontlineUnit> It(GetWorld()); It; ++It)
    {
        const AFrontlineUnit* Unit = *It;
        if (IsValid(Unit) && Unit->IsFriendly())
        {
            Total += GetUnitSupplyCost(Unit->GetUnitRole());
        }
    }

    return Total;
}

int32 UFrontlineCapacitySubsystem::GetActiveFriendlyUnitCount() const
{
    int32 Total = 0;
    if (!GetWorld())
    {
        return Total;
    }

    for (TActorIterator<AFrontlineUnit> It(GetWorld()); It; ++It)
    {
        const AFrontlineUnit* Unit = *It;
        if (IsValid(Unit) && Unit->IsFriendly())
        {
            ++Total;
        }
    }

    return Total;
}

int32 UFrontlineCapacitySubsystem::GetQueuedFriendlyUnitCount() const
{
    const UFrontlineProductionSubsystem* Production =
        GetWorld() ? GetWorld()->GetSubsystem<UFrontlineProductionSubsystem>() : nullptr;
    return Production ? Production->GetReservedUnitCount() : 0;
}

int32 UFrontlineCapacitySubsystem::GetArmySupplyUsed() const
{
    const UFrontlineProductionSubsystem* Production =
        GetWorld() ? GetWorld()->GetSubsystem<UFrontlineProductionSubsystem>() : nullptr;
    const int32 QueuedSupply = Production ? Production->GetReservedUnitSupply() : 0;
    return GetActiveFriendlyArmySupply() + QueuedSupply;
}

int32 UFrontlineCapacitySubsystem::GetArmySupplyCapacity() const
{
    if (!GetWorld())
    {
        return 0;
    }

    bool bHasFriendlyCommandHub = false;
    int32 Capacity = 0;

    for (TActorIterator<AFrontlineBuilding> It(GetWorld()); It; ++It)
    {
        const AFrontlineBuilding* Building = *It;
        if (!IsValid(Building) || !Building->IsFriendly() ||
            Building->IsPlacementPreview() || !Building->IsOperational() ||
            !Building->IsConstructionComplete())
        {
            continue;
        }

        switch (Building->GetBuildingType())
        {
        case EFrontlineBuildingType::CommandHub:
            if (!bHasFriendlyCommandHub)
            {
                bHasFriendlyCommandHub = true;
                Capacity += BaseCommandHubSupply;
            }
            break;
        case EFrontlineBuildingType::Workshop:
            Capacity += 8;
            break;
        case EFrontlineBuildingType::Hangar:
            Capacity += 6;
            break;
        case EFrontlineBuildingType::Warehouse:
            Capacity += 4;
            break;
        default:
            break;
        }
    }

    if (!bHasFriendlyCommandHub)
    {
        return 0;
    }

    const UFrontlinePlayerResearchSubsystem* Research =
        GetWorld()->GetSubsystem<UFrontlinePlayerResearchSubsystem>();
    const int32 ResearchSupplyBonus = Research ? Research->GetArmySupplyBonus() : 0;
    return FMath::Min(Capacity + ResearchSupplyBonus, MaximumArmySupply);
}

int32 UFrontlineCapacitySubsystem::GetFriendlyBuildingCount(const AFrontlineBuilding* IgnoredBuilding) const
{
    int32 Total = 0;
    if (!GetWorld())
    {
        return Total;
    }

    for (TActorIterator<AFrontlineBuilding> It(GetWorld()); It; ++It)
    {
        const AFrontlineBuilding* Building = *It;
        if (IsValid(Building) && Building->IsFriendly() &&
            !Building->IsPlacementPreview() && Building != IgnoredBuilding)
        {
            ++Total;
        }
    }

    return Total;
}

int32 UFrontlineCapacitySubsystem::GetBuildingTypeCount(
    const EFrontlineBuildingType Type,
    const AFrontlineBuilding* IgnoredBuilding) const
{
    int32 Total = 0;
    if (!GetWorld())
    {
        return Total;
    }

    for (TActorIterator<AFrontlineBuilding> It(GetWorld()); It; ++It)
    {
        const AFrontlineBuilding* Building = *It;
        if (IsValid(Building) && Building->IsFriendly() &&
            !Building->IsPlacementPreview() && Building != IgnoredBuilding &&
            Building->GetBuildingType() == Type)
        {
            ++Total;
        }
    }

    return Total;
}

int32 UFrontlineCapacitySubsystem::GetBuildingLimit(const EFrontlineBuildingType Type) const
{
    switch (Type)
    {
    case EFrontlineBuildingType::CommandHub: return 1;
    case EFrontlineBuildingType::Workshop: return 3;
    case EFrontlineBuildingType::Generator: return 6;
    case EFrontlineBuildingType::Extractor: return 5;
    case EFrontlineBuildingType::RelayBeacon: return 3;
    case EFrontlineBuildingType::Bastion: return 6;
    case EFrontlineBuildingType::ResearchLab: return 2;
    case EFrontlineBuildingType::Hangar: return 2;
    case EFrontlineBuildingType::Warehouse: return 4;
    case EFrontlineBuildingType::TradeExchange: return 2;
    default: return 0;
    }
}

bool UFrontlineCapacitySubsystem::CanQueueUnit(
    const EFrontlineUnitRole Role,
    FText& OutFailureReason) const
{
    OutFailureReason = FText::GetEmpty();

    const int32 Required = GetUnitSupplyCost(Role);
    const int32 Used = GetArmySupplyUsed();
    const int32 Capacity = GetArmySupplyCapacity();

    if (Capacity <= 0)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "ArmySupplyNoCommandHub", "A completed Command Hub is required to maintain army supply.");
        return false;
    }

    if (Used + Required > Capacity)
    {
        FFormatOrderedArguments Arguments;
        Arguments.Add(FText::AsNumber(Required));
        Arguments.Add(FText::AsNumber(FMath::Max(0, Capacity - Used)));
        Arguments.Add(FText::AsNumber(Capacity));
        OutFailureReason = FText::Format(
            NSLOCTEXT("FRONTLINE", "ArmySupplyFull", "Not enough Army Supply. This unit needs {0}; available: {1} of {2}."),
            Arguments);
        return false;
    }

    return true;
}

bool UFrontlineCapacitySubsystem::CanBuildBuilding(
    const EFrontlineBuildingType Type,
    const AFrontlineBuilding* IgnoredBuilding,
    FText& OutFailureReason) const
{
    OutFailureReason = FText::GetEmpty();

    const int32 CurrentCount = GetFriendlyBuildingCount(IgnoredBuilding);
    if (CurrentCount >= MaximumFriendlyBuildings)
    {
        FFormatOrderedArguments Arguments;
        Arguments.Add(FText::AsNumber(CurrentCount));
        Arguments.Add(FText::AsNumber(MaximumFriendlyBuildings));
        OutFailureReason = FText::Format(
            NSLOCTEXT("FRONTLINE", "BuildingLimitReached", "Facility limit reached ({0}/{1}). Dismantle an existing facility first."),
            Arguments);
        return false;
    }

    const int32 TypeLimit = GetBuildingLimit(Type);
    if (TypeLimit <= 0)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "BuildingTypeNotBuildable", "This facility type cannot be constructed.");
        return false;
    }

    const int32 TypeCount = GetBuildingTypeCount(Type, IgnoredBuilding);
    if (TypeCount >= TypeLimit)
    {
        FFormatOrderedArguments Arguments;
        Arguments.Add(FText::AsNumber(TypeCount));
        Arguments.Add(FText::AsNumber(TypeLimit));
        OutFailureReason = FText::Format(
            NSLOCTEXT("FRONTLINE", "BuildingTypeLimitReached", "This facility limit is reached ({0}/{1})."),
            Arguments);
        return false;
    }

    return true;
}

FFrontlineCapacitySnapshot UFrontlineCapacitySubsystem::GetCapacitySnapshot() const
{
    FFrontlineCapacitySnapshot Snapshot;
    Snapshot.ActiveUnitCount = GetActiveFriendlyUnitCount();
    Snapshot.QueuedUnitCount = GetQueuedFriendlyUnitCount();
    Snapshot.ArmySupplyUsed = GetArmySupplyUsed();
    Snapshot.ArmySupplyCapacity = GetArmySupplyCapacity();
    Snapshot.BuildingCount = GetFriendlyBuildingCount();
    Snapshot.BuildingCapacity = MaximumFriendlyBuildings;
    return Snapshot;
}
