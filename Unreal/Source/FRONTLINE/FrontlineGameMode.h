#pragma once

#include "CoreMinimal.h"
#include "GameFramework/GameModeBase.h"
#include "FrontlineObjectiveSubsystem.h"
#include "FrontlineGameMode.generated.h"

UCLASS()
class FRONTLINE_API AFrontlineGameMode : public AGameModeBase
{
    GENERATED_BODY()

public:
    AFrontlineGameMode();

    bool StartSelectedOperation(EFrontlineOperationId InOperation, EFrontlineDifficulty InDifficulty);
    bool HasStartedOperation() const { return bOperationStarted; }

    bool RequiresOperationSelection() const { return bShowOperationSelection && !bOperationStarted; }
    bool IsOperationStarted() const { return bOperationStarted; }
    bool StartOperation(EFrontlineOperationId InOperation);

protected:
    virtual void BeginPlay() override;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Operation")
    EFrontlineOperationId StartingOperation = EFrontlineOperationId::RelayBelt;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Operation")
    EFrontlineDifficulty StartingDifficulty = EFrontlineDifficulty::Standard;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Presentation")
    bool bShowOperationSelection = true;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Development")
    bool bSpawnDevelopmentBlockout = true;

private:
    bool bOperationStarted = false;
    void SpawnDevelopmentBlockout();
};
