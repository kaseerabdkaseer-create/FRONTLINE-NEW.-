#pragma once

#include "CoreMinimal.h"
#include "Subsystems/WorldSubsystem.h"
#include "FrontlineUnit.h"
#include "FrontlineProductionSubsystem.generated.h"

class AFrontlineBuilding;

USTRUCT(BlueprintType)
struct FFrontlineProductionQueueView
{
    GENERATED_BODY()

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Production")
    int32 QueueIndex = INDEX_NONE;

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Production")
    EFrontlineUnitRole UnitRole = EFrontlineUnitRole::Surveyor;

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Production")
    int64 AlloyCost = 0;

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Production")
    int64 EnergyCost = 0;

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Production")
    float Progress = 0.0f;

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Production")
    float DurationSeconds = 0.0f;
};

USTRUCT()
struct FFrontlineProductionQueueSaveData
{
    GENERATED_BODY()

    UPROPERTY()
    FVector FacilityLocation = FVector::ZeroVector;

    UPROPERTY()
    uint8 FacilityType = 0;

    UPROPERTY()
    uint8 UnitRole = 0;

    UPROPERTY()
    int64 AlloyCost = 0;

    UPROPERTY()
    int64 EnergyCost = 0;

    UPROPERTY()
    float DurationSeconds = 1.0f;

    UPROPERTY()
    float ProgressSeconds = 0.0f;
};

UCLASS()
class FRONTLINE_API UFrontlineProductionSubsystem : public UTickableWorldSubsystem
{
    GENERATED_BODY()

public:
    virtual void Tick(float DeltaTime) override;
    virtual TStatId GetStatId() const override;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Production")
    float GetCurrentProductionRateMultiplier() const;

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Production")
    bool TryQueueUnit(AFrontlineBuilding* Facility, EFrontlineUnitRole Role, FText& OutFailureReason);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Production")
    bool TryCancelQueueItem(AFrontlineBuilding* Facility, int32 QueueIndex, FText& OutFailureReason);

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Production")
    int32 GetQueueCount(AFrontlineBuilding* Facility) const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Production")
    int32 GetReservedUnitCount() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Production")
    int32 GetReservedUnitSupply() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Production")
    TArray<FFrontlineProductionQueueView> GetQueueView(AFrontlineBuilding* Facility) const;

    TArray<FFrontlineProductionQueueSaveData> ExportQueueState() const;
    void RestoreQueueState(const TArray<FFrontlineProductionQueueSaveData>& SavedItems);

protected:
    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Production", meta = (ClampMin = "1"))
    int32 MaximumQueueItemsPerFacility = 5;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Production", meta = (ClampMin = "0.0", ClampMax = "1.0"))
    float CancellationRefundFraction = 0.5f;

private:
    struct FProductionItem
    {
        TWeakObjectPtr<AFrontlineBuilding> Facility;
        EFrontlineUnitRole UnitRole = EFrontlineUnitRole::Surveyor;
        int64 AlloyCost = 0;
        int64 EnergyCost = 0;
        float DurationSeconds = 1.0f;
        float ProgressSeconds = 0.0f;
    };

    TArray<FProductionItem> ProductionQueue;

    bool GetUnitRecipe(
        EFrontlineBuildingType FacilityType,
        EFrontlineUnitRole Role,
        int64& OutAlloyCost,
        int64& OutEnergyCost,
        float& OutDurationSeconds) const;

    bool SpawnCompletedUnit(AFrontlineBuilding* Facility, EFrontlineUnitRole Role) const;
};
