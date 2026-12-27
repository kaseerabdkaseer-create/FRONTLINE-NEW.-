#include "FrontlineGeneralSubsystem.h"

#include "FrontlineEconomySubsystem.h"

#include "Engine/GameInstance.h"

float UFrontlineGeneralSubsystem::GetProductionSpeedMultiplier() const
{
    const int32 PromotionCount = FMath::Max(0, GeneralRank - 1);
    return 1.0f + static_cast<float>(PromotionCount) * 0.10f;
}

bool UFrontlineGeneralSubsystem::TryPromote(FText& OutFailureReason)
{
    OutFailureReason = FText::GetEmpty();

    if (GeneralRank >= 3)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "GeneralMaxRank", "The General has already reached the highest rank.");
        return false;
    }

    UFrontlineEconomySubsystem* Economy =
        GetGameInstance() ? GetGameInstance()->GetSubsystem<UFrontlineEconomySubsystem>() : nullptr;

    if (!Economy)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "GeneralEconomyUnavailable", "The economy service is unavailable.");
        return false;
    }

    const int64 AlloyCost = GeneralRank == 1 ? 280 : 420;
    const int64 EnergyCost = GeneralRank == 1 ? 160 : 260;

    if (!Economy->TrySpendResourceBundle(AlloyCost, EnergyCost, OutFailureReason))
    {
        return false;
    }

    ++GeneralRank;
    ++CommandPointCapacity;
    ClampProgression();
    return true;
}

bool UFrontlineGeneralSubsystem::TryUseSupplyConvoy(FText& OutFailureReason)
{
    OutFailureReason = FText::GetEmpty();

    if (CommandPoints <= 0)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "NoCommandPoints", "There are no Command Points available.");
        return false;
    }

    UFrontlineEconomySubsystem* Economy =
        GetGameInstance() ? GetGameInstance()->GetSubsystem<UFrontlineEconomySubsystem>() : nullptr;

    if (!Economy)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "ConvoyEconomyUnavailable", "The economy service is unavailable.");
        return false;
    }

    constexpr int64 ConvoyAlloy = 150;
    constexpr int64 ConvoyEnergy = 100;

    if (Economy->GetAvailableStorage(EFrontlineResource::Alloy) < ConvoyAlloy ||
        Economy->GetAvailableStorage(EFrontlineResource::Energy) < ConvoyEnergy)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "ConvoyStorageFull", "There is not enough storage space for the supply convoy.");
        return false;
    }

    // Consume the point only after both supplies are guaranteed to fit.
    --CommandPoints;
    Economy->AddResource(EFrontlineResource::Alloy, ConvoyAlloy);
    Economy->AddResource(EFrontlineResource::Energy, ConvoyEnergy);
    return true;
}

bool UFrontlineGeneralSubsystem::AwardFirstTimeRelayReward(const FName RelayId)
{
    if (RelayId.IsNone() || RewardedRelayIds.Contains(RelayId))
    {
        return false;
    }

    RewardedRelayIds.Add(RelayId);
    CommandPoints = FMath::Min(CommandPointCapacity, CommandPoints + 1);
    return true;
}

bool UFrontlineGeneralSubsystem::HasReceivedRelayReward(const FName RelayId) const
{
    return RewardedRelayIds.Contains(RelayId);
}

void UFrontlineGeneralSubsystem::RestoreProgression(
    const int32 InRank,
    const int32 InCommandPoints,
    const TArray<FName>& InRewardedRelayIds)
{
    GeneralRank = FMath::Clamp(InRank, 1, 3);
    CommandPointCapacity = 3 + (GeneralRank - 1);
    CommandPoints = FMath::Clamp(InCommandPoints, 0, CommandPointCapacity);
    RewardedRelayIds.Reset();

    for (const FName RelayId : InRewardedRelayIds)
    {
        if (!RelayId.IsNone())
        {
            RewardedRelayIds.Add(RelayId);
        }
    }

    ClampProgression();
}

TArray<FName> UFrontlineGeneralSubsystem::GetRewardedRelayIds() const
{
    TArray<FName> Result = RewardedRelayIds.Array();
    Result.Sort([](const FName& A, const FName& B) { return A.ToString() < B.ToString(); });
    return Result;
}

void UFrontlineGeneralSubsystem::ClampProgression()
{
    GeneralRank = FMath::Clamp(GeneralRank, 1, 3);
    CommandPointCapacity = 3 + (GeneralRank - 1);
    CommandPoints = FMath::Clamp(CommandPoints, 0, CommandPointCapacity);
}
