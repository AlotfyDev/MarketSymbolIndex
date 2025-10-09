#ifndef __ENHANCED_MARKET_SYMBOL_MQH__
#define __ENHANCED_MARKET_SYMBOL_MQH__

//+------------------------------------------------------------------+
//| Includes                                                         |
//+------------------------------------------------------------------+
#include <Object.mqh>
#include "../Enums/ENUM_SYMBOL_CATEGORY.mqh"

//+------------------------------------------------------------------+
//| Symbol Status Enumeration                                        |
//+------------------------------------------------------------------+
enum ENUM_SYMBOL_STATUS {
    SYMBOL_STATUS_ACTIVE = 0,     // Symbol is active and tradable
    SYMBOL_STATUS_SUSPENDED = 1,  // Symbol is temporarily suspended
    SYMBOL_STATUS_CLOSED = 2,     // Symbol is permanently closed
    SYMBOL_STATUS_EXPIRED = 3     // Symbol has expired (futures, options)
};

//+------------------------------------------------------------------+
//| Enhanced Market Symbol Structure                                 |
//+------------------------------------------------------------------+
struct EnhancedMarketSymbol {
    // Basic Information
    int serialNumber;           // Unique sequential identifier
    string name;                // Original symbol name (e.g., "EURUSD")
    string normalizedName;      // Normalized enum-friendly name (e.g., "SYMBOL_EURUSD")
    string description;         // Symbol description from market info

    // Classification
    ENUM_SYMBOL_CATEGORY category; // Asset category (FOREX, CRYPTO, etc.)
    ENUM_SYMBOL_STATUS status;    // Current symbol status
    string assetClass;           // Specific asset class details

    // Currency Information
    string baseCurrency;         // Base currency (e.g., "EUR" in EURUSD)
    string quoteCurrency;        // Quote currency (e.g., "USD" in EURUSD)

    // Trading Specifications
    double point;                // Point value (minimum price change)
    double tickSize;             // Tick size (minimum volume change)
    double tickValue;            // Value of one tick
    int digits;                  // Number of decimal places
    double contractSize;         // Size of one contract/lot
    double minLot;               // Minimum lot size
    double maxLot;               // Maximum lot size
    double lotStep;              // Lot size increment step
    double marginRate;           // Margin requirement rate

    // Timestamps
    datetime createdTime;        // When symbol was first discovered
    datetime updatedTime;        // Last update timestamp

    // Status Flags
    bool isTradable;             // Symbol is available for trading
    bool isVisible;              // Symbol is visible in Market Watch

    // Constructor
    void EnhancedMarketSymbol() {
        serialNumber = 0;
        category = SYMBOL_CATEGORY_UNKNOWN;
        status = SYMBOL_STATUS_ACTIVE;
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

    // Copy Constructor
    void CopyFrom(const EnhancedMarketSymbol& other) {
        serialNumber = other.serialNumber;
        name = other.name;
        normalizedName = other.normalizedName;
        description = other.description;
        category = other.category;
        status = other.status;
        assetClass = other.assetClass;
        baseCurrency = other.baseCurrency;
        quoteCurrency = other.quoteCurrency;
        point = other.point;
        tickSize = other.tickSize;
        tickValue = other.tickValue;
        digits = other.digits;
        contractSize = other.contractSize;
        minLot = other.minLot;
        maxLot = other.maxLot;
        lotStep = other.lotStep;
        marginRate = other.marginRate;
        createdTime = other.createdTime;
        updatedTime = other.updatedTime;
        isTradable = other.isTradable;
        isVisible = other.isVisible;
    }

    // Update timestamp
    void Touch() {
        updatedTime = TimeCurrent();
    }

    // Check if symbol is valid for trading
    bool IsValidForTrading() {
        return (status == SYMBOL_STATUS_ACTIVE && isTradable && StringLen(name) > 0);
    }

    // Get margin requirement for given volume
    double GetMarginRequirement(double volume) {
        return (contractSize * volume * marginRate);
    }

    // Get pip value for given volume
    double GetPipValue(double volume) {
        return (tickValue * volume);
    }
};

#endif // __ENHANCED_MARKET_SYMBOL_MQH__