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

protected:
    virtual void BeginPlay() override;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Operation")
    EFrontlineOperationId StartingOperation = EFrontlineOperationId::RelayBelt;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Development")
    bool bSpawnDevelopmentBlockout = true;

private:
    void SpawnDevelopmentBlockout();
};
