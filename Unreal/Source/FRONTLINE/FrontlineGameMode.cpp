#include "FrontlineGameMode.h"

#include "FrontlineBuilding.h"
#include "FrontlineHUD.h"
#include "FrontlineObjectiveSubsystem.h"
#include "FrontlineRivalEconomySubsystem.h"

#include "FrontlinePlayerController.h"
#include "FrontlineResourceDeposit.h"
#include "FrontlineRelayBeacon.h"
#include "FrontlineRTSCameraPawn.h"
#include "FrontlineSurveyorUnit.h"
#include "FrontlineUnit.h"

#include "Components/StaticMeshComponent.h"
#include "Components/BoxComponent.h"
#include "Engine/StaticMesh.h"
#include "Engine/StaticMeshActor.h"
#include "Engine/World.h"

AFrontlineGameMode::AFrontlineGameMode()
{
    PlayerControllerClass = AFrontlinePlayerController::StaticClass();
    DefaultPawnClass = AFrontlineRTSCameraPawn::StaticClass();
    HUDClass = AFrontlineHUD::StaticClass();
}

void AFrontlineGameMode::BeginPlay()
{
    Super::BeginPlay();

    // The operation-selection widget starts the world only after a player
    // chooses one of the five operation profiles.
    if (!bShowOperationSelection)
    {
        StartSelectedOperation(StartingOperation, StartingDifficulty, StartingTheatre);
    }
}

bool AFrontlineGameMode::StartOperation(const EFrontlineOperationId InOperation)
{
    return StartSelectedOperation(InOperation, StartingDifficulty, StartingTheatre);
}

bool AFrontlineGameMode::StartSelectedOperation(
    const EFrontlineOperationId InOperation,
    const EFrontlineDifficulty InDifficulty,
    const EFrontlineTheatreId InTheatre)
{
    if (bOperationStarted || !GetWorld())
    {
        return false;
    }

    UFrontlineObjectiveSubsystem* Objectives =
        GetWorld()->GetSubsystem<UFrontlineObjectiveSubsystem>();
    if (!Objectives)
    {
        return false;
    }

    StartingOperation = InOperation;
    StartingDifficulty = InDifficulty;
    StartingTheatre = InTheatre;
    Objectives->ConfigureOperation(StartingOperation, StartingDifficulty);

    if (UFrontlineRivalEconomySubsystem* RivalEconomy = GetWorld()->GetSubsystem<UFrontlineRivalEconomySubsystem>())
    {
        RivalEconomy->ConfigureDifficulty(StartingDifficulty, true);
    }

    bOperationStarted = true;
    if (bSpawnDevelopmentBlockout)
    {
        SpawnDevelopmentBlockout();
    }

    return true;
}

FString AFrontlineGameMode::GetTheatreDisplayName() const
{
    return StartingTheatre == EFrontlineTheatreId::CinderBasin
        ? TEXT("CINDER BASIN")
        : TEXT("FRONTIER TEST RANGE");
}

void AFrontlineGameMode::SpawnDevelopmentBlockout()
{
    UWorld* World = GetWorld();
    if (!World)
    {
        return;
    }

    const bool bCinderBasin = StartingTheatre == EFrontlineTheatreId::CinderBasin;
    const auto MapPoint = [bCinderBasin](const FVector& Point) -> FVector
    {
        if (bCinderBasin)
        {
            // Cinder Basin rotates the deployment axis and offsets the bases
            // to create a long north/south supply corridor.
            return FVector(Point.Y + 800.0f, -Point.X + 700.0f, Point.Z);
        }
        return Point;
    };

    // Select an original per-theatre PBR terrain tile. The flat engine Plane
    // remains a safe fallback until the Interchange import is run in UE.
    const TCHAR* TerrainAssetPath = bCinderBasin
        ? TEXT("/Game/FRONTLINE/Environment/SM_CinderTerrain.SM_CinderTerrain")
        : TEXT("/Game/FRONTLINE/Environment/SM_FrontierTerrain.SM_FrontierTerrain");
    UStaticMesh* TerrainMesh = LoadObject<UStaticMesh>(nullptr, TerrainAssetPath);
    const bool bHasOriginalTerrain = IsValid(TerrainMesh);
    if (!bHasOriginalTerrain)
    {
        TerrainMesh = LoadObject<UStaticMesh>(nullptr, TEXT("/Engine/BasicShapes/Plane.Plane"));
    }

    if (TerrainMesh)
    {
        const FTransform GroundTransform(
            FRotator::ZeroRotator,
            FVector(0.0f, 0.0f, -55.0f),
            bHasOriginalTerrain ? FVector::OneVector : FVector(300.0f, 300.0f, 1.0f));

        if (AStaticMeshActor* Ground = World->SpawnActor<AStaticMeshActor>(
            AStaticMeshActor::StaticClass(), GroundTransform))
        {
            UStaticMeshComponent* GroundMesh = Ground->GetStaticMeshComponent();
            GroundMesh->SetStaticMesh(TerrainMesh);
            GroundMesh->SetMobility(EComponentMobility::Static);
            GroundMesh->SetCastShadow(false);

            if (bHasOriginalTerrain)
            {
                // A simple flat collision slab keeps RTS movement and traces
                // stable while the terrain mesh supplies the visual surface.
                GroundMesh->SetCollisionEnabled(ECollisionEnabled::NoCollision);
                UBoxComponent* GroundCollision = NewObject<UBoxComponent>(
                    Ground,
                    UBoxComponent::StaticClass(),
                    NAME_None,
                    RF_Transactional);
                if (GroundCollision)
                {
                    Ground->AddInstanceComponent(GroundCollision);
                    GroundCollision->SetupAttachment(Ground->GetRootComponent());
                    GroundCollision->SetRelativeLocation(FVector(0.0f, 0.0f, -100.0f));
                    GroundCollision->SetBoxExtent(FVector(15000.0f, 15000.0f, 100.0f));
                    GroundCollision->SetCollisionProfileName(TEXT("BlockAll"));
                    GroundCollision->SetMobility(EComponentMobility::Static);
                    GroundCollision->RegisterComponent();
                }
            }
            else
            {
                GroundMesh->SetCollisionProfileName(TEXT("BlockAll"));
            }
        }
    }

    if (bCinderBasin)
    {
        UStaticMesh* RidgeMesh = LoadObject<UStaticMesh>(
            nullptr,
            TEXT("/Game/FRONTLINE/Environment/SM_CinderRidge.SM_CinderRidge"));
        const bool bHasOriginalRidge = IsValid(RidgeMesh);
        if (!bHasOriginalRidge)
        {
            RidgeMesh = LoadObject<UStaticMesh>(nullptr, TEXT("/Engine/BasicShapes/Cube.Cube"));
        }

        if (RidgeMesh)
        {
            const auto SpawnRidge = [World, RidgeMesh, bHasOriginalRidge](
                const FVector& Location,
                const FRotator& Rotation,
                const FVector& CollisionExtent,
                const FVector& FallbackScale)
            {
                const FVector ActorLocation = bHasOriginalRidge
                    ? FVector(Location.X, Location.Y, -55.0f)
                    : FVector(Location.X, Location.Y, 70.0f);
                const FVector ActorScale = bHasOriginalRidge
                    ? FVector::OneVector
                    : FallbackScale;

                const FTransform Transform(Rotation, ActorLocation, ActorScale);
                if (AStaticMeshActor* Ridge = World->SpawnActor<AStaticMeshActor>(
                    AStaticMeshActor::StaticClass(), Transform))
                {
                    if (UStaticMeshComponent* Mesh = Ridge->GetStaticMeshComponent())
                    {
                        Mesh->SetStaticMesh(RidgeMesh);
                        Mesh->SetCollisionProfileName(TEXT("BlockAll"));
                        Mesh->SetMobility(EComponentMobility::Static);
                        Mesh->SetCastShadow(true);
                    }

                    if (bHasOriginalRidge)
                    {
                        // The imported visual mesh has a detailed silhouette;
                        // a separate box keeps predictable movement blocking.
                        UBoxComponent* Collision = NewObject<UBoxComponent>(
                            Ridge,
                            UBoxComponent::StaticClass(),
                            NAME_None,
                            RF_Transactional);
                        if (Collision)
                        {
                            Ridge->AddInstanceComponent(Collision);
                            Collision->SetupAttachment(Ridge->GetRootComponent());
                            Collision->SetRelativeLocation(FVector(0.0f, 0.0f, CollisionExtent.Z));
                            Collision->SetBoxExtent(CollisionExtent);
                            Collision->SetCollisionProfileName(TEXT("BlockAll"));
                            Collision->SetMobility(EComponentMobility::Static);
                            Collision->RegisterComponent();
                        }
                    }
                }
            };

            // Three visually continuous ridge segments leave gaps for two
            // alternate ground routes through the Cinder Basin pass.
            SpawnRidge(
                FVector(-1750.0f, 900.0f, 0.0f),
                FRotator(0.0f, 18.0f, 0.0f),
                FVector(900.0f, 300.0f, 360.0f),
                FVector(10.0f, 2.2f, 2.5f));
            SpawnRidge(
                FVector(1750.0f, 250.0f, 0.0f),
                FRotator(0.0f, -20.0f, 0.0f),
                FVector(850.0f, 280.0f, 330.0f),
                FVector(9.0f, 2.0f, 2.8f));
            SpawnRidge(
                FVector(150.0f, -2250.0f, 0.0f),
                FRotator(0.0f, 4.0f, 0.0f),
                FVector(920.0f, 270.0f, 300.0f),
                FVector(13.0f, 1.8f, 2.0f));
        }
    }


    const auto SpawnBuilding = [World, MapPoint](
        const FVector& Location,
        const EFrontlineBuildingType Type,
        const bool bFriendly,
        const FIntPoint Footprint,
        const int64 AlloyCost,
        const int64 EnergyCost) -> AFrontlineBuilding*
    {
        FVector GroundedLocation = MapPoint(Location);
        GroundedLocation.Z = -55.0f + AFrontlineBuilding::GetDefaultModelHeight(Type) * 0.5f;

        AFrontlineBuilding* Building = World->SpawnActor<AFrontlineBuilding>(
            AFrontlineBuilding::StaticClass(),
            GroundedLocation,
            FRotator::ZeroRotator);

        if (IsValid(Building))
        {
            Building->ConfigureBuilding(Type, bFriendly, Footprint, AlloyCost, EnergyCost, 8.0f);
        }
        return Building;
    };

    AFrontlineBuilding* FriendlyHub = SpawnBuilding(
        FVector(-2700.0f, -300.0f, 120.0f),
        EFrontlineBuildingType::CommandHub,
        true,
        FIntPoint(6, 6),
        0,
        0);

    SpawnBuilding(
        FVector(-3650.0f, 500.0f, 85.0f),
        EFrontlineBuildingType::Workshop,
        true,
        FIntPoint(5, 4),
        360,
        140);

    SpawnBuilding(
        FVector(-2050.0f, -1450.0f, 70.0f),
        EFrontlineBuildingType::Generator,
        true,
        FIntPoint(3, 3),
        140,
        60);

    SpawnBuilding(
        FVector(-3550.0f, -1450.0f, 85.0f),
        EFrontlineBuildingType::Warehouse,
        true,
        FIntPoint(4, 4),
        240,
        110);

    // Rival facilities are inert blockout landmarks in this first test slice.
    SpawnBuilding(
        FVector(4400.0f, 250.0f, 120.0f),
        EFrontlineBuildingType::CommandHub,
        false,
        FIntPoint(6, 6),
        0,
        0);

    AFrontlineResourceDeposit* AlloyDeposit = World->SpawnActor<AFrontlineResourceDeposit>(
        AFrontlineResourceDeposit::StaticClass(),
        MapPoint(FVector(-500.0f, -1350.0f, -55.0f)),
        FRotator::ZeroRotator);

    // The rival runs its own logistics loop and needs a nearby local field.
    World->SpawnActor<AFrontlineResourceDeposit>(
        AFrontlineResourceDeposit::StaticClass(),
        MapPoint(FVector(6100.0f, 1750.0f, -55.0f)),
        FRotator::ZeroRotator);

    const auto SpawnRelay = [World, MapPoint](const FName RelayId, const FVector& Location)
    {
        if (AFrontlineRelayBeacon* Relay = World->SpawnActor<AFrontlineRelayBeacon>(
            AFrontlineRelayBeacon::StaticClass(),
            MapPoint(Location),
            FRotator::ZeroRotator))
        {
            Relay->SetRelayId(RelayId);
        }
    };

    SpawnRelay(TEXT("Relay_01"), FVector(-1100.0f, 350.0f, 105.0f));
    SpawnRelay(TEXT("Relay_02"), FVector(800.0f, -1200.0f, 105.0f));
    SpawnRelay(TEXT("Relay_03"), FVector(1800.0f, 700.0f, 105.0f));

    const auto SpawnUnit = [World, MapPoint](
        const FVector& Location,
        const bool bFriendly,
        const EFrontlineUnitRole Role) -> AFrontlineUnit*
    {
        FVector GroundedLocation = MapPoint(Location);
        GroundedLocation.Z = -55.0f;

        AFrontlineUnit* Unit = nullptr;
        if (Role == EFrontlineUnitRole::Surveyor)
        {
            Unit = World->SpawnActor<AFrontlineSurveyorUnit>(
                AFrontlineSurveyorUnit::StaticClass(),
                GroundedLocation,
                FRotator::ZeroRotator);
        }
        else
        {
            Unit = World->SpawnActor<AFrontlineUnit>(
                AFrontlineUnit::StaticClass(),
                GroundedLocation,
                FRotator::ZeroRotator);
        }

        if (IsValid(Unit))
        {
            Unit->SetFriendly(bFriendly);
            Unit->SetUnitRole(Role);
        }
        return Unit;
    };

    AFrontlineUnit* SurveyorBase = SpawnUnit(
        FVector(-1550.0f, -650.0f, -25.0f),
        true,
        EFrontlineUnitRole::Surveyor);

    SpawnUnit(FVector(-1050.0f, -250.0f, -25.0f), true, EFrontlineUnitRole::Engineer);
    SpawnUnit(FVector(-1850.0f, 350.0f, -25.0f), true, EFrontlineUnitRole::Sentinel);

    SpawnUnit(FVector(1450.0f, 700.0f, -25.0f), false, EFrontlineUnitRole::Surveyor);
    SpawnUnit(FVector(1050.0f, 250.0f, -25.0f), false, EFrontlineUnitRole::Engineer);
    SpawnUnit(FVector(1750.0f, -250.0f, -25.0f), false, EFrontlineUnitRole::Sentinel);

    // Operation-specific starting reinforcements are carried over from the
    // Godot mission catalogue while all unit roles remain FRONTLINE originals.
    switch (StartingOperation)
    {
    case EFrontlineOperationId::BlackoutProtocol:
        SpawnUnit(FVector(-900.0f, 850.0f, -25.0f), true, EFrontlineUnitRole::Engineer);
        SpawnUnit(FVector(2100.0f, 950.0f, -25.0f), false, EFrontlineUnitRole::Sentinel);
        break;

    case EFrontlineOperationId::SupplyLine:
        SpawnUnit(FVector(-2150.0f, -750.0f, -25.0f), true, EFrontlineUnitRole::Surveyor);
        SpawnUnit(FVector(2300.0f, 350.0f, -25.0f), false, EFrontlineUnitRole::Sentinel);
        SpawnUnit(FVector(1550.0f, -850.0f, -25.0f), false, EFrontlineUnitRole::Aegis);
        break;

    case EFrontlineOperationId::FrontierHold:
        SpawnUnit(FVector(-650.0f, 1250.0f, -25.0f), true, EFrontlineUnitRole::Engineer);
        SpawnUnit(FVector(-2200.0f, 1150.0f, -25.0f), true, EFrontlineUnitRole::Sentinel);
        SpawnUnit(FVector(2300.0f, 1150.0f, -25.0f), false, EFrontlineUnitRole::Engineer);
        SpawnUnit(FVector(2300.0f, -1150.0f, -25.0f), false, EFrontlineUnitRole::Sentinel);
        break;

    default:
        break;
    }

    if (AFrontlineSurveyorUnit* Surveyor = Cast<AFrontlineSurveyorUnit>(SurveyorBase);
        IsValid(Surveyor) && IsValid(AlloyDeposit) && IsValid(FriendlyHub))
    {
        // The surveyor starts one bounded supply route in the development map.
        Surveyor->BeginSupplyRun(AlloyDeposit);
    }
}
