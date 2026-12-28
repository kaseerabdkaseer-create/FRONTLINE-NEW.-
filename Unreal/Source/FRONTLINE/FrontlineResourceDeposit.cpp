#include "FrontlineResourceDeposit.h"

#include "Components/StaticMeshComponent.h"
#include "UObject/ConstructorHelpers.h"

AFrontlineResourceDeposit::AFrontlineResourceDeposit()
{
    PrimaryActorTick.bCanEverTick = false;

    DepositMesh = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("DepositBlockoutMesh"));
    SetRootComponent(DepositMesh);
    DepositMesh->SetCollisionProfileName(TEXT("BlockAll"));

    static ConstructorHelpers::FObjectFinder<UStaticMesh> DepositShape(
        TEXT("/Engine/BasicShapes/Cylinder.Cylinder"));

    static ConstructorHelpers::FObjectFinder<UStaticMesh> AlloyOutcrop(
        TEXT("/Game/FRONTLINE/Environment/SM_AlloyDeposit.SM_AlloyDeposit"));

    if (AlloyOutcrop.Succeeded())
    {
        // The procedural GLB has a ground-centred pivot and Unreal-centimetre import scale.
        DepositMesh->SetStaticMesh(AlloyOutcrop.Object);
        DepositMesh->SetRelativeLocation(FVector::ZeroVector);
        DepositMesh->SetRelativeScale3D(FVector::OneVector);
    }
    else
    {
        // Fallback primitive remains grounded until the Blender asset is imported.
        if (DepositShape.Succeeded())
        {
            DepositMesh->SetStaticMesh(DepositShape.Object);
        }
        DepositMesh->SetRelativeScale3D(FVector(3.8f, 3.8f, 0.7f));
        DepositMesh->SetRelativeLocation(FVector(0.0f, 0.0f, 35.0f));
    }
}

void AFrontlineResourceDeposit::BeginPlay()
{
    Super::BeginPlay();
    InitialAlloy = FMath::Max<int64>(0, InitialAlloy);
    RemainingAlloy = InitialAlloy;
}

void AFrontlineResourceDeposit::RestoreRemainingAlloy(const int64 InRemainingAlloy)
{
    RemainingAlloy = FMath::Clamp<int64>(InRemainingAlloy, 0, InitialAlloy);
}

int64 AFrontlineResourceDeposit::TakeAlloy(const int64 RequestedAmount)
{
    if (RequestedAmount <= 0 || RemainingAlloy <= 0)
    {
        return 0;
    }

    const int64 Taken = FMath::Min(RequestedAmount, RemainingAlloy);
    RemainingAlloy -= Taken;
    return Taken;
}
