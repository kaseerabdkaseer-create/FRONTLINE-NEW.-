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
        this->BlockoutMesh = BlockoutMesh.Object;
        VisualMesh->SetStaticMesh(BlockoutMesh.Object);
    }

    static ConstructorHelpers::FObjectFinder<UStaticMesh> CommandHubAsset(TEXT("/Game/FRONTLINE/Buildings/SM_CommandHub.SM_CommandHub"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> WorkshopAsset(TEXT("/Game/FRONTLINE/Buildings/SM_Workshop.SM_Workshop"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> GeneratorAsset(TEXT("/Game/FRONTLINE/Buildings/SM_Generator.SM_Generator"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> ExtractorAsset(TEXT("/Game/FRONTLINE/Buildings/SM_Extractor.SM_Extractor"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> RelayAsset(TEXT("/Game/FRONTLINE/Buildings/SM_RelayBeacon.SM_RelayBeacon"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> BastionAsset(TEXT("/Game/FRONTLINE/Buildings/SM_Bastion.SM_Bastion"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> ResearchAsset(TEXT("/Game/FRONTLINE/Buildings/SM_ResearchLab.SM_ResearchLab"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> HangarAsset(TEXT("/Game/FRONTLINE/Buildings/SM_Hangar.SM_Hangar"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> WarehouseAsset(TEXT("/Game/FRONTLINE/Buildings/SM_Warehouse.SM_Warehouse"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> TradeAsset(TEXT("/Game/FRONTLINE/Buildings/SM_TradeExchange.SM_TradeExchange"));

    if (CommandHubAsset.Succeeded()) BuildingVisuals.Add(EFrontlineBuildingType::CommandHub, CommandHubAsset.Object);
    if (WorkshopAsset.Succeeded()) BuildingVisuals.Add(EFrontlineBuildingType::Workshop, WorkshopAsset.Object);
    if (GeneratorAsset.Succeeded()) BuildingVisuals.Add(EFrontlineBuildingType::Generator, GeneratorAsset.Object);
    if (ExtractorAsset.Succeeded()) BuildingVisuals.Add(EFrontlineBuildingType::Extractor, ExtractorAsset.Object);
    if (RelayAsset.Succeeded()) BuildingVisuals.Add(EFrontlineBuildingType::RelayBeacon, RelayAsset.Object);
    if (BastionAsset.Succeeded()) BuildingVisuals.Add(EFrontlineBuildingType::Bastion, BastionAsset.Object);
    if (ResearchAsset.Succeeded()) BuildingVisuals.Add(EFrontlineBuildingType::ResearchLab, ResearchAsset.Object);
    if (HangarAsset.Succeeded()) BuildingVisuals.Add(EFrontlineBuildingType::Hangar, HangarAsset.Object);
    if (WarehouseAsset.Succeeded()) BuildingVisuals.Add(EFrontlineBuildingType::Warehouse, WarehouseAsset.Object);
    if (TradeAsset.Succeeded()) BuildingVisuals.Add(EFrontlineBuildingType::TradeExchange, TradeAsset.Object);

    ModelHeight = GetDefaultModelHeight(BuildingType);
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
    const float InConstructionSeconds,
    const float InModelHeight)
{
    BuildingType = InType;
    bFriendly = bInFriendly;
    FootprintCells = FIntPoint(
        FMath::Max(1, InFootprint.X),
        FMath::Max(1, InFootprint.Y));
    AlloyBuildCost = FMath::Max<int64>(0, InAlloyCost);
    EnergyBuildCost = FMath::Max<int64>(0, InEnergyCost);
    ConstructionDuration = FMath::Max(0.1f, InConstructionSeconds);
    ModelHeight = InModelHeight > 0.0f ? InModelHeight : GetDefaultModelHeight(BuildingType);

    UpdateVisualScale();
}

float AFrontlineBuilding::GetDefaultModelHeight(const EFrontlineBuildingType Type)
{
    switch (Type)
    {
    case EFrontlineBuildingType::CommandHub: return 1000.0f;
    case EFrontlineBuildingType::Workshop: return 650.0f;
    case EFrontlineBuildingType::Generator: return 500.0f;
    case EFrontlineBuildingType::Extractor: return 520.0f;
    case EFrontlineBuildingType::RelayBeacon: return 900.0f;
    case EFrontlineBuildingType::Bastion: return 500.0f;
    case EFrontlineBuildingType::ResearchLab: return 650.0f;
    case EFrontlineBuildingType::Hangar: return 750.0f;
    case EFrontlineBuildingType::Warehouse: return 520.0f;
    case EFrontlineBuildingType::TradeExchange: return 500.0f;
    default: return 450.0f;
    }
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
        InConstructionDuration,
        InModelHeight > 0.0f ? InModelHeight : GetDefaultModelHeight(InType));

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
    case EFrontlineBuildingType::CommandHub: BaseVisualScale = FVector(7.5f, 6.5f, 3.5f); break;
    case EFrontlineBuildingType::Workshop: BaseVisualScale = FVector(6.0f, 4.8f, 2.8f); break;
    case EFrontlineBuildingType::Generator: BaseVisualScale = FVector(3.2f, 3.2f, 2.5f); break;
    case EFrontlineBuildingType::Extractor: BaseVisualScale = FVector(3.8f, 3.8f, 2.1f); break;
    case EFrontlineBuildingType::RelayBeacon: BaseVisualScale = FVector(2.0f, 2.0f, 4.0f); break;
    case EFrontlineBuildingType::Bastion: BaseVisualScale = FVector(4.8f, 4.8f, 3.0f); break;
    case EFrontlineBuildingType::ResearchLab: BaseVisualScale = FVector(5.2f, 5.2f, 3.4f); break;
    case EFrontlineBuildingType::Hangar: BaseVisualScale = FVector(7.0f, 6.0f, 3.0f); break;
    case EFrontlineBuildingType::Warehouse: BaseVisualScale = FVector(5.8f, 5.2f, 2.8f); break;
    case EFrontlineBuildingType::TradeExchange: BaseVisualScale = FVector(4.4f, 4.4f, 2.6f); break;
    default: BaseVisualScale = FVector(4.0f, 4.0f, 1.5f); break;
    }

    if (!VisualMesh)
    {
        return;
    }

    if (const TObjectPtr<UStaticMesh>* Asset = BuildingVisuals.Find(BuildingType);
        Asset && IsValid(*Asset))
    {
        VisualMesh->SetStaticMesh(*Asset);
        const FVector LocalSize = (*Asset)->GetBoundingBox().GetSize();
        if (LocalSize.X > KINDA_SMALL_NUMBER &&
            LocalSize.Y > KINDA_SMALL_NUMBER &&
            LocalSize.Z > KINDA_SMALL_NUMBER)
        {
            const FVector TargetSize(
                static_cast<float>(FootprintCells.X) * 300.0f * 0.88f,
                static_cast<float>(FootprintCells.Y) * 300.0f * 0.88f,
                ModelHeight);
            BaseVisualScale = TargetSize / LocalSize;
            VisualMesh->SetRelativeLocation(FVector(0.0f, 0.0f, -ModelHeight * 0.5f));
            VisualMesh->SetRelativeScale3D(bSelected ? BaseVisualScale * 1.05f : BaseVisualScale);
            return;
        }
    }

    if (BlockoutMesh)
    {
        VisualMesh->SetStaticMesh(BlockoutMesh);
    }
    VisualMesh->SetRelativeLocation(FVector::ZeroVector);
    VisualMesh->SetRelativeScale3D(bSelected ? BaseVisualScale * 1.05f : BaseVisualScale);
}
