#include "FrontlineEconomySimulationSubsystem.h"

#include "FrontlineBuilding.h"
#include "FrontlineEconomySubsystem.h"
#include "FrontlinePlayerResearchSubsystem.h"
#include "FrontlineRelayBeacon.h"
#include "FrontlineResourceDeposit.h"
#include "FrontlineUnit.h"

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

    const UFrontlinePlayerResearchSubsystem* Research =
        GetWorld()->GetSubsystem<UFrontlinePlayerResearchSubsystem>();

    int32 GeneratorCount = 0;
    int32 WarehouseCount = 0;
    int32 ExtractorCount = 0;
    int32 TradeExchangeCount = 0;
    float BuildingEnergyUpkeep = 0.0f;
    float UnitEnergyUpkeep = 0.0f;

    for (TActorIterator<AFrontlineBuilding> It(GetWorld()); It; ++It)
    {
        const AFrontlineBuilding* Building = *It;
        if (!IsValid(Building) || !Building->IsFriendly() || !Building->IsOperational() || !Building->IsConstructionComplete())
        {
            continue;
        }

        switch (Building->GetBuildingType())
        {
        case EFrontlineBuildingType::CommandHub:
            BuildingEnergyUpkeep += 0.20f;
            break;
        case EFrontlineBuildingType::Workshop:
            BuildingEnergyUpkeep += 0.70f;
            break;
        case EFrontlineBuildingType::Generator:
            ++GeneratorCount;
            BuildingEnergyUpkeep += 0.12f;
            break;
        case EFrontlineBuildingType::Extractor:
            ++ExtractorCount;
            BuildingEnergyUpkeep += 0.42f;
            break;
        case EFrontlineBuildingType::RelayBeacon:
            BuildingEnergyUpkeep += 0.18f;
            break;
        case EFrontlineBuildingType::Bastion:
            BuildingEnergyUpkeep += 0.65f;
            break;
        case EFrontlineBuildingType::ResearchLab:
            BuildingEnergyUpkeep += 0.72f;
            break;
        case EFrontlineBuildingType::Hangar:
            BuildingEnergyUpkeep += 0.95f;
            break;
        case EFrontlineBuildingType::Warehouse:
            ++WarehouseCount;
            BuildingEnergyUpkeep += 0.28f;
            break;
        case EFrontlineBuildingType::TradeExchange:
            ++TradeExchangeCount;
            BuildingEnergyUpkeep += 0.24f;
            break;
        default:
            break;
        }
    }

    for (TActorIterator<AFrontlineUnit> It(GetWorld()); It; ++It)
    {
        const AFrontlineUnit* Unit = *It;
        if (!IsValid(Unit) || !Unit->IsFriendly())
        {
            continue;
        }

        switch (Unit->GetUnitRole())
        {
        case EFrontlineUnitRole::Surveyor: UnitEnergyUpkeep += 0.08f; break;
        case EFrontlineUnitRole::Engineer: UnitEnergyUpkeep += 0.12f; break;
        case EFrontlineUnitRole::Sentinel: UnitEnergyUpkeep += 0.28f; break;
        case EFrontlineUnitRole::Bulwark: UnitEnergyUpkeep += 0.58f; break;
        case EFrontlineUnitRole::Aegis: UnitEnergyUpkeep += 0.32f; break;
        case EFrontlineUnitRole::Vanguard: UnitEnergyUpkeep += 0.48f; break;
        case EFrontlineUnitRole::Skyguard: UnitEnergyUpkeep += 0.42f; break;
        case EFrontlineUnitRole::Wraith: UnitEnergyUpkeep += 0.68f; break;
        default: break;
        }
    }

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

    const int64 NewAlloyCapacity =
        BaseAlloyCapacity + static_cast<int64>(WarehouseCount) * WarehouseAlloyCapacityBonus;
    const int64 NewEnergyCapacity =
        BaseEnergyCapacity + static_cast<int64>(WarehouseCount) * WarehouseEnergyCapacityBonus;

    Economy->SetStorageCapacity(EFrontlineResource::Alloy, NewAlloyCapacity);
    Economy->SetStorageCapacity(EFrontlineResource::Energy, NewEnergyCapacity);

    LastPowerOutputPerSecond = BaseEnergyIncomePerSecond +
        GeneratorEnergyPerSecond * static_cast<float>(GeneratorCount) +
        FriendlyRelayEnergyPerSecond * static_cast<float>(FriendlyOwnedRelays);
    const float PowerDemandMultiplier = Research
        ? Research->GetPowerDemandMultiplier()
        : 1.0f;
    LastPowerDemandPerSecond = (BuildingEnergyUpkeep + UnitEnergyUpkeep) * PowerDemandMultiplier;
    bPowerShortage = LastPowerOutputPerSecond + KINDA_SMALL_NUMBER < LastPowerDemandPerSecond;

    FractionalEnergyIncome += LastPowerOutputPerSecond;
    const int64 GrossEnergyProduction = static_cast<int64>(FractionalEnergyIncome);
    FractionalEnergyIncome -= static_cast<float>(GrossEnergyProduction);

    FractionalEnergyUpkeep += LastPowerDemandPerSecond;
    const int64 EnergyUpkeepDue = static_cast<int64>(FMath::FloorToInt(FractionalEnergyUpkeep));
    FractionalEnergyUpkeep -= static_cast<float>(EnergyUpkeepDue);

    LastEnergyProduction = GrossEnergyProduction;
    LastEnergyUpkeep = EnergyUpkeepDue;

    // Passive income, Generators and controlled Relays produce before upkeep is paid.
    Economy->AddResource(EFrontlineResource::Energy, GrossEnergyProduction);
    const int64 AvailableEnergy = Economy->GetBalance(EFrontlineResource::Energy);
    bPowerShortage = bPowerShortage || AvailableEnergy < EnergyUpkeepDue;

    const int64 ActualUpkeepPaid = FMath::Min(AvailableEnergy, EnergyUpkeepDue);
    if (ActualUpkeepPaid > 0)
    {
        FText IgnoredFailure;
        Economy->TrySpendResource(EFrontlineResource::Energy, ActualUpkeepPaid, IgnoredFailure);
    }

    LastAlloyExtracted = 0;

    FractionalPassiveAlloyIncome += BaseAlloyIncomePerSecond;
    const int64 PassiveAlloy = static_cast<int64>(FMath::FloorToInt(FractionalPassiveAlloyIncome));
    FractionalPassiveAlloyIncome -= static_cast<float>(PassiveAlloy);
    Economy->AddResource(EFrontlineResource::Alloy, PassiveAlloy);

    FractionalRelayAlloyIncome += FriendlyRelayAlloyPerSecond * static_cast<float>(FriendlyOwnedRelays);
    LastRelayAlloyIncome = static_cast<int64>(FMath::FloorToInt(FractionalRelayAlloyIncome));
    FractionalRelayAlloyIncome -= static_cast<float>(LastRelayAlloyIncome);
    if (LastRelayAlloyIncome > 0)
    {
        Economy->AddResource(EFrontlineResource::Alloy, LastRelayAlloyIncome);
    }

    LastRelayEnergyIncome = static_cast<int64>(FMath::FloorToInt(
        FriendlyRelayEnergyPerSecond * static_cast<float>(FriendlyOwnedRelays)));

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

    if (Economy->GetAvailableStorage(EFrontlineResource::Alloy) > 0)
    {
        const float ExtractorYieldMultiplier = Research
            ? Research->GetAlloyYieldMultiplier()
            : 1.0f;
        FractionalAlloyIncome += ExtractorAlloyPerSecond *
            static_cast<float>(ExtractorCount) * ExtractorYieldMultiplier;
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
                static_cast<int64>(ExtractorAlloyPerSecond *
                    static_cast<float>(NearbyExtractorCount) * ExtractorYieldMultiplier));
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
        FractionalAlloyIncome = FMath::Fmod(FractionalAlloyIncome, 1.0f);
    }
    else
    {
        FractionalAlloyIncome -= FMath::FloorToFloat(FractionalAlloyIncome);
    }


    LastAutomaticMarketSale = 0;
    if (TradeExchangeCount > 0 && !bTrainingMode)
    {
        AutomaticSellTimer += FMath::Max(0.1f, SimulationIntervalSeconds);
        if (AutomaticSellTimer >= FMath::Max(1.0f, AutomaticSellIntervalSeconds))
        {
            AutomaticSellTimer = 0.0f;
            const int64 SurplusAlloy = Economy->GetBalance(EFrontlineResource::Alloy) - AutomaticSellAlloyReserve;
            constexpr int64 TradeLotSize = 100;
            const int32 AffordableLots = SurplusAlloy > 0
                ? static_cast<int32>(FMath::Min<int64>(SurplusAlloy / TradeLotSize, AutomaticSellLotsPerInterval))
                : 0;

            if (AffordableLots > 0)
            {
                FText IgnoredFailure;
                if (Economy->TrySellResource(EFrontlineResource::Alloy, AffordableLots, IgnoredFailure))
                {
                    LastAutomaticMarketSale = static_cast<int64>(AffordableLots) * TradeLotSize;
                }
            }
        }
    }
}
