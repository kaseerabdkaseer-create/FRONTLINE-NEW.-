#include "FrontlineEconomySubsystem.h"

#include "Internationalization/Text.h"

namespace FrontlineEconomy
{
    constexpr int64 TradeLotSize = 100;
    constexpr double AlloyBuyPricePerUnit = 1.25;
    constexpr double AlloySellPricePerUnit = 0.82;
    constexpr double EnergyBuyPricePerUnit = 1.05;
    constexpr double EnergySellPricePerUnit = 0.70;
    constexpr int64 MaximumMarketStock = 5000;
}

void UFrontlineEconomySubsystem::Initialize(FSubsystemCollectionBase& Collection)
{
    Super::Initialize(Collection);

    Credits = FMath::Clamp<int64>(Credits, 0, CreditsWalletCap);
    Alloy = FMath::Clamp<int64>(Alloy, 0, AlloyCapacity);
    Energy = FMath::Clamp<int64>(Energy, 0, EnergyCapacity);
    MarketAlloyStock = FMath::Clamp<int64>(MarketAlloyStock, 0, FrontlineEconomy::MaximumMarketStock);
    MarketEnergyStock = FMath::Clamp<int64>(MarketEnergyStock, 0, FrontlineEconomy::MaximumMarketStock);
    RecentTransactions.Reset();
}

void UFrontlineEconomySubsystem::SetStartingResources(
    const int64 InCredits,
    const int64 InAlloy,
    const int64 InEnergy)
{
    Credits = FMath::Clamp<int64>(InCredits, 0, CreditsWalletCap);
    Alloy = FMath::Clamp<int64>(InAlloy, 0, AlloyCapacity);
    Energy = FMath::Clamp<int64>(InEnergy, 0, EnergyCapacity);
    MarketAlloyStock = 1200;
    MarketEnergyStock = 1200;
    RecentTransactions.Reset();
}

int64 UFrontlineEconomySubsystem::GetBalance(const EFrontlineResource Resource) const
{
    switch (Resource)
    {
    case EFrontlineResource::Credits: return Credits;
    case EFrontlineResource::Alloy: return Alloy;
    case EFrontlineResource::Energy: return Energy;
    default: return 0;
    }
}

int64 UFrontlineEconomySubsystem::GetStorageCapacity(const EFrontlineResource Resource) const
{
    switch (Resource)
    {
    case EFrontlineResource::Credits: return CreditsWalletCap;
    case EFrontlineResource::Alloy: return AlloyCapacity;
    case EFrontlineResource::Energy: return EnergyCapacity;
    default: return 0;
    }
}

int64 UFrontlineEconomySubsystem::GetAvailableStorage(const EFrontlineResource Resource) const
{
    if (Resource == EFrontlineResource::Credits)
    {
        return FMath::Max<int64>(0, CreditsWalletCap - Credits);
    }

    return FMath::Max<int64>(0, GetStorageCapacity(Resource) - GetBalance(Resource));
}

int64 UFrontlineEconomySubsystem::AddResource(
    const EFrontlineResource Resource,
    const int64 RequestedAmount)
{
    if (RequestedAmount <= 0)
    {
        return 0;
    }

    if (Resource == EFrontlineResource::Credits)
    {
        const int64 Accepted = FMath::Min<int64>(RequestedAmount, FMath::Max<int64>(0, CreditsWalletCap - Credits));
        Credits += Accepted;
        return Accepted;
    }

    int64& Balance = GetMutableBalance(Resource);
    const int64 Capacity = GetMutableCapacity(Resource);
    const int64 Accepted = FMath::Min<int64>(RequestedAmount, FMath::Max<int64>(0, Capacity - Balance));
    Balance += Accepted;
    return Accepted;
}

bool UFrontlineEconomySubsystem::TrySpendResource(
    const EFrontlineResource Resource,
    const int64 Amount,
    FText& OutFailureReason)
{
    OutFailureReason = FText::GetEmpty();

    if (Amount <= 0)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "SpendAmountInvalid", "Enter a valid amount.");
        return false;
    }

    int64& Balance = GetMutableBalance(Resource);
    if (Balance < Amount)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "InsufficientResource", "Not enough resources.");
        return false;
    }

    Balance -= Amount;
    return true;
}

bool UFrontlineEconomySubsystem::TrySpendResourceBundle(
    const int64 AlloyCost,
    const int64 EnergyCost,
    FText& OutFailureReason)
{
    OutFailureReason = FText::GetEmpty();

    if (AlloyCost < 0 || EnergyCost < 0)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "InvalidResourceBundle", "The requested resource cost is invalid.");
        return false;
    }

    if (Alloy < AlloyCost || Energy < EnergyCost)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "InsufficientBuildResources", "Not enough Alloy or Energy for this action.");
        return false;
    }

    // Validate the full bundle before changing either balance.
    Alloy -= AlloyCost;
    Energy -= EnergyCost;
    return true;
}

int64 UFrontlineEconomySubsystem::GetMarketStock(const EFrontlineResource Resource) const
{
    switch (Resource)
    {
    case EFrontlineResource::Alloy: return MarketAlloyStock;
    case EFrontlineResource::Energy: return MarketEnergyStock;
    default: return 0;
    }
}

int64 UFrontlineEconomySubsystem::GetMarketQuote(
    const EFrontlineResource Resource,
    const int32 Quantity,
    const bool bBuying) const
{
    if (!IsTradableResource(Resource) || Quantity <= 0)
    {
        return 0;
    }

    const double SupplyFactor = FMath::Clamp(
        1.0 + (1200.0 - static_cast<double>(GetMarketStock(Resource))) / 4000.0,
        0.75,
        1.25);

    double UnitPrice = 0.0;
    if (Resource == EFrontlineResource::Alloy)
    {
        UnitPrice = bBuying
            ? FrontlineEconomy::AlloyBuyPricePerUnit
            : FrontlineEconomy::AlloySellPricePerUnit;
    }
    else if (Resource == EFrontlineResource::Energy)
    {
        UnitPrice = bBuying
            ? FrontlineEconomy::EnergyBuyPricePerUnit
            : FrontlineEconomy::EnergySellPricePerUnit;
    }

    const double RawQuote = UnitPrice * SupplyFactor * static_cast<double>(Quantity);
    return bBuying
        ? static_cast<int64>(FMath::CeilToInt(static_cast<float>(RawQuote)))
        : FMath::Max<int64>(0, static_cast<int64>(FMath::FloorToInt(static_cast<float>(RawQuote))));
}

int64 UFrontlineEconomySubsystem::GetBuyPricePerLot(const EFrontlineResource Resource) const
{
    return GetMarketQuote(Resource, 100, true);
}

int64 UFrontlineEconomySubsystem::GetSellPricePerLot(const EFrontlineResource Resource) const
{
    return GetMarketQuote(Resource, 100, false);
}

bool UFrontlineEconomySubsystem::TryBuyResource(
    const EFrontlineResource Resource,
    const int32 Lots,
    FText& OutFailureReason)
{
    const int64 Quantity = GetTradeQuantity(Lots);
    if (Quantity <= 0 || Quantity > MAX_int32)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "InvalidBuyRequest", "Choose a resource and a valid quantity.");
        return false;
    }

    return TryBuyResourceQuantity(Resource, static_cast<int32>(Quantity), OutFailureReason);
}

bool UFrontlineEconomySubsystem::TryBuyResourceQuantity(
    const EFrontlineResource Resource,
    const int32 Quantity,
    FText& OutFailureReason)
{
    OutFailureReason = FText::GetEmpty();

    if (!IsTradableResource(Resource) || Quantity < 50 || Quantity > 500 || Quantity % 50 != 0)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "InvalidBuyRequest", "Choose a resource and a quantity from 50 to 500 in steps of 50.");
        return false;
    }

    const int64 TotalCost = GetMarketQuote(Resource, Quantity, true);
    const int64 CurrentStock = GetMarketStock(Resource);
    const int64 AvailableStorage = GetAvailableStorage(Resource);

    if (CurrentStock < Quantity)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "MarketStockLow", "The market does not have enough stock.");
        return false;
    }

    if (AvailableStorage < Quantity)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "StorageFull", "There is not enough storage space.");
        return false;
    }

    if (Credits < TotalCost)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "CreditsLow", "Not enough Credits for this purchase.");
        return false;
    }

    Credits -= TotalCost;
    GetMutableBalance(Resource) += Quantity;
    GetMutableMarketStock(Resource) -= Quantity;

    FFrontlineMarketTransaction Transaction;
    Transaction.Timestamp = FDateTime::UtcNow();
    Transaction.Direction = EFrontlineTradeDirection::Buy;
    Transaction.Resource = Resource;
    Transaction.Quantity = Quantity;
    Transaction.UnitLots = Quantity / 100;
    Transaction.CreditsDelta = -TotalCost;
    Transaction.CreditsAfter = Credits;
    Transaction.ResourceAfter = GetBalance(Resource);
    AddTransaction(Transaction);
    return true;
}

bool UFrontlineEconomySubsystem::TrySellResource(
    const EFrontlineResource Resource,
    const int32 Lots,
    FText& OutFailureReason)
{
    const int64 Quantity = GetTradeQuantity(Lots);
    if (Quantity <= 0 || Quantity > MAX_int32)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "InvalidSellRequest", "Choose a resource and a valid quantity.");
        return false;
    }

    return TrySellResourceQuantity(Resource, static_cast<int32>(Quantity), OutFailureReason);
}

bool UFrontlineEconomySubsystem::TrySellResourceQuantity(
    const EFrontlineResource Resource,
    const int32 Quantity,
    FText& OutFailureReason)
{
    OutFailureReason = FText::GetEmpty();

    if (!IsTradableResource(Resource) || Quantity < 50 || Quantity > 500 || Quantity % 50 != 0)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "InvalidSellRequest", "Choose a resource and a quantity from 50 to 500 in steps of 50.");
        return false;
    }

    const int64 TotalRevenue = GetMarketQuote(Resource, Quantity, false);
    const int64 CurrentStock = GetMarketStock(Resource);

    if (GetBalance(Resource) < Quantity)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "GoodsLow", "You do not have enough goods to sell.");
        return false;
    }

    if (CreditsWalletCap - Credits < TotalRevenue)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "WalletFull", "The Credits wallet cannot hold this sale.");
        return false;
    }

    if (CurrentStock + Quantity > FrontlineEconomy::MaximumMarketStock)
    {
        OutFailureReason = NSLOCTEXT("FRONTLINE", "MarketCapacityFull", "The market cannot accept this delivery.");
        return false;
    }

    GetMutableBalance(Resource) -= Quantity;
    Credits += TotalRevenue;
    GetMutableMarketStock(Resource) += Quantity;

    FFrontlineMarketTransaction Transaction;
    Transaction.Timestamp = FDateTime::UtcNow();
    Transaction.Direction = EFrontlineTradeDirection::Sell;
    Transaction.Resource = Resource;
    Transaction.Quantity = Quantity;
    Transaction.UnitLots = Quantity / 100;
    Transaction.CreditsDelta = TotalRevenue;
    Transaction.CreditsAfter = Credits;
    Transaction.ResourceAfter = GetBalance(Resource);
    AddTransaction(Transaction);
    return true;
}

void UFrontlineEconomySubsystem::SetStorageCapacity(
    const EFrontlineResource Resource,
    const int64 NewCapacity)
{
    const int64 SafeCapacity = FMath::Max<int64>(0, NewCapacity);

    switch (Resource)
    {
    case EFrontlineResource::Alloy:
        AlloyCapacity = SafeCapacity;
        Alloy = FMath::Min(Alloy, AlloyCapacity);
        break;
    case EFrontlineResource::Energy:
        EnergyCapacity = SafeCapacity;
        Energy = FMath::Min(Energy, EnergyCapacity);
        break;
    case EFrontlineResource::Credits:
        CreditsWalletCap = SafeCapacity;
        Credits = FMath::Min(Credits, CreditsWalletCap);
        break;
    default:
        break;
    }
}

void UFrontlineEconomySubsystem::RestoreEconomyState(
    const int64 InCredits,
    const int64 InAlloy,
    const int64 InEnergy,
    const int64 InAlloyCapacity,
    const int64 InEnergyCapacity,
    const int64 InMarketAlloyStock,
    const int64 InMarketEnergyStock,
    const TArray<FFrontlineMarketTransaction>& InRecentTransactions)
{
    AlloyCapacity = FMath::Max<int64>(0, InAlloyCapacity);
    EnergyCapacity = FMath::Max<int64>(0, InEnergyCapacity);
    Credits = FMath::Clamp<int64>(InCredits, 0, CreditsWalletCap);
    Alloy = FMath::Clamp<int64>(InAlloy, 0, AlloyCapacity);
    Energy = FMath::Clamp<int64>(InEnergy, 0, EnergyCapacity);
    MarketAlloyStock = FMath::Max<int64>(0, InMarketAlloyStock);
    MarketEnergyStock = FMath::Max<int64>(0, InMarketEnergyStock);
    RecentTransactions = InRecentTransactions;

    if (RecentTransactions.Num() > MaximumRecentTransactions)
    {
        RecentTransactions.SetNum(MaximumRecentTransactions);
    }
}

void UFrontlineEconomySubsystem::SetMarketStock(
    const EFrontlineResource Resource,
    const int64 NewStock)
{
    if (Resource == EFrontlineResource::Alloy)
    {
        MarketAlloyStock = FMath::Clamp<int64>(NewStock, 0, FrontlineEconomy::MaximumMarketStock);
    }
    else if (Resource == EFrontlineResource::Energy)
    {
        MarketEnergyStock = FMath::Clamp<int64>(NewStock, 0, FrontlineEconomy::MaximumMarketStock);
    }
}

int64& UFrontlineEconomySubsystem::GetMutableBalance(const EFrontlineResource Resource)
{
    switch (Resource)
    {
    case EFrontlineResource::Credits: return Credits;
    case EFrontlineResource::Alloy: return Alloy;
    case EFrontlineResource::Energy: return Energy;
    default: return Credits;
    }
}

int64& UFrontlineEconomySubsystem::GetMutableMarketStock(const EFrontlineResource Resource)
{
    return Resource == EFrontlineResource::Alloy ? MarketAlloyStock : MarketEnergyStock;
}

int64 UFrontlineEconomySubsystem::GetMutableCapacity(const EFrontlineResource Resource) const
{
    switch (Resource)
    {
    case EFrontlineResource::Alloy: return AlloyCapacity;
    case EFrontlineResource::Energy: return EnergyCapacity;
    case EFrontlineResource::Credits: return CreditsWalletCap;
    default: return 0;
    }
}

bool UFrontlineEconomySubsystem::IsTradableResource(const EFrontlineResource Resource) const
{
    return Resource == EFrontlineResource::Alloy || Resource == EFrontlineResource::Energy;
}

void UFrontlineEconomySubsystem::AddTransaction(const FFrontlineMarketTransaction& Transaction)
{
    RecentTransactions.Insert(Transaction, 0);
    if (RecentTransactions.Num() > MaximumRecentTransactions)
    {
        RecentTransactions.SetNum(MaximumRecentTransactions);
    }
}

int64 UFrontlineEconomySubsystem::GetTradeQuantity(const int32 Lots)
{
    if (Lots <= 0 || static_cast<int64>(Lots) > MAX_int64 / FrontlineEconomy::TradeLotSize)
    {
        return 0;
    }

    return static_cast<int64>(Lots) * FrontlineEconomy::TradeLotSize;
}
