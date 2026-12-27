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

    if (DepositShape.Succeeded())
    {
        DepositMesh->SetStaticMesh(DepositShape.Object);
    }

    DepositMesh->SetRelativeScale3D(FVector(3.8f, 3.8f, 0.7f));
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
