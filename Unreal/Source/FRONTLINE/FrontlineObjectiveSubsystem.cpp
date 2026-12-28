#include "FrontlineObjectiveSubsystem.h"

#include "FrontlineBuilding.h"
#include "FrontlineEconomySubsystem.h"
#include "FrontlineGeneralSubsystem.h"
#include "FrontlineRelayBeacon.h"
#include "FrontlineUnit.h"

#include "Engine/GameInstance.h"
#include "EngineUtils.h"

void UFrontlineObjectiveSubsystem::Initialize(FSubsystemCollectionBase& Collection)
{
    Super::Initialize(Collection);
    ApplyOperationRules(DefaultOperation, true);
}

TStatId UFrontlineObjectiveSubsystem::GetStatId() const
{
    RETURN_QUICK_DECLARE_CYCLE_STAT(UFrontlineObjectiveSubsystem, STATGROUP_Tickables);
}

void UFrontlineObjectiveSubsystem::ApplyOperationRules(const EFrontlineOperationId InOperation, const bool bResetEconomy)
{
    OperationId = InOperation;
    RelaysRequiredToWin = 2;
    RequiredHoldSeconds = 65.0f;
    MissionTimeLimitSeconds = 900.0f;
    MissionOpeningSeconds = 0.0f;
    bCentralRelayOperation = false;
    CentralRelayId = TEXT("Relay_02");
    RivalResourcesForScore = 420.0f;

    int64 PlayerAlloy = 620;
    int64 PlayerEnergy = 360;

    switch (OperationId)
    {
    case EFrontlineOperationId::RelayBelt:
        RequiredHoldSeconds = 65.0f;
        MissionTimeLimitSeconds = 900.0f;
        RivalResourcesForScore = 420.0f;
        PlayerAlloy = 620;
        PlayerEnergy = 360;
        break;

    case EFrontlineOperationId::BlackoutProtocol:
        RelaysRequiredToWin = 1;
        RequiredHoldSeconds = 80.0f;
        MissionTimeLimitSeconds = 960.0f;
        bCentralRelayOperation = true;
        CentralRelayId = TEXT("Relay_02");
        RivalResourcesForScore = 640.0f;
        PlayerAlloy = 480;
        PlayerEnergy = 225;
        break;

    case EFrontlineOperationId::SupplyLine:
        RequiredHoldSeconds = 55.0f;
        MissionTimeLimitSeconds = 720.0f;
        RivalResourcesForScore = 680.0f;
        PlayerAlloy = 820;
        PlayerEnergy = 500;
        break;

    case EFrontlineOperationId::FrontierHold:
        RequiredHoldSeconds = 90.0f;
        MissionTimeLimitSeconds = 1080.0f;
        RivalResourcesForScore = 820.0f;
        PlayerAlloy = 900;
        PlayerEnergy = 620;
        break;

    case EFrontlineOperationId::FrontierSurvey:
        RequiredHoldSeconds = 180.0f;
        MissionTimeLimitSeconds = 2700.0f;
        MissionOpeningSeconds = 420.0f;
        RivalResourcesForScore = 760.0f;
        PlayerAlloy = 450;
        PlayerEnergy = 270;
        break;

    default:
        OperationId = EFrontlineOperationId::RelayBelt;
        break;
    }

    if (bResetEconomy)
    {
        if (UGameInstance* GameInstance = GetWorld() ? GetWorld()->GetGameInstance() : nullptr)
        {
            if (UFrontlineEconomySubsystem* Economy = GameInstance->GetSubsystem<UFrontlineEconomySubsystem>())
            {
                Economy->SetStartingResources(1000, PlayerAlloy, PlayerEnergy);
            }
        }
    }
}

void UFrontlineObjectiveSubsystem::ApplyDifficultyRules()
{
    switch (DifficultyId)
    {
    case EFrontlineDifficulty::Casual:
        MissionTimeLimitSeconds *= 1.15f;
        RequiredHoldSeconds *= 0.90f;
        break;

    case EFrontlineDifficulty::Veteran:
        MissionTimeLimitSeconds *= 0.90f;
        RequiredHoldSeconds *= 1.12f;
        break;

    case EFrontlineDifficulty::Standard:
    default:
        break;
    }
}

void UFrontlineObjectiveSubsystem::ConfigureOperation(
    const EFrontlineOperationId InOperation,
    const EFrontlineDifficulty InDifficulty)
{
    DifficultyId = InDifficulty;
    ApplyOperationRules(InOperation, true);
    ApplyDifficultyRules();
    FriendlyHoldSeconds = 0.0f;
    RivalHoldSeconds = 0.0f;
    MissionElapsedSeconds = 0.0f;
    FriendlyRelayCount = 0;
    RivalRelayCount = 0;
    OperationResult = EFrontlineOperationResult::Ongoing;
}

void UFrontlineObjectiveSubsystem::Tick(const float DeltaTime)
{
    if (DeltaTime <= 0.0f || OperationResult != EFrontlineOperationResult::Ongoing || !GetWorld())
    {
        return;
    }

    MissionElapsedSeconds += DeltaTime;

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
            bFriendlyHubOperational = bFriendlyHubOperational || Building->IsOperational();
        }
        else
        {
            bRivalHubOperational = bRivalHubOperational || Building->IsOperational();
        }
    }

    if (!bFriendlyHubOperational && !bRivalHubOperational)
    {
        OperationResult = EFrontlineOperationResult::Draw;
        return;
    }
    if (!bFriendlyHubOperational)
    {
        OperationResult = EFrontlineOperationResult::RivalVictory;
        return;
    }
    if (!bRivalHubOperational)
    {
        OperationResult = EFrontlineOperationResult::FriendlyVictory;
        return;
    }

    FriendlyRelayCount = 0;
    RivalRelayCount = 0;
    bool bCentralFriendly = false;
    bool bCentralRival = false;

    UGameInstance* GameInstance = GetWorld()->GetGameInstance();
    UFrontlineGeneralSubsystem* General =
        GameInstance ? GameInstance->GetSubsystem<UFrontlineGeneralSubsystem>() : nullptr;

    for (TActorIterator<AFrontlineRelayBeacon> It(GetWorld()); It; ++It)
    {
        const AFrontlineRelayBeacon* Relay = *It;
        if (!IsValid(Relay))
        {
            continue;
        }

        const bool bCountsForVictory = !Relay->IsContested();
        if (Relay->GetRelayId() == CentralRelayId && bCountsForVictory)
        {
            bCentralFriendly = Relay->GetOwnerTeam() == EFrontlineRelayOwner::Friendly;
            bCentralRival = Relay->GetOwnerTeam() == EFrontlineRelayOwner::Rival;
        }

        if (bCountsForVictory)
        {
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
    }

    if (MissionElapsedSeconds >= MissionOpeningSeconds)
    {
        if (bCentralRelayOperation)
        {
            FriendlyHoldSeconds = bCentralFriendly ? FriendlyHoldSeconds + DeltaTime : 0.0f;
            RivalHoldSeconds = bCentralRival ? RivalHoldSeconds + DeltaTime : 0.0f;
        }
        else
        {
            FriendlyHoldSeconds = FriendlyRelayCount >= RelaysRequiredToWin
                ? FriendlyHoldSeconds + DeltaTime
                : 0.0f;
            RivalHoldSeconds = RivalRelayCount >= RelaysRequiredToWin
                ? RivalHoldSeconds + DeltaTime
                : 0.0f;
        }

        if (FriendlyHoldSeconds >= RequiredHoldSeconds)
        {
            OperationResult = EFrontlineOperationResult::FriendlyVictory;
            return;
        }
        if (RivalHoldSeconds >= RequiredHoldSeconds)
        {
            OperationResult = EFrontlineOperationResult::RivalVictory;
            return;
        }
    }

    if (MissionElapsedSeconds >= MissionTimeLimitSeconds)
    {
        ResolveTimeout();
    }
}

float UFrontlineObjectiveSubsystem::CalculateTimeoutScore(const bool bFriendlyTeam) const
{
    if (!GetWorld())
    {
        return 0.0f;
    }

    float Score = 0.0f;

    for (TActorIterator<AFrontlineRelayBeacon> It(GetWorld()); It; ++It)
    {
        const AFrontlineRelayBeacon* Relay = *It;
        if (IsValid(Relay) &&
            Relay->GetOwnerTeam() == (bFriendlyTeam ? EFrontlineRelayOwner::Friendly : EFrontlineRelayOwner::Rival))
        {
            Score += 120.0f;
        }
    }

    for (TActorIterator<AFrontlineBuilding> It(GetWorld()); It; ++It)
    {
        const AFrontlineBuilding* Building = *It;
        if (!IsValid(Building) || Building->IsFriendly() != bFriendlyTeam)
        {
            continue;
        }

        const float MaximumIntegrity = FMath::Max(1.0f, Building->GetMaximumIntegrity());
        const float Integrity = FMath::Clamp(Building->GetCurrentIntegrity() / MaximumIntegrity, 0.0f, 1.0f);
        Score += Building->GetBuildingType() == EFrontlineBuildingType::CommandHub
            ? 34.0f * Integrity
            : 13.0f * Integrity;
    }

    for (TActorIterator<AFrontlineUnit> It(GetWorld()); It; ++It)
    {
        const AFrontlineUnit* Unit = *It;
        if (!IsValid(Unit) || Unit->IsFriendly() != bFriendlyTeam)
        {
            continue;
        }

        const float MaximumIntegrity = FMath::Max(1.0f, Unit->GetMaximumIntegrity());
        const float Integrity = FMath::Clamp(Unit->GetCurrentIntegrity() / MaximumIntegrity, 0.0f, 1.0f);
        Score += 7.0f + 4.0f * Integrity;
    }

    if (bFriendlyTeam)
    {
        if (const UGameInstance* GameInstance = GetWorld()->GetGameInstance())
        {
            if (const UFrontlineEconomySubsystem* Economy = GameInstance->GetSubsystem<UFrontlineEconomySubsystem>())
            {
                Score += static_cast<float>(
                    Economy->GetBalance(EFrontlineResource::Alloy) +
                    Economy->GetBalance(EFrontlineResource::Energy)) * 0.02f;
            }
        }
    }
    else
    {
        Score += RivalResourcesForScore * 0.02f;
    }

    return Score;
}

void UFrontlineObjectiveSubsystem::ResolveTimeout()
{
    const float FriendlyScore = CalculateTimeoutScore(true);
    const float RivalScore = CalculateTimeoutScore(false);

    if (FMath::IsNearlyEqual(FriendlyScore, RivalScore, 0.01f))
    {
        OperationResult = EFrontlineOperationResult::Draw;
    }
    else
    {
        OperationResult = FriendlyScore > RivalScore
            ? EFrontlineOperationResult::FriendlyVictory
            : EFrontlineOperationResult::RivalVictory;
    }
}

void UFrontlineObjectiveSubsystem::RestoreMissionState(
    const EFrontlineOperationId InOperation,
    const float InElapsedSeconds,
    const float InFriendlyHoldSeconds,
    const float InRivalHoldSeconds,
    const EFrontlineOperationResult InResult,
    const EFrontlineDifficulty InDifficulty)
{
    DifficultyId = InDifficulty;
    ApplyOperationRules(InOperation, false);
    ApplyDifficultyRules();
    MissionElapsedSeconds = FMath::Clamp(InElapsedSeconds, 0.0f, MissionTimeLimitSeconds);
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

float UFrontlineObjectiveSubsystem::GetFriendlyTimeoutScore() const
{
    return CalculateTimeoutScore(true);
}

float UFrontlineObjectiveSubsystem::GetRivalTimeoutScore() const
{
    return CalculateTimeoutScore(false);
}
