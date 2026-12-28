#pragma once

#include "CoreMinimal.h"
#include "GameFramework/SaveGame.h"
#include "FrontlineEconomySubsystem.h"
#include "FrontlineProductionSubsystem.h"
#include "FrontlineSaveGame.generated.h"

USTRUCT()
struct FFrontlineSavedBuilding
{
    GENERATED_BODY()

    UPROPERTY()
    FVector Location = FVector::ZeroVector;

    UPROPERTY()
    FRotator Rotation = FRotator::ZeroRotator;

    UPROPERTY()
    uint8 BuildingType = 0;

    UPROPERTY()
    uint8 BuildingState = 0;

    UPROPERTY()
    bool bFriendly = true;

    UPROPERTY()
    FIntPoint Footprint = FIntPoint(4, 4);

    UPROPERTY()
    int64 AlloyCost = 0;

    UPROPERTY()
    int64 EnergyCost = 0;

    UPROPERTY()
    float ConstructionDuration = 1.0f;

    UPROPERTY()
    float ModelHeight = 0.0f;

    UPROPERTY()
    float ConstructionProgress = 1.0f;

    UPROPERTY()
    float CurrentIntegrity = 100.0f;

    UPROPERTY()
    float MaximumIntegrity = 100.0f;

    UPROPERTY()
    bool bHasRallyPoint = false;

    UPROPERTY()
    FVector RallyPoint = FVector::ZeroVector;
};

USTRUCT()
struct FFrontlineSavedUnit
{
    GENERATED_BODY()

    UPROPERTY()
    FVector Location = FVector::ZeroVector;

    UPROPERTY()
    FRotator Rotation = FRotator::ZeroRotator;

    UPROPERTY()
    bool bFriendly = true;

    UPROPERTY()
    uint8 UnitRole = 0;

    UPROPERTY()
    uint8 CurrentOrder = 0;

    UPROPERTY()
    FVector MoveDestination = FVector::ZeroVector;

    UPROPERTY()
    float CurrentIntegrity = 100.0f;

    UPROPERTY()
    float MaximumIntegrity = 100.0f;

    UPROPERTY()
    float Experience = 0.0f;

    UPROPERTY()
    int32 VeterancyRank = 0;

    UPROPERTY()
    bool bIsSurveyor = false;

    UPROPERTY()
    int64 SurveyorCargoAlloy = 0;
};

USTRUCT()
struct FFrontlineSavedDeposit
{
    GENERATED_BODY()

    UPROPERTY()
    FVector Location = FVector::ZeroVector;

    UPROPERTY()
    FRotator Rotation = FRotator::ZeroRotator;

    UPROPERTY()
    int64 InitialAlloy = 0;

    UPROPERTY()
    int64 RemainingAlloy = 0;
};

USTRUCT()
struct FFrontlineSavedRelay
{
    GENERATED_BODY()

    UPROPERTY()
    FName RelayId = NAME_None;

    UPROPERTY()
    FVector Location = FVector::ZeroVector;

    UPROPERTY()
    FRotator Rotation = FRotator::ZeroRotator;

    UPROPERTY()
    uint8 OwnerTeam = 0;
};

/**
 * Versioned local save record.
 * The current schema stores simulation state, not screenshots or cloud data.
 */
UCLASS()
class FRONTLINE_API UFrontlineSaveGame : public USaveGame
{
    GENERATED_BODY()

public:
    static constexpr int32 CurrentSaveVersion = 10;

    UPROPERTY()
    int32 SaveVersion = CurrentSaveVersion;

    UPROPERTY()
    FDateTime SavedAtUtc;

    UPROPERTY()
    FString MapName;

    UPROPERTY()
    int64 Credits = 1000;

    UPROPERTY()
    int64 Alloy = 620;

    UPROPERTY()
    int64 Energy = 360;

    UPROPERTY()
    int64 AlloyCapacity = 5000;

    UPROPERTY()
    int64 EnergyCapacity = 5000;

    UPROPERTY()
    int64 MarketAlloyStock = 1200;

    UPROPERTY()
    int64 MarketEnergyStock = 1200;

    UPROPERTY()
    int64 RivalCredits = 1800;

    UPROPERTY()
    int64 RivalAlloy = 720;

    UPROPERTY()
    int64 RivalEnergy = 520;

    UPROPERTY()
    float RivalFractionalCreditsIncome = 0.0f;

    UPROPERTY()
    float RivalFractionalAlloyIncome = 0.0f;

    UPROPERTY()
    float RivalFractionalEnergyBalance = 0.0f;

    UPROPERTY()
    float RivalResearchPoints = 0.0f;

    UPROPERTY()
    int32 RivalAlloyRefinementResearchLevel = 0;

    UPROPERTY()
    int32 RivalPowerManagementResearchLevel = 0;

    UPROPERTY()
    int32 RivalLogisticsResearchLevel = 0;

    UPROPERTY()
    int32 RivalIndustrialAutomationResearchLevel = 0;

    UPROPERTY()
    float PlayerResearchPoints = 0.0f;

    UPROPERTY()
    int32 PlayerAlloyRefinementResearchLevel = 0;

    UPROPERTY()
    int32 PlayerPowerManagementResearchLevel = 0;

    UPROPERTY()
    int32 PlayerLogisticsCoordinationResearchLevel = 0;

    UPROPERTY()
    int32 PlayerIndustrialAutomationResearchLevel = 0;

    UPROPERTY()
    TArray<FFrontlineMarketTransaction> RecentTransactions;

    UPROPERTY()
    int32 GeneralRank = 1;

    UPROPERTY()
    int32 CommandPoints = 3;

    UPROPERTY()
    int32 GeneralExperience = 0;

    UPROPERTY()
    int32 GeneralSkillPoints = 1;

    UPROPERTY()
    TArray<uint8> UnlockedGeneralAbilities;

    UPROPERTY()
    TArray<FName> RewardedRelayIds;

    UPROPERTY()
    uint8 OperationId = 0;

    UPROPERTY()
    uint8 DifficultyId = 1;

    UPROPERTY()
    uint8 TheatreId = 0;

    UPROPERTY()
    float MissionElapsedSeconds = 0.0f;

    UPROPERTY()
    float FriendlyHoldSeconds = 0.0f;

    UPROPERTY()
    float RivalHoldSeconds = 0.0f;

    UPROPERTY()
    uint8 OperationResult = 0;

    UPROPERTY()
    TArray<FFrontlineSavedBuilding> Buildings;

    UPROPERTY()
    TArray<FFrontlineSavedUnit> Units;

    UPROPERTY()
    TArray<FFrontlineSavedDeposit> Deposits;

    UPROPERTY()
    TArray<FFrontlineSavedRelay> Relays;

    UPROPERTY()
    TArray<FFrontlineProductionQueueSaveData> ProductionQueue;

    UPROPERTY()
    TArray<uint8> FogDiscoveredCells;
};
