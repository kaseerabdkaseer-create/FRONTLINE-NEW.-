#include "FrontlineMarketWidget.h"

#include "FrontlineEconomySubsystem.h"

#include "Blueprint/WidgetTree.h"
#include "Components/Border.h"
#include "Components/Button.h"
#include "Components/TextBlock.h"
#include "Components/VerticalBox.h"
#include "Components/VerticalBoxSlot.h"
#include "Components/HorizontalBox.h"
#include "Components/HorizontalBoxSlot.h"
#include "Components/ScrollBox.h"
#include "Components/ScrollBoxSlot.h"
#include "Engine/GameInstance.h"
#include "GameFramework/PlayerController.h"

namespace FrontlineMarketUI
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

    UButton* AddActionButton(UWidgetTree* Tree, UVerticalBox* Parent, const FString& Text, TObjectPtr<UTextBlock>& OutLabel)
    {
        if (!Tree || !Parent)
        {
            return nullptr;
        }

        UButton* Button = Tree->ConstructWidget<UButton>();
        OutLabel = Tree->ConstructWidget<UTextBlock>();
        OutLabel->SetText(FText::FromString(Text));
        OutLabel->SetColorAndOpacity(FSlateColor(FLinearColor(0.97f, 0.98f, 1.0f, 1.0f)));
        OutLabel->SetJustification(ETextJustify::Center);
        Button->AddChild(OutLabel);
        Button->SetIsFocusable(true);

        if (UVerticalBoxSlot* Slot = Parent->AddChildToVerticalBox(Button))
        {
            Slot->SetPadding(FMargin(0.0f, 4.0f));
            Slot->SetSize(FSlateChildSize(ESlateSizeRule::Automatic));
        }

        return Button;
    }
}

void UFrontlineMarketWidget::NativeConstruct()
{
    Super::NativeConstruct();

    if (!WidgetTree)
    {
        return;
    }

    UBorder* Background = WidgetTree->ConstructWidget<UBorder>();
    Background->SetBrushColor(FLinearColor(0.018f, 0.032f, 0.048f, 0.97f));
    Background->SetPadding(FMargin(13.0f));
    WidgetTree->RootWidget = Background;

    UVerticalBox* Layout = WidgetTree->ConstructWidget<UVerticalBox>();
    Background->SetContent(Layout);

    FrontlineMarketUI::AddLabel(WidgetTree, Layout, TEXT("TRADE EXCHANGE  /  LOCAL MARKET"), 3.0f);
    SummaryText = FrontlineMarketUI::AddLabel(WidgetTree, Layout, TEXT("Loading market state..."), 5.0f);

    UScrollBox* MarketScroll = WidgetTree->ConstructWidget<UScrollBox>();
    MarketScroll->SetScrollBarVisibility(ESlateVisibility::Visible);
    MarketScroll->SetAllowOverscroll(true);
    UVerticalBox* MarketActions = WidgetTree->ConstructWidget<UVerticalBox>();
    MarketScroll->AddChild(MarketActions);
    if (UVerticalBoxSlot* ScrollSlot = Layout->AddChildToVerticalBox(MarketScroll))
    {
        ScrollSlot->SetSize(FSlateChildSize(1.0f));
        ScrollSlot->SetPadding(FMargin(0.0f, 3.0f));
    }

    UHorizontalBox* QuantityRow = WidgetTree->ConstructWidget<UHorizontalBox>();
    if (UVerticalBoxSlot* QuantitySlot = MarketActions->AddChildToVerticalBox(QuantityRow))
    {
        QuantitySlot->SetPadding(FMargin(0.0f, 4.0f));
    }

    UButton* DecreaseButton = WidgetTree->ConstructWidget<UButton>();
    UTextBlock* DecreaseLabel = WidgetTree->ConstructWidget<UTextBlock>();
    DecreaseLabel->SetText(FText::FromString(TEXT("- 50")));
    DecreaseLabel->SetJustification(ETextJustify::Center);
    DecreaseLabel->SetColorAndOpacity(FSlateColor(FLinearColor::White));
    DecreaseButton->AddChild(DecreaseLabel);
    DecreaseButton->OnClicked.AddDynamic(this, &UFrontlineMarketWidget::HandleDecreaseQuantity);
    if (UHorizontalBoxSlot* Slot = QuantityRow->AddChildToHorizontalBox(DecreaseButton))
    {
        Slot->SetSize(FSlateChildSize(ESlateSizeRule::Automatic));
        Slot->SetPadding(FMargin(2.0f));
    }

    QuantityLabel = WidgetTree->ConstructWidget<UTextBlock>();
    QuantityLabel->SetJustification(ETextJustify::Center);
    QuantityLabel->SetColorAndOpacity(FSlateColor(FLinearColor(0.98f, 0.90f, 0.67f)));
    if (UHorizontalBoxSlot* Slot = QuantityRow->AddChildToHorizontalBox(QuantityLabel))
    {
        Slot->SetSize(FSlateChildSize(1.0f));
        Slot->SetPadding(FMargin(4.0f));
    }

    UButton* IncreaseButton = WidgetTree->ConstructWidget<UButton>();
    UTextBlock* IncreaseLabel = WidgetTree->ConstructWidget<UTextBlock>();
    IncreaseLabel->SetText(FText::FromString(TEXT("+ 50")));
    IncreaseLabel->SetJustification(ETextJustify::Center);
    IncreaseLabel->SetColorAndOpacity(FSlateColor(FLinearColor::White));
    IncreaseButton->AddChild(IncreaseLabel);
    IncreaseButton->OnClicked.AddDynamic(this, &UFrontlineMarketWidget::HandleIncreaseQuantity);
    if (UHorizontalBoxSlot* Slot = QuantityRow->AddChildToHorizontalBox(IncreaseButton))
    {
        Slot->SetSize(FSlateChildSize(ESlateSizeRule::Automatic));
        Slot->SetPadding(FMargin(2.0f));
    }

    if (UButton* Button = FrontlineMarketUI::AddActionButton(WidgetTree, MarketActions, TEXT("BUY ALLOY"), AlloyBuyLabel))
    {
        Button->OnClicked.AddDynamic(this, &UFrontlineMarketWidget::HandleBuyAlloy);
    }
    if (UButton* Button = FrontlineMarketUI::AddActionButton(WidgetTree, MarketActions, TEXT("SELL ALLOY"), AlloySellLabel))
    {
        Button->OnClicked.AddDynamic(this, &UFrontlineMarketWidget::HandleSellAlloy);
    }
    if (UButton* Button = FrontlineMarketUI::AddActionButton(WidgetTree, MarketActions, TEXT("BUY ENERGY"), EnergyBuyLabel))
    {
        Button->OnClicked.AddDynamic(this, &UFrontlineMarketWidget::HandleBuyEnergy);
    }
    if (UButton* Button = FrontlineMarketUI::AddActionButton(WidgetTree, MarketActions, TEXT("SELL ENERGY"), EnergySellLabel))
    {
        Button->OnClicked.AddDynamic(this, &UFrontlineMarketWidget::HandleSellEnergy);
    }

    StatusText = FrontlineMarketUI::AddLabel(WidgetTree, Layout, TEXT("Ready."), 6.0f);
    if (UButton* Button = FrontlineMarketUI::AddActionButton(WidgetTree, Layout, TEXT("CLOSE"), CloseLabel))
    {
        Button->OnClicked.AddDynamic(this, &UFrontlineMarketWidget::HandleClose);
    }

    int32 ViewportWidth = 0;
    int32 ViewportHeight = 0;
    if (APlayerController* Player = GetOwningPlayer())
    {
        Player->GetViewportSize(ViewportWidth, ViewportHeight);
    }

    const float SafeWidth = ViewportWidth > 0
        ? FMath::Clamp(static_cast<float>(ViewportWidth) - 32.0f, 290.0f, 360.0f)
        : 340.0f;
    const float SafeHeight = ViewportHeight > 0
        ? FMath::Clamp(static_cast<float>(ViewportHeight) - 76.0f, 250.0f, 470.0f)
        : 390.0f;

    SetDesiredSizeInViewport(FVector2D(SafeWidth, SafeHeight));
    SetPositionInViewport(FVector2D(16.0f, 56.0f), false);
    UpdateMarketSummary();
}

void UFrontlineMarketWidget::NativeTick(const FGeometry& MyGeometry, const float InDeltaTime)
{
    Super::NativeTick(MyGeometry, InDeltaTime);
    UpdateMarketSummary();
}

void UFrontlineMarketWidget::UpdateMarketSummary()
{
    if (QuantityLabel)
    {
        QuantityLabel->SetText(FText::FromString(FString::Printf(TEXT("QUANTITY  %d"), TradeQuantity)));
    }

    const UWorld* World = GetWorld();
    const UGameInstance* GameInstance = World ? World->GetGameInstance() : nullptr;
    const UFrontlineEconomySubsystem* Economy =
        GameInstance ? GameInstance->GetSubsystem<UFrontlineEconomySubsystem>() : nullptr;

    if (!Economy)
    {
        if (SummaryText)
        {
            SummaryText->SetText(FText::FromString(TEXT("Economy unavailable.")));
        }
        return;
    }

    if (SummaryText)
    {
        SummaryText->SetText(FText::FromString(FString::Printf(
            TEXT("CR %lld   AL %lld/%lld   EN %lld/%lld\nMarket stock: AL %lld   EN %lld"),
            Economy->GetBalance(EFrontlineResource::Credits),
            Economy->GetBalance(EFrontlineResource::Alloy),
            Economy->GetStorageCapacity(EFrontlineResource::Alloy),
            Economy->GetBalance(EFrontlineResource::Energy),
            Economy->GetStorageCapacity(EFrontlineResource::Energy),
            Economy->GetMarketStock(EFrontlineResource::Alloy),
            Economy->GetMarketStock(EFrontlineResource::Energy))));
    }

    if (AlloyBuyLabel)
    {
        AlloyBuyLabel->SetText(FText::FromString(FString::Printf(
            TEXT("BUY ALLOY  +%d   /   %lld CR"),
            TradeQuantity,
            Economy->GetMarketQuote(EFrontlineResource::Alloy, TradeQuantity, true))));
    }
    if (AlloySellLabel)
    {
        AlloySellLabel->SetText(FText::FromString(FString::Printf(
            TEXT("SELL ALLOY  -%d   /   %lld CR"),
            TradeQuantity,
            Economy->GetMarketQuote(EFrontlineResource::Alloy, TradeQuantity, false))));
    }
    if (EnergyBuyLabel)
    {
        EnergyBuyLabel->SetText(FText::FromString(FString::Printf(
            TEXT("BUY ENERGY  +%d   /   %lld CR"),
            TradeQuantity,
            Economy->GetMarketQuote(EFrontlineResource::Energy, TradeQuantity, true))));
    }
    if (EnergySellLabel)
    {
        EnergySellLabel->SetText(FText::FromString(FString::Printf(
            TEXT("SELL ENERGY  -%d   /   %lld CR"),
            TradeQuantity,
            Economy->GetMarketQuote(EFrontlineResource::Energy, TradeQuantity, false))));
    }
}

void UFrontlineMarketWidget::ExecuteTrade(const EFrontlineResource Resource, const bool bBuy)
{
    UWorld* World = GetWorld();
    UGameInstance* GameInstance = World ? World->GetGameInstance() : nullptr;
    UFrontlineEconomySubsystem* Economy =
        GameInstance ? GameInstance->GetSubsystem<UFrontlineEconomySubsystem>() : nullptr;

    if (!Economy)
    {
        if (StatusText)
        {
            StatusText->SetText(FText::FromString(TEXT("Economy unavailable.")));
        }
        return;
    }

    FText FailureReason;
    const bool bSuccess = bBuy
        ? Economy->TryBuyResourceQuantity(Resource, TradeQuantity, FailureReason)
        : Economy->TrySellResourceQuantity(Resource, TradeQuantity, FailureReason);

    if (StatusText)
    {
        StatusText->SetText(bSuccess
            ? FText::FromString(TEXT("Trade completed."))
            : FailureReason);
    }

    UpdateMarketSummary();
}

void UFrontlineMarketWidget::HandleBuyAlloy()
{
    ExecuteTrade(EFrontlineResource::Alloy, true);
}

void UFrontlineMarketWidget::HandleSellAlloy()
{
    ExecuteTrade(EFrontlineResource::Alloy, false);
}

void UFrontlineMarketWidget::HandleBuyEnergy()
{
    ExecuteTrade(EFrontlineResource::Energy, true);
}

void UFrontlineMarketWidget::HandleSellEnergy()
{
    ExecuteTrade(EFrontlineResource::Energy, false);
}

void UFrontlineMarketWidget::HandleDecreaseQuantity()
{
    TradeQuantity = FMath::Max(50, TradeQuantity - 50);
    UpdateMarketSummary();
}

void UFrontlineMarketWidget::HandleIncreaseQuantity()
{
    TradeQuantity = FMath::Min(500, TradeQuantity + 50);
    UpdateMarketSummary();
}

void UFrontlineMarketWidget::HandleClose()
{
    if (APlayerController* Player = GetOwningPlayer())
    {
        Player->SetInputMode(FInputModeGameOnly());
        Player->bShowMouseCursor = false;
    }

    RemoveFromParent();
}
