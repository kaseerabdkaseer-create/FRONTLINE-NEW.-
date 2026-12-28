#include "FrontlineSaveSubsystem.h"

#include "FrontlineBuilding.h"
#include "FrontlineDurabilityComponent.h"
#include "FrontlineEconomySubsystem.h"
#include "FrontlineFogSubsystem.h"
#include "FrontlineGameMode.h"
#include "FrontlineGeneralSubsystem.h"
#include "FrontlineObjectiveSubsystem.h"
#include "FrontlineProductionSubsystem.h"
#include "FrontlinePlayerResearchSubsystem.h"
#include "FrontlineRelayBeacon.h"
#include "FrontlineRivalEconomySubsystem.h"
#include "FrontlineResourceDeposit.h"
#include "FrontlineSaveGame.h"
#include "FrontlineSurveyorUnit.h"
#include "FrontlineUnit.h"

#include "Engine/World.h"
#include "EngineUtils.h"
#include "Kismet/GameplayStatics.h"

namespace FrontlineSave
{
    constexpr int32 LocalUserIndex = 0;

    template<typename TEnum>
    uint8 EnumToByte(const TEnum Value)
    {
        return static_cast<uint8>(Value);
    }
}

bool UFrontlineSaveSubsystem::HasSave(const FString& SlotName, const int32 UserIndex) const
{
    return UGameplayStatics::DoesSaveGameExist(SlotName, UserIndex);
}

bool UFrontlineSaveSubsystem::SaveCurrentGame(
    FText& OutFailureReason,
    const FString& SlotName)
{
    OutFailureReason = FText::GetEmpty();

    UWorld* World = GetWorld();
    if (!World || SlotName.IsEmpty())
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "SaveNoWorld", "The operation cannot be saved right now.");
        return false;
    }

    UFrontlineSaveGame* SaveData = Cast<UFrontlineSaveGame>(
        UGameplayStatics::CreateSaveGameObject(UFrontlineSaveGame::StaticClass()));

    if (!SaveData)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "SaveCreateFailed", "The local save could not be created.");
        return false;
    }

    SaveData->SaveVersion = UFrontlineSaveGame::CurrentSaveVersion;
    SaveData->SavedAtUtc = FDateTime::UtcNow();
    SaveData->MapName = World->GetMapName();
    if (const AFrontlineGameMode* GameMode = Cast<AFrontlineGameMode>(World->GetAuthGameMode()))
    {
        SaveData->TheatreId = static_cast<uint8>(GameMode->GetSelectedTheatre());
    }

    if (const UFrontlineEconomySubsystem* Economy =
        GetGameInstance()->GetSubsystem<UFrontlineEconomySubsystem>())
    {
        SaveData->Credits = Economy->GetBalance(EFrontlineResource::Credits);
        SaveData->Alloy = Economy->GetBalance(EFrontlineResource::Alloy);
        SaveData->Energy = Economy->GetBalance(EFrontlineResource::Energy);
        SaveData->AlloyCapacity = Economy->GetStorageCapacity(EFrontlineResource::Alloy);
        SaveData->EnergyCapacity = Economy->GetStorageCapacity(EFrontlineResource::Energy);
        SaveData->MarketAlloyStock = Economy->GetMarketStock(EFrontlineResource::Alloy);
        SaveData->MarketEnergyStock = Economy->GetMarketStock(EFrontlineResource::Energy);
        SaveData->RecentTransactions = Economy->GetRecentTransactions();
    }

    if (const UFrontlineRivalEconomySubsystem* RivalEconomy = World->GetSubsystem<UFrontlineRivalEconomySubsystem>())
    {
        SaveData->RivalCredits = RivalEconomy->GetRivalCredits();
        SaveData->RivalAlloy = RivalEconomy->GetRivalAlloy();
        SaveData->RivalEnergy = RivalEconomy->GetRivalEnergy();
        SaveData->RivalFractionalCreditsIncome = RivalEconomy->GetFractionalCreditsIncome();
        SaveData->RivalFractionalAlloyIncome = RivalEconomy->GetFractionalAlloyIncome();
        SaveData->RivalFractionalEnergyBalance = RivalEconomy->GetFractionalEnergyBalance();
        SaveData->RivalResearchPoints = RivalEconomy->GetRivalResearchPoints();
        SaveData->RivalAlloyRefinementResearchLevel = RivalEconomy->GetAlloyRefinementLevel();
        SaveData->RivalPowerManagementResearchLevel = RivalEconomy->GetPowerManagementLevel();
        SaveData->RivalLogisticsResearchLevel = RivalEconomy->GetLogisticsCoordinationLevel();
        SaveData->RivalIndustrialAutomationResearchLevel = RivalEconomy->GetIndustrialAutomationLevel();
    }

    if (const UFrontlinePlayerResearchSubsystem* Research =
        World->GetSubsystem<UFrontlinePlayerResearchSubsystem>())
    {
        SaveData->PlayerResearchPoints = Research->GetResearchPoints();
        SaveData->PlayerAlloyRefinementResearchLevel = Research->GetResearchLevel(EFrontlinePlayerResearch::AlloyRefinement);
        SaveData->PlayerPowerManagementResearchLevel = Research->GetResearchLevel(EFrontlinePlayerResearch::PowerManagement);
        SaveData->PlayerLogisticsCoordinationResearchLevel = Research->GetResearchLevel(EFrontlinePlayerResearch::LogisticsCoordination);
        SaveData->PlayerIndustrialAutomationResearchLevel = Research->GetResearchLevel(EFrontlinePlayerResearch::IndustrialAutomation);
    }

    if (const UFrontlineGeneralSubsystem* General =
        GetGameInstance()->GetSubsystem<UFrontlineGeneralSubsystem>())
    {
        SaveData->GeneralRank = General->GetGeneralRank();
        SaveData->CommandPoints = General->GetCommandPoints();
        SaveData->GeneralExperience = General->GetGeneralExperience();
        SaveData->GeneralSkillPoints = General->GetGeneralSkillPoints();
        SaveData->UnlockedGeneralAbilities = General->GetUnlockedAbilityIds();
        SaveData->RewardedRelayIds = General->GetRewardedRelayIds();
    }

    if (const UFrontlineProductionSubsystem* Production = World->GetSubsystem<UFrontlineProductionSubsystem>())
    {
        SaveData->ProductionQueue = Production->ExportQueueState();
    }

    if (const UFrontlineFogSubsystem* Fog = World->GetSubsystem<UFrontlineFogSubsystem>())
    {
        SaveData->FogDiscoveredCells = Fog->ExportDiscoveredCells();
    }

    if (const UFrontlineObjectiveSubsystem* Objectives = World->GetSubsystem<UFrontlineObjectiveSubsystem>())
    {
        SaveData->OperationId = static_cast<uint8>(Objectives->GetOperationId());
        SaveData->DifficultyId = static_cast<uint8>(Objectives->GetDifficultyId());
        SaveData->MissionElapsedSeconds = Objectives->GetMissionElapsedSeconds();
        SaveData->FriendlyHoldSeconds = Objectives->GetFriendlyHoldSeconds();
        SaveData->RivalHoldSeconds = Objectives->GetRivalHoldSeconds();
        SaveData->OperationResult = static_cast<uint8>(Objectives->GetOperationResult());
    }

    for (TActorIterator<AFrontlineBuilding> It(World); It; ++It)
    {
        const AFrontlineBuilding* Building = *It;
        if (!IsValid(Building) || Building->IsPlacementPreview())
        {
            continue;
        }

        FFrontlineSavedBuilding& Record = SaveData->Buildings.AddDefaulted_GetRef();
        Record.Location = Building->GetActorLocation();
        Record.Rotation = Building->GetActorRotation();
        Record.BuildingType = FrontlineSave::EnumToByte(Building->GetBuildingType());
        Record.BuildingState = FrontlineSave::EnumToByte(Building->GetBuildingState());
        Record.bFriendly = Building->IsFriendly();
        Record.Footprint = Building->GetFootprintCells();
        Record.AlloyCost = Building->GetAlloyBuildCost();
        Record.EnergyCost = Building->GetEnergyBuildCost();
        Record.CurrentIntegrity = Building->GetCurrentIntegrity();
        Record.MaximumIntegrity = Building->GetMaximumIntegrity();
        Record.ConstructionDuration = Building->GetConstructionDuration();
        Record.ModelHeight = Building->GetModelHeight();
        Record.ConstructionProgress = Building->GetConstructionProgress();
        Record.bHasRallyPoint = Building->HasRallyPoint();
        Record.RallyPoint = Building->GetRallyPoint();
    }

    for (TActorIterator<AFrontlineUnit> It(World); It; ++It)
    {
        const AFrontlineUnit* Unit = *It;
        if (!IsValid(Unit))
        {
            continue;
        }

        FFrontlineSavedUnit& Record = SaveData->Units.AddDefaulted_GetRef();
        Record.Location = Unit->GetActorLocation();
        Record.Rotation = Unit->GetActorRotation();
        Record.bFriendly = Unit->IsFriendly();
        Record.UnitRole = FrontlineSave::EnumToByte(Unit->GetUnitRole());
        Record.CurrentOrder = FrontlineSave::EnumToByte(Unit->GetCurrentOrder());
        Record.MoveDestination = Unit->GetMoveDestination();
        Record.CurrentIntegrity = Unit->GetCurrentIntegrity();
        Record.MaximumIntegrity = Unit->GetMaximumIntegrity();
        Record.Experience = Unit->GetExperience();
        Record.VeterancyRank = Unit->GetVeterancyRank();
        if (Record.CurrentOrder == static_cast<uint8>(EFrontlineUnitOrder::AttackTarget) ||
            Record.CurrentOrder == static_cast<uint8>(EFrontlineUnitOrder::RepairTarget))
        {
            Record.CurrentOrder = static_cast<uint8>(EFrontlineUnitOrder::Idle);
        }

        if (const AFrontlineSurveyorUnit* Surveyor = Cast<AFrontlineSurveyorUnit>(Unit))
        {
            Record.bIsSurveyor = true;
            Record.SurveyorCargoAlloy = Surveyor->GetCargoAlloy();
        }
    }

    for (TActorIterator<AFrontlineResourceDeposit> It(World); It; ++It)
    {
        const AFrontlineResourceDeposit* Deposit = *It;
        if (!IsValid(Deposit))
        {
            continue;
        }

        FFrontlineSavedDeposit& Record = SaveData->Deposits.AddDefaulted_GetRef();
        Record.Location = Deposit->GetActorLocation();
        Record.Rotation = Deposit->GetActorRotation();
        Record.InitialAlloy = Deposit->GetInitialAlloy();
        Record.RemainingAlloy = Deposit->GetRemainingAlloy();
    }

    for (TActorIterator<AFrontlineRelayBeacon> It(World); It; ++It)
    {
        const AFrontlineRelayBeacon* Relay = *It;
        if (!IsValid(Relay))
        {
            continue;
        }

        FFrontlineSavedRelay& Record = SaveData->Relays.AddDefaulted_GetRef();
        Record.RelayId = Relay->GetRelayId();
        Record.Location = Relay->GetActorLocation();
        Record.Rotation = Relay->GetActorRotation();
        Record.OwnerTeam = FrontlineSave::EnumToByte(Relay->GetOwnerTeam());
    }

    if (!UGameplayStatics::SaveGameToSlot(SaveData, SlotName, FrontlineSave::LocalUserIndex))
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "SaveWriteFailed", "The save file could not be written to this device.");
        return false;
    }

    return true;
}

bool UFrontlineSaveSubsystem::LoadGame(
    FText& OutFailureReason,
    const FString& SlotName)
{
    OutFailureReason = FText::GetEmpty();

    UWorld* World = GetWorld();
    if (!World || SlotName.IsEmpty())
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "LoadNoWorld", "The operation cannot be loaded right now.");
        return false;
    }

    if (!UGameplayStatics::DoesSaveGameExist(SlotName, FrontlineSave::LocalUserIndex))
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "LoadNoSave", "There is no saved operation on this device.");
        return false;
    }

    UFrontlineSaveGame* SaveData = Cast<UFrontlineSaveGame>(
        UGameplayStatics::LoadGameFromSlot(SlotName, FrontlineSave::LocalUserIndex));

    if (!SaveData || SaveData->SaveVersion < 1 || SaveData->SaveVersion > UFrontlineSaveGame::CurrentSaveVersion)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "LoadVersionUnsupported", "This save version is not supported.");
        return false;
    }

    const FString CurrentMapName = World->GetMapName();
    if (!SaveData->MapName.IsEmpty() && SaveData->MapName != CurrentMapName)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "LoadWrongMap", "This save belongs to a different theatre.");
        return false;
    }

    const EFrontlineOperationId SavedOperation =
        static_cast<EFrontlineOperationId>(FMath::Min<uint8>(
            SaveData->OperationId,
            static_cast<uint8>(EFrontlineOperationId::FrontierSurvey)));
    const EFrontlineDifficulty SavedDifficulty =
        static_cast<EFrontlineDifficulty>(FMath::Min<uint8>(
            SaveData->DifficultyId,
            static_cast<uint8>(EFrontlineDifficulty::Veteran)));
    const EFrontlineTheatreId SavedTheatre =
        static_cast<EFrontlineTheatreId>(FMath::Min<uint8>(
            SaveData->TheatreId,
            static_cast<uint8>(EFrontlineTheatreId::CinderBasin)));

    if (AFrontlineGameMode* GameMode = Cast<AFrontlineGameMode>(World->GetAuthGameMode()))
    {
        if (!GameMode->HasStartedOperation())
        {
            if (!GameMode->StartSelectedOperation(SavedOperation, SavedDifficulty, SavedTheatre))
            {
                OutFailureReason = NSLOCTEXT("FRONTLINE", "LoadStartTheatreFailed", "The saved theatre could not be prepared.");
                return false;
            }
        }
        else if (GameMode->GetSelectedTheatre() != SavedTheatre)
        {
            OutFailureReason = NSLOCTEXT("FRONTLINE", "LoadTheatreMismatch", "Start the matching theatre before loading this saved operation.");
            return false;
        }
    }

    // Clear the current blockout/runtime actors before restoring the saved state.
    for (TActorIterator<AFrontlineBuilding> It(World); It; ++It)
    {
        if (IsValid(*It))
        {
            It->Destroy();
        }
    }
    for (TActorIterator<AFrontlineUnit> It(World); It; ++It)
    {
        if (IsValid(*It))
        {
            It->Destroy();
        }
    }
    for (TActorIterator<AFrontlineResourceDeposit> It(World); It; ++It)
    {
        if (IsValid(*It))
        {
            It->Destroy();
        }
    }
    for (TActorIterator<AFrontlineRelayBeacon> It(World); It; ++It)
    {
        if (IsValid(*It))
        {
            It->Destroy();
        }
    }

    if (UFrontlineEconomySubsystem* Economy =
        GetGameInstance()->GetSubsystem<UFrontlineEconomySubsystem>())
    {
        Economy->RestoreEconomyState(
            SaveData->Credits,
            SaveData->Alloy,
            SaveData->Energy,
            SaveData->AlloyCapacity,
            SaveData->EnergyCapacity,
            SaveData->MarketAlloyStock,
            SaveData->MarketEnergyStock,
            SaveData->RecentTransactions);
    }

    if (UFrontlineRivalEconomySubsystem* RivalEconomy = World->GetSubsystem<UFrontlineRivalEconomySubsystem>())
    {
        RivalEconomy->RestoreEconomyState(
            SaveData->RivalCredits,
            SaveData->RivalAlloy,
            SaveData->RivalEnergy,
            SaveData->RivalFractionalCreditsIncome,
            SaveData->RivalFractionalAlloyIncome,
            SaveData->RivalFractionalEnergyBalance);
    }

    if (UFrontlinePlayerResearchSubsystem* Research = World->GetSubsystem<UFrontlinePlayerResearchSubsystem>())
    {
        Research->RestoreResearchState(
            SaveData->PlayerResearchPoints,
            SaveData->PlayerAlloyRefinementResearchLevel,
            SaveData->PlayerPowerManagementResearchLevel,
            SaveData->PlayerLogisticsCoordinationResearchLevel,
            SaveData->PlayerIndustrialAutomationResearchLevel);
    }

    if (UFrontlineGeneralSubsystem* General =
        GetGameInstance()->GetSubsystem<UFrontlineGeneralSubsystem>())
    {
        General->RestoreProgression(
            SaveData->GeneralRank,
            SaveData->CommandPoints,
            SaveData->RewardedRelayIds,
            SaveData->GeneralExperience,
            SaveData->GeneralSkillPoints,
            SaveData->UnlockedGeneralAbilities);
    }

    FActorSpawnParameters SpawnParameters;
    SpawnParameters.SpawnCollisionHandlingOverride = ESpawnActorCollisionHandlingMethod::AlwaysSpawn;

    for (const FFrontlineSavedBuilding& Record : SaveData->Buildings)
    {
        const EFrontlineBuildingType Type = static_cast<EFrontlineBuildingType>(
            FMath::Min<uint8>(Record.BuildingType, static_cast<uint8>(EFrontlineBuildingType::TradeExchange)));
        const EFrontlineBuildingState State = static_cast<EFrontlineBuildingState>(
            FMath::Min<uint8>(Record.BuildingState, static_cast<uint8>(EFrontlineBuildingState::Disabled)));

        const float RestoredModelHeight = Record.ModelHeight > 0.0f
            ? Record.ModelHeight
            : AFrontlineBuilding::GetDefaultModelHeight(Type);
        FVector RestoreLocation = Record.Location;
        RestoreLocation.Z = -55.0f + RestoredModelHeight * 0.5f;

        AFrontlineBuilding* Building = World->SpawnActor<AFrontlineBuilding>(
            AFrontlineBuilding::StaticClass(),
            RestoreLocation,
            Record.Rotation,
            SpawnParameters);

        if (IsValid(Building))
        {
            Building->RestorePersistentState(
                Type,
                State,
                Record.bFriendly,
                Record.Footprint,
                Record.AlloyCost,
                Record.EnergyCost,
                Record.ConstructionDuration,
                Record.ConstructionProgress,
                Record.bHasRallyPoint,
                Record.RallyPoint,
                RestoredModelHeight);
            if (UFrontlineDurabilityComponent* Durability = Building->GetDurability())
            {
                Durability->RestoreSavedIntegrity(Record.CurrentIntegrity, Record.MaximumIntegrity);
            }
        }
    }

    if (UFrontlineProductionSubsystem* Production = World->GetSubsystem<UFrontlineProductionSubsystem>())
    {
        Production->RestoreQueueState(SaveData->ProductionQueue);
    }

    if (UFrontlineFogSubsystem* Fog = World->GetSubsystem<UFrontlineFogSubsystem>())
    {
        Fog->RestoreDiscoveredCells(SaveData->FogDiscoveredCells);
    }

    if (UFrontlineObjectiveSubsystem* Objectives = World->GetSubsystem<UFrontlineObjectiveSubsystem>())
    {
        const EFrontlineOperationId Operation = static_cast<EFrontlineOperationId>(
            FMath::Min<uint8>(SaveData->OperationId, static_cast<uint8>(EFrontlineOperationId::FrontierSurvey)));
        const EFrontlineOperationResult Result = static_cast<EFrontlineOperationResult>(
            FMath::Min<uint8>(SaveData->OperationResult, static_cast<uint8>(EFrontlineOperationResult::Draw)));
        const EFrontlineDifficulty Difficulty = static_cast<EFrontlineDifficulty>(
            FMath::Min<uint8>(SaveData->DifficultyId, static_cast<uint8>(EFrontlineDifficulty::Veteran)));
        Objectives->RestoreMissionState(
            Operation,
            SaveData->MissionElapsedSeconds,
            SaveData->FriendlyHoldSeconds,
            SaveData->RivalHoldSeconds,
            Result,
            Difficulty);

        if (UFrontlineRivalEconomySubsystem* RivalEconomy = World->GetSubsystem<UFrontlineRivalEconomySubsystem>())
        {
            RivalEconomy->ConfigureDifficulty(Difficulty, false);
            RivalEconomy->RestoreResearchState(
                SaveData->RivalResearchPoints,
                SaveData->RivalAlloyRefinementResearchLevel,
                SaveData->RivalPowerManagementResearchLevel,
                SaveData->RivalLogisticsResearchLevel,
                SaveData->RivalIndustrialAutomationResearchLevel);
        }
    }

    for (const FFrontlineSavedDeposit& Record : SaveData->Deposits)
    {
        AFrontlineResourceDeposit* Deposit = World->SpawnActor<AFrontlineResourceDeposit>(
            AFrontlineResourceDeposit::StaticClass(),
            Record.Location,
            Record.Rotation,
            SpawnParameters);

        if (IsValid(Deposit))
        {
            Deposit->RestoreRemainingAlloy(Record.RemainingAlloy);
        }
    }

    for (const FFrontlineSavedRelay& Record : SaveData->Relays)
    {
        AFrontlineRelayBeacon* Relay = World->SpawnActor<AFrontlineRelayBeacon>(
            AFrontlineRelayBeacon::StaticClass(),
            Record.Location,
            Record.Rotation,
            SpawnParameters);

        if (IsValid(Relay))
        {
            Relay->SetRelayId(Record.RelayId);
            const EFrontlineRelayOwner Owner = static_cast<EFrontlineRelayOwner>(
                FMath::Min<uint8>(Record.OwnerTeam, static_cast<uint8>(EFrontlineRelayOwner::Rival)));
            Relay->RestoreOwner(Owner);
        }
    }

    for (const FFrontlineSavedUnit& Record : SaveData->Units)
    {
        const EFrontlineUnitRole Role = static_cast<EFrontlineUnitRole>(
            FMath::Min<uint8>(Record.UnitRole, static_cast<uint8>(EFrontlineUnitRole::Wraith)));
        FVector UnitRestoreLocation = Record.Location;
        UnitRestoreLocation.Z = -55.0f;
        AFrontlineUnit* Unit = nullptr;

        if (Record.bIsSurveyor)
        {
            Unit = World->SpawnActor<AFrontlineSurveyorUnit>(
                AFrontlineSurveyorUnit::StaticClass(),
                UnitRestoreLocation,
                Record.Rotation,
                SpawnParameters);
        }
        else
        {
            Unit = World->SpawnActor<AFrontlineUnit>(
                AFrontlineUnit::StaticClass(),
                Record.Location,
                Record.Rotation,
                SpawnParameters);
        }

        if (!IsValid(Unit))
        {
            continue;
        }

        Unit->SetFriendly(Record.bFriendly);
        Unit->SetUnitRole(Role);
        if (UFrontlineDurabilityComponent* Durability = Unit->GetDurability())
        {
            Durability->RestoreSavedIntegrity(Record.CurrentIntegrity, Record.MaximumIntegrity);
        }
        Unit->RestoreVeterancy(Record.Experience, Record.VeterancyRank);

        if (AFrontlineSurveyorUnit* Surveyor = Cast<AFrontlineSurveyorUnit>(Unit))
        {
            Surveyor->RestoreCargoAlloy(Record.SurveyorCargoAlloy);
        }
        else
        {
            const EFrontlineUnitOrder Order = static_cast<EFrontlineUnitOrder>(
                FMath::Min<uint8>(Record.CurrentOrder, static_cast<uint8>(EFrontlineUnitOrder::ReturnToBase)));
            Unit->RestorePersistentOrder(Order, Record.MoveDestination);
        }
    }

    return true;
}
