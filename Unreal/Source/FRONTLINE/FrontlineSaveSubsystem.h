#pragma once

#include "CoreMinimal.h"
#include "Subsystems/GameInstanceSubsystem.h"
#include "FrontlineSaveSubsystem.generated.h"

class UFrontlineSaveGame;

UCLASS()
class FRONTLINE_API UFrontlineSaveSubsystem : public UGameInstanceSubsystem
{
    GENERATED_BODY()

public:
    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Save")
    bool SaveCurrentGame(FText& OutFailureReason, const FString& SlotName = TEXT("FrontlineProfile"));

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Save")
    bool LoadGame(FText& OutFailureReason, const FString& SlotName = TEXT("FrontlineProfile"));

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Save")
    bool HasSave(const FString& SlotName = TEXT("FrontlineProfile"), int32 UserIndex = 0) const;
};
