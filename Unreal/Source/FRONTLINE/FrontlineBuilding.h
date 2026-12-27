#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "FrontlineBuilding.generated.h"

class UStaticMesh;
class UStaticMeshComponent;
class UFrontlineDurabilityComponent;

UENUM(BlueprintType)
enum class EFrontlineBuildingType : uint8
{
    CommandHub UMETA(DisplayName = "Command Hub"),
    Workshop UMETA(DisplayName = "Workshop"),
    Generator UMETA(DisplayName = "Generator"),
    Extractor UMETA(DisplayName = "Extractor"),
    RelayBeacon UMETA(DisplayName = "Relay Beacon"),
    Bastion UMETA(DisplayName = "Bastion"),
    ResearchLab UMETA(DisplayName = "Research Lab"),
    Hangar UMETA(DisplayName = "Hangar"),
    Warehouse UMETA(DisplayName = "Warehouse"),
    TradeExchange UMETA(DisplayName = "Trade Exchange")
};

UENUM(BlueprintType)
enum class EFrontlineBuildingState : uint8
{
    Constructing UMETA(DisplayName = "Constructing"),
    Complete UMETA(DisplayName = "Complete"),
    Disabled UMETA(DisplayName = "Disabled")
};

/** A strategic facility with a grid footprint and an explicit construction state. */
UCLASS()
class FRONTLINE_API AFrontlineBuilding : public AActor
{
    GENERATED_BODY()

public:
    AFrontlineBuilding();

    virtual void Tick(float DeltaSeconds) override;

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Building")
    void ConfigureBuilding(
        EFrontlineBuildingType InType,
        bool bInFriendly,
        FIntPoint InFootprint,
        int64 InAlloyCost,
        int64 InEnergyCost,
        float InConstructionSeconds,
        float InModelHeight = 0.0f);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Building")
    void BeginConstruction();

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Building")
    void SetConstructionProgress(float NewProgress);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Building")
    bool SetSelected(bool bInSelected);

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Building")
    EFrontlineBuildingType GetBuildingType() const { return BuildingType; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Building")
    EFrontlineBuildingState GetBuildingState() const { return BuildingState; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Building")
    float GetModelHeight() const { return ModelHeight; }

    static float GetDefaultModelHeight(EFrontlineBuildingType Type);

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Building")
    bool IsFriendly() const { return bFriendly; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Building")
    bool IsPlacementPreview() const { return bIsPlacementPreview; }

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Building")
    void SetPlacementPreviewVisual(bool bEnablePreview, bool bCanPlace);

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Building")
    bool IsConstructionComplete() const { return BuildingState == EFrontlineBuildingState::Complete; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Building")
    bool IsOperational() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Building")
    UFrontlineDurabilityComponent* GetDurability() const { return Durability; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Building")
    float GetCurrentIntegrity() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Building")
    float GetMaximumIntegrity() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Building")
    bool CanBeDismantled() const { return BuildingType != EFrontlineBuildingType::CommandHub; }

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Production")
    void SetRallyPoint(const FVector& WorldLocation);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Production")
    void ClearRallyPoint();

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Production")
    bool HasRallyPoint() const { return bHasRallyPoint; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Production")
    FVector GetRallyPoint() const { return RallyPoint; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Building")
    FIntPoint GetFootprintCells() const { return FootprintCells; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Building")
    int64 GetAlloyBuildCost() const { return AlloyBuildCost; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Building")
    int64 GetEnergyBuildCost() const { return EnergyBuildCost; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Building")
    float GetConstructionProgress() const { return ConstructionProgress; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Building")
    float GetConstructionDuration() const { return ConstructionDuration; }

    void RestorePersistentState(
        EFrontlineBuildingType InType,
        EFrontlineBuildingState InState,
        bool bInFriendly,
        FIntPoint InFootprint,
        int64 InAlloyCost,
        int64 InEnergyCost,
        float InConstructionDuration,
        float InConstructionProgress,
        bool bInHasRallyPoint,
        const FVector& InRallyPoint,
        float InModelHeight = 0.0f);

protected:
    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Components")
    TObjectPtr<UStaticMeshComponent> VisualMesh;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Components")
    TObjectPtr<UFrontlineDurabilityComponent> Durability;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|Building")
    EFrontlineBuildingType BuildingType = EFrontlineBuildingType::CommandHub;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|Building")
    EFrontlineBuildingState BuildingState = EFrontlineBuildingState::Complete;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|Building")
    bool bFriendly = true;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|Building")
    FIntPoint FootprintCells = FIntPoint(4, 4);

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|Building")
    int64 AlloyBuildCost = 0;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|Building")
    int64 EnergyBuildCost = 0;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|Building")
    float ConstructionDuration = 1.0f;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|Building")
    float ConstructionProgress = 1.0f;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|Building")
    float ModelHeight = 280.0f;

    UPROPERTY()
    TObjectPtr<UStaticMesh> BlockoutMesh;

    UPROPERTY()
    TMap<EFrontlineBuildingType, TObjectPtr<UStaticMesh>> BuildingVisuals;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|Production", meta = (AllowPrivateAccess = "true"))
    FVector RallyPoint = FVector::ZeroVector;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|Production", meta = (AllowPrivateAccess = "true"))
    bool bHasRallyPoint = false;

private:
    bool bSelected = false;
    bool bIsPlacementPreview = false;
    FVector BaseVisualScale = FVector(4.0f, 4.0f, 1.5f);

    void UpdateVisualScale();
};
