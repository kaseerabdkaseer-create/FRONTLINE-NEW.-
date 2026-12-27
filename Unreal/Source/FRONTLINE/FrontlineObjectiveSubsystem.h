#pragma once

#include "CoreMinimal.h"
#include "Subsystems/WorldSubsystem.h"
#include "FrontlineObjectiveSubsystem.generated.h"

UENUM(BlueprintType)
enum class EFrontlineOperationResult : uint8
{
    Ongoing UMETA(DisplayName = "Ongoing"),
    FriendlyVictory UMETA(DisplayName = "Friendly Victory"),
    RivalVictory UMETA(DisplayName = "Rival Victory")
};

UCLASS()
class FRONTLINE_API UFrontlineObjectiveSubsystem : public UTickableWorldSubsystem
{
    GENERATED_BODY()

public:
    virtual void Tick(float DeltaTime) override;
    virtual TStatId GetStatId() const override;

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

    void RestoreObjectiveProgress(float InFriendlyHoldSeconds, float InRivalHoldSeconds, EFrontlineOperationResult InResult);

protected:
    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Objectives", meta = (ClampMin = "1"))
    int32 RelaysRequiredToWin = 2;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Objectives", meta = (ClampMin = "1.0"))
    float RequiredHoldSeconds = 32.0f;

private:
    int32 FriendlyRelayCount = 0;
    int32 RivalRelayCount = 0;
    float FriendlyHoldSeconds = 0.0f;
    float RivalHoldSeconds = 0.0f;
    EFrontlineOperationResult OperationResult = EFrontlineOperationResult::Ongoing;
};
