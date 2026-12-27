#include "FrontlineHUD.h"

#include "CanvasItem.h"
#include "Engine/Canvas.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "EngineUtils.h"

#include "FrontlineBuilding.h"
#include "FrontlineEconomySubsystem.h"
#include "FrontlineObjectiveSubsystem.h"
#include "FrontlinePlayerController.h"
#include "FrontlineRTSCameraPawn.h"
#include "FrontlineRelayBeacon.h"
#include "FrontlineResourceDeposit.h"
#include "FrontlineUnit.h"

namespace FrontlineHUD
{
    const FLinearColor PanelFill(0.025f, 0.045f, 0.065f, 0.86f);
    const FLinearColor PanelOutline(0.28f, 0.42f, 0.48f, 0.9f);
    const FLinearColor FriendlyColor(0.18f, 0.55f, 0.92f, 1.0f);
    const FLinearColor RivalColor(0.92f, 0.36f, 0.22f, 1.0f);
    const FLinearColor NeutralColor(0.72f, 0.75f, 0.75f, 1.0f);
    const FLinearColor GoldColor(0.95f, 0.73f, 0.28f, 1.0f);
    const FLinearColor TextColor(0.9f, 0.94f, 0.96f, 1.0f);

    void DrawPanel(UCanvas* Canvas, const FVector2D& Position, const FVector2D& Size, const float LineThickness = 1.0f)
    {
        if (!Canvas)
        {
            return;
        }

        FCanvasTileItem Fill(Position, Size, PanelFill);
        Fill.BlendMode = SE_BLEND_Translucent;
        Canvas->DrawItem(Fill);

        FCanvasBoxItem Border(Position, Size);
        Border.LineThickness = LineThickness;
        Border.SetColor(PanelOutline);
        Canvas->DrawItem(Border);
    }

    void DrawLabel(UCanvas* Canvas, const FVector2D& Position, const FString& Text, const float Scale, const FLinearColor& Color = TextColor)
    {
        if (!Canvas || !GEngine)
        {
            return;
        }

        FCanvasTextItem TextItem(Position, FText::FromString(Text), GEngine->GetSmallFont(), Color);
        TextItem.Scale = FVector2D(Scale, Scale);
        TextItem.EnableShadow(FLinearColor::Black);
        Canvas->DrawItem(TextItem);
    }

    FVector2D ToMiniMap(const FVector& WorldLocation, const FVector2D& MapPosition, const FVector2D& MapSize, const float MapHalfExtent)
    {
        const float NormalizedX = FMath::Clamp((WorldLocation.X + MapHalfExtent) / (MapHalfExtent * 2.0f), 0.0f, 1.0f);
        const float NormalizedY = FMath::Clamp((WorldLocation.Y + MapHalfExtent) / (MapHalfExtent * 2.0f), 0.0f, 1.0f);
        return FVector2D(
            MapPosition.X + NormalizedX * MapSize.X,
            MapPosition.Y + (1.0f - NormalizedY) * MapSize.Y);
    }

    void DrawDot(UCanvas* Canvas, const FVector2D& Position, const float Radius, const FLinearColor& Color)
    {
        const FVector2D Size(Radius * 2.0f, Radius * 2.0f);
        FCanvasTileItem Dot(Position - Size * 0.5f, Size, Color);
        Dot.BlendMode = SE_BLEND_Translucent;
        Canvas->DrawItem(Dot);
    }
}

void AFrontlineHUD::DrawHUD()
{
    Super::DrawHUD();

    if (!Canvas || !PlayerOwner || !GetWorld())
    {
        return;
    }

    const float ScreenWidth = static_cast<float>(Canvas->SizeX);
    const float ScreenHeight = static_cast<float>(Canvas->SizeY);
    const float Scale = FMath::Clamp(ScreenWidth / 1280.0f, 0.62f, 1.12f);
    const float Margin = 12.0f * Scale;

    UGameInstance* GameInstance = GetWorld()->GetGameInstance();
    UFrontlineEconomySubsystem* Economy =
        GameInstance ? GameInstance->GetSubsystem<UFrontlineEconomySubsystem>() : nullptr;
    UFrontlineObjectiveSubsystem* Objectives = GetWorld()->GetSubsystem<UFrontlineObjectiveSubsystem>();
    const AFrontlinePlayerController* FrontlineController =
        Cast<AFrontlinePlayerController>(PlayerOwner);

    // Compact top resource rail: values only, no oversized headings.
    const FVector2D ResourcePanelSize(372.0f * Scale, 43.0f * Scale);
    const FVector2D ResourcePanelPosition((ScreenWidth - ResourcePanelSize.X) * 0.5f, Margin);
    FrontlineHUD::DrawPanel(Canvas, ResourcePanelPosition, ResourcePanelSize, 1.0f * Scale);

    if (Economy)
    {
        const float SegmentWidth = ResourcePanelSize.X / 3.0f;
        const FString CreditsText = FString::Printf(TEXT("CR  %lld"), Economy->GetBalance(EFrontlineResource::Credits));
        const FString AlloyText = FString::Printf(TEXT("AL  %lld"), Economy->GetBalance(EFrontlineResource::Alloy));
        const FString EnergyText = FString::Printf(TEXT("EN  %lld"), Economy->GetBalance(EFrontlineResource::Energy));

        FrontlineHUD::DrawLabel(Canvas, ResourcePanelPosition + FVector2D(12.0f * Scale, 13.0f * Scale), CreditsText, 0.88f * Scale, FrontlineHUD::GoldColor);
        FrontlineHUD::DrawLabel(Canvas, ResourcePanelPosition + FVector2D(SegmentWidth + 8.0f * Scale, 13.0f * Scale), AlloyText, 0.88f * Scale);
        FrontlineHUD::DrawLabel(Canvas, ResourcePanelPosition + FVector2D(SegmentWidth * 2.0f + 8.0f * Scale, 13.0f * Scale), EnergyText, 0.88f * Scale);
    }

    // Objective status occupies a small, separate chip.
    if (Objectives)
    {
        const FVector2D ObjectivePanelPosition(Margin, Margin);
        const FVector2D ObjectivePanelSize(140.0f * Scale, 43.0f * Scale);
        FrontlineHUD::DrawPanel(Canvas, ObjectivePanelPosition, ObjectivePanelSize, 1.0f * Scale);

        const FString RelayText = FString::Printf(
            TEXT("RELAY  %d / %d"),
            Objectives->GetFriendlyRelayCount(),
            3);
        FrontlineHUD::DrawLabel(Canvas, ObjectivePanelPosition + FVector2D(10.0f * Scale, 7.0f * Scale), RelayText, 0.78f * Scale);
        FrontlineHUD::DrawLabel(
            Canvas,
            ObjectivePanelPosition + FVector2D(10.0f * Scale, 24.0f * Scale),
            FString::Printf(TEXT("HOLD  %d%%"), FMath::RoundToInt(Objectives->GetFriendlyHoldProgress() * 100.0f)),
            0.72f * Scale,
            FrontlineHUD::GoldColor);
    }

    // Context strip: keep it short and tied to current selection.
    if (FrontlineController)
    {
        const int32 UnitCount = FrontlineController->GetSelectedUnits().Num();
        const int32 BuildingCount = FrontlineController->GetSelectedBuildings().Num();
        if (UnitCount > 0 || BuildingCount > 0)
        {
            const FVector2D SelectionSize(220.0f * Scale, 42.0f * Scale);
            const FVector2D SelectionPosition(Margin, ScreenHeight - SelectionSize.Y - Margin);
            FrontlineHUD::DrawPanel(Canvas, SelectionPosition, SelectionSize, 1.0f * Scale);

            const FString SelectionText = UnitCount > 0
                ? FString::Printf(TEXT("UNITS  %d"), UnitCount)
                : FString::Printf(TEXT("FACILITIES  %d"), BuildingCount);
            FrontlineHUD::DrawLabel(Canvas, SelectionPosition + FVector2D(12.0f * Scale, 12.0f * Scale), SelectionText, 0.9f * Scale, FrontlineHUD::FriendlyColor);
        }
    }

    // Minimap blockout. Map coordinates will remain stable as original theatre
    // art and terrain replace the temporary primitives.
    const float MapHalfExtent = 28000.0f;
    const FVector2D MiniMapSize(154.0f * Scale, 154.0f * Scale);
    const FVector2D MiniMapPosition(ScreenWidth - MiniMapSize.X - Margin, ScreenHeight - MiniMapSize.Y - Margin);
    FrontlineHUD::DrawPanel(Canvas, MiniMapPosition, MiniMapSize, 1.0f * Scale);

    const FVector2D InnerPosition = MiniMapPosition + FVector2D(5.0f * Scale, 5.0f * Scale);
    const FVector2D InnerSize = MiniMapSize - FVector2D(10.0f * Scale, 10.0f * Scale);

    for (TActorIterator<AFrontlineResourceDeposit> It(GetWorld()); It; ++It)
    {
        if (const AFrontlineResourceDeposit* Deposit = *It)
        {
            const FVector2D DotPosition = FrontlineHUD::ToMiniMap(Deposit->GetActorLocation(), InnerPosition, InnerSize, MapHalfExtent);
            FrontlineHUD::DrawDot(Canvas, DotPosition, 4.5f * Scale, FrontlineHUD::GoldColor);
        }
    }

    for (TActorIterator<AFrontlineBuilding> It(GetWorld()); It; ++It)
    {
        const AFrontlineBuilding* Building = *It;
        if (!IsValid(Building))
        {
            continue;
        }

        const FVector2D DotPosition = FrontlineHUD::ToMiniMap(Building->GetActorLocation(), InnerPosition, InnerSize, MapHalfExtent);
        FrontlineHUD::DrawDot(
            Canvas,
            DotPosition,
            4.6f * Scale,
            Building->IsFriendly() ? FrontlineHUD::FriendlyColor : FrontlineHUD::RivalColor);
    }

    for (TActorIterator<AFrontlineRelayBeacon> It(GetWorld()); It; ++It)
    {
        const AFrontlineRelayBeacon* Relay = *It;
        if (!IsValid(Relay))
        {
            continue;
        }

        FLinearColor RelayColor = FrontlineHUD::NeutralColor;
        if (Relay->IsContested())
        {
            RelayColor = FrontlineHUD::GoldColor;
        }
        else if (Relay->GetOwnerTeam() == EFrontlineRelayOwner::Friendly)
        {
            RelayColor = FrontlineHUD::FriendlyColor;
        }
        else if (Relay->GetOwnerTeam() == EFrontlineRelayOwner::Rival)
        {
            RelayColor = FrontlineHUD::RivalColor;
        }

        const FVector2D DotPosition = FrontlineHUD::ToMiniMap(Relay->GetActorLocation(), InnerPosition, InnerSize, MapHalfExtent);
        FrontlineHUD::DrawDot(Canvas, DotPosition, 6.0f * Scale, RelayColor);
    }

    for (TActorIterator<AFrontlineUnit> It(GetWorld()); It; ++It)
    {
        const AFrontlineUnit* Unit = *It;
        if (!IsValid(Unit))
        {
            continue;
        }

        const FVector2D DotPosition = FrontlineHUD::ToMiniMap(Unit->GetActorLocation(), InnerPosition, InnerSize, MapHalfExtent);
        FrontlineHUD::DrawDot(
            Canvas,
            DotPosition,
            2.6f * Scale,
            Unit->IsFriendly() ? FrontlineHUD::FriendlyColor : FrontlineHUD::RivalColor);
    }

    if (const AFrontlineRTSCameraPawn* CameraPawn = Cast<AFrontlineRTSCameraPawn>(PlayerOwner->GetPawn()))
    {
        const FVector CameraLocation = CameraPawn->GetActorLocation();
        const float AspectRatio = ScreenWidth > 0.0f ? ScreenHeight / ScreenWidth : 1.0f;
        const float HalfWidth = CameraPawn->GetCurrentZoomWidth() * 0.5f;
        const float HalfHeight = HalfWidth * AspectRatio;
        const FVector2D TopLeft = FrontlineHUD::ToMiniMap(
            FVector(CameraLocation.X - HalfWidth, CameraLocation.Y + HalfHeight, 0.0f),
            InnerPosition,
            InnerSize,
            MapHalfExtent);
        const FVector2D BottomRight = FrontlineHUD::ToMiniMap(
            FVector(CameraLocation.X + HalfWidth, CameraLocation.Y - HalfHeight, 0.0f),
            InnerPosition,
            InnerSize,
            MapHalfExtent);

        FCanvasBoxItem CameraFrame(
            TopLeft,
            FVector2D(FMath::Abs(BottomRight.X - TopLeft.X), FMath::Abs(BottomRight.Y - TopLeft.Y)));
        CameraFrame.LineThickness = 1.2f * Scale;
        CameraFrame.SetColor(FLinearColor(0.92f, 0.96f, 0.98f, 0.9f));
        Canvas->DrawItem(CameraFrame);
    }

    // Selection marquee always renders above the world/minimap.
    if (FrontlineController && FrontlineController->IsSelectionBoxActive())
    {
        const FVector2D Start = FrontlineController->GetSelectionBoxStart();
        const FVector2D End = FrontlineController->GetSelectionBoxEnd();

        const FVector2D Position(
            FMath::Min(Start.X, End.X),
            FMath::Min(Start.Y, End.Y));

        const FVector2D Size(
            FMath::Abs(End.X - Start.X),
            FMath::Abs(End.Y - Start.Y));

        if (Size.SizeSquared() >= 4.0f)
        {
            FCanvasTileItem Fill(
                Position,
                Size,
                FLinearColor(0.13f, 0.39f, 0.92f, 0.12f));
            Fill.BlendMode = SE_BLEND_Translucent;
            Canvas->DrawItem(Fill);

            FCanvasBoxItem Border(Position, Size);
            Border.LineThickness = 2.0f;
            Border.SetColor(FLinearColor(0.18f, 0.48f, 1.0f, 0.96f));
            Canvas->DrawItem(Border);
        }
    }
}
