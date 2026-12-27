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

    auto AddFacility = [this, Capacity, WidgetTree, Layout](
        const EFrontlineBuildingType Type,
        const FString& Label,
        const FOnClicked& Handler)
    {
        UButton* Button = FrontlineBuildUI::AddButton(WidgetTree, Layout, Label);
        if (!Button)
        {
            return;
        }

        FText Failure;
        const bool bAllowed = Capacity && Capacity->CanBuildBuilding(Type, nullptr, Failure);
        Button->SetIsEnabled(bAllowed);
        Button->OnClicked.Add(Handler);
        if (!bAllowed && !Failure.IsEmpty())
        {
            Button->SetToolTipText(Failure);
        }
    };

    AddFacility(EFrontlineBuildingType::Workshop, TEXT("WORKSHOP  |  360 AL / 140 EN"),
        FOnClicked::CreateUObject(this, &UFrontlineBuildWidget::HandleWorkshop));
    AddFacility(EFrontlineBuildingType::Generator, TEXT("GENERATOR  |  140 AL / 60 EN"),
        FOnClicked::CreateUObject(this, &UFrontlineBuildWidget::HandleGenerator));
    AddFacility(EFrontlineBuildingType::Extractor, TEXT("EXTRACTOR  |  180 AL / 80 EN"),
        FOnClicked::CreateUObject(this, &UFrontlineBuildWidget::HandleExtractor));
    AddFacility(EFrontlineBuildingType::RelayBeacon, TEXT("RELAY BEACON  |  220 AL / 100 EN"),
        FOnClicked::CreateUObject(this, &UFrontlineBuildWidget::HandleRelay));
    AddFacility(EFrontlineBuildingType::Bastion, TEXT("BASTION  |  280 AL / 120 EN"),
        FOnClicked::CreateUObject(this, &UFrontlineBuildWidget::HandleBastion));
    AddFacility(EFrontlineBuildingType::ResearchLab, TEXT("RESEARCH LAB  |  330 AL / 150 EN"),
        FOnClicked::CreateUObject(this, &UFrontlineBuildWidget::HandleResearch));
    AddFacility(EFrontlineBuildingType::Hangar, TEXT("HANGAR  |  400 AL / 200 EN"),
        FOnClicked::CreateUObject(this, &UFrontlineBuildWidget::HandleHangar));
    AddFacility(EFrontlineBuildingType::Warehouse, TEXT("WAREHOUSE  |  240 AL / 110 EN"),
        FOnClicked::CreateUObject(this, &UFrontlineBuildWidget::HandleWarehouse));
    AddFacility(EFrontlineBuildingType::TradeExchange, TEXT("TRADE EXCHANGE  |  260 AL / 110 EN"),
        FOnClicked::CreateUObject(this, &UFrontlineBuildWidget::HandleTradeExchange));
    if (UButton* Button = FrontlineBuildUI::AddButton(WidgetTree, Layout, TEXT("CLOSE")))
        Button->OnClicked.AddDynamic(this, &UFrontlineBuildWidget::HandleClose);

    SetDesiredSizeInViewport(FVector2D(370.0f, 620.0f));
    SetPositionInViewport(FVector2D(18.0f, 76.0f), false);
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
