#include "FrontlineEconomySimulationSubsystem.h"

#include "FrontlineBuilding.h"
#include "FrontlineEconomySubsystem.h"
#include "FrontlineRelayBeacon.h"
#include "FrontlineResourceDeposit.h"

#include "Engine/GameInstance.h"
#include "Engine/World.h"
#include "EngineUtils.h"

TStatId UFrontlineEconomySimulationSubsystem::GetStatId() const
{
    RETURN_QUICK_DECLARE_CYCLE_STAT(UFrontlineEconomySimulationSubsystem, STATGROUP_Tickables);
}

void UFrontlineEconomySimulationSubsystem::Tick(const float DeltaTime)
{
    if (DeltaTime <= 0.0f || !GetWorld())
    {
        return;
    }

    AccumulatedTime += DeltaTime;
    const float SafeInterval = FMath::Max(0.1f, SimulationIntervalSeconds);
    while (AccumulatedTime >= SafeInterval)
    {
        AccumulatedTime -= SafeInterval;
        SimulateOneSecond();
    }
}

void UFrontlineEconomySimulationSubsystem::SimulateOneSecond()
{
    UGameInstance* GameInstance = GetWorld() ? GetWorld()->GetGameInstance() : nullptr;
    UFrontlineEconomySubsystem* Economy =
        GameInstance ? GameInstance->GetSubsystem<UFrontlineEconomySubsystem>() : nullptr;

    if (!Economy || !GetWorld())
    {
        return;
    }

    int32 GeneratorCount = 0;
    int32 WarehouseCount = 0;
    int32 ExtractorCount = 0;
    int64 BuildingEnergyUpkeep = 0;

    for (TActorIterator<AFrontlineBuilding> It(GetWorld()); It; ++It)
    {
        const AFrontlineBuilding* Building = *It;
        if (!IsValid(Building) || !Building->IsFriendly() || !Building->IsConstructionComplete())
        {
            continue;
        }

        switch (Building->GetBuildingType())
        {
        case EFrontlineBuildingType::CommandHub:
            BuildingEnergyUpkeep += 2;
            break;
        case EFrontlineBuildingType::Workshop:
            BuildingEnergyUpkeep += 2;
            break;
        case EFrontlineBuildingType::Generator:
            ++GeneratorCount;
            BuildingEnergyUpkeep += 1;
            break;
        case EFrontlineBuildingType::Extractor:
            ++ExtractorCount;
            BuildingEnergyUpkeep += 2;
            break;
        case EFrontlineBuildingType::RelayBeacon:
            BuildingEnergyUpkeep += 1;
            break;
        case EFrontlineBuildingType::Bastion:
            BuildingEnergyUpkeep += 1;
            break;
        case EFrontlineBuildingType::ResearchLab:
            BuildingEnergyUpkeep += 2;
            break;
        case EFrontlineBuildingType::Hangar:
            BuildingEnergyUpkeep += 3;
            break;
        case EFrontlineBuildingType::Warehouse:
            ++WarehouseCount;
            BuildingEnergyUpkeep += 1;
            break;
        case EFrontlineBuildingType::TradeExchange:
            BuildingEnergyUpkeep += 1;
            break;
        default:
            break;
        }
    }

    const int64 NewAlloyCapacity =
        BaseAlloyCapacity + static_cast<int64>(WarehouseCount) * WarehouseAlloyCapacityBonus;
    const int64 NewEnergyCapacity =
        BaseEnergyCapacity + static_cast<int64>(WarehouseCount) * WarehouseEnergyCapacityBonus;

    Economy->SetStorageCapacity(EFrontlineResource::Alloy, NewAlloyCapacity);
    Economy->SetStorageCapacity(EFrontlineResource::Energy, NewEnergyCapacity);

    FractionalEnergyIncome += GeneratorEnergyPerSecond * static_cast<float>(GeneratorCount);
    const int64 GrossEnergyProduction = static_cast<int64>(FractionalEnergyIncome);
    FractionalEnergyIncome -= static_cast<float>(GrossEnergyProduction);

    LastEnergyProduction = GrossEnergyProduction;
    LastEnergyUpkeep = BuildingEnergyUpkeep;

    // Generators produce first; all other facilities draw upkeep afterwards.
    Economy->AddResource(EFrontlineResource::Energy, GrossEnergyProduction);
    if (BuildingEnergyUpkeep > 0)
    {
        FText IgnoredFailure;
        Economy->TrySpendResource(EFrontlineResource::Energy, BuildingEnergyUpkeep, IgnoredFailure);
    }

    LastAlloyExtracted = 0;

    // Assign each completed Extractor to its nearest finite deposit. This
    // prevents one Extractor from producing from multiple overlapping fields.
    TMap<AFrontlineResourceDeposit*, int32> ExtractorsByDeposit;
    for (TActorIterator<AFrontlineBuilding> BuildingIt(GetWorld()); BuildingIt; ++BuildingIt)
    {
        const AFrontlineBuilding* Building = *BuildingIt;
        if (!IsValid(Building) ||
            !Building->IsFriendly() ||
            !Building->IsConstructionComplete() ||
            Building->GetBuildingType() != EFrontlineBuildingType::Extractor)
        {
            continue;
        }

        AFrontlineResourceDeposit* NearestDeposit = nullptr;
        float BestDistanceSquared = FMath::Square(2200.0f);
        for (TActorIterator<AFrontlineResourceDeposit> DepositIt(GetWorld()); DepositIt; ++DepositIt)
        {
            AFrontlineResourceDeposit* Deposit = *DepositIt;
            if (!IsValid(Deposit) || Deposit->IsDepleted())
            {
                continue;
            }

            const float DistanceSquared = FVector::DistSquared2D(
                Building->GetActorLocation(),
                Deposit->GetActorLocation());
            if (DistanceSquared < BestDistanceSquared)
            {
                BestDistanceSquared = DistanceSquared;
                NearestDeposit = Deposit;
            }
        }

        if (IsValid(NearestDeposit))
        {
            ExtractorsByDeposit.FindOrAdd(NearestDeposit)++;
        }
    }

    bPowerShortage = Economy->GetBalance(EFrontlineResource::Energy) < BuildingEnergyUpkeep;
    if (bPowerShortage)
    {
        const int64 AvailableEnergy = Economy->GetBalance(EFrontlineResource::Energy);
        if (AvailableEnergy > 0)
        {
            FText IgnoredFailure;
            Economy->TrySpendResource(EFrontlineResource::Energy, AvailableEnergy, IgnoredFailure);
        }
    }

    if (!bPowerShortage && Economy->GetAvailableStorage(EFrontlineResource::Alloy) > 0)
    {
        FractionalAlloyIncome += ExtractorAlloyPerSecond * static_cast<float>(ExtractorCount);
        const int64 PotentialAlloy = static_cast<int64>(FractionalAlloyIncome);
        int64 StorageRemaining = Economy->GetAvailableStorage(EFrontlineResource::Alloy);

        for (const TPair<AFrontlineResourceDeposit*, int32>& Entry : ExtractorsByDeposit)
        {
            AFrontlineResourceDeposit* Deposit = Entry.Key;
            const int32 NearbyExtractorCount = Entry.Value;
            if (!IsValid(Deposit) || NearbyExtractorCount <= 0 || StorageRemaining <= 0)
            {
                continue;
            }

            const int64 PerFieldRate = FMath::Max<int64>(
                1,
                static_cast<int64>(ExtractorAlloyPerSecond * static_cast<float>(NearbyExtractorCount)));
            const int64 DepositRequest = FMath::Min<int64>(PotentialAlloy - LastAlloyExtracted, PerFieldRate);
            if (DepositRequest <= 0)
            {
                break;
            }

            const int64 Taken = Deposit->TakeAlloy(DepositRequest);
            const int64 Accepted = Economy->AddResource(EFrontlineResource::Alloy, Taken);
            LastAlloyExtracted += Accepted;
            StorageRemaining -= Accepted;

            if (Accepted < Taken)
            {
                Deposit->RestoreRemainingAlloy(Deposit->GetRemainingAlloy() + (Taken - Accepted));
                break;
            }
        }

        // Carry only the fractional remainder. Unavailable capacity or a depleted
        // reserve never accumulates into a hidden future resource grant.
        FractionalAlloyIncome -= FMath::FloorToFloat(FractionalAlloyIncome);
    }
    else
    {
        FractionalAlloyIncome -= FMath::FloorToFloat(FractionalAlloyIncome);
    }

    LastRelayIncome = 0;
    int32 FriendlyOwnedRelays = 0;
    for (TActorIterator<AFrontlineRelayBeacon> It(GetWorld()); It; ++It)
    {
        const AFrontlineRelayBeacon* Relay = *It;
        if (IsValid(Relay) &&
            Relay->GetOwnerTeam() == EFrontlineRelayOwner::Friendly &&
            !Relay->IsContested())
        {
            ++FriendlyOwnedRelays;
        }
    }

    FractionalRelayCredits += FriendlyRelayCreditsPerSecond * static_cast<float>(FriendlyOwnedRelays);
    LastRelayIncome = static_cast<int64>(FractionalRelayCredits);
    FractionalRelayCredits -= static_cast<float>(LastRelayIncome);

    if (LastRelayIncome > 0)
    {
        Economy->AddResource(EFrontlineResource::Credits, LastRelayIncome);
    }
}
