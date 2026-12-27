#pragma once

#include "CoreMinimal.h"
#include "FrontlineUnit.h"
#include "FrontlineSurveyorUnit.generated.h"

class AFrontlineBuilding;
class AFrontlineResourceDeposit;
class UStaticMeshComponent;

UENUM(BlueprintType)
enum class EFrontlineLogisticsState : uint8
{
    Idle UMETA(DisplayName = "Idle"),
    MovingToDeposit UMETA(DisplayName = "Moving to Deposit"),
    Gathering UMETA(DisplayName = "Gathering"),
    MovingToDropoff UMETA(DisplayName = "Moving to Drop-off"),
    WaitingForStorage UMETA(DisplayName = "Waiting for Storage")
};

/**
 * Surveyor supply cycle:
 * finite deposit -> bounded cargo -> friendly Command Hub/Warehouse -> banked Alloy.
 */
UCLASS()
class FRONTLINE_API AFrontlineSurveyorUnit : public AFrontlineUnit
{
    GENERATED_BODY()

public:
    AFrontlineSurveyorUnit();

    virtual void Tick(float DeltaSeconds) override;

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Logistics")
    bool BeginSupplyRun(AFrontlineResourceDeposit* Deposit);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Logistics")
    void CancelSupplyRun();

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Logistics")
    int64 GetCargoAlloy() const { return CargoAlloy; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Logistics")
    int64 GetCargoCapacity() const { return CargoCapacity; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Logistics")
    EFrontlineLogisticsState GetLogisticsState() const { return LogisticsState; }

    void RestoreCargoAlloy(int64 InCargoAlloy);

protected:
    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Components")
    TObjectPtr<UStaticMeshComponent> CargoVisual;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FRONTLINE|Logistics", meta = (ClampMin = "1"))
    int64 CargoCapacity = 120;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FRONTLINE|Logistics", meta = (ClampMin = "0.1"))
    float GatherRatePerSecond = 18.0f;

private:
    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|Logistics", meta = (AllowPrivateAccess = "true"))
    int64 CargoAlloy = 0;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|Logistics", meta = (AllowPrivateAccess = "true"))
    EFrontlineLogisticsState LogisticsState = EFrontlineLogisticsState::Idle;

    TWeakObjectPtr<AFrontlineResourceDeposit> AssignedDeposit;
    TWeakObjectPtr<AFrontlineBuilding> CurrentDropoff;
    float FractionalGatheredAlloy = 0.0f;
    float StateRetryTimer = 0.0f;

    void TickGathering(float DeltaSeconds);
    void TickDropoff(float DeltaSeconds);
    bool FindNearestValidDropoff(AFrontlineBuilding*& OutBuilding) const;
    void MoveToDeposit();
    void MoveToDropoff();
    void UpdateCargoVisual();
};
