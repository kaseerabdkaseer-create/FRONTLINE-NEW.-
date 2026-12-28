#pragma once

#include "CoreMinimal.h"
#include "Subsystems/WorldSubsystem.h"
#include "FrontlineObjectiveSubsystem.generated.h"

UENUM(BlueprintType)
enum class EFrontlineOperationId : uint8
{
    RelayBelt UMETA(DisplayName = "Relay Belt"),
    BlackoutProtocol UMETA(DisplayName = "Blackout Protocol"),
    SupplyLine UMETA(DisplayName = "Supply Line"),
    FrontierHold UMETA(DisplayName = "Frontier Hold"),
    FrontierSurvey UMETA(DisplayName = "Frontier Survey")
};

UENUM(BlueprintType)
enum class EFrontlineDifficulty : uint8
{
    Casual UMETA(DisplayName = "Casual"),
    Standard UMETA(DisplayName = "Standard"),
    Veteran UMETA(DisplayName = "Veteran")
};

UENUM(BlueprintType)
enum class EFrontlineOperationResult : uint8
{
    Ongoing UMETA(DisplayName = "Ongoing"),
    FriendlyVictory UMETA(DisplayName = "Friendly Victory"),
    RivalVictory UMETA(DisplayName = "Rival Victory"),
    Draw UMETA(DisplayName = "Draw")
};

/** Match rules, objective timing and timeout score for one FRONTLINE operation. */
UCLASS()
class FRONTLINE_API UFrontlineObjectiveSubsystem : public UTickableWorldSubsystem
{
    GENERATED_BODY()

public:
    virtual void Initialize(FSubsystemCollectionBase& Collection) override;
    virtual void Tick(float DeltaTime) override;
    virtual TStatId GetStatId() const override;

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Objectives")
    void ConfigureOperation(
        EFrontlineOperationId InOperation,
        EFrontlineDifficulty InDifficulty = EFrontlineDifficulty::Standard);

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Objectives")
    EFrontlineDifficulty GetDifficultyId() const { return DifficultyId; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Objectives")
    EFrontlineOperationId GetOperationId() const { return OperationId; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Objectives")
    int32 GetFriendlyRelayCount() const { return FriendlyRelayCount; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Objectives")
    int32 GetRivalRelayCount() const { return RivalRelayCount; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Objectives")
    float GetFriendlyHoldProgress() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Objectives")
    float GetRivalHoldProgress() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Objectives")
    EFrontlineOperationResult GetOperationResult() const { return OperationResult; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Objectives")
    float GetFriendlyHoldSeconds() const { return FriendlyHoldSeconds; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Objectives")
    float GetRivalHoldSeconds() const { return RivalHoldSeconds; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Objectives")
    float GetMissionElapsedSeconds() const { return MissionElapsedSeconds; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Objectives")
    float GetMissionTimeLimitSeconds() const { return MissionTimeLimitSeconds; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Objectives")
    float GetMissionTimeRemainingSeconds() const
    {
        return FMath::Max(0.0f, MissionTimeLimitSeconds - MissionElapsedSeconds);
    }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Objectives")
    float GetMissionOpeningSeconds() const { return MissionOpeningSeconds; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Objectives")
    bool IsCentralRelayOperation() const { return bCentralRelayOperation; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Objectives")
    float GetFriendlyTimeoutScore() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Objectives")
    float GetRivalTimeoutScore() const;

    void RestoreMissionState(
        EFrontlineOperationId InOperation,
        float InElapsedSeconds,
        float InFriendlyHoldSeconds,
        float InRivalHoldSeconds,
        EFrontlineOperationResult InResult,
        EFrontlineDifficulty InDifficulty = EFrontlineDifficulty::Standard);

protected:
    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Objectives")
    EFrontlineOperationId DefaultOperation = EFrontlineOperationId::RelayBelt;

private:
    EFrontlineOperationId OperationId = EFrontlineOperationId::RelayBelt;
    EFrontlineDifficulty DifficultyId = EFrontlineDifficulty::Standard;
    int32 RelaysRequiredToWin = 2;
    float RequiredHoldSeconds = 65.0f;
    float MissionTimeLimitSeconds = 900.0f;
    float MissionOpeningSeconds = 0.0f;
    bool bCentralRelayOperation = false;
    FName CentralRelayId = TEXT("Relay_02");

    int32 FriendlyRelayCount = 0;
    int32 RivalRelayCount = 0;
    float FriendlyHoldSeconds = 0.0f;
    float RivalHoldSeconds = 0.0f;
    float MissionElapsedSeconds = 0.0f;
    float RivalResourcesForScore = 420.0f;
    EFrontlineOperationResult OperationResult = EFrontlineOperationResult::Ongoing;

    void ApplyOperationRules(EFrontlineOperationId InOperation, bool bResetEconomy);
    void ApplyDifficultyRules();
    float CalculateTimeoutScore(bool bFriendlyTeam) const;
    void ResolveTimeout();
};
