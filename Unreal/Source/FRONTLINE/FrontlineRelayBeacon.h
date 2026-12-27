#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "FrontlineRelayBeacon.generated.h"

class UStaticMeshComponent;

UENUM(BlueprintType)
enum class EFrontlineRelayOwner : uint8
{
    Neutral UMETA(DisplayName = "Neutral"),
    Friendly UMETA(DisplayName = "Friendly"),
    Rival UMETA(DisplayName = "Rival")
};

/** A non-lethal map-control objective captured by unit presence. */
UCLASS()
class FRONTLINE_API AFrontlineRelayBeacon : public AActor
{
    GENERATED_BODY()

public:
    AFrontlineRelayBeacon();

    virtual void Tick(float DeltaSeconds) override;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Objectives")
    FName GetRelayId() const { return RelayId; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Objectives")
    EFrontlineRelayOwner GetOwnerTeam() const { return OwnerTeam; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Objectives")
    bool IsContested() const { return bContested; }

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Objectives")
    float GetCaptureProgress() const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Objectives")
    float GetCaptureRadius() const { return CaptureRadius; }

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Objectives")
    void SetRelayId(FName NewRelayId) { RelayId = NewRelayId; }

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Objectives")
    void ResetRelay();
    void RestoreOwner(EFrontlineRelayOwner InOwner);

protected:
    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Components")
    TObjectPtr<UStaticMeshComponent> RelayVisual;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FRONTLINE|Objectives")
    FName RelayId = TEXT("Relay_01");

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|Objectives")
    EFrontlineRelayOwner OwnerTeam = EFrontlineRelayOwner::Neutral;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "FRONTLINE|Objectives")
    bool bContested = false;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FRONTLINE|Objectives", meta = (ClampMin = "100.0"))
    float CaptureRadius = 850.0f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FRONTLINE|Objectives", meta = (ClampMin = "1.0"))
    float CaptureDurationSeconds = 12.0f;

private:
    EFrontlineRelayOwner CapturingTeam = EFrontlineRelayOwner::Neutral;
    float CaptureProgressSeconds = 0.0f;
    bool bEverCapturedByFriendly = false;
    bool bEverCapturedByRival = false;

    void UpdateCaptureState(float DeltaSeconds, int32 FriendlyPresence, int32 RivalPresence);
};
