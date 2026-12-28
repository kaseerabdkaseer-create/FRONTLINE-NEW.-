#include "FrontlineOperationSelectionWidget.h"

#include "FrontlinePlayerController.h"

#include "Blueprint/WidgetTree.h"
#include "Components/Border.h"
#include "Components/Button.h"
#include "Components/ScrollBox.h"
#include "Components/TextBlock.h"
#include "Components/VerticalBox.h"
#include "Components/VerticalBoxSlot.h"
#include "Engine/World.h"
#include "GameFramework/PlayerController.h"

namespace FrontlineOperationSelectionUI
{
    const FLinearColor BackgroundColor(0.018f, 0.032f, 0.048f, 0.98f);
    const FLinearColor CardColor(0.055f, 0.085f, 0.11f, 1.0f);
    const FLinearColor SelectedColor(0.10f, 0.34f, 0.39f, 1.0f);
    const FLinearColor AccentColor(0.33f, 0.86f, 0.86f, 1.0f);
    const FLinearColor TextColor(0.91f, 0.95f, 0.97f, 1.0f);
    const FLinearColor MutedColor(0.60f, 0.70f, 0.75f, 1.0f);

    UTextBlock* AddText(
        UWidgetTree* Tree,
        UVerticalBox* Parent,
        const FString& Text,
        const FLinearColor& Color,
        const float Padding = 5.0f)
    {
        if (!Tree || !Parent)
        {
            return nullptr;
        }

        UTextBlock* Label = Tree->ConstructWidget<UTextBlock>();
        Label->SetText(FText::FromString(Text));
        Label->SetColorAndOpacity(FSlateColor(Color));
        Label->SetAutoWrapText(true);

        if (UVerticalBoxSlot* Slot = Parent->AddChildToVerticalBox(Label))
        {
            Slot->SetPadding(FMargin(0.0f, Padding));
        }

        return Label;
    }

    UButton* AddButton(
        UWidgetTree* Tree,
        UVerticalBox* Parent,
        const FString& Text,
        const FLinearColor& Color = CardColor,
        const float MinHeight = 48.0f)
    {
        if (!Tree || !Parent)
        {
            return nullptr;
        }

        UButton* Button = Tree->ConstructWidget<UButton>();
        Button->SetIsFocusable(true);
        Button->SetBackgroundColor(Color);
        Button->SetClickMethod(EButtonClickMethod::Down);
        Button->SetTouchMethod(EButtonTouchMethod::Down);
        Button->SetPressMethod(EButtonPressMethod::Down);
        Button->SetContentPadding(FMargin(12.0f, 9.0f));

        UTextBlock* Label = Tree->ConstructWidget<UTextBlock>();
        Label->SetText(FText::FromString(Text));
        Label->SetColorAndOpacity(FSlateColor(TextColor));
        Label->SetJustification(ETextJustify::Center);
        Label->SetAutoWrapText(true);
        Button->AddChild(Label);

        if (UVerticalBoxSlot* Slot = Parent->AddChildToVerticalBox(Button))
        {
            Slot->SetPadding(FMargin(0.0f, 3.0f));
            Slot->SetSize(FSlateChildSize(ESlateSizeRule::Automatic));
        }

        return Button;
    }
}

void UFrontlineOperationSelectionWidget::NativeConstruct()
{
    Super::NativeConstruct();

    if (!WidgetTree)
    {
        return;
    }

    UBorder* Background = WidgetTree->ConstructWidget<UBorder>();
    Background->SetBrushColor(FrontlineOperationSelectionUI::BackgroundColor);
    Background->SetPadding(FMargin(14.0f));
    WidgetTree->RootWidget = Background;

    UScrollBox* Scroll = WidgetTree->ConstructWidget<UScrollBox>();
    Scroll->SetOrientation(EOrientation::Orient_Vertical);
    Scroll->SetScrollBarVisibility(ESlateVisibility::Auto);
    Background->SetContent(Scroll);

    UVerticalBox* Layout = WidgetTree->ConstructWidget<UVerticalBox>();
    Scroll->AddChild(Layout);

    FrontlineOperationSelectionUI::AddText(
        WidgetTree, Layout, TEXT("FRONTLINE  /  OPERATION SELECT"),
        FrontlineOperationSelectionUI::AccentColor, 3.0f);

    FrontlineOperationSelectionUI::AddText(
        WidgetTree, Layout, TEXT("Choose an operation and opponent difficulty before entering the theatre."),
        FrontlineOperationSelectionUI::TextColor, 5.0f);

    FrontlineOperationSelectionUI::AddText(
        WidgetTree, Layout, TEXT("AVAILABLE THEATRE"),
        FrontlineOperationSelectionUI::AccentColor, 7.0f);

    FrontlineOperationSelectionUI::AddText(
        WidgetTree, Layout,
        TEXT("FRONTIER TEST RANGE  /  Current playable development map"),
        FrontlineOperationSelectionUI::TextColor, 2.0f);

    FrontlineOperationSelectionUI::AddText(
        WidgetTree, Layout,
        TEXT("One theatre is available in this build. Additional maps will appear here after their terrain and objectives are completed."),
        FrontlineOperationSelectionUI::MutedColor, 3.0f);

    FrontlineOperationSelectionUI::AddText(
        WidgetTree, Layout, TEXT("SELECT OPERATION"),
        FrontlineOperationSelectionUI::AccentColor, 7.0f);

    RelayBeltButton = FrontlineOperationSelectionUI::AddButton(
        WidgetTree, Layout, TEXT("RELAY BELT  /  Capture and hold two relay points"));
    if (RelayBeltButton)
    {
        RelayBeltButton->OnClicked.AddDynamic(this, &UFrontlineOperationSelectionWidget::HandleRelayBelt);
    }

    BlackoutButton = FrontlineOperationSelectionUI::AddButton(
        WidgetTree, Layout, TEXT("BLACKOUT PROTOCOL  /  Secure the central relay"));
    if (BlackoutButton)
    {
        BlackoutButton->OnClicked.AddDynamic(this, &UFrontlineOperationSelectionWidget::HandleBlackoutProtocol);
    }

    SupplyLineButton = FrontlineOperationSelectionUI::AddButton(
        WidgetTree, Layout, TEXT("SUPPLY LINE  /  Resource and logistics focused"));
    if (SupplyLineButton)
    {
        SupplyLineButton->OnClicked.AddDynamic(this, &UFrontlineOperationSelectionWidget::HandleSupplyLine);
    }

    FrontierHoldButton = FrontlineOperationSelectionUI::AddButton(
        WidgetTree, Layout, TEXT("FRONTIER HOLD  /  Extended relay-control operation"));
    if (FrontierHoldButton)
    {
        FrontierHoldButton->OnClicked.AddDynamic(this, &UFrontlineOperationSelectionWidget::HandleFrontierHold);
    }

    FrontierSurveyButton = FrontlineOperationSelectionUI::AddButton(
        WidgetTree, Layout, TEXT("FRONTIER SURVEY  /  Long-form survey and supply operation"));
    if (FrontierSurveyButton)
    {
        FrontierSurveyButton->OnClicked.AddDynamic(this, &UFrontlineOperationSelectionWidget::HandleFrontierSurvey);
    }

    FrontlineOperationSelectionUI::AddText(
        WidgetTree, Layout, TEXT("OPPONENT ECONOMY"),
        FrontlineOperationSelectionUI::AccentColor, 8.0f);

    UVerticalBox* DifficultyRow = WidgetTree->ConstructWidget<UVerticalBox>();
    Layout->AddChildToVerticalBox(DifficultyRow);

    CasualButton = FrontlineOperationSelectionUI::AddButton(
        WidgetTree, DifficultyRow, TEXT("CASUAL  /  Slower rival expansion"), FrontlineOperationSelectionUI::CardColor, 46.0f);
    if (CasualButton)
    {
        CasualButton->OnClicked.AddDynamic(this, &UFrontlineOperationSelectionWidget::HandleCasual);
    }

    StandardButton = FrontlineOperationSelectionUI::AddButton(
        WidgetTree, DifficultyRow, TEXT("STANDARD  /  Balanced rival economy"), FrontlineOperationSelectionUI::CardColor, 46.0f);
    if (StandardButton)
    {
        StandardButton->OnClicked.AddDynamic(this, &UFrontlineOperationSelectionWidget::HandleStandard);
    }

    VeteranButton = FrontlineOperationSelectionUI::AddButton(
        WidgetTree, DifficultyRow, TEXT("VETERAN  /  Faster rival growth"), FrontlineOperationSelectionUI::CardColor, 46.0f);
    if (VeteranButton)
    {
        VeteranButton->OnClicked.AddDynamic(this, &UFrontlineOperationSelectionWidget::HandleVeteran);
    }

    SummaryText = FrontlineOperationSelectionUI::AddText(
        WidgetTree, Layout, TEXT(""), FrontlineOperationSelectionUI::MutedColor, 8.0f);

    LaunchButton = FrontlineOperationSelectionUI::AddButton(
        WidgetTree, Layout, TEXT("START OPERATION"), FrontlineOperationSelectionUI::SelectedColor, 58.0f);
    if (LaunchButton)
    {
        LaunchButton->OnClicked.AddDynamic(this, &UFrontlineOperationSelectionWidget::HandleLaunch);
    }

    int32 ViewportWidth = 0;
    int32 ViewportHeight = 0;
    if (APlayerController* Player = GetOwningPlayer())
    {
        Player->GetViewportSize(ViewportWidth, ViewportHeight);
    }

    const float SafeWidth = ViewportWidth > 0
        ? FMath::Clamp(static_cast<float>(ViewportWidth) - 28.0f, 300.0f, 520.0f)
        : 380.0f;
    const float SafeHeight = ViewportHeight > 0
        ? FMath::Clamp(static_cast<float>(ViewportHeight) - 44.0f, 420.0f, 760.0f)
        : 620.0f;

    SetDesiredSizeInViewport(FVector2D(SafeWidth, SafeHeight));
    SetAlignmentInViewport(FVector2D(0.5f, 0.5f));
    SetPositionInViewport(FVector2D(
        static_cast<float>(ViewportWidth) * 0.5f,
        static_cast<float>(ViewportHeight) * 0.5f), false);

    RefreshSelection();
    UpdateSummary();
}

void UFrontlineOperationSelectionWidget::RefreshSelection()
{
    const auto SetSelected = [](UButton* Button, const bool bSelected)
    {
        if (IsValid(Button))
        {
            Button->SetBackgroundColor(
                bSelected
                    ? FrontlineOperationSelectionUI::SelectedColor
                    : FrontlineOperationSelectionUI::CardColor);
        }
    };

    SetSelected(RelayBeltButton, SelectedOperation == EFrontlineOperationId::RelayBelt);
    SetSelected(BlackoutButton, SelectedOperation == EFrontlineOperationId::BlackoutProtocol);
    SetSelected(SupplyLineButton, SelectedOperation == EFrontlineOperationId::SupplyLine);
    SetSelected(FrontierHoldButton, SelectedOperation == EFrontlineOperationId::FrontierHold);
    SetSelected(FrontierSurveyButton, SelectedOperation == EFrontlineOperationId::FrontierSurvey);

    SetSelected(CasualButton, SelectedDifficulty == EFrontlineDifficulty::Casual);
    SetSelected(StandardButton, SelectedDifficulty == EFrontlineDifficulty::Standard);
    SetSelected(VeteranButton, SelectedDifficulty == EFrontlineDifficulty::Veteran);
}

void UFrontlineOperationSelectionWidget::UpdateSummary()
{
    if (!SummaryText)
    {
        return;
    }

    const UEnum* OperationEnum = StaticEnum<EFrontlineOperationId>();
    const UEnum* DifficultyEnum = StaticEnum<EFrontlineDifficulty>();
    const FString OperationName = OperationEnum
        ? OperationEnum->GetDisplayNameTextByValue(static_cast<int64>(SelectedOperation)).ToString()
        : TEXT("Relay Belt");
    const FString DifficultyName = DifficultyEnum
        ? DifficultyEnum->GetDisplayNameTextByValue(static_cast<int64>(SelectedDifficulty)).ToString()
        : TEXT("Standard");

    SummaryText->SetText(FText::FromString(FString::Printf(
        TEXT("SELECTED  /  %s     DIFFICULTY  /  %s"),
        *OperationName,
        *DifficultyName)));
}

void UFrontlineOperationSelectionWidget::HandleRelayBelt()
{
    SelectedOperation = EFrontlineOperationId::RelayBelt;
    RefreshSelection();
    UpdateSummary();
}

void UFrontlineOperationSelectionWidget::HandleBlackoutProtocol()
{
    SelectedOperation = EFrontlineOperationId::BlackoutProtocol;
    RefreshSelection();
    UpdateSummary();
}

void UFrontlineOperationSelectionWidget::HandleSupplyLine()
{
    SelectedOperation = EFrontlineOperationId::SupplyLine;
    RefreshSelection();
    UpdateSummary();
}

void UFrontlineOperationSelectionWidget::HandleFrontierHold()
{
    SelectedOperation = EFrontlineOperationId::FrontierHold;
    RefreshSelection();
    UpdateSummary();
}

void UFrontlineOperationSelectionWidget::HandleFrontierSurvey()
{
    SelectedOperation = EFrontlineOperationId::FrontierSurvey;
    RefreshSelection();
    UpdateSummary();
}

void UFrontlineOperationSelectionWidget::HandleCasual()
{
    SelectedDifficulty = EFrontlineDifficulty::Casual;
    RefreshSelection();
    UpdateSummary();
}

void UFrontlineOperationSelectionWidget::HandleStandard()
{
    SelectedDifficulty = EFrontlineDifficulty::Standard;
    RefreshSelection();
    UpdateSummary();
}

void UFrontlineOperationSelectionWidget::HandleVeteran()
{
    SelectedDifficulty = EFrontlineDifficulty::Veteran;
    RefreshSelection();
    UpdateSummary();
}

void UFrontlineOperationSelectionWidget::HandleLaunch()
{
    if (AFrontlinePlayerController* Controller = Cast<AFrontlinePlayerController>(GetOwningPlayer()))
    {
        Controller->LaunchSelectedOperation(SelectedOperation, SelectedDifficulty);
    }
}
