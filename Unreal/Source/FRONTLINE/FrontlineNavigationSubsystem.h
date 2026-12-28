#pragma once

#include "CoreMinimal.h"
#include "Subsystems/WorldSubsystem.h"
#include "FrontlineNavigationSubsystem.generated.h"

/** Grid A* routing around operational and disabled facility footprints. */
UCLASS()
class FRONTLINE_API UFrontlineNavigationSubsystem : public UWorldSubsystem
{
    GENERATED_BODY()

public:
    bool FindPath(
        const FVector& StartLocation,
        const FVector& GoalLocation,
        TArray<FVector>& OutPath,
        const AActor* IgnoredActor = nullptr) const;

    bool IsLocationWalkable(const FVector& WorldLocation, const AActor* IgnoredActor = nullptr) const;

private:
    static constexpr int32 GridWidth = 56;
    static constexpr float CellSize = 1000.0f;
    static constexpr float MapHalfExtent = 28000.0f;

    bool WorldToCell(const FVector& Location, FIntPoint& OutCell) const;
    FVector CellToWorld(const FIntPoint& Cell, float Z) const;
    int32 ToIndex(const int32 X, const int32 Y) const;
    FIntPoint FromIndex(const int32 Index) const;

    void BuildBlockedCells(const AActor* IgnoredActor, TSet<int32>& OutBlocked) const;
    bool FindNearestWalkable(
        const FIntPoint& DesiredCell,
        const TSet<int32>& Blocked,
        FIntPoint& OutCell) const;

    static float Heuristic(const FIntPoint& A, const FIntPoint& B);
};
