#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "FrontlineUnit.generated.h"

class UStaticMeshComponent;
class UFrontlineDurabilityComponent;

UENUM(BlueprintType)
enum class EFrontlineUnitRole : uint8
{
    Surveyor UMETA(DisplayName = "Surveyor"),
    Engineer UMETA(DisplayName = "Engineer"),
    Sentinel UMETA(DisplayName = "Sentinel"),
    Bulwark UMETA(DisplayName = "Bulwark"),
    Aegis UMETA(DisplayName = "Aegis"),
    Vanguard UMETA(DisplayName = "Vanguard"),
    Skyguard UMETA(DisplayName = "Skyguard"),
    Wraith UMETA(DisplayName = "Wraith")
};

UENUM(BlueprintType)
enum class EFrontlineUnitOrder : uint8
{
    Idle UMETA(DisplayName = "Idle"),
    Move UMETA(DisplayName = "Move"),
    Hold UMETA(DisplayName = "Hold"),
    ReturnToBase UMETA(DisplayName = "Return to Base"),
    AttackTarget UMETA(DisplayName = "Attack Target"),
    RepairTarget UMETA(DisplayName = "Repair Target")
};

/**
 * First-pass unit actor. The blockout mesh is temporary; the role, order and
 * movement state are the stable simulation-facing contract.
 */
UCLASS()
class FRONTLINE_API AFrontlineUnit : public AActor
{
    GENERATED_BODY()

public:
    AFrontlineUnit();

    virtual void Tick(float DeltaSeconds) override;

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Unit")
    void IssueMoveOrder(const FVector& Destination);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Unit")
    void StopMovement();

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Unit")
    void HoldPosition();

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Unit")
    void SetSelected(bool bSelected);

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Unit")
    bool IsFriendly() const { return bFriendly; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Unit")
    bool IsSelected() const { return bSelected; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Unit")
    bool IsOperational() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Unit")
    UFrontlineDurabilityComponent* GetDurability() const { return Durability; }

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Unit")
    void IssueAttackOrder(AActor* Target);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Unit")
    void IssueRepairOrder(AActor* Target);

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Unit")
    float GetCurrentIntegrity() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Unit")
    float GetMaximumIntegrity() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Unit")
    EFrontlineUnitRole GetUnitRole() const { return UnitRole; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Unit")
    EFrontlineUnitOrder GetCurrentOrder() const { return CurrentOrder; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Veterancy")
    float GetExperience() const { return Experience; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Veterancy")
    int32 GetVeterancyRank() const { return VeterancyRank; }

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Veterancy")
    void AddExperience(float Amount);

    void RestoreVeterancy(float InExperience, int32 InRank);

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Unit")
    FVector GetMoveDestination() const { return MoveDestination; }

    void SetFriendly(bool bInFriendly);
    void SetUnitRole(EFrontlineUnitRole InRole);

    void RestorePersistentOrder(EFrontlineUnitOrder InOrder, const FVector& InDestination);

protected:
    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Components")
    TObjectPtr<UStaticMeshComponent> VisualMesh;

    UPROPERTY()
    TObjectPtr<UStaticMesh> BlockoutMesh;

    UPROPERTY()
    TMap<EFrontlineUnitRole, TObjectPtr<UStaticMesh>> UnitVisuals;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FRONTLINE|Unit")
    EFrontlineUnitRole UnitRole = EFrontlineUnitRole::Surveyor;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FRONTLINE|Unit")
    bool bFriendly = true;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FRONTLINE|Unit", meta = (ClampMin = "50.0"))
    float MoveSpeed = 430.0f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FRONTLINE|Unit", meta = (ClampMin = "1.0"))
    float ArrivalRadius = 85.0f;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|Unit")
    EFrontlineUnitOrder CurrentOrder = EFrontlineUnitOrder::Idle;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Components", meta = (AllowPrivateAccess = "true"))
    TObjectPtr<UFrontlineDurabilityComponent> Durability;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FRONTLINE|Unit", meta = (ClampMin = "1.0"))
    float AbstractImpactPower = 12.0f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FRONTLINE|Unit", meta = (ClampMin = "100.0"))
    float AbstractEngagementRadius = 850.0f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FRONTLINE|Unit", meta = (ClampMin = "0.1"))
    float ImpactIntervalSeconds = 1.1f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FRONTLINE|Unit", meta = (ClampMin = "1.0"))
    float RepairRatePerSecond = 16.0f;

private:
    FVector MoveDestination = FVector::ZeroVector;
    FVector BaseVisualScale = FVector(2.0f, 1.25f, 0.48f);
    bool bMoveOrderActive = false;
    bool bSelected = false;
    TArray<FVector> MovePathPoints;
    int32 MovePathIndex = 0;
    float PathRetryAccumulator = 0.0f;
    TWeakObjectPtr<AActor> CurrentOrderTarget;
    float ActionIntervalAccumulator = 0.0f;
    bool bRepairOrderActive = false;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|Veterancy")
    float Experience = 0.0f;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|Veterancy")
    int32 VeterancyRank = 0;

    static int32 CalculateVeterancyRank(float InExperience);
};
