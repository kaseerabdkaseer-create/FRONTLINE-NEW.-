#include "FrontlineGeneralSubsystem.h"

#include "FrontlineEconomySubsystem.h"

#include "Engine/GameInstance.h"

float UFrontlineGeneralSubsystem::GetProductionSpeedMultiplier() const
{
    const int32 PromotionCount = FMath::Max(0, GeneralRank - 1);
    const float RankBonus = static_cast<float>(PromotionCount) * 0.10f;
    const float PlanningBonus = HasUnlockedAbility(EFrontlineGeneralAbility::IndustrialPlanning) ? 0.10f : 0.0f;
    return 1.0f + RankBonus + PlanningBonus;
}

float UFrontlineGeneralSubsystem::GetSurveyorEfficiencyMultiplier() const
{
    return HasUnlockedAbility(EFrontlineGeneralAbility::LogisticsEfficiency) ? 1.25f : 1.0f;
}

float UFrontlineGeneralSubsystem::GetRepairEfficiencyMultiplier() const
{
    return HasUnlockedAbility(EFrontlineGeneralAbility::FieldService) ? 1.25f : 1.0f;
}

bool UFrontlineGeneralSubsystem::HasUnlockedAbility(const EFrontlineGeneralAbility Ability) const
{
    return UnlockedAbilities.Contains(Ability);
}

bool UFrontlineGeneralSubsystem::TryUnlockAbility(
    const EFrontlineGeneralAbility Ability,
    FText& OutFailureReason)
{
    OutFailureReason = FText::GetEmpty();

    if (HasUnlockedAbility(Ability))
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "GeneralAbilityAlreadyUnlocked", "This General ability is already unlocked.");
        return false;
    }

    if (GeneralSkillPoints <= 0)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "GeneralSkillPointsMissing", "Complete another strategic objective to earn a General Skill Point.");
        return false;
    }

    --GeneralSkillPoints;
    UnlockedAbilities.Add(Ability);
    ClampProgression();
    return true;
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

    // Objective captures are strategic milestones. They grant progression
    // without turning the General's skill-point economy into a kill counter.
    GeneralExperience += 100;
    GeneralSkillPoints = FMath::Min(GeneralSkillPoints + 1, 99);
    CommandPoints = FMath::Min(CommandPointCapacity, CommandPoints + 1);
    ClampProgression();
    return true;
}

bool UFrontlineGeneralSubsystem::HasReceivedRelayReward(const FName RelayId) const
{
    return RewardedRelayIds.Contains(RelayId);
}

void UFrontlineGeneralSubsystem::RestoreProgression(
    const int32 InRank,
    const int32 InCommandPoints,
    const TArray<FName>& InRewardedRelayIds,
    const int32 InGeneralExperience,
    const int32 InGeneralSkillPoints,
    const TArray<uint8>& InUnlockedAbilityIds)
{
    GeneralRank = FMath::Clamp(InRank, 1, 3);
    GeneralExperience = FMath::Max(0, InGeneralExperience);
    GeneralSkillPoints = FMath::Clamp(InGeneralSkillPoints, 0, 99);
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

    UnlockedAbilities.Reset();
    for (const uint8 AbilityId : InUnlockedAbilityIds)
    {
        if (AbilityId <= static_cast<uint8>(EFrontlineGeneralAbility::IndustrialPlanning))
        {
            UnlockedAbilities.Add(static_cast<EFrontlineGeneralAbility>(AbilityId));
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

TArray<uint8> UFrontlineGeneralSubsystem::GetUnlockedAbilityIds() const
{
    TArray<uint8> Result;
    Result.Reserve(UnlockedAbilities.Num());
    for (const EFrontlineGeneralAbility Ability : UnlockedAbilities)
    {
        Result.Add(static_cast<uint8>(Ability));
    }
    Result.Sort();
    return Result;
}

void UFrontlineGeneralSubsystem::ClampProgression()
{
    GeneralRank = FMath::Clamp(GeneralRank, 1, 3);
    GeneralExperience = FMath::Max(0, GeneralExperience);
    GeneralSkillPoints = FMath::Clamp(GeneralSkillPoints, 0, 99);
    CommandPointCapacity = 3 + (GeneralRank - 1);
    CommandPoints = FMath::Clamp(CommandPoints, 0, CommandPointCapacity);
}
