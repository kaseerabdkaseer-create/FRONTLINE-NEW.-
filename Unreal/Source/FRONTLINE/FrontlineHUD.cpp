#include "FrontlineHUD.h"

#include "CanvasItem.h"
#include "Engine/Canvas.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "EngineUtils.h"

#include "FrontlineBuilding.h"
#include "FrontlineCapacitySubsystem.h"
#include "FrontlineEconomySubsystem.h"
#include "FrontlineFogSubsystem.h"
#include "FrontlineGeneralSubsystem.h"
#include "FrontlineEconomySimulationSubsystem.h"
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

    // Screen-space fog overlay is drawn before the HUD so UI remains readable.
    if (Fog)
    {
        if (const AFrontlineRTSCameraPawn* FogCamera = Cast<AFrontlineRTSCameraPawn>(PlayerOwner->GetPawn()))
        {
            const FVector CameraLocation = FogCamera->GetActorLocation();
            const float FogHalfWidth = FogCamera->GetCurrentZoomWidth() * 0.5f;
            const float FogHalfHeight = FogHalfWidth * (ScreenHeight / FMath::Max(1.0f, ScreenWidth));
            const float CellSize = Fog->GetGridCellSize();
            const float FogMapHalfExtent = Fog->GetMapHalfExtent();

            const int32 MinCellX = FMath::Max(0, FMath::FloorToInt((CameraLocation.X - FogHalfWidth + FogMapHalfExtent) / CellSize) - 1);
            const int32 MaxCellX = FMath::Min(Fog->GetGridWidth() - 1, FMath::FloorToInt((CameraLocation.X + FogHalfWidth + FogMapHalfExtent) / CellSize) + 1);
            const int32 MinCellY = FMath::Max(0, FMath::FloorToInt((CameraLocation.Y - FogHalfHeight + FogMapHalfExtent) / CellSize) - 1);
            const int32 MaxCellY = FMath::Min(Fog->GetGridWidth() - 1, FMath::FloorToInt((CameraLocation.Y + FogHalfHeight + FogMapHalfExtent) / CellSize) + 1);

            for (int32 CellY = MinCellY; CellY <= MaxCellY; ++CellY)
            {
                for (int32 CellX = MinCellX; CellX <= MaxCellX; ++CellX)
                {
                    const uint8 CellState = Fog->GetCellState(CellX, CellY);
                    if (CellState >= 2)
                    {
                        continue;
                    }

                    const float WorldMinX = -FogMapHalfExtent + static_cast<float>(CellX) * CellSize;
                    const float WorldMinY = -FogMapHalfExtent + static_cast<float>(CellY) * CellSize;
                    const float WorldMaxX = WorldMinX + CellSize;
                    const float WorldMaxY = WorldMinY + CellSize;

                    FVector2D CornerA, CornerB, CornerC, CornerD;
                    const bool bProjected =
                        PlayerOwner->ProjectWorldLocationToScreen(FVector(WorldMinX, WorldMinY, 0.0f), CornerA, true) &&
                        PlayerOwner->ProjectWorldLocationToScreen(FVector(WorldMinX, WorldMaxY, 0.0f), CornerB, true) &&
                        PlayerOwner->ProjectWorldLocationToScreen(FVector(WorldMaxX, WorldMinY, 0.0f), CornerC, true) &&
                        PlayerOwner->ProjectWorldLocationToScreen(FVector(WorldMaxX, WorldMaxY, 0.0f), CornerD, true);

                    if (!bProjected)
                    {
                        continue;
                    }

                    const float MinX = FMath::Min(FMath::Min(CornerA.X, CornerB.X), FMath::Min(CornerC.X, CornerD.X));
                    const float MaxX = FMath::Max(FMath::Max(CornerA.X, CornerB.X), FMath::Max(CornerC.X, CornerD.X));
                    const float MinY = FMath::Min(FMath::Min(CornerA.Y, CornerB.Y), FMath::Min(CornerC.Y, CornerD.Y));
                    const float MaxY = FMath::Max(FMath::Max(CornerA.Y, CornerB.Y), FMath::Max(CornerC.Y, CornerD.Y));

                    const FVector2D Position(MinX, MinY);
                    const FVector2D Size(MaxX - MinX + 1.0f, MaxY - MinY + 1.0f);
                    if (Size.X <= 0.0f || Size.Y <= 0.0f)
                    {
                        continue;
                    }

                    const FLinearColor FogColor = CellState == 1
                        ? FLinearColor(0.018f, 0.028f, 0.039f, 0.58f)
                        : FLinearColor(0.008f, 0.014f, 0.020f, 0.86f);

                    FCanvasTileItem FogTile(Position, Size, FogColor);
                    FogTile.BlendMode = SE_BLEND_Translucent;
                    Canvas->DrawItem(FogTile);
                }
            }
        }
    }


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

    if (const UFrontlineCapacitySubsystem* Capacity = GetWorld()->GetSubsystem<UFrontlineCapacitySubsystem>())
    {
        const FFrontlineCapacitySnapshot Snapshot = Capacity->GetCapacitySnapshot();
        const UFrontlineEconomySimulationSubsystem* Power =
            GetWorld()->GetSubsystem<UFrontlineEconomySimulationSubsystem>();
        const FVector2D CapacitySize(348.0f * Scale, 28.0f * Scale);
        const FVector2D CapacityPosition((ScreenWidth - CapacitySize.X) * 0.5f, Margin + 47.0f * Scale);
        FrontlineHUD::DrawPanel(Canvas, CapacityPosition, CapacitySize, 1.0f * Scale);
        const FString PowerLabel = Power
            ? FString::Printf(TEXT("PWR %.1f/%.1f"), Power->GetPowerOutputPerSecond(), Power->GetPowerDemandPerSecond())
            : TEXT("PWR --");
        const FString CapacityLabel = FString::Printf(
            TEXT("SUP %d/%d   FAC %d/%d"),
            Snapshot.ArmySupplyUsed,
            Snapshot.ArmySupplyCapacity,
            Snapshot.BuildingCount,
            Snapshot.BuildingCapacity);
        FrontlineHUD::DrawLabel(
            Canvas,
            CapacityPosition + FVector2D(8.0f * Scale, 7.0f * Scale),
            PowerLabel + TEXT("   ") + CapacityLabel,
            0.66f * Scale,
            Power && Power->IsPowerShortageActive() ? FrontlineHUD::GoldColor : FrontlineHUD::FriendlyColor);
    }

    const FVector2D MarketButtonSize(92.0f * Scale, 32.0f * Scale);
    const FVector2D MarketButtonPosition(ScreenWidth - MarketButtonSize.X - Margin, 92.0f * Scale);
    FrontlineHUD::DrawPanel(Canvas, MarketButtonPosition, MarketButtonSize, 1.0f * Scale);
    FrontlineHUD::DrawLabel(Canvas, MarketButtonPosition + FVector2D(19.0f * Scale, 8.0f * Scale), TEXT("MARKET"), 0.74f * Scale, FrontlineHUD::GoldColor);

    const FVector2D BuildButtonPosition(ScreenWidth - MarketButtonSize.X - Margin, 132.0f * Scale);
    FrontlineHUD::DrawPanel(Canvas, BuildButtonPosition, MarketButtonSize, 1.0f * Scale);
    FrontlineHUD::DrawLabel(Canvas, BuildButtonPosition + FVector2D(22.0f * Scale, 8.0f * Scale), TEXT("BUILD"), 0.74f * Scale, FrontlineHUD::GoldColor);

    if (FrontlineController && FrontlineController->IsProductionAvailableForSelection())
    {
        const FVector2D ProductionButtonSize(112.0f * Scale, 32.0f * Scale);
        const FVector2D ProductionButtonPosition(ScreenWidth - ProductionButtonSize.X - Margin, 172.0f * Scale);
        FrontlineHUD::DrawPanel(Canvas, ProductionButtonPosition, ProductionButtonSize, 1.0f * Scale);
        FrontlineHUD::DrawLabel(
            Canvas,
            ProductionButtonPosition + FVector2D(16.0f * Scale, 8.0f * Scale),
            TEXT("PRODUCE"),
            0.74f * Scale,
            FrontlineHUD::GoldColor);
    }

    const FVector2D GeneralButtonSize(112.0f * Scale, 32.0f * Scale);
    const FVector2D GeneralButtonPosition(ScreenWidth - GeneralButtonSize.X - Margin, 212.0f * Scale);
    FrontlineHUD::DrawPanel(Canvas, GeneralButtonPosition, GeneralButtonSize, 1.0f * Scale);
    FrontlineHUD::DrawLabel(
        Canvas,
        GeneralButtonPosition + FVector2D(20.0f * Scale, 8.0f * Scale),
        TEXT("GENERAL"),
        0.74f * Scale,
        FrontlineHUD::GoldColor);

    const FVector2D SaveButtonSize(72.0f * Scale, 26.0f * Scale);
    const FVector2D SaveButtonPosition(12.0f * Scale, 62.0f * Scale);
    FrontlineHUD::DrawPanel(Canvas, SaveButtonPosition, SaveButtonSize, 1.0f * Scale);
    FrontlineHUD::DrawLabel(Canvas, SaveButtonPosition + FVector2D(15.0f * Scale, 6.0f * Scale), TEXT("SAVE"), 0.66f * Scale);

    const FVector2D LoadButtonPosition(90.0f * Scale, 62.0f * Scale);
    FrontlineHUD::DrawPanel(Canvas, LoadButtonPosition, SaveButtonSize, 1.0f * Scale);
    FrontlineHUD::DrawLabel(Canvas, LoadButtonPosition + FVector2D(15.0f * Scale, 6.0f * Scale), TEXT("LOAD"), 0.66f * Scale);

    // Objective status occupies a small, separate chip.
    if (Objectives)
    {
        const FVector2D ObjectivePanelPosition(Margin, Margin);
        const FVector2D ObjectivePanelSize(190.0f * Scale, 78.0f * Scale);
        FrontlineHUD::DrawPanel(Canvas, ObjectivePanelPosition, ObjectivePanelSize, 1.0f * Scale);

        const FString RelayText = FString::Printf(
            TEXT("RELAYS  F %d  /  R %d"),
            Objectives->GetFriendlyRelayCount(),
            Objectives->GetRivalRelayCount());
        const int32 RemainingSeconds = FMath::Max(0, FMath::CeilToInt(Objectives->GetMissionTimeRemainingSeconds()));
        const FString TimeText = FString::Printf(
            TEXT("TIME  %02d:%02d"),
            RemainingSeconds / 60,
            RemainingSeconds % 60);
        const FString HoldLabel = Objectives->IsCentralRelayOperation()
            ? TEXT("CENTRAL RELAY")
            : TEXT("HOLD  2 / 3");

        FrontlineHUD::DrawLabel(Canvas, ObjectivePanelPosition + FVector2D(9.0f * Scale, 6.0f * Scale), RelayText, 0.72f * Scale);
        FrontlineHUD::DrawLabel(
            Canvas,
            ObjectivePanelPosition + FVector2D(9.0f * Scale, 27.0f * Scale),
            FString::Printf(TEXT("%s  %d%%"), *HoldLabel, FMath::RoundToInt(Objectives->GetFriendlyHoldProgress() * 100.0f)),
            0.67f * Scale,
            FrontlineHUD::GoldColor);
        FrontlineHUD::DrawLabel(
            Canvas,
            ObjectivePanelPosition + FVector2D(9.0f * Scale, 51.0f * Scale),
            TimeText,
            0.72f * Scale);

        const EFrontlineOperationResult Result = Objectives->GetOperationResult();
        if (Result != EFrontlineOperationResult::Ongoing)
        {
            const bool bFriendlyWon = Result == EFrontlineOperationResult::FriendlyVictory;
            const bool bDraw = Result == EFrontlineOperationResult::Draw;
            const FVector2D ResultSize(330.0f * Scale, 62.0f * Scale);
            const FVector2D ResultPosition((ScreenWidth - ResultSize.X) * 0.5f, 58.0f * Scale);
            FrontlineHUD::DrawPanel(Canvas, ResultPosition, ResultSize, 1.4f * Scale);
            const FString ResultTitle = bDraw
                ? TEXT("OPERATION DRAW")
                : (bFriendlyWon ? TEXT("OPERATION SECURED  /  VICTORY") : TEXT("OPERATION LOST  /  DEFEAT"));
            FrontlineHUD::DrawLabel(
                Canvas,
                ResultPosition + FVector2D(14.0f * Scale, 8.0f * Scale),
                ResultTitle,
                0.82f * Scale,
                bDraw ? FrontlineHUD::GoldColor : (bFriendlyWon ? FrontlineHUD::FriendlyColor : FrontlineHUD::RivalColor));
            FrontlineHUD::DrawLabel(
                Canvas,
                ResultPosition + FVector2D(14.0f * Scale, 35.0f * Scale),
                FString::Printf(TEXT("SCORE  F %.0f  /  R %.0f"),
                    Objectives->GetFriendlyTimeoutScore(),
                    Objectives->GetRivalTimeoutScore()),
                0.70f * Scale);
        }
    }

    // Compact General and power status chips.
    if (const UFrontlineGeneralSubsystem* General = GameInstance ? GameInstance->GetSubsystem<UFrontlineGeneralSubsystem>() : nullptr)
    {
        const FVector2D GeneralSize(145.0f * Scale, 34.0f * Scale);
        const FVector2D GeneralPosition(ScreenWidth - GeneralSize.X - Margin, Margin);
        FrontlineHUD::DrawPanel(Canvas, GeneralPosition, GeneralSize, 1.0f * Scale);
        FrontlineHUD::DrawLabel(
            Canvas,
            GeneralPosition + FVector2D(9.0f * Scale, 10.0f * Scale),
            FString::Printf(TEXT("GEN %d   CP %d/%d"), General->GetGeneralRank(), General->GetCommandPoints(), General->GetCommandPointCapacity()),
            0.72f * Scale,
            FrontlineHUD::GoldColor);
    }

    if (const UFrontlineEconomySimulationSubsystem* EconomySimulation = GetWorld()->GetSubsystem<UFrontlineEconomySimulationSubsystem>();
        EconomySimulation && EconomySimulation->IsPowerShortageActive())
    {
        const FVector2D WarningSize(115.0f * Scale, 30.0f * Scale);
        const FVector2D WarningPosition(ScreenWidth - WarningSize.X - Margin, 54.0f * Scale);
        FrontlineHUD::DrawPanel(Canvas, WarningPosition, WarningSize, 1.0f * Scale);
        FrontlineHUD::DrawLabel(Canvas, WarningPosition + FVector2D(9.0f * Scale, 8.0f * Scale), TEXT("POWER LOW"), 0.76f * Scale, FrontlineHUD::GoldColor);
    }

    // Context strip: selection count plus a short health/veterancy summary.
    if (FrontlineController)
    {
        const TArray<AFrontlineUnit*>& SelectedUnits = FrontlineController->GetSelectedUnits();
        const TArray<AFrontlineBuilding*>& SelectedBuildings = FrontlineController->GetSelectedBuildings();
        const int32 UnitCount = SelectedUnits.Num();
        const int32 BuildingCount = SelectedBuildings.Num();

        if (UnitCount > 0 || BuildingCount > 0)
        {
            const FVector2D SelectionSize(242.0f * Scale, 58.0f * Scale);
            const FVector2D SelectionPosition(Margin, ScreenHeight - SelectionSize.Y - Margin);
            FrontlineHUD::DrawPanel(Canvas, SelectionPosition, SelectionSize, 1.0f * Scale);

            if (UnitCount == 1 && IsValid(SelectedUnits[0]))
            {
                const AFrontlineUnit* Unit = SelectedUnits[0];
                FString RoleLabel = TEXT("UNIT");
                switch (Unit->GetUnitRole())
                {
                case EFrontlineUnitRole::Surveyor: RoleLabel = TEXT("SURVEYOR"); break;
                case EFrontlineUnitRole::Engineer: RoleLabel = TEXT("ENGINEER"); break;
                case EFrontlineUnitRole::Sentinel: RoleLabel = TEXT("SENTINEL"); break;
                case EFrontlineUnitRole::Bulwark: RoleLabel = TEXT("BULWARK"); break;
                case EFrontlineUnitRole::Aegis: RoleLabel = TEXT("AEGIS"); break;
                case EFrontlineUnitRole::Vanguard: RoleLabel = TEXT("VANGUARD"); break;
                case EFrontlineUnitRole::Skyguard: RoleLabel = TEXT("SKYGUARD"); break;
                case EFrontlineUnitRole::Wraith: RoleLabel = TEXT("WRAITH"); break;
                default: break;
                }

                const int32 IntegrityPercent = Unit->GetMaximumIntegrity() > 0.0f
                    ? FMath::RoundToInt(100.0f * Unit->GetCurrentIntegrity() / Unit->GetMaximumIntegrity())
                    : 0;
                FrontlineHUD::DrawLabel(Canvas, SelectionPosition + FVector2D(10.0f * Scale, 7.0f * Scale), RoleLabel, 0.82f * Scale, FrontlineHUD::FriendlyColor);
                FrontlineHUD::DrawLabel(
                    Canvas,
                    SelectionPosition + FVector2D(10.0f * Scale, 30.0f * Scale),
                    FString::Printf(TEXT("VET %d   XP %.0f   INT %d%%"), Unit->GetVeterancyRank(), Unit->GetExperience(), IntegrityPercent),
                    0.68f * Scale);
            }
            else if (UnitCount > 1)
            {
                float IntegrityTotal = 0.0f;
                int32 IntegrityCount = 0;
                for (const AFrontlineUnit* Unit : SelectedUnits)
                {
                    if (IsValid(Unit) && Unit->GetMaximumIntegrity() > 0.0f)
                    {
                        IntegrityTotal += Unit->GetCurrentIntegrity() / Unit->GetMaximumIntegrity();
                        ++IntegrityCount;
                    }
                }
                const int32 AverageIntegrity = IntegrityCount > 0
                    ? FMath::RoundToInt(100.0f * IntegrityTotal / static_cast<float>(IntegrityCount))
                    : 0;
                FrontlineHUD::DrawLabel(Canvas, SelectionPosition + FVector2D(10.0f * Scale, 7.0f * Scale),
                    FString::Printf(TEXT("UNITS  %d"), UnitCount), 0.82f * Scale, FrontlineHUD::FriendlyColor);
                FrontlineHUD::DrawLabel(Canvas, SelectionPosition + FVector2D(10.0f * Scale, 30.0f * Scale),
                    FString::Printf(TEXT("AVG INTEGRITY  %d%%"), AverageIntegrity), 0.72f * Scale);
            }
            else if (BuildingCount == 1 && IsValid(SelectedBuildings[0]))
            {
                const AFrontlineBuilding* Building = SelectedBuildings[0];
                const int32 IntegrityPercent = Building->GetMaximumIntegrity() > 0.0f
                    ? FMath::RoundToInt(100.0f * Building->GetCurrentIntegrity() / Building->GetMaximumIntegrity())
                    : 0;
                FrontlineHUD::DrawLabel(Canvas, SelectionPosition + FVector2D(10.0f * Scale, 7.0f * Scale),
                    TEXT("FACILITY"), 0.82f * Scale, FrontlineHUD::FriendlyColor);
                FrontlineHUD::DrawLabel(Canvas, SelectionPosition + FVector2D(10.0f * Scale, 30.0f * Scale),
                    FString::Printf(TEXT("BUILD %d%%   INT %d%%"),
                        FMath::RoundToInt(Building->GetConstructionProgress() * 100.0f), IntegrityPercent),
                    0.70f * Scale);
            }
            else
            {
                FrontlineHUD::DrawLabel(Canvas, SelectionPosition + FVector2D(10.0f * Scale, 7.0f * Scale),
                    FString::Printf(TEXT("FACILITIES  %d"), BuildingCount), 0.82f * Scale, FrontlineHUD::FriendlyColor);
                FrontlineHUD::DrawLabel(Canvas, SelectionPosition + FVector2D(10.0f * Scale, 30.0f * Scale),
                    TEXT("TAP GROUND: SET RALLY"), 0.68f * Scale);
            }
        }
    }

    if (FrontlineController && FrontlineController->IsBuildPlacementActive())
    {
        const FVector2D FeedbackSize(380.0f * Scale, 38.0f * Scale);
        const FVector2D FeedbackPosition((ScreenWidth - FeedbackSize.X) * 0.5f, ScreenHeight - 100.0f * Scale);
        FrontlineHUD::DrawPanel(Canvas, FeedbackPosition, FeedbackSize, 1.0f * Scale);
        FrontlineHUD::DrawLabel(
            Canvas,
            FeedbackPosition + FVector2D(10.0f * Scale, 10.0f * Scale),
            FrontlineController->GetBuildPlacementFeedback(),
            0.70f * Scale,
            FrontlineController->IsBuildPlacementValid() ? FrontlineHUD::FriendlyColor : FrontlineHUD::GoldColor);

        const FVector2D BuildButtonSize(96.0f * Scale, 34.0f * Scale);
        const float BuildButtonGap = 10.0f * Scale;
        const float BuildControlsWidth = BuildButtonSize.X * 2.0f + BuildButtonGap;
        const float BuildControlsStartX = (ScreenWidth - BuildControlsWidth) * 0.5f;
        const float BuildControlsY = ScreenHeight - 50.0f * Scale;
        const FVector2D RotateButtonPosition(BuildControlsStartX, BuildControlsY);
        const FVector2D CancelButtonPosition(BuildControlsStartX + BuildButtonSize.X + BuildButtonGap, BuildControlsY);

        FrontlineHUD::DrawPanel(Canvas, RotateButtonPosition, BuildButtonSize, 1.0f * Scale);
        FrontlineHUD::DrawLabel(Canvas, RotateButtonPosition + FVector2D(24.0f * Scale, 10.0f * Scale),
            TEXT("ROTATE"), 0.74f * Scale, FrontlineHUD::GoldColor);

        FrontlineHUD::DrawPanel(Canvas, CancelButtonPosition, BuildButtonSize, 1.0f * Scale);
        FrontlineHUD::DrawLabel(Canvas, CancelButtonPosition + FVector2D(25.0f * Scale, 10.0f * Scale),
            TEXT("CANCEL"), 0.74f * Scale, FrontlineHUD::GoldColor);
    }

    // Minimap blockout. Map coordinates will remain stable as original theatre
    // art and terrain replace the temporary primitives.
    const float MapHalfExtent = 28000.0f;
    const FVector2D MiniMapSize(154.0f * Scale, 154.0f * Scale);
    const FVector2D MiniMapPosition(ScreenWidth - MiniMapSize.X - Margin, ScreenHeight - MiniMapSize.Y - Margin);
    FrontlineHUD::DrawPanel(Canvas, MiniMapPosition, MiniMapSize, 1.0f * Scale);

    const UFrontlineFogSubsystem* Fog = GetWorld()->GetSubsystem<UFrontlineFogSubsystem>();


    const FVector2D InnerPosition = MiniMapPosition + FVector2D(5.0f * Scale, 5.0f * Scale);
    const FVector2D InnerSize = MiniMapSize - FVector2D(10.0f * Scale, 10.0f * Scale);

    for (TActorIterator<AFrontlineResourceDeposit> It(GetWorld()); It; ++It)
    {
        if (const AFrontlineResourceDeposit* Deposit = *It)
        {
            if (Fog && !Fog->IsWorldLocationDiscovered(Deposit->GetActorLocation()))
            {
                continue;
            }
            const FVector2D DotPosition = FrontlineHUD::ToMiniMap(Deposit->GetActorLocation(), InnerPosition, InnerSize, MapHalfExtent);
            FrontlineHUD::DrawDot(Canvas, DotPosition, 4.5f * Scale, FrontlineHUD::GoldColor);
        }
    }

    for (TActorIterator<AFrontlineBuilding> It(GetWorld()); It; ++It)
    {
        const AFrontlineBuilding* Building = *It;
        if (!IsValid(Building) || !Building->IsOperational())
        {
            continue;
        }
        if (Fog && !Building->IsFriendly() && !Fog->IsWorldLocationDiscovered(Building->GetActorLocation()))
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
        if (!IsValid(Relay) || (Fog && !Fog->IsWorldLocationDiscovered(Relay->GetActorLocation())))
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
        if (!IsValid(Unit) || !Unit->IsOperational())
        {
            continue;
        }
        if (Fog && !Unit->IsFriendly() && !Fog->IsWorldLocationVisible(Unit->GetActorLocation()))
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

    if (FrontlineController && !FrontlineController->GetOperationStatusMessage().IsEmpty())
    {
        const FVector2D StatusSize(280.0f * Scale, 34.0f * Scale);
        const FVector2D StatusPosition((ScreenWidth - StatusSize.X) * 0.5f, 94.0f * Scale);
        FrontlineHUD::DrawPanel(Canvas, StatusPosition, StatusSize, 1.0f * Scale);
        FrontlineHUD::DrawLabel(Canvas, StatusPosition + FVector2D(10.0f * Scale, 9.0f * Scale),
            FrontlineController->GetOperationStatusMessage(), 0.70f * Scale, FrontlineHUD::GoldColor);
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
