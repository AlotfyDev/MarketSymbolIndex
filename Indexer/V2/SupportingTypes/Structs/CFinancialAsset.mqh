#ifndef __CFINANCIAL_ASSET_V2_MQH__
#define __CFINANCIAL_ASSET_V2_MQH__

//+------------------------------------------------------------------+
//| Enhanced Financial Asset Class V2.0 (Rich Data Model)           |
//+------------------------------------------------------------------+

// Basic MQL5 includes for standard functions
#include <Object.mqh>
#include "../Enums/ENUM_MARKET_SYMBOLS.mqh"
#include "../Enums/ENUM_ASSET_TYPE.mqh"
#include "../Enums/ENUM_SYMBOL_STATUS.mqh"

//+------------------------------------------------------------------+
//| Enhanced Financial Asset Class with Rich Data Model             |
//+------------------------------------------------------------------+
// This class combines the best of both V1 (SFinancialAsset) and
// EnhancedMarketSymbol with 20+ data points for comprehensive asset management
// Converted from struct to class for better compatibility and functionality
class CFinancialAsset : public CObject
{
private:
    // Internal data storage
    int m_serialNumber;              // Unique sequential identifier
    string m_assetName;              // Original symbol name (e.g., "EURUSD")
    string m_normalizedName;         // Normalized enum-friendly name (e.g., "SYMBOL_EURUSD")
    string m_description;            // Symbol description from market info

    // Classification (Enhanced from V1)
    ENUM_MARKET_SYMBOLS m_ESymbol;   // Corresponding enum value
    ENUM_ASSET_TYPE m_assetType;     // Asset classification
    ENUM_SYMBOL_STATUS m_status;     // Current symbol status (NEW in V2)
    string m_assetClass;             // Specific asset class details (NEW in V2)

    // Currency Information (Enhanced from V1)
    string m_baseCurrency;           // Base currency (e.g., "EUR" in EURUSD)
    string m_quoteCurrency;          // Quote currency (e.g., "USD" in EURUSD)

    // Trading Specifications (NEW comprehensive data in V2)
    double m_point;                  // Point value (minimum price change)
    double m_tickSize;               // Tick size (minimum volume change)
    double m_tickValue;              // Value of one tick
    int m_digits;                    // Number of decimal places
    double m_contractSize;            // Size of one contract/lot
    double m_minLot;                 // Minimum lot size
    double m_maxLot;                 // Maximum lot size
    double m_lotStep;                // Lot size increment step
    double m_marginRate;             // Margin requirement rate

    // Timestamps (Enhanced from V1)
    datetime m_createdTime;          // When symbol was first discovered
    datetime m_updatedTime;          // Last update timestamp

    // Status Flags (Enhanced from V1)
    bool m_isTradable;               // Symbol is available for trading
    bool m_isVisible;                // Symbol is visible in Market Watch

public:
    // Backward compatibility public access (like struct)
    int serialNumber;                // Unique sequential identifier
    string assetName;                // Original symbol name
    string normalizedName;           // Normalized enum-friendly name
    string description;              // Symbol description
    ENUM_MARKET_SYMBOLS ESymbol;     // Corresponding enum value
    ENUM_ASSET_TYPE assetType;       // Asset classification
    ENUM_SYMBOL_STATUS status;       // Current symbol status
    string assetClass;               // Specific asset class details
    string baseCurrency;             // Base currency
    string quoteCurrency;            // Quote currency
    double point;                    // Point value
    double tickSize;                 // Tick size
    double tickValue;                // Value of one tick
    int digits;                      // Number of decimal places
    double contractSize;              // Size of one contract/lot
    double minLot;                   // Minimum lot size
    double maxLot;                   // Maximum lot size
    double lotStep;                  // Lot size increment step
    double marginRate;               // Margin requirement rate
    datetime createdTime;            // Creation timestamp
    datetime updatedTime;            // Last update timestamp
    bool isTradable;                 // Trading availability
    bool isVisible;                  // Visibility status

    //+------------------------------------------------------------------+
    //| Constructor                                                      |
    //+------------------------------------------------------------------+
    CFinancialAsset()
    {
        m_serialNumber = 0;
        m_assetType = ASSET_TYPE_UNKNOWN;
        m_status = SYMBOL_STATUS_ACTIVE;  // Default to active
        m_point = 0.0;
        m_tickSize = 0.0;
        m_tickValue = 0.0;
        m_digits = 2;
        m_contractSize = 1.0;
        m_minLot = 0.01;
        m_maxLot = 100.0;
        m_lotStep = 0.01;
        m_marginRate = 1.0;
        m_createdTime = TimeCurrent();
        m_updatedTime = TimeCurrent();
        m_isTradable = true;
        m_isVisible = true;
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

    void SetSerialNumber(int serial) { m_serialNumber = serial; Touch(); }
    void SetAssetName(string name) { m_assetName = name; Touch(); }
    void SetNormalizedName(string name) { m_normalizedName = name; Touch(); }
    void SetDescription(string desc) { m_description = desc; Touch(); }
    void SetESymbol(ENUM_MARKET_SYMBOLS symbol) { m_ESymbol = symbol; Touch(); }
    void SetAssetType(ENUM_ASSET_TYPE type) { m_assetType = type; Touch(); }
    void SetStatus(ENUM_SYMBOL_STATUS status) { m_status = status; Touch(); }
    void SetAssetClass(string assetClass) { m_assetClass = assetClass; Touch(); }
    void SetBaseCurrency(string currency) { m_baseCurrency = currency; Touch(); }
    void SetQuoteCurrency(string currency) { m_quoteCurrency = currency; Touch(); }
    void SetPoint(double point) { m_point = point; Touch(); }
    void SetTickSize(double tickSize) { m_tickSize = tickSize; Touch(); }
    void SetTickValue(double tickValue) { m_tickValue = tickValue; Touch(); }
    void SetDigits(int digits) { m_digits = digits; Touch(); }
    void SetContractSize(double size) { m_contractSize = size; Touch(); }
    void SetMinLot(double minLot) { m_minLot = minLot; Touch(); }
    void SetMaxLot(double maxLot) { m_maxLot = maxLot; Touch(); }
    void SetLotStep(double lotStep) { m_lotStep = lotStep; Touch(); }
    void SetMarginRate(double marginRate) { m_marginRate = marginRate; Touch(); }
    void SetTradable(bool tradable) { m_isTradable = tradable; Touch(); }
    void SetVisible(bool visible) { m_isVisible = visible; Touch(); }

    //+------------------------------------------------------------------+
    //| Property Getters                                                 |
    //+------------------------------------------------------------------+

    int GetSerialNumber() const { return m_serialNumber; }
    string GetAssetName() const { return m_assetName; }
    string GetNormalizedName() const { return m_normalizedName; }
    string GetDescription() const { return m_description; }
    ENUM_MARKET_SYMBOLS GetESymbol() const { return m_ESymbol; }
    ENUM_ASSET_TYPE GetAssetType() const { return m_assetType; }
    ENUM_SYMBOL_STATUS GetStatus() const { return m_status; }
    string GetAssetClass() const { return m_assetClass; }
    string GetBaseCurrency() const { return m_baseCurrency; }
    string GetQuoteCurrency() const { return m_quoteCurrency; }
    double GetPoint() const { return m_point; }
    double GetTickSize() const { return m_tickSize; }
    double GetTickValue() const { return m_tickValue; }
    int GetDigits() const { return m_digits; }
    double GetContractSize() const { return m_contractSize; }
    double GetMinLot() const { return m_minLot; }
    double GetMaxLot() const { return m_maxLot; }
    double GetLotStep() const { return m_lotStep; }
    double GetMarginRate() const { return m_marginRate; }
    datetime GetCreatedTime() const { return m_createdTime; }
    datetime GetUpdatedTime() const { return m_updatedTime; }
    bool IsTradable() const { return m_isTradable; }
    bool IsVisible() const { return m_isVisible; }

    //+------------------------------------------------------------------+
    //| Enhanced Methods                                                 |
    //+------------------------------------------------------------------+

    // Update timestamp
    void Touch()
    {
        m_updatedTime = TimeCurrent();
    }

    // Check if symbol is valid for trading
    bool IsValidForTrading() const
    {
        return (m_status == SYMBOL_STATUS_ACTIVE && m_isTradable && m_assetType != ASSET_TYPE_UNKNOWN && StringLen(m_assetName) > 0);
    }

    // Get margin requirement for given volume
    double GetMarginRequirement(double volume) const
    {
        return (m_contractSize * volume * m_marginRate);
    }

    // Get pip value for given volume
    double GetPipValue(double volume) const
    {
        return (m_tickValue * volume);
    }

    // Get point value for given volume
    double GetPointValue(double volume) const
    {
        return (m_point * volume);
    }

    // Check if symbol is suspended
    bool IsSuspended() const
    {
        return (m_status == SYMBOL_STATUS_SUSPENDED);
    }

    // Check if symbol is expired
    bool IsExpired() const
    {
        return (m_status == SYMBOL_STATUS_EXPIRED);
    }

    // Get symbol age in seconds
    int GetAgeInSeconds() const
    {
        return (int)(TimeCurrent() - m_createdTime);
    }

    // Get time since last update in seconds
    int GetTimeSinceUpdate() const
    {
        return (int)(TimeCurrent() - m_updatedTime);
    }

    // Copy from another asset
    void CopyFrom(const CFinancialAsset* other)
    {
        if(other == NULL) return;

        m_serialNumber = other.GetSerialNumber();
        m_assetName = other.GetAssetName();
        m_normalizedName = other.GetNormalizedName();
        m_description = other.GetDescription();
        m_ESymbol = other.GetESymbol();
        m_assetType = other.GetAssetType();
        m_status = other.GetStatus();
        m_assetClass = other.GetAssetClass();
        m_baseCurrency = other.GetBaseCurrency();
        m_quoteCurrency = other.GetQuoteCurrency();
        m_point = other.GetPoint();
        m_tickSize = other.GetTickSize();
        m_tickValue = other.GetTickValue();
        m_digits = other.GetDigits();
        m_contractSize = other.GetContractSize();
        m_minLot = other.GetMinLot();
        m_maxLot = other.GetMaxLot();
        m_lotStep = other.GetLotStep();
        m_marginRate = other.GetMarginRate();
        m_createdTime = other.GetCreatedTime();
        m_updatedTime = other.GetUpdatedTime();
        m_isTradable = other.IsTradable();
        m_isVisible = other.IsVisible();

        Touch();
    }

    //+------------------------------------------------------------------+
    //| Backward Compatibility Properties (for struct-like access)      |
    //+------------------------------------------------------------------+

    // These properties provide backward compatibility with struct usage
    // Note: These cannot be used in class methods, only in calling code

    // For reading data (use Get methods instead in class context)
    // For writing data (use Set methods instead in class context)
};

#endif // __CFINANCIAL_ASSET_V2_MQH__
