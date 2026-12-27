#include "FrontlineDurabilityComponent.h"

#include "GameFramework/Actor.h"

UFrontlineDurabilityComponent::UFrontlineDurabilityComponent()
{
    PrimaryComponentTick.bCanEverTick = false;
}

void UFrontlineDurabilityComponent::BeginPlay()
{
    Super::BeginPlay();

    MaximumIntegrity = FMath::Max(1.0f, MaximumIntegrity);
    CurrentIntegrity = FMath::Clamp(CurrentIntegrity, 0.0f, MaximumIntegrity);
    bDisabled = CurrentIntegrity <= 0.0f;

    if (bDisabled)
    {
        DisableOwner();
    }
}

float UFrontlineDurabilityComponent::GetIntegrityFraction() const
{
    return MaximumIntegrity > 0.0f
        ? FMath::Clamp(CurrentIntegrity / MaximumIntegrity, 0.0f, 1.0f)
        : 0.0f;
}

float UFrontlineDurabilityComponent::ApplyImpact(const float Amount)
{
    if (bDisabled || Amount <= 0.0f)
    {
        return 0.0f;
    }

    const float Previous = CurrentIntegrity;
    CurrentIntegrity = FMath::Max(0.0f, CurrentIntegrity - Amount);
    const float Applied = Previous - CurrentIntegrity;

    if (CurrentIntegrity <= 0.0f)
    {
        bDisabled = true;
        DisableOwner();
        OnDisabled.Broadcast(GetOwner());
    }

    return Applied;
}

float UFrontlineDurabilityComponent::RestoreIntegrity(const float Amount)
{
    if (bDisabled || Amount <= 0.0f)
    {
        return 0.0f;
    }

    const float Previous = CurrentIntegrity;
    CurrentIntegrity = FMath::Min(MaximumIntegrity, CurrentIntegrity + Amount);
    return CurrentIntegrity - Previous;
}

void UFrontlineDurabilityComponent::RestoreSavedIntegrity(
    const float SavedCurrentIntegrity,
    const float SavedMaximumIntegrity)
{
    MaximumIntegrity = FMath::Max(1.0f, SavedMaximumIntegrity);
    CurrentIntegrity = FMath::Clamp(SavedCurrentIntegrity, 0.0f, MaximumIntegrity);
    bDisabled = CurrentIntegrity <= 0.0f;

    if (bDisabled)
    {
        DisableOwner();
    }
}

void UFrontlineDurabilityComponent::DisableOwner()
{
    AActor* Owner = GetOwner();
    if (!IsValid(Owner))
    {
        return;
    }

    Owner->SetActorEnableCollision(false);
    Owner->SetActorTickEnabled(false);
    Owner->SetActorHiddenInGame(true);
}
