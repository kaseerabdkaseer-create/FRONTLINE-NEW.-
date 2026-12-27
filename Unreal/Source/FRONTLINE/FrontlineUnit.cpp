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
