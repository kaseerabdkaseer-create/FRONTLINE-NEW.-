#pragma once

#include "CoreMinimal.h"
#include "Subsystems/WorldSubsystem.h"
#include "FrontlineBuilding.h"
#include "FrontlineUnit.h"
#include "FrontlineCapacitySubsystem.generated.h"

USTRUCT(BlueprintType)
struct FFrontlineCapacitySnapshot
{
    GENERATED_BODY()

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Capacity")
    int32 ArmySupplyUsed = 0;

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Capacity")
    int32 ArmySupplyCapacity = 0;

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Capacity")
    int32 ActiveUnitCount = 0;

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Capacity")
    int32 QueuedUnitCount = 0;

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Capacity")
    int32 BuildingCount = 0;

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Capacity")
    int32 BuildingCapacity = 0;
};

/**
 * Authoritative player-side army supply and facility limits.
 * Queue reservations count before a unit is spawned, preventing oversubscription.
 */
UCLASS()
class FRONTLINE_API UFrontlineCapacitySubsystem : public UWorldSubsystem
{
    GENERATED_BODY()

public:
    static constexpr int32 MaximumArmySupply = 40;
    static constexpr int32 MaximumFriendlyBuildings = 24;
    static constexpr int32 BaseCommandHubSupply = 12;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Capacity")
    FFrontlineCapacitySnapshot GetCapacitySnapshot() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Capacity")
    int32 GetUnitSupplyCost(EFrontlineUnitRole Role) const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Capacity")
    int32 GetArmySupplyUsed() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Capacity")
    int32 GetArmySupplyCapacity() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Capacity")
    int32 GetActiveFriendlyUnitCount() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Capacity")
    int32 GetQueuedFriendlyUnitCount() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Capacity")
    int32 GetFriendlyBuildingCount(const AFrontlineBuilding* IgnoredBuilding = nullptr) const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Capacity")
    int32 GetBuildingLimit(EFrontlineBuildingType Type) const;

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Capacity")
    bool CanQueueUnit(EFrontlineUnitRole Role, FText& OutFailureReason) const;

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Capacity")
    bool CanBuildBuilding(
        EFrontlineBuildingType Type,
        const AFrontlineBuilding* IgnoredBuilding,
        FText& OutFailureReason) const;

private:
    int32 GetActiveFriendlyArmySupply() const;
    int32 GetBuildingTypeCount(EFrontlineBuildingType Type, const AFrontlineBuilding* IgnoredBuilding) const;
};
