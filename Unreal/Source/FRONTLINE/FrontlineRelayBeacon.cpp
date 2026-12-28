#include "FrontlineRelayBeacon.h"

#include "FrontlineUnit.h"

#include "Components/StaticMeshComponent.h"
#include "EngineUtils.h"
#include "UObject/ConstructorHelpers.h"

AFrontlineRelayBeacon::AFrontlineRelayBeacon()
{
    PrimaryActorTick.bCanEverTick = true;

    RelayVisual = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("RelayBlockoutVisual"));
    SetRootComponent(RelayVisual);
    RelayVisual->SetCollisionProfileName(TEXT("BlockAll"));

    static ConstructorHelpers::FObjectFinder<UStaticMesh> RelayMesh(
        TEXT("/Engine/BasicShapes/Cylinder.Cylinder"));

    if (RelayMesh.Succeeded())
    {
        RelayVisual->SetStaticMesh(RelayMesh.Object);
    }

    RelayVisual->SetRelativeScale3D(FVector(1.5f, 1.5f, 3.2f));
}

void AFrontlineRelayBeacon::Tick(const float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);

    if (DeltaSeconds <= 0.0f || !GetWorld())
    {
        return;
    }

    int32 FriendlyPresence = 0;
    int32 RivalPresence = 0;
    const float RadiusSquared = FMath::Square(CaptureRadius);

    for (TActorIterator<AFrontlineUnit> It(GetWorld()); It; ++It)
    {
        const AFrontlineUnit* Unit = *It;
        if (!IsValid(Unit) || !Unit->IsOperational())
        {
            continue;
        }

        if (FVector::DistSquared2D(GetActorLocation(), Unit->GetActorLocation()) > RadiusSquared)
        {
            continue;
        }

        if (Unit->IsFriendly())
        {
            ++FriendlyPresence;
        }
        else
        {
            ++RivalPresence;
        }
    }

    UpdateCaptureState(DeltaSeconds, FriendlyPresence, RivalPresence);
}

void AFrontlineRelayBeacon::ResetRelay()
{
    OwnerTeam = EFrontlineRelayOwner::Neutral;
    CapturingTeam = EFrontlineRelayOwner::Neutral;
    CaptureProgressSeconds = 0.0f;
    bContested = false;
    bEverCapturedByFriendly = false;
    bEverCapturedByRival = false;
}

float AFrontlineRelayBeacon::GetCaptureProgress() const
{
    return CaptureDurationSeconds > 0.0f
        ? FMath::Clamp(CaptureProgressSeconds / CaptureDurationSeconds, 0.0f, 1.0f)
        : 0.0f;
}

void AFrontlineRelayBeacon::RestoreOwner(const EFrontlineRelayOwner InOwner)
{
    OwnerTeam = InOwner;
    CapturingTeam = EFrontlineRelayOwner::Neutral;
    CaptureProgressSeconds = 0.0f;
    bContested = false;
}

void AFrontlineRelayBeacon::UpdateCaptureState(
    const float DeltaSeconds,
    const int32 FriendlyPresence,
    const int32 RivalPresence)
{
    if (FriendlyPresence > 0 && RivalPresence > 0)
    {
        bContested = true;
        return;
    }

    bContested = false;

    EFrontlineRelayOwner PresentTeam = EFrontlineRelayOwner::Neutral;
    if (FriendlyPresence > 0)
    {
        PresentTeam = EFrontlineRelayOwner::Friendly;
    }
    else if (RivalPresence > 0)
    {
        PresentTeam = EFrontlineRelayOwner::Rival;
    }

    if (PresentTeam == EFrontlineRelayOwner::Neutral)
    {
        // Unattended partial progress slowly fades, but a secured Relay keeps its owner.
        CaptureProgressSeconds = FMath::Max(0.0f, CaptureProgressSeconds - DeltaSeconds * 0.5f);
        if (CaptureProgressSeconds <= 0.0f)
        {
            CapturingTeam = EFrontlineRelayOwner::Neutral;
        }
        return;
    }

    if (PresentTeam == OwnerTeam)
    {
        CapturingTeam = EFrontlineRelayOwner::Neutral;
        CaptureProgressSeconds = 0.0f;
        return;
    }

    if (CapturingTeam != PresentTeam)
    {
        CapturingTeam = PresentTeam;
        CaptureProgressSeconds = 0.0f;
    }

    CaptureProgressSeconds = FMath::Min(
        CaptureDurationSeconds,
        CaptureProgressSeconds + DeltaSeconds);

    if (CaptureProgressSeconds >= CaptureDurationSeconds)
    {
        OwnerTeam = PresentTeam;
        if (OwnerTeam == EFrontlineRelayOwner::Friendly)
        {
            bEverCapturedByFriendly = true;
        }
        else if (OwnerTeam == EFrontlineRelayOwner::Rival)
        {
            bEverCapturedByRival = true;
        }

        CapturingTeam = EFrontlineRelayOwner::Neutral;
        CaptureProgressSeconds = 0.0f;
    }
}
