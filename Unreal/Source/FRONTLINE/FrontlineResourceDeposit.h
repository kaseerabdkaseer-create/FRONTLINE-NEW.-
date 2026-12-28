#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "FrontlineResourceDeposit.generated.h"

class UStaticMeshComponent;

UCLASS()
class FRONTLINE_API AFrontlineResourceDeposit : public AActor
{
    GENERATED_BODY()

public:
    AFrontlineResourceDeposit();

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Logistics")
    int64 TakeAlloy(int64 RequestedAmount);

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Logistics")
    int64 GetRemainingAlloy() const { return RemainingAlloy; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Logistics")
    bool IsDepleted() const { return RemainingAlloy <= 0; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Logistics")
    int64 GetInitialAlloy() const { return InitialAlloy; }

    void RestoreRemainingAlloy(int64 InRemainingAlloy);

protected:
    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Components")
    TObjectPtr<UStaticMeshComponent> DepositMesh;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FRONTLINE|Logistics", meta = (ClampMin = "0"))
    int64 InitialAlloy = 9000;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|Logistics")
    int64 RemainingAlloy = 9000;

    virtual void BeginPlay() override;
};
