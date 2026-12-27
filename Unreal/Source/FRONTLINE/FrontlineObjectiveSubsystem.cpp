#include "FrontlineObjectiveSubsystem.h"

#include "FrontlineBuilding.h"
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

    bool bFoundFriendlyHub = false;
    bool bFoundRivalHub = false;
    bool bFriendlyHubOperational = false;
    bool bRivalHubOperational = false;

    for (TActorIterator<AFrontlineBuilding> It(GetWorld()); It; ++It)
    {
        const AFrontlineBuilding* Building = *It;
        if (!IsValid(Building) || Building->GetBuildingType() != EFrontlineBuildingType::CommandHub)
        {
            continue;
        }

        if (Building->IsFriendly())
        {
            bFoundFriendlyHub = true;
            bFriendlyHubOperational = bFriendlyHubOperational || Building->IsOperational();
        }
        else
        {
            bFoundRivalHub = true;
            bRivalHubOperational = bRivalHubOperational || Building->IsOperational();
        }
    }

    if (bFoundFriendlyHub && !bFriendlyHubOperational)
    {
        OperationResult = EFrontlineOperationResult::RivalVictory;
        return;
    }
    if (bFoundRivalHub && !bRivalHubOperational)
    {
        OperationResult = EFrontlineOperationResult::FriendlyVictory;
        return;
    }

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

void UFrontlineObjectiveSubsystem::RestoreObjectiveProgress(
    const float InFriendlyHoldSeconds,
    const float InRivalHoldSeconds,
    const EFrontlineOperationResult InResult)
{
    FriendlyHoldSeconds = FMath::Clamp(InFriendlyHoldSeconds, 0.0f, RequiredHoldSeconds);
    RivalHoldSeconds = FMath::Clamp(InRivalHoldSeconds, 0.0f, RequiredHoldSeconds);
    OperationResult = InResult;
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
