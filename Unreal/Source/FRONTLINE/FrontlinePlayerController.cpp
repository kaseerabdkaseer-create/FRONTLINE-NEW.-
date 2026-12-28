#include "FrontlinePlayerController.h"

#include "FrontlineMarketWidget.h"
#include "FrontlineBuildWidget.h"
#include "FrontlineProductionWidget.h"
#include "FrontlineGeneralWidget.h"
#include "FrontlineOperationSelectionWidget.h"
#include "FrontlineGameMode.h"
#include "FrontlineObjectiveSubsystem.h"
#include "FrontlineOperationWidget.h"
#include "FrontlineGameMode.h"
#include "FrontlineBuildSubsystem.h"
#include "FrontlineSaveSubsystem.h"
#include "FrontlineBuilding.h"
#include "FrontlineRTSCameraPawn.h"
#include "FrontlineUnit.h"

#include "Engine/World.h"
#include "EngineUtils.h"
#include "HAL/PlatformTime.h"
#include "InputCoreTypes.h"

AFrontlinePlayerController::AFrontlinePlayerController()
{
    bShowMouseCursor = true;
    bEnableClickEvents = true;
    bEnableMouseOverEvents = false;
    bEnableTouchEvents = true;
    bEnableTouchOverEvents = false;
    PrimaryActorTick.bCanEverTick = true;
}

void AFrontlinePlayerController::BeginPlay()
{
    Super::BeginPlay();
    CachedCameraPawn = Cast<AFrontlineRTSCameraPawn>(GetPawn());

    FInputModeGameAndUI InputMode;
    InputMode.SetHideCursorDuringCapture(false);
    SetInputMode(InputMode);

    if (const AFrontlineGameMode* GameMode =
        Cast<AFrontlineGameMode>(GetWorld() ? GetWorld()->GetAuthGameMode() : nullptr))
    {
        if (GameMode->RequiresOperationSelection())
        {
            ShowOperationSelection();
        }
    }
}

void AFrontlinePlayerController::ShowOperationSelection()
{
    if (IsValid(OperationWidget))
    {
        return;
    }

    OperationWidget = CreateWidget<UFrontlineOperationWidget>(
        this,
        UFrontlineOperationWidget::StaticClass());
    if (!OperationWidget)
    {
        return;
    }

    OperationWidget->AddToViewport(100);
    bShowMouseCursor = true;

    FInputModeUIOnly InputMode;
    InputMode.SetWidgetToFocus(OperationWidget->TakeWidget());
    SetInputMode(InputMode);
}

void AFrontlinePlayerController::ConfirmOperationSelection(
    const EFrontlineOperationId Operation)
{
    AFrontlineGameMode* GameMode =
        Cast<AFrontlineGameMode>(GetWorld() ? GetWorld()->GetAuthGameMode() : nullptr);
    if (!GameMode || !GameMode->StartOperation(Operation))
    {
        return;
    }

    if (IsValid(OperationWidget))
    {
        OperationWidget->RemoveFromParent();
        OperationWidget = nullptr;
    }

    AFrontlineGameMode* GameMode = GetWorld()
        ? Cast<AFrontlineGameMode>(GetWorld()->GetAuthGameMode())
        : nullptr;

    if (GameMode && !GameMode->HasStartedOperation())
    {
        OperationSelectionWidget = CreateWidget<UFrontlineOperationSelectionWidget>(
            this,
            UFrontlineOperationSelectionWidget::StaticClass());

        if (IsValid(OperationSelectionWidget))
        {
            OperationSelectionWidget->AddToViewport(100);
            FInputModeUIOnly InputMode;
            InputMode.SetWidgetToFocus(OperationSelectionWidget->TakeWidget());
            InputMode.SetLockMouseToViewportBehavior(EMouseLockMode::DoNotLock);
            SetInputMode(InputMode);
            bShowMouseCursor = true;
        }
        else
        {
            GameMode->StartSelectedOperation(
                EFrontlineOperationId::RelayBelt,
                EFrontlineDifficulty::Standard);
        }
    }
    else
    {
        FInputModeGameAndUI InputMode;
        InputMode.SetHideCursorDuringCapture(false);
        SetInputMode(InputMode);
    }
}

void AFrontlinePlayerController::LaunchSelectedOperation(
    const EFrontlineOperationId Operation,
    const EFrontlineDifficulty Difficulty)
{
    AFrontlineGameMode* GameMode = GetWorld()
        ? Cast<AFrontlineGameMode>(GetWorld()->GetAuthGameMode())
        : nullptr;

    if (!GameMode || !GameMode->StartSelectedOperation(Operation, Difficulty))
    {
        return;
    }

    if (IsValid(OperationSelectionWidget))
    {
        OperationSelectionWidget->RemoveFromParent();
        OperationSelectionWidget = nullptr;
    }

    SetInputMode(FInputModeGameOnly());
    bShowMouseCursor = false;
    CachedCameraPawn = Cast<AFrontlineRTSCameraPawn>(GetPawn());
    CenterCameraOnFriendlyHub();
}

void AFrontlinePlayerController::SetupInputComponent()
{
    Super::SetupInputComponent();

    if (!InputComponent)
    {
        return;
    }

    InputComponent->BindAction(TEXT("FR_Select"), IE_Pressed, this, &AFrontlinePlayerController::HandleSelectPressed);
    InputComponent->BindAction(TEXT("FR_Select"), IE_Released, this, &AFrontlinePlayerController::HandleSelectReleased);
    InputComponent->BindAction(TEXT("FR_Context"), IE_Pressed, this, &AFrontlinePlayerController::HandleContextPressed);
    InputComponent->BindAction(TEXT("FR_Context"), IE_Released, this, &AFrontlinePlayerController::HandleContextReleased);
    InputComponent->BindAction(TEXT("FR_Cancel"), IE_Pressed, this, &AFrontlinePlayerController::HandleCancelPressed);
    InputComponent->BindAction(TEXT("FR_CenterBase"), IE_Pressed, this, &AFrontlinePlayerController::HandleCenterBasePressed);
    InputComponent->BindKey(EKeys::M, IE_Pressed, this, &AFrontlinePlayerController::HandleMarketPressed);
    InputComponent->BindKey(EKeys::B, IE_Pressed, this, &AFrontlinePlayerController::HandleBuildMenuPressed);
    InputComponent->BindKey(EKeys::P, IE_Pressed, this, &AFrontlinePlayerController::HandleProductionPressed);
    InputComponent->BindKey(EKeys::J, IE_Pressed, this, &AFrontlinePlayerController::HandleGeneralPressed);
    InputComponent->BindKey(EKeys::R, IE_Pressed, this, &AFrontlinePlayerController::HandleRotateBuildingPressed);
    InputComponent->BindKey(EKeys::F5, IE_Pressed, this, &AFrontlinePlayerController::HandleQuickSavePressed);
    InputComponent->BindKey(EKeys::F9, IE_Pressed, this, &AFrontlinePlayerController::HandleQuickLoadPressed);
    InputComponent->BindAction(TEXT("FR_Stop"), IE_Pressed, this, &AFrontlinePlayerController::HandleStopPressed);
    InputComponent->BindAction(TEXT("FR_Hold"), IE_Pressed, this, &AFrontlinePlayerController::HandleHoldPressed);

    InputComponent->BindKey(EKeys::One, IE_Pressed, this, &AFrontlinePlayerController::HandleGroup1Pressed);
    InputComponent->BindKey(EKeys::Two, IE_Pressed, this, &AFrontlinePlayerController::HandleGroup2Pressed);
    InputComponent->BindKey(EKeys::Three, IE_Pressed, this, &AFrontlinePlayerController::HandleGroup3Pressed);
    InputComponent->BindKey(EKeys::Four, IE_Pressed, this, &AFrontlinePlayerController::HandleGroup4Pressed);
    InputComponent->BindKey(EKeys::F1, IE_Pressed, this, &AFrontlinePlayerController::HandleFormationLinePressed);
    InputComponent->BindKey(EKeys::F2, IE_Pressed, this, &AFrontlinePlayerController::HandleFormationColumnPressed);
    InputComponent->BindKey(EKeys::F3, IE_Pressed, this, &AFrontlinePlayerController::HandleFormationWedgePressed);

    InputComponent->BindAxis(TEXT("FR_CameraHorizontal"), this, &AFrontlinePlayerController::HandleCameraHorizontal);
    InputComponent->BindAxis(TEXT("FR_CameraVertical"), this, &AFrontlinePlayerController::HandleCameraVertical);
    InputComponent->BindAxis(TEXT("FR_CameraZoom"), this, &AFrontlinePlayerController::HandleCameraZoom);
}

void AFrontlinePlayerController::PlayerTick(const float DeltaSeconds)
{
    Super::PlayerTick(DeltaSeconds);

    if (!CachedCameraPawn)
    {
        CachedCameraPawn = Cast<AFrontlineRTSCameraPawn>(GetPawn());
    }

    if (CachedCameraPawn && InputComponent)
    {
        CachedCameraPawn->MoveByInput(
            FVector2D(CameraHorizontalInput, CameraVerticalInput),
            DeltaSeconds);
    }

    FVector2D CursorPosition;
    if (bMouseSelectHeld && GetMousePosition(CursorPosition.X, CursorPosition.Y))
    {
        MouseSelectCurrent = CursorPosition;
        bMouseSelectionDragging = FVector2D::Distance(MouseSelectStart, MouseSelectCurrent) >= SelectionDragThreshold;
    }

    if (bMouseContextHeld && GetMousePosition(CursorPosition.X, CursorPosition.Y))
    {
        const FVector2D Delta = CursorPosition - MouseContextLast;
        if (Delta.SizeSquared() > 0.25f)
        {
            if (FVector2D::Distance(MouseSelectStart, CursorPosition) >= SelectionDragThreshold)
            {
                bMouseContextDragged = true;
            }

            if (bMouseContextDragged && CachedCameraPawn)
            {
                CachedCameraPawn->PanByScreenDelta(Delta);
            }
            MouseContextLast = CursorPosition;
        }
    }
}

void AFrontlinePlayerController::HandleSelectPressed()
{
    if (!GetMousePosition(MouseSelectStart.X, MouseSelectStart.Y))
    {
        return;
    }

    MouseSelectCurrent = MouseSelectStart;
    bMouseSelectHeld = true;
    bMouseSelectionDragging = false;
}

void AFrontlinePlayerController::HandleSelectReleased()
{
    if (!bMouseSelectHeld)
    {
        return;
    }

    FVector2D ReleasePosition = MouseSelectCurrent;
    GetMousePosition(ReleasePosition.X, ReleasePosition.Y);

    const bool bWasDragging = FVector2D::Distance(MouseSelectStart, ReleasePosition) >= SelectionDragThreshold;
    bMouseSelectHeld = false;
    bMouseSelectionDragging = false;

    if (bBuildPlacementActive)
    {
        TryPlaceBuildingAtScreenPosition(ReleasePosition);
        return;
    }

    if (bWasDragging)
    {
        const bool bAdd = IsInputKeyDown(EKeys::LeftShift) || IsInputKeyDown(EKeys::RightShift);
        SelectUnitsInScreenRectangle(MouseSelectStart, ReleasePosition, bAdd);
        return;
    }

    if (TryQuickSaveAtScreenPosition(ReleasePosition) || TryQuickLoadAtScreenPosition(ReleasePosition))
    {
        return;
    }

    if (TryToggleMarketAtScreenPosition(ReleasePosition))
    {
        return;
    }
    if (TryToggleBuildMenuAtScreenPosition(ReleasePosition))
    {
        return;
    }
    if (TryToggleProductionAtScreenPosition(ReleasePosition))
    {
        return;
    }
    if (TryToggleGeneralAtScreenPosition(ReleasePosition))
    {
        return;
    }

    if (TryFocusMinimapAtScreenPosition(ReleasePosition))
    {
        return;
    }

    const bool bAdd = IsInputKeyDown(EKeys::LeftShift) || IsInputKeyDown(EKeys::RightShift);
    SelectAtScreenPosition(ReleasePosition, bAdd);
}

void AFrontlinePlayerController::HandleContextPressed()
{
    if (!GetMousePosition(MouseContextLast.X, MouseContextLast.Y))
    {
        return;
    }

    MouseSelectStart = MouseContextLast;
    bMouseContextHeld = true;
    bMouseContextDragged = false;
}

void AFrontlinePlayerController::HandleContextReleased()
{
    if (!bMouseContextHeld)
    {
        return;
    }

    FVector2D ReleasePosition = MouseContextLast;
    GetMousePosition(ReleasePosition.X, ReleasePosition.Y);

    const bool bWasDragged = bMouseContextDragged ||
        FVector2D::Distance(MouseSelectStart, ReleasePosition) >= SelectionDragThreshold;

    bMouseContextHeld = false;
    bMouseContextDragged = false;

    if (!bWasDragged)
    {
        HandleWorldCommandAtScreenPosition(ReleasePosition);
    }
}

void AFrontlinePlayerController::HandleCancelPressed()
{
    if (bBuildPlacementActive)
    {
        CancelBuildingPlacement();
        return;
    }

    if (IsValid(ProductionWidget) && ProductionWidget->IsInViewport())
    {
        ProductionWidget->RemoveFromParent();
        SetInputMode(FInputModeGameOnly());
        bShowMouseCursor = false;
        return;
    }

    if (IsValid(GeneralWidget) && GeneralWidget->IsInViewport())
    {
        GeneralWidget->RemoveFromParent();
        SetInputMode(FInputModeGameOnly());
        bShowMouseCursor = false;
        return;
    }

    if (IsValid(BuildWidget) && BuildWidget->IsInViewport())
    {
        BuildWidget->RemoveFromParent();
        SetInputMode(FInputModeGameOnly());
        bShowMouseCursor = false;
        return;
    }

    if (IsValid(MarketWidget) && MarketWidget->IsInViewport())
    {
        MarketWidget->RemoveFromParent();
        SetInputMode(FInputModeGameOnly());
        bShowMouseCursor = false;
        return;
    }

    if (bMouseSelectHeld || bMouseContextHeld || bTouchSelectionDragging)
    {
        bMouseSelectHeld = false;
        bMouseSelectionDragging = false;
        bMouseContextHeld = false;
        bMouseContextDragged = false;
        bTouchSelectionDragging = false;
        return;
    }

    ClearSelection();
}

void AFrontlinePlayerController::HandleCenterBasePressed()
{
    CenterCameraOnFriendlyHub();
}

void AFrontlinePlayerController::HandleQuickSavePressed()
{
    UGameInstance* GameInstance = GetWorld() ? GetWorld()->GetGameInstance() : nullptr;
    UFrontlineSaveSubsystem* SaveSystem = GameInstance ? GameInstance->GetSubsystem<UFrontlineSaveSubsystem>() : nullptr;

    FText Failure;
    const bool bSaved = SaveSystem && SaveSystem->SaveCurrentGame(Failure);
    OperationStatusMessage = bSaved ? TEXT("OPERATION SAVED") : Failure.ToString();
    if (!SaveSystem)
    {
        OperationStatusMessage = TEXT("SAVE SYSTEM UNAVAILABLE");
    }
    OperationStatusSeconds = 4.0f;
}

void AFrontlinePlayerController::HandleQuickLoadPressed()
{
    ClearSelection();

    UGameInstance* GameInstance = GetWorld() ? GetWorld()->GetGameInstance() : nullptr;
    UFrontlineSaveSubsystem* SaveSystem = GameInstance ? GameInstance->GetSubsystem<UFrontlineSaveSubsystem>() : nullptr;

    FText Failure;
    const bool bLoaded = SaveSystem && SaveSystem->LoadGame(Failure);
    OperationStatusMessage = bLoaded ? TEXT("OPERATION LOADED") : Failure.ToString();
    if (!SaveSystem)
    {
        OperationStatusMessage = TEXT("SAVE SYSTEM UNAVAILABLE");
    }
    OperationStatusSeconds = 4.0f;
}

bool AFrontlinePlayerController::TryQuickSaveAtScreenPosition(const FVector2D& ScreenPosition)
{
    int32 ViewportWidth = 0;
    int32 ViewportHeight = 0;
    GetViewportSize(ViewportWidth, ViewportHeight);
    if (ViewportWidth <= 0 || ViewportHeight <= 0)
    {
        return false;
    }

    const float Scale = FMath::Clamp(static_cast<float>(ViewportWidth) / 1280.0f, 0.62f, 1.12f);
    const FVector2D ButtonSize(72.0f * Scale, 26.0f * Scale);
    const FVector2D SavePosition(12.0f * Scale, 62.0f * Scale);
    const bool bInside =
        ScreenPosition.X >= SavePosition.X && ScreenPosition.X <= SavePosition.X + ButtonSize.X &&
        ScreenPosition.Y >= SavePosition.Y && ScreenPosition.Y <= SavePosition.Y + ButtonSize.Y;

    if (bInside)
    {
        HandleQuickSavePressed();
        return true;
    }
    return false;
}

bool AFrontlinePlayerController::TryQuickLoadAtScreenPosition(const FVector2D& ScreenPosition)
{
    int32 ViewportWidth = 0;
    int32 ViewportHeight = 0;
    GetViewportSize(ViewportWidth, ViewportHeight);
    if (ViewportWidth <= 0 || ViewportHeight <= 0)
    {
        return false;
    }

    const float Scale = FMath::Clamp(static_cast<float>(ViewportWidth) / 1280.0f, 0.62f, 1.12f);
    const FVector2D ButtonSize(72.0f * Scale, 26.0f * Scale);
    const FVector2D LoadPosition(90.0f * Scale, 62.0f * Scale);
    const bool bInside =
        ScreenPosition.X >= LoadPosition.X && ScreenPosition.X <= LoadPosition.X + ButtonSize.X &&
        ScreenPosition.Y >= LoadPosition.Y && ScreenPosition.Y <= LoadPosition.Y + ButtonSize.Y;

    if (bInside)
    {
        HandleQuickLoadPressed();
        return true;
    }
    return false;
}

bool AFrontlinePlayerController::CanOpenProductionForSelection() const
{
    if (SelectedBuildings.Num() != 1 || !IsValid(SelectedBuildings[0]))
    {
        return false;
    }

    const AFrontlineBuilding* Facility = SelectedBuildings[0];
    return Facility->IsFriendly() &&
        Facility->IsOperational() &&
        Facility->IsConstructionComplete() &&
        (Facility->GetBuildingType() == EFrontlineBuildingType::Workshop ||
         Facility->GetBuildingType() == EFrontlineBuildingType::Hangar);
}

void AFrontlinePlayerController::HandleGeneralPressed()
{
    if (IsValid(GeneralWidget) && GeneralWidget->IsInViewport())
    {
        GeneralWidget->RemoveFromParent();
        SetInputMode(FInputModeGameOnly());
        bShowMouseCursor = false;
        return;
    }

    if (bBuildPlacementActive)
    {
        CancelBuildingPlacement();
    }
    if (IsValid(MarketWidget) && MarketWidget->IsInViewport())
    {
        MarketWidget->RemoveFromParent();
    }
    if (IsValid(BuildWidget) && BuildWidget->IsInViewport())
    {
        BuildWidget->RemoveFromParent();
    }
    if (IsValid(ProductionWidget) && ProductionWidget->IsInViewport())
    {
        ProductionWidget->RemoveFromParent();
    }

    GeneralWidget = CreateWidget<UFrontlineGeneralWidget>(this, UFrontlineGeneralWidget::StaticClass());
    if (!IsValid(GeneralWidget))
    {
        return;
    }

    GeneralWidget->AddToViewport(21);
    SetInputMode(FInputModeGameAndUI());
    bShowMouseCursor = true;
}

bool AFrontlinePlayerController::TryToggleGeneralAtScreenPosition(const FVector2D& ScreenPosition)
{
    int32 ViewportWidth = 0;
    int32 ViewportHeight = 0;
    GetViewportSize(ViewportWidth, ViewportHeight);
    if (ViewportWidth <= 0 || ViewportHeight <= 0)
    {
        return false;
    }

    const float ScreenW = static_cast<float>(ViewportWidth);
    const float Scale = FMath::Clamp(ScreenW / 1280.0f, 0.62f, 1.12f);
    const float Margin = 12.0f * Scale;
    const FVector2D ButtonSize(112.0f * Scale, 32.0f * Scale);
    const FVector2D ButtonPosition(ScreenW - ButtonSize.X - Margin, 212.0f * Scale);

    const bool bInside =
        ScreenPosition.X >= ButtonPosition.X &&
        ScreenPosition.X <= ButtonPosition.X + ButtonSize.X &&
        ScreenPosition.Y >= ButtonPosition.Y &&
        ScreenPosition.Y <= ButtonPosition.Y + ButtonSize.Y;

    if (bInside)
    {
        HandleGeneralPressed();
        return true;
    }

    return false;
}

void AFrontlinePlayerController::HandleProductionPressed()
{
    if (bBuildPlacementActive)
    {
        CancelBuildingPlacement();
    }

    if (IsValid(ProductionWidget) && ProductionWidget->IsInViewport())
    {
        ProductionWidget->RemoveFromParent();
        SetInputMode(FInputModeGameOnly());
        bShowMouseCursor = false;
        return;
    }

    if (!CanOpenProductionForSelection())
    {
        return;
    }

    if (IsValid(MarketWidget) && MarketWidget->IsInViewport())
        MarketWidget->RemoveFromParent();
    if (IsValid(BuildWidget) && BuildWidget->IsInViewport())
        BuildWidget->RemoveFromParent();
    if (IsValid(GeneralWidget) && GeneralWidget->IsInViewport())
        GeneralWidget->RemoveFromParent();

    ProductionWidget = CreateWidget<UFrontlineProductionWidget>(this, UFrontlineProductionWidget::StaticClass());
    if (!IsValid(ProductionWidget))
    {
        return;
    }

    ProductionWidget->SetFacility(SelectedBuildings[0]);
    ProductionWidget->AddToViewport(20);
    SetInputMode(FInputModeGameAndUI());
    bShowMouseCursor = true;
}
bool AFrontlinePlayerController::TryToggleProductionAtScreenPosition(const FVector2D& ScreenPosition)
{
    if (!CanOpenProductionForSelection())
    {
        return false;
    }

    int32 ViewportWidth = 0;
    int32 ViewportHeight = 0;
    GetViewportSize(ViewportWidth, ViewportHeight);
    if (ViewportWidth <= 0 || ViewportHeight <= 0)
    {
        return false;
    }

    const float ScreenW = static_cast<float>(ViewportWidth);
    const float Scale = FMath::Clamp(ScreenW / 1280.0f, 0.62f, 1.12f);
    const float Margin = 12.0f * Scale;
    const FVector2D ButtonSize(112.0f * Scale, 32.0f * Scale);
    const FVector2D ButtonPosition(ScreenW - ButtonSize.X - Margin, 172.0f * Scale);

    const bool bInside =
        ScreenPosition.X >= ButtonPosition.X &&
        ScreenPosition.X <= ButtonPosition.X + ButtonSize.X &&
        ScreenPosition.Y >= ButtonPosition.Y &&
        ScreenPosition.Y <= ButtonPosition.Y + ButtonSize.Y;

    if (bInside)
    {
        HandleProductionPressed();
        return true;
    }

    return false;
}

void AFrontlinePlayerController::HandleMarketPressed()
{
    if (bBuildPlacementActive)
    {
        CancelBuildingPlacement();
    }

    if (IsValid(ProductionWidget) && ProductionWidget->IsInViewport())
        ProductionWidget->RemoveFromParent();
    if (IsValid(GeneralWidget) && GeneralWidget->IsInViewport())
        GeneralWidget->RemoveFromParent();
    if (IsValid(BuildWidget) && BuildWidget->IsInViewport())
        BuildWidget->RemoveFromParent();

    if (IsValid(MarketWidget) && MarketWidget->IsInViewport())
    {
        MarketWidget->RemoveFromParent();
        SetInputMode(FInputModeGameOnly());
        bShowMouseCursor = false;
        return;
    }

    MarketWidget = CreateWidget<UFrontlineMarketWidget>(this, UFrontlineMarketWidget::StaticClass());
    if (!IsValid(MarketWidget))
    {
        return;
    }

    MarketWidget->AddToViewport(20);
    SetInputMode(FInputModeGameAndUI());
    bShowMouseCursor = true;
}
void AFrontlinePlayerController::HandleBuildMenuPressed()
{
    if (bBuildPlacementActive)
    {
        CancelBuildingPlacement();
    }

    if (IsValid(ProductionWidget) && ProductionWidget->IsInViewport())
        ProductionWidget->RemoveFromParent();
    if (IsValid(GeneralWidget) && GeneralWidget->IsInViewport())
        GeneralWidget->RemoveFromParent();
    if (IsValid(MarketWidget) && MarketWidget->IsInViewport())
        MarketWidget->RemoveFromParent();

    if (IsValid(BuildWidget) && BuildWidget->IsInViewport())
    {
        BuildWidget->RemoveFromParent();
        SetInputMode(FInputModeGameOnly());
        bShowMouseCursor = false;
        return;
    }

    BuildWidget = CreateWidget<UFrontlineBuildWidget>(this, UFrontlineBuildWidget::StaticClass());
    if (!IsValid(BuildWidget))
    {
        return;
    }

    BuildWidget->AddToViewport(20);
    SetInputMode(FInputModeGameAndUI());
    bShowMouseCursor = true;
}
bool AFrontlinePlayerController::TryToggleBuildMenuAtScreenPosition(const FVector2D& ScreenPosition)
{
    int32 ViewportWidth = 0;
    int32 ViewportHeight = 0;
    GetViewportSize(ViewportWidth, ViewportHeight);
    if (ViewportWidth <= 0 || ViewportHeight <= 0)
    {
        return false;
    }

    const float ScreenW = static_cast<float>(ViewportWidth);
    const float Scale = FMath::Clamp(ScreenW / 1280.0f, 0.62f, 1.12f);
    const float Margin = 12.0f * Scale;
    const FVector2D ButtonSize(92.0f * Scale, 32.0f * Scale);
    const FVector2D ButtonPosition(ScreenW - ButtonSize.X - Margin, 132.0f * Scale);

    const bool bInside =
        ScreenPosition.X >= ButtonPosition.X &&
        ScreenPosition.X <= ButtonPosition.X + ButtonSize.X &&
        ScreenPosition.Y >= ButtonPosition.Y &&
        ScreenPosition.Y <= ButtonPosition.Y + ButtonSize.Y;

    if (bInside)
    {
        HandleBuildMenuPressed();
        return true;
    }

    return false;
}

void AFrontlinePlayerController::BeginBuildingPlacement(const EFrontlineBuildingType Type)
{
    CancelBuildingPlacement();

    if (IsValid(BuildWidget))
    {
        BuildWidget->RemoveFromParent();
    }

    UFrontlineBuildSubsystem* BuildSystem = GetWorld() ? GetWorld()->GetSubsystem<UFrontlineBuildSubsystem>() : nullptr;
    if (!BuildSystem)
    {
        BuildPlacementFeedback = TEXT("BUILD SYSTEM UNAVAILABLE");
        return;
    }

    FFrontlineBuildingPlan Plan;
    FText Failure;
    if (!BuildSystem->GetBuildingPlan(Type, Plan, Failure))
    {
        BuildPlacementFeedback = Failure.ToString();
        return;
    }

    const FVector SpawnLocation(0.0f, 0.0f, -55.0f + Plan.ModelHeight * 0.5f);
    FActorSpawnParameters SpawnParameters;
    SpawnParameters.SpawnCollisionHandlingOverride = ESpawnActorCollisionHandlingMethod::AlwaysSpawn;

    PlacementPreview = GetWorld()->SpawnActor<AFrontlineBuilding>(
        AFrontlineBuilding::StaticClass(),
        SpawnLocation,
        FRotator::ZeroRotator,
        SpawnParameters);

    if (!IsValid(PlacementPreview))
    {
        BuildPlacementFeedback = TEXT("PREVIEW COULD NOT BE CREATED");
        return;
    }

    ActiveBuildType = Type;
    ActiveBuildYaw = 0.0f;
    PlacementPreview->ConfigureBuilding(
        Type,
        true,
        Plan.Footprint,
        Plan.AlloyCost,
        Plan.EnergyCost,
        Plan.ConstructionSeconds);
    PlacementPreview->SetPlacementPreviewVisual(true, false);

    bBuildPlacementActive = true;
    bBuildPlacementValid = false;
    BuildPlacementFeedback = TEXT("DRAG TO POSITION  /  TAP GROUND TO PLACE");
    SetInputMode(FInputModeGameOnly());
    bShowMouseCursor = true;
}

void AFrontlinePlayerController::CancelBuildingPlacement()
{
    bBuildPlacementActive = false;
    bBuildPlacementValid = false;
    if (IsValid(PlacementPreview))
    {
        PlacementPreview->Destroy();
    }
    PlacementPreview = nullptr;
    BuildPlacementFeedback.Reset();

    const bool bMarketVisible = IsValid(MarketWidget) && MarketWidget->IsInViewport();
    const bool bBuildCatalogueVisible = IsValid(BuildWidget) && BuildWidget->IsInViewport();
    const bool bProductionVisible = IsValid(ProductionWidget) && ProductionWidget->IsInViewport();
    const bool bGeneralVisible = IsValid(GeneralWidget) && GeneralWidget->IsInViewport();
    if (!bMarketVisible && !bBuildCatalogueVisible && !bProductionVisible && !bGeneralVisible)
    {
        SetInputMode(FInputModeGameOnly());
        bShowMouseCursor = false;
    }
}

void AFrontlinePlayerController::HandleRotateBuildingPressed()
{
    if (!bBuildPlacementActive || !IsValid(PlacementPreview))
    {
        return;
    }

    ActiveBuildYaw = FMath::UnwindDegrees(ActiveBuildYaw + 90.0f);
    UpdateBuildPreviewAtScreenPosition(LastPointerScreenPosition);
}

void AFrontlinePlayerController::UpdateBuildPreviewAtScreenPosition(const FVector2D& ScreenPosition)
{
    if (!bBuildPlacementActive || !IsValid(PlacementPreview) || !GetWorld())
    {
        return;
    }

    UFrontlineBuildSubsystem* BuildSystem = GetWorld()->GetSubsystem<UFrontlineBuildSubsystem>();
    if (!BuildSystem)
    {
        bBuildPlacementValid = false;
        BuildPlacementFeedback = TEXT("BUILD SYSTEM UNAVAILABLE");
        return;
    }

    FHitResult Hit;
    FVector DesiredLocation = FVector::ZeroVector;
    if (GetHitResultAtScreenPosition(ScreenPosition, ECC_Visibility, true, Hit))
    {
        DesiredLocation = Hit.ImpactPoint;
    }
    else if (!ResolveGroundPoint(ScreenPosition, DesiredLocation))
    {
        bBuildPlacementValid = false;
        PlacementPreview->SetPlacementPreviewVisual(true, false);
        BuildPlacementFeedback = TEXT("CANNOT PLACE OUTSIDE THE MAP");
        return;
    }

    FFrontlineBuildingPlan Plan;
    FText Failure;
    if (!BuildSystem->GetBuildingPlan(ActiveBuildType, Plan, Failure))
    {
        bBuildPlacementValid = false;
        PlacementPreview->SetPlacementPreviewVisual(true, false);
        BuildPlacementFeedback = Failure.ToString();
        return;
    }

    const FVector Snapped = BuildSystem->SnapLocationToBuildGrid(DesiredLocation);
    const FVector PreviewLocation(Snapped.X, Snapped.Y, -55.0f + Plan.ModelHeight * 0.5f);
    PlacementPreview->SetActorLocationAndRotation(
        PreviewLocation,
        FRotator(0.0f, ActiveBuildYaw, 0.0f),
        false,
        nullptr,
        ETeleportType::TeleportPhysics);

    bBuildPlacementValid = BuildSystem->CanPlaceBuilding(
        ActiveBuildType,
        PreviewLocation,
        ActiveBuildYaw,
        PlacementPreview,
        Failure);

    PlacementPreview->SetPlacementPreviewVisual(true, bBuildPlacementValid);
    BuildPlacementFeedback = bBuildPlacementValid
        ? TEXT("VALID SITE  /  LMB PLACE")
        : Failure.ToString();
}

bool AFrontlinePlayerController::TryHandleBuildPlacementActionAtScreenPosition(const FVector2D& ScreenPosition)
{
    if (!bBuildPlacementActive)
    {
        return false;
    }

    int32 ViewportWidth = 0;
    int32 ViewportHeight = 0;
    GetViewportSize(ViewportWidth, ViewportHeight);
    if (ViewportWidth <= 0 || ViewportHeight <= 0)
    {
        return false;
    }

    const float ScreenW = static_cast<float>(ViewportWidth);
    const float ScreenH = static_cast<float>(ViewportHeight);
    const float Scale = FMath::Clamp(ScreenW / 1280.0f, 0.62f, 1.12f);
    const FVector2D ButtonSize(96.0f * Scale, 34.0f * Scale);
    const float Gap = 10.0f * Scale;
    const float TotalWidth = ButtonSize.X * 2.0f + Gap;
    const float StartX = (ScreenW - TotalWidth) * 0.5f;
    const float ButtonY = ScreenH - 50.0f * Scale;

    const FVector2D RotatePosition(StartX, ButtonY);
    const FVector2D CancelPosition(StartX + ButtonSize.X + Gap, ButtonY);

    const auto IsInside = [&ScreenPosition, &ButtonSize](const FVector2D& Position)
    {
        return ScreenPosition.X >= Position.X &&
            ScreenPosition.X <= Position.X + ButtonSize.X &&
            ScreenPosition.Y >= Position.Y &&
            ScreenPosition.Y <= Position.Y + ButtonSize.Y;
    };

    if (IsInside(RotatePosition))
    {
        HandleRotateBuildingPressed();
        return true;
    }

    if (IsInside(CancelPosition))
    {
        CancelBuildingPlacement();
        return true;
    }

    return false;
}

bool AFrontlinePlayerController::TryPlaceBuildingAtScreenPosition(const FVector2D& ScreenPosition)
{
    if (!bBuildPlacementActive)
    {
        return false;
    }

    if (TryHandleBuildPlacementActionAtScreenPosition(ScreenPosition))
    {
        return true;
    }

    UpdateBuildPreviewAtScreenPosition(ScreenPosition);
    if (!bBuildPlacementValid || !IsValid(PlacementPreview))
    {
        return true;
    }

    UFrontlineBuildSubsystem* BuildSystem = GetWorld() ? GetWorld()->GetSubsystem<UFrontlineBuildSubsystem>() : nullptr;
    if (!BuildSystem)
    {
        BuildPlacementFeedback = TEXT("BUILD SYSTEM UNAVAILABLE");
        return true;
    }

    FText Failure;
    AFrontlineBuilding* Placed = BuildSystem->TryPlaceBuilding(
        ActiveBuildType,
        PlacementPreview->GetActorLocation(),
        ActiveBuildYaw,
        Failure);

    if (!IsValid(Placed))
    {
        BuildPlacementFeedback = Failure.ToString();
        return true;
    }

    BuildPlacementFeedback = TEXT("FACILITY DEPLOYED");
    UpdateBuildPreviewAtScreenPosition(ScreenPosition);
    return true;
}

bool AFrontlinePlayerController::TryToggleMarketAtScreenPosition(const FVector2D& ScreenPosition)
{
    int32 ViewportWidth = 0;
    int32 ViewportHeight = 0;
    GetViewportSize(ViewportWidth, ViewportHeight);
    if (ViewportWidth <= 0 || ViewportHeight <= 0)
    {
        return false;
    }

    const float ScreenW = static_cast<float>(ViewportWidth);
    const float ScreenH = static_cast<float>(ViewportHeight);
    const float Scale = FMath::Clamp(ScreenW / 1280.0f, 0.62f, 1.12f);
    const float Margin = 12.0f * Scale;
    const FVector2D ButtonSize(92.0f * Scale, 32.0f * Scale);
    const FVector2D ButtonPosition(ScreenW - ButtonSize.X - Margin, 92.0f * Scale);

    const bool bInside =
        ScreenPosition.X >= ButtonPosition.X &&
        ScreenPosition.X <= ButtonPosition.X + ButtonSize.X &&
        ScreenPosition.Y >= ButtonPosition.Y &&
        ScreenPosition.Y <= ButtonPosition.Y + ButtonSize.Y;

    if (bInside)
    {
        HandleMarketPressed();
        return true;
    }

    return false;
}

void AFrontlinePlayerController::HandleStopPressed()
{
    for (AFrontlineUnit* Unit : SelectedUnits)
    {
        if (IsValid(Unit))
        {
            Unit->StopMovement();
        }
    }
}

void AFrontlinePlayerController::HandleHoldPressed()
{
    for (AFrontlineUnit* Unit : SelectedUnits)
    {
        if (IsValid(Unit))
        {
            Unit->HoldPosition();
        }
    }
}

void AFrontlinePlayerController::HandleGroup1Pressed() { StoreOrRecallControlGroup(0); }
void AFrontlinePlayerController::HandleGroup2Pressed() { StoreOrRecallControlGroup(1); }
void AFrontlinePlayerController::HandleGroup3Pressed() { StoreOrRecallControlGroup(2); }
void AFrontlinePlayerController::HandleGroup4Pressed() { StoreOrRecallControlGroup(3); }

void AFrontlinePlayerController::StoreOrRecallControlGroup(const int32 GroupIndex)
{
    if (GroupIndex < 0 || GroupIndex >= 4)
    {
        return;
    }

    TArray<TWeakObjectPtr<AFrontlineUnit>>& Group = ControlGroups[GroupIndex];
    const bool bStore = IsInputKeyDown(EKeys::LeftControl) || IsInputKeyDown(EKeys::RightControl);

    if (bStore)
    {
        Group.Reset();
        for (AFrontlineUnit* Unit : SelectedUnits)
        {
            if (IsValid(Unit))
            {
                Group.Add(Unit);
            }
        }
        return;
    }

    ClearSelection();
    for (const TWeakObjectPtr<AFrontlineUnit>& WeakUnit : Group)
    {
        if (AFrontlineUnit* Unit = WeakUnit.Get(); IsValid(Unit))
        {
            AddUnitToSelection(Unit);
        }
    }
}

void AFrontlinePlayerController::HandleFormationLinePressed()
{
    CurrentFormation = EFrontlineFormation::Line;
}

void AFrontlinePlayerController::HandleFormationColumnPressed()
{
    CurrentFormation = EFrontlineFormation::Column;
}

void AFrontlinePlayerController::HandleFormationWedgePressed()
{
    CurrentFormation = EFrontlineFormation::Wedge;
}

void AFrontlinePlayerController::HandleCameraHorizontal(const float Value)
{
    CameraHorizontalInput = Value;
}

void AFrontlinePlayerController::HandleCameraVertical(const float Value)
{
    CameraVerticalInput = Value;
}

void AFrontlinePlayerController::HandleCameraZoom(const float Value)
{
    if (CachedCameraPawn && !FMath::IsNearlyZero(Value))
    {
        CachedCameraPawn->ZoomBy(Value);
    }
}

bool AFrontlinePlayerController::TryFocusMinimapAtScreenPosition(const FVector2D& ScreenPosition)
{
    if (!CachedCameraPawn)
    {
        CachedCameraPawn = Cast<AFrontlineRTSCameraPawn>(GetPawn());
    }

    if (!CachedCameraPawn)
    {
        return false;
    }

    int32 ViewportWidth = 0;
    int32 ViewportHeight = 0;
    GetViewportSize(ViewportWidth, ViewportHeight);
    if (ViewportWidth <= 0 || ViewportHeight <= 0)
    {
        return false;
    }

    const float ScreenW = static_cast<float>(ViewportWidth);
    const float ScreenH = static_cast<float>(ViewportHeight);
    const float Scale = FMath::Clamp(ScreenW / 1280.0f, 0.62f, 1.12f);
    const float Margin = 12.0f * Scale;
    const FVector2D MapSize(154.0f * Scale, 154.0f * Scale);
    const FVector2D MapPosition(ScreenW - MapSize.X - Margin, ScreenH - MapSize.Y - Margin);

    const FVector2D InnerPosition = MapPosition + FVector2D(5.0f * Scale, 5.0f * Scale);
    const FVector2D InnerSize = MapSize - FVector2D(10.0f * Scale, 10.0f * Scale);

    const bool bInside =
        ScreenPosition.X >= InnerPosition.X &&
        ScreenPosition.X <= InnerPosition.X + InnerSize.X &&
        ScreenPosition.Y >= InnerPosition.Y &&
        ScreenPosition.Y <= InnerPosition.Y + InnerSize.Y;

    if (!bInside)
    {
        return false;
    }

    const float NormalizedX = (ScreenPosition.X - InnerPosition.X) / InnerSize.X;
    const float NormalizedY = (ScreenPosition.Y - InnerPosition.Y) / InnerSize.Y;

    constexpr float MapHalfExtent = 28000.0f;
    const FVector FocusLocation(
        (NormalizedX * 2.0f - 1.0f) * MapHalfExtent,
        ((1.0f - NormalizedY) * 2.0f - 1.0f) * MapHalfExtent,
        0.0f);

    CachedCameraPawn->CenterOnWorldLocation(FocusLocation);
    return true;
}

void AFrontlinePlayerController::SelectAtScreenPosition(const FVector2D& ScreenPosition, const bool bAddToSelection)
{
    FHitResult Hit;
    if (GetHitResultAtScreenPosition(ScreenPosition, ECC_Visibility, true, Hit))
    {
        if (AFrontlineBuilding* Building = Cast<AFrontlineBuilding>(Hit.GetActor()))
        {
            if (Building->IsFriendly() && Building->IsOperational())
            {
                if (!bAddToSelection)
                {
                    ClearSelection();
                }
                if (!SelectedBuildings.Contains(Building))
                {
                    SelectedBuildings.Add(Building);
                    Building->SetSelected(true);
                }
                return;
            }
        }

        if (AFrontlineUnit* Unit = Cast<AFrontlineUnit>(Hit.GetActor()))
        {
            if (Unit->IsFriendly() && Unit->IsOperational())
            {
                const double Now = FPlatformTime::Seconds();
                const bool bDoubleClickSameClass = LastUnitClickClass == Unit->GetClass() &&
                    (Now - LastUnitClickTime) <= 0.34;

                if (bDoubleClickSameClass)
                {
                    SelectVisibleUnitsOfRole(Unit->GetUnitRole(), Unit->GetClass());
                }
                else
                {
                    SelectSingleUnit(Unit, bAddToSelection);
                }

                LastUnitClickTime = Now;
                LastUnitClickClass = Unit->GetClass();
                return;
            }
        }
    }

    if (!bAddToSelection)
    {
        ClearSelection();
    }
}

void AFrontlinePlayerController::SelectUnitsInScreenRectangle(
    const FVector2D& Start,
    const FVector2D& End,
    const bool bAddToSelection)
{
    if (!bAddToSelection)
    {
        ClearSelection();
    }

    const float MinX = FMath::Min(Start.X, End.X);
    const float MaxX = FMath::Max(Start.X, End.X);
    const float MinY = FMath::Min(Start.Y, End.Y);
    const float MaxY = FMath::Max(Start.Y, End.Y);

    for (TActorIterator<AFrontlineUnit> It(GetWorld()); It; ++It)
    {
        AFrontlineUnit* Unit = *It;
        if (!IsValid(Unit) || !Unit->IsFriendly() || !Unit->IsOperational())
        {
            continue;
        }

        FVector2D UnitScreenPosition;
        if (ProjectWorldLocationToScreen(Unit->GetActorLocation(), UnitScreenPosition, true) &&
            UnitScreenPosition.X >= MinX && UnitScreenPosition.X <= MaxX &&
            UnitScreenPosition.Y >= MinY && UnitScreenPosition.Y <= MaxY)
        {
            AddUnitToSelection(Unit);
        }
    }
}

void AFrontlinePlayerController::HandleWorldCommandAtScreenPosition(const FVector2D& ScreenPosition)
{
    FHitResult Hit;
    const bool bHitWorld = GetHitResultAtScreenPosition(ScreenPosition, ECC_Visibility, true, Hit);

    if (bHitWorld)
    {
        if (AFrontlineUnit* TargetUnit = Cast<AFrontlineUnit>(Hit.GetActor()))
        {
            if (!TargetUnit->IsOperational())
            {
                return;
            }

            for (AFrontlineUnit* Unit : SelectedUnits)
            {
                if (!IsValid(Unit) || !Unit->IsOperational())
                {
                    continue;
                }

                if (TargetUnit->IsFriendly())
                {
                    Unit->IssueRepairOrder(TargetUnit);
                }
                else
                {
                    Unit->IssueAttackOrder(TargetUnit);
                }
            }
            return;
        }

        if (AFrontlineBuilding* TargetBuilding = Cast<AFrontlineBuilding>(Hit.GetActor()))
        {
            if (!TargetBuilding->IsOperational())
            {
                return;
            }

            for (AFrontlineUnit* Unit : SelectedUnits)
            {
                if (!IsValid(Unit) || !Unit->IsOperational())
                {
                    continue;
                }

                if (TargetBuilding->IsFriendly())
                {
                    Unit->IssueRepairOrder(TargetBuilding);
                }
                else
                {
                    Unit->IssueAttackOrder(TargetBuilding);
                }
            }
            return;
        }
    }

    FVector Destination = FVector::ZeroVector;
    if (bHitWorld)
    {
        Destination = Hit.ImpactPoint;
    }
    else if (!ResolveGroundPoint(ScreenPosition, Destination))
    {
        return;
    }

    // Right-clicking open ground while facilities are selected sets their
    // rally point instead of trying to move the structures.
    if (!SelectedBuildings.IsEmpty())
    {
        for (AFrontlineBuilding* Building : SelectedBuildings)
        {
            if (IsValid(Building) && Building->IsOperational())
            {
                Building->SetRallyPoint(Destination);
            }
        }
    }

    const int32 UnitCount = SelectedUnits.Num();
    for (int32 Index = 0; Index < UnitCount; ++Index)
    {
        AFrontlineUnit* Unit = SelectedUnits[Index];
        if (!IsValid(Unit) || !Unit->IsOperational())
        {
            continue;
        }

        FVector FormationOffset = FVector::ZeroVector;
        const float CenteredIndex = static_cast<float>(Index) - (static_cast<float>(UnitCount - 1) * 0.5f);

        switch (CurrentFormation)
        {
        case EFrontlineFormation::Column:
            FormationOffset = FVector(-static_cast<float>(Index) * 240.0f, 0.0f, 0.0f);
            break;

        case EFrontlineFormation::Wedge:
            if (Index > 0)
            {
                const int32 Row = (Index + 1) / 2;
                const float Side = (Index % 2 == 1) ? -1.0f : 1.0f;
                FormationOffset = FVector(-static_cast<float>(Row) * 210.0f, Side * static_cast<float>(Row) * 210.0f, 0.0f);
            }
            break;

        case EFrontlineFormation::Line:
        default:
            FormationOffset = FVector(0.0f, CenteredIndex * 240.0f, 0.0f);
            break;
        }

        Unit->IssueMoveOrder(Destination + FormationOffset);
    }
}

bool AFrontlinePlayerController::ResolveGroundPoint(
    const FVector2D& ScreenPosition,
    FVector& OutWorldPoint) const
{
    FVector WorldOrigin;
    FVector WorldDirection;
    if (!DeprojectScreenPositionToWorld(ScreenPosition.X, ScreenPosition.Y, WorldOrigin, WorldDirection))
    {
        return false;
    }

    if (FMath::IsNearlyZero(WorldDirection.Z))
    {
        return false;
    }

    const float Distance = -WorldOrigin.Z / WorldDirection.Z;
    if (Distance < 0.0f)
    {
        return false;
    }

    OutWorldPoint = WorldOrigin + WorldDirection * Distance;
    OutWorldPoint.Z = 0.0f;
    return true;
}

void AFrontlinePlayerController::ClearSelection()
{
    for (AFrontlineUnit* Unit : SelectedUnits)
    {
        if (IsValid(Unit))
        {
            Unit->SetSelected(false);
        }
    }
    for (AFrontlineBuilding* Building : SelectedBuildings)
    {
        if (IsValid(Building))
        {
            Building->SetSelected(false);
        }
    }
    SelectedUnits.Reset();
    SelectedBuildings.Reset();
}

void AFrontlinePlayerController::AddUnitToSelection(AFrontlineUnit* Unit)
{
    if (!IsValid(Unit) || !Unit->IsFriendly() || !Unit->IsOperational() || SelectedUnits.Contains(Unit))
    {
        return;
    }

    SelectedUnits.Add(Unit);
    Unit->SetSelected(true);
}

void AFrontlinePlayerController::SelectSingleUnit(AFrontlineUnit* Unit, const bool bAddToSelection)
{
    if (!bAddToSelection)
    {
        ClearSelection();
    }
    AddUnitToSelection(Unit);
}

void AFrontlinePlayerController::SelectVisibleUnitsOfRole(
    const EFrontlineUnitRole Role,
    const TSubclassOf<AFrontlineUnit>& UnitClass)
{
    ClearSelection();

    int32 ViewportWidth = 0;
    int32 ViewportHeight = 0;
    GetViewportSize(ViewportWidth, ViewportHeight);

    for (TActorIterator<AFrontlineUnit> It(GetWorld()); It; ++It)
    {
        AFrontlineUnit* Unit = *It;
        if (!IsValid(Unit) || !Unit->IsFriendly() || !Unit->IsOperational() || Unit->GetUnitRole() != Role || Unit->GetClass() != UnitClass)
        {
            continue;
        }

        FVector2D ScreenPosition;
        if (ProjectWorldLocationToScreen(Unit->GetActorLocation(), ScreenPosition, true) &&
            ScreenPosition.X >= 0.0f && ScreenPosition.X <= ViewportWidth &&
            ScreenPosition.Y >= 0.0f && ScreenPosition.Y <= ViewportHeight)
        {
            AddUnitToSelection(Unit);
        }
    }
}

void AFrontlinePlayerController::CenterCameraOnFriendlyHub()
{
    if (!CachedCameraPawn)
    {
        CachedCameraPawn = Cast<AFrontlineRTSCameraPawn>(GetPawn());
    }

    if (!CachedCameraPawn || !GetWorld())
    {
        return;
    }

    for (TActorIterator<AFrontlineBuilding> It(GetWorld()); It; ++It)
    {
        AFrontlineBuilding* Building = *It;
        if (IsValid(Building) &&
            Building->IsFriendly() &&
            Building->GetBuildingType() == EFrontlineBuildingType::CommandHub)
        {
            CachedCameraPawn->CenterOnWorldLocation(Building->GetActorLocation());
            return;
        }
    }

    // Keep a useful fallback while the development map is missing its hub.
    FVector Average = FVector::ZeroVector;
    int32 Count = 0;
    for (TActorIterator<AFrontlineUnit> It(GetWorld()); It; ++It)
    {
        AFrontlineUnit* Unit = *It;
        if (IsValid(Unit) && Unit->IsFriendly())
        {
            Average += Unit->GetActorLocation();
            ++Count;
        }
    }

    if (Count > 0)
    {
        CachedCameraPawn->CenterOnWorldLocation(Average / static_cast<float>(Count));
    }
}

AFrontlineTouchContact* AFrontlinePlayerController::FindTouchContact(const FTouchId& TouchId)
{
    for (FFrontlineTouchContact& Contact : ActiveTouches)
    {
        if (Contact.Id == TouchId)
        {
            return &Contact;
        }
    }
    return nullptr;
}

void AFrontlinePlayerController::HandleTouchTap(const FVector2D& ScreenPosition)
{
    if (bBuildPlacementActive)
    {
        TryPlaceBuildingAtScreenPosition(ScreenPosition);
        return;
    }

    if (TryQuickSaveAtScreenPosition(ScreenPosition) || TryQuickLoadAtScreenPosition(ScreenPosition))
    {
        return;
    }

    if (TryToggleMarketAtScreenPosition(ScreenPosition))
    {
        return;
    }
    if (TryToggleBuildMenuAtScreenPosition(ScreenPosition))
    {
        return;
    }
    if (TryToggleProductionAtScreenPosition(ScreenPosition))
    {
        return;
    }
    if (TryToggleGeneralAtScreenPosition(ScreenPosition))
    {
        return;
    }

    if (TryFocusMinimapAtScreenPosition(ScreenPosition))
    {
        return;
    }

    FHitResult Hit;
    if (GetHitResultAtScreenPosition(ScreenPosition, ECC_Visibility, true, Hit))
    {
        if (AFrontlineBuilding* Building = Cast<AFrontlineBuilding>(Hit.GetActor()); Building && Building->IsFriendly())
        {
            SelectAtScreenPosition(ScreenPosition, false);
            return;
        }

        if (AFrontlineUnit* Unit = Cast<AFrontlineUnit>(Hit.GetActor()); Unit && Unit->IsFriendly() && Unit->IsOperational())
        {
            SelectAtScreenPosition(ScreenPosition, false);
            return;
        }

        if (!SelectedUnits.IsEmpty())
        {
            HandleWorldCommandAtScreenPosition(ScreenPosition);
            return;
        }
    }
    else if (!SelectedUnits.IsEmpty())
    {
        HandleWorldCommandAtScreenPosition(ScreenPosition);
        return;
    }

    SelectAtScreenPosition(ScreenPosition, false);
}

void AFrontlinePlayerController::HandleTouchEnd(FFrontlineTouchContact& Contact)
{
    if (Contact.bIsMarquee)
    {
        SelectUnitsInScreenRectangle(Contact.StartLocation, Contact.CurrentLocation, false);
        return;
    }

    if (!Contact.bHasMoved)
    {
        HandleTouchTap(Contact.CurrentLocation);
    }
}

bool AFrontlinePlayerController::InputTouch(
    const FTouchId TouchId,
    const ETouchType::Type Type,
    const FVector2D& TouchLocation,
    const float Force,
    const uint64 Timestamp)
{
    LastPointerScreenPosition = TouchLocation;

    if (Type == ETouchType::Began)
    {
        FFrontlineTouchContact NewContact;
        NewContact.Id = TouchId;
        NewContact.StartLocation = TouchLocation;
        NewContact.CurrentLocation = TouchLocation;
        NewContact.StartedAtSeconds = FPlatformTime::Seconds();
        ActiveTouches.Add(NewContact);

        if (ActiveTouches.Num() >= 2)
        {
            bPinchGestureActive = true;
            bTouchSelectionDragging = false;
        }
        return true;
    }

    FFrontlineTouchContact* Contact = FindTouchContact(TouchId);
    if (!Contact)
    {
        return false;
    }

    if (Type == ETouchType::Moved)
    {
        if (bBuildPlacementActive)
        {
            Contact->CurrentLocation = TouchLocation;
            Contact->bHasMoved = true;
            UpdateBuildPreviewAtScreenPosition(TouchLocation);
            return true;
        }

        if (ActiveTouches.Num() >= 2)
        {
            FVector2D OldCenter = FVector2D::ZeroVector;
            FVector2D NewCenter = FVector2D::ZeroVector;
            int32 Count = 0;

            for (FFrontlineTouchContact& Other : ActiveTouches)
            {
                const FVector2D OldPosition = Other.CurrentLocation;
                const FVector2D NewPosition = (&Other == Contact) ? TouchLocation : Other.CurrentLocation;
                OldCenter += OldPosition;
                NewCenter += NewPosition;
                ++Count;
            }

            if (Count >= 2)
            {
                OldCenter /= static_cast<float>(Count);
                NewCenter /= static_cast<float>(Count);

                const FVector2D OldA = ActiveTouches[0].CurrentLocation;
                const FVector2D OldB = ActiveTouches[1].CurrentLocation;
                const FVector2D NewA = (ActiveTouches[0].Id == TouchId) ? TouchLocation : ActiveTouches[0].CurrentLocation;
                const FVector2D NewB = (ActiveTouches[1].Id == TouchId) ? TouchLocation : ActiveTouches[1].CurrentLocation;

                const float OldDistance = FVector2D::Distance(OldA, OldB);
                const float NewDistance = FVector2D::Distance(NewA, NewB);

                if (CachedCameraPawn)
                {
                    CachedCameraPawn->PanByScreenDelta(NewCenter - OldCenter);
                    CachedCameraPawn->ZoomBy((NewDistance - OldDistance) * 0.035f);
                }
            }

            Contact->CurrentLocation = TouchLocation;
            Contact->bHasMoved = true;
            bPinchGestureActive = true;
            return true;
        }

        const FVector2D Delta = TouchLocation - Contact->CurrentLocation;
        Contact->CurrentLocation = TouchLocation;

        const float TotalMovement = FVector2D::Distance(Contact->StartLocation, TouchLocation);
        const double HeldFor = FPlatformTime::Seconds() - Contact->StartedAtSeconds;

        if (TotalMovement >= TouchDragThreshold)
        {
            Contact->bHasMoved = true;

            if (HeldFor >= LongPressSeconds)
            {
                Contact->bIsMarquee = true;
                bTouchSelectionDragging = true;
                TouchSelectionStart = Contact->StartLocation;
                TouchSelectionCurrent = TouchLocation;
            }
            else if (CachedCameraPawn)
            {
                CachedCameraPawn->PanByScreenDelta(Delta);
            }
        }

        if (Contact->bIsMarquee)
        {
            TouchSelectionCurrent = TouchLocation;
        }
        return true;
    }

    if (Type == ETouchType::Ended || Type == ETouchType::Canceled)
    {
        const bool bWasPinching = bPinchGestureActive || ActiveTouches.Num() >= 2;
        if (bBuildPlacementActive && ActiveTouches.Num() == 1 && Type == ETouchType::Ended)
        {
            TryPlaceBuildingAtScreenPosition(TouchLocation);
        }
        else if (!bBuildPlacementActive && !bWasPinching && Type == ETouchType::Ended)
        {
            HandleTouchEnd(*Contact);
        }

        ActiveTouches.RemoveAll([&](const FFrontlineTouchContact& Item)
        {
            return Item.Id == TouchId;
        });

        if (ActiveTouches.Num() < 2)
        {
            bPinchGestureActive = false;
        }
        if (ActiveTouches.IsEmpty())
        {
            bTouchSelectionDragging = false;
        }
        return true;
    }

    return true;
}

bool AFrontlinePlayerController::IsSelectionBoxActive() const
{
    return bMouseSelectionDragging || bTouchSelectionDragging;
}

FVector2D AFrontlinePlayerController::GetSelectionBoxStart() const
{
    return bTouchSelectionDragging ? TouchSelectionStart : MouseSelectStart;
}

FVector2D AFrontlinePlayerController::GetSelectionBoxEnd() const
{
    return bTouchSelectionDragging ? TouchSelectionCurrent : MouseSelectCurrent;
}
