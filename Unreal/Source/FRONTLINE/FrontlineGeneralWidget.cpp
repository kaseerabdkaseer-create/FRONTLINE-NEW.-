#include "FrontlineGeneralWidget.h"

#include "FrontlineEconomySubsystem.h"
#include "FrontlineGeneralSubsystem.h"

#include "Blueprint/WidgetTree.h"
#include "Components/Border.h"
#include "Components/Button.h"
#include "Components/TextBlock.h"
#include "Components/VerticalBox.h"
#include "Components/VerticalBoxSlot.h"
#include "Engine/GameInstance.h"
#include "Engine/World.h"
#include "GameFramework/PlayerController.h"

namespace FrontlineGeneralUI
{
    UTextBlock* AddLabel(UWidgetTree* Tree, UVerticalBox* Parent, const FString& Text, const float Padding = 5.0f)
    {
        if (!Tree || !Parent)
        {
            return nullptr;
        }

        UTextBlock* Label = Tree->ConstructWidget<UTextBlock>();
        Label->SetText(FText::FromString(Text));
        Label->SetColorAndOpacity(FSlateColor(FLinearColor(0.90f, 0.94f, 0.96f, 1.0f)));
        Label->SetAutoWrapText(true);

        if (UVerticalBoxSlot* Slot = Parent->AddChildToVerticalBox(Label))
        {
            Slot->SetPadding(FMargin(0.0f, Padding));
        }

        return Label;
    }

    UButton* AddButton(UWidgetTree* Tree, UVerticalBox* Parent, const FString& Text)
    {
        if (!Tree || !Parent)
        {
            return nullptr;
        }

        UButton* Button = Tree->ConstructWidget<UButton>();
        UTextBlock* Label = Tree->ConstructWidget<UTextBlock>();
        Label->SetText(FText::FromString(Text));
        Label->SetColorAndOpacity(FSlateColor(FLinearColor(0.96f, 0.98f, 1.0f, 1.0f)));
        Label->SetJustification(ETextJustify::Center);
        Button->AddChild(Label);
        Button->SetIsFocusable(true);

        if (UVerticalBoxSlot* Slot = Parent->AddChildToVerticalBox(Button))
        {
            Slot->SetPadding(FMargin(0.0f, 4.0f));
        }

        return Button;
    }
}

void UFrontlineGeneralWidget::NativeConstruct()
{
    Super::NativeConstruct();

    if (!WidgetTree)
    {
        return;
    }

    UBorder* Background = WidgetTree->ConstructWidget<UBorder>();
    Background->SetBrushColor(FLinearColor(0.018f, 0.032f, 0.048f, 0.97f));
    Background->SetPadding(FMargin(16.0f));
    WidgetTree->RootWidget = Background;

    UVerticalBox* Layout = WidgetTree->ConstructWidget<UVerticalBox>();
    Background->SetContent(Layout);

    FrontlineGeneralUI::AddLabel(WidgetTree, Layout, TEXT("COMMAND  /  GENERAL"), 3.0f);
    SummaryText = FrontlineGeneralUI::AddLabel(WidgetTree, Layout, TEXT("Loading command status..."), 10.0f);
    FrontlineGeneralUI::AddLabel(WidgetTree, Layout, TEXT("Promotions improve production speed and increase Command Point capacity."), 7.0f);
    FrontlineGeneralUI::AddLabel(WidgetTree, Layout, TEXT("First-time Relay captures award Command Points."), 5.0f);

    PromoteButton = FrontlineGeneralUI::AddButton(WidgetTree, Layout, TEXT("PROMOTE GENERAL"));
    if (PromoteButton)
    {
        PromoteButton->OnClicked.AddDynamic(this, &UFrontlineGeneralWidget::HandlePromote);
    }
    SupplyConvoyButton = FrontlineGeneralUI::AddButton(WidgetTree, Layout, TEXT("CALL SUPPLY CONVOY  |  1 CP"));
    if (SupplyConvoyButton)
    {
        SupplyConvoyButton->OnClicked.AddDynamic(this, &UFrontlineGeneralWidget::HandleSupplyConvoy);
    }

    StatusText = FrontlineGeneralUI::AddLabel(WidgetTree, Layout, TEXT("Ready."), 9.0f);
    if (UButton* Button = FrontlineGeneralUI::AddButton(WidgetTree, Layout, TEXT("CLOSE")))
    {
        Button->OnClicked.AddDynamic(this, &UFrontlineGeneralWidget::HandleClose);
    }

    int32 ViewportWidth = 0;
    int32 ViewportHeight = 0;
    if (APlayerController* Player = GetOwningPlayer())
    {
        Player->GetViewportSize(ViewportWidth, ViewportHeight);
    }

    const float SafeWidth = ViewportWidth > 0
        ? FMath::Clamp(static_cast<float>(ViewportWidth) - 32.0f, 300.0f, 370.0f)
        : 340.0f;
    const float SafeHeight = ViewportHeight > 0
        ? FMath::Clamp(static_cast<float>(ViewportHeight) - 180.0f, 300.0f, 430.0f)
        : 380.0f;

    SetDesiredSizeInViewport(FVector2D(SafeWidth, SafeHeight));
    SetPositionInViewport(FVector2D(16.0f, 76.0f), false);
    UpdateSummary();
}

void UFrontlineGeneralWidget::NativeTick(const FGeometry& MyGeometry, const float InDeltaTime)
{
    Super::NativeTick(MyGeometry, InDeltaTime);
    UpdateSummary();
}

void UFrontlineGeneralWidget::UpdateSummary()
{
    UGameInstance* GameInstance = GetWorld() ? GetWorld()->GetGameInstance() : nullptr;
    const UFrontlineGeneralSubsystem* General =
        GameInstance ? GameInstance->GetSubsystem<UFrontlineGeneralSubsystem>() : nullptr;
    const UFrontlineEconomySubsystem* Economy =
        GameInstance ? GameInstance->GetSubsystem<UFrontlineEconomySubsystem>() : nullptr;

    if (!SummaryText || !General || !Economy)
    {
        if (SummaryText)
        {
            SummaryText->SetText(FText::FromString(TEXT("Command systems unavailable.")));
        }
        return;
    }

    const int64 AlloyPromotionCost = General->GetGeneralRank() == 1 ? 280 : 420;
    const int64 EnergyPromotionCost = General->GetGeneralRank() == 1 ? 160 : 260;

    SummaryText->SetText(FText::FromString(FString::Printf(
        TEXT("RANK  %d / 3\nCOMMAND POINTS  %d / %d\nPRODUCTION SPEED  +%d%%\n\nCR  %lld   AL  %lld   EN  %lld\nNEXT PROMOTION  %s"),

        General->GetGeneralRank(),
        General->GetCommandPoints(),
        General->GetCommandPointCapacity(),
        FMath::RoundToInt((General->GetProductionSpeedMultiplier() - 1.0f) * 100.0f),
        Economy->GetBalance(EFrontlineResource::Credits),
        Economy->GetBalance(EFrontlineResource::Alloy),
        Economy->GetBalance(EFrontlineResource::Energy),
        General->GetGeneralRank() >= 3
            ? TEXT("MAX RANK")
            : *FString::Printf(TEXT("%lld AL / %lld EN"), AlloyPromotionCost, EnergyPromotionCost))));

    if (PromoteButton)
    {
        PromoteButton->SetIsEnabled(General->GetGeneralRank() < 3);
    }
    if (SupplyConvoyButton)
    {
        SupplyConvoyButton->SetIsEnabled(General->GetCommandPoints() > 0);
    }
}

void UFrontlineGeneralWidget::HandlePromote()
{
    UGameInstance* GameInstance = GetWorld() ? GetWorld()->GetGameInstance() : nullptr;
    UFrontlineGeneralSubsystem* General =
        GameInstance ? GameInstance->GetSubsystem<UFrontlineGeneralSubsystem>() : nullptr;

    FText FailureReason;
    const bool bPromoted = General && General->TryPromote(FailureReason);
    if (StatusText)
    {
        StatusText->SetText(bPromoted
            ? FText::FromString(TEXT("GENERAL PROMOTED"))
            : (General ? FailureReason : FText::FromString(TEXT("General system unavailable."))));
    }

    UpdateSummary();
}

void UFrontlineGeneralWidget::HandleSupplyConvoy()
{
    UGameInstance* GameInstance = GetWorld() ? GetWorld()->GetGameInstance() : nullptr;
    UFrontlineGeneralSubsystem* General =
        GameInstance ? GameInstance->GetSubsystem<UFrontlineGeneralSubsystem>() : nullptr;

    FText FailureReason;
    const bool bCalled = General && General->TryUseSupplyConvoy(FailureReason);
    if (StatusText)
    {
        StatusText->SetText(bCalled
            ? FText::FromString(TEXT("SUPPLY CONVOY ARRIVED  /  +150 AL  /  +100 EN"))
            : (General ? FailureReason : FText::FromString(TEXT("General system unavailable."))));
    }

    UpdateSummary();
}

void UFrontlineGeneralWidget::HandleClose()
{
    if (APlayerController* Player = GetOwningPlayer())
    {
        Player->SetInputMode(FInputModeGameOnly());
        Player->bShowMouseCursor = false;
    }

    RemoveFromParent();
}
