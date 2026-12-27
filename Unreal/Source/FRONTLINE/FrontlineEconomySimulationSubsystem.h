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
    int64 GetLastRelayIncome() const { return LastRelayIncome; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Economy")
    bool IsPowerShortageActive() const { return bPowerShortage; }

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Economy")
    void SetTrainingMode(bool bInTrainingMode) { bTrainingMode = bInTrainingMode; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Economy")
    int64 GetLastAutomaticMarketSale() const { return LastAutomaticMarketSale; }

protected:
    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "0.1"))
    float SimulationIntervalSeconds = 1.0f;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "0.0"))
    float GeneratorEnergyPerSecond = 16.0f;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "0.0"))
    float ExtractorAlloyPerSecond = 8.0f;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "0.0"))
    float FriendlyRelayCreditsPerSecond = 3.0f;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "0"))
    int64 BaseAlloyCapacity = 2400;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "0"))
    int64 BaseEnergyCapacity = 2000;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "0"))
    int64 WarehouseAlloyCapacityBonus = 1000;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "0"))
    int64 WarehouseEnergyCapacityBonus = 800;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "1.0"))
    float AutomaticSellIntervalSeconds = 5.0f;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "0"))
    int64 AutomaticSellAlloyReserve = 700;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Economy", meta = (ClampMin = "1"))
    int32 AutomaticSellLotsPerInterval = 1;

private:
    float AccumulatedTime = 0.0f;
    float FractionalAlloyIncome = 0.0f;
    float FractionalEnergyIncome = 0.0f;
    float FractionalRelayCredits = 0.0f;

    int64 LastEnergyProduction = 0;
    int64 LastEnergyUpkeep = 0;
    int64 LastAlloyExtracted = 0;
    int64 LastRelayIncome = 0;
    bool bPowerShortage = false;
    bool bTrainingMode = false;
    float AutomaticSellTimer = 0.0f;
    int64 LastAutomaticMarketSale = 0;

    void SimulateOneSecond();
};
