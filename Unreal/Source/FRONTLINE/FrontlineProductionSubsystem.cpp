#include "FrontlineProductionSubsystem.h"
#include "FrontlinePlayerResearchSubsystem.h"

#include "FrontlineBuilding.h"
#include "FrontlineEconomySubsystem.h"
#include "FrontlineEconomySimulationSubsystem.h"
#include "FrontlineGeneralSubsystem.h"
#include "FrontlineCapacitySubsystem.h"
#include "FrontlineSurveyorUnit.h"

#include "Engine/GameInstance.h"
#include "Engine/World.h"
#include "EngineUtils.h"

TStatId UFrontlineProductionSubsystem::GetStatId() const
{
    RETURN_QUICK_DECLARE_CYCLE_STAT(UFrontlineProductionSubsystem, STATGROUP_Tickables);
}

bool UFrontlineProductionSubsystem::TryQueueUnit(
    AFrontlineBuilding* Facility,
    const EFrontlineUnitRole Role,
    FText& OutFailureReason)
{
    OutFailureReason = FText::GetEmpty();

    if (!IsValid(Facility) || !Facility->IsFriendly() || !Facility->IsOperational() || !Facility->IsConstructionComplete())
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "ProductionFacilityUnavailable", "Select a completed friendly production facility.");
        return false;
    }

    int32 CurrentFacilityQueueCount = 0;
    for (const FProductionItem& Item : ProductionQueue)
    {
        if (Item.Facility.Get() == Facility)
        {
            ++CurrentFacilityQueueCount;
        }
    }

    if (CurrentFacilityQueueCount >= MaximumQueueItemsPerFacility)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "ProductionQueueFull", "This facility's production queue is full.");
        return false;
    }

    int64 AlloyCost = 0;
    int64 EnergyCost = 0;
    float DurationSeconds = 0.0f;

    if (!GetUnitRecipe(Facility->GetBuildingType(), Role, AlloyCost, EnergyCost, DurationSeconds))
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "UnitUnavailableHere", "This facility cannot produce the selected unit.");
        return false;
    }

    const bool bRequiresResearch = Role == EFrontlineUnitRole::Sentinel ||
        Role == EFrontlineUnitRole::Bulwark ||
        Role == EFrontlineUnitRole::Aegis ||
        Role == EFrontlineUnitRole::Vanguard ||
        Role == EFrontlineUnitRole::Skyguard ||
        Role == EFrontlineUnitRole::Wraith;
    if (bRequiresResearch)
    {
        bool bHasResearchLab = false;
        for (TActorIterator<AFrontlineBuilding> It(GetWorld()); It; ++It)
        {
            const AFrontlineBuilding* Building = *It;
            if (IsValid(Building) && Building->IsFriendly() &&
                Building->GetBuildingType() == EFrontlineBuildingType::ResearchLab &&
                Building->IsOperational() && Building->IsConstructionComplete())
            {
                bHasResearchLab = true;
                break;
            }
        }

        if (!bHasResearchLab)
        {
            OutFailureReason = NSLOCTEXT("FRONTLINE", "ResearchLabRequired", "A completed Research Lab is required for advanced units.");
            return false;
        }
    }

    const UFrontlineCapacitySubsystem* Capacity =
        GetWorld() ? GetWorld()->GetSubsystem<UFrontlineCapacitySubsystem>() : nullptr;
    if (!Capacity || !Capacity->CanQueueUnit(Role, OutFailureReason))
    {
        if (!Capacity)
        {
            OutFailureReason = NSLOCTEXT("FRONTLINE", "CapacityUnavailable", "The army supply service is unavailable.");
        }
        return false;
    }

    UGameInstance* GameInstance = GetWorld() ? GetWorld()->GetGameInstance() : nullptr;
    UFrontlineEconomySubsystem* Economy =
        GameInstance ? GameInstance->GetSubsystem<UFrontlineEconomySubsystem>() : nullptr;

    if (!Economy)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "EconomyUnavailableForProduction", "The economy service is unavailable.");
        return false;
    }

    if (!Economy->TrySpendResourceBundle(AlloyCost, EnergyCost, OutFailureReason))
    {
        return false;
    }

    const UFrontlineGeneralSubsystem* General =
        GetWorld()->GetGameInstance()
            ? GetWorld()->GetGameInstance()->GetSubsystem<UFrontlineGeneralSubsystem>()
            : nullptr;
    if (General)
    {
        DurationSeconds /= FMath::Max(1.0f, General->GetProductionSpeedMultiplier());
    }

    FProductionItem NewItem;
    NewItem.Facility = Facility;
    NewItem.UnitRole = Role;
    NewItem.AlloyCost = AlloyCost;
    NewItem.EnergyCost = EnergyCost;
    NewItem.DurationSeconds = FMath::Max(0.5f, DurationSeconds);
    NewItem.ProgressSeconds = 0.0f;
    ProductionQueue.Add(NewItem);
    return true;
}

bool UFrontlineProductionSubsystem::TryCancelQueueItem(
    AFrontlineBuilding* Facility,
    const int32 QueueIndex,
    FText& OutFailureReason)
{
    OutFailureReason = FText::GetEmpty();

    if (!IsValid(Facility) || QueueIndex < 0)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "InvalidProductionQueueItem", "Select a valid production item.");
        return false;
    }

    int32 CurrentIndex = 0;
    for (int32 Index = 0; Index < ProductionQueue.Num(); ++Index)
    {
        if (ProductionQueue[Index].Facility.Get() != Facility)
        {
            continue;
        }

        if (CurrentIndex == QueueIndex)
        {
            UGameInstance* GameInstance = GetWorld() ? GetWorld()->GetGameInstance() : nullptr;
            UFrontlineEconomySubsystem* Economy =
                GameInstance ? GameInstance->GetSubsystem<UFrontlineEconomySubsystem>() : nullptr;

            if (!Economy)
            {
                OutFailureReason = NSLOCTEXT("FRONTLINE", "EconomyUnavailableForCancel", "The economy service is unavailable.");
                return false;
            }

            const int64 AlloyRefund = static_cast<int64>(
                static_cast<double>(ProductionQueue[Index].AlloyCost) * CancellationRefundFraction);
            const int64 EnergyRefund = static_cast<int64>(
                static_cast<double>(ProductionQueue[Index].EnergyCost) * CancellationRefundFraction);

            Economy->AddResource(EFrontlineResource::Alloy, AlloyRefund);
            Economy->AddResource(EFrontlineResource::Energy, EnergyRefund);
            ProductionQueue.RemoveAt(Index);
            return true;
        }

        ++CurrentIndex;
    }

    OutFailureReason = NSLOCTEXT("FRONTLINE", "ProductionQueueItemMissing", "That item is no longer in the queue.");
    return false;
}

int32 UFrontlineProductionSubsystem::GetReservedUnitCount() const
{
    int32 Total = 0;
    for (const FProductionItem& Item : ProductionQueue)
    {
        const AFrontlineBuilding* Facility = Item.Facility.Get();
        if (IsValid(Facility) && Facility->IsFriendly())
        {
            ++Total;
        }
    }
    return Total;
}

int32 UFrontlineProductionSubsystem::GetReservedUnitSupply() const
{
    const UFrontlineCapacitySubsystem* Capacity =
        GetWorld() ? GetWorld()->GetSubsystem<UFrontlineCapacitySubsystem>() : nullptr;
    if (!Capacity)
    {
        return 0;
    }

    int32 Total = 0;
    for (const FProductionItem& Item : ProductionQueue)
    {
        const AFrontlineBuilding* Facility = Item.Facility.Get();
        if (IsValid(Facility) && Facility->IsFriendly())
        {
            Total += Capacity->GetUnitSupplyCost(Item.UnitRole);
        }
    }
    return Total;
}

int32 UFrontlineProductionSubsystem::GetQueueCount(AFrontlineBuilding* Facility) const
{
    if (!IsValid(Facility))
    {
        return 0;
    }

    int32 Count = 0;
    for (const FProductionItem& Item : ProductionQueue)
    {
        if (Item.Facility.Get() == Facility)
        {
            ++Count;
        }
    }
    return Count;
}

TArray<FFrontlineProductionQueueView> UFrontlineProductionSubsystem::GetQueueView(AFrontlineBuilding* Facility) const
{
    TArray<FFrontlineProductionQueueView> Result;
    if (!IsValid(Facility))
    {
        return Result;
    }

    for (const FProductionItem& Item : ProductionQueue)
    {
        if (Item.Facility.Get() != Facility)
        {
            continue;
        }

        FFrontlineProductionQueueView View;
        View.QueueIndex = Result.Num();
        View.UnitRole = Item.UnitRole;
        View.AlloyCost = Item.AlloyCost;
        View.EnergyCost = Item.EnergyCost;
        View.Progress = Item.DurationSeconds > 0.0f
            ? FMath::Clamp(Item.ProgressSeconds / Item.DurationSeconds, 0.0f, 1.0f)
            : 0.0f;
        View.DurationSeconds = Item.DurationSeconds;
        Result.Add(View);
    }

    return Result;
}

TArray<FFrontlineProductionQueueSaveData> UFrontlineProductionSubsystem::ExportQueueState() const
{
    TArray<FFrontlineProductionQueueSaveData> Result;
    for (const FProductionItem& Item : ProductionQueue)
    {
        const AFrontlineBuilding* Facility = Item.Facility.Get();
        if (!IsValid(Facility))
        {
            continue;
        }

        FFrontlineProductionQueueSaveData& Record = Result.AddDefaulted_GetRef();
        Record.FacilityLocation = Facility->GetActorLocation();
        Record.FacilityType = static_cast<uint8>(Facility->GetBuildingType());
        Record.UnitRole = static_cast<uint8>(Item.UnitRole);
        Record.AlloyCost = Item.AlloyCost;
        Record.EnergyCost = Item.EnergyCost;
        Record.DurationSeconds = Item.DurationSeconds;
        Record.ProgressSeconds = Item.ProgressSeconds;
    }
    return Result;
}

void UFrontlineProductionSubsystem::RestoreQueueState(
    const TArray<FFrontlineProductionQueueSaveData>& SavedItems)
{
    ProductionQueue.Reset();

    if (!GetWorld())
    {
        return;
    }

    TMap<TWeakObjectPtr<AFrontlineBuilding>, int32> QueueCounts;
    for (const FFrontlineProductionQueueSaveData& Record : SavedItems)
    {
        const EFrontlineBuildingType FacilityType = static_cast<EFrontlineBuildingType>(
            FMath::Min<uint8>(Record.FacilityType, static_cast<uint8>(EFrontlineBuildingType::TradeExchange)));

        AFrontlineBuilding* MatchingFacility = nullptr;
        float BestDistanceSquared = FMath::Square(25.0f);

        for (TActorIterator<AFrontlineBuilding> It(GetWorld()); It; ++It)
        {
            AFrontlineBuilding* Candidate = *It;
            if (!IsValid(Candidate) || Candidate->GetBuildingType() != FacilityType)
            {
                continue;
            }

            const float DistanceSquared = FVector::DistSquared(
                Candidate->GetActorLocation(),
                Record.FacilityLocation);
            if (DistanceSquared <= BestDistanceSquared)
            {
                MatchingFacility = Candidate;
                BestDistanceSquared = DistanceSquared;
            }
        }

        if (!IsValid(MatchingFacility))
        {
            continue;
        }

        int32& QueueCount = QueueCounts.FindOrAdd(MatchingFacility);
        if (QueueCount >= MaximumQueueItemsPerFacility)
        {
            continue;
        }

        FProductionItem Item;
        Item.Facility = MatchingFacility;
        Item.UnitRole = static_cast<EFrontlineUnitRole>(
            FMath::Min<uint8>(Record.UnitRole, static_cast<uint8>(EFrontlineUnitRole::Wraith)));
        Item.AlloyCost = FMath::Max<int64>(0, Record.AlloyCost);
        Item.EnergyCost = FMath::Max<int64>(0, Record.EnergyCost);
        Item.DurationSeconds = FMath::Max(0.5f, Record.DurationSeconds);
        Item.ProgressSeconds = FMath::Clamp(Record.ProgressSeconds, 0.0f, Item.DurationSeconds);
        ProductionQueue.Add(Item);
        ++QueueCount;
    }
}

float UFrontlineProductionSubsystem::GetCurrentProductionRateMultiplier() const
{
    const UWorld* World = GetWorld();
    if (!World)
    {
        return 1.0f;
    }

    const UFrontlineEconomySimulationSubsystem* EconomySimulation =
        World->GetSubsystem<UFrontlineEconomySimulationSubsystem>();
    const float PowerEfficiency = EconomySimulation
        ? EconomySimulation->GetPowerEfficiencyMultiplier()
        : 1.0f;

    const UFrontlineGeneralSubsystem* General =
        World->GetGameInstance()
            ? World->GetGameInstance()->GetSubsystem<UFrontlineGeneralSubsystem>()
            : nullptr;
    const float GeneralMultiplier = General
        ? General->GetProductionSpeedMultiplier()
        : 1.0f;

    const UFrontlinePlayerResearchSubsystem* Research =
        World->GetSubsystem<UFrontlinePlayerResearchSubsystem>();
    const float ResearchMultiplier = Research
        ? Research->GetUnitProductionSpeedMultiplier()
        : 1.0f;

    return FMath::Clamp(
        PowerEfficiency * GeneralMultiplier * ResearchMultiplier,
        0.25f,
        2.25f);
}

void UFrontlineProductionSubsystem::Tick(const float DeltaTime)
{
    if (DeltaTime <= 0.0f || ProductionQueue.IsEmpty() || !GetWorld())
    {
        return;
    }

    ProductionQueue.RemoveAll([](const FProductionItem& Item)
    {
        return !Item.Facility.IsValid();
    });

    const UFrontlineCapacitySubsystem* Capacity =
        GetWorld()->GetSubsystem<UFrontlineCapacitySubsystem>();
    const bool bArmyOverCapacity = Capacity &&
        Capacity->GetArmySupplyUsed() > Capacity->GetArmySupplyCapacity();

    const float ProductionRateMultiplier = GetCurrentProductionRateMultiplier();

    TArray<AFrontlineBuilding*> FacilitiesToProcess;
    for (const FProductionItem& Item : ProductionQueue)
    {
        if (AFrontlineBuilding* Facility = Item.Facility.Get())
        {
            FacilitiesToProcess.AddUnique(Facility);
        }
    }

    for (AFrontlineBuilding* Facility : FacilitiesToProcess)
    {
        if (bArmyOverCapacity)
        {
            continue;
        }

        if (!IsValid(Facility) ||
            !Facility->IsOperational() ||
            !Facility->IsConstructionComplete())
        {
            continue;
        }

        int32 FirstQueueIndex = INDEX_NONE;
        for (int32 Index = 0; Index < ProductionQueue.Num(); ++Index)
        {
            if (ProductionQueue[Index].Facility.Get() == Facility)
            {
                FirstQueueIndex = Index;
                break;
            }
        }

        if (FirstQueueIndex == INDEX_NONE)
        {
            continue;
        }

        FProductionItem& Item = ProductionQueue[FirstQueueIndex];
        Item.ProgressSeconds = FMath::Min(
            Item.DurationSeconds,
            Item.ProgressSeconds + DeltaTime * ProductionRateMultiplier);

        if (Item.ProgressSeconds >= Item.DurationSeconds &&
            SpawnCompletedUnit(Facility, Item.UnitRole))
        {
            ProductionQueue.RemoveAt(FirstQueueIndex);
        }
    }
}

bool UFrontlineProductionSubsystem::GetUnitRecipe(
    const EFrontlineBuildingType FacilityType,
    const EFrontlineUnitRole Role,
    int64& OutAlloyCost,
    int64& OutEnergyCost,
    float& OutDurationSeconds) const
{
    OutAlloyCost = 0;
    OutEnergyCost = 0;
    OutDurationSeconds = 0.0f;

    if (FacilityType == EFrontlineBuildingType::Workshop)
    {
        switch (Role)
        {
        case EFrontlineUnitRole::Surveyor:
            OutAlloyCost = 95; OutEnergyCost = 30; OutDurationSeconds = 5.0f; return true;
        case EFrontlineUnitRole::Engineer:
            OutAlloyCost = 140; OutEnergyCost = 65; OutDurationSeconds = 7.0f; return true;
        case EFrontlineUnitRole::Sentinel:
            OutAlloyCost = 190; OutEnergyCost = 100; OutDurationSeconds = 9.0f; return true;
        case EFrontlineUnitRole::Bulwark:
            OutAlloyCost = 300; OutEnergyCost = 165; OutDurationSeconds = 13.0f; return true;
        case EFrontlineUnitRole::Aegis:
            OutAlloyCost = 225; OutEnergyCost = 145; OutDurationSeconds = 11.0f; return true;
        case EFrontlineUnitRole::Vanguard:
            OutAlloyCost = 325; OutEnergyCost = 155; OutDurationSeconds = 16.0f; return true;
        case EFrontlineUnitRole::Skyguard:
            OutAlloyCost = 285; OutEnergyCost = 175; OutDurationSeconds = 15.0f; return true;
        default:
            return false;
        }
    }

    if (FacilityType == EFrontlineBuildingType::Hangar)
    {
        if (Role == EFrontlineUnitRole::Wraith)
        {
            OutAlloyCost = 420;
            OutEnergyCost = 260;
            OutDurationSeconds = 22.0f;
            return true;
        }
    }

    return false;
}

bool UFrontlineProductionSubsystem::SpawnCompletedUnit(
    AFrontlineBuilding* Facility,
    const EFrontlineUnitRole Role) const
{
    if (!IsValid(Facility) || !GetWorld())
    {
        return false;
    }

    FVector SpawnLocation =
        Facility->GetActorLocation() +
        Facility->GetActorForwardVector() * 520.0f;
    const float FacilityGroundZ = Facility->GetActorLocation().Z - Facility->GetModelHeight() * 0.5f;
    SpawnLocation.Z = FacilityGroundZ;

    AFrontlineUnit* Unit = nullptr;
    if (Role == EFrontlineUnitRole::Surveyor)
    {
        Unit = GetWorld()->SpawnActor<AFrontlineSurveyorUnit>(
            AFrontlineSurveyorUnit::StaticClass(),
            SpawnLocation,
            FRotator::ZeroRotator);
    }
    else
    {
        Unit = GetWorld()->SpawnActor<AFrontlineUnit>(
            AFrontlineUnit::StaticClass(),
            SpawnLocation,
            FRotator::ZeroRotator);
    }

    if (!IsValid(Unit))
    {
        return false;
    }

    Unit->SetFriendly(Facility->IsFriendly());
    Unit->SetUnitRole(Role);

    if (Facility->IsFriendly() && Facility->HasRallyPoint())
    {
        Unit->IssueMoveOrder(Facility->GetRallyPoint());
    }

    return true;
}
