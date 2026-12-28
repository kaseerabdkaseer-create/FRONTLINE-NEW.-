#pragma once

#include "CoreMinimal.h"
#include "Blueprint/UserWidget.h"
#include "FrontlineObjectiveSubsystem.h"
#include "FrontlineOperationSelectionWidget.generated.h"

class UButton;
class UTextBlock;

/** Touch-first pre-match operation, difficulty and available-theatre selection. */
UCLASS()
class FRONTLINE_API UFrontlineOperationSelectionWidget : public UUserWidget
{
    GENERATED_BODY()

protected:
    virtual void NativeConstruct() override;

private:
    EFrontlineOperationId SelectedOperation = EFrontlineOperationId::RelayBelt;
    EFrontlineDifficulty SelectedDifficulty = EFrontlineDifficulty::Standard;

    UPROPERTY()
    TObjectPtr<UTextBlock> SummaryText;

    UPROPERTY()
    TObjectPtr<UButton> RelayBeltButton;

    UPROPERTY()
    TObjectPtr<UButton> BlackoutButton;

    UPROPERTY()
    TObjectPtr<UButton> SupplyLineButton;

    UPROPERTY()
    TObjectPtr<UButton> FrontierHoldButton;

    UPROPERTY()
    TObjectPtr<UButton> FrontierSurveyButton;

    UPROPERTY()
    TObjectPtr<UButton> CasualButton;

    UPROPERTY()
    TObjectPtr<UButton> StandardButton;

    UPROPERTY()
    TObjectPtr<UButton> VeteranButton;

    UPROPERTY()
    TObjectPtr<UButton> LaunchButton;

    UFUNCTION()
    void HandleRelayBelt();

    UFUNCTION()
    void HandleBlackoutProtocol();

    UFUNCTION()
    void HandleSupplyLine();

    UFUNCTION()
    void HandleFrontierHold();

    UFUNCTION()
    void HandleFrontierSurvey();

    UFUNCTION()
    void HandleCasual();

    UFUNCTION()
    void HandleStandard();

    UFUNCTION()
    void HandleVeteran();

    UFUNCTION()
    void HandleLaunch();

    void RefreshSelection();
    void UpdateSummary();
};
