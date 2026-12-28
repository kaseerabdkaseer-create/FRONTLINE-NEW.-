#pragma once

#include "CoreMinimal.h"
#include "GameFramework/GameModeBase.h"
#include "FrontlineObjectiveSubsystem.h"
#include "FrontlineGameMode.generated.h"

UENUM(BlueprintType)
enum class EFrontlineTheatreId : uint8
{
    FrontierTestRange UMETA(DisplayName = "Frontier Test Range"),
    CinderBasin UMETA(DisplayName = "Cinder Basin")
};

UCLASS()
class FRONTLINE_API AFrontlineGameMode : public AGameModeBase
{
    GENERATED_BODY()

public:
    AFrontlineGameMode();

    bool StartSelectedOperation(
        EFrontlineOperationId InOperation,
        EFrontlineDifficulty InDifficulty,
        EFrontlineTheatreId InTheatre);

    EFrontlineTheatreId GetSelectedTheatre() const { return StartingTheatre; }
    FString GetTheatreDisplayName() const;
    void RestoreSelectedTheatre(EFrontlineTheatreId InTheatre) { StartingTheatre = InTheatre; }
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

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Operation")
    EFrontlineTheatreId StartingTheatre = EFrontlineTheatreId::FrontierTestRange;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Presentation")
    bool bShowOperationSelection = true;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Development")
    bool bSpawnDevelopmentBlockout = true;

private:
    bool bOperationStarted = false;
    void SpawnDevelopmentBlockout();
};
