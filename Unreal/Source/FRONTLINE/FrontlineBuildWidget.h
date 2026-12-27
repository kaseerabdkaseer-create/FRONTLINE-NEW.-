#pragma once

#include "CoreMinimal.h"
#include "Blueprint/UserWidget.h"
#include "FrontlineBuildWidget.generated.h"

enum class EFrontlineBuildingType : uint8;

/** Touch/mouse build catalogue. The controller handles the actual placement preview. */
UCLASS()
class FRONTLINE_API UFrontlineBuildWidget : public UUserWidget
{
    GENERATED_BODY()

protected:
    virtual void NativeConstruct() override;

private:
    UFUNCTION()
    void HandleWorkshop();

    UFUNCTION()
    void HandleGenerator();

    UFUNCTION()
    void HandleExtractor();

    UFUNCTION()
    void HandleRelay();

    UFUNCTION()
    void HandleBastion();

    UFUNCTION()
    void HandleResearch();

    UFUNCTION()
    void HandleHangar();

    UFUNCTION()
    void HandleWarehouse();

    UFUNCTION()
    void HandleTradeExchange();

    UFUNCTION()
    void HandleClose();

    void BeginPlacement(EFrontlineBuildingType Type);
};
