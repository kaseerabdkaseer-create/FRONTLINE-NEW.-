#pragma once

#include "CoreMinimal.h"
#include "GameFramework/HUD.h"
#include "FrontlineHUD.generated.h"

/** Minimal tactical overlay for selection feedback; command UI is added separately. */
UCLASS()
class FRONTLINE_API AFrontlineHUD : public AHUD
{
    GENERATED_BODY()

public:
    virtual void DrawHUD() override;
};
