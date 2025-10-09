#ifndef __CENHANCED_INDEXER_MQH__
#define __CENHANCED_INDEXER_MQH__

//+------------------------------------------------------------------+
//| Enhanced Financial Assets Indexer                                |
//+------------------------------------------------------------------+

// Basic MQL5 includes for standard functions
#include <Object.mqh>
#include <Arrays/ArrayObj.mqh>
#include <Generic/HashMap.mqh>
#include <Strings/String.mqh>
#include <Json/JsonLib.mqh>
#include <Logify/Logify.mqh>

// Global Logify instance for logging
CLogify Logify;

// Project includes
#include "../SupportingTypes/Structs/EnhancedMarketSymbol.mqh"
#include "../SupportingTypes/Enums/ENUM_SYMBOL_CATEGORY.mqh"

//+------------------------------------------------------------------+
//| Export Destination Types                                         |
//+------------------------------------------------------------------+
enum ENUM_EXPORT_DESTINATION {
    EXPORT_DESTINATION_FILE = 0,      // Export to file
    EXPORT_DESTINATION_DATABASE = 1,  // Export to database
    EXPORT_DESTINATION_WEBSOCKET = 2, // Export via WebSocket
    EXPORT_DESTINATION_MEMORY = 3     // Export to memory/string
};

//+------------------------------------------------------------------+
//| Export Configuration Structure                                   |
//+------------------------------------------------------------------+
struct SExportConfiguration {
    ENUM_EXPORT_DESTINATION destination;  // Where to export
    string filePath;                      // File path (for file export)
    string databaseConnection;            // DB connection string (for DB export)
    string webSocketUrl;                  // WebSocket URL (for WS export)
    bool includeDetails;                  // Include detailed trading info
    bool prettyPrint;                     // Pretty-print JSON output
    string format;                        // Export format (JSON, XML, CSV, etc.)
};

//+------------------------------------------------------------------+
//| Enhanced Financial Assets Indexer Class                          |
//+------------------------------------------------------------------+
class CEnhancedIndexer
{
private:
    // Data Storage
    CArrayObj m_symbolsArray;                    // Array of all symbols
    CHashMap<string, int> m_nameToIndex;         // Map: name -> serial
    CHashMap<string, int> m_normalizedToIndex;   // Map: normalized -> serial
    CHashMap<int, CArrayObj*> m_categoryMap;     // Map: category -> symbols array

    // Counters and Status
    int m_serialCounter;                         // Serial number counter
    bool m_isInitialized;                        // Initialization status
    datetime m_lastUpdate;                       // Last update timestamp

    // Export Configuration
    SExportConfiguration m_exportConfig;         // Export settings

public:
    //+------------------------------------------------------------------+
    //| Constructor                                                      |
    //+------------------------------------------------------------------+
    CEnhancedIndexer() : m_serialCounter(1000), m_isInitialized(false) {
        InitializeCategoryMap();
        InitializeExportConfig();
        Logify.Debug("CEnhancedIndexer constructor called");
    }

    //+------------------------------------------------------------------+
    //| Destructor                                                       |
    //+------------------------------------------------------------------+
    ~CEnhancedIndexer() {
        Clear();
        Logify.Debug("CEnhancedIndexer destructor called");
    }

    //+------------------------------------------------------------------+
    //| Initialize Category Map                                           |
    //+------------------------------------------------------------------+
    void InitializeCategoryMap() {
        for(int i = SYMBOL_CATEGORY_FOREX; i <= SYMBOL_CATEGORY_UNKNOWN; i++) {
            m_categoryMap.Add(i, new CArrayObj());
        }
        Logify.Debug("Category map initialized");
    }

    //+------------------------------------------------------------------+
    //| Initialize Export Configuration                                   |
    //+------------------------------------------------------------------+
    void InitializeExportConfig() {
        m_exportConfig.destination = EXPORT_DESTINATION_FILE;
        m_exportConfig.filePath = "assets_export.json";
        m_exportConfig.databaseConnection = "";
        m_exportConfig.webSocketUrl = "";
        m_exportConfig.includeDetails = true;
        m_exportConfig.prettyPrint = true;
        m_exportConfig.format = "JSON";
        Logify.Debug("Export configuration initialized");
    }

    //+------------------------------------------------------------------+
    //| Build Index                                                      |
    //+------------------------------------------------------------------+
    bool BuildIndex(bool includeAllSymbols = true) {
        Logify.Debug("Starting enhanced index build...");

        Clear();
        int totalSymbols = SymbolsTotal(includeAllSymbols);
        int loadedCount = 0;

        Logify.Debug("Found " + IntegerToString(totalSymbols) + " total symbols in market");

        for(int i = 0; i < totalSymbols; i++) {
            string symbolName = SymbolName(i, includeAllSymbols);

            if(AddSymbol(symbolName)) {
                loadedCount++;
            }
        }

        m_isInitialized = true;
        m_lastUpdate = TimeCurrent();

        Logify.Debug("Successfully loaded " + IntegerToString(loadedCount) + " out of " + IntegerToString(totalSymbols) + " symbols");
        return loadedCount > 0;
    }

    //+------------------------------------------------------------------+
    //| Add New Symbol                                                   |
    //+------------------------------------------------------------------+
    bool AddSymbol(const string symbolName) {
        Logify.Debug("Adding symbol: " + symbolName);

        // Check for duplicates
        if(m_nameToIndex.ContainsKey(symbolName)) {
            Logify.Debug("Symbol " + symbolName + " already exists, skipping");
            return false;
        }

        // Create enhanced symbol structure
        EnhancedMarketSymbol* symbol = new EnhancedMarketSymbol();
        symbol.serialNumber = ++m_serialCounter;
        symbol.name = symbolName;
        symbol.normalizedName = NormalizeSymbolName(symbolName);
        symbol.description = SymbolInfoString(symbolName, SYMBOL_DESCRIPTION);

        // Populate symbol data
        if(!PopulateSymbolData(symbolName, symbol)) {
            delete symbol;
            Logify.Debug("Failed to populate data for symbol: " + symbolName);
            return false;
        }

        // Add to storage structures
        m_symbolsArray.Add(symbol);
        m_nameToIndex.Add(symbolName, symbol.serialNumber);
        m_normalizedToIndex.Add(symbol.normalizedName, symbol.serialNumber);

        // Add to category map
        CArrayObj* categoryArray = m_categoryMap.Get(symbol.category);
        if(categoryArray != NULL) {
            categoryArray.Add(symbol);
        }

        Logify.Debug("Symbol " + symbolName + " added successfully with serial: " + IntegerToString(symbol.serialNumber));
        return true;
    }

    //+------------------------------------------------------------------+
    //| Populate Symbol Data                                             |
    //+------------------------------------------------------------------+
    bool PopulateSymbolData(const string symbolName, EnhancedMarketSymbol* symbol) {
        Logify.Debug("Populating data for symbol: " + symbolName);

        // Check if symbol is valid
        if(!SymbolInfoInteger(symbolName, SYMBOL_SELECT)) {
            symbol.status = SYMBOL_STATUS_SUSPENDED;
            symbol.isTradable = false;
            Logify.Debug("Symbol " + symbolName + " is not selected/available");
        }

        // Detect category
        symbol.category = DetectSymbolCategory(symbolName);

        // Trading specifications
        symbol.point = SymbolInfoDouble(symbolName, SYMBOL_POINT);
        symbol.tickSize = SymbolInfoDouble(symbolName, SYMBOL_TRADE_TICK_SIZE);
        symbol.tickValue = SymbolInfoDouble(symbolName, SYMBOL_TRADE_TICK_VALUE);
        symbol.digits = (int)SymbolInfoInteger(symbolName, SYMBOL_DIGITS);
        symbol.contractSize = SymbolInfoDouble(symbolName, SYMBOL_TRADE_CONTRACT_SIZE);
        symbol.minLot = SymbolInfoDouble(symbolName, SYMBOL_VOLUME_MIN);
        symbol.maxLot = SymbolInfoDouble(symbolName, SYMBOL_VOLUME_MAX);
        symbol.lotStep = SymbolInfoDouble(symbolName, SYMBOL_VOLUME_STEP);
        symbol.marginRate = SymbolInfoDouble(symbolName, SYMBOL_MARGIN_INITIAL);

        // Detect currencies
        DetectCurrencies(symbolName, symbol);

        symbol.updatedTime = TimeCurrent();

        Logify.Debug("Symbol data populated for: " + symbolName);
        return true;
    }

    //+------------------------------------------------------------------+
    //| Detect Symbol Category                                           |
    //+------------------------------------------------------------------+
    ENUM_SYMBOL_CATEGORY DetectSymbolCategory(const string symbolName) {
        Logify.Debug("Detecting category for: " + symbolName);

        string nameUpper = symbolName;
        StringToUpper(nameUpper);
        string description = SymbolInfoString(symbolName, SYMBOL_DESCRIPTION);
        StringToUpper(description);

        // FOREX detection - major pairs first
        string majorPairs[] = {"EURUSD", "GBPUSD", "USDJPY", "USDCHF", "USDCAD", "AUDUSD", "NZDUSD"};
        for(int i = 0; i < ArraySize(majorPairs); i++) {
            if(nameUpper == majorPairs[i]) {
                Logify.Debug("Detected FOREX (major pair): " + symbolName);
                return SYMBOL_CATEGORY_FOREX;
            }
        }

        // FOREX detection - general currency pairs
        if(StringFind(nameUpper, "USD") >= 0 && StringLen(nameUpper) == 6) {
            Logify.Debug("Detected FOREX (currency pair): " + symbolName);
            return SYMBOL_CATEGORY_FOREX;
        }

        // CRYPTO detection
        if(StringFind(nameUpper, "BTC") >= 0 || StringFind(nameUpper, "ETH") >= 0 ||
           StringFind(nameUpper, "XRP") >= 0 || StringFind(nameUpper, "LTC") >= 0 ||
           StringFind(nameUpper, "ADA") >= 0 || StringFind(nameUpper, "DOT") >= 0) {
            Logify.Debug("Detected CRYPTO: " + symbolName);
            return SYMBOL_CATEGORY_CRYPTO;
        }

        // INDICES detection
        if(StringFind(description, "INDEX") >= 0 || StringFind(nameUpper, "INDEX") >= 0 ||
           StringFind(nameUpper, ".IO") >= 0 || StringFind(nameUpper, "SPX") >= 0 ||
           StringFind(nameUpper, "NASDAQ") >= 0 || StringFind(nameUpper, "FTSE") >= 0 ||
           StringFind(nameUpper, "DAX") >= 0 || StringFind(nameUpper, "CAC") >= 0 ||
           StringFind(nameUpper, "NKY") >= 0 || StringFind(nameUpper, "HSI") >= 0 ||
           StringFind(nameUpper, "ASX") >= 0 || StringFind(nameUpper, "VIX") >= 0) {
            Logify.Debug("Detected INDICES: " + symbolName);
            return SYMBOL_CATEGORY_INDICES;
        }

        // COMMODITIES detection
        if(StringFind(nameUpper, "XAU") >= 0 || StringFind(nameUpper, "XAG") >= 0 ||
           StringFind(nameUpper, "XPT") >= 0 || StringFind(nameUpper, "XPD") >= 0 ||
           StringFind(nameUpper, "OIL") >= 0 || StringFind(nameUpper, "GOLD") >= 0 ||
           StringFind(nameUpper, "SILVER") >= 0 || StringFind(nameUpper, "BRENT") >= 0 ||
           StringFind(nameUpper, "WTI") >= 0 || StringFind(nameUpper, "NG") >= 0 ||
           StringFind(nameUpper, "CORN") >= 0 || StringFind(nameUpper, "WHEAT") >= 0 ||
           StringFind(nameUpper, "SOY") >= 0 || StringFind(nameUpper, "SUGAR") >= 0 ||
           StringFind(nameUpper, "COFFEE") >= 0 || StringFind(nameUpper, "COTTON") >= 0 ||
           StringFind(nameUpper, "COPPER") >= 0 || StringFind(nameUpper, "ALUMINIUM") >= 0 ||
           StringFind(nameUpper, "ZINC") >= 0 || StringFind(nameUpper, "NICKEL") >= 0 ||
           StringFind(nameUpper, "LEAD") >= 0) {
            Logify.Debug("Detected COMMODITIES: " + symbolName);
            return SYMBOL_CATEGORY_COMMODITIES;
        }

        // STOCKS detection - typically 3-6 letter codes
        if(StringLen(symbolName) >= 2 && StringLen(symbolName) <= 6) {
            // Check if it looks like a stock symbol (not containing common patterns)
            if(StringFind(upperName, "USD") == -1 && StringFind(upperName, "EUR") == -1 &&
               StringFind(upperName, "JPY") == -1 && StringFind(upperName, "BTC") == -1 &&
               StringFind(upperName, "ETH") == -1 && StringFind(upperName, "XAU") == -1) {
                Logify.Debug("Detected STOCKS: " + symbolName);
                return SYMBOL_CATEGORY_STOCKS;
            }
        }

        Logify.Debug("Category UNKNOWN for: " + symbolName);
        return SYMBOL_CATEGORY_UNKNOWN;
    }

    //+------------------------------------------------------------------+
    //| Detect Currencies                                                |
    //+------------------------------------------------------------------+
    void DetectCurrencies(const string symbolName, EnhancedMarketSymbol* symbol) {
        Logify.Debug("Detecting currencies for: " + symbolName);

        string nameUpper = symbolName;
        StringToUpper(nameUpper);

        // List of major currencies
        string currencies[] = {"USD", "EUR", "GBP", "JPY", "CHF", "CAD", "AUD", "NZD",
                              "CNY", "HKD", "SGD", "NOK", "SEK", "DKK", "TRY", "ZAR",
                              "MXN", "RUB", "INR", "BRL"};

        for(int i = 0; i < ArraySize(currencies); i++) {
            int pos = StringFind(nameUpper, currencies[i]);
            if(pos >= 0) {
                if(symbol.baseCurrency == "") {
                    symbol.baseCurrency = currencies[i];
                } else {
                    symbol.quoteCurrency = currencies[i];
                    break;
                }
            }
        }

        // If currencies not detected, use name as is
        if(symbol.baseCurrency == "") symbol.baseCurrency = nameUpper;
        if(symbol.quoteCurrency == "") symbol.quoteCurrency = "UNKNOWN";

        Logify.Debug("Currencies detected - Base: " + symbol.baseCurrency + ", Quote: " + symbol.quoteCurrency);
    }

    //+------------------------------------------------------------------+
    //| Normalize Symbol Name                                            |
    //+------------------------------------------------------------------+
    string NormalizeSymbolName(const string symbolName) {
        Logify.Debug("Normalizing symbol name: " + symbolName);

        string result = symbolName;

        // Remove unwanted characters
        StringReplace(result, ".", "");
        StringReplace(result, "-", "_");
        StringReplace(result, " ", "_");
        StringReplace(result, "/", "_");
        StringReplace(result, ":", "_");

        // Convert to uppercase
        StringToUpper(result);

        // Add prefix if necessary
        if(StringLen(result) > 0 && (result[0] >= '0' && result[0] <= '9')) {
            result = "SYMBOL_" + result;
        }

        string finalResult = "SYM_" + result;
        Logify.Debug("Normalized: " + symbolName + " -> " + finalResult);

        return finalResult;
    }

    //+------------------------------------------------------------------+
    //| Search Methods                                                   |
    //+------------------------------------------------------------------+

    EnhancedMarketSymbol* FindByName(const string symbolName) {
        Logify.Debug("Searching for symbol by name: " + symbolName);

        if(m_nameToIndex.ContainsKey(symbolName)) {
            int serial = m_nameToIndex.Get(symbolName);
            return FindBySerial(serial);
        }
        Logify.Debug("Symbol not found: " + symbolName);
        return NULL;
    }

    EnhancedMarketSymbol* FindByNormalizedName(const string normalizedName) {
        Logify.Debug("Searching for symbol by normalized name: " + normalizedName);

        if(m_normalizedToIndex.ContainsKey(normalizedName)) {
            int serial = m_normalizedToIndex.Get(normalizedName);
            return FindBySerial(serial);
        }
        Logify.Debug("Normalized symbol not found: " + normalizedName);
        return NULL;
    }

    EnhancedMarketSymbol* FindBySerial(const int serialNumber) {
        Logify.Debug("Searching for symbol by serial: " + IntegerToString(serialNumber));

        for(int i = 0; i < m_symbolsArray.Total(); i++) {
            EnhancedMarketSymbol* symbol = m_symbolsArray.At(i);
            if(symbol.serialNumber == serialNumber) {
                Logify.Debug("Symbol found by serial: " + symbol.name);
                return symbol;
            }
        }
        Logify.Debug("Symbol not found by serial: " + IntegerToString(serialNumber));
        return NULL;
    }

    CArrayObj* FindByCategory(ENUM_SYMBOL_CATEGORY category) {
        Logify.Debug("Searching for symbols by category: " + GetSymbolCategoryName(category));
        return m_categoryMap.Get(category);
    }

    CArrayObj* FindByCurrency(const string currency, bool searchBase = true) {
        Logify.Debug("Searching for symbols by currency: " + currency + " (base: " + (searchBase ? "true" : "false") + ")");

        CArrayObj* result = new CArrayObj();
        string currencyUpper = currency;
        StringToUpper(currencyUpper);

        for(int i = 0; i < m_symbolsArray.Total(); i++) {
            EnhancedMarketSymbol* symbol = m_symbolsArray.At(i);

            if(searchBase && symbol.baseCurrency == currencyUpper) {
                result.Add(symbol);
            } else if(!searchBase && symbol.quoteCurrency == currencyUpper) {
                result.Add(symbol);
            }
        }

        Logify.Debug("Found " + IntegerToString(result.Total()) + " symbols for currency: " + currency);
        return result;
    }

    //+------------------------------------------------------------------+
    //| Analytics Methods                                               |
    //+------------------------------------------------------------------+

    int GetCategoryCount(ENUM_SYMBOL_CATEGORY category) {
        CArrayObj* categoryArray = m_categoryMap.Get(category);
        return (categoryArray != NULL) ? categoryArray.Total() : 0;
    }

    void PrintDetailedStatistics() {
        Logify.Info("=== Enhanced Index Statistics ===");
        Logify.Info("Total Symbols: " + IntegerToString(m_symbolsArray.Total()));
        Logify.Info("FOREX Pairs: " + IntegerToString(GetCategoryCount(SYMBOL_CATEGORY_FOREX)));
        Logify.Info("Indices: " + IntegerToString(GetCategoryCount(SYMBOL_CATEGORY_INDICES)));
        Logify.Info("Commodities: " + IntegerToString(GetCategoryCount(SYMBOL_CATEGORY_COMMODITIES)));
        Logify.Info("Cryptocurrencies: " + IntegerToString(GetCategoryCount(SYMBOL_CATEGORY_CRYPTO)));
        Logify.Info("Stocks: " + IntegerToString(GetCategoryCount(SYMBOL_CATEGORY_STOCKS)));
        Logify.Info("ETFs: " + IntegerToString(GetCategoryCount(SYMBOL_CATEGORY_ETF)));
        Logify.Info("Futures: " + IntegerToString(GetCategoryCount(SYMBOL_CATEGORY_FUTURES)));
        Logify.Info("Unknown: " + IntegerToString(GetCategoryCount(SYMBOL_CATEGORY_UNKNOWN)));

        // Tradable symbols count
        int tradableCount = 0;
        for(int i = 0; i < m_symbolsArray.Total(); i++) {
            EnhancedMarketSymbol* symbol = m_symbolsArray.At(i);
            if(symbol.isTradable) tradableCount++;
        }
        Logify.Info("Tradable Symbols: " + IntegerToString(tradableCount));
        Logify.Info("Last Update: " + TimeToString(m_lastUpdate));
    }

    //+------------------------------------------------------------------+
    //| Export Methods                                                   |
    //+------------------------------------------------------------------+

    string ExportToJSON(bool includeDetails = true) {
        Logify.Debug("Exporting to JSON with details: " + (includeDetails ? "true" : "false"));

        // Create JSON document
        MQL5_Json::JsonDocument rootDoc = MQL5_Json::JsonNewObject();

        // Basic information
        rootDoc.GetRoot().Set("version", "2.0.0");
        rootDoc.GetRoot().Set("generated_date", TimeToString(TimeCurrent()));
        rootDoc.GetRoot().Set("total_symbols", (long)m_symbolsArray.Total());
        rootDoc.GetRoot().Set("platform", "MT5");

        // Symbols array
        MQL5_Json::JsonDocument symbolsArrayDoc = MQL5_Json::JsonNewArray();

        for(int i = 0; i < m_symbolsArray.Total(); i++) {
            EnhancedMarketSymbol* symbol = m_symbolsArray.At(i);
            if(symbol == NULL) continue;

            MQL5_Json::JsonDocument symbolDoc = MQL5_Json::JsonNewObject();

            // Basic symbol information
            symbolDoc.GetRoot().Set("serial_number", (long)symbol.serialNumber);
            symbolDoc.GetRoot().Set("name", symbol.name);
            symbolDoc.GetRoot().Set("normalized_name", symbol.normalizedName);
            symbolDoc.GetRoot().Set("description", symbol.description);
            symbolDoc.GetRoot().Set("category", symbol.category);
            symbolDoc.GetRoot().Set("status", symbol.status);
            symbolDoc.GetRoot().Set("base_currency", symbol.baseCurrency);
            symbolDoc.GetRoot().Set("quote_currency", symbol.quoteCurrency);
            symbolDoc.GetRoot().Set("asset_class", symbol.assetClass);
            symbolDoc.GetRoot().Set("is_tradable", symbol.isTradable);
            symbolDoc.GetRoot().Set("is_visible", symbol.isVisible);

            // Detailed trading information
            if(includeDetails) {
                MQL5_Json::JsonDocument detailsDoc = MQL5_Json::JsonNewObject();
                detailsDoc.GetRoot().Set("point", symbol.point);
                detailsDoc.GetRoot().Set("tick_size", symbol.tickSize);
                detailsDoc.GetRoot().Set("tick_value", symbol.tickValue);
                detailsDoc.GetRoot().Set("digits", (long)symbol.digits);
                detailsDoc.GetRoot().Set("contract_size", symbol.contractSize);
                detailsDoc.GetRoot().Set("min_lot", symbol.minLot);
                detailsDoc.GetRoot().Set("max_lot", symbol.maxLot);
                detailsDoc.GetRoot().Set("lot_step", symbol.lotStep);
                detailsDoc.GetRoot().Set("margin_rate", symbol.marginRate);
                detailsDoc.GetRoot().Set("created_time", TimeToString(symbol.createdTime));
                detailsDoc.GetRoot().Set("updated_time", TimeToString(symbol.updatedTime));

                symbolDoc.GetRoot().Set("trading_details", detailsDoc.GetRoot());
            }

            symbolsArrayDoc.GetRoot().Add(symbolDoc.GetRoot());
        }

        rootDoc.GetRoot().Set("symbols", symbolsArrayDoc.GetRoot());

        // Statistics
        MQL5_Json::JsonDocument statsDoc = MQL5_Json::JsonNewObject();
        statsDoc.GetRoot().Set("forex_pairs", (long)GetCategoryCount(SYMBOL_CATEGORY_FOREX));
        statsDoc.GetRoot().Set("indices", (long)GetCategoryCount(SYMBOL_CATEGORY_INDICES));
        statsDoc.GetRoot().Set("commodities", (long)GetCategoryCount(SYMBOL_CATEGORY_COMMODITIES));
        statsDoc.GetRoot().Set("crypto", (long)GetCategoryCount(SYMBOL_CATEGORY_CRYPTO));
        statsDoc.GetRoot().Set("stocks", (long)GetCategoryCount(SYMBOL_CATEGORY_STOCKS));
        statsDoc.GetRoot().Set("etfs", (long)GetCategoryCount(SYMBOL_CATEGORY_ETF));
        statsDoc.GetRoot().Set("futures", (long)GetCategoryCount(SYMBOL_CATEGORY_FUTURES));
        statsDoc.GetRoot().Set("unknown", (long)GetCategoryCount(SYMBOL_CATEGORY_UNKNOWN));

        rootDoc.GetRoot().Set("statistics", statsDoc.GetRoot());

        // Convert to string
        string result = "";
        MQL5_Json::JsonSerializer serializer;
        serializer.DocumentToJsonString(rootDoc, result, m_exportConfig.prettyPrint);

        Logify.Debug("JSON export completed with " + IntegerToString(m_symbolsArray.Total()) + " symbols");
        return result;
    }

    //+------------------------------------------------------------------+
    //| Export to C Structure                                            |
    //+------------------------------------------------------------------+
    string ExportToCStruct() {
        Logify.Debug("Exporting to C structure");

        string header = "// ==============================================\n";
        header += "// Enhanced Financial Symbols Index - Auto Generated\n";
        header += "// Version: 2.0.0\n";
        header += "// Generated: " + TimeToString(TimeCurrent()) + "\n";
        header += "// Total Symbols: " + IntegerToString(m_symbolsArray.Total()) + "\n";
        header += "// ==============================================\n\n";

        header += "#ifndef ENHANCED_SYMBOL_INDEX_H\n";
        header += "#define ENHANCED_SYMBOL_INDEX_H\n\n";
        header += "#include <stdint.h>\n";
        header += "#include <time.h>\n";
        header += "#include <stdbool.h>\n\n";

        // Category enum
        header += "// Symbol Categories\n";
        header += "typedef enum {\n";
        header += "    SYMBOL_CATEGORY_FOREX = 0,\n";
        header += "    SYMBOL_CATEGORY_INDICES = 1,\n";
        header += "    SYMBOL_CATEGORY_COMMODITIES = 2,\n";
        header += "    SYMBOL_CATEGORY_CRYPTO = 3,\n";
        header += "    SYMBOL_CATEGORY_STOCKS = 4,\n";
        header += "    SYMBOL_CATEGORY_ETF = 5,\n";
        header += "    SYMBOL_CATEGORY_FUTURES = 6,\n";
        header += "    SYMBOL_CATEGORY_UNKNOWN = 9\n";
        header += "} SymbolCategory;\n\n";

        // Status enum
        header += "// Symbol Status\n";
        header += "typedef enum {\n";
        header += "    SYMBOL_STATUS_ACTIVE = 0,\n";
        header += "    SYMBOL_STATUS_SUSPENDED = 1,\n";
        header += "    SYMBOL_STATUS_CLOSED = 2,\n";
        header += "    SYMBOL_STATUS_EXPIRED = 3\n";
        header += "} SymbolStatus;\n\n";

        // Enhanced symbol structure
        header += "// Enhanced Symbol Structure\n";
        header += "typedef struct {\n";
        header += "    int32_t serial_number;\n";
        header += "    char name[32];\n";
        header += "    char normalized_name[32];\n";
        header += "    char description[128];\n";
        header += "    SymbolCategory category;\n";
        header += "    SymbolStatus status;\n";
        header += "    char base_currency[8];\n";
        header += "    char quote_currency[8];\n";
        header += "    char asset_class[16];\n";
        header += "    double point;\n";
        header += "    double tick_size;\n";
        header += "    double tick_value;\n";
        header += "    int32_t digits;\n";
        header += "    double contract_size;\n";
        header += "    double min_lot;\n";
        header += "    double max_lot;\n";
        header += "    double lot_step;\n";
        header += "    double margin_rate;\n";
        header += "    time_t created_time;\n";
        header += "    time_t updated_time;\n";
        header += "    bool is_tradable;\n";
        header += "    bool is_visible;\n";
        header += "} EnhancedMarketSymbol;\n\n";

        // Symbols array
        header += "// Enhanced Symbols Database\n";
        header += "EnhancedMarketSymbol g_enhanced_symbols[] = {\n";

        for(int i = 0; i < m_symbolsArray.Total(); i++) {
            EnhancedMarketSymbol* symbol = m_symbolsArray.At(i);

            string symbolStruct = "    {\n";
            symbolStruct += "        " + IntegerToString(symbol.serialNumber) + ", // serial_number\n";
            symbolStruct += "        \"" + symbol.name + "\", // name\n";
            symbolStruct += "        \"" + symbol.normalizedName + "\", // normalized_name\n";
            symbolStruct += "        \"" + EscapeString(symbol.description) + "\", // description\n";
            symbolStruct += "        " + IntegerToString(symbol.category) + ", // category\n";
            symbolStruct += "        " + IntegerToString(symbol.status) + ", // status\n";
            symbolStruct += "        \"" + symbol.baseCurrency + "\", // base_currency\n";
            symbolStruct += "        \"" + symbol.quoteCurrency + "\", // quote_currency\n";
            symbolStruct += "        \"" + symbol.assetClass + "\", // asset_class\n";
            symbolStruct += "        " + DoubleToString(symbol.point, 10) + ", // point\n";
            symbolStruct += "        " + DoubleToString(symbol.tickSize, 10) + ", // tick_size\n";
            symbolStruct += "        " + DoubleToString(symbol.tickValue, 10) + ", // tick_value\n";
            symbolStruct += "        " + IntegerToString(symbol.digits) + ", // digits\n";
            symbolStruct += "        " + DoubleToString(symbol.contractSize, 2) + ", // contract_size\n";
            symbolStruct += "        " + DoubleToString(symbol.minLot, 2) + ", // min_lot\n";
            symbolStruct += "        " + DoubleToString(symbol.maxLot, 2) + ", // max_lot\n";
            symbolStruct += "        " + DoubleToString(symbol.lotStep, 2) + ", // lot_step\n";
            symbolStruct += "        " + DoubleToString(symbol.marginRate, 2) + ", // margin_rate\n";
            symbolStruct += "        " + IntegerToString(symbol.createdTime) + ", // created_time\n";
            symbolStruct += "        " + IntegerToString(symbol.updatedTime) + ", // updated_time\n";
            symbolStruct += "        " + (symbol.isTradable ? "true" : "false") + ", // is_tradable\n";
            symbolStruct += "        " + (symbol.isVisible ? "true" : "false") + "  // is_visible\n";
            symbolStruct += "    }";

            if(i < m_symbolsArray.Total() - 1) {
                symbolStruct += ",\n";
            } else {
                symbolStruct += "\n";
            }

            header += symbolStruct;
        }

        header += "};\n\n";
        header += "const int TOTAL_ENHANCED_SYMBOLS = " + IntegerToString(m_symbolsArray.Total()) + ";\n\n";
        header += "#endif // ENHANCED_SYMBOL_INDEX_H\n";

        Logify.Debug("C structure export completed");
        return header;
    }

    //+------------------------------------------------------------------+
    //| Export with Custom Destination                                   |
    //+------------------------------------------------------------------+
    bool ExportToDestination(ENUM_EXPORT_DESTINATION destination, string& result) {
        Logify.Debug("Exporting to destination: " + IntegerToString(destination));

        switch(destination) {
            case EXPORT_DESTINATION_FILE:
                return ExportToFile(result);
            case EXPORT_DESTINATION_DATABASE:
                return ExportToDatabase(result);
            case EXPORT_DESTINATION_WEBSOCKET:
                return ExportToWebSocket(result);
            case EXPORT_DESTINATION_MEMORY:
                result = ExportToJSON();
                return true;
            default:
                Logify.Debug("Unknown export destination");
                return false;
        }
    }

    //+------------------------------------------------------------------+
    //| Memory Management                                               |
    //+------------------------------------------------------------------+

    void Clear() {
        Logify.Debug("Clearing enhanced indexer data");

        for(int i = 0; i < m_symbolsArray.Total(); i++) {
            delete m_symbolsArray.At(i);
        }
        m_symbolsArray.Clear();
        m_nameToIndex.Clear();
        m_normalizedToIndex.Clear();

        // Clear category arrays
        for(int i = SYMBOL_CATEGORY_FOREX; i <= SYMBOL_CATEGORY_UNKNOWN; i++) {
            CArrayObj* categoryArray = m_categoryMap.Get(i);
            if(categoryArray != NULL) {
                categoryArray.Clear();
            }
        }

        m_serialCounter = 1000;
        m_isInitialized = false;

        Logify.Debug("Enhanced indexer cleared");
    }

    //+------------------------------------------------------------------+
    //| Export Destination Methods                                       |
    //+------------------------------------------------------------------+

    bool ExportToFile(string& result) {
        Logify.Debug("Exporting to file: " + m_exportConfig.filePath);

        string data = ExportToJSON();
        int fileHandle = FileOpen(m_exportConfig.filePath, FILE_WRITE|FILE_TXT);

        if(fileHandle != INVALID_HANDLE) {
            FileWriteString(fileHandle, data);
            FileClose(fileHandle);
            result = "Data exported to file: " + m_exportConfig.filePath;
            Logify.Debug("File export successful");
            return true;
        } else {
            result = "Failed to open file: " + m_exportConfig.filePath;
            Logify.Debug("File export failed");
            return false;
        }
    }

    bool ExportToDatabase(string& result) {
        Logify.Debug("Exporting to database: " + m_exportConfig.databaseConnection);

        // TODO: Implement database export
        result = "Database export not yet implemented";
        Logify.Debug("Database export placeholder");
        return false;
    }

    bool ExportToWebSocket(string& result) {
        Logify.Debug("Exporting to WebSocket: " + m_exportConfig.webSocketUrl);

        // TODO: Implement WebSocket export
        result = "WebSocket export not yet implemented";
        Logify.Debug("WebSocket export placeholder");
        return false;
    }

    //+------------------------------------------------------------------+
    //| Configuration Methods                                            |
    //+------------------------------------------------------------------+

    void SetExportConfig(SExportConfiguration& config) {
        m_exportConfig = config;
        Logify.Debug("Export configuration updated");
    }

    SExportConfiguration GetExportConfig() {
        return m_exportConfig;
    }

    //+------------------------------------------------------------------+
    //| Utility Methods                                                  |
    //+------------------------------------------------------------------+

    string EscapeString(const string input) {
        string result = input;
        StringReplace(result, "\"", "\\\"");
        StringReplace(result, "\\", "\\\\");
        return result;
    }

    int GetTotalSymbolCount() {
        return m_symbolsArray.Total();
    }

    bool IsInitialized() {
        return m_isInitialized;
    }

    datetime GetLastUpdate() {
        return m_lastUpdate;
    }

    //+------------------------------------------------------------------+
    //| Enhanced Analytics Methods                                      |
    //+------------------------------------------------------------------+

    void PrintEnhancedStatistics() {
        Logify.Info("=== Enhanced Financial Assets Index Statistics ===");
        Logify.Info("Version: 2.0.0");
        Logify.Info("Total Symbols: " + IntegerToString(m_symbolsArray.Total()));
        Logify.Info("Last Update: " + TimeToString(m_lastUpdate));
        Logify.Info("Initialization Status: " + (m_isInitialized ? "Complete" : "Incomplete"));

        // Category breakdown
        Logify.Info("\\nCategory Breakdown:");
        Logify.Info("  FOREX Pairs: " + IntegerToString(GetCategoryCount(SYMBOL_CATEGORY_FOREX)));
        Logify.Info("  Indices: " + IntegerToString(GetCategoryCount(SYMBOL_CATEGORY_INDICES)));
        Logify.Info("  Commodities: " + IntegerToString(GetCategoryCount(SYMBOL_CATEGORY_COMMODITIES)));
        Logify.Info("  Cryptocurrencies: " + IntegerToString(GetCategoryCount(SYMBOL_CATEGORY_CRYPTO)));
        Logify.Info("  Stocks: " + IntegerToString(GetCategoryCount(SYMBOL_CATEGORY_STOCKS)));
        Logify.Info("  ETFs: " + IntegerToString(GetCategoryCount(SYMBOL_CATEGORY_ETF)));
        Logify.Info("  Futures: " + IntegerToString(GetCategoryCount(SYMBOL_CATEGORY_FUTURES)));
        Logify.Info("  Unknown: " + IntegerToString(GetCategoryCount(SYMBOL_CATEGORY_UNKNOWN)));

        // Trading status
        int tradableCount = 0;
        for(int i = 0; i < m_symbolsArray.Total(); i++) {
            EnhancedMarketSymbol* symbol = m_symbolsArray.At(i);
            if(symbol.isTradable) tradableCount++;
        }
        Logify.Info("\\nTrading Status:");
        Logify.Info("  Tradable Symbols: " + IntegerToString(tradableCount));
        Logify.Info("  Non-Tradable Symbols: " + IntegerToString(m_symbolsArray.Total() - tradableCount));
    }

    //+------------------------------------------------------------------+
    //| Advanced Search Methods                                         |
    //+------------------------------------------------------------------+

    CArrayObj* FindTradableSymbols() {
        Logify.Debug("Finding all tradable symbols");

        CArrayObj* result = new CArrayObj();

        for(int i = 0; i < m_symbolsArray.Total(); i++) {
            EnhancedMarketSymbol* symbol = m_symbolsArray.At(i);
            if(symbol.isTradable) {
                result.Add(symbol);
            }
        }

        Logify.Debug("Found " + IntegerToString(result.Total()) + " tradable symbols");
        return result;
    }

    CArrayObj* FindSymbolsByBaseCurrency(string currency) {
        Logify.Debug("Finding symbols by base currency: " + currency);
        return FindByCurrency(currency, true);
    }

    CArrayObj* FindSymbolsByQuoteCurrency(string currency) {
        Logify.Debug("Finding symbols by quote currency: " + currency);
        return FindByCurrency(currency, false);
    }

    EnhancedMarketSymbol* FindMostRecentSymbol() {
        Logify.Debug("Finding most recently updated symbol");

        EnhancedMarketSymbol* mostRecent = NULL;

        for(int i = 0; i < m_symbolsArray.Total(); i++) {
            EnhancedMarketSymbol* symbol = m_symbolsArray.At(i);
            if(mostRecent == NULL || symbol.updatedTime > mostRecent.updatedTime) {
                mostRecent = symbol;
            }
        }

        if(mostRecent != NULL) {
            Logify.Debug("Most recent symbol: " + mostRecent.name + " (updated: " + TimeToString(mostRecent.updatedTime) + ")");
        }

        return mostRecent;
    }
};

#endif // __CENHANCED_INDEXER_MQH__