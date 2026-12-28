#pragma once

#include "CoreMinimal.h"
#include "Subsystems/WorldSubsystem.h"
#include "FrontlineEconomySimulationSubsystem.generated.h"

/** Applies building income, upkeep and storage effects to the authoritative economy. */
UCLASS()
class FRONTLINE_API UFrontlineEconomySimulationSubsystem : public UTickableWorldSubsystem
{
    GENERATED_BODY()

public:
    virtual void Tick(float DeltaTime) override;
    virtual TStatId GetStatId() const override;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Economy")
    int64 GetLastEnergyProduction() const { return LastEnergyProduction; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Economy")
    int64 GetLastEnergyUpkeep() const { return LastEnergyUpkeep; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Economy")
    int64 GetLastAlloyExtracted() const { return LastAlloyExtracted; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Economy")
    int64 GetLastRelayIncome() const { return LastRelayAlloyIncome + LastRelayEnergyIncome; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Economy")
    int64 GetLastRelayAlloyIncome() const { return LastRelayAlloyIncome; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Economy")
    int64 GetLastRelayEnergyIncome() const { return LastRelayEnergyIncome; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Economy")
    bool IsPowerShortageActive() const { return bPowerShortage; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Economy")
    float GetPowerOutputPerSecond() const { return LastPowerOutputPerSecond; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Economy")
    float GetPowerDemandPerSecond() const { return LastPowerDemandPerSecond; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Economy")
    float GetPowerSurplusPerSecond() const { return LastPowerOutputPerSecond - LastPowerDemandPerSecond; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Economy")
    float GetPowerEfficiencyMultiplier() const
    {
        if (!bPowerShortage || LastPowerDemandPerSecond <= 0.0f)
        {
            return 1.0f;
        }
        return FMath::Clamp(LastPowerOutputPerSecond / LastPowerDemandPerSecond, 0.40f, 0.85f);
    }

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Economy")
    void SetTrainingMode(bool bInTrainingMode) { bTrainingMode = bInTrainingMode; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Economy")
    int64 GetLastAutomaticMarketSale() const { return LastAutomaticMarketSale; }

protected:
    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "0.1"))
    float SimulationIntervalSeconds = 1.0f;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "0.0"))
    float BaseAlloyIncomePerSecond = 1.5f;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "0.0"))
    float BaseEnergyIncomePerSecond = 2.0f;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "0.0"))
    float GeneratorEnergyPerSecond = 4.8f;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "0.0"))
    float ExtractorAlloyPerSecond = 5.0f;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "0.0"))
    float FriendlyRelayAlloyPerSecond = 1.7f;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "0.0"))
    float FriendlyRelayEnergyPerSecond = 1.2f;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "0"))
    int64 BaseAlloyCapacity = 5000;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "0"))
    int64 BaseEnergyCapacity = 5000;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "0"))
    int64 WarehouseAlloyCapacityBonus = 1600;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "0"))
    int64 WarehouseEnergyCapacityBonus = 1600;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "1.0"))
    float AutomaticSellIntervalSeconds = 80.0f;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "0"))
    int64 AutomaticSellAlloyReserve = 160;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "1"))
    int32 AutomaticSellLotsPerInterval = 1;

private:
    float AccumulatedTime = 0.0f;
    float FractionalPassiveAlloyIncome = 0.0f;
    float FractionalAlloyIncome = 0.0f;
    float FractionalEnergyIncome = 0.0f;
    float FractionalEnergyUpkeep = 0.0f;
    float FractionalRelayAlloyIncome = 0.0f;

    int64 LastEnergyProduction = 0;
    int64 LastEnergyUpkeep = 0;
    int64 LastAlloyExtracted = 0;
    int64 LastRelayAlloyIncome = 0;
    int64 LastRelayEnergyIncome = 0;
    float LastPowerOutputPerSecond = 0.0f;
    float LastPowerDemandPerSecond = 0.0f;
    bool bPowerShortage = false;
    bool bTrainingMode = false;
    float AutomaticSellTimer = 0.0f;
    int64 LastAutomaticMarketSale = 0;

    void SimulateOneSecond();
};
