#include "FrontlineObjectiveSubsystem.h"

#include "FrontlineGeneralSubsystem.h"
#include "FrontlineRelayBeacon.h"

#include "EngineUtils.h"

TStatId UFrontlineObjectiveSubsystem::GetStatId() const
{
    RETURN_QUICK_DECLARE_CYCLE_STAT(UFrontlineObjectiveSubsystem, STATGROUP_Tickables);
}

void UFrontlineObjectiveSubsystem::Tick(const float DeltaTime)
{
    if (DeltaTime <= 0.0f || OperationResult != EFrontlineOperationResult::Ongoing || !GetWorld())
    {
        return;
    }

    FriendlyRelayCount = 0;
    RivalRelayCount = 0;

    UGameInstance* GameInstance = GetWorld()->GetGameInstance();
    UFrontlineGeneralSubsystem* General =
        GameInstance ? GameInstance->GetSubsystem<UFrontlineGeneralSubsystem>() : nullptr;

    for (TActorIterator<AFrontlineRelayBeacon> It(GetWorld()); It; ++It)
    {
        const AFrontlineRelayBeacon* Relay = *It;
        if (!IsValid(Relay) || Relay->IsContested())
        {
            continue;
        }

        switch (Relay->GetOwnerTeam())
        {
        case EFrontlineRelayOwner::Friendly:
            ++FriendlyRelayCount;
            if (General)
            {
                General->AwardFirstTimeRelayReward(Relay->GetRelayId());
            }
            break;
        case EFrontlineRelayOwner::Rival:
            ++RivalRelayCount;
            break;
        default:
            break;
        }
    }

    FriendlyHoldSeconds = FriendlyRelayCount >= RelaysRequiredToWin
        ? FriendlyHoldSeconds + DeltaTime
        : 0.0f;

    RivalHoldSeconds = RivalRelayCount >= RelaysRequiredToWin
        ? RivalHoldSeconds + DeltaTime
        : 0.0f;

    if (FriendlyHoldSeconds >= RequiredHoldSeconds)
    {
        OperationResult = EFrontlineOperationResult::FriendlyVictory;
    }
    else if (RivalHoldSeconds >= RequiredHoldSeconds)
    {
        OperationResult = EFrontlineOperationResult::RivalVictory;
    }
}

float UFrontlineObjectiveSubsystem::GetFriendlyHoldProgress() const
{
    return RequiredHoldSeconds > 0.0f
        ? FMath::Clamp(FriendlyHoldSeconds / RequiredHoldSeconds, 0.0f, 1.0f)
        : 0.0f;
}

float UFrontlineObjectiveSubsystem::GetRivalHoldProgress() const
{
    return RequiredHoldSeconds > 0.0f
        ? FMath::Clamp(RivalHoldSeconds / RequiredHoldSeconds, 0.0f, 1.0f)
        : 0.0f;
}
