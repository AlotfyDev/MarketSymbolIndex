#ifndef __CENHANCED_INDEXER_V2_MQH__
#define __CENHANCED_INDEXER_V2_MQH__

//+------------------------------------------------------------------+
//| Enhanced Financial Assets Indexer V2.0                          |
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

// V2 Self-Contained Project includes
#include "SupportingTypes/Classes/CFinancialAsset.mqh"
#include "SupportingTypes/Structs/SExportConfiguration.mqh"
#include "SupportingTypes/Enums/ENUM_MARKET_SYMBOLS.mqh"
#include "SupportingTypes/Enums/ENUM_ASSET_TYPE.mqh"
#include "SupportingTypes/Enums/ENUM_SYMBOL_CATEGORY.mqh"
#include "SupportingTypes/Enums/ENUM_SYMBOL_STATUS.mqh"
#include "SupportingTypes/Enums/ENUM_EXPORT_DESTINATION.mqh"
#include "Utilities/StringJsonConverter.mqh"

//+------------------------------------------------------------------+
//| Enhanced Financial Assets Indexer Class V2.0                    |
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
    CEnhancedIndexer() : m_serialCounter(1000), m_isInitialized(false)
    {
        InitializeCategoryMap();
        InitializeExportConfig();
        Logify.Debug("CEnhancedIndexer constructor called");
    }

    //+------------------------------------------------------------------+
    //| Destructor                                                       |
    //+------------------------------------------------------------------+
    ~CEnhancedIndexer()
    {
        Clear();
        Logify.Debug("CEnhancedIndexer destructor called");
    }

    //+------------------------------------------------------------------+
    //| Initialize Category Map                                          |
    //+------------------------------------------------------------------+
    void InitializeCategoryMap()
    {
        for(int i = ASSET_TYPE_FOREX; i <= ASSET_TYPE_UNKNOWN; i++)
        {
            m_categoryMap.Add(i, new CArrayObj());
        }
        Logify.Debug("Category map initialized");
    }

    //+------------------------------------------------------------------+
    //| Initialize Export Configuration                                  |
    //+------------------------------------------------------------------+
    void InitializeExportConfig()
    {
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
    bool BuildIndex(bool includeAllSymbols = true)
    {
        Logify.Debug("Starting enhanced index build...");

        Clear();
        int totalSymbols = SymbolsTotal(includeAllSymbols);
        int loadedCount = 0;

        Logify.Debug("Found " + IntegerToString(totalSymbols) + " total symbols in market");

        for(int i = 0; i < totalSymbols; i++)
        {
            string symbolName = SymbolName(i, includeAllSymbols);

            if(AddSymbol(symbolName))
            {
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
    bool AddSymbol(const string symbolName)
    {
        Logify.Debug("Adding symbol: " + symbolName);

        // Check for duplicates
        if(m_nameToIndex.ContainsKey(symbolName))
        {
            Logify.Debug("Symbol " + symbolName + " already exists, skipping");
            return false;
        }

        // Create enhanced symbol structure
        CFinancialAsset* symbol = new CFinancialAsset();
        symbol.SetSerialNumber(++m_serialCounter);
        symbol.SetAssetName(symbolName);
        symbol.SetNormalizedName(NormalizeSymbolName(symbolName));
        symbol.SetDescription(SymbolInfoString(symbolName, SYMBOL_DESCRIPTION));

        // Populate symbol data
        if(!PopulateSymbolData(symbolName, symbol))
        {
            delete symbol;
            Logify.Debug("Failed to populate data for symbol: " + symbolName);
            return false;
        }

        // Add to storage structures
        m_symbolsArray.Add(symbol);
        m_nameToIndex.Add(symbolName, symbol.serialNumber);
        m_normalizedToIndex.Add(symbol.normalizedName, symbol.serialNumber);

        // Add to category map
        CArrayObj* categoryArray = m_categoryMap.Get(symbol.assetType);
        if(categoryArray != NULL)
        {
            categoryArray.Add(symbol);
        }

        Logify.Debug("Symbol " + symbolName + " added successfully with serial: " + IntegerToString(symbol.serialNumber));
        return true;
    }

    //+------------------------------------------------------------------+
    //| Populate Symbol Data                                             |
    //+------------------------------------------------------------------+
    bool PopulateSymbolData(const string symbolName, CFinancialAsset* symbol)
    {
        Logify.Debug("Populating data for symbol: " + symbolName);

        // Check if symbol is valid
        if(!SymbolInfoInteger(symbolName, SYMBOL_SELECT))
        {
            symbol.isTradable = false;
            Logify.Debug("Symbol " + symbolName + " is not selected/available");
        }

        // Detect category
        symbol.assetType = DetectSymbolCategory(symbolName);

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
    ENUM_ASSET_TYPE DetectSymbolCategory(const string symbolName)
    {
        Logify.Debug("Detecting category for: " + symbolName);

        string nameUpper = symbolName;
        StringToUpper(nameUpper);
        string description = SymbolInfoString(symbolName, SYMBOL_DESCRIPTION);
        StringToUpper(description);

        // FOREX detection - major pairs first
        string majorPairs[] = {"EURUSD", "GBPUSD", "USDJPY", "USDCHF", "USDCAD", "AUDUSD", "NZDUSD"};
        for(int i = 0; i < ArraySize(majorPairs); i++)
        {
            if(nameUpper == majorPairs[i])
            {
                Logify.Debug("Detected FOREX (major pair): " + symbolName);
                return ASSET_TYPE_FOREX;
            }
        }

        // FOREX detection - general currency pairs
        if(StringFind(nameUpper, "USD") >= 0 && StringLen(nameUpper) == 6)
        {
            Logify.Debug("Detected FOREX (currency pair): " + symbolName);
            return ASSET_TYPE_FOREX;
        }

        // CRYPTO detection
        if(StringFind(nameUpper, "BTC") >= 0 || StringFind(nameUpper, "ETH") >= 0 ||
           StringFind(nameUpper, "XRP") >= 0 || StringFind(nameUpper, "LTC") >= 0 ||
           StringFind(nameUpper, "ADA") >= 0 || StringFind(nameUpper, "DOT") >= 0)
        {
            Logify.Debug("Detected CRYPTO: " + symbolName);
            return ASSET_TYPE_CRYPTO;
        }

        // INDICES detection
        if(StringFind(description, "INDEX") >= 0 || StringFind(nameUpper, "INDEX") >= 0 ||
           StringFind(nameUpper, ".IO") >= 0 || StringFind(nameUpper, "SPX") >= 0 ||
           StringFind(nameUpper, "NASDAQ") >= 0 || StringFind(nameUpper, "FTSE") >= 0 ||
           StringFind(nameUpper, "DAX") >= 0 || StringFind(nameUpper, "CAC") >= 0 ||
           StringFind(nameUpper, "NKY") >= 0 || StringFind(nameUpper, "HSI") >= 0 ||
           StringFind(nameUpper, "ASX") >= 0 || StringFind(nameUpper, "VIX") >= 0)
        {
            Logify.Debug("Detected INDICES: " + symbolName);
            return ASSET_TYPE_INDEX;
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
           StringFind(nameUpper, "LEAD") >= 0)
        {
            Logify.Debug("Detected COMMODITIES: " + symbolName);
            return ASSET_TYPE_COMMODITY;
        }

        // STOCKS detection - typically 3-6 letter codes
        if(StringLen(symbolName) >= 2 && StringLen(symbolName) <= 6)
        {
            // Check if it looks like a stock symbol (not containing common patterns)
            if(StringFind(upperName, "USD") == -1 && StringFind(upperName, "EUR") == -1 &&
               StringFind(upperName, "JPY") == -1 && StringFind(upperName, "BTC") == -1 &&
               StringFind(upperName, "ETH") == -1 && StringFind(upperName, "XAU") == -1)
            {
                Logify.Debug("Detected STOCKS: " + symbolName);
                return ASSET_TYPE_STOCK;
            }
        }

        // ETF detection - Exchange Traded Funds
        if(StringFind(upperName, "ETF") >= 0 ||
           StringFind(description, "ETF") >= 0 ||
           StringFind(nameUpper, "SPY") >= 0 ||   // S&P 500 ETF
           StringFind(nameUpper, "QQQ") >= 0 ||   // Nasdaq 100 ETF
           StringFind(nameUpper, "VOO") >= 0 ||   // Vanguard S&P 500
           StringFind(nameUpper, "EFA") >= 0 ||   // MSCI EAFE ETF
           StringFind(nameUpper, "VGK") >= 0 ||   // Vanguard FTSE Europe
           StringFind(nameUpper, "VWO") >= 0 ||   // Vanguard FTSE Emerging
           StringFind(nameUpper, "LQD") >= 0 ||   // iShares Investment Grade
           StringFind(nameUpper, "HYG") >= 0 ||   // High Yield Corporate
           StringFind(nameUpper, "TLT") >= 0 ||   // 20+ Year Treasury Bond
           StringFind(nameUpper, "IEF") >= 0 ||   // 7-10 Year Treasury
           StringFind(nameUpper, "SHY") >= 0 ||   // 1-3 Year Treasury
           StringFind(nameUpper, "VNQ") >= 0 ||   // Vanguard Real Estate
           StringFind(nameUpper, "IAU") >= 0 ||   // iShares Gold Trust
           StringFind(nameUpper, "GLD") >= 0)     // SPDR Gold Shares
        {
            Logify.Debug("Detected ETF: " + symbolName);
            return ASSET_TYPE_ETF;
        }

        // FUTURES detection - Futures contracts
        if(StringFind(upperName, "FUT") >= 0 ||
           StringFind(upperName, "M2K") >= 0 ||
           StringFind(upperName, "MES") >= 0 ||
           StringFind(upperName, "MGC") >= 0 ||
           StringFind(upperName, "MCL") >= 0 ||
           StringFind(upperName, "MNQ") >= 0 ||
           StringFind(description, "FUTURE") >= 0 ||
           StringFind(description, "FUTURES") >= 0 ||
           StringLen(nameUpper) > 6 && (
               StringFind(nameUpper, "NQ") >= 0 && StringFind(nameUpper, "CME") >= 0 ||
               StringFind(upperName, "ES") >= 0 && StringFind(nameUpper, "CME") >= 0 ||
               StringFind(upperName, "GC") >= 0 && StringFind(nameUpper, "CMX") >= 0 ||
               StringFind(upperName, "CL") >= 0 && StringFind(nameUpper, "NYM") >= 0))
        {
            Logify.Debug("Detected FUTURES: " + symbolName);
            return ASSET_TYPE_FUTURES;
        }

        Logify.Debug("Category UNKNOWN for: " + symbolName);
        return ASSET_TYPE_UNKNOWN;
    }

    //+------------------------------------------------------------------+
    //| Detect Currencies                                                |
    //+------------------------------------------------------------------+
    void DetectCurrencies(const string symbolName, CFinancialAsset* symbol)
    {
        Logify.Debug("Detecting currencies for: " + symbolName);

        string nameUpper = symbolName;
        StringToUpper(nameUpper);

        // List of major currencies
        string currencies[] = {"USD", "EUR", "GBP", "JPY", "CHF", "CAD", "AUD", "NZD",
                              "CNY", "HKD", "SGD", "NOK", "SEK", "DKK", "TRY", "ZAR",
                              "MXN", "RUB", "INR", "BRL"};

        for(int i = 0; i < ArraySize(currencies); i++)
        {
            int pos = StringFind(nameUpper, currencies[i]);
            if(pos >= 0)
            {
                if(symbol.baseCurrency == "")
                {
                    symbol.baseCurrency = currencies[i];
                }
                else
                {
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
    string NormalizeSymbolName(const string symbolName)
    {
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
        if(StringLen(result) > 0 && (result[0] >= '0' && result[0] <= '9'))
        {
            result = "SYMBOL_" + result;
        }

        string finalResult = "SYM_" + result;
        Logify.Debug("Normalized: " + symbolName + " -> " + finalResult);

        return finalResult;
    }

    //+------------------------------------------------------------------+
    //| Search Methods                                                   |
    //+------------------------------------------------------------------+

    CFinancialAsset* FindByName(const string symbolName)
    {
        Logify.Debug("Searching for symbol by name: " + symbolName);

        if(m_nameToIndex.ContainsKey(symbolName))
        {
            int serial = m_nameToIndex.Get(symbolName);
            return FindBySerial(serial);
        }
        Logify.Debug("Symbol not found: " + symbolName);
        return NULL;
    }

    CFinancialAsset* FindByNormalizedName(const string normalizedName)
    {
        Logify.Debug("Searching for symbol by normalized name: " + normalizedName);

        if(m_normalizedToIndex.ContainsKey(normalizedName))
        {
            int serial = m_normalizedToIndex.Get(normalizedName);
            return FindBySerial(serial);
        }
        Logify.Debug("Normalized symbol not found: " + normalizedName);
        return NULL;
    }

    CFinancialAsset* FindBySerial(const int serialNumber)
    {
        Logify.Debug("Searching for symbol by serial: " + IntegerToString(serialNumber));

        for(int i = 0; i < m_symbolsArray.Total(); i++)
        {
            CFinancialAsset* symbol = m_symbolsArray.At(i);
            if(symbol.serialNumber == serialNumber)
            {
                Logify.Debug("Symbol found by serial: " + symbol.assetName);
                return symbol;
            }
        }
        Logify.Debug("Symbol not found by serial: " + IntegerToString(serialNumber));
        return NULL;
    }

    CArrayObj* FindByCategory(ENUM_ASSET_TYPE category)
    {
        Logify.Debug("Searching for symbols by category: " + GetAssetTypeName(category));
        return m_categoryMap.Get(category);
    }

    CArrayObj* FindByCurrency(const string currency, bool searchBase = true)
    {
        Logify.Debug("Searching for symbols by currency: " + currency + " (base: " + (searchBase ? "true" : "false") + ")");

        CArrayObj* result = new CArrayObj();
        string currencyUpper = currency;
        StringToUpper(currencyUpper);

        for(int i = 0; i < m_symbolsArray.Total(); i++)
        {
            CFinancialAsset* symbol = m_symbolsArray.At(i);

            if(searchBase && symbol.baseCurrency == currencyUpper)
            {
                result.Add(symbol);
            }
            else if(!searchBase && symbol.quoteCurrency == currencyUpper)
            {
                result.Add(symbol);
            }
        }

        Logify.Debug("Found " + IntegerToString(result.Total()) + " symbols for currency: " + currency);
        return result;
    }

    //+------------------------------------------------------------------+
    //| Analytics Methods                                                |
    //+------------------------------------------------------------------+

    int GetCategoryCount(ENUM_ASSET_TYPE category)
    {
        CArrayObj* categoryArray = m_categoryMap.Get(category);
        return (categoryArray != NULL) ? categoryArray.Total() : 0;
    }

    void PrintDetailedStatistics()
    {
        Logify.Info("=== Enhanced Index Statistics ===");
        Logify.Info("Total Symbols: " + IntegerToString(m_symbolsArray.Total()));
        Logify.Info("Last Update: " + TimeToString(m_lastUpdate));
        Logify.Info("Initialization Status: " + (m_isInitialized ? "Complete" : "Incomplete"));

        // Category breakdown
        Logify.Info("\\nCategory Breakdown:");
        Logify.Info("  FOREX Pairs: " + IntegerToString(GetCategoryCount(ASSET_TYPE_FOREX)));
        Logify.Info("  Indices: " + IntegerToString(GetCategoryCount(ASSET_TYPE_INDEX)));
        Logify.Info("  Commodities: " + IntegerToString(GetCategoryCount(ASSET_TYPE_COMMODITY)));
        Logify.Info("  Cryptocurrencies: " + IntegerToString(GetCategoryCount(ASSET_TYPE_CRYPTO)));
        Logify.Info("  Stocks: " + IntegerToString(GetCategoryCount(ASSET_TYPE_STOCK)));
        Logify.Info("  ETFs: " + IntegerToString(GetCategoryCount(ASSET_TYPE_ETF)));
        Logify.Info("  Futures: " + IntegerToString(GetCategoryCount(ASSET_TYPE_FUTURES)));
        Logify.Info("  Unknown: " + IntegerToString(GetCategoryCount(ASSET_TYPE_UNKNOWN)));

        // Trading status
        int tradableCount = 0;
        for(int i = 0; i < m_symbolsArray.Total(); i++)
        {
            CFinancialAsset* symbol = m_symbolsArray.At(i);
            if(symbol.IsTradable()) tradableCount++;
        }
        Logify.Info("\\nTrading Status:");
        Logify.Info("  Tradable Symbols: " + IntegerToString(tradableCount));
        Logify.Info("  Non-Tradable Symbols: " + IntegerToString(m_symbolsArray.Total() - tradableCount));
    }

    //+------------------------------------------------------------------+
    //| Export Methods                                                   |
    //+------------------------------------------------------------------+

    string ExportToJSON(bool includeDetails = true)
    {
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

        for(int i = 0; i < m_symbolsArray.Total(); i++)
        {
            SFinancialAsset* symbol = m_symbolsArray.At(i);
            if(symbol == NULL) continue;

            MQL5_Json::JsonDocument symbolDoc = MQL5_Json::JsonNewObject();

            // Basic symbol information
            symbolDoc.GetRoot().Set("serial_number", (long)symbol.serialNumber);
            symbolDoc.GetRoot().Set("name", symbol.assetName);
            symbolDoc.GetRoot().Set("normalized_name", symbol.normalizedName);
            symbolDoc.GetRoot().Set("description", symbol.description);
            symbolDoc.GetRoot().Set("category", symbol.assetType);
            symbolDoc.GetRoot().Set("base_currency", symbol.baseCurrency);
            symbolDoc.GetRoot().Set("quote_currency", symbol.quoteCurrency);
            symbolDoc.GetRoot().Set("is_tradable", symbol.isTradable);
            symbolDoc.GetRoot().Set("is_visible", symbol.isVisible);

            // Detailed trading information
            if(includeDetails)
            {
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
        statsDoc.GetRoot().Set("forex_pairs", (long)GetCategoryCount(ASSET_TYPE_FOREX));
        statsDoc.GetRoot().Set("indices", (long)GetCategoryCount(ASSET_TYPE_INDEX));
        statsDoc.GetRoot().Set("commodities", (long)GetCategoryCount(ASSET_TYPE_COMMODITY));
        statsDoc.GetRoot().Set("crypto", (long)GetCategoryCount(ASSET_TYPE_CRYPTO));
        statsDoc.GetRoot().Set("stocks", (long)GetCategoryCount(ASSET_TYPE_STOCK));
        statsDoc.GetRoot().Set("etfs", (long)GetCategoryCount(ASSET_TYPE_ETF));
        statsDoc.GetRoot().Set("futures", (long)GetCategoryCount(ASSET_TYPE_FUTURES));
        statsDoc.GetRoot().Set("unknown", (long)GetCategoryCount(ASSET_TYPE_UNKNOWN));

        rootDoc.GetRoot().Set("statistics", statsDoc.GetRoot());

        // Convert to string
        string result = "";
        MQL5_Json::JsonSerializer serializer;
        serializer.DocumentToJsonString(rootDoc, result, m_exportConfig.prettyPrint);

        Logify.Debug("JSON export completed with " + IntegerToString(m_symbolsArray.Total()) + " symbols");
        return result;
    }

    //+------------------------------------------------------------------+
    //| Export with Custom Destination                                   |
    //+------------------------------------------------------------------+
    bool ExportToDestination(ENUM_EXPORT_DESTINATION destination, string& result)
    {
        Logify.Debug("Exporting to destination: " + IntegerToString(destination));

        switch(destination)
        {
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
    //| Memory Management                                                |
    //+------------------------------------------------------------------+

    void Clear()
    {
        Logify.Debug("Clearing enhanced indexer data");

        for(int i = 0; i < m_symbolsArray.Total(); i++)
        {
            delete m_symbolsArray.At(i);
        }
        m_symbolsArray.Clear();
        m_nameToIndex.Clear();
        m_normalizedToIndex.Clear();

        // Clear category arrays
        for(int i = ASSET_TYPE_FOREX; i <= ASSET_TYPE_UNKNOWN; i++)
        {
            CArrayObj* categoryArray = m_categoryMap.Get(i);
            if(categoryArray != NULL)
            {
                categoryArray.Clear();
            }
        }

        m_serialCounter = 1000;
        m_isInitialized = false;

        Logify.Debug("Enhanced indexer cleared");
    }

    //+------------------------------------------------------------------+
    //| Utility Methods                                                  |
    //+------------------------------------------------------------------+

    string GetAssetTypeName(int assetType)
    {
        switch(assetType)
        {
            case ASSET_TYPE_FOREX: return "FOREX";
            case ASSET_TYPE_STOCK: return "STOCK";
            case ASSET_TYPE_INDEX: return "INDEX";
            case ASSET_TYPE_COMMODITY: return "COMMODITY";
            case ASSET_TYPE_CRYPTO: return "CRYPTO";
            case ASSET_TYPE_ETF: return "ETF";
            case ASSET_TYPE_FUTURES: return "FUTURES";
            default: return "UNKNOWN";
        }
    }

    int GetTotalSymbolCount()
    {
        return m_symbolsArray.Total();
    }

    bool IsInitialized()
    {
        return m_isInitialized;
    }

    datetime GetLastUpdate()
    {
        return m_lastUpdate;
    }
};

#endif // __CENHANCED_INDEXER_V2_MQH__
