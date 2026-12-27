#include "FrontlineProductionWidget.h"

#include "FrontlineBuilding.h"
#include "FrontlineProductionSubsystem.h"
#include "FrontlineCapacitySubsystem.h"
#include "FrontlineUnit.h"

#include "Blueprint/WidgetTree.h"
#include "Components/Border.h"
#include "Components/Button.h"
#include "Components/TextBlock.h"
#include "Components/Image.h"
#include "Components/HorizontalBox.h"
#include "Components/HorizontalBoxSlot.h"
#include "Components/SizeBox.h"
#include "Engine/Texture2D.h"
#include "Components/VerticalBox.h"
#include "Components/VerticalBoxSlot.h"
#include "Components/ScrollBox.h"
#include "Components/ScrollBoxSlot.h"
#include "Engine/World.h"
#include "EngineUtils.h"
#include "GameFramework/PlayerController.h"

namespace FrontlineProductionUI
{
    UTextBlock* AddLabel(UWidgetTree* Tree, UVerticalBox* Parent, const FString& Text, const float Padding = 4.0f)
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
            Slot->SetPadding(FMargin(0.0f, 3.0f));
        }

        return Button;
    }

    UButton* AddImageButton(
        UWidgetTree* Tree,
        UVerticalBox* Parent,
        const FString& AssetName,
        const FString& Text)
    {
        if (!Tree || !Parent)
        {
            return nullptr;
        }

        UButton* Button = Tree->ConstructWidget<UButton>();
        Button->SetIsFocusable(true);
        Button->SetContentPadding(FMargin(6.0f));

        UHorizontalBox* Row = Tree->ConstructWidget<UHorizontalBox>();
        USizeBox* ThumbnailFrame = Tree->ConstructWidget<USizeBox>();
        ThumbnailFrame->SetWidthOverride(68.0f);
        ThumbnailFrame->SetHeightOverride(54.0f);

        const FString TexturePath = FString::Printf(
            TEXT("/Game/FRONTLINE/Previews/T_%s.T_%s"),
            *AssetName, *AssetName);
        if (UTexture2D* Texture = LoadObject<UTexture2D>(nullptr, *TexturePath))
        {
            UImage* Thumbnail = Tree->ConstructWidget<UImage>();
            Thumbnail->SetBrushFromTexture(Texture, false);
            ThumbnailFrame->SetContent(Thumbnail);
        }
        else
        {
            UBorder* Fallback = Tree->ConstructWidget<UBorder>();
            Fallback->SetBrushColor(FLinearColor(0.10f, 0.19f, 0.23f, 1.0f));
            UTextBlock* Glyph = Tree->ConstructWidget<UTextBlock>();
            Glyph->SetText(FText::FromString(TEXT("3D")));
            Glyph->SetColorAndOpacity(FSlateColor(FLinearColor(0.45f, 0.86f, 0.89f, 1.0f)));
            Glyph->SetJustification(ETextJustify::Center);
            Fallback->SetContent(Glyph);
            ThumbnailFrame->SetContent(Fallback);
        }

        if (UHorizontalBoxSlot* IconSlot = Row->AddChildToHorizontalBox(ThumbnailFrame))
        {
            IconSlot->SetSize(FSlateChildSize(ESlateSizeRule::Automatic));
            IconSlot->SetPadding(FMargin(0.0f, 0.0f, 8.0f, 0.0f));
        }

        UTextBlock* Label = Tree->ConstructWidget<UTextBlock>();
        Label->SetText(FText::FromString(Text));
        Label->SetColorAndOpacity(FSlateColor(FLinearColor(0.96f, 0.98f, 1.0f, 1.0f)));
        Label->SetAutoWrapText(true);
        if (UHorizontalBoxSlot* TextSlot = Row->AddChildToHorizontalBox(Label))
        {
            TextSlot->SetSize(FSlateChildSize(1.0f));
            TextSlot->SetVerticalAlignment(VAlign_Center);
        }

        Button->AddChild(Row);
        if (UVerticalBoxSlot* Slot = Parent->AddChildToVerticalBox(Button))
        {
            Slot->SetPadding(FMargin(0.0f, 3.0f));
        }
        return Button;
    }

    FString RoleName(const EFrontlineUnitRole Role)
    {
        switch (Role)
        {
        case EFrontlineUnitRole::Surveyor: return TEXT("SURVEYOR");
        case EFrontlineUnitRole::Engineer: return TEXT("ENGINEER");
        case EFrontlineUnitRole::Sentinel: return TEXT("SENTINEL");
        case EFrontlineUnitRole::Bulwark: return TEXT("BULWARK");
        case EFrontlineUnitRole::Aegis: return TEXT("AEGIS");
        case EFrontlineUnitRole::Vanguard: return TEXT("VANGUARD");
        case EFrontlineUnitRole::Skyguard: return TEXT("SKYGUARD");
        case EFrontlineUnitRole::Wraith: return TEXT("WRAITH");
        default: return TEXT("UNIT");
        }
    }
}

void UFrontlineProductionWidget::SetFacility(AFrontlineBuilding* InFacility)
{
    Facility = InFacility;
    UpdateQueueSummary();
}

void UFrontlineProductionWidget::NativeConstruct()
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

    const AFrontlineBuilding* SelectedFacility = Facility.Get();
    const bool bIsHangar = IsValid(SelectedFacility) &&
        SelectedFacility->GetBuildingType() == EFrontlineBuildingType::Hangar;

    bool bHasResearchLab = false;
    if (UWorld* World = GetWorld())
    {
        for (TActorIterator<AFrontlineBuilding> It(World); It; ++It)
        {
            const AFrontlineBuilding* Building = *It;
            if (IsValid(Building) && Building->IsFriendly() &&
                Building->GetBuildingType() == EFrontlineBuildingType::ResearchLab &&
                Building->IsOperational() && Building->IsConstructionComplete())
            {
                bHasResearchLab = true;
                break;
            }
        }
    }

    FacilityTitle = FrontlineProductionUI::AddLabel(
        WidgetTree,
        Layout,
        bIsHangar ? TEXT("HANGAR  /  AIR PRODUCTION") : TEXT("WORKSHOP  /  UNIT PRODUCTION"),
        3.0f);

    QueueSummary = FrontlineProductionUI::AddLabel(WidgetTree, Layout, TEXT("Queue empty."), 6.0f);

    FrontlineProductionUI::AddLabel(
        WidgetTree,
        Layout,
        bIsHangar ? TEXT("AIR UNITS") : TEXT("AVAILABLE UNITS"),
        5.0f);
    if (!bHasResearchLab)
    {
        FrontlineProductionUI::AddLabel(
            WidgetTree,
            Layout,
            TEXT("ADVANCED UNITS REQUIRE A COMPLETED RESEARCH LAB"),
            4.0f);
    }

    UScrollBox* UnitScroll = WidgetTree->ConstructWidget<UScrollBox>();
    UnitScroll->SetScrollBarVisibility(ESlateVisibility::Visible);
    UnitScroll->SetAllowOverscroll(true);

    UVerticalBox* UnitList = WidgetTree->ConstructWidget<UVerticalBox>();
    UnitScroll->AddChild(UnitList);

    if (bIsHangar)
    {
        if (UButton* Button = FrontlineProductionUI::AddImageButton(WidgetTree, UnitList, TEXT("Skyguard"), TEXT("SKYGUARD  |  285 AL / 175 EN")))
        {
            Button->SetIsEnabled(bHasResearchLab);
            Button->OnClicked.AddDynamic(this, &UFrontlineProductionWidget::HandleSkyguard);
            if (!bHasResearchLab) Button->SetToolTipText(NSLOCTEXT("FRONTLINE", "ResearchLabRequired", "A completed Research Lab is required."));
        }
        if (UButton* Button = FrontlineProductionUI::AddImageButton(WidgetTree, UnitList, TEXT("Wraith"), TEXT("WRAITH  |  420 AL / 260 EN")))
        {
            Button->SetIsEnabled(bHasResearchLab);
            Button->OnClicked.AddDynamic(this, &UFrontlineProductionWidget::HandleWraith);
            if (!bHasResearchLab) Button->SetToolTipText(NSLOCTEXT("FRONTLINE", "ResearchLabRequired", "A completed Research Lab is required."));
        }
    }
    else
    {
        if (UButton* Button = FrontlineProductionUI::AddImageButton(WidgetTree, UnitList, TEXT("Surveyor"), TEXT("SURVEYOR  |  95 AL / 30 EN")))
            Button->OnClicked.AddDynamic(this, &UFrontlineProductionWidget::HandleSurveyor);
        if (UButton* Button = FrontlineProductionUI::AddImageButton(WidgetTree, UnitList, TEXT("Engineer"), TEXT("ENGINEER  |  140 AL / 65 EN")))
            Button->OnClicked.AddDynamic(this, &UFrontlineProductionWidget::HandleEngineer);
        if (UButton* Button = FrontlineProductionUI::AddImageButton(WidgetTree, UnitList, TEXT("Sentinel"), TEXT("SENTINEL  |  190 AL / 100 EN")))
        {
            Button->SetIsEnabled(bHasResearchLab);
            Button->OnClicked.AddDynamic(this, &UFrontlineProductionWidget::HandleSentinel);
            if (!bHasResearchLab) Button->SetToolTipText(NSLOCTEXT("FRONTLINE", "ResearchLabRequired", "A completed Research Lab is required."));
        }
        if (UButton* Button = FrontlineProductionUI::AddImageButton(WidgetTree, UnitList, TEXT("Bulwark"), TEXT("BULWARK  |  300 AL / 165 EN")))
        {
            Button->SetIsEnabled(bHasResearchLab);
            Button->OnClicked.AddDynamic(this, &UFrontlineProductionWidget::HandleBulwark);
            if (!bHasResearchLab) Button->SetToolTipText(NSLOCTEXT("FRONTLINE", "ResearchLabRequired", "A completed Research Lab is required."));
        }
        if (UButton* Button = FrontlineProductionUI::AddImageButton(WidgetTree, UnitList, TEXT("Aegis"), TEXT("AEGIS  |  225 AL / 145 EN")))
        {
            Button->SetIsEnabled(bHasResearchLab);
            Button->OnClicked.AddDynamic(this, &UFrontlineProductionWidget::HandleAegis);
            if (!bHasResearchLab) Button->SetToolTipText(NSLOCTEXT("FRONTLINE", "ResearchLabRequired", "A completed Research Lab is required."));
        }
        if (UButton* Button = FrontlineProductionUI::AddImageButton(WidgetTree, UnitList, TEXT("Vanguard"), TEXT("VANGUARD  |  325 AL / 155 EN")))
        {
            Button->SetIsEnabled(bHasResearchLab);
            Button->OnClicked.AddDynamic(this, &UFrontlineProductionWidget::HandleVanguard);
            if (!bHasResearchLab) Button->SetToolTipText(NSLOCTEXT("FRONTLINE", "ResearchLabRequired", "A completed Research Lab is required."));
        }
        if (UButton* Button = FrontlineProductionUI::AddButton(WidgetTree, UnitList, TEXT("SKYGUARD  |  285 AL / 175 EN")))
            Button->OnClicked.AddDynamic(this, &UFrontlineProductionWidget::HandleSkyguard);
    }

    if (UVerticalBoxSlot* ScrollSlot = Layout->AddChildToVerticalBox(UnitScroll))
    {
        ScrollSlot->SetSize(FSlateChildSize(1.0f));
        ScrollSlot->SetPadding(FMargin(0.0f, 2.0f));
    }

    StatusText = FrontlineProductionUI::AddLabel(WidgetTree, Layout, TEXT("Select a unit to add it to this facility queue."), 5.0f);

    if (UButton* Button = FrontlineProductionUI::AddButton(WidgetTree, Layout, TEXT("CANCEL NEXT QUEUE ITEM")))
        Button->OnClicked.AddDynamic(this, &UFrontlineProductionWidget::HandleCancelNext);
    if (UButton* Button = FrontlineProductionUI::AddButton(WidgetTree, Layout, TEXT("CLOSE")))
        Button->OnClicked.AddDynamic(this, &UFrontlineProductionWidget::HandleClose);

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
        ? FMath::Clamp(static_cast<float>(ViewportHeight) - 80.0f, 250.0f, 620.0f)
        : 420.0f;

    SetDesiredSizeInViewport(FVector2D(SafeWidth, SafeHeight));
    SetPositionInViewport(FVector2D(16.0f, 56.0f), false);
    UpdateQueueSummary();
}

void UFrontlineProductionWidget::NativeTick(const FGeometry& MyGeometry, const float InDeltaTime)
{
    Super::NativeTick(MyGeometry, InDeltaTime);
    UpdateQueueSummary();
}

void UFrontlineProductionWidget::QueueRole(const EFrontlineUnitRole Role)
{
    AFrontlineBuilding* SelectedFacility = Facility.Get();
    UWorld* World = GetWorld();
    UFrontlineProductionSubsystem* Production =
        World ? World->GetSubsystem<UFrontlineProductionSubsystem>() : nullptr;

    if (!IsValid(SelectedFacility) || !Production)
    {
        if (StatusText)
        {
            StatusText->SetText(FText::FromString(TEXT("Select a valid production facility.")));
        }
        return;
    }

    FText FailureReason;
    const bool bQueued = Production->TryQueueUnit(SelectedFacility, Role, FailureReason);
    if (StatusText)
    {
        StatusText->SetText(bQueued
            ? FText::FromString(FrontlineProductionUI::RoleName(Role) + TEXT(" added to queue."))
            : FailureReason);
    }

    UpdateQueueSummary();
}

void UFrontlineProductionWidget::UpdateQueueSummary()
{
    AFrontlineBuilding* SelectedFacility = Facility.Get();
    UWorld* World = GetWorld();
    UFrontlineProductionSubsystem* Production =
        World ? World->GetSubsystem<UFrontlineProductionSubsystem>() : nullptr;

    if (!QueueSummary || !Production || !IsValid(SelectedFacility))
    {
        if (QueueSummary)
        {
            QueueSummary->SetText(FText::FromString(TEXT("No production facility selected.")));
        }
        return;
    }

    if (FacilityTitle)
    {
        const FString TypeLabel = SelectedFacility->GetBuildingType() == EFrontlineBuildingType::Hangar
            ? TEXT("HANGAR PRODUCTION")
            : TEXT("WORKSHOP PRODUCTION");
        FacilityTitle->SetText(FText::FromString(TypeLabel));
    }

    const UFrontlineCapacitySubsystem* Capacity =
        World ? World->GetSubsystem<UFrontlineCapacitySubsystem>() : nullptr;
    const TArray<FFrontlineProductionQueueView> Queue = Production->GetQueueView(SelectedFacility);

    FString Summary;
    if (Capacity)
    {
        const FFrontlineCapacitySnapshot Snapshot = Capacity->GetCapacitySnapshot();
        Summary = FString::Printf(
            TEXT("SUPPLY  %d / %d    ACTIVE %d    QUEUED %d\nFACILITIES  %d / %d\n"),
            Snapshot.ArmySupplyUsed,
            Snapshot.ArmySupplyCapacity,
            Snapshot.ActiveUnitCount,
            Snapshot.QueuedUnitCount,
            Snapshot.BuildingCount,
            Snapshot.BuildingCapacity);
    }

    for (const FFrontlineProductionQueueView& Item : Queue)
    {
        Summary += FString::Printf(
            TEXT("%d. %s  %d%%  %.0fs\n"),
            Item.QueueIndex + 1,
            *FrontlineProductionUI::RoleName(Item.UnitRole),
            FMath::RoundToInt(Item.Progress * 100.0f),
            Item.DurationSeconds * (1.0f - Item.Progress) /
                FMath::Max(0.25f, Production->GetCurrentProductionRateMultiplier()));
    }

    if (Queue.IsEmpty())
    {
        Summary += TEXT("Queue empty.");
    }

    QueueSummary->SetText(FText::FromString(Summary));
}

void UFrontlineProductionWidget::HandleSurveyor() { QueueRole(EFrontlineUnitRole::Surveyor); }
void UFrontlineProductionWidget::HandleEngineer() { QueueRole(EFrontlineUnitRole::Engineer); }
void UFrontlineProductionWidget::HandleSentinel() { QueueRole(EFrontlineUnitRole::Sentinel); }
void UFrontlineProductionWidget::HandleBulwark() { QueueRole(EFrontlineUnitRole::Bulwark); }
void UFrontlineProductionWidget::HandleAegis() { QueueRole(EFrontlineUnitRole::Aegis); }
void UFrontlineProductionWidget::HandleVanguard() { QueueRole(EFrontlineUnitRole::Vanguard); }
void UFrontlineProductionWidget::HandleSkyguard() { QueueRole(EFrontlineUnitRole::Skyguard); }
void UFrontlineProductionWidget::HandleWraith() { QueueRole(EFrontlineUnitRole::Wraith); }

void UFrontlineProductionWidget::HandleCancelNext()
{
    AFrontlineBuilding* SelectedFacility = Facility.Get();
    UWorld* World = GetWorld();
    UFrontlineProductionSubsystem* Production =
        World ? World->GetSubsystem<UFrontlineProductionSubsystem>() : nullptr;

    if (!IsValid(SelectedFacility) || !Production)
    {
        return;
    }

    FText FailureReason;
    const bool bCancelled = Production->TryCancelQueueItem(SelectedFacility, 0, FailureReason);
    if (StatusText)
    {
        StatusText->SetText(bCancelled ? FText::FromString(TEXT("Next queue item cancelled.")) : FailureReason);
    }
    UpdateQueueSummary();
}

void UFrontlineProductionWidget::HandleClose()
{
    if (APlayerController* Player = GetOwningPlayer())
    {
        Player->SetInputMode(FInputModeGameOnly());
        Player->bShowMouseCursor = false;
    }
    RemoveFromParent();
}
