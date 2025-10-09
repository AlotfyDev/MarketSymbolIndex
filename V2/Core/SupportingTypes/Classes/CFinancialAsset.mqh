 #ifndef __CFINANCIAL_ASSET_V2_MQH__
#define __CFINANCIAL_ASSET_V2_MQH__

//+------------------------------------------------------------------+
//| Enhanced Financial Asset Class V2.0 (Rich Data Model)           |
//+------------------------------------------------------------------+

// Basic MQL5 includes for standard functions
#include <Object.mqh>
#include <Strings/String.mqh>
#include "../Enums/ENUM_MARKET_SYMBOLS.mqh"
#include "../Enums/ENUM_ASSET_TYPE.mqh"
#include "../Enums/ENUM_SYMBOL_STATUS.mqh"

//+------------------------------------------------------------------+
//| Enhanced Financial Asset Class with Rich Data Model             |
//+------------------------------------------------------------------+
// Simplified class for MQL5 compatibility - provides public access pattern
class CFinancialAsset : public CObject
{
public:
    // Public member variables for direct access (MQL5 compatible)
    int serialNumber;                // Unique sequential identifier
    string assetName;                // Original symbol name (e.g., "EURUSD")
    string normalizedName;           // Normalized enum-friendly name (e.g., "SYMBOL_EURUSD")
    string description;              // Symbol description from market info

    // Classification (Enhanced from V1)
    ENUM_MARKET_SYMBOLS ESymbol;     // Corresponding enum value
    ENUM_ASSET_TYPE assetType;       // Asset classification
    ENUM_SYMBOL_STATUS status;       // Current symbol status (NEW in V2)
    string assetClass;               // Specific asset class details (NEW in V2)

    // Currency Information (Enhanced from V1)
    string baseCurrency;             // Base currency (e.g., "EUR" in EURUSD)
    string quoteCurrency;            // Quote currency (e.g., "USD" in EURUSD)

    // Trading Specifications (NEW comprehensive data in V2)
    double point;                    // Point value (minimum price change)
    double tickSize;                 // Tick size (minimum volume change)
    double tickValue;                // Value of one tick
    int digits;                      // Number of decimal places
    double contractSize;             // Size of one contract/lot
    double minLot;                   // Minimum lot size
    double maxLot;                   // Maximum lot size
    double lotStep;                  // Lot size increment step
    double marginRate;               // Margin requirement rate

    // Timestamps (Enhanced from V1)
    datetime createdTime;            // When symbol was first discovered
    datetime updatedTime;            // Last update timestamp

    // Status Flags (Enhanced from V1)
    bool isTradable;                 // Symbol is available for trading
    bool isVisible;                  // Symbol is visible in Market Watch

    //+------------------------------------------------------------------+
    //| Constructor                                                      |
    //+------------------------------------------------------------------+
    CFinancialAsset()
    {
        serialNumber = 0;
        assetType = ASSET_TYPE_UNKNOWN;
        status = SYMBOL_STATUS_ACTIVE;  // Default to active
        point = 0.0;
        tickSize = 0.0;
        tickValue = 0.0;
        digits = 2;
        contractSize = 1.0;
        minLot = 0.01;
        maxLot = 100.0;
        lotStep = 0.01;
        marginRate = 1.0;
        createdTime = TimeCurrent();
        updatedTime = TimeCurrent();
        isTradable = true;
        isVisible = true;
    }

    //+------------------------------------------------------------------+
    //| Destructor                                                       |
    //+------------------------------------------------------------------+
    ~CFinancialAsset()
    {
        // Cleanup if needed
    }

    //+------------------------------------------------------------------+
    //| Property Setters                                                 |
    //+------------------------------------------------------------------+

    void SetSerialNumber(int serial) { serialNumber = serial; Touch(); }
    void SetAssetName(string name) { assetName = name; Touch(); }
    void SetNormalizedName(string name) { normalizedName = name; Touch(); }
    void SetDescription(string desc) { description = desc; Touch(); }
    void SetESymbol(ENUM_MARKET_SYMBOLS symbol) { ESymbol = symbol; Touch(); }
    void SetAssetType(ENUM_ASSET_TYPE type) { assetType = type; Touch(); }
    void SetStatus(ENUM_SYMBOL_STATUS status) { status = status; Touch(); }
    void SetAssetClass(string assetClass) { assetClass = assetClass; Touch(); }
    void SetBaseCurrency(string currency) { baseCurrency = currency; Touch(); }
    void SetQuoteCurrency(string currency) { quoteCurrency = currency; Touch(); }
    void SetPoint(double point) { point = point; Touch(); }
    void SetTickSize(double tickSize) { tickSize = tickSize; Touch(); }
    void SetTickValue(double tickValue) { tickValue = tickValue; Touch(); }
    void SetDigits(int digits) { digits = digits; Touch(); }
    void SetContractSize(double size) { contractSize = size; Touch(); }
    void SetMinLot(double minLot) { minLot = minLot; Touch(); }
    void SetMaxLot(double maxLot) { maxLot = maxLot; Touch(); }
    void SetLotStep(double lotStep) { lotStep = lotStep; Touch(); }
    void SetMarginRate(double marginRate) { marginRate = marginRate; Touch(); }
    void SetTradable(bool tradable) { isTradable = tradable; Touch(); }
    void SetVisible(bool visible) { isVisible = visible; Touch(); }

    //+------------------------------------------------------------------+
    //| Property Getters                                                 |
    //+------------------------------------------------------------------+

    int GetSerialNumber() const { return serialNumber; }
    string GetAssetName() const { return assetName; }
    string GetNormalizedName() const { return normalizedName; }
    string GetDescription() const { return description; }
    ENUM_MARKET_SYMBOLS GetESymbol() const { return ESymbol; }
    ENUM_ASSET_TYPE GetAssetType() const { return assetType; }
    ENUM_SYMBOL_STATUS GetStatus() const { return status; }
    string GetAssetClass() const { return assetClass; }
    string GetBaseCurrency() const { return baseCurrency; }
    string GetQuoteCurrency() const { return quoteCurrency; }
    double GetPoint() const { return point; }
    double GetTickSize() const { return tickSize; }
    double GetTickValue() const { return tickValue; }
    int GetDigits() const { return digits; }
    double GetContractSize() const { return contractSize; }
    double GetMinLot() const { return minLot; }
    double GetMaxLot() const { return maxLot; }
    double GetLotStep() const { return lotStep; }
    double GetMarginRate() const { return marginRate; }
    datetime GetCreatedTime() const { return createdTime; }
    datetime GetUpdatedTime() const { return updatedTime; }
    bool IsTradable() const { return isTradable; }
    bool IsVisible() const { return isVisible; }

    //+------------------------------------------------------------------+
    //| Enhanced Methods                                                 |
    //+------------------------------------------------------------------+

    // Update timestamp
    void Touch()
    {
        updatedTime = TimeCurrent();
    }

    // Check if symbol is valid for trading
    bool IsValidForTrading() const
    {
        return (status == SYMBOL_STATUS_ACTIVE && isTradable && assetType != ASSET_TYPE_UNKNOWN && StringLen(assetName) > 0);
    }

    // Get margin requirement for given volume
    double GetMarginRequirement(double volume) const
    {
        return (contractSize * volume * marginRate);
    }

    // Get pip value for given volume
    double GetPipValue(double volume) const
    {
        return (tickValue * volume);
    }

    // Get point value for given volume
    double GetPointValue(double volume) const
    {
        return (point * volume);
    }

    // Check if symbol is suspended
    bool IsSuspended() const
    {
        return (status == SYMBOL_STATUS_SUSPENDED);
    }

    // Check if symbol is expired
    bool IsExpired() const
    {
        return (status == SYMBOL_STATUS_EXPIRED);
    }

    // Get symbol age in seconds
    int GetAgeInSeconds() const
    {
        return (int)(TimeCurrent() - createdTime);
    }

    // Get time since last update in seconds
    int GetTimeSinceUpdate() const
    {
        return (int)(TimeCurrent() - updatedTime);
    }

    // Copy from another asset
    void CopyFrom(const CFinancialAsset* other)
    {
        if(other == NULL) return;

        serialNumber = other.GetSerialNumber();
        assetName = other.GetAssetName();
        normalizedName = other.GetNormalizedName();
        description = other.GetDescription();
        ESymbol = other.GetESymbol();
        assetType = other.GetAssetType();
        status = other.GetStatus();
        assetClass = other.GetAssetClass();
        baseCurrency = other.GetBaseCurrency();
        quoteCurrency = other.GetQuoteCurrency();
        point = other.GetPoint();
        tickSize = other.GetTickSize();
        tickValue = other.GetTickValue();
        digits = other.GetDigits();
        contractSize = other.GetContractSize();
        minLot = other.GetMinLot();
        maxLot = other.GetMaxLot();
        lotStep = other.GetLotStep();
        marginRate = other.GetMarginRate();
        createdTime = other.GetCreatedTime();
        updatedTime = other.GetUpdatedTime();
        isTradable = other.IsTradable();
        isVisible = other.IsVisible();

        Touch();
    }

    //+------------------------------------------------------------------+
    //| Class is designed for public member access (MQL5 compatibility)  |
    //+------------------------------------------------------------------+
};

#endif // __CFINANCIAL_ASSET_V2_MQH__
