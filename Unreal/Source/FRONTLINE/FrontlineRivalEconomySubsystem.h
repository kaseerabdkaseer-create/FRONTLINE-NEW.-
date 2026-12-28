#pragma once

#include "CoreMinimal.h"
#include "Subsystems/WorldSubsystem.h"
#include "FrontlineBuilding.h"
#include "FrontlineObjectiveSubsystem.h"
#include "FrontlineRivalEconomySubsystem.generated.h"

class AFrontlineResourceDeposit;
struct FFrontlineBuildingPlan;

/**
 * Independent offline economy for the rival base.
 * This subsystem manages only resource income and facility construction;
 * combat behaviour remains outside this economic simulation.
 */
UCLASS()
class FRONTLINE_API UFrontlineRivalEconomySubsystem : public UTickableWorldSubsystem
{
    GENERATED_BODY()

public:
    virtual void Initialize(FSubsystemCollectionBase& Collection) override;
    virtual void Tick(float DeltaTime) override;
    virtual TStatId GetStatId() const override;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Rival Economy")
    int64 GetRivalCredits() const { return Credits; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Rival Economy")
    int64 GetRivalAlloy() const { return Alloy; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Rival Economy")
    int64 GetRivalEnergy() const { return Energy; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Rival Economy")
    int32 GetRivalBuildingCount() const { return CachedBuildingCount; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Rival Economy")
    bool IsRivalPowerShortageActive() const { return bPowerShortage; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Rival Economy")
    int64 GetAvailableAlloyStorage() const;

    int64 AddRivalAlloy(int64 RequestedAmount);

    float GetFractionalCreditsIncome() const { return FractionalCreditsIncome; }
    float GetFractionalAlloyIncome() const { return FractionalAlloyIncome; }
    float GetFractionalEnergyBalance() const { return FractionalEnergyBalance; }

    void ConfigureDifficulty(EFrontlineDifficulty InDifficulty, bool bResetLedger);
    EFrontlineDifficulty GetDifficulty() const { return DifficultyId; }

    void RestoreEconomyState(
        int64 InCredits,
        int64 InAlloy,
        int64 InEnergy,
        float InFractionalCreditsIncome = 0.0f,
        float InFractionalAlloyIncome = 0.0f,
        float InFractionalEnergyBalance = 0.0f);

private:
    int64 Credits = 1800;
    int64 Alloy = 720;
    int64 Energy = 520;

    int64 MaximumCredits = 9999999;
    int64 MaximumResourceStorage = 5000;

    float TickAccumulator = 0.0f;
    float BuildCooldownSeconds = 7.0f;
    float BuildTimer = 0.0f;
    float LogisticsProductionTimer = 0.0f;
    float IncomeMultiplier = 1.0f;
    int32 MaximumSurveyorCount = 2;
    EFrontlineDifficulty DifficultyId = EFrontlineDifficulty::Standard;
    bool bPowerShortage = false;
    int32 CachedBuildingCount = 0;
    int32 CandidateCursor = 0;

    // Fractional carry prevents sub-one-per-second rates being rounded up.
    float FractionalCreditsIncome = 0.0f;
    float FractionalAlloyIncome = 0.0f;
    float FractionalEnergyBalance = 0.0f;

    AFrontlineBuilding* FindRivalCommandHub() const;
    void SimulateOneSecond();
    void TryExpandRivalBase();
    bool TryConstructFacility(EFrontlineBuildingType Type, const FVector& HubLocation);
    bool IsRivalPlacementValid(
        const FVector& Location,
        const FFrontlineBuildingPlan& Plan) const;
    int32 CountRivalBuildings(EFrontlineBuildingType Type) const;
    int32 CountRivalBuildings() const;
    int32 GetFacilityLimit(EFrontlineBuildingType Type) const;
    EFrontlineBuildingType ChooseNextFacility() const;
    int64 GetCreditsCost(const FFrontlineBuildingPlan& Plan) const;
    AFrontlineBuilding* FindRivalWorkshop() const;
    AFrontlineResourceDeposit* FindNearestRivalDeposit(const FVector& Origin) const;
    int32 GetRivalSurveyorCount() const;
    void TryProduceRivalSurveyor();
};
