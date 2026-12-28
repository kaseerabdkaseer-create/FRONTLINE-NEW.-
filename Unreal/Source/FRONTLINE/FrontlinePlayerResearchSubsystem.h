#pragma once

#include "CoreMinimal.h"
#include "Subsystems/WorldSubsystem.h"
#include "FrontlinePlayerResearchSubsystem.generated.h"

UENUM(BlueprintType)
enum class EFrontlinePlayerResearch : uint8
{
    AlloyRefinement UMETA(DisplayName = "Alloy Refinement"),
    PowerManagement UMETA(DisplayName = "Power Management"),
    LogisticsCoordination UMETA(DisplayName = "Logistics Coordination"),
    IndustrialAutomation UMETA(DisplayName = "Industrial Automation")
};

USTRUCT()
struct FFrontlinePlayerResearchCost
{
    GENERATED_BODY()

    UPROPERTY()
    float ResearchPoints = 0.0f;

    UPROPERTY()
    int64 Credits = 0;

    UPROPERTY()
    int64 Alloy = 0;

    UPROPERTY()
    int64 Energy = 0;
};

/**
 * Player-owned research. Completed friendly Research Labs generate points;
 * technology purchases spend the player's own wallet and persist in local saves.
 */
UCLASS()
class FRONTLINE_API UFrontlinePlayerResearchSubsystem : public UTickableWorldSubsystem
{
    GENERATED_BODY()

public:
    virtual void Tick(float DeltaTime) override;
    virtual TStatId GetStatId() const override;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Research")
    float GetResearchPoints() const { return ResearchPoints; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Research")
    int32 GetResearchLabCount() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Research")
    int32 GetResearchLevel(EFrontlinePlayerResearch Research) const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Research")
    int32 GetMaximumResearchLevel(EFrontlinePlayerResearch Research) const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Research")
    bool HasOperationalResearchLab() const { return GetResearchLabCount() > 0; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Research")
    bool CanUnlockNext(EFrontlinePlayerResearch Research) const;

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Research")
    bool TryUnlockNext(EFrontlinePlayerResearch Research, FText& OutFailureReason);

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Research")
    float GetAlloyYieldMultiplier() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Research")
    float GetPowerDemandMultiplier() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Research")
    float GetSurveyorEfficiencyMultiplier() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Research")
    int32 GetArmySupplyBonus() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Research")
    float GetConstructionTimeMultiplier() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Research")
    float GetUnitProductionSpeedMultiplier() const;

    void RestoreResearchState(
        float InResearchPoints,
        int32 InAlloyRefinementLevel,
        int32 InPowerManagementLevel,
        int32 InLogisticsCoordinationLevel,
        int32 InIndustrialAutomationLevel);

private:
    UPROPERTY(VisibleAnywhere, Category = "FRONTLINE|Research")
    float ResearchPoints = 0.0f;

    UPROPERTY(VisibleAnywhere, Category = "FRONTLINE|Research")
    int32 AlloyRefinementLevel = 0;

    UPROPERTY(VisibleAnywhere, Category = "FRONTLINE|Research")
    int32 PowerManagementLevel = 0;

    UPROPERTY(VisibleAnywhere, Category = "FRONTLINE|Research")
    int32 LogisticsCoordinationLevel = 0;

    UPROPERTY(VisibleAnywhere, Category = "FRONTLINE|Research")
    int32 IndustrialAutomationLevel = 0;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Research", meta = (ClampMin = "0.1"))
    float ResearchPointsPerLabSecond = 0.8f;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Research", meta = (ClampMin = "1.0"))
    float MaximumResearchPointStorage = 500.0f;

    bool GetNextCost(EFrontlinePlayerResearch Research, FFrontlinePlayerResearchCost& OutCost) const;
    void ApplyResearchLevel(EFrontlinePlayerResearch Research, int32 NewLevel);
};
