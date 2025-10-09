# CLightIndex API Reference

## 📚 Core Classes

### CLightAssetRecord

**Purpose**: Minimal data structure for symbol↔enum pairing
**Memory**: ~32 bytes per record

#### Public Methods

##### `ENUM_MARKET_SYMBOLS EnumValue()`
- **Returns**: The enum constant for this symbol
- **Example**: `ENUM_MARKET_SYMBOLS symbol = record.EnumValue();`

##### `string SymbolName()`
- **Returns**: The MT5 symbol name string
- **Example**: `string name = record.SymbolName();`

---

### CLightIndexer

**Purpose**: Main indexer class providing fast bidirectional symbol translation
**Initialization**: Requires `BuildIndex()` call before use

#### Constructor & Initialization

##### `CLightIndexer()`
- **Description**: Default constructor
- **Example**: `CLightIndexer indexer();`

##### `bool BuildIndex(bool includeAllSymbols = true)`
- **Description**: Constructs the index from MT5 symbol enumeration
- **Parameters**:
  - `includeAllSymbols`: Include symbols not selected in Market Watch (default: true)
- **Returns**: true if successful, false otherwise
- **Example**: `indexer.BuildIndex();`

##### `bool IsInitialized()`
- **Description**: Check if indexer has been built
- **Returns**: true if index is ready for use
- **Example**: `if(indexer.IsInitialized()) { /* use indexer */ }`

#### Symbol Translation Methods

##### `ENUM_MARKET_SYMBOLS GetSymbolEnum(string symbol)`
- **Description**: Convert symbol name to enum value
- **Parameters**: `symbol` - MT5 symbol name (e.g., "EURUSD")
- **Returns**: Corresponding enum value or -1 if not found
- **Time Complexity**: O(1) average case
- **Example**:
```mql
ENUM_MARKET_SYMBOLS symbol = indexer.GetSymbolEnum("EURUSD");
if(symbol != -1) {
    // Use enum value
}
```

##### `string GetSymbolName(ENUM_MARKET_SYMBOLS enumSymbol)`
- **Description**: Convert enum value to symbol name
- **Parameters**: `enumSymbol` - Enum constant
- **Returns**: Symbol name string or empty string if invalid
- **Time Complexity**: O(1) average case
- **Example**:
```mql
string symbol = indexer.GetSymbolName(SYMBOL_EURUSD);
if(symbol != "") {
    SymbolInfoTick(symbol, tick);
}
```

#### Validation Methods

##### `bool IsValidSymbol(string symbol)`
- **Description**: Check if symbol exists in index
- **Parameters**: `symbol` - Symbol name to validate
- **Returns**: true if symbol is valid
- **Example**: `if(indexer.IsValidSymbol("EURUSD")) { /* process */ }`

##### `bool IsValidEnum(ENUM_MARKET_SYMBOLS enumSymbol)`
- **Description**: Check if enum value is valid
- **Parameters**: `enumSymbol` - Enum value to validate
- **Returns**: true if enum is valid
- **Example**: `if(indexer.IsValidEnum(SYMBOL_EURUSD)) { /* process */ }`

#### Analytics Methods

##### `void PrintStatistics()`
- **Description**: Print index statistics to terminal
- **Output**:
  - Total symbols indexed
  - Memory usage estimate
  - Lookup performance metrics
  - Initialization status
- **Example**: `indexer.PrintStatistics();`

##### `int GetSymbolCount()`
- **Description**: Get total number of indexed symbols
- **Returns**: Number of symbols in index
- **Example**: `int count = indexer.GetSymbolCount();`

---

### CLightIndexerBuilder

**Purpose**: Automated construction utility for CLightIndexer
**Usage**: Typically used internally by CLightIndexer::BuildIndex()

#### Constructor & Configuration

##### `CLightIndexerBuilder(CLightIndexer* indexer)`
- **Description**: Constructor taking target indexer reference
- **Parameters**: `indexer` - Reference to indexer to populate
- **Example**: `CLightIndexerBuilder builder(GetPointer(indexer));`

##### `void SetStartingEnumValue(int startValue)`
- **Description**: Configure starting enum value for generation
- **Parameters**: `startValue` - Starting enum value (default: 1000)
- **Example**: `builder.SetStartingEnumValue(2000);`

#### Construction Methods

##### `bool BuildFromMT5Symbols()`
- **Description**: Build index from MT5 SymbolsTotal() enumeration
- **Returns**: true if successful
- **Process**:
  1. Get total symbol count
  2. Enumerate each symbol
  3. Validate symbol accessibility
  4. Create records and add to indexer
- **Example**:
```mql
CLightIndexerBuilder builder(indexer);
if(builder.BuildFromMT5Symbols()) {
    Print("Index built successfully");
}
```

##### `bool BuildFromCustomList(string& symbols[])`
- **Description**: Build index from custom symbol array
- **Parameters**: `symbols` - Array of symbol names to include
- **Returns**: true if successful
- **Example**:
```mql
string mySymbols[] = {"EURUSD", "GBPUSD", "USDJPY"};
CLightIndexerBuilder builder(indexer);
builder.BuildFromCustomList(mySymbols);
```

#### Validation Methods

##### `bool ValidateSymbol(string symbol)`
- **Description**: Check if symbol is accessible and tradable
- **Parameters**: `symbol` - Symbol name to validate
- **Returns**: true if symbol can be used
- **Checks**:
  - Symbol exists in terminal
  - Symbol is visible/selectable
  - Symbol has valid properties
- **Example**: `if(builder.ValidateSymbol("EURUSD")) { /* include */ }`

## 🔗 MT5 API Integration Methods

### SymbolInfo Integration

#### `bool GetLatestTick(ENUM_MARKET_SYMBOLS symbol, MqlTick& tick)`
- **Description**: Get latest tick data using enum (convenience wrapper)
- **Parameters**:
  - `symbol` - Symbol enum value
  - `tick` - Reference to tick structure to fill
- **Returns**: true if successful
- **Example**:
```mql
MqlTick tick;
if(indexer.GetLatestTick(SYMBOL_EURUSD, tick)) {
    double price = tick.bid;
}
```

#### `double GetBidPrice(ENUM_MARKET_SYMBOLS symbol)`
- **Description**: Get current bid price
- **Returns**: Bid price or 0 if invalid
- **Example**: `double bid = indexer.GetBidPrice(SYMBOL_EURUSD);`

#### `double GetAskPrice(ENUM_MARKET_SYMBOLS symbol)`
- **Description**: Get current ask price
- **Returns**: Ask price or 0 if invalid
- **Example**: `double ask = indexer.GetAskPrice(SYMBOL_EURUSD);`

### OrderSend Integration

#### `bool SendMarketOrder(ENUM_MARKET_SYMBOLS symbol, ORDER_TYPE type, double volume, double price = 0)`
- **Description**: Send market order using enum
- **Parameters**:
  - `symbol` - Symbol enum
  - `type` - Order type (BUY/SELL)
  - `volume` - Order volume
  - `price` - Price (0 for market orders)
- **Returns**: true if order sent successfully
- **Example**:
```mql
if(indexer.SendMarketOrder(SYMBOL_EURUSD, ORDER_TYPE_BUY, 0.1)) {
    Print("Order sent successfully");
}
```

#### `bool SendLimitOrder(ENUM_MARKET_SYMBOLS symbol, ORDER_TYPE type, double volume, double price, double sl = 0, double tp = 0)`
- **Description**: Send limit/pending order
- **Parameters**:
  - `symbol`, `type`, `volume` - Standard order parameters
  - `price` - Order price
  - `sl` - Stop loss price
  - `tp` - Take profit price
- **Returns**: true if order sent
- **Example**:
```mql
double entryPrice = 1.0850;
if(indexer.SendLimitOrder(SYMBOL_EURUSD, ORDER_TYPE_BUY_LIMIT, 0.1, entryPrice, 1.0800, 1.1000)) {
    Print("Limit order placed");
}
```

### Symbol Properties Integration

#### `double GetPointSize(ENUM_MARKET_SYMBOLS symbol)`
- **Description**: Get symbol point size
- **Returns**: Point value or 0 if invalid
- **Example**: `double point = indexer.GetPointSize(SYMBOL_EURUSD);`

#### `int GetDigits(ENUM_MARKET_SYMBOLS symbol)`
- **Description**: Get symbol digits
- **Returns**: Number of decimal places
- **Example**: `int digits = indexer.GetDigits(SYMBOL_EURUSD);`

#### `double GetContractSize(ENUM_MARKET_SYMBOLS symbol)`
- **Description**: Get contract size (lot size)
- **Returns**: Contract size value
- **Example**: `double lotSize = indexer.GetContractSize(SYMBOL_EURUSD);`

## 📊 Error Handling

### Exception Types

#### `INVALID_SYMBOL`
- **Description**: Symbol name not found in index
- **Handling**: Check with `IsValidSymbol()` before operations
- **Example**:
```mql
string unknownSymbol = "UNKNOWN";
if(!indexer.IsValidSymbol(unknownSymbol)) {
    Print("Symbol not found: ", unknownSymbol);
    return;
}
```

#### `INVALID_ENUM`
- **Description**: Enum value not found in index
- **Handling**: Check with `IsValidEnum()` before operations
- **Example**:
```mql
ENUM_MARKET_SYMBOLS invalidEnum = (ENUM_MARKET_SYMBOLS)99999;
if(!indexer.IsValidEnum(invalidEnum)) {
    Print("Invalid enum value");
    return;
}
```

#### `INDEX_NOT_INITIALIZED`
- **Description**: Attempting to use uninitialized index
- **Handling**: Call `BuildIndex()` before using other methods
- **Example**:
```mql
CLightIndexer indexer;
if(!indexer.IsInitialized()) {
    if(!indexer.BuildIndex()) {
        Print("Failed to initialize indexer");
        return;
    }
}
```

## 🔧 Advanced Usage

### Batch Operations

#### `bool GetMultipleTicks(ENUM_MARKET_SYMBOLS& symbols[], MqlTick& ticks[])`
- **Description**: Get tick data for multiple symbols efficiently
- **Parameters**:
  - `symbols` - Array of symbol enums
  - `ticks` - Output array for tick data
- **Returns**: true if all ticks retrieved
- **Example**:
```mql
ENUM_MARKET_SYMBOLS symbols[3] = {SYMBOL_EURUSD, SYMBOL_GBPUSD, SYMBOL_USDJPY};
MqlTick ticks[];
if(indexer.GetMultipleTicks(symbols, ticks)) {
    // Process all ticks at once
    for(int i = 0; i < ArraySize(ticks); i++) {
        ProcessTick(i, ticks[i]);
    }
}
```

### Performance Monitoring

#### `void StartPerformanceMonitoring()`
- **Description**: Enable detailed performance tracking
- **Effects**: Slight performance overhead for detailed metrics
- **Use**: Performance benchmarking and optimization

#### `void PrintPerformanceReport()`
- **Description**: Output detailed performance statistics
- **Includes**:
  - Average lookup times
  - Memory usage
  - Cache hit rates
  - Error statistics

### Thread Safety

**Read Operations**: Thread-safe for concurrent reads
**Write Operations**: Not thread-safe, use external synchronization
**Recommendation**: Initialize once, then read-only usage in multi-threaded environments

---

**Full API coverage with MT5 integration methods for seamless trading applications** 🚀
