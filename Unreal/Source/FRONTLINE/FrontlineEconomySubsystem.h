#pragma once

#include "CoreMinimal.h"
#include "Subsystems/GameInstanceSubsystem.h"
#include "FrontlineEconomySubsystem.generated.h"

UENUM(BlueprintType)
enum class EFrontlineResource : uint8
{
    Credits UMETA(DisplayName = "Credits"),
    Alloy UMETA(DisplayName = "Alloy"),
    Energy UMETA(DisplayName = "Energy")
};

UENUM(BlueprintType)
enum class EFrontlineTradeDirection : uint8
{
    Buy UMETA(DisplayName = "Buy"),
    Sell UMETA(DisplayName = "Sell")
};

USTRUCT(BlueprintType)
struct FFrontlineMarketTransaction
{
    GENERATED_BODY()

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Market")
    FDateTime Timestamp;

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Market")
    EFrontlineTradeDirection Direction = EFrontlineTradeDirection::Buy;

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Market")
    EFrontlineResource Resource = EFrontlineResource::Alloy;

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Market")
    int64 Quantity = 0;

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Market")
    int64 UnitLots = 0;

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Market")
    int64 CreditsDelta = 0;

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Market")
    int64 CreditsAfter = 0;

    UPROPERTY(BlueprintReadOnly, Category = "FRONTLINE|Market")
    int64 ResourceAfter = 0;
};

/**
 * The authoritative offline game economy.
 *
 * The UI can request trades and read state, but it never writes balances
 * directly. All exchanges validate funds, stock and storage before making
 * one atomic state change.
 */
UCLASS()
class FRONTLINE_API UFrontlineEconomySubsystem : public UGameInstanceSubsystem
{
    GENERATED_BODY()

public:
    virtual void Initialize(FSubsystemCollectionBase& Collection) override;

    void SetStartingResources(int64 InCredits, int64 InAlloy, int64 InEnergy);

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Economy")
    int64 GetBalance(EFrontlineResource Resource) const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Economy")
    int64 GetStorageCapacity(EFrontlineResource Resource) const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Economy")
    int64 GetAvailableStorage(EFrontlineResource Resource) const;

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Economy")
    int64 AddResource(EFrontlineResource Resource, int64 RequestedAmount);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Economy")
    bool TrySpendResource(EFrontlineResource Resource, int64 Amount, FText& OutFailureReason);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Economy")
    bool TrySpendResourceBundle(int64 AlloyCost, int64 EnergyCost, FText& OutFailureReason);

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Market")
    int64 GetMarketStock(EFrontlineResource Resource) const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Market")
    int64 GetBuyPricePerLot(EFrontlineResource Resource) const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Market")
    int64 GetSellPricePerLot(EFrontlineResource Resource) const;

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Market")
    int64 GetMarketQuote(EFrontlineResource Resource, int32 Quantity, bool bBuying) const;

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Market")
    bool TryBuyResource(EFrontlineResource Resource, int32 Lots, FText& OutFailureReason);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Market")
    bool TrySellResource(EFrontlineResource Resource, int32 Lots, FText& OutFailureReason);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Market")
    bool TryBuyResourceQuantity(EFrontlineResource Resource, int32 Quantity, FText& OutFailureReason);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Market")
    bool TrySellResourceQuantity(EFrontlineResource Resource, int32 Quantity, FText& OutFailureReason);

    UFUNCTION(BlueprintPure, Category = "FRONTLINE|Market")
    TArray<FFrontlineMarketTransaction> GetRecentTransactions() const
    {
        return RecentTransactions;
    }

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Economy")
    void SetStorageCapacity(EFrontlineResource Resource, int64 NewCapacity);

    UFUNCTION(BlueprintCallable, Category = "FRONTLINE|Market")
    void SetMarketStock(EFrontlineResource Resource, int64 NewStock);

    void RestoreEconomyState(
        int64 InCredits,
        int64 InAlloy,
        int64 InEnergy,
        int64 InAlloyCapacity,
        int64 InEnergyCapacity,
        int64 InMarketAlloyStock,
        int64 InMarketEnergyStock,
        const TArray<FFrontlineMarketTransaction>& InRecentTransactions);

private:
    UPROPERTY(VisibleAnywhere, Category = "FRONTLINE|Economy")
    int64 Credits = 1000;

    UPROPERTY(VisibleAnywhere, Category = "FRONTLINE|Economy")
    int64 Alloy = 620;

    UPROPERTY(VisibleAnywhere, Category = "FRONTLINE|Economy")
    int64 Energy = 360;

    UPROPERTY(VisibleAnywhere, Category = "FRONTLINE|Economy")
    int64 AlloyCapacity = 5000;

    UPROPERTY(VisibleAnywhere, Category = "FRONTLINE|Economy")
    int64 EnergyCapacity = 5000;

    UPROPERTY(VisibleAnywhere, Category = "FRONTLINE|Market")
    int64 MarketAlloyStock = 1200;

    UPROPERTY(VisibleAnywhere, Category = "FRONTLINE|Market")
    int64 MarketEnergyStock = 1200;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Market", meta = (ClampMin = "0"))
    int64 CreditsWalletCap = 9999999;

    UPROPERTY(VisibleAnywhere, Category = "FRONTLINE|Market")
    TArray<FFrontlineMarketTransaction> RecentTransactions;

    UPROPERTY(EditDefaultsOnly, Category = "FRONTLINE|Market", meta = (ClampMin = "1"))
    int32 MaximumRecentTransactions = 20;

    int64& GetMutableBalance(EFrontlineResource Resource);
    int64& GetMutableMarketStock(EFrontlineResource Resource);
    int64 GetMutableCapacity(EFrontlineResource Resource) const;
    bool IsTradableResource(EFrontlineResource Resource) const;
    void AddTransaction(const FFrontlineMarketTransaction& Transaction);
    static int64 GetTradeQuantity(int32 Lots);
};
