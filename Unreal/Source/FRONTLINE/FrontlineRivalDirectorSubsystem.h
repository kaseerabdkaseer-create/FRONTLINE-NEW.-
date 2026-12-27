#pragma once

#include "CoreMinimal.h"
#include "Subsystems/WorldSubsystem.h"
#include "FrontlineRivalDirectorSubsystem.generated.h"

/**
 * Abstract objective director for the rival team.
 * It assigns scouts/units to map-control Relays; no real-world tactical doctrine
 * or weapon simulation is represented here.
 */
UCLASS()
class FRONTLINE_API UFrontlineRivalDirectorSubsystem : public UTickableWorldSubsystem
{
    GENERATED_BODY()

public:
    virtual void Tick(float DeltaTime) override;
    virtual TStatId GetStatId() const override;

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Rival AI")
    void RequestImmediateReplan();

protected:
    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Rival AI", meta = (ClampMin = "0.5"))
    float ReplanIntervalSeconds = 3.0f;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Rival AI", meta = (ClampMin = "0.0"))
    float UnitArrivalBuffer = 170.0f;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Rival AI", meta = (ClampMin = "0.0"))
    float AssignmentSpacing = 230.0f;

private:
    float AccumulatedTime = 0.0f;
    bool bPlanRequested = true;

    void ReplanRivalObjectives();
};
