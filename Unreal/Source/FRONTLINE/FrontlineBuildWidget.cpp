#include "FrontlineBuildWidget.h"

#include "FrontlinePlayerController.h"
#include "FrontlineBuilding.h"
#include "FrontlineCapacitySubsystem.h"

#include "Blueprint/WidgetTree.h"
#include "Components/Border.h"
#include "Components/Button.h"
#include "Components/TextBlock.h"
#include "Components/VerticalBox.h"
#include "Components/VerticalBoxSlot.h"
#include "Components/ScrollBox.h"
#include "Components/ScrollBoxSlot.h"
#include "GameFramework/PlayerController.h"

namespace FrontlineBuildUI
{
    UTextBlock* AddLabel(UWidgetTree* Tree, UVerticalBox* Parent, const FString& Text)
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
            Slot->SetPadding(FMargin(0.0f, 4.0f));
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
            Slot->SetPadding(FMargin(0.0f, 3.0f));
        }

        return Button;
    }
}

void UFrontlineBuildWidget::NativeConstruct()
{
    Super::NativeConstruct();

    if (!WidgetTree)
    {
        return;
    }

    UBorder* Background = WidgetTree->ConstructWidget<UBorder>();
    Background->SetBrushColor(FLinearColor(0.018f, 0.032f, 0.048f, 0.96f));
    Background->SetPadding(FMargin(16.0f));
    WidgetTree->RootWidget = Background;

    UVerticalBox* Layout = WidgetTree->ConstructWidget<UVerticalBox>();
    Background->SetContent(Layout);

    const UFrontlineCapacitySubsystem* Capacity =
        GetWorld() ? GetWorld()->GetSubsystem<UFrontlineCapacitySubsystem>() : nullptr;
    if (Capacity)
    {
        const FFrontlineCapacitySnapshot Snapshot = Capacity->GetCapacitySnapshot();
        FrontlineBuildUI::AddLabel(WidgetTree, Layout,
            FString::Printf(TEXT("FACILITIES  %d / %d"), Snapshot.BuildingCount, Snapshot.BuildingCapacity));
    }
    else
    {
        FrontlineBuildUI::AddLabel(WidgetTree, Layout, TEXT("FACILITY CAPACITY UNAVAILABLE"));
    }
    FrontlineBuildUI::AddLabel(WidgetTree, Layout, TEXT("Choose a facility, then tap the ground to place it."));
    FrontlineBuildUI::AddLabel(WidgetTree, Layout, TEXT("Disabled entries have reached their building limit."));

    UScrollBox* FacilityScroll = WidgetTree->ConstructWidget<UScrollBox>();
    FacilityScroll->SetScrollBarVisibility(ESlateVisibility::Visible);
    FacilityScroll->SetAllowOverscroll(true);
    UVerticalBox* FacilityList = WidgetTree->ConstructWidget<UVerticalBox>();
    FacilityScroll->AddChild(FacilityList);
    if (UVerticalBoxSlot* ScrollSlot = Layout->AddChildToVerticalBox(FacilityScroll))
    {
        ScrollSlot->SetSize(FSlateChildSize(1.0f));
        ScrollSlot->SetPadding(FMargin(0.0f, 3.0f));
    }

    FText FacilityFailure;
    UButton* WorkshopButton = FrontlineBuildUI::AddButton(WidgetTree, FacilityList, TEXT("WORKSHOP  |  360 AL / 140 EN"));
    if (WorkshopButton)
    {
        WorkshopButton->SetIsEnabled(Capacity && Capacity->CanBuildBuilding(EFrontlineBuildingType::Workshop, nullptr, FacilityFailure));
        WorkshopButton->OnClicked.AddDynamic(this, &UFrontlineBuildWidget::HandleWorkshop);
        WorkshopButton->SetToolTipText(FacilityFailure);
    }

    FacilityFailure = FText::GetEmpty();
    UButton* GeneratorButton = FrontlineBuildUI::AddButton(WidgetTree, FacilityList, TEXT("GENERATOR  |  140 AL / 60 EN"));
    if (GeneratorButton)
    {
        GeneratorButton->SetIsEnabled(Capacity && Capacity->CanBuildBuilding(EFrontlineBuildingType::Generator, nullptr, FacilityFailure));
        GeneratorButton->OnClicked.AddDynamic(this, &UFrontlineBuildWidget::HandleGenerator);
        GeneratorButton->SetToolTipText(FacilityFailure);
    }

    FacilityFailure = FText::GetEmpty();
    UButton* ExtractorButton = FrontlineBuildUI::AddButton(WidgetTree, FacilityList, TEXT("EXTRACTOR  |  180 AL / 80 EN"));
    if (ExtractorButton)
    {
        ExtractorButton->SetIsEnabled(Capacity && Capacity->CanBuildBuilding(EFrontlineBuildingType::Extractor, nullptr, FacilityFailure));
        ExtractorButton->OnClicked.AddDynamic(this, &UFrontlineBuildWidget::HandleExtractor);
        ExtractorButton->SetToolTipText(FacilityFailure);
    }

    FacilityFailure = FText::GetEmpty();
    UButton* RelayButton = FrontlineBuildUI::AddButton(WidgetTree, FacilityList, TEXT("RELAY BEACON  |  220 AL / 100 EN"));
    if (RelayButton)
    {
        RelayButton->SetIsEnabled(Capacity && Capacity->CanBuildBuilding(EFrontlineBuildingType::RelayBeacon, nullptr, FacilityFailure));
        RelayButton->OnClicked.AddDynamic(this, &UFrontlineBuildWidget::HandleRelay);
        RelayButton->SetToolTipText(FacilityFailure);
    }

    FacilityFailure = FText::GetEmpty();
    UButton* BastionButton = FrontlineBuildUI::AddButton(WidgetTree, FacilityList, TEXT("BASTION  |  280 AL / 120 EN"));
    if (BastionButton)
    {
        BastionButton->SetIsEnabled(Capacity && Capacity->CanBuildBuilding(EFrontlineBuildingType::Bastion, nullptr, FacilityFailure));
        BastionButton->OnClicked.AddDynamic(this, &UFrontlineBuildWidget::HandleBastion);
        BastionButton->SetToolTipText(FacilityFailure);
    }

    FacilityFailure = FText::GetEmpty();
    UButton* ResearchButton = FrontlineBuildUI::AddButton(WidgetTree, FacilityList, TEXT("RESEARCH LAB  |  330 AL / 150 EN"));
    if (ResearchButton)
    {
        ResearchButton->SetIsEnabled(Capacity && Capacity->CanBuildBuilding(EFrontlineBuildingType::ResearchLab, nullptr, FacilityFailure));
        ResearchButton->OnClicked.AddDynamic(this, &UFrontlineBuildWidget::HandleResearch);
        ResearchButton->SetToolTipText(FacilityFailure);
    }

    FacilityFailure = FText::GetEmpty();
    UButton* HangarButton = FrontlineBuildUI::AddButton(WidgetTree, FacilityList, TEXT("HANGAR  |  400 AL / 200 EN"));
    if (HangarButton)
    {
        HangarButton->SetIsEnabled(Capacity && Capacity->CanBuildBuilding(EFrontlineBuildingType::Hangar, nullptr, FacilityFailure));
        HangarButton->OnClicked.AddDynamic(this, &UFrontlineBuildWidget::HandleHangar);
        HangarButton->SetToolTipText(FacilityFailure);
    }

    FacilityFailure = FText::GetEmpty();
    UButton* WarehouseButton = FrontlineBuildUI::AddButton(WidgetTree, FacilityList, TEXT("WAREHOUSE  |  240 AL / 110 EN"));
    if (WarehouseButton)
    {
        WarehouseButton->SetIsEnabled(Capacity && Capacity->CanBuildBuilding(EFrontlineBuildingType::Warehouse, nullptr, FacilityFailure));
        WarehouseButton->OnClicked.AddDynamic(this, &UFrontlineBuildWidget::HandleWarehouse);
        WarehouseButton->SetToolTipText(FacilityFailure);
    }

    FacilityFailure = FText::GetEmpty();
    UButton* TradeButton = FrontlineBuildUI::AddButton(WidgetTree, FacilityList, TEXT("TRADE EXCHANGE  |  260 AL / 110 EN"));
    if (TradeButton)
    {
        TradeButton->SetIsEnabled(Capacity && Capacity->CanBuildBuilding(EFrontlineBuildingType::TradeExchange, nullptr, FacilityFailure));
        TradeButton->OnClicked.AddDynamic(this, &UFrontlineBuildWidget::HandleTradeExchange);
        TradeButton->SetToolTipText(FacilityFailure);
    }

    if (UButton* Button = FrontlineBuildUI::AddButton(WidgetTree, Layout, TEXT("CLOSE")))
        Button->OnClicked.AddDynamic(this, &UFrontlineBuildWidget::HandleClose);

    int32 ViewportWidth = 0;
    int32 ViewportHeight = 0;
    if (APlayerController* Player = GetOwningPlayer())
    {
        Player->GetViewportSize(ViewportWidth, ViewportHeight);
    }

    const float SafeWidth = ViewportWidth > 0
        ? FMath::Clamp(static_cast<float>(ViewportWidth) - 32.0f, 290.0f, 370.0f)
        : 340.0f;
    const float SafeHeight = ViewportHeight > 0
        ? FMath::Clamp(static_cast<float>(ViewportHeight) - 80.0f, 250.0f, 620.0f)
        : 520.0f;

    SetDesiredSizeInViewport(FVector2D(SafeWidth, SafeHeight));
    SetPositionInViewport(FVector2D(16.0f, 56.0f), false);
}

void UFrontlineBuildWidget::BeginPlacement(const EFrontlineBuildingType Type)
{
    if (AFrontlinePlayerController* Controller = Cast<AFrontlinePlayerController>(GetOwningPlayer()))
    {
        Controller->BeginBuildingPlacement(Type);
    }

    RemoveFromParent();
}

void UFrontlineBuildWidget::HandleWorkshop() { BeginPlacement(EFrontlineBuildingType::Workshop); }
void UFrontlineBuildWidget::HandleGenerator() { BeginPlacement(EFrontlineBuildingType::Generator); }
void UFrontlineBuildWidget::HandleExtractor() { BeginPlacement(EFrontlineBuildingType::Extractor); }
void UFrontlineBuildWidget::HandleRelay() { BeginPlacement(EFrontlineBuildingType::RelayBeacon); }
void UFrontlineBuildWidget::HandleBastion() { BeginPlacement(EFrontlineBuildingType::Bastion); }
void UFrontlineBuildWidget::HandleResearch() { BeginPlacement(EFrontlineBuildingType::ResearchLab); }
void UFrontlineBuildWidget::HandleHangar() { BeginPlacement(EFrontlineBuildingType::Hangar); }
void UFrontlineBuildWidget::HandleWarehouse() { BeginPlacement(EFrontlineBuildingType::Warehouse); }
void UFrontlineBuildWidget::HandleTradeExchange() { BeginPlacement(EFrontlineBuildingType::TradeExchange); }

void UFrontlineBuildWidget::HandleClose()
{
    if (APlayerController* Player = GetOwningPlayer())
    {
        Player->SetInputMode(FInputModeGameOnly());
        Player->bShowMouseCursor = false;
    }

    RemoveFromParent();
}
