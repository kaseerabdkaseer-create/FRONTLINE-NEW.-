#pragma once

#include "CoreMinimal.h"
#include "Subsystems/GameInstanceSubsystem.h"
#include "FrontlineGeneralSubsystem.generated.h"

UENUM(BlueprintType)
enum class EFrontlineGeneralAbility : uint8
{
    LogisticsEfficiency UMETA(DisplayName = "Logistics Efficiency"),
    FieldService UMETA(DisplayName = "Field Service"),
    IndustrialPlanning UMETA(DisplayName = "Industrial Planning")
};

/** Player-side General progression, strategic skill points and limited command-point economy. */
UCLASS()
class FRONTLINE_API UFrontlineGeneralSubsystem : public UGameInstanceSubsystem
{
    GENERATED_BODY()

public:
    UFUNCTION(BlueprintPure, Category = "FRONTLINE|General")
    int32 GetGeneralRank() const { return GeneralRank; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|General")
    int32 GetGeneralExperience() const { return GeneralExperience; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|General")
    int32 GetGeneralSkillPoints() const { return GeneralSkillPoints; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|General")
    int32 GetCommandPoints() const { return CommandPoints; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|General")
    int32 GetCommandPointCapacity() const { return CommandPointCapacity; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|General")
    float GetProductionSpeedMultiplier() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|General")
    float GetSurveyorEfficiencyMultiplier() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|General")
    float GetRepairEfficiencyMultiplier() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|General")
    bool HasUnlockedAbility(EFrontlineGeneralAbility Ability) const;

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|General")
    bool TryUnlockAbility(EFrontlineGeneralAbility Ability, FText& OutFailureReason);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|General")
    bool TryPromote(FText& OutFailureReason);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|General")
    bool TryUseSupplyConvoy(FText& OutFailureReason);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|General")
    bool AwardFirstTimeRelayReward(FName RelayId);

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|General")
    bool HasReceivedRelayReward(FName RelayId) const;

    void RestoreProgression(
        int32 InRank,
        int32 InCommandPoints,
        const TArray<FName>& RewardedRelayIds,
        int32 InGeneralExperience,
        int32 InGeneralSkillPoints,
        const TArray<uint8>& UnlockedAbilityIds);

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|General")
    TArray<FName> GetRewardedRelayIds() const;

    TArray<uint8> GetUnlockedAbilityIds() const;

private:
    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|General", meta = (AllowPrivateAccess = "true"))
    int32 GeneralRank = 1;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|General", meta = (AllowPrivateAccess = "true"))
    int32 GeneralExperience = 0;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|General", meta = (AllowPrivateAccess = "true"))
    int32 GeneralSkillPoints = 1;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|General", meta = (AllowPrivateAccess = "true"))
    int32 CommandPoints = 3;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|General", meta = (AllowPrivateAccess = "true"))
    int32 CommandPointCapacity = 3;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|General", meta = (AllowPrivateAccess = "true"))
    TSet<FName> RewardedRelayIds;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|General", meta = (AllowPrivateAccess = "true"))
    TSet<EFrontlineGeneralAbility> UnlockedAbilities;

    void ClampProgression();
};
