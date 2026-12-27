#include "FrontlineUnit.h"

#include "Components/StaticMeshComponent.h"
#include "UObject/ConstructorHelpers.h"

AFrontlineUnit::AFrontlineUnit()
{
    PrimaryActorTick.bCanEverTick = true;

    VisualMesh = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("UnitBlockoutMesh"));
    SetRootComponent(VisualMesh);
    VisualMesh->SetCollisionProfileName(TEXT("BlockAll"));
    VisualMesh->SetGenerateOverlapEvents(false);

    static ConstructorHelpers::FObjectFinder<UStaticMesh> BlockoutMesh(
        TEXT("/Engine/BasicShapes/Cube.Cube"));

    if (BlockoutMesh.Succeeded())
    {
        VisualMesh->SetStaticMesh(BlockoutMesh.Object);
    }

    VisualMesh->SetRelativeScale3D(BaseVisualScale);
}

void AFrontlineUnit::Tick(const float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);

    if (!bMoveOrderActive || DeltaSeconds <= 0.0f)
    {
        return;
    }

    FVector ToDestination = MoveDestination - GetActorLocation();
    ToDestination.Z = 0.0f;

    const float DistanceRemaining = ToDestination.Size();
    if (DistanceRemaining <= ArrivalRadius)
    {
        bMoveOrderActive = false;
        CurrentOrder = EFrontlineUnitOrder::Idle;
        return;
    }

    const FVector Direction = ToDestination.GetSafeNormal();
    const float StepDistance = FMath::Min(MoveSpeed * DeltaSeconds, DistanceRemaining);
    const FRotator DesiredRotation = Direction.Rotation();

    SetActorRotation(FMath::RInterpTo(GetActorRotation(), DesiredRotation, DeltaSeconds, 3.2f));

    FHitResult Hit;
    AddActorWorldOffset(Direction * StepDistance, true, &Hit);

    if (Hit.IsValidBlockingHit())
    {
        // This blockout slice stops safely at an obstruction. The dedicated
        // navigation subsystem will replace this with obstacle-aware routing.
        bMoveOrderActive = false;
        CurrentOrder = EFrontlineUnitOrder::Idle;
    }
}

void AFrontlineUnit::IssueMoveOrder(const FVector& Destination)
{
    MoveDestination = FVector(Destination.X, Destination.Y, GetActorLocation().Z);
    bMoveOrderActive = true;
    CurrentOrder = EFrontlineUnitOrder::Move;
}

void AFrontlineUnit::SetFriendly(const bool bInFriendly)
{
    bFriendly = bInFriendly;
    if (VisualMesh)
    {
        VisualMesh->SetCustomDepthStencilValue(bFriendly ? 1 : 2);
    }
}

void AFrontlineUnit::SetUnitRole(const EFrontlineUnitRole InRole)
{
    UnitRole = InRole;

    switch (UnitRole)
    {
    case EFrontlineUnitRole::Surveyor:
        BaseVisualScale = FVector(1.70f, 1.00f, 0.42f);
        break;
    case EFrontlineUnitRole::Engineer:
        BaseVisualScale = FVector(1.55f, 1.15f, 0.58f);
        break;
    case EFrontlineUnitRole::Sentinel:
        BaseVisualScale = FVector(2.00f, 1.40f, 0.60f);
        break;
    case EFrontlineUnitRole::Bulwark:
        BaseVisualScale = FVector(2.70f, 1.80f, 0.68f);
        break;
    case EFrontlineUnitRole::Aegis:
        BaseVisualScale = FVector(2.00f, 1.50f, 0.85f);
        break;
    case EFrontlineUnitRole::Vanguard:
        BaseVisualScale = FVector(2.40f, 1.70f, 0.85f);
        break;
    case EFrontlineUnitRole::Skyguard:
        BaseVisualScale = FVector(2.20f, 1.60f, 0.70f);
        break;
    case EFrontlineUnitRole::Wraith:
        BaseVisualScale = FVector(2.50f, 1.20f, 0.30f);
        break;
    default:
        BaseVisualScale = FVector(2.00f, 1.25f, 0.48f);
        break;
    }

    if (VisualMesh)
    {
        VisualMesh->SetRelativeScale3D(bSelected ? BaseVisualScale * 1.14f : BaseVisualScale);
    }
}

void AFrontlineUnit::StopMovement()
{
    bMoveOrderActive = false;
    CurrentOrder = EFrontlineUnitOrder::Idle;
}

void AFrontlineUnit::RestorePersistentOrder(
    const EFrontlineUnitOrder InOrder,
    const FVector& InDestination)
{
    switch (InOrder)
    {
    case EFrontlineUnitOrder::Move:
        IssueMoveOrder(InDestination);
        break;
    case EFrontlineUnitOrder::Hold:
        HoldPosition();
        break;
    case EFrontlineUnitOrder::ReturnToBase:
        StopMovement();
        CurrentOrder = EFrontlineUnitOrder::ReturnToBase;
        break;
    case EFrontlineUnitOrder::Idle:
    default:
        StopMovement();
        break;
    }
}

void AFrontlineUnit::HoldPosition()
{
    bMoveOrderActive = false;
    CurrentOrder = EFrontlineUnitOrder::Hold;
}

void AFrontlineUnit::SetSelected(const bool bInSelected)
{
    bSelected = bInSelected;

    if (VisualMesh)
    {
        VisualMesh->SetRelativeScale3D(bSelected ? BaseVisualScale * 1.14f : BaseVisualScale);
        VisualMesh->SetRenderCustomDepth(bSelected);
        VisualMesh->SetCustomDepthStencilValue(bFriendly ? 1 : 2);
    }
}
