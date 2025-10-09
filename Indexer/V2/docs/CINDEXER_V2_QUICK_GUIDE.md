# CIndexer V2.0 - Quick Start Guide

## 🚀 Quick Start

```cpp
// 1. Include the indexer
#include "CIndexer.mqh"

// 2. Create indexer instance
CIndexer indexer;

// 3. Build index
indexer.BuildIndex(true);

// 4. Use the indexer
CFinancialAsset* asset = indexer.FindAssetByName("EURUSD");
if(asset != NULL)
{
    Print("EURUSD Point: ", DoubleToString(asset.GetPoint(), 5));
}
```

## 🔍 Search & Find

### Find by Name
```cpp
CFinancialAsset* asset = indexer.FindAssetByName("EURUSD");
```

### Find by Serial
```cpp
CFinancialAsset* asset = indexer.FindAssetBySerial(1001);
```

### Find by Category
```cpp
CArrayObj* forexAssets = indexer.FindAssetsByCategory(ASSET_TYPE_FOREX);
int count = forexAssets.Total();
delete forexAssets;
```

### Find by Currency
```cpp
CArrayObj* usdAssets = indexer.FindAssetsByCurrency("USD", true); // Base currency
delete usdAssets;
```

## 📊 Analytics

### Get Statistics
```cpp
indexer.PrintDetailedStatistics();
```

### Category Counts
```cpp
int forexCount = indexer.GetCategoryCount(ASSET_TYPE_FOREX);
int totalAssets = indexer.GetTotalAssetCount();
```

### Asset Information
```cpp
if(asset != NULL)
{
    Print("Name: ", asset.GetAssetName());
    Print("Type: ", asset.GetAssetType());
    Print("Point: ", asset.GetPoint());
    Print("Tradable: ", asset.IsTradable());
}
```

## 📤 Export Data

### JSON Export
```cpp
string jsonData = indexer.ExportToJSON(true); // Full details
```

### C Struct Export
```cpp
string cData = indexer.ExportToCStruct(); // C/C++ compatible
```

## 🏷️ Asset Categories

| Type | Enum | Examples |
|------|------|----------|
| FOREX | ASSET_TYPE_FOREX | EURUSD, GBPUSD |
| STOCK | ASSET_TYPE_STOCK | AAPL, MSFT |
| INDEX | ASSET_TYPE_INDEX | SPX500, NASDAQ |
| COMMODITY | ASSET_TYPE_COMMODITY | XAUUSD, OIL |
| CRYPTO | ASSET_TYPE_CRYPTO | BTCUSD, ETHUSD |
| ETF | ASSET_TYPE_ETF | SPY, QQQ |
| FUTURES | ASSET_TYPE_FUTURES | ES, NQ |
| UNKNOWN | ASSET_TYPE_UNKNOWN | Exotic instruments |

## ⚡ Performance Tips

- **Fastest Access**: Use serial numbers (`FindAssetBySerial()`)
- **Category Operations**: Cache results for repeated access
- **Memory Management**: Delete CArrayObj results when done
- **Large Datasets**: Consider selective indexing for better performance

## 🧪 Testing

### Run Examples
```bash
# Compile and run in MetaEditor Strategy Tester
CIndexer_Examples.mq5    # Basic usage examples
CIndexer_Tests.mq5       # Comprehensive test suite
CIndexer_PerformanceTest.mq5 # Performance benchmarks
```

### Test Results
- **Examples**: Step-by-step usage demonstrations
- **Tests**: Validates all functionality with assertions
- **Performance**: Measures speed and memory usage

## 🔧 Common Patterns

### Process All Assets
```cpp
for(int i = 0; i < indexer.GetTotalAssetCount(); i++)
{
    CFinancialAsset* asset = indexer.FindAssetBySerial(1001 + i);
    if(asset != NULL && asset.IsTradable())
    {
        // Process tradable asset
        string name = asset.GetAssetName();
        double point = asset.GetPoint();
    }
}
```

### Category Analysis
```cpp
ENUM_ASSET_TYPE categories[] = {ASSET_TYPE_FOREX, ASSET_TYPE_STOCK, ASSET_TYPE_CRYPTO};
for(int i = 0; i < ArraySize(categories); i++)
{
    CArrayObj* assets = indexer.FindAssetsByCategory(categories[i]);
    if(assets != NULL)
    {
        Print("Category ", GetAssetTypeName(categories[i]), ": ", assets.Total(), " assets");
        delete assets;
    }
}
```

### Export and Save
```cpp
string jsonData = indexer.ExportToJSON(true);
if(StringLen(jsonData) > 0)
{
    // Save to file (implement file writing as needed)
    Print("Export successful: ", IntegerToString(StringLen(jsonData)), " characters");
}
```

## 📚 Documentation

- **Full Documentation**: `CINDEXER_V2_DOCUMENTATION.md`
- **API Reference**: Complete method documentation
- **Examples**: `CIndexer_Examples.mq5`
- **Tests**: `CIndexer_Tests.mq5`
- **Performance**: `CIndexer_PerformanceTest.mq5`

## 🆘 Troubleshooting

**Q: Indexer fails to initialize**
A: Check market connectivity and try `BuildIndex(false)` for selected symbols only

**Q: Asset not found**
A: Verify symbol name exists in Market Watch and is available

**Q: Memory usage high**
A: Use selective indexing and clean up CArrayObj results

**Q: Export fails**
A: Check JSON library installation and file write permissions

## 🎯 Next Steps

1. **Test the Examples**: Run `CIndexer_Examples.mq5` to see all features
2. **Run Tests**: Execute `CIndexer_Tests.mq5` to validate functionality
3. **Performance Test**: Use `CIndexer_PerformanceTest.mq5` for optimization
4. **Customize**: Modify examples for your specific trading strategy
5. **Integrate**: Add CIndexer to your existing trading systems

---

*Ready to use! The CIndexer V2.0 provides enterprise-grade asset management for MetaTrader 5.*