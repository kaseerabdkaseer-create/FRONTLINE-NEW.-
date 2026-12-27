#pragma once

#include "CoreMinimal.h"
#include "Blueprint/UserWidget.h"
#include "FrontlineProductionWidget.generated.h"

class AFrontlineBuilding;
class UTextBlock;

enum class EFrontlineUnitRole : uint8;

/** Facility-scoped production queue and unit order panel. */
UCLASS()
class FRONTLINE_API UFrontlineProductionWidget : public UUserWidget
{
    GENERATED_BODY()

public:
    void SetFacility(AFrontlineBuilding* InFacility);

protected:
    virtual void NativeConstruct() override;
    virtual void NativeTick(const FGeometry& MyGeometry, float InDeltaTime) override;

private:
    UPROPERTY()
    TWeakObjectPtr<AFrontlineBuilding> Facility;

    UPROPERTY()
    TObjectPtr<UTextBlock> FacilityTitle;

    UPROPERTY()
    TObjectPtr<UTextBlock> QueueSummary;

    UPROPERTY()
    TObjectPtr<UTextBlock> StatusText;

    UFUNCTION()
    void HandleSurveyor();

    UFUNCTION()
    void HandleEngineer();

    UFUNCTION()
    void HandleSentinel();

    UFUNCTION()
    void HandleBulwark();

    UFUNCTION()
    void HandleAegis();

    UFUNCTION()
    void HandleVanguard();

    UFUNCTION()
    void HandleSkyguard();

    UFUNCTION()
    void HandleWraith();

    UFUNCTION()
    void HandleCancelNext();

    UFUNCTION()
    void HandleClose();

    void QueueRole(EFrontlineUnitRole Role);
    void UpdateQueueSummary();
};
