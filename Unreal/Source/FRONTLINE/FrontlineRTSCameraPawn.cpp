#include "FrontlineRTSCameraPawn.h"

#include "Camera/CameraComponent.h"
#include "Components/SceneComponent.h"

AFrontlineRTSCameraPawn::AFrontlineRTSCameraPawn()
{
    PrimaryActorTick.bCanEverTick = true;

    SceneRoot = CreateDefaultSubobject<USceneComponent>(TEXT("SceneRoot"));
    SetRootComponent(SceneRoot);

    TacticalCamera = CreateDefaultSubobject<UCameraComponent>(TEXT("TacticalCamera"));
    TacticalCamera->SetupAttachment(SceneRoot);
    TacticalCamera->SetRelativeLocation(FVector(0.0f, 0.0f, 3600.0f));
    TacticalCamera->SetRelativeRotation(FRotator(-90.0f, 0.0f, 0.0f));
    TacticalCamera->ProjectionMode = ECameraProjectionMode::Orthographic;
    TacticalCamera->OrthoWidth = 6200.0f;
    TacticalCamera->bConstrainAspectRatio = false;

    AutoPossessPlayer = EAutoReceiveInput::Disabled;
}

void AFrontlineRTSCameraPawn::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
}

void AFrontlineRTSCameraPawn::MoveByInput(const FVector2D& Input, const float DeltaSeconds)
{
    if (Input.IsNearlyZero() || DeltaSeconds <= 0.0f)
    {
        return;
    }

    const FVector MoveDelta(
        Input.Y * PanSpeed * DeltaSeconds,
        Input.X * PanSpeed * DeltaSeconds,
        0.0f);

    AddActorWorldOffset(MoveDelta, false);
    ClampCameraToMap();
}

void AFrontlineRTSCameraPawn::PanByScreenDelta(const FVector2D& ScreenDelta)
{
    if (ScreenDelta.IsNearlyZero())
    {
        return;
    }

    const FVector MoveDelta(
        -ScreenDelta.X * DragPanUnitsPerPixel,
        ScreenDelta.Y * DragPanUnitsPerPixel,
        0.0f);

    AddActorWorldOffset(MoveDelta, false);
    ClampCameraToMap();
}

void AFrontlineRTSCameraPawn::ZoomBy(const float AxisValue)
{
    if (FMath::IsNearlyZero(AxisValue) || !TacticalCamera)
    {
        return;
    }

    const float NewWidth = TacticalCamera->OrthoWidth - (AxisValue * ZoomSpeed);
    TacticalCamera->OrthoWidth = FMath::Clamp(NewWidth, MinimumZoomWidth, MaximumZoomWidth);
}

void AFrontlineRTSCameraPawn::CenterOnWorldLocation(const FVector& WorldLocation)
{
    FVector NewLocation = GetActorLocation();
    NewLocation.X = WorldLocation.X;
    NewLocation.Y = WorldLocation.Y;
    SetActorLocation(NewLocation, false);
    ClampCameraToMap();
}

float AFrontlineRTSCameraPawn::GetCurrentZoomWidth() const
{
    return TacticalCamera ? TacticalCamera->OrthoWidth : 0.0f;
}

void AFrontlineRTSCameraPawn::ClampCameraToMap()
{
    FVector Location = GetActorLocation();
    Location.X = FMath::Clamp(Location.X, -MapHalfExtent, MapHalfExtent);
    Location.Y = FMath::Clamp(Location.Y, -MapHalfExtent, MapHalfExtent);
    SetActorLocation(Location, false);
}
