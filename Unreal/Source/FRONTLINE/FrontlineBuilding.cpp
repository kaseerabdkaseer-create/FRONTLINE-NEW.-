#include "FrontlineBuilding.h"

#include "FrontlineDurabilityComponent.h"
#include "Components/StaticMeshComponent.h"
#include "UObject/ConstructorHelpers.h"

AFrontlineBuilding::AFrontlineBuilding()
{
    PrimaryActorTick.bCanEverTick = true;

    VisualMesh = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("BuildingBlockoutMesh"));
    SetRootComponent(VisualMesh);
    VisualMesh->SetCollisionProfileName(TEXT("BlockAll"));
    Durability = CreateDefaultSubobject<UFrontlineDurabilityComponent>(TEXT("Durability"));
    VisualMesh->SetCanEverAffectNavigation(true);

    static ConstructorHelpers::FObjectFinder<UStaticMesh> BlockoutMesh(
        TEXT("/Engine/BasicShapes/Cube.Cube"));

    if (BlockoutMesh.Succeeded())
    {
        VisualMesh->SetStaticMesh(BlockoutMesh.Object);
    }

    UpdateVisualScale();
}

void AFrontlineBuilding::Tick(const float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);

    if (BuildingState != EFrontlineBuildingState::Constructing || DeltaSeconds <= 0.0f)
    {
        return;
    }

    ConstructionProgress = FMath::Clamp(
        ConstructionProgress + (DeltaSeconds / ConstructionDuration),
        0.0f,
        1.0f);

    if (ConstructionProgress >= 1.0f)
    {
        BuildingState = EFrontlineBuildingState::Complete;
        VisualMesh->SetCollisionEnabled(ECollisionEnabled::QueryAndPhysics);
    }
}

void AFrontlineBuilding::ConfigureBuilding(
    const EFrontlineBuildingType InType,
    const bool bInFriendly,
    const FIntPoint InFootprint,
    const int64 InAlloyCost,
    const int64 InEnergyCost,
    const float InConstructionSeconds)
{
    BuildingType = InType;
    bFriendly = bInFriendly;
    FootprintCells = FIntPoint(
        FMath::Max(1, InFootprint.X),
        FMath::Max(1, InFootprint.Y));
    AlloyBuildCost = FMath::Max<int64>(0, InAlloyCost);
    EnergyBuildCost = FMath::Max<int64>(0, InEnergyCost);
    ConstructionDuration = FMath::Max(0.1f, InConstructionSeconds);

    UpdateVisualScale();
}

void AFrontlineBuilding::BeginConstruction()
{
    BuildingState = EFrontlineBuildingState::Constructing;
    ConstructionProgress = 0.0f;

    if (VisualMesh)
    {
        VisualMesh->SetCollisionEnabled(ECollisionEnabled::QueryOnly);
    }
}

void AFrontlineBuilding::SetConstructionProgress(const float NewProgress)
{
    ConstructionProgress = FMath::Clamp(NewProgress, 0.0f, 1.0f);
    BuildingState = ConstructionProgress >= 1.0f
        ? EFrontlineBuildingState::Complete
        : EFrontlineBuildingState::Constructing;

    if (VisualMesh)
    {
        VisualMesh->SetCollisionEnabled(
            BuildingState == EFrontlineBuildingState::Complete
                ? ECollisionEnabled::QueryAndPhysics
                : ECollisionEnabled::QueryOnly);
    }
}

void AFrontlineBuilding::SetPlacementPreviewVisual(const bool bEnablePreview, const bool bCanPlace)
{
    bIsPlacementPreview = bEnablePreview;
    if (!VisualMesh)
    {
        return;
    }

    if (bIsPlacementPreview)
    {
        VisualMesh->SetCollisionEnabled(ECollisionEnabled::NoCollision);
        VisualMesh->SetGenerateOverlapEvents(false);
        VisualMesh->SetRenderCustomDepth(true);
        VisualMesh->SetCustomDepthStencilValue(bCanPlace ? 1 : 2);
    }
    else
    {
        VisualMesh->SetCollisionEnabled(
            BuildingState == EFrontlineBuildingState::Complete
                ? ECollisionEnabled::QueryAndPhysics
                : ECollisionEnabled::QueryOnly);
        VisualMesh->SetGenerateOverlapEvents(true);
        VisualMesh->SetRenderCustomDepth(bSelected);
        VisualMesh->SetCustomDepthStencilValue(bFriendly ? 1 : 2);
    }
}

bool AFrontlineBuilding::IsOperational() const
{
    return !bIsPlacementPreview &&
        IsValid(Durability) &&
        !Durability->IsDisabled() &&
        BuildingState != EFrontlineBuildingState::Disabled;
}

float AFrontlineBuilding::GetCurrentIntegrity() const
{
    return Durability ? Durability->GetCurrentIntegrity() : 0.0f;
}

float AFrontlineBuilding::GetMaximumIntegrity() const
{
    return Durability ? Durability->GetMaximumIntegrity() : 0.0f;
}

void AFrontlineBuilding::SetRallyPoint(const FVector& WorldLocation)
{
    RallyPoint = FVector(WorldLocation.X, WorldLocation.Y, 0.0f);
    bHasRallyPoint = true;
}

void AFrontlineBuilding::ClearRallyPoint()
{
    bHasRallyPoint = false;
    RallyPoint = FVector::ZeroVector;
}

bool AFrontlineBuilding::SetSelected(const bool bInSelected)
{
    bSelected = bInSelected;

    if (VisualMesh)
    {
        VisualMesh->SetRenderCustomDepth(bSelected);
        VisualMesh->SetCustomDepthStencilValue(bFriendly ? 1 : 2);
    }

    return bSelected;
}

void AFrontlineBuilding::RestorePersistentState(
    const EFrontlineBuildingType InType,
    const EFrontlineBuildingState InState,
    const bool bInFriendly,
    const FIntPoint InFootprint,
    const int64 InAlloyCost,
    const int64 InEnergyCost,
    const float InConstructionDuration,
    const float InConstructionProgress,
    const bool bInHasRallyPoint,
    const FVector& InRallyPoint)
{
    ConfigureBuilding(
        InType,
        bInFriendly,
        InFootprint,
        InAlloyCost,
        InEnergyCost,
        InConstructionDuration);

    ConstructionProgress = FMath::Clamp(InConstructionProgress, 0.0f, 1.0f);
    BuildingState = InState;
    if (BuildingState == EFrontlineBuildingState::Complete)
    {
        ConstructionProgress = 1.0f;
    }
    else if (BuildingState == EFrontlineBuildingState::Constructing)
    {
        ConstructionProgress = FMath::Min(ConstructionProgress, 0.999f);
    }

    bHasRallyPoint = bInHasRallyPoint;
    RallyPoint = bHasRallyPoint ? InRallyPoint : FVector::ZeroVector;

    if (VisualMesh)
    {
        VisualMesh->SetCollisionEnabled(
            BuildingState == EFrontlineBuildingState::Complete
                ? ECollisionEnabled::QueryAndPhysics
                : ECollisionEnabled::QueryOnly);
    }
}

void AFrontlineBuilding::UpdateVisualScale()
{
    switch (BuildingType)
    {
    case EFrontlineBuildingType::CommandHub:
        BaseVisualScale = FVector(7.5f, 6.5f, 3.5f);
        break;
    case EFrontlineBuildingType::Workshop:
        BaseVisualScale = FVector(6.0f, 4.8f, 2.8f);
        break;
    case EFrontlineBuildingType::Generator:
        BaseVisualScale = FVector(3.2f, 3.2f, 2.5f);
        break;
    case EFrontlineBuildingType::Extractor:
        BaseVisualScale = FVector(3.8f, 3.8f, 2.1f);
        break;
    case EFrontlineBuildingType::RelayBeacon:
        BaseVisualScale = FVector(2.0f, 2.0f, 4.0f);
        break;
    case EFrontlineBuildingType::Bastion:
        BaseVisualScale = FVector(4.8f, 4.8f, 3.0f);
        break;
    case EFrontlineBuildingType::ResearchLab:
        BaseVisualScale = FVector(5.2f, 5.2f, 3.4f);
        break;
    case EFrontlineBuildingType::Hangar:
        BaseVisualScale = FVector(7.0f, 6.0f, 3.0f);
        break;
    case EFrontlineBuildingType::Warehouse:
        BaseVisualScale = FVector(5.8f, 5.2f, 2.8f);
        break;
    case EFrontlineBuildingType::TradeExchange:
        BaseVisualScale = FVector(4.4f, 4.4f, 2.6f);
        break;
    default:
        BaseVisualScale = FVector(4.0f, 4.0f, 1.5f);
        break;
    }

    if (VisualMesh)
    {
        VisualMesh->SetRelativeScale3D(bSelected ? BaseVisualScale * 1.05f : BaseVisualScale);
    }
}
