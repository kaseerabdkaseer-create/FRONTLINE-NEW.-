#pragma once

#include "CoreMinimal.h"
#include "Blueprint/UserWidget.h"
#include "FrontlineMarketWidget.generated.h"

class UTextBlock;
class UButton;

enum class EFrontlineResource : uint8;

/** Touch/mouse market interface over the authoritative local economy. */
UCLASS()
class FRONTLINE_API UFrontlineMarketWidget : public UUserWidget
{
    GENERATED_BODY()

protected:
    virtual void NativeConstruct() override;
    virtual void NativeTick(const FGeometry& MyGeometry, float InDeltaTime) override;

private:
    UPROPERTY()
    TObjectPtr<UTextBlock> SummaryText;

    UPROPERTY()
    TObjectPtr<UTextBlock> AlloyBuyLabel;

    UPROPERTY()
    TObjectPtr<UTextBlock> AlloySellLabel;

    UPROPERTY()
    TObjectPtr<UTextBlock> EnergyBuyLabel;

    UPROPERTY()
    TObjectPtr<UTextBlock> EnergySellLabel;

    UPROPERTY()
    TObjectPtr<UTextBlock> CloseLabel;

    UPROPERTY()
    TObjectPtr<UTextBlock> StatusText;

    UFUNCTION()
    void HandleBuyAlloy();

    UFUNCTION()
    void HandleSellAlloy();

    UFUNCTION()
    void HandleBuyEnergy();

    UFUNCTION()
    void HandleSellEnergy();

    UFUNCTION()
    void HandleClose();

    void ExecuteTrade(EFrontlineResource Resource, bool bBuy);
    void UpdateMarketSummary();
};
