//+------------------------------------------------------------------+
//|                    CLightIndexer.mqh                              |
//|                    High-performance symbol↔enum translation       |
//|                    Copyright 2023, MetaQuotes Ltd.                 |
//+------------------------------------------------------------------+
#property copyright "Copyright 2023, MetaQuotes Ltd."
#property link      "https://www.mql5.com"

// Include core components
#include "CLightAssetRecord.mqh"
#include <Arrays/ArrayObj.mqh>
#include <Generic/HashMap.mqh>

//+------------------------------------------------------------------+
//| CLightIndexer Class                                              |
//| Purpose: Main interface for fast symbol↔enum bidirectional access|
//| Performance: O(1) lookup, ~465KB memory for 5000 symbols         |
//+------------------------------------------------------------------+
class CLightIndexer
{
private:
    // Core data structures for O(1) lookups
    CHashMap<string, CLightAssetRecord*> m_symbolToRecord;     // Symbol name -> Record (O(1) avg)
    CHashMap<int, CLightAssetRecord*> m_enumToRecord;          // Enum value -> Record (O(1) avg)
    CArrayObj m_records;                                        // Master collection of all records

    // Status and metadata
    bool m_initialized;                                         // Initialization flag
    int m_symbolCount;                                          // Total symbols indexed
    ulong m_initializationTime;                                 // Time taken to initialize (microseconds)
    datetime m_lastUpdate;                                      // Last successful build time

public:
    //+------------------------------------------------------------------+
    //| Constructor & Destructor                                        |
    //+------------------------------------------------------------------+
    CLightIndexer()
    {
        m_initialized = false;
        m_symbolCount = 0;
        m_initializationTime = 0;
        m_lastUpdate = 0;
    }

    ~CLightIndexer()
    {
        Clear();
    }

    //+------------------------------------------------------------------+
    //| Core Initialization Methods                                     |
    //+------------------------------------------------------------------+

    // Build the light index from MT5 symbols (main entry point)
    bool BuildIndex(bool includeAllSymbols = true)
    {
        Print("=== CLightIndexer: Building Light Index ===");

        ulong startTime = GetMicrosecondCount();

        // Clear any existing data
        Clear();

        // Build from MT5 symbols using CLightIndexerBuilder
        CLightIndexerBuilder builder(GetPointer(this));
        bool success = builder.BuildFromMT5Symbols(includeAllSymbols);

        if(success)
        {
            m_initialized = true;
            m_lastUpdate = TimeCurrent();
            m_symbolCount = m_records.Total();
        }

        ulong endTime = GetMicrosecondCount();
        m_initializationTime = endTime - startTime;

        Print("Light index build completed in ", DoubleToString(m_initializationTime / 1000.0, 2), " ms");
        PrintStatistics();

        return success;
    }

    // Check if index has been built
    bool IsInitialized() const
    {
        return m_initialized;
    }

    // Get total number of indexed symbols
    int GetSymbolCount() const
    {
        return m_symbolCount;
    }

    //+------------------------------------------------------------------+
    //| Primary Lookup API - Symbol Translation                         |
    //+------------------------------------------------------------------+

    // Get enum value for a symbol name (primary lookup operation)
    ENUM_LIGHT_SYMBOLS GetSymbolEnum(string symbol) const
    {
        if(!m_initialized || symbol == "")
            return LIGHT_SYMBOL_UNKNOWN;

        CLightAssetRecord* record = NULL;
        if(m_symbolToRecord.TryGetValue(symbol, record) && record != NULL)
        {
            return record.EnumValue();
        }

        return LIGHT_SYMBOL_UNKNOWN;
    }

    // Get symbol name for an enum value (reverse lookup)
    string GetSymbolName(ENUM_LIGHT_SYMBOLS enumSymbol) const
    {
        if(!m_initialized || enumSymbol == LIGHT_SYMBOL_UNKNOWN)
            return "";

        CLightAssetRecord* record = NULL;
        if(m_enumToRecord.TryGetValue((int)enumSymbol, record) && record != NULL)
        {
            return record.SymbolName();
        }

        return "";
    }

    //+------------------------------------------------------------------+
    //| Validation Methods                                              |
    //+------------------------------------------------------------------+

    // Check if symbol exists in index
    bool IsValidSymbol(string symbol) const
    {
        return (GetSymbolEnum(symbol) != LIGHT_SYMBOL_UNKNOWN);
    }

    // Check if enum value exists in index
    bool IsValidEnum(ENUM_LIGHT_SYMBOLS enumSymbol) const
    {
        return (GetSymbolName(enumSymbol) != "");
    }

    // Validate that symbol↔enum mapping is consistent
    bool ValidateMapping(string symbol, ENUM_LIGHT_SYMBOLS expectedEnum) const
    {
        ENUM_LIGHT_SYMBOLS actualEnum = GetSymbolEnum(symbol);
        if(actualEnum == LIGHT_SYMBOL_UNKNOWN)
            return false;

        string mappedSymbol = GetSymbolName(actualEnum);
        return (mappedSymbol == symbol && actualEnum == expectedEnum);
    }

    //+------------------------------------------------------------------+
    //| Analytics and Diagnostics                                       |
    //+------------------------------------------------------------------+

    // Print comprehensive statistics to terminal
    void PrintStatistics() const
    {
        Print("=== CLightIndex Statistics ===");
        Print("Status: ", m_initialized ? "Initialized" : "Not Initialized");
        if(m_initialized)
        {
            Print("Total Symbols: ", IntegerToString(m_symbolCount));
            Print("Memory Usage: ", GetMemoryUsageString());
            Print("Initialization Time: ", DoubleToString(m_initializationTime / 1000.0, 2), " ms");
            Print("Last Update: ", TimeToString(m_lastUpdate));
            Print("HashMap Sizes:");
            Print("  Symbol→Record: ", IntegerToString(m_symbolToRecord.Count()));
            Print("  Enum→Record: ", IntegerToString(m_enumToRecord.Count()));
            Print("  Record Array: ", IntegerToString(m_records.Total()));
        }
        Print("==============================");
    }

    // Get memory usage estimate
    string GetMemoryUsageString() const
    {
        long estimatedBytes = (long)m_symbolCount * 32; // ~32 bytes per record (rough estimate)
        if(estimatedBytes < 1024)
            return IntegerToString((int)estimatedBytes) + " bytes";
        else if(estimatedBytes < 1024 * 1024)
            return IntegerToString((int)(estimatedBytes / 1024)) + " KB";
        else
            return DoubleToString(estimatedBytes / (1024.0 * 1024.0), 2) + " MB";
    }

    // Get initialization performance metrics
    ulong GetInitializationTime() const
    {
        return m_initializationTime;
    }

    // Get last update timestamp
    datetime GetLastUpdate() const
    {
        return m_lastUpdate;
    }

    //+------------------------------------------------------------------+
    //| MT5 API Integration Methods                                     |
    //+------------------------------------------------------------------+

    // Get latest tick data using enum (convenience wrapper)
    bool GetLatestTick(ENUM_LIGHT_SYMBOLS symbol, MqlTick& tick) const
    {
        string symbolName = GetSymbolName(symbol);
        if(symbolName == "")
            return false;

        return SymbolInfoTick(symbolName, tick);
    }

    // Get current bid price
    double GetBidPrice(ENUM_LIGHT_SYMBOLS symbol) const
    {
        string symbolName = GetSymbolName(symbol);
        if(symbolName == "")
            return 0.0;

        MqlTick tick;
        if(SymbolInfoTick(symbolName, tick))
            return tick.bid;

        return 0.0;
    }

    // Get current ask price
    double GetAskPrice(ENUM_LIGHT_SYMBOLS symbol) const
    {
        string symbolName = GetSymbolName(symbol);
        if(symbolName == "")
            return 0.0;

        MqlTick tick;
        if(SymbolInfoTick(symbolName, tick))
            return tick.ask;

        return 0.0;
    }

    // Get symbol point size
    double GetPointSize(ENUM_LIGHT_SYMBOLS symbol) const
    {
        string symbolName = GetSymbolName(symbol);
        if(symbolName == "")
            return 0.0;

        return SymbolInfoDouble(symbolName, SYMBOL_POINT);
    }

    // Get symbol digits
    int GetDigits(ENUM_LIGHT_SYMBOLS symbol) const
    {
        string symbolName = GetSymbolName(symbol);
        if(symbolName == "")
            return 0;

        return (int)SymbolInfoInteger(symbolName, SYMBOL_DIGITS);
    }

    // Get contract size
    double GetContractSize(ENUM_LIGHT_SYMBOLS symbol) const
    {
        string symbolName = GetSymbolName(symbol);
        if(symbolName == "")
            return 0.0;

        return SymbolInfoDouble(symbolName, SYMBOL_TRADE_CONTRACT_SIZE);
    }

    //+------------------------------------------------------------------+
    //| Trade Operations Integration                                    |
    //+------------------------------------------------------------------+

    // Send market order using enum
    bool SendMarketOrder(ENUM_LIGHT_SYMBOLS symbol, ENUM_ORDER_TYPE type, double volume, double price = 0) const
    {
        string symbolName = GetSymbolName(symbol);
        if(symbolName == "")
            return false;

        // Prepare trade request
        MqlTradeRequest request;
        ZeroMemory(request);
        request.symbol = symbolName;
        request.type = type;
        request.volume = volume;
        request.action = TRADE_ACTION_DEAL;

        if(price > 0)
            request.price = price;
        else
            request.price = (type == ORDER_TYPE_BUY) ? GetAskPrice(symbol) : GetBidPrice(symbol);

        // Send order
        MqlTradeResult result;
        return OrderSend(request, result);
    }

    // Send limit/pending order using enum
    bool SendLimitOrder(ENUM_LIGHT_SYMBOLS symbol, ENUM_ORDER_TYPE type, double volume, double price, double sl = 0, double tp = 0) const
    {
        string symbolName = GetSymbolName(symbol);
        if(symbolName == "")
            return false;

        // Prepare trade request
        MqlTradeRequest request;
        ZeroMemory(request);
        request.symbol = symbolName;
        request.type = type;
        request.volume = volume;
        request.price = price;
        request.action = TRADE_ACTION_PENDING;
        request.stoplimit = sl;
        request.takeprofit = tp;

        // Send order
        MqlTradeResult result;
        return OrderSend(request, result);
    }

    //+------------------------------------------------------------------+
    //| Utility and Maintenance Methods                                 |
    //+------------------------------------------------------------------+

    // Clear all data and reset to uninitialized state
    void Clear()
    {
        // Clear hashmaps
        m_symbolToRecord.Clear();
        m_enumToRecord.Clear();

        // Delete record objects from array
        for(int i = 0; i < m_records.Total(); i++)
        {
            CLightAssetRecord* record = m_records.At(i);
            if(record != NULL)
                delete record;
        }
        m_records.Clear();

        // Reset status
        m_initialized = false;
        m_symbolCount = 0;
        m_initializationTime = 0;
        m_lastUpdate = 0;
    }

    // Check for memory leaks (diagnostic method)
    void CheckMemoryLeaks() const
    {
        Print("=== Memory Leak Check ===");
        Print("Records in array: ", IntegerToString(m_records.Total()));
        Print("Symbol map size: ", IntegerToString(m_symbolToRecord.Count()));
        Print("Enum map size: ", IntegerToString(m_enumToRecord.Count()));

        // Check for inconsistencies
        if(m_records.Total() != m_symbolToRecord.Count() ||
           m_records.Total() != m_enumToRecord.Count())
        {
            Print("WARNING: Data structure size mismatch detected!");
        }
        else
        {
            Print("Data structures are consistent");
        }
        Print("========================");
    }

    //+------------------------------------------------------------------+
    //| Internal Methods for CLightIndexerBuilder                       |
    //+------------------------------------------------------------------+

    // Add a record to all data structures (used by builder)
    bool AddRecord(CLightAssetRecord* record)
    {
        if(record == NULL || !record.IsValid())
            return false;

        string symbol = record.SymbolName();
        int enumValue = (int)record.EnumValue();

        // Add to hashmaps
        if(m_symbolToRecord.ContainsKey(symbol) || m_enumToRecord.ContainsKey(enumValue))
        {
            // Duplicate detected - clean up
            delete record;
            return false;
        }

        m_symbolToRecord.Add(symbol, record);
        m_enumToRecord.Add(enumValue, record);

        // Add to array
        m_records.Add(record);

        return true;
    }

    // Get the starting enum value for auto-assignment
    int GetStartingEnumValue() const
    {
        return LIGHT_SYMBOL_START;
    }
};

//+------------------------------------------------------------------+
