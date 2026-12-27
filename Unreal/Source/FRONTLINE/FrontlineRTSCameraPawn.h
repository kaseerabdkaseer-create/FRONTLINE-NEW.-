#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Pawn.h"
#include "FrontlineRTSCameraPawn.generated.h"

class UCameraComponent;
class USceneComponent;

/**
 * Orthographic tactical camera used by desktop and touch command input.
 * The pawn is deliberately independent from the selected units and UI.
 */
UCLASS()
class FRONTLINE_API AFrontlineRTSCameraPawn : public APawn
{
    GENERATED_BODY()

public:
    AFrontlineRTSCameraPawn();

    virtual void Tick(float DeltaSeconds) override;

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Camera")
    void MoveByInput(const FVector2D& Input, float DeltaSeconds);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Camera")
    void PanByScreenDelta(const FVector2D& ScreenDelta);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Camera")
    void ZoomBy(float AxisValue);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Camera")
    void CenterOnWorldLocation(const FVector& WorldLocation);

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Camera")
    float GetCurrentZoomWidth() const;

protected:
    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Components")
    TObjectPtr<USceneComponent> SceneRoot;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Components")
    TObjectPtr<UCameraComponent> TacticalCamera;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FRONTLINE|Camera", meta = (ClampMin = "100.0"))
    float PanSpeed = 1900.0f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FRONTLINE|Camera", meta = (ClampMin = "0.1"))
    float DragPanUnitsPerPixel = 5.2f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FRONTLINE|Camera", meta = (ClampMin = "100.0"))
    float ZoomSpeed = 520.0f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FRONTLINE|Camera", meta = (ClampMin = "300.0"))
    float MinimumZoomWidth = 2400.0f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FRONTLINE|Camera", meta = (ClampMin = "1000.0"))
    float MaximumZoomWidth = 9800.0f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FRONTLINE|Camera", meta = (ClampMin = "1000.0"))
    float MapHalfExtent = 28000.0f;

private:
    void ClampCameraToMap();
};
