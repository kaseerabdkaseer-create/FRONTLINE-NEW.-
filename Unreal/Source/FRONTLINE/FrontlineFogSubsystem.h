#pragma once

#include "CoreMinimal.h"
#include "Subsystems/WorldSubsystem.h"
#include "FrontlineFogSubsystem.generated.h"

/** Grid-based exploration and current visibility for the tactical theatre. */
UCLASS()
class FRONTLINE_API UFrontlineFogSubsystem : public UTickableWorldSubsystem
{
    GENERATED_BODY()

public:
    virtual void Initialize(FSubsystemCollectionBase& Collection) override;
    virtual void Tick(float DeltaTime) override;
    virtual TStatId GetStatId() const override;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Fog")
    bool IsWorldLocationVisible(const FVector& WorldLocation) const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Fog")
    bool IsWorldLocationDiscovered(const FVector& WorldLocation) const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Fog")
    bool IsWorldLocationInsideMap(const FVector& WorldLocation) const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Fog")
    int32 GetGridWidth() const { return GridWidth; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Fog")
    float GetGridCellSize() const { return GridCellSize; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Fog")
    float GetMapHalfExtent() const { return MapHalfExtent; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Fog")
    TArray<uint8> ExportDiscoveredCells() const { return DiscoveredCells; }

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Fog")
    void RestoreDiscoveredCells(const TArray<uint8>& SavedCells);

    uint8 GetCellState(int32 X, int32 Y) const;

private:
    static constexpr int32 GridWidth = 56;
    static constexpr float GridCellSize = 1000.0f;
    static constexpr float MapHalfExtent = 28000.0f;

    TArray<uint8> VisibleCells;
    TArray<uint8> DiscoveredCells;
    float AccumulatedTime = 0.0f;
    float UpdateIntervalSeconds = 0.25f;

    bool WorldToCell(const FVector& Location, FIntPoint& OutCell) const;
    int32 GetFlatIndex(int32 X, int32 Y) const;
    void RevealCircle(const FVector& WorldLocation, float Radius);
    void RecalculateVisibility();
};
