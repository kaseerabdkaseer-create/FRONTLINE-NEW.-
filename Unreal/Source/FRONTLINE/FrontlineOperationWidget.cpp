#include "FrontlineOperationWidget.h"

#include "FrontlinePlayerController.h"

#include "Blueprint/WidgetTree.h"
#include "Components/Border.h"
#include "Components/Button.h"
#include "Components/HorizontalBox.h"
#include "Components/HorizontalBoxSlot.h"
#include "Components/Image.h"
#include "Components/ScrollBox.h"
#include "Components/ScrollBoxSlot.h"
#include "Components/SizeBox.h"
#include "Components/TextBlock.h"
#include "Components/VerticalBox.h"
#include "Components/VerticalBoxSlot.h"
#include "Engine/Texture2D.h"

void UFrontlineOperationWidget::NativeConstruct()
{
    Super::NativeConstruct();

    if (!WidgetTree)
    {
        return;
    }

    UBorder* Background = WidgetTree->ConstructWidget<UBorder>();
    Background->SetBrushColor(FLinearColor(0.012f, 0.026f, 0.040f, 0.97f));
    Background->SetPadding(FMargin(12.0f));
    WidgetTree->RootWidget = Background;

    UScrollBox* ScreenScroll = WidgetTree->ConstructWidget<UScrollBox>();
    ScreenScroll->SetScrollBarVisibility(ESlateVisibility::Auto);
    ScreenScroll->SetAllowOverscroll(true);
    ScreenScroll->SetConsumeMouseWheel(EConsumeMouseWheel::WhenScrollingPossible);
    Background->SetContent(ScreenScroll);

    UVerticalBox* Layout = WidgetTree->ConstructWidget<UVerticalBox>();
    ScreenScroll->AddChild(Layout);

    UTextBlock* Header = WidgetTree->ConstructWidget<UTextBlock>();
    Header->SetText(FText::FromString(TEXT("FRONTLINE  /  SELECT OPERATION")));
    Header->SetColorAndOpacity(FSlateColor(FLinearColor(0.34f, 0.82f, 0.91f, 1.0f)));
    Header->SetJustification(ETextJustify::Center);
    Header->SetAutoWrapText(true);
    if (UVerticalBoxSlot* HeaderSlot = Layout->AddChildToVerticalBox(Header))
    {
        HeaderSlot->SetPadding(FMargin(4.0f, 5.0f));
        HeaderSlot->SetSize(FSlateChildSize(ESlateSizeRule::Automatic));
    }

    SelectedSummary = WidgetTree->ConstructWidget<UTextBlock>();
    SelectedSummary->SetColorAndOpacity(FSlateColor(FLinearColor(0.96f, 0.91f, 0.72f, 1.0f)));
    SelectedSummary->SetJustification(ETextJustify::Center);
    SelectedSummary->SetAutoWrapText(true);
    if (UVerticalBoxSlot* SummarySlot = Layout->AddChildToVerticalBox(SelectedSummary))
    {
        SummarySlot->SetPadding(FMargin(4.0f, 3.0f));
    }

    // One outer scroll region contains operation cards, difficulty, theatre
    // and launch controls so the full selection remains reachable on short phones.
    UVerticalBox* Cards = Layout;

    AddOperationCard(
        TEXT("RelayBeacon"),
        TEXT("RELAY BELT"),
        TEXT("Secure two relay points and hold the supply corridor."),
        EFrontlineOperationId::RelayBelt,
        Cards);

    AddOperationCard(
        TEXT("Generator"),
        TEXT("BLACKOUT PROTOCOL"),
        TEXT("Focus on the central relay. Limited starting resources."),
        EFrontlineOperationId::BlackoutProtocol,
        Cards);

    AddOperationCard(
        TEXT("Surveyor"),
        TEXT("SUPPLY LINE"),
        TEXT("Build your economy and maintain a steady resource route."),
        EFrontlineOperationId::SupplyLine,
        Cards);

    AddOperationCard(
        TEXT("Bastion"),
        TEXT("FRONTIER HOLD"),
        TEXT("Expand your base and hold the frontier through a longer operation."),
        EFrontlineOperationId::FrontierHold,
        Cards);

    AddOperationCard(
        TEXT("ResearchLab"),
        TEXT("FRONTIER SURVEY"),
        TEXT("A long-form reconnaissance and control operation with an opening phase."),
        EFrontlineOperationId::FrontierSurvey,
        Cards);

    UTextBlock* DifficultyHeading = WidgetTree->ConstructWidget<UTextBlock>();
    DifficultyHeading->SetText(FText::FromString(TEXT("RIVAL ECONOMY  /  DIFFICULTY")));
    DifficultyHeading->SetColorAndOpacity(FSlateColor(FLinearColor(0.34f, 0.82f, 0.91f, 1.0f)));
    DifficultyHeading->SetJustification(ETextJustify::Center);
    if (UVerticalBoxSlot* DifficultyHeadingSlot = Cards->AddChildToVerticalBox(DifficultyHeading))
    {
        DifficultyHeadingSlot->SetPadding(FMargin(4.0f, 7.0f));
    }

    UHorizontalBox* DifficultyRow = WidgetTree->ConstructWidget<UHorizontalBox>();
    if (UVerticalBoxSlot* DifficultyRowSlot = Cards->AddChildToVerticalBox(DifficultyRow))
    {
        DifficultyRowSlot->SetPadding(FMargin(0.0f, 3.0f));
        DifficultyRowSlot->SetSize(FSlateChildSize(ESlateSizeRule::Automatic));
    }

    const auto AddDifficultyChoice = [this, DifficultyRow](const FString& Label) -> UButton*
    {
        UButton* Button = WidgetTree->ConstructWidget<UButton>();
        Button->SetIsFocusable(true);
        Button->SetContentPadding(FMargin(5.0f, 8.0f));
        Button->SetBackgroundColor(FLinearColor(0.035f, 0.075f, 0.095f, 1.0f));

        UTextBlock* Text = WidgetTree->ConstructWidget<UTextBlock>();
        Text->SetText(FText::FromString(Label));
        Text->SetColorAndOpacity(FSlateColor(FLinearColor(0.95f, 0.97f, 0.98f, 1.0f)));
        Text->SetJustification(ETextJustify::Center);
        Button->AddChild(Text);

        if (UHorizontalBoxSlot* Slot = DifficultyRow->AddChildToHorizontalBox(Button))
        {
            Slot->SetSize(FSlateChildSize(1.0f));
            Slot->SetPadding(FMargin(3.0f, 0.0f));
        }
        DifficultyButtons.Add(Button);
        return Button;
    };

    if (UButton* Casual = AddDifficultyChoice(TEXT("CASUAL")))
    {
        Casual->OnClicked.AddDynamic(this, &UFrontlineOperationWidget::HandleCasualDifficulty);
    }
    if (UButton* Standard = AddDifficultyChoice(TEXT("STANDARD")))
    {
        Standard->OnClicked.AddDynamic(this, &UFrontlineOperationWidget::HandleStandardDifficulty);
    }
    if (UButton* Veteran = AddDifficultyChoice(TEXT("VETERAN")))
    {
        Veteran->OnClicked.AddDynamic(this, &UFrontlineOperationWidget::HandleVeteranDifficulty);
    }

    UTextBlock* TheatreHeading = WidgetTree->ConstructWidget<UTextBlock>();
    TheatreHeading->SetText(FText::FromString(TEXT("THEATRE  /  BATTLEFIELD")));
    TheatreHeading->SetColorAndOpacity(FSlateColor(FLinearColor(0.34f, 0.82f, 0.91f, 1.0f)));
    TheatreHeading->SetJustification(ETextJustify::Center);
    if (UVerticalBoxSlot* TheatreHeadingSlot = Cards->AddChildToVerticalBox(TheatreHeading))
    {
        TheatreHeadingSlot->SetPadding(FMargin(4.0f, 7.0f));
    }

    UHorizontalBox* TheatreRow = WidgetTree->ConstructWidget<UHorizontalBox>();
    if (UVerticalBoxSlot* TheatreRowSlot = Cards->AddChildToVerticalBox(TheatreRow))
    {
        TheatreRowSlot->SetPadding(FMargin(0.0f, 3.0f));
        TheatreRowSlot->SetSize(FSlateChildSize(ESlateSizeRule::Automatic));
    }

    const auto AddTheatreChoice = [this, TheatreRow](
        const FString& AssetName,
        const FString& Label,
        const EFrontlineTheatreId Theatre) -> UButton*
    {
        UButton* Button = WidgetTree->ConstructWidget<UButton>();
        Button->SetIsFocusable(true);
        Button->SetContentPadding(FMargin(5.0f));
        Button->SetBackgroundColor(FLinearColor(0.035f, 0.075f, 0.095f, 1.0f));

        UVerticalBox* Column = WidgetTree->ConstructWidget<UVerticalBox>();
        USizeBox* ImageFrame = WidgetTree->ConstructWidget<USizeBox>();
        ImageFrame->SetWidthOverride(132.0f);
        ImageFrame->SetHeightOverride(62.0f);

        const FString TexturePath = FString::Printf(
            TEXT("/Game/FRONTLINE/Previews/T_%s.T_%s"),
            *AssetName, *AssetName);
        if (UTexture2D* Texture = LoadObject<UTexture2D>(nullptr, *TexturePath))
        {
            UImage* Image = WidgetTree->ConstructWidget<UImage>();
            Image->SetBrushFromTexture(Texture, false);
            ImageFrame->SetContent(Image);
        }
        else
        {
            UBorder* Fallback = WidgetTree->ConstructWidget<UBorder>();
            Fallback->SetBrushColor(FLinearColor(0.09f, 0.20f, 0.25f, 1.0f));
            UTextBlock* Mark = WidgetTree->ConstructWidget<UTextBlock>();
            Mark->SetText(FText::FromString(TEXT("MAP")));
            Mark->SetJustification(ETextJustify::Center);
            Fallback->SetContent(Mark);
            ImageFrame->SetContent(Fallback);
        }

        Column->AddChildToVerticalBox(ImageFrame);
        UTextBlock* Name = WidgetTree->ConstructWidget<UTextBlock>();
        Name->SetText(FText::FromString(Label));
        Name->SetJustification(ETextJustify::Center);
        Name->SetAutoWrapText(true);
        Name->SetColorAndOpacity(FSlateColor(FLinearColor(0.94f, 0.97f, 0.98f, 1.0f)));
        if (UVerticalBoxSlot* NameSlot = Column->AddChildToVerticalBox(Name))
        {
            NameSlot->SetPadding(FMargin(2.0f, 3.0f));
        }

        Button->AddChild(Column);
        if (UHorizontalBoxSlot* Slot = TheatreRow->AddChildToHorizontalBox(Button))
        {
            Slot->SetSize(FSlateChildSize(1.0f));
            Slot->SetPadding(FMargin(3.0f, 0.0f));
        }

        TheatreButtons.Add(Button);
        if (Theatre == EFrontlineTheatreId::FrontierTestRange)
        {
            Button->OnClicked.AddDynamic(this, &UFrontlineOperationWidget::HandleFrontierTestRange);
        }
        else
        {
            Button->OnClicked.AddDynamic(this, &UFrontlineOperationWidget::HandleCinderBasin);
        }
        return Button;
    };

    AddTheatreChoice(
        TEXT("RelayBeacon"),
        TEXT("FRONTIER TEST RANGE"),
        EFrontlineTheatreId::FrontierTestRange);
    AddTheatreChoice(
        TEXT("AlloyDeposit"),
        TEXT("CINDER BASIN"),
        EFrontlineTheatreId::CinderBasin);

    UButton* StartButton = WidgetTree->ConstructWidget<UButton>();
    StartButton->SetIsFocusable(true);
    StartButton->SetContentPadding(FMargin(10.0f));
    StartButton->SetBackgroundColor(FLinearColor(0.08f, 0.34f, 0.43f, 1.0f));

    UTextBlock* StartLabel = WidgetTree->ConstructWidget<UTextBlock>();
    StartLabel->SetText(FText::FromString(TEXT("DEPLOY  /  START OPERATION")));
    StartLabel->SetColorAndOpacity(FSlateColor(FLinearColor::White));
    StartLabel->SetJustification(ETextJustify::Center);
    StartButton->AddChild(StartLabel);
    StartButton->OnClicked.AddDynamic(this, &UFrontlineOperationWidget::HandleStartOperation);

    if (UVerticalBoxSlot* StartSlot = Layout->AddChildToVerticalBox(StartButton))
    {
        StartSlot->SetPadding(FMargin(0.0f, 5.0f));
        StartSlot->SetSize(FSlateChildSize(ESlateSizeRule::Automatic));
    }

    UTextBlock* Footer = WidgetTree->ConstructWidget<UTextBlock>();
    Footer->SetText(FText::FromString(TEXT("ANDROID TOUCH READY  /  CHOOSE YOUR DEPLOYMENT")));
    Footer->SetColorAndOpacity(FSlateColor(FLinearColor(0.54f, 0.66f, 0.70f, 1.0f)));
    Footer->SetJustification(ETextJustify::Center);
    if (UVerticalBoxSlot* FooterSlot = Layout->AddChildToVerticalBox(Footer))
    {
        FooterSlot->SetPadding(FMargin(3.0f, 3.0f));
    }

    int32 ViewportWidth = 0;
    int32 ViewportHeight = 0;
    if (APlayerController* Player = GetOwningPlayer())
    {
        Player->GetViewportSize(ViewportWidth, ViewportHeight);
    }

    const float SafeWidth = ViewportWidth > 0
        ? FMath::Clamp(static_cast<float>(ViewportWidth) - 28.0f, 300.0f, 520.0f)
        : 360.0f;
    const float SafeHeight = ViewportHeight > 0
        ? FMath::Clamp(static_cast<float>(ViewportHeight) - 28.0f, 300.0f, 760.0f)
        : 560.0f;

    SetDesiredSizeInViewport(FVector2D(SafeWidth, SafeHeight));
    SetAlignmentInViewport(FVector2D(0.5f, 0.5f));
    SetPositionInViewport(
        FVector2D(static_cast<float>(ViewportWidth) * 0.5f,
                  static_cast<float>(ViewportHeight) * 0.5f),
        false);

    SelectOperation(EFrontlineOperationId::RelayBelt);
    SelectDifficulty(EFrontlineDifficulty::Standard);
    SelectTheatre(EFrontlineTheatreId::FrontierTestRange);
}

void UFrontlineOperationWidget::AddOperationCard(
    const FString& AssetName,
    const FString& Title,
    const FString& Description,
    const EFrontlineOperationId Operation,
    UVerticalBox* Parent)
{
    if (!WidgetTree || !Parent)
    {
        return;
    }

    UButton* Button = WidgetTree->ConstructWidget<UButton>();
    Button->SetIsFocusable(true);
    Button->SetContentPadding(FMargin(7.0f));
    Button->SetBackgroundColor(FLinearColor(0.035f, 0.075f, 0.095f, 1.0f));

    UHorizontalBox* Row = WidgetTree->ConstructWidget<UHorizontalBox>();
    USizeBox* ImageFrame = WidgetTree->ConstructWidget<USizeBox>();
    ImageFrame->SetWidthOverride(100.0f);
    ImageFrame->SetHeightOverride(68.0f);

    const FString TexturePath = FString::Printf(
        TEXT("/Game/FRONTLINE/Previews/T_%s.T_%s"),
        *AssetName,
        *AssetName);
    if (UTexture2D* Texture = LoadObject<UTexture2D>(nullptr, *TexturePath))
    {
        UImage* Image = WidgetTree->ConstructWidget<UImage>();
        Image->SetBrushFromTexture(Texture, false);
        ImageFrame->SetContent(Image);
    }
    else
    {
        UBorder* Fallback = WidgetTree->ConstructWidget<UBorder>();
        Fallback->SetBrushColor(FLinearColor(0.09f, 0.20f, 0.25f, 1.0f));
        UTextBlock* Mark = WidgetTree->ConstructWidget<UTextBlock>();
        Mark->SetText(FText::FromString(TEXT("OPS")));
        Mark->SetColorAndOpacity(FSlateColor(FLinearColor(0.50f, 0.88f, 0.91f, 1.0f)));
        Mark->SetJustification(ETextJustify::Center);
        Fallback->SetContent(Mark);
        ImageFrame->SetContent(Fallback);
    }

    if (UHorizontalBoxSlot* ImageSlot = Row->AddChildToHorizontalBox(ImageFrame))
    {
        ImageSlot->SetSize(FSlateChildSize(ESlateSizeRule::Automatic));
        ImageSlot->SetPadding(FMargin(0.0f, 0.0f, 9.0f, 0.0f));
        ImageSlot->SetVerticalAlignment(VAlign_Center);
    }

    UVerticalBox* TextColumn = WidgetTree->ConstructWidget<UVerticalBox>();
    UTextBlock* TitleText = WidgetTree->ConstructWidget<UTextBlock>();
    TitleText->SetText(FText::FromString(Title));
    TitleText->SetColorAndOpacity(FSlateColor(FLinearColor(0.95f, 0.97f, 0.98f, 1.0f)));
    TitleText->SetAutoWrapText(true);
    TextColumn->AddChildToVerticalBox(TitleText);

    UTextBlock* DescriptionText = WidgetTree->ConstructWidget<UTextBlock>();
    DescriptionText->SetText(FText::FromString(Description));
    DescriptionText->SetColorAndOpacity(FSlateColor(FLinearColor(0.65f, 0.74f, 0.77f, 1.0f)));
    DescriptionText->SetAutoWrapText(true);
    if (UVerticalBoxSlot* DescriptionSlot = TextColumn->AddChildToVerticalBox(DescriptionText))
    {
        DescriptionSlot->SetPadding(FMargin(0.0f, 3.0f));
    }

    if (UHorizontalBoxSlot* TextSlot = Row->AddChildToHorizontalBox(TextColumn))
    {
        TextSlot->SetSize(FSlateChildSize(1.0f));
        TextSlot->SetVerticalAlignment(VAlign_Center);
    }

    Button->AddChild(Row);
    if (UVerticalBoxSlot* ButtonSlot = Parent->AddChildToVerticalBox(Button))
    {
        ButtonSlot->SetPadding(FMargin(0.0f, 3.0f));
    }

    OperationButtons.Add(Button);
    switch (Operation)
    {
    case EFrontlineOperationId::RelayBelt:
        Button->OnClicked.AddDynamic(this, &UFrontlineOperationWidget::HandleRelayBelt);
        break;
    case EFrontlineOperationId::BlackoutProtocol:
        Button->OnClicked.AddDynamic(this, &UFrontlineOperationWidget::HandleBlackoutProtocol);
        break;
    case EFrontlineOperationId::SupplyLine:
        Button->OnClicked.AddDynamic(this, &UFrontlineOperationWidget::HandleSupplyLine);
        break;
    case EFrontlineOperationId::FrontierHold:
        Button->OnClicked.AddDynamic(this, &UFrontlineOperationWidget::HandleFrontierHold);
        break;
    case EFrontlineOperationId::FrontierSurvey:
        Button->OnClicked.AddDynamic(this, &UFrontlineOperationWidget::HandleFrontierSurvey);
        break;
    default:
        break;
    }
}

void UFrontlineOperationWidget::SelectOperation(const EFrontlineOperationId Operation)
{
    SelectedOperation = Operation;

    const TCHAR* OperationName = TEXT("RELAY BELT");
    const TCHAR* Briefing = TEXT("Secure two relay points and hold the supply corridor.");
    switch (Operation)
    {
    case EFrontlineOperationId::BlackoutProtocol:
        OperationName = TEXT("BLACKOUT PROTOCOL");
        Briefing = TEXT("One central relay. Reduced starting resources.");
        break;
    case EFrontlineOperationId::SupplyLine:
        OperationName = TEXT("SUPPLY LINE");
        Briefing = TEXT("Higher starting stock. Focus on resource routes.");
        break;
    case EFrontlineOperationId::FrontierHold:
        OperationName = TEXT("FRONTIER HOLD");
        Briefing = TEXT("Expanded starting resources and a longer hold.");
        break;
    case EFrontlineOperationId::FrontierSurvey:
        OperationName = TEXT("FRONTIER SURVEY");
        Briefing = TEXT("A long operation with a seven-minute opening phase.");
        break;
    default:
        break;
    }

    const TCHAR* DifficultyName = TEXT("STANDARD");
    const TCHAR* DifficultyBrief = TEXT("Rival income 1.0x. Base expansion every 20s. Up to 2 Surveyors. Mission rules unchanged.");
    switch (SelectedDifficulty)
    {
    case EFrontlineDifficulty::Casual:
        DifficultyName = TEXT("CASUAL");
        DifficultyBrief = TEXT("Rival income 0.78x. Expansion every 28s. Up to 1 Surveyor. Mission time +15%, hold time -10%.");
        break;
    case EFrontlineDifficulty::Veteran:
        DifficultyName = TEXT("VETERAN");
        DifficultyBrief = TEXT("Rival income 1.22x. Expansion every 14s. Up to 3 Surveyors. Mission time -10%, hold time +12%.");
        break;
    case EFrontlineDifficulty::Standard:
    default:
        break;
    }

    const TCHAR* TheatreName = TEXT("FRONTIER TEST RANGE");
    const TCHAR* TheatreBrief = TEXT("Open training ground with a broad approach corridor.");
    if (SelectedTheatre == EFrontlineTheatreId::CinderBasin)
    {
        TheatreName = TEXT("CINDER BASIN");
        TheatreBrief = TEXT("Narrow ridge passes, relocated resource fields and three separated Relay approaches.");
    }

    if (SelectedSummary)
    {
        SelectedSummary->SetText(FText::FromString(FString::Printf(
            TEXT("THEATRE  /  %s\n%s\nOPERATION  /  %s\n%s\nDIFFICULTY  /  %s\n%s"),
            TheatreName,
            TheatreBrief,
            OperationName,
            Briefing,
            DifficultyName,
            DifficultyBrief)));
    }

    for (int32 Index = 0; Index < OperationButtons.Num(); ++Index)
    {
        if (OperationButtons[Index])
        {
            OperationButtons[Index]->SetBackgroundColor(
                Index == static_cast<int32>(Operation)
                    ? FLinearColor(0.08f, 0.29f, 0.36f, 1.0f)
                    : FLinearColor(0.035f, 0.075f, 0.095f, 1.0f));
        }
    }
}

void UFrontlineOperationWidget::SelectDifficulty(const EFrontlineDifficulty Difficulty)
{
    SelectedDifficulty = Difficulty;

    for (int32 Index = 0; Index < DifficultyButtons.Num(); ++Index)
    {
        if (DifficultyButtons[Index])
        {
            DifficultyButtons[Index]->SetBackgroundColor(
                Index == static_cast<int32>(Difficulty)
                    ? FLinearColor(0.08f, 0.29f, 0.36f, 1.0f)
                    : FLinearColor(0.035f, 0.075f, 0.095f, 1.0f));
        }
    }

    SelectOperation(SelectedOperation);
}

void UFrontlineOperationWidget::HandleCasualDifficulty()
{
    SelectDifficulty(EFrontlineDifficulty::Casual);
}

void UFrontlineOperationWidget::HandleStandardDifficulty()
{
    SelectDifficulty(EFrontlineDifficulty::Standard);
}

void UFrontlineOperationWidget::HandleVeteranDifficulty()
{
    SelectDifficulty(EFrontlineDifficulty::Veteran);
}

void UFrontlineOperationWidget::SelectTheatre(const EFrontlineTheatreId Theatre)
{
    SelectedTheatre = Theatre;
    for (int32 Index = 0; Index < TheatreButtons.Num(); ++Index)
    {
        if (TheatreButtons[Index])
        {
            TheatreButtons[Index]->SetBackgroundColor(
                Index == static_cast<int32>(Theatre)
                    ? FLinearColor(0.08f, 0.29f, 0.36f, 1.0f)
                    : FLinearColor(0.035f, 0.075f, 0.095f, 1.0f));
        }
    }

    SelectOperation(SelectedOperation);
}


void UFrontlineOperationWidget::HandleRelayBelt()
{
    SelectOperation(EFrontlineOperationId::RelayBelt);
}

void UFrontlineOperationWidget::HandleBlackoutProtocol()
{
    SelectOperation(EFrontlineOperationId::BlackoutProtocol);
}

void UFrontlineOperationWidget::HandleSupplyLine()
{
    SelectOperation(EFrontlineOperationId::SupplyLine);
}

void UFrontlineOperationWidget::HandleFrontierHold()
{
    SelectOperation(EFrontlineOperationId::FrontierHold);
}

void UFrontlineOperationWidget::HandleFrontierSurvey()
{
    SelectOperation(EFrontlineOperationId::FrontierSurvey);
}

void UFrontlineOperationWidget::HandleFrontierTestRange()
{
    SelectTheatre(EFrontlineTheatreId::FrontierTestRange);
}

void UFrontlineOperationWidget::HandleCinderBasin()
{
    SelectTheatre(EFrontlineTheatreId::CinderBasin);
}

void UFrontlineOperationWidget::HandleStartOperation()
{
    if (AFrontlinePlayerController* Controller =
        Cast<AFrontlinePlayerController>(GetOwningPlayer()))
    {
        Controller->ConfirmOperationSelection(SelectedOperation, SelectedDifficulty, SelectedTheatre);
    }
}
