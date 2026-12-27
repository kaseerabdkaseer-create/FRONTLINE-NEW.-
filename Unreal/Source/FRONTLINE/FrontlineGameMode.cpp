#include "FrontlineGameMode.h"
#include "FrontlinePlayerController.h"

AFrontlineGameMode::AFrontlineGameMode()
{
    PlayerControllerClass = AFrontlinePlayerController::StaticClass();
}
