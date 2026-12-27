#pragma once

#include "CoreMinimal.h"
#include "Components/ActorComponent.h"
#include "FrontlineDurabilityComponent.generated.h"

DECLARE_DYNAMIC_MULTICAST_DELEGATE_OneParam(FFrontlineActorDisabledSignature, AActor*, DisabledActor);

/** Abstract integrity for buildings and units. No weapon-specific implementation. */
UCLASS(ClassGroup = (FRONTLINE), meta = (BlueprintSpawnableComponent))
class FRONTLINE_API UFrontlineDurabilityComponent : public UActorComponent
{
    GENERATED_BODY()

public:
    UFrontlineDurabilityComponent();

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Integrity")
    float GetCurrentIntegrity() const { return CurrentIntegrity; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Integrity")
    float GetMaximumIntegrity() const { return MaximumIntegrity; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Integrity")
    float GetIntegrityFraction() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Integrity")
    bool IsDisabled() const { return bDisabled; }

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Integrity")
    float ApplyImpact(float Amount);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Integrity")
    float RestoreIntegrity(float Amount);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Integrity")
    void RestoreSavedIntegrity(float SavedCurrentIntegrity, float SavedMaximumIntegrity);

    UPROPERTY(BlueprintAssignable, Category = "FRONTLINE|Integrity")
    FFrontlineActorDisabledSignature OnDisabled;

protected:
    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FRONTLINE|Integrity", meta = (ClampMin = "1.0"))
    float MaximumIntegrity = 100.0f;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|Integrity")
    float CurrentIntegrity = 100.0f;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|Integrity")
    bool bDisabled = false;

    virtual void BeginPlay() override;

private:
    void DisableOwner();
};
