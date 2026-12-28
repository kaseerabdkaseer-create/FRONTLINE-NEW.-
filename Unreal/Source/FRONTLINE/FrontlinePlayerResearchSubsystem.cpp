#include "FrontlinePlayerResearchSubsystem.h"

#include "FrontlineBuilding.h"
#include "FrontlineEconomySubsystem.h"

#include "Engine/GameInstance.h"
#include "Engine/World.h"
#include "EngineUtils.h"

TStatId UFrontlinePlayerResearchSubsystem::GetStatId() const
{
    RETURN_QUICK_DECLARE_CYCLE_STAT(UFrontlinePlayerResearchSubsystem, STATGROUP_Tickables);
}

void UFrontlinePlayerResearchSubsystem::Tick(const float DeltaTime)
{
    if (DeltaTime <= 0.0f || !GetWorld())
    {
        return;
    }

    const int32 LabCount = GetResearchLabCount();
    if (LabCount <= 0 || ResearchPoints >= MaximumResearchPointStorage)
    {
        return;
    }

    ResearchPoints = FMath::Min(
        MaximumResearchPointStorage,
        ResearchPoints + ResearchPointsPerLabSecond * static_cast<float>(LabCount) * DeltaTime);
}

int32 UFrontlinePlayerResearchSubsystem::GetResearchLabCount() const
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
            Building->IsFriendly() &&
            !Building->IsPlacementPreview() &&
            Building->GetBuildingType() == EFrontlineBuildingType::ResearchLab &&
            Building->IsOperational() &&
            Building->IsConstructionComplete())
        {
            ++Count;
        }
    }

    return Count;
}

int32 UFrontlinePlayerResearchSubsystem::GetResearchLevel(
    const EFrontlinePlayerResearch Research) const
{
    switch (Research)
    {
    case EFrontlinePlayerResearch::AlloyRefinement: return AlloyRefinementLevel;
    case EFrontlinePlayerResearch::PowerManagement: return PowerManagementLevel;
    case EFrontlinePlayerResearch::LogisticsCoordination: return LogisticsCoordinationLevel;
    case EFrontlinePlayerResearch::IndustrialAutomation: return IndustrialAutomationLevel;
    default: return 0;
    }
}

int32 UFrontlinePlayerResearchSubsystem::GetMaximumResearchLevel(
    const EFrontlinePlayerResearch Research) const
{
    switch (Research)
    {
    case EFrontlinePlayerResearch::LogisticsCoordination:
        return 2;
    case EFrontlinePlayerResearch::AlloyRefinement:
    case EFrontlinePlayerResearch::PowerManagement:
    case EFrontlinePlayerResearch::IndustrialAutomation:
        return 2;
    default:
        return 0;
    }
}

bool UFrontlinePlayerResearchSubsystem::GetNextCost(
    const EFrontlinePlayerResearch Research,
    FFrontlinePlayerResearchCost& OutCost) const
{
    OutCost = FFrontlinePlayerResearchCost();
    const int32 CurrentLevel = GetResearchLevel(Research);

    if (CurrentLevel >= GetMaximumResearchLevel(Research))
    {
        return false;
    }

    switch (Research)
    {
    case EFrontlinePlayerResearch::AlloyRefinement:
        if (CurrentLevel == 0)
        {
            OutCost.ResearchPoints = 45.0f;
            OutCost.Credits = 260;
            OutCost.Alloy = 140;
            OutCost.Energy = 60;
        }
        else
        {
            OutCost.ResearchPoints = 75.0f;
            OutCost.Credits = 420;
            OutCost.Alloy = 220;
            OutCost.Energy = 100;
        }
        return true;

    case EFrontlinePlayerResearch::PowerManagement:
        if (CurrentLevel == 0)
        {
            OutCost.ResearchPoints = 50.0f;
            OutCost.Credits = 240;
            OutCost.Alloy = 130;
            OutCost.Energy = 70;
        }
        else
        {
            OutCost.ResearchPoints = 90.0f;
            OutCost.Credits = 390;
            OutCost.Alloy = 220;
            OutCost.Energy = 120;
        }
        return true;

    case EFrontlinePlayerResearch::LogisticsCoordination:
        if (CurrentLevel == 0)
        {
            OutCost.ResearchPoints = 65.0f;
            OutCost.Credits = 330;
            OutCost.Alloy = 170;
            OutCost.Energy = 90;
        }
        else
        {
            OutCost.ResearchPoints = 100.0f;
            OutCost.Credits = 500;
            OutCost.Alloy = 260;
            OutCost.Energy = 140;
        }
        return true;

    case EFrontlinePlayerResearch::IndustrialAutomation:
        if (CurrentLevel == 0)
        {
            OutCost.ResearchPoints = 75.0f;
            OutCost.Credits = 450;
            OutCost.Alloy = 230;
            OutCost.Energy = 120;
        }
        else
        {
            OutCost.ResearchPoints = 115.0f;
            OutCost.Credits = 680;
            OutCost.Alloy = 360;
            OutCost.Energy = 180;
        }
        return true;

    default:
        return false;
    }
}

bool UFrontlinePlayerResearchSubsystem::CanUnlockNext(
    const EFrontlinePlayerResearch Research) const
{
    FFrontlinePlayerResearchCost Cost;
    if (!HasOperationalResearchLab() || !GetNextCost(Research, Cost) ||
        ResearchPoints + KINDA_SMALL_NUMBER < Cost.ResearchPoints)
    {
        return false;
    }

    const UGameInstance* GameInstance = GetWorld() ? GetWorld()->GetGameInstance() : nullptr;
    const UFrontlineEconomySubsystem* Economy =
        GameInstance ? GameInstance->GetSubsystem<UFrontlineEconomySubsystem>() : nullptr;

    return Economy &&
        Economy->GetBalance(EFrontlineResource::Credits) >= Cost.Credits &&
        Economy->GetBalance(EFrontlineResource::Alloy) >= Cost.Alloy &&
        Economy->GetBalance(EFrontlineResource::Energy) >= Cost.Energy;
}

void UFrontlinePlayerResearchSubsystem::ApplyResearchLevel(
    const EFrontlinePlayerResearch Research,
    const int32 NewLevel)
{
    switch (Research)
    {
    case EFrontlinePlayerResearch::AlloyRefinement:
        AlloyRefinementLevel = FMath::Clamp(NewLevel, 0, GetMaximumResearchLevel(Research));
        break;
    case EFrontlinePlayerResearch::PowerManagement:
        PowerManagementLevel = FMath::Clamp(NewLevel, 0, GetMaximumResearchLevel(Research));
        break;
    case EFrontlinePlayerResearch::LogisticsCoordination:
        LogisticsCoordinationLevel = FMath::Clamp(NewLevel, 0, GetMaximumResearchLevel(Research));
        break;
    case EFrontlinePlayerResearch::IndustrialAutomation:
        IndustrialAutomationLevel = FMath::Clamp(NewLevel, 0, GetMaximumResearchLevel(Research));
        break;
    default:
        break;
    }
}

bool UFrontlinePlayerResearchSubsystem::TryUnlockNext(
    const EFrontlinePlayerResearch Research,
    FText& OutFailureReason)
{
    OutFailureReason = FText::GetEmpty();

    if (!HasOperationalResearchLab())
    {
        OutFailureReason = NSLOCTEXT(
            "FRONTLINE",
            "PlayerResearchLabRequired",
            "Build and complete a friendly Research Lab before developing technology.");
        return false;
    }

    FFrontlinePlayerResearchCost Cost;
    if (!GetNextCost(Research, Cost))
    {
        OutFailureReason = NSLOCTEXT(
            "FRONTLINE",
            "PlayerResearchMaximumLevel",
            "This technology has reached its maximum level.");
        return false;
    }

    if (ResearchPoints + KINDA_SMALL_NUMBER < Cost.ResearchPoints)
    {
        OutFailureReason = FText::Format(
            NSLOCTEXT(
                "FRONTLINE",
                "PlayerResearchPointsRequired",
                "Not enough Research Points. Required: {0}; available: {1}."),
            FText::AsNumber(FMath::CeilToInt(Cost.ResearchPoints)),
            FText::AsNumber(FMath::FloorToInt(ResearchPoints)));
        return false;
    }

    UGameInstance* GameInstance = GetWorld() ? GetWorld()->GetGameInstance() : nullptr;
    UFrontlineEconomySubsystem* Economy =
        GameInstance ? GameInstance->GetSubsystem<UFrontlineEconomySubsystem>() : nullptr;

    if (!Economy)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "PlayerResearchEconomyUnavailable", "The economy service is unavailable.");
        return false;
    }

    if (Economy->GetBalance(EFrontlineResource::Credits) < Cost.Credits ||
        Economy->GetBalance(EFrontlineResource::Alloy) < Cost.Alloy ||
        Economy->GetBalance(EFrontlineResource::Energy) < Cost.Energy)
    {
        OutFailureReason = NSLOCTEXT(
            "FRONTLINE",
            "PlayerResearchResourceCost",
            "Not enough Credits, Alloy or Energy for this research.");
        return false;
    }

    FText FailureReason;
    if (!Economy->TrySpendResource(EFrontlineResource::Credits, Cost.Credits, FailureReason))
    {
        OutFailureReason = FailureReason;
        return false;
    }

    if (!Economy->TrySpendResourceBundle(Cost.Alloy, Cost.Energy, FailureReason))
    {
        Economy->AddResource(EFrontlineResource::Credits, Cost.Credits);
        OutFailureReason = FailureReason;
        return false;
    }

    ResearchPoints = FMath::Max(0.0f, ResearchPoints - Cost.ResearchPoints);
    ApplyResearchLevel(Research, GetResearchLevel(Research) + 1);
    return true;
}

float UFrontlinePlayerResearchSubsystem::GetAlloyYieldMultiplier() const
{
    return 1.0f + 0.12f * static_cast<float>(AlloyRefinementLevel);
}

float UFrontlinePlayerResearchSubsystem::GetPowerDemandMultiplier() const
{
    return FMath::Clamp(1.0f - 0.08f * static_cast<float>(PowerManagementLevel), 0.80f, 1.0f);
}

float UFrontlinePlayerResearchSubsystem::GetSurveyorEfficiencyMultiplier() const
{
    return 1.0f + 0.10f * static_cast<float>(LogisticsCoordinationLevel);
}

int32 UFrontlinePlayerResearchSubsystem::GetArmySupplyBonus() const
{
    return LogisticsCoordinationLevel * 2;
}

float UFrontlinePlayerResearchSubsystem::GetConstructionTimeMultiplier() const
{
    return FMath::Max(0.75f, 1.0f - 0.10f * static_cast<float>(IndustrialAutomationLevel));
}

float UFrontlinePlayerResearchSubsystem::GetUnitProductionSpeedMultiplier() const
{
    return 1.0f + 0.05f * static_cast<float>(IndustrialAutomationLevel);
}

void UFrontlinePlayerResearchSubsystem::RestoreResearchState(
    const float InResearchPoints,
    const int32 InAlloyRefinementLevel,
    const int32 InPowerManagementLevel,
    const int32 InLogisticsCoordinationLevel,
    const int32 InIndustrialAutomationLevel)
{
    ResearchPoints = FMath::Clamp(InResearchPoints, 0.0f, MaximumResearchPointStorage);
    ApplyResearchLevel(EFrontlinePlayerResearch::AlloyRefinement, InAlloyRefinementLevel);
    ApplyResearchLevel(EFrontlinePlayerResearch::PowerManagement, InPowerManagementLevel);
    ApplyResearchLevel(EFrontlinePlayerResearch::LogisticsCoordination, InLogisticsCoordinationLevel);
    ApplyResearchLevel(EFrontlinePlayerResearch::IndustrialAutomation, InIndustrialAutomationLevel);
}
