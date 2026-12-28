#include "FrontlineRivalEconomySubsystem.h"

#include "FrontlineBuildSubsystem.h"
#include "FrontlineResourceDeposit.h"
#include "FrontlineSurveyorUnit.h"

#include "Engine/World.h"
#include "EngineUtils.h"

namespace FrontlineRivalEconomy
{
    constexpr float GridCellSize = 300.0f;
    constexpr float GroundHeight = -55.0f;
    constexpr float PassiveCreditsPerSecond = 0.55f;
    constexpr float PassiveAlloyPerSecond = 0.85f;
    constexpr float PassiveEnergyPerSecond = 1.25f;
    constexpr float ExtractorAlloyPerSecond = 3.2f;
    constexpr float GeneratorEnergyPerSecond = 4.8f;
    constexpr float TradeCreditsPerSecond = 0.45f;
    constexpr float ConstructionDecisionSeconds = 18.0f;

    const FVector CandidateOffsets[] =
    {
        FVector(2200.0f, 0.0f, 0.0f),
        FVector(-2200.0f, 0.0f, 0.0f),
        FVector(0.0f, 2200.0f, 0.0f),
        FVector(0.0f, -2200.0f, 0.0f),
        FVector(2600.0f, 1800.0f, 0.0f),
        FVector(-2600.0f, 1800.0f, 0.0f),
        FVector(2600.0f, -1800.0f, 0.0f),
        FVector(-2600.0f, -1800.0f, 0.0f),
        FVector(4000.0f, 0.0f, 0.0f),
        FVector(-4000.0f, 0.0f, 0.0f),
        FVector(0.0f, 4000.0f, 0.0f),
        FVector(0.0f, -4000.0f, 0.0f)
    };
}

void UFrontlineRivalEconomySubsystem::Initialize(FSubsystemCollectionBase& Collection)
{
    Super::Initialize(Collection);
    TickAccumulator = 0.0f;
    BuildTimer = 0.0f;
    BuildCooldownSeconds = 7.0f;
    LogisticsProductionTimer = 12.0f;
    bPowerShortage = false;
    CachedBuildingCount = CountRivalBuildings();
    FractionalCreditsIncome = 0.0f;
    FractionalAlloyIncome = 0.0f;
    FractionalEnergyBalance = 0.0f;
}

TStatId UFrontlineRivalEconomySubsystem::GetStatId() const
{
    RETURN_QUICK_DECLARE_CYCLE_STAT(UFrontlineRivalEconomySubsystem, STATGROUP_Tickables);
}

void UFrontlineRivalEconomySubsystem::Tick(const float DeltaTime)
{
    if (DeltaTime <= 0.0f || !GetWorld())
    {
        return;
    }

    TickAccumulator += DeltaTime;
    BuildTimer += DeltaTime;
    LogisticsProductionTimer += DeltaTime;

    while (TickAccumulator >= 1.0f)
    {
        TickAccumulator -= 1.0f;
        SimulateOneSecond();
    }

    const float AutomationCooldownMultiplier =
        FMath::Pow(0.90f, static_cast<float>(IndustrialAutomationResearchLevel));
    const float EffectiveBuildCooldown =
        BuildCooldownSeconds * AutomationCooldownMultiplier;

    if (BuildTimer >= EffectiveBuildCooldown)
    {
        BuildTimer = 0.0f;
        TryExpandRivalBase();
    }

    if (LogisticsProductionTimer >= 20.0f)
    {
        LogisticsProductionTimer = 0.0f;
        TryProduceRivalSurveyor();
    }
}

void UFrontlineRivalEconomySubsystem::ConfigureDifficulty(
    const EFrontlineDifficulty InDifficulty,
    const bool bResetLedger)
{
    DifficultyId = InDifficulty;

    switch (DifficultyId)
    {
    case EFrontlineDifficulty::Casual:
        IncomeMultiplier = 0.78f;
        BuildCooldownSeconds = 28.0f;
        BaseMaximumSurveyorCount = 1;
        MaximumSurveyorCount = BaseMaximumSurveyorCount + LogisticsResearchLevel;
        if (bResetLedger)
        {
            Credits = 1400;
            Alloy = 520;
            Energy = 420;
            RivalResearchPoints = 0.0f;
            AlloyRefinementResearchLevel = 0;
            PowerManagementResearchLevel = 0;
            LogisticsResearchLevel = 0;
            IndustrialAutomationResearchLevel = 0;
            MaximumSurveyorCount = BaseMaximumSurveyorCount;
        }
        break;

    case EFrontlineDifficulty::Veteran:
        IncomeMultiplier = 1.22f;
        BuildCooldownSeconds = 14.0f;
        BaseMaximumSurveyorCount = 3;
        MaximumSurveyorCount = BaseMaximumSurveyorCount + LogisticsResearchLevel;
        if (bResetLedger)
        {
            Credits = 2200;
            Alloy = 900;
            Energy = 700;
            RivalResearchPoints = 0.0f;
            AlloyRefinementResearchLevel = 0;
            PowerManagementResearchLevel = 0;
            LogisticsResearchLevel = 0;
            IndustrialAutomationResearchLevel = 0;
            MaximumSurveyorCount = BaseMaximumSurveyorCount;
        }
        break;

    case EFrontlineDifficulty::Standard:
    default:
        IncomeMultiplier = 1.0f;
        BuildCooldownSeconds = 20.0f;
        BaseMaximumSurveyorCount = 2;
        MaximumSurveyorCount = BaseMaximumSurveyorCount + LogisticsResearchLevel;
        if (bResetLedger)
        {
            Credits = 1800;
            Alloy = 720;
            Energy = 520;
            RivalResearchPoints = 0.0f;
            AlloyRefinementResearchLevel = 0;
            PowerManagementResearchLevel = 0;
            LogisticsResearchLevel = 0;
            IndustrialAutomationResearchLevel = 0;
            MaximumSurveyorCount = BaseMaximumSurveyorCount;
        }
        break;
    }
}

void UFrontlineRivalEconomySubsystem::RestoreResearchState(
    const float InResearchPoints,
    const int32 InAlloyRefinementLevel,
    const int32 InPowerManagementLevel,
    const int32 InLogisticsResearchLevel,
    const int32 InIndustrialAutomationLevel)
{
    RivalResearchPoints = FMath::Clamp(InResearchPoints, 0.0f, 500.0f);
    AlloyRefinementResearchLevel = FMath::Clamp(InAlloyRefinementLevel, 0, 2);
    PowerManagementResearchLevel = FMath::Clamp(InPowerManagementLevel, 0, 2);
    LogisticsResearchLevel = FMath::Clamp(InLogisticsResearchLevel, 0, 1);
    IndustrialAutomationResearchLevel = FMath::Clamp(InIndustrialAutomationLevel, 0, 2);
    MaximumSurveyorCount = BaseMaximumSurveyorCount + LogisticsResearchLevel;
}

void UFrontlineRivalEconomySubsystem::RestoreEconomyState(
    const int64 InCredits,
    const int64 InAlloy,
    const int64 InEnergy,
    const float InFractionalCreditsIncome,
    const float InFractionalAlloyIncome,
    const float InFractionalEnergyBalance)
{
    Credits = FMath::Clamp<int64>(InCredits, 0, MaximumCredits);
    Alloy = FMath::Clamp<int64>(InAlloy, 0, MaximumResourceStorage);
    Energy = FMath::Clamp<int64>(InEnergy, 0, MaximumResourceStorage);
    FractionalCreditsIncome = FMath::Clamp(InFractionalCreditsIncome, 0.0f, 0.999f);
    FractionalAlloyIncome = FMath::Clamp(InFractionalAlloyIncome, 0.0f, 0.999f);
    FractionalEnergyBalance = FMath::Clamp(InFractionalEnergyBalance, -0.999f, 0.999f);
}

AFrontlineBuilding* UFrontlineRivalEconomySubsystem::FindRivalCommandHub() const
{
    if (!GetWorld())
    {
        return nullptr;
    }

    for (TActorIterator<AFrontlineBuilding> It(GetWorld()); It; ++It)
    {
        AFrontlineBuilding* Building = *It;
        if (IsValid(Building) &&
            !Building->IsFriendly() &&
            !Building->IsPlacementPreview() &&
            Building->GetBuildingType() == EFrontlineBuildingType::CommandHub &&
            Building->IsOperational() &&
            Building->IsConstructionComplete())
        {
            return Building;
        }
    }

    return nullptr;
}

int32 UFrontlineRivalEconomySubsystem::CountRivalBuildings(
    const EFrontlineBuildingType Type) const
{
    int32 Count = 0;
    if (!GetWorld())
    {
        return Count;
    }

    for (TActorIterator<AFrontlineBuilding> It(GetWorld()); It; ++It)
    {
        const AFrontlineBuilding* Building = *It;
        if (IsValid(Building) &&
            !Building->IsFriendly() &&
            !Building->IsPlacementPreview() &&
            Building->GetBuildingType() == Type)
        {
            ++Count;
        }
    }

    return Count;
}

int32 UFrontlineRivalEconomySubsystem::CountRivalBuildings() const
{
    int32 Count = 0;
    if (!GetWorld())
    {
        return Count;
    }

    for (TActorIterator<AFrontlineBuilding> It(GetWorld()); It; ++It)
    {
        const AFrontlineBuilding* Building = *It;
        if (IsValid(Building) &&
            !Building->IsFriendly() &&
            !Building->IsPlacementPreview())
        {
            ++Count;
        }
    }

    return Count;
}

int32 UFrontlineRivalEconomySubsystem::GetFacilityLimit(
    const EFrontlineBuildingType Type) const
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

EFrontlineBuildingType UFrontlineRivalEconomySubsystem::ChooseNextFacility() const
{
    const int32 Count = CountRivalBuildings();
    if (Count >= 24)
    {
        return EFrontlineBuildingType::CommandHub;
    }

    const int32 Generators = CountRivalBuildings(EFrontlineBuildingType::Generator);
    const int32 Extractors = CountRivalBuildings(EFrontlineBuildingType::Extractor);
    const int32 Workshops = CountRivalBuildings(EFrontlineBuildingType::Workshop);
    const int32 Warehouses = CountRivalBuildings(EFrontlineBuildingType::Warehouse);
    const int32 ResearchLabs = CountRivalBuildings(EFrontlineBuildingType::ResearchLab);
    const int32 Hangars = CountRivalBuildings(EFrontlineBuildingType::Hangar);
    const int32 Exchanges = CountRivalBuildings(EFrontlineBuildingType::TradeExchange);
    const int32 Bastions = CountRivalBuildings(EFrontlineBuildingType::Bastion);

    if (Generators < 1) return EFrontlineBuildingType::Generator;
    if (Extractors < 1) return EFrontlineBuildingType::Extractor;
    if (Warehouses < 1) return EFrontlineBuildingType::Warehouse;
    if (Workshops < 1) return EFrontlineBuildingType::Workshop;
    if (ResearchLabs < 1 && Workshops > 0) return EFrontlineBuildingType::ResearchLab;
    if (Extractors < 2) return EFrontlineBuildingType::Extractor;
    if (Generators < 2) return EFrontlineBuildingType::Generator;
    if (Hangars < 1 && ResearchLabs > 0) return EFrontlineBuildingType::Hangar;
    if (Exchanges < 1) return EFrontlineBuildingType::TradeExchange;
    if (Bastions < 2) return EFrontlineBuildingType::Bastion;
    if (Warehouses < 2) return EFrontlineBuildingType::Warehouse;
    if (Workshops < 2) return EFrontlineBuildingType::Workshop;
    return EFrontlineBuildingType::CommandHub;
}

int64 UFrontlineRivalEconomySubsystem::GetCreditsCost(
    const FFrontlineBuildingPlan& Plan) const
{
    const double Cost = 90.0 +
        static_cast<double>(Plan.AlloyCost) * 0.42 +
        static_cast<double>(Plan.EnergyCost) * 0.28;
    return FMath::Max<int64>(100, FMath::CeilToInt(static_cast<float>(Cost)));
}


int64 UFrontlineRivalEconomySubsystem::GetAvailableAlloyStorage() const
{
    const int64 Capacity = FMath::Min<int64>(
        5000 + static_cast<int64>(CountRivalBuildings(EFrontlineBuildingType::Warehouse)) * 1600,
        12000);
    return FMath::Max<int64>(0, Capacity - Alloy);
}

int64 UFrontlineRivalEconomySubsystem::AddRivalAlloy(const int64 RequestedAmount)
{
    if (RequestedAmount <= 0)
    {
        return 0;
    }

    const int64 Accepted = FMath::Min(RequestedAmount, GetAvailableAlloyStorage());
    Alloy += Accepted;
    return Accepted;
}

AFrontlineBuilding* UFrontlineRivalEconomySubsystem::FindRivalWorkshop() const
{
    if (!GetWorld())
    {
        return nullptr;
    }

    for (TActorIterator<AFrontlineBuilding> It(GetWorld()); It; ++It)
    {
        AFrontlineBuilding* Building = *It;
        if (IsValid(Building) &&
            !Building->IsFriendly() &&
            Building->GetBuildingType() == EFrontlineBuildingType::Workshop &&
            Building->IsOperational() &&
            Building->IsConstructionComplete())
        {
            return Building;
        }
    }

    return nullptr;
}

AFrontlineResourceDeposit* UFrontlineRivalEconomySubsystem::FindNearestRivalDeposit(
    const FVector& Origin) const
{
    AFrontlineResourceDeposit* BestDeposit = nullptr;
    float BestDistanceSquared = TNumericLimits<float>::Max();

    if (!GetWorld())
    {
        return nullptr;
    }

    for (TActorIterator<AFrontlineResourceDeposit> It(GetWorld()); It; ++It)
    {
        AFrontlineResourceDeposit* Deposit = *It;
        if (!IsValid(Deposit) || Deposit->IsDepleted())
        {
            continue;
        }

        const float DistanceSquared = FVector::DistSquared2D(Origin, Deposit->GetActorLocation());
        if (DistanceSquared < BestDistanceSquared)
        {
            BestDistanceSquared = DistanceSquared;
            BestDeposit = Deposit;
        }
    }

    return BestDeposit;
}

int32 UFrontlineRivalEconomySubsystem::GetRivalSurveyorCount() const
{
    int32 Count = 0;
    if (!GetWorld())
    {
        return Count;
    }

    for (TActorIterator<AFrontlineSurveyorUnit> It(GetWorld()); It; ++It)
    {
        const AFrontlineSurveyorUnit* Surveyor = *It;
        if (IsValid(Surveyor) && !Surveyor->IsFriendly() && Surveyor->IsOperational())
        {
            ++Count;
        }
    }

    return Count;
}

void UFrontlineRivalEconomySubsystem::TryProduceRivalSurveyor()
{
    // Existing rival logistics actors can work as soon as the Command Hub is
    // operational; only creating an additional Surveyor requires a Workshop.
    AFrontlineBuilding* CommandHub = FindRivalCommandHub();
    if (!IsValid(CommandHub) || GetAvailableAlloyStorage() <= 0)
    {
        return;
    }

    AFrontlineResourceDeposit* Deposit = FindNearestRivalDeposit(CommandHub->GetActorLocation());
    if (!IsValid(Deposit))
    {
        return;
    }

    // Reassign existing idle logistics units after a load or depleted deposit.
    for (TActorIterator<AFrontlineSurveyorUnit> It(GetWorld()); It; ++It)
    {
        AFrontlineSurveyorUnit* Existing = *It;
        if (IsValid(Existing) &&
            !Existing->IsFriendly() &&
            Existing->IsOperational() &&
            Existing->GetCargoAlloy() <= 0 &&
            Existing->GetLogisticsState() == EFrontlineLogisticsState::Idle)
        {
            Existing->BeginSupplyRun(Deposit);
        }
    }

    if (GetRivalSurveyorCount() >= MaximumSurveyorCount)
    {
        return;
    }

    AFrontlineBuilding* Workshop = FindRivalWorkshop();
    if (!IsValid(Workshop))
    {
        return;
    }

    constexpr int64 CreditsCost = 85;
    constexpr int64 AlloyCost = 95;
    constexpr int64 EnergyCost = 30;
    if (Credits < CreditsCost || Alloy < AlloyCost || Energy < EnergyCost)
    {
        return;
    }

    FVector SpawnLocation = Workshop->GetActorLocation() +
        Workshop->GetActorForwardVector() * 680.0f;
    SpawnLocation.Z = FrontlineRivalEconomy::GroundHeight;

    AFrontlineSurveyorUnit* Surveyor = GetWorld()->SpawnActor<AFrontlineSurveyorUnit>(
        AFrontlineSurveyorUnit::StaticClass(),
        SpawnLocation,
        FRotator::ZeroRotator);

    if (!IsValid(Surveyor))
    {
        return;
    }

    Surveyor->SetFriendly(false);
    Surveyor->SetUnitRole(EFrontlineUnitRole::Surveyor);
    if (!Surveyor->BeginSupplyRun(Deposit))
    {
        Surveyor->Destroy();
        return;
    }

    Credits -= CreditsCost;
    Alloy -= AlloyCost;
    Energy -= EnergyCost;
}

void UFrontlineRivalEconomySubsystem::SimulateOneSecond()
{
    CachedBuildingCount = CountRivalBuildings();

    AFrontlineBuilding* CommandHub = FindRivalCommandHub();
    if (!IsValid(CommandHub))
    {
        bPowerShortage = false;
        return;
    }

    int32 GeneratorCount = 0;
    int32 ExtractorCount = 0;
    int32 TradeExchangeCount = 0;
    int32 WarehouseCount = 0;
    int32 ResearchLabCount = 0;
    float BuildingEnergyDemand = 0.12f;

    for (TActorIterator<AFrontlineBuilding> It(GetWorld()); It; ++It)
    {
        const AFrontlineBuilding* Building = *It;
        if (!IsValid(Building) ||
            Building->IsFriendly() ||
            Building->IsPlacementPreview() ||
            !Building->IsOperational() ||
            !Building->IsConstructionComplete())
        {
            continue;
        }

        switch (Building->GetBuildingType())
        {
        case EFrontlineBuildingType::CommandHub:
            BuildingEnergyDemand += 0.12f;
            break;
        case EFrontlineBuildingType::Generator:
            ++GeneratorCount;
            BuildingEnergyDemand += 0.12f;
            break;
        case EFrontlineBuildingType::Extractor:
            ++ExtractorCount;
            BuildingEnergyDemand += 0.42f;
            break;
        case EFrontlineBuildingType::Workshop:
            BuildingEnergyDemand += 0.70f;
            break;
        case EFrontlineBuildingType::RelayBeacon:
            BuildingEnergyDemand += 0.18f;
            break;
        case EFrontlineBuildingType::Bastion:
            BuildingEnergyDemand += 0.65f;
            break;
        case EFrontlineBuildingType::ResearchLab:
            ++ResearchLabCount;
            BuildingEnergyDemand += 0.72f;
            break;
        case EFrontlineBuildingType::Hangar:
            BuildingEnergyDemand += 0.95f;
            break;
        case EFrontlineBuildingType::Warehouse:
            ++WarehouseCount;
            BuildingEnergyDemand += 0.28f;
            break;
        case EFrontlineBuildingType::TradeExchange:
            ++TradeExchangeCount;
            BuildingEnergyDemand += 0.24f;
            break;
        default:
            break;
        }
    }

    int32 RivalUnitCount = 0;
    for (TActorIterator<AFrontlineUnit> It(GetWorld()); It; ++It)
    {
        const AFrontlineUnit* Unit = *It;
        if (IsValid(Unit) && !Unit->IsFriendly() && Unit->IsOperational())
        {
            ++RivalUnitCount;
        }
    }
    const float UnitEnergyDemand = static_cast<float>(RivalUnitCount) * 0.14f;

    const float EnergyOutput = (
        FrontlineRivalEconomy::PassiveEnergyPerSecond +
        static_cast<float>(GeneratorCount) * FrontlineRivalEconomy::GeneratorEnergyPerSecond) * IncomeMultiplier;
    const float EnergyDemand =
        (BuildingEnergyDemand + UnitEnergyDemand) *
        FMath::Clamp(
            1.0f - 0.08f * static_cast<float>(PowerManagementResearchLevel),
            0.70f,
            1.0f);

    // Stored energy buffers a temporary deficit. The fractional balance is
    // retained so 0.4 energy/s drains correctly instead of rounding to zero.
    FractionalEnergyBalance += EnergyOutput - EnergyDemand;
    const int32 WholeEnergyDelta = FMath::TruncToInt(FractionalEnergyBalance);
    FractionalEnergyBalance -= static_cast<float>(WholeEnergyDelta);

    if (WholeEnergyDelta >= 0)
    {
        Energy = FMath::Min<int64>(
            MaximumResourceStorage,
            Energy + static_cast<int64>(WholeEnergyDelta));
    }
    else
    {
        Energy = FMath::Max<int64>(
            0,
            Energy + static_cast<int64>(WholeEnergyDelta));
    }

    bPowerShortage = Energy <= 0 && EnergyOutput + KINDA_SMALL_NUMBER < EnergyDemand;
    const float PowerRatio = bPowerShortage
        ? FMath::Clamp(EnergyOutput / FMath::Max(EnergyDemand, KINDA_SMALL_NUMBER), 0.40f, 0.85f)
        : 1.0f;

    const float ExtractorOutput =
        (FrontlineRivalEconomy::PassiveAlloyPerSecond +
        static_cast<float>(ExtractorCount) * FrontlineRivalEconomy::ExtractorAlloyPerSecond) *
        IncomeMultiplier *
        (1.0f + 0.12f * static_cast<float>(AlloyRefinementResearchLevel));

    const float CreditOutput =
        (FrontlineRivalEconomy::PassiveCreditsPerSecond +
        static_cast<float>(TradeExchangeCount) * FrontlineRivalEconomy::TradeCreditsPerSecond) * IncomeMultiplier;

    const int64 AlloyCapacity =
        FMath::Min<int64>(5000 + static_cast<int64>(WarehouseCount) * 1600, 12000);
    const int64 EnergyCapacity =
        FMath::Min<int64>(5000 + static_cast<int64>(WarehouseCount) * 1600, 12000);
    Energy = FMath::Min(Energy, EnergyCapacity);

    // Keep fractional credits and Alloy until a whole unit has accumulated.
    FractionalCreditsIncome += CreditOutput;
    const int32 WholeCredits = FMath::Max(0, FMath::TruncToInt(FractionalCreditsIncome));
    FractionalCreditsIncome -= static_cast<float>(WholeCredits);
    Credits = FMath::Min<int64>(MaximumCredits, Credits + WholeCredits);

    FractionalAlloyIncome += ExtractorOutput * PowerRatio;
    const int32 WholeAlloy = FMath::Max(0, FMath::TruncToInt(FractionalAlloyIncome));
    FractionalAlloyIncome -= static_cast<float>(WholeAlloy);
    Alloy = FMath::Min<int64>(AlloyCapacity, Alloy + WholeAlloy);

    TryAdvanceEconomicResearch(ResearchLabCount);
    CachedBuildingCount = CountRivalBuildings();
}

void UFrontlineRivalEconomySubsystem::TryAdvanceEconomicResearch(const int32 ResearchLabCount)
{
    if (ResearchLabCount <= 0 || !GetWorld())
    {
        return;
    }

    AFrontlineBuilding* ResearchLab = nullptr;
    for (TActorIterator<AFrontlineBuilding> It(GetWorld()); It; ++It)
    {
        AFrontlineBuilding* Candidate = *It;
        if (IsValid(Candidate) &&
            !Candidate->IsFriendly() &&
            !Candidate->IsPlacementPreview() &&
            Candidate->GetBuildingType() == EFrontlineBuildingType::ResearchLab &&
            Candidate->IsOperational() &&
            Candidate->IsConstructionComplete())
        {
            ResearchLab = Candidate;
            break;
        }
    }

    if (!IsValid(ResearchLab) || Energy <= 0)
    {
        return;
    }

    // Research is deliberately economic/logistics-only: it improves extraction,
    // power efficiency, delivery capacity and construction automation.
    RivalResearchPoints = FMath::Min(
        500.0f,
        RivalResearchPoints + 0.65f * static_cast<float>(ResearchLabCount) * IncomeMultiplier);

    // Prioritise a balanced development path. Each level consumes both stored
    // research points and the rival's own ledger; unaffordable upgrades wait.
    if (AlloyRefinementResearchLevel < 2)
    {
        const int32 NextLevel = AlloyRefinementResearchLevel + 1;
        const float ResearchCost = NextLevel == 1 ? 45.0f : 85.0f;
        const int64 CreditCost = NextLevel == 1 ? 220 : 380;
        const int64 AlloyCost = NextLevel == 1 ? 120 : 220;
        const int64 EnergyCost = NextLevel == 1 ? 40 : 75;
        if (RivalResearchPoints >= ResearchCost &&
            Credits >= CreditCost && Alloy >= AlloyCost && Energy >= EnergyCost)
        {
            RivalResearchPoints -= ResearchCost;
            Credits -= CreditCost;
            Alloy -= AlloyCost;
            Energy -= EnergyCost;
            AlloyRefinementResearchLevel = NextLevel;
        }
        return;
    }

    if (PowerManagementResearchLevel < 2)
    {
        const int32 NextLevel = PowerManagementResearchLevel + 1;
        const float ResearchCost = NextLevel == 1 ? 50.0f : 90.0f;
        const int64 CreditCost = NextLevel == 1 ? 200 : 360;
        const int64 AlloyCost = NextLevel == 1 ? 110 : 200;
        const int64 EnergyCost = NextLevel == 1 ? 60 : 100;
        if (RivalResearchPoints >= ResearchCost &&
            Credits >= CreditCost && Alloy >= AlloyCost && Energy >= EnergyCost)
        {
            RivalResearchPoints -= ResearchCost;
            Credits -= CreditCost;
            Alloy -= AlloyCost;
            Energy -= EnergyCost;
            PowerManagementResearchLevel = NextLevel;
        }
        return;
    }

    if (LogisticsResearchLevel < 1)
    {
        constexpr float ResearchCost = 65.0f;
        constexpr int64 CreditCost = 330;
        constexpr int64 AlloyCost = 170;
        constexpr int64 EnergyCost = 90;
        if (RivalResearchPoints >= ResearchCost &&
            Credits >= CreditCost && Alloy >= AlloyCost && Energy >= EnergyCost)
        {
            RivalResearchPoints -= ResearchCost;
            Credits -= CreditCost;
            Alloy -= AlloyCost;
            Energy -= EnergyCost;
            LogisticsResearchLevel = 1;
            MaximumSurveyorCount = BaseMaximumSurveyorCount + LogisticsResearchLevel;
        }
        return;
    }

    if (IndustrialAutomationResearchLevel < 2)
    {
        const int32 NextLevel = IndustrialAutomationResearchLevel + 1;
        const float ResearchCost = NextLevel == 1 ? 75.0f : 120.0f;
        const int64 CreditCost = NextLevel == 1 ? 450 : 650;
        const int64 AlloyCost = NextLevel == 1 ? 230 : 350;
        const int64 EnergyCost = NextLevel == 1 ? 120 : 180;
        if (RivalResearchPoints >= ResearchCost &&
            Credits >= CreditCost && Alloy >= AlloyCost && Energy >= EnergyCost)
        {
            RivalResearchPoints -= ResearchCost;
            Credits -= CreditCost;
            Alloy -= AlloyCost;
            Energy -= EnergyCost;
            IndustrialAutomationResearchLevel = NextLevel;
        }
    }
}

bool UFrontlineRivalEconomySubsystem::IsRivalPlacementValid(
    const FVector& Location,
    const FFrontlineBuildingPlan& Plan) const
{
    constexpr float MapHalfExtent = 28000.0f;
    const float NewHalfX = static_cast<float>(Plan.FootprintCells.X) * FrontlineRivalEconomy::GridCellSize * 0.5f;
    const float NewHalfY = static_cast<float>(Plan.FootprintCells.Y) * FrontlineRivalEconomy::GridCellSize * 0.5f;

    if (FMath::Abs(Location.X) + NewHalfX > MapHalfExtent ||
        FMath::Abs(Location.Y) + NewHalfY > MapHalfExtent)
    {
        return false;
    }

    for (TActorIterator<AFrontlineBuilding> It(GetWorld()); It; ++It)
    {
        const AFrontlineBuilding* Existing = *It;
        if (!IsValid(Existing) || Existing->IsPlacementPreview())
        {
            continue;
        }

        const FVector ExistingLocation = Existing->GetActorLocation();
        const float ExistingHalfX = static_cast<float>(Existing->GetFootprintCells().X) * FrontlineRivalEconomy::GridCellSize * 0.5f;
        const float ExistingHalfY = static_cast<float>(Existing->GetFootprintCells().Y) * FrontlineRivalEconomy::GridCellSize * 0.5f;
        if (FMath::Abs(Location.X - ExistingLocation.X) < NewHalfX + ExistingHalfX + 100.0f &&
            FMath::Abs(Location.Y - ExistingLocation.Y) < NewHalfY + ExistingHalfY + 100.0f)
        {
            return false;
        }
    }

    for (TActorIterator<AFrontlineUnit> It(GetWorld()); It; ++It)
    {
        const AFrontlineUnit* Unit = *It;
        if (!IsValid(Unit) || !Unit->IsOperational())
        {
            continue;
        }

        const FVector UnitLocation = Unit->GetActorLocation();
        if (FMath::Abs(Location.X - UnitLocation.X) < NewHalfX + 140.0f &&
            FMath::Abs(Location.Y - UnitLocation.Y) < NewHalfY + 140.0f)
        {
            return false;
        }
    }

    for (TActorIterator<AFrontlineResourceDeposit> It(GetWorld()); It; ++It)
    {
        const AFrontlineResourceDeposit* Deposit = *It;
        if (IsValid(Deposit))
        {
            const FVector DepositLocation = Deposit->GetActorLocation();
            if (FMath::Abs(Location.X - DepositLocation.X) < NewHalfX + 280.0f &&
                FMath::Abs(Location.Y - DepositLocation.Y) < NewHalfY + 280.0f)
            {
                return false;
            }
        }
    }

    return true;
}

bool UFrontlineRivalEconomySubsystem::TryConstructFacility(
    const EFrontlineBuildingType Type,
    const FVector& HubLocation)
{
    UFrontlineBuildSubsystem* BuildSubsystem =
        GetWorld() ? GetWorld()->GetSubsystem<UFrontlineBuildSubsystem>() : nullptr;
    if (!BuildSubsystem || Type == EFrontlineBuildingType::CommandHub ||
        CountRivalBuildings(Type) >= GetFacilityLimit(Type) ||
        CountRivalBuildings() >= 24)
    {
        return false;
    }

    FFrontlineBuildingPlan Plan;
    FText FailureReason;
    if (!BuildSubsystem->GetBuildingPlan(Type, Plan, FailureReason))
    {
        return false;
    }

    const int64 CreditsCost = GetCreditsCost(Plan);
    if (Credits < CreditsCost || Alloy < Plan.AlloyCost || Energy < Plan.EnergyCost)
    {
        return false;
    }

    const int32 CandidateCount = UE_ARRAY_COUNT(FrontlineRivalEconomy::CandidateOffsets);
    for (int32 Attempt = 0; Attempt < CandidateCount; ++Attempt)
    {
        const int32 Index = (CandidateCursor + Attempt) % CandidateCount;
        const FVector Candidate = HubLocation + FrontlineRivalEconomy::CandidateOffsets[Index];
        const float X = FMath::GridSnap(Candidate.X, FrontlineRivalEconomy::GridCellSize);
        const float Y = FMath::GridSnap(Candidate.Y, FrontlineRivalEconomy::GridCellSize);
        const FVector Location(X, Y, FrontlineRivalEconomy::GroundHeight + Plan.ModelHeight * 0.5f);

        if (!IsRivalPlacementValid(Location, Plan))
        {
            continue;
        }

        AFrontlineBuilding* Building = GetWorld()->SpawnActor<AFrontlineBuilding>(
            AFrontlineBuilding::StaticClass(),
            Location,
            FRotator::ZeroRotator);

        if (!IsValid(Building))
        {
            return false;
        }

        Building->ConfigureBuilding(
            Type,
            false,
            Plan.FootprintCells,
            Plan.AlloyCost,
            Plan.EnergyCost,
            Plan.ConstructionSeconds,
            Plan.ModelHeight);
        Building->BeginConstruction();

        Credits -= CreditsCost;
        Alloy -= Plan.AlloyCost;
        Energy -= Plan.EnergyCost;
        CandidateCursor = (Index + 1) % CandidateCount;
        BuildCooldownSeconds = FrontlineRivalEconomy::ConstructionDecisionSeconds;
        return true;
    }

    return false;
}

void UFrontlineRivalEconomySubsystem::TryExpandRivalBase()
{
    AFrontlineBuilding* CommandHub = FindRivalCommandHub();
    if (!IsValid(CommandHub) || bPowerShortage)
    {
        return;
    }

    const EFrontlineBuildingType Next = ChooseNextFacility();
    if (Next == EFrontlineBuildingType::CommandHub)
    {
        return;
    }

    if (!TryConstructFacility(Next, CommandHub->GetActorLocation()))
    {
        // Retry after a shorter interval so a temporary resource shortage
        // does not stall base growth for the full construction interval.
        BuildCooldownSeconds = 5.0f;
    }
    else
    {
        BuildCooldownSeconds = FrontlineRivalEconomy::ConstructionDecisionSeconds;
    }
}
