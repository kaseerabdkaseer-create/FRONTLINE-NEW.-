#include "FrontlineHUD.h"

#include "CanvasItem.h"
#include "Engine/Canvas.h"
#include "FrontlinePlayerController.h"

void AFrontlineHUD::DrawHUD()
{
    Super::DrawHUD();

    const AFrontlinePlayerController* FrontlineController =
        Cast<AFrontlinePlayerController>(PlayerOwner);

    if (!Canvas || !FrontlineController || !FrontlineController->IsSelectionBoxActive())
    {
        return;
    }

    const FVector2D Start = FrontlineController->GetSelectionBoxStart();
    const FVector2D End = FrontlineController->GetSelectionBoxEnd();

    const FVector2D Position(
        FMath::Min(Start.X, End.X),
        FMath::Min(Start.Y, End.Y));

    const FVector2D Size(
        FMath::Abs(End.X - Start.X),
        FMath::Abs(End.Y - Start.Y));

    if (Size.SizeSquared() < 4.0f)
    {
        return;
    }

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
