#pragma once

#include "CoreMinimal.h"
#include "Blueprint/UserWidget.h"
#include "FrontlineObjectiveSubsystem.h"
#include "FrontlineOperationWidget.generated.h"

class UButton;
class UTextBlock;
class UVerticalBox;

UCLASS()
class FRONTLINE_API UFrontlineOperationWidget : public UUserWidget
{
    GENERATED_BODY()

public:
    virtual void NativeConstruct() override;

private:
    UPROPERTY()
    TObjectPtr<UTextBlock> SelectedSummary;

    UPROPERTY()
    TArray<TObjectPtr<UButton>> OperationButtons;

    EFrontlineOperationId SelectedOperation = EFrontlineOperationId::RelayBelt;

    void AddOperationCard(
        const FString& AssetName,
        const FString& Title,
        const FString& Description,
        EFrontlineOperationId Operation,
        UVerticalBox* Parent);

    void SelectOperation(EFrontlineOperationId Operation);
    void HandleRelayBelt();
    void HandleBlackoutProtocol();
    void HandleSupplyLine();
    void HandleFrontierHold();
    void HandleFrontierSurvey();

    UFUNCTION()
    void HandleStartOperation();
};
