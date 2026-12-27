#pragma once

#include "CoreMinimal.h"
#include "Subsystems/GameInstanceSubsystem.h"
#include "FrontlineGeneralSubsystem.generated.h"

/** Player-side General progression and limited command-point economy. */
UCLASS()
class FRONTLINE_API UFrontlineGeneralSubsystem : public UGameInstanceSubsystem
{
    GENERATED_BODY()

public:
    UFUNCTION(BlueprintPure, Category = "FRONTLINE|General")
    int32 GetGeneralRank() const { return GeneralRank; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|General")
    int32 GetCommandPoints() const { return CommandPoints; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|General")
    int32 GetCommandPointCapacity() const { return CommandPointCapacity; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|General")
    float GetProductionSpeedMultiplier() const;

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|General")
    bool TryPromote(FText& OutFailureReason);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|General")
    bool TryUseSupplyConvoy(FText& OutFailureReason);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|General")
    bool AwardFirstTimeRelayReward(FName RelayId);

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|General")
    bool HasReceivedRelayReward(FName RelayId) const;

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|General")
    void RestoreProgression(int32 InRank, int32 InCommandPoints, const TArray<FName>& RewardedRelayIds);

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|General")
    TArray<FName> GetRewardedRelayIds() const;

private:
    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|General", meta = (AllowPrivateAccess = "true"))
    int32 GeneralRank = 1;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|General", meta = (AllowPrivateAccess = "true"))
    int32 CommandPoints = 3;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|General", meta = (AllowPrivateAccess = "true"))
    int32 CommandPointCapacity = 3;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|General", meta = (AllowPrivateAccess = "true"))
    TSet<FName> RewardedRelayIds;

    void ClampProgression();
};
