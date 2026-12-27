#include "FrontlineGameMode.h"

#include "FrontlineHUD.h"
#include "FrontlinePlayerController.h"
#include "FrontlineRTSCameraPawn.h"
#include "FrontlineUnit.h"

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

    if (bSpawnDevelopmentBlockout)
    {
        SpawnDevelopmentBlockout();
    }
}

void AFrontlineGameMode::SpawnDevelopmentBlockout()
{
    UWorld* World = GetWorld();
    if (!World)
    {
        return;
    }

    // Temporary, engine-native test floor. It is replaced by original theatre
    // terrain once the map and environment systems are introduced.
    if (UStaticMesh* PlaneMesh = LoadObject<UStaticMesh>(nullptr, TEXT("/Engine/BasicShapes/Plane.Plane")))
    {
        const FTransform GroundTransform(
            FRotator::ZeroRotator,
            FVector(0.0f, 0.0f, -55.0f),
            FVector(180.0f, 180.0f, 1.0f));

        if (AStaticMeshActor* Ground = World->SpawnActor<AStaticMeshActor>(
            AStaticMeshActor::StaticClass(), GroundTransform))
        {
            UStaticMeshComponent* GroundMesh = Ground->GetStaticMeshComponent();
            GroundMesh->SetStaticMesh(PlaneMesh);
            GroundMesh->SetCollisionProfileName(TEXT("BlockAll"));
            GroundMesh->SetMobility(EComponentMobility::Static);
            GroundMesh->SetCastShadow(false);
        }
    }

    const auto SpawnUnit = [World](const FVector& Location, const bool bFriendly, const EFrontlineUnitRole Role)
    {
        AFrontlineUnit* Unit = World->SpawnActor<AFrontlineUnit>(
            AFrontlineUnit::StaticClass(),
            Location,
            FRotator::ZeroRotator);

        if (IsValid(Unit))
        {
            Unit->SetFriendly(bFriendly);
            Unit->SetUnitRole(Role);
        }
    };

    // Small neutral blockout roster for testing selection, camera and movement.
    SpawnUnit(FVector(-1450.0f, -700.0f, 45.0f), true, EFrontlineUnitRole::Surveyor);
    SpawnUnit(FVector(-1050.0f, -250.0f, 45.0f), true, EFrontlineUnitRole::Engineer);
    SpawnUnit(FVector(-1750.0f, 250.0f, 45.0f), true, EFrontlineUnitRole::Sentinel);

    SpawnUnit(FVector(1450.0f, 700.0f, 45.0f), false, EFrontlineUnitRole::Surveyor);
    SpawnUnit(FVector(1050.0f, 250.0f, 45.0f), false, EFrontlineUnitRole::Engineer);
    SpawnUnit(FVector(1750.0f, -250.0f, 45.0f), false, EFrontlineUnitRole::Sentinel);
}
