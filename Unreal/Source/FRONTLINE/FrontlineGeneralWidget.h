#pragma once

#include "CoreMinimal.h"
#include "Blueprint/UserWidget.h"
#include "FrontlineGeneralWidget.generated.h"

class UButton;
class UTextBlock;

/** Player-facing General progression and Command Point actions. */
UCLASS()
class FRONTLINE_API UFrontlineGeneralWidget : public UUserWidget
{
    GENERATED_BODY()

protected:
    virtual void NativeConstruct() override;
    virtual void NativeTick(const FGeometry& MyGeometry, float InDeltaTime) override;

private:
    UPROPERTY()
    TObjectPtr<UTextBlock> SummaryText;

    UPROPERTY()
    TObjectPtr<UTextBlock> StatusText;

    UPROPERTY()
    TObjectPtr<UButton> PromoteButton;

    UPROPERTY()
    TObjectPtr<UButton> SupplyConvoyButton;

    UFUNCTION()
    void HandlePromote();

    UFUNCTION()
    void HandleSupplyConvoy();

    UFUNCTION()
    void HandleClose();

    void UpdateSummary();
};
