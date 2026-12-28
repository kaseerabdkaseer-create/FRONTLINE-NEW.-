#pragma once

#include "CoreMinimal.h"
#include "Subsystems/WorldSubsystem.h"
#include "FrontlineBuilding.h"
#include "FrontlineBuildSubsystem.generated.h"

USTRUCT(BlueprintType)
struct FFrontlineBuildingPlan
{
    GENERATED_BODY()

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Building")
    EFrontlineBuildingType BuildingType = EFrontlineBuildingType::Generator;

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Building")
    FIntPoint FootprintCells = FIntPoint(3, 3);

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Building")
    int64 AlloyCost = 0;

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Building")
    int64 EnergyCost = 0;

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Building")
    float ConstructionSeconds = 10.0f;

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Building")
    float ModelHeight = 250.0f;
};

/**
 * Grid placement, cost validation, moving/rotating completed facilities and salvage.
 * This is authoritative world logic; widgets only request these operations.
 */
UCLASS()
class FRONTLINE_API UFrontlineBuildSubsystem : public UWorldSubsystem
{
    GENERATED_BODY()

public:
    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Build")
    bool GetBuildingPlan(EFrontlineBuildingType Type, FFrontlineBuildingPlan& OutPlan, FText& OutFailureReason) const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Build")
    FVector SnapLocationToBuildGrid(const FVector& WorldLocation) const;

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Build")
    bool CanPlaceBuilding(
        EFrontlineBuildingType Type,
        const FVector& WorldLocation,
        float YawDegrees,
        const AFrontlineBuilding* IgnoredBuilding,
        FText& OutFailureReason) const;

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Build")
    AFrontlineBuilding* TryPlaceBuilding(
        EFrontlineBuildingType Type,
        const FVector& WorldLocation,
        float YawDegrees,
        FText& OutFailureReason);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Build")
    bool TryMoveBuilding(
        AFrontlineBuilding* Building,
        const FVector& DesiredWorldLocation,
        float RotationDeltaDegrees,
        FText& OutFailureReason);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Build")
    bool TryDismantleBuilding(AFrontlineBuilding* Building, FText& OutFailureReason);

protected:
    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Build", meta = (ClampMin = "50.0"))
    float GridCellSize = 300.0f;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Build", meta = (ClampMin = "1000.0"))
    float MapHalfExtent = 28000.0f;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Build", meta = (ClampMin = "0.0", ClampMax = "1.0"))
    float CompletedBuildingSalvageFraction = 0.35f;

private:
    bool FindBuildingPlan(EFrontlineBuildingType Type, FFrontlineBuildingPlan& OutPlan) const;
    static FVector2D GetFootprintHalfExtents(const FIntPoint& Footprint, float CellSize, float YawDegrees);
    float GetGroundPlaneHeight() const { return -55.0f; }
};
