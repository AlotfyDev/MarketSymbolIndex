# CIndexer V2.0 - Comprehensive Documentation

## Overview

The **CIndexer V2.0** is a unified financial assets indexing system for MetaTrader 5 that provides comprehensive asset discovery, categorization, search, analytics, and export capabilities. This version combines the best features from both the original CIndexer and CEnhancedIndexer into a single, powerful solution.

## Key Features

### 🚀 **Core Functionality**
- **Asset Discovery**: Automatically discovers and catalogs all available financial instruments
- **Intelligent Categorization**: Classifies assets into 8 categories (FOREX, Stocks, Indices, Commodities, Crypto, ETFs, Futures, Unknown)
- **Multi-Storage Architecture**: Uses HashMaps and Arrays for optimal performance
- **Rich Data Model**: 20+ data points per asset including trading specifications, currency information, and timestamps

### 🔍 **Search & Query**
- **Name-based Search**: Find assets by symbol name
- **Serial-based Search**: Find assets by unique serial number
- **Category-based Search**: Get all assets in a specific category
- **Currency-based Search**: Find assets by base or quote currency

### 📊 **Analytics & Statistics**
- **Detailed Statistics**: Comprehensive asset breakdown and trading status
- **Category Analytics**: Distribution analysis across all asset types
- **Trading Readiness**: Assessment of tradable vs non-tradable assets
- **Performance Metrics**: Memory usage and operational statistics

### 📤 **Export Capabilities**
- **JSON Export**: Full-featured JSON export with schema validation
- **C Struct Export**: Ready-to-use C/C++ struct format
- **Multiple Detail Levels**: Configurable export depth
- **Cross-platform Compatibility**: Standardized data formats

## Quick Start Guide

### Basic Usage

```cpp
// Include the indexer
#include "CIndexer.mqh"

// Create indexer instance
CIndexer indexer;

// Build index with all available symbols
bool success = indexer.BuildIndex(true);

if(success)
{
    Print("Indexer initialized with ", IntegerToString(indexer.GetTotalAssetCount()), " assets");
}
```

### Asset Information Access

```cpp
// Get asset by name
CFinancialAsset* asset = indexer.FindAssetByName("EURUSD");
if(asset != NULL)
{
    Print("Asset: ", asset.GetAssetName());
    Print("Type: ", GetAssetTypeName(asset.GetAssetType()));
    Print("Point: ", DoubleToString(asset.GetPoint(), 5));
    Print("Tradable: ", asset.IsTradable() ? "Yes" : "No");
}
```

### Category Operations

```cpp
// Get all FOREX assets
CArrayObj* forexAssets = indexer.FindAssetsByCategory(ASSET_TYPE_FOREX);
if(forexAssets != NULL)
{
    Print("FOREX assets count: ", IntegerToString(forexAssets.Total()));
    delete forexAssets;
}

// Get category counts
int forexCount = indexer.GetCategoryCount(ASSET_TYPE_FOREX);
int stockCount = indexer.GetCategoryCount(ASSET_TYPE_STOCK);
```

### Search Operations

```cpp
// Search by currency
CArrayObj* usdAssets = indexer.FindAssetsByCurrency("USD", true); // Base currency
CArrayObj* quoteAssets = indexer.FindAssetsByCurrency("USD", false); // Quote currency

// Search by serial number
CFinancialAsset* asset = indexer.FindAssetBySerial(1001);
```

### Export Data

```cpp
// Export to JSON with full details
string jsonData = indexer.ExportToJSON(true);

// Export to C struct format
string cStructData = indexer.ExportToCStruct();

// Export to file (if file operations are implemented)
bool fileSuccess = indexer.ExportToDestination(EXPORT_DESTINATION_FILE, jsonData);
```

## API Reference

### Constructor

```cpp
CIndexer(bool useLightIndex = false)
```

**Parameters:**
- `useLightIndex`: Enable high-performance LightIndex mode (currently disabled)

### Core Methods

#### Index Building
```cpp
bool BuildIndex(bool includeAllSymbols = true)
```
Builds the asset index from MT5 market symbols.

**Parameters:**
- `includeAllSymbols`: Include all available symbols (true) or only selected symbols (false)

**Returns:**
- `true` if successful, `false` otherwise

#### Asset Discovery
```cpp
CFinancialAsset* FindAssetByName(string name)
CFinancialAsset* FindAssetBySerial(int serial)
```

**Parameters:**
- `name`: Symbol name (e.g., "EURUSD")
- `serial`: Unique serial number

**Returns:**
- Pointer to CFinancialAsset object or NULL if not found

#### Category Operations
```cpp
CArrayObj* FindAssetsByCategory(ENUM_ASSET_TYPE category)
int GetCategoryCount(ENUM_ASSET_TYPE category)
```

**Parameters:**
- `category`: Asset category enum value

**Returns:**
- Array of assets in category (remember to delete) or count

#### Currency Operations
```cpp
CArrayObj* FindAssetsByCurrency(string currency, bool searchBase = true)
```

**Parameters:**
- `currency`: Currency code (e.g., "USD", "EUR")
- `searchBase`: Search in base currency (true) or quote currency (false)

**Returns:**
- Array of matching assets (remember to delete)

### Analytics Methods

#### Statistics
```cpp
void PrintDetailedStatistics()
```

Prints comprehensive statistics including:
- Total asset count
- Category breakdown
- Trading status
- Storage details

#### Asset Information
```cpp
// Asset properties
string GetAssetName()
ENUM_ASSET_TYPE GetAssetType()
double GetPoint()
double GetContractSize()
bool IsTradable()

// Trading specifications
double GetMinLot()
double GetMaxLot()
double GetMarginRate()
int GetDigits()

// Currency information
string GetBaseCurrency()
string GetQuoteCurrency()

// Timestamps
datetime GetCreatedTime()
datetime GetUpdatedTime()
```

### Export Methods

#### JSON Export
```cpp
string ExportToJSON(bool includeDetails = true)
```

**Parameters:**
- `includeDetails`: Include comprehensive trading specifications

**Returns:**
- JSON string with complete asset data

#### C Struct Export
```cpp
string ExportToCStruct()
```

**Returns:**
- C/C++ compatible struct definition and data

#### Destination Export
```cpp
bool ExportToDestination(ENUM_EXPORT_DESTINATION destination, string& result)
```

**Parameters:**
- `destination`: Export target (FILE, DATABASE, WEBSOCKET, MEMORY)
- `result`: Output data

## Asset Categories

The indexer automatically categorizes assets into 8 types:

| Category | Description | Examples |
|----------|-------------|----------|
| **FOREX** | Currency pairs | EURUSD, GBPUSD, USDJPY |
| **STOCK** | Individual stocks | AAPL, MSFT, GOOGL |
| **INDEX** | Market indices | SPX500, NASDAQ, FTSE100 |
| **COMMODITY** | Raw materials | XAUUSD, XAGUSD, OIL |
| **CRYPTO** | Cryptocurrencies | BTCUSD, ETHUSD, XRPUSD |
| **ETF** | Exchange-traded funds | SPY, QQQ, VOO |
| **FUTURES** | Futures contracts | ES, NQ, YM |
| **UNKNOWN** | Uncategorized | Exotic instruments |

## Data Model

### CFinancialAsset Properties

Each asset contains 20+ data points:

#### Identification
- `serialNumber`: Unique sequential identifier
- `assetName`: Original symbol name
- `normalizedName`: Enum-friendly normalized name
- `description`: Market description

#### Classification
- `ESymbol`: Corresponding enum value
- `assetType`: Asset category
- `status`: Current status (ACTIVE, SUSPENDED, EXPIRED)
- `assetClass`: Specific asset class details

#### Trading Specifications
- `point`: Minimum price change
- `tickSize`: Minimum volume change
- `tickValue`: Value of one tick
- `digits`: Decimal places
- `contractSize`: Lot size
- `minLot`/`maxLot`: Volume limits
- `lotStep`: Volume increment
- `marginRate`: Margin requirement

#### Currency Information
- `baseCurrency`: Base currency
- `quoteCurrency`: Quote currency

#### Status & Timestamps
- `isTradable`: Trading availability
- `isVisible`: Market visibility
- `createdTime`: Discovery timestamp
- `updatedTime`: Last update timestamp

## Performance Characteristics

### Time Complexity
- **Asset Lookup**: O(1) - HashMap-based
- **Category Operations**: O(1) for count, O(n) for enumeration
- **Search Operations**: O(1) average case
- **Memory Operations**: O(1) for add/remove

### Memory Usage
- **Per Asset**: ~256 bytes (CFinancialAsset object)
- **HashMap Overhead**: ~32 bytes per entry
- **Array Storage**: Dynamic CArrayObj containers
- **Total Overhead**: ~25-30% vs pure struct storage

### Recommended Usage Patterns
- **Frequent Access**: Use serial numbers for fastest lookup
- **Category Analysis**: Cache results for repeated queries
- **Large Datasets**: Consider memory usage for 5000+ symbols
- **Export Operations**: Use appropriate detail level for your needs

## Best Practices

### Memory Management
```cpp
// Always clean up dynamically allocated arrays
CArrayObj* assets = indexer.FindAssetsByCategory(ASSET_TYPE_FOREX);
if(assets != NULL)
{
    // Use the assets
    int count = assets.Total();
    // ... process assets ...

    // Clean up
    delete assets;
}
```

### Error Handling
```cpp
// Check for NULL returns
CFinancialAsset* asset = indexer.FindAssetByName("INVALID_SYMBOL");
if(asset == NULL)
{
    Print("Asset not found");
    return;
}

// Validate asset data
if(!asset.IsValidForTrading())
{
    Print("Asset not available for trading");
}
```

### Performance Optimization
```cpp
// Cache frequently accessed data
static CArrayObj* forexAssets = NULL;
if(forexAssets == NULL)
{
    forexAssets = indexer.FindAssetsByCategory(ASSET_TYPE_FOREX);
}

// Use cached data for multiple operations
int count = forexAssets.Total();
```

## Testing

### Running the Test Suite
1. Compile `CIndexer_Tests.mq5`
2. Run in MetaTrader 5 Strategy Tester
3. Review test results in Journal tab
4. All tests should pass for proper functionality

### Running Performance Tests
1. Compile `CIndexer_PerformanceTest.mq5`
2. Run in MetaTrader 5 Strategy Tester
3. Monitor performance metrics in Journal
4. Adjust iteration counts based on your system

### Example Usage
1. Compile `CIndexer_Examples.mq5`
2. Run in MetaTrader 5 Strategy Tester
3. Follow the step-by-step examples in Journal
4. Modify examples for your specific use case

## Troubleshooting

### Common Issues

**Problem**: Indexer fails to initialize
```cpp
// Solution: Check market connectivity
bool success = indexer.BuildIndex(false); // Start with selected symbols only
```

**Problem**: Asset not found
```cpp
// Solution: Verify symbol name and check if it's available in Market Watch
string symbolName = SymbolName(0, true); // Get first available symbol
CFinancialAsset* asset = indexer.FindAssetByName(symbolName);
```

**Problem**: Memory usage too high
```cpp
// Solution: Use selective indexing
bool success = indexer.BuildIndex(false); // Only selected symbols
// Or clean up periodically
indexer.Clear();
```

### Debug Information
```cpp
// Enable detailed logging
indexer.PrintDetailedStatistics();

// Check asset validity
if(asset.IsValidForTrading())
{
    // Asset is ready for use
}
```

## Migration from V1

### From Original CIndexer
- **Asset Access**: Use `FindAssetByName()` instead of direct array access
- **Serial Numbers**: Start from 1001 (not 0)
- **Category Info**: Use `GetAssetType()` method
- **Export**: Use new JSON/C struct export methods

### From CEnhancedIndexer
- **Unified API**: Single class provides all functionality
- **Asset Model**: Enhanced CFinancialAsset with more data points
- **Search**: Consistent HashMap-based search across all operations
- **Export**: Standardized export formats

## Version History

### V2.0 Features
- ✅ **Unified Architecture**: Single class for all operations
- ✅ **Enhanced Data Model**: 20+ data points per asset
- ✅ **Advanced Categorization**: 8 asset categories with intelligent detection
- ✅ **Flexible Search**: Multiple search methods with O(1) performance
- ✅ **Comprehensive Export**: JSON and C struct formats
- ✅ **Rich Analytics**: Detailed statistics and performance metrics
- ✅ **Memory Optimization**: Efficient storage and cleanup
- ✅ **Future-Ready**: Extensible architecture for new features

## Support and Contributing

For issues, feature requests, or contributions:
1. Review existing documentation
2. Check test files for usage examples
3. Test with your specific symbol set
4. Provide detailed error descriptions

## License

Copyright © 2023, MetaQuotes Ltd.
This software is provided "as is" without warranty of any kind.

---

*This documentation covers CIndexer V2.0. For V1 documentation, see legacy files.*