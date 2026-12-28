#pragma once

#include "CoreMinimal.h"
#include "GameFramework/PlayerController.h"
#include "InputCoreTypes.h"
#include "FrontlinePlayerController.generated.h"

class AFrontlineBuilding;
class AFrontlineRTSCameraPawn;
class AFrontlineUnit;
class UFrontlineMarketWidget;
class UFrontlineBuildWidget;
class UFrontlineProductionWidget;
class UFrontlineGeneralWidget;
class UFrontlineOperationWidget;
enum class EFrontlineOperationId : uint8;
enum class EFrontlineBuildingType : uint8;
enum class EFrontlineUnitRole : uint8;

enum class EFrontlineFormation : uint8
{
    Line,
    Column,
    Wedge
};

struct FFrontlineTouchContact
{
    FTouchId Id;
    FVector2D StartLocation = FVector2D::ZeroVector;
    FVector2D CurrentLocation = FVector2D::ZeroVector;
    double StartedAtSeconds = 0.0;
    bool bHasMoved = false;
    bool bIsMarquee = false;
};

UCLASS()
class FRONTLINE_API AFrontlinePlayerController : public APlayerController
{
    GENERATED_BODY()

public:
    AFrontlinePlayerController();

    virtual void PlayerTick(float DeltaSeconds) override;
    virtual void SetupInputComponent() override;
    virtual bool InputTouch(
        const FTouchId TouchId,
        const ETouchType::Type Type,
        const FVector2D& TouchLocation,
        const float Force,
        const uint64 Timestamp) override;

    bool IsSelectionBoxActive() const;
    FVector2D GetSelectionBoxStart() const;
    FVector2D GetSelectionBoxEnd() const;
    const TArray<AFrontlineUnit*>& GetSelectedUnits() const { return SelectedUnits; }
    const TArray<AFrontlineBuilding*>& GetSelectedBuildings() const { return SelectedBuildings; }
    bool IsBuildPlacementActive() const { return bBuildPlacementActive; }
    bool IsProductionAvailableForSelection() const { return CanOpenProductionForSelection(); }
    bool IsBuildPlacementValid() const { return bBuildPlacementValid; }

    void LaunchSelectedOperation(EFrontlineOperationId Operation, EFrontlineDifficulty Difficulty);
    const FString& GetBuildPlacementFeedback() const { return BuildPlacementFeedback; }
    const FString& GetOperationStatusMessage() const { return OperationStatusMessage; }

    void BeginBuildingPlacement(EFrontlineBuildingType Type);
    void CancelBuildingPlacement();
    void ConfirmOperationSelection(EFrontlineOperationId Operation);

protected:
    virtual void BeginPlay() override;

private:
    UPROPERTY()
    TObjectPtr<AFrontlineRTSCameraPawn> CachedCameraPawn;

    TArray<AFrontlineUnit*> SelectedUnits;
    TArray<AFrontlineBuilding*> SelectedBuildings;
    TArray<TWeakObjectPtr<AFrontlineUnit>> ControlGroups[4];
    EFrontlineFormation CurrentFormation = EFrontlineFormation::Line;

    UPROPERTY()
    TObjectPtr<UFrontlineMarketWidget> MarketWidget;

    UPROPERTY()
    TObjectPtr<UFrontlineBuildWidget> BuildWidget;

    UPROPERTY()
    TObjectPtr<UFrontlineProductionWidget> ProductionWidget;

    UPROPERTY()
    TObjectPtr<UFrontlineGeneralWidget> GeneralWidget;

    UPROPERTY()
    TObjectPtr<UFrontlineOperationSelectionWidget> OperationSelectionWidget;

    UPROPERTY()
    TObjectPtr<UFrontlineOperationWidget> OperationWidget;

    UPROPERTY()
    TObjectPtr<AFrontlineBuilding> PlacementPreview;

    bool bBuildPlacementActive = false;
    EFrontlineBuildingType ActiveBuildType = static_cast<EFrontlineBuildingType>(0);
    float ActiveBuildYaw = 0.0f;
    bool bBuildPlacementValid = false;
    FString BuildPlacementFeedback;
    FString OperationStatusMessage;
    float OperationStatusSeconds = 0.0f;
    FVector2D LastPointerScreenPosition = FVector2D::ZeroVector;
    TArray<FFrontlineTouchContact> ActiveTouches;

    bool bMouseSelectHeld = false;
    bool bMouseSelectionDragging = false;
    bool bMouseContextHeld = false;
    bool bMouseContextDragged = false;
    bool bTouchSelectionDragging = false;
    bool bPinchGestureActive = false;

    FVector2D MouseSelectStart = FVector2D::ZeroVector;
    FVector2D MouseSelectCurrent = FVector2D::ZeroVector;
    FVector2D MouseContextLast = FVector2D::ZeroVector;
    FVector2D TouchSelectionStart = FVector2D::ZeroVector;
    FVector2D TouchSelectionCurrent = FVector2D::ZeroVector;

    double LastUnitClickTime = -1.0;
    TSubclassOf<AFrontlineUnit> LastUnitClickClass;

    float SelectionDragThreshold = 10.0f;
    float TouchDragThreshold = 14.0f;
    float LongPressSeconds = 0.28f;
    float CameraHorizontalInput = 0.0f;
    float CameraVerticalInput = 0.0f;

    void ShowOperationSelection();

    void HandleSelectPressed();
    void HandleSelectReleased();
    void HandleContextPressed();
    void HandleContextReleased();
    void HandleCancelPressed();
    void HandleCenterBasePressed();
    void HandleMarketPressed();
    void HandleBuildMenuPressed();
    void HandleRotateBuildingPressed();
    void HandleQuickSavePressed();
    void HandleQuickLoadPressed();
    bool TryQuickSaveAtScreenPosition(const FVector2D& ScreenPosition);
    bool TryQuickLoadAtScreenPosition(const FVector2D& ScreenPosition);
    bool TryToggleMarketAtScreenPosition(const FVector2D& ScreenPosition);
    bool TryToggleBuildMenuAtScreenPosition(const FVector2D& ScreenPosition);
    bool TryToggleProductionAtScreenPosition(const FVector2D& ScreenPosition);
    bool CanOpenProductionForSelection() const;
    void HandleProductionPressed();
    void HandleGeneralPressed();
    bool TryToggleGeneralAtScreenPosition(const FVector2D& ScreenPosition);
    bool TryPlaceBuildingAtScreenPosition(const FVector2D& ScreenPosition);
    bool TryHandleBuildPlacementActionAtScreenPosition(const FVector2D& ScreenPosition);
    void UpdateBuildPreviewAtScreenPosition(const FVector2D& ScreenPosition);
    void HandleStopPressed();
    void HandleHoldPressed();
    void HandleGroup1Pressed();
    void HandleGroup2Pressed();
    void HandleGroup3Pressed();
    void HandleGroup4Pressed();
    void StoreOrRecallControlGroup(int32 GroupIndex);
    void HandleFormationLinePressed();
    void HandleFormationColumnPressed();
    void HandleFormationWedgePressed();

    void HandleCameraHorizontal(float Value);
    void HandleCameraVertical(float Value);
    void HandleCameraZoom(float Value);

    bool TryFocusMinimapAtScreenPosition(const FVector2D& ScreenPosition);
    void SelectAtScreenPosition(const FVector2D& ScreenPosition, bool bAddToSelection);
    void SelectUnitsInScreenRectangle(const FVector2D& Start, const FVector2D& End, bool bAddToSelection);
    void HandleWorldCommandAtScreenPosition(const FVector2D& ScreenPosition);
    bool ResolveGroundPoint(const FVector2D& ScreenPosition, FVector& OutWorldPoint) const;

    void ClearSelection();
    void AddUnitToSelection(AFrontlineUnit* Unit);
    void SelectSingleUnit(AFrontlineUnit* Unit, bool bAddToSelection);
    void SelectVisibleUnitsOfRole(EFrontlineUnitRole Role, const TSubclassOf<AFrontlineUnit>& UnitClass);
    void CenterCameraOnFriendlyHub();

    AFrontlineTouchContact* FindTouchContact(const FTouchId& TouchId);
    void HandleTouchTap(const FVector2D& ScreenPosition);
    void HandleTouchEnd(FFrontlineTouchContact& Contact);
};
