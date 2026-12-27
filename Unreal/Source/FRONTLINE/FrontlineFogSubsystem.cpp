#include "FrontlineFogSubsystem.h"

#include "FrontlineBuilding.h"
#include "FrontlineRelayBeacon.h"
#include "FrontlineUnit.h"

#include "Engine/World.h"
#include "EngineUtils.h"

void UFrontlineFogSubsystem::Initialize(FSubsystemCollectionBase& Collection)
{
    Super::Initialize(Collection);

    const int32 CellCount = GridWidth * GridWidth;
    VisibleCells.Init(0, CellCount);
    DiscoveredCells.Init(0, CellCount);
}

TStatId UFrontlineFogSubsystem::GetStatId() const
{
    RETURN_QUICK_DECLARE_CYCLE_STAT(UFrontlineFogSubsystem, STATGROUP_Tickables);
}

void UFrontlineFogSubsystem::Tick(const float DeltaTime)
{
    if (DeltaTime <= 0.0f || !GetWorld())
    {
        return;
    }

    AccumulatedTime += DeltaTime;
    if (AccumulatedTime < UpdateIntervalSeconds)
    {
        return;
    }

    AccumulatedTime = 0.0f;
    RecalculateVisibility();
}

bool UFrontlineFogSubsystem::IsWorldLocationInsideMap(const FVector& WorldLocation) const
{
    return FMath::Abs(WorldLocation.X) <= MapHalfExtent &&
           FMath::Abs(WorldLocation.Y) <= MapHalfExtent;
}

bool UFrontlineFogSubsystem::WorldToCell(const FVector& Location, FIntPoint& OutCell) const
{
    if (!IsWorldLocationInsideMap(Location))
    {
        return false;
    }

    const int32 X = FMath::FloorToInt((Location.X + MapHalfExtent) / GridCellSize);
    const int32 Y = FMath::FloorToInt((Location.Y + MapHalfExtent) / GridCellSize);

    OutCell.X = FMath::Clamp(X, 0, GridWidth - 1);
    OutCell.Y = FMath::Clamp(Y, 0, GridWidth - 1);
    return true;
}

int32 UFrontlineFogSubsystem::GetFlatIndex(const int32 X, const int32 Y) const
{
    return Y * GridWidth + X;
}

bool UFrontlineFogSubsystem::IsWorldLocationVisible(const FVector& WorldLocation) const
{
    FIntPoint Cell;
    if (!WorldToCell(WorldLocation, Cell))
    {
        return false;
    }

    const int32 Index = GetFlatIndex(Cell.X, Cell.Y);
    return VisibleCells.IsValidIndex(Index) && VisibleCells[Index] != 0;
}

bool UFrontlineFogSubsystem::IsWorldLocationDiscovered(const FVector& WorldLocation) const
{
    FIntPoint Cell;
    if (!WorldToCell(WorldLocation, Cell))
    {
        return false;
    }

    const int32 Index = GetFlatIndex(Cell.X, Cell.Y);
    return DiscoveredCells.IsValidIndex(Index) && DiscoveredCells[Index] != 0;
}

uint8 UFrontlineFogSubsystem::GetCellState(const int32 X, const int32 Y) const
{
    if (X < 0 || Y < 0 || X >= GridWidth || Y >= GridWidth)
    {
        return 0;
    }

    const int32 Index = GetFlatIndex(X, Y);
    if (!VisibleCells.IsValidIndex(Index) || !DiscoveredCells.IsValidIndex(Index))
    {
        return 0;
    }

    return VisibleCells[Index] != 0 ? 2 : (DiscoveredCells[Index] != 0 ? 1 : 0);
}

void UFrontlineFogSubsystem::RestoreDiscoveredCells(const TArray<uint8>& SavedCells)
{
    const int32 CellCount = GridWidth * GridWidth;
    DiscoveredCells.Init(0, CellCount);

    const int32 CopyCount = FMath::Min(CellCount, SavedCells.Num());
    for (int32 Index = 0; Index < CopyCount; ++Index)
    {
        DiscoveredCells[Index] = SavedCells[Index] != 0 ? 1 : 0;
    }

    // Current visibility is derived from live friendly units and facilities,
    // never blindly restored from a save file.
    VisibleCells.Init(0, CellCount);
    AccumulatedTime = UpdateIntervalSeconds;
}

void UFrontlineFogSubsystem::RevealCircle(const FVector& WorldLocation, const float Radius)
{
    FIntPoint CenterCell;
    if (!WorldToCell(WorldLocation, CenterCell))
    {
        return;
    }

    const int32 CellRadius = FMath::CeilToInt(Radius / GridCellSize);
    const float RadiusSquared = FMath::Square(Radius);

    for (int32 Y = FMath::Max(0, CenterCell.Y - CellRadius);
         Y <= FMath::Min(GridWidth - 1, CenterCell.Y + CellRadius);
         ++Y)
    {
        for (int32 X = FMath::Max(0, CenterCell.X - CellRadius);
             X <= FMath::Min(GridWidth - 1, CenterCell.X + CellRadius);
             ++X)
        {
            const FVector CellCenter(
                -MapHalfExtent + (static_cast<float>(X) + 0.5f) * GridCellSize,
                -MapHalfExtent + (static_cast<float>(Y) + 0.5f) * GridCellSize,
                WorldLocation.Z);

            if (FVector::DistSquared2D(CellCenter, WorldLocation) <= RadiusSquared)
            {
                const int32 Index = GetFlatIndex(X, Y);
                VisibleCells[Index] = 1;
                DiscoveredCells[Index] = 1;
            }
        }
    }
}

void UFrontlineFogSubsystem::RecalculateVisibility()
{
    VisibleCells.Init(0, GridWidth * GridWidth);

    for (TActorIterator<AFrontlineUnit> It(GetWorld()); It; ++It)
    {
        const AFrontlineUnit* Unit = *It;
        if (!IsValid(Unit) || !Unit->IsFriendly() || !Unit->IsOperational())
        {
            continue;
        }

        const float VisionRadius = Unit->GetUnitRole() == EFrontlineUnitRole::Surveyor
            ? 2400.0f
            : 1750.0f;
        RevealCircle(Unit->GetActorLocation(), VisionRadius);
    }

    for (TActorIterator<AFrontlineBuilding> It(GetWorld()); It; ++It)
    {
        const AFrontlineBuilding* Building = *It;
        if (!IsValid(Building) || !Building->IsFriendly() || !Building->IsOperational())
        {
            continue;
        }

        const float VisionRadius = Building->GetBuildingType() == EFrontlineBuildingType::CommandHub
            ? 3600.0f
            : 1300.0f;
        RevealCircle(Building->GetActorLocation(), VisionRadius);
    }

    for (TActorIterator<AFrontlineRelayBeacon> It(GetWorld()); It; ++It)
    {
        const AFrontlineRelayBeacon* Relay = *It;
        if (!IsValid(Relay) || Relay->GetOwnerTeam() != EFrontlineRelayOwner::Friendly || Relay->IsContested())
        {
            continue;
        }

        RevealCircle(Relay->GetActorLocation(), 2100.0f);
    }

    // Hide opposing mobile units unless a friendly sensor currently sees them.
    // Previously discovered buildings remain marked on the minimap at their
    // last-known static position, but their 3D models stay inside the fog.
    for (TActorIterator<AFrontlineUnit> It(GetWorld()); It; ++It)
    {
        AFrontlineUnit* Unit = *It;
        if (!IsValid(Unit) || Unit->IsFriendly())
        {
            continue;
        }

        Unit->SetActorHiddenInGame(!Unit->IsOperational() || !IsWorldLocationVisible(Unit->GetActorLocation()));
    }

    for (TActorIterator<AFrontlineBuilding> It(GetWorld()); It; ++It)
    {
        AFrontlineBuilding* Building = *It;
        if (!IsValid(Building) || Building->IsFriendly())
        {
            continue;
        }

        Building->SetActorHiddenInGame(!Building->IsOperational() || !IsWorldLocationVisible(Building->GetActorLocation()));
    }
}
