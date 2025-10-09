 //###< Indexer.mq5>
#ifndef __CINDEXER_V2_MQH__
#define __CINDEXER_V2_MQH__

//+------------------------------------------------------------------+
//| Unified Financial Assets Indexer V2.0 - Complete Solution       |
//+------------------------------------------------------------------+
// This version combines both CIndexer and CEnhancedIndexer functionality
// into a single, comprehensive class that serves as the complete V2 solution

// Basic MQL5 includes for standard functions
#include <Object.mqh>
#include <Arrays/ArrayObj.mqh>
#include <Generic/HashMap.mqh>
#include <Strings/String.mqh>
#include <Json/JsonLib.mqh>
#include <Logify/Logify.mqh>

// Global Logify instance for logging
CLogify Logify;

// LOG_DEBUG macro - use Logify if available, fallback to Print
#ifndef LOG_DEBUG
    #ifdef LOGIFY_AVAILABLE
        #define LOG_DEBUG(text) Logify.Debug(text)
    #else
        #define LOG_DEBUG(text) Print("DEBUG: " + (string)text)
    #endif
#endif

// V2 Self-Contained Project includes
#include "SupportingTypes/Classes/CFinancialAsset.mqh"
#include "SupportingTypes/Structs/SExportConfiguration.mqh"
#include "SupportingTypes/Enums/ENUM_MARKET_SYMBOLS.mqh"
#include "SupportingTypes/Enums/ENUM_ASSET_TYPE.mqh"
#include "SupportingTypes/Enums/ENUM_SYMBOL_CATEGORY.mqh"
#include "SupportingTypes/Enums/ENUM_SYMBOL_STATUS.mqh"
#include "SupportingTypes/Enums/ENUM_EXPORT_DESTINATION.mqh"
#include "Utilities/StringJsonConverter.mqh"

// LightIndex integration (optional high-performance mode) - Temporarily disabled
// #include "LightIndex/Source/CLightIndexerBuilder.mqh"

//+------------------------------------------------------------------+
//| Unified Financial Assets Indexer Class V2.0                     |
//+------------------------------------------------------------------+
// This is the single source of truth for all V2 financial assets operations
// Combining basic indexing with enhanced analytics and export capabilities
class CIndexer
{
private:
    // Enhanced Data Storage (from CEnhancedIndexer + CIndexer)
    CArrayObj m_symbolsArray;                    // Array of all symbols
    CHashMap<string, int> m_nameToIndex;         // Map: name -> serial (for quick lookup)
    CHashMap<string, int> m_normalizedToIndex;   // Map: normalized -> serial
    CHashMap<int, CArrayObj*> m_categoryMap;     // Map: category -> symbols array
    CHashMap<string, CFinancialAsset*> m_assetsMap; // Map: name -> asset object (for compatibility)

    // LightIndex Integration (High-performance mode) - Temporarily disabled
    // CLightIndexer* m_lightIndexer;               // Optional light index for performance
    // bool m_useLightIndex;                        // Flag to enable light index mode

    // Counters and Status
    int m_serialCounter;                         // Serial number counter
    bool m_isInitialized;                        // Initialization status
    datetime m_lastUpdate;                       // Last update timestamp

    // Export Configuration (from CEnhancedIndexer)
    SExportConfiguration m_exportConfig;         // Export settings

public:
    //+------------------------------------------------------------------+
    //| Constructor                                                      |
    //+------------------------------------------------------------------+
    CIndexer(bool useLightIndex = false) : m_serialCounter(1000), m_isInitialized(false)//, m_useLightIndex(useLightIndex)
    {
        InitializeCategoryMap();
        InitializeExportConfig();
        // InitializeLightIndex(); // Temporarily disabled
        #ifdef LOGIFY_AVAILABLE
            Logify.Debug("Unified CIndexer V2.0 constructor called" + (useLightIndex ? " (with LightIndex)" : ""));
        #else
            Print("DEBUG: Unified CIndexer V2.0 constructor called" + (useLightIndex ? " (with LightIndex)" : ""));
        #endif
    }

    //+------------------------------------------------------------------+
    //| Destructor                                                       |
    //+------------------------------------------------------------------+
    ~CIndexer()
    {
        Clear();
        #ifdef LOGIFY_AVAILABLE
            Logify.Debug("Unified CIndexer V2.0 destructor called");
        #else
            Print("DEBUG: Unified CIndexer V2.0 destructor called");
        #endif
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
        #ifdef LOGIFY_AVAILABLE
            Logify.Debug("Category map initialized");
        #else
            Print("DEBUG: Category map initialized");
        #endif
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
        LOG_DEBUG("Export configuration initialized");
    }

    //+------------------------------------------------------------------+*
    //| Initialize Light Index (Optional high-performance mode)         |
    //+------------------------------------------------------------------+*
    // Temporarily disabled due to MQL5 compatibility issues
    /*
    void InitializeLightIndex()
    {
        m_lightIndexer = NULL;  // Initialize to NULL until explicitly enabled

        if(m_useLightIndex)
        {
            m_lightIndexer = new CLightIndexer();
            if(m_lightIndexer != NULL)
            {
                Logify.Debug("Light Index initialized for high-performance mode");
            }
            else
            {
                Logify.Error("Failed to initialize Light Index");
                m_useLightIndex = false;
            }
        }
    }
    */

    //+------------------------------------------------------------------+
    //| Build Index (Unified - Enhanced initialization)                 |
    //+------------------------------------------------------------------+
    bool BuildIndex(bool includeAllSymbols = true)
    {
        LOG_DEBUG("Starting unified index build...");

        Clear();
        int totalSymbols = SymbolsTotal(includeAllSymbols);
        int loadedCount = 0;

        Logify.Debug("Found " + IntegerToString(totalSymbols) + " total symbols in market");

        for(int i = 0; i < totalSymbols; i++)
        {
            string symbolName = SymbolName(i, includeAllSymbols);

            if(AddAsset(symbolName))
            {
                loadedCount++;
            }
        }

        m_isInitialized = true;
        m_lastUpdate = TimeCurrent();

        LOG_DEBUG("Successfully loaded " + IntegerToString(loadedCount) + " out of " + IntegerToString(totalSymbols) + " symbols");
        Logify.Info("Unified indexer V2.0 fully initialized with enhanced functionality");
        return loadedCount > 0;
    }

    //+------------------------------------------------------------------+
    //| Add New Asset (Enhanced version with rich data)                |
    //+------------------------------------------------------------------+
    bool AddAsset(const string symbolName)
    {
        Logify.Debug("Adding enhanced asset: " + symbolName);

        // Check for duplicates
        if(m_nameToIndex.ContainsKey(symbolName))
        {
            LOG_DEBUG("Asset " + symbolName + " already exists, skipping");
            return false;
        }

        // Create enhanced symbol with full data population
        CFinancialAsset* asset = new CFinancialAsset();
        asset.SetSerialNumber(++m_serialCounter);
        asset.SetAssetName(symbolName);
        asset.SetNormalizedName(NormalizeName(symbolName));
        asset.SetDescription(SymbolInfoString(symbolName, SYMBOL_DESCRIPTION));

        // Populate symbol data (enhanced version from CEnhancedIndexer)
        if(!PopulateAssetData(symbolName, asset))
        {
            delete asset;
            Logify.Debug("Failed to populate data for asset: " + symbolName);
            return false;
        }

        // Set enum for compatibility (like original CIndexer)
        asset.ESymbol = (ENUM_MARKET_SYMBOLS)asset.GetSerialNumber();

        // Add to all storage structures (combined from both indexers)
        m_symbolsArray.Add(asset);
        m_nameToIndex.Add(symbolName, asset.GetSerialNumber());
        m_normalizedToIndex.Add(asset.GetNormalizedName(), asset.GetSerialNumber());
        m_assetsMap.Add(symbolName, asset); // For HashMap access (basic indexer compatibility)

        // Add to category map (enhanced indexer functionality)
        ENUM_ASSET_TYPE assetType = asset.GetAssetType();
        CArrayObj* categoryArray = NULL;
        if(m_categoryMap.TryGetValue((int)assetType, categoryArray) && categoryArray != NULL)
        {
            categoryArray.Add(asset);
        }

        Logify.Debug("Enhanced asset " + symbolName + " added successfully with serial: " + IntegerToString(asset.GetSerialNumber()));
        Logify.Info("Asset categorized as: " + GetAssetTypeName(asset.GetAssetType()));

        return true;
    }

    //+------------------------------------------------------------------+
    //| Populate Asset Data (Enhanced - from CEnhancedIndexer)          |
    //+------------------------------------------------------------------+
    bool PopulateAssetData(const string symbolName, CFinancialAsset* asset)
    {
        Logify.Debug("Populating rich data for asset: " + symbolName);

        // Check if symbol is valid (enhanced checking)
        if(!SymbolInfoInteger(symbolName, SYMBOL_SELECT))
        {
            asset.SetTradable(false);
            Logify.Debug("Asset " + symbolName + " is not selected/available");
        }

        // Detect category (enhanced detection from CEnhancedIndexer)
        asset.SetAssetType(DetectAssetType(symbolName));

        // Comprehensive trading specifications (enhanced data)
        asset.SetPoint(SymbolInfoDouble(symbolName, SYMBOL_POINT));
        asset.SetTickSize(SymbolInfoDouble(symbolName, SYMBOL_TRADE_TICK_SIZE));
        asset.SetTickValue(SymbolInfoDouble(symbolName, SYMBOL_TRADE_TICK_VALUE));
        asset.SetDigits((int)SymbolInfoInteger(symbolName, SYMBOL_DIGITS));
        asset.SetContractSize(SymbolInfoDouble(symbolName, SYMBOL_TRADE_CONTRACT_SIZE));
        asset.SetMinLot(SymbolInfoDouble(symbolName, SYMBOL_VOLUME_MIN));
        asset.SetMaxLot(SymbolInfoDouble(symbolName, SYMBOL_VOLUME_MAX));
        asset.SetLotStep(SymbolInfoDouble(symbolName, SYMBOL_VOLUME_STEP));
        asset.SetMarginRate(SymbolInfoDouble(symbolName, SYMBOL_MARGIN_INITIAL));

        // Currency detection (enhanced)
        DetectCurrencies(symbolName, asset);

        // Set timestamps (enhanced)
        asset.createdTime = TimeCurrent(); // Direct access for structs compatibility
        asset.updatedTime = TimeCurrent();

        Logify.Debug("Asset data population complete for: " + symbolName);
        return true;
    }

    //+------------------------------------------------------------------+
    //| Detect Asset Type (Enhanced - from CEnhancedIndexer)            |
    //+------------------------------------------------------------------+
    ENUM_ASSET_TYPE DetectAssetType(const string symbolName)
    {
        Logify.Debug("Enhanced category detection for: " + symbolName);

        string nameUpper = symbolName;
        StringToUpper(nameUpper);
        string description = SymbolInfoString(symbolName, SYMBOL_DESCRIPTION);
        StringToUpper(description);

        // FOREX detection - major pairs first (enhanced)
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

        // CRYPTO detection (enhanced)
        if(StringFind(nameUpper, "BTC") >= 0 || StringFind(nameUpper, "ETH") >= 0 ||
           StringFind(nameUpper, "XRP") >= 0 || StringFind(nameUpper, "LTC") >= 0 ||
           StringFind(nameUpper, "ADA") >= 0 || StringFind(nameUpper, "DOT") >= 0)
        {
            Logify.Debug("Detected CRYPTO: " + symbolName);
            return ASSET_TYPE_CRYPTO;
        }

        // INDICES detection (comprehensive)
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

        // COMMODITIES detection (comprehensive)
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

        // STOCKS detection
        if(StringLen(symbolName) >= 2 && StringLen(symbolName) <= 6)
        {
            if(StringFind(nameUpper, "USD") == -1 && StringFind(nameUpper, "EUR") == -1 &&
               StringFind(nameUpper, "JPY") == -1 && StringFind(nameUpper, "BTC") == -1 &&
               StringFind(nameUpper, "ETH") == -1 && StringFind(nameUpper, "XAU") == -1)
            {
                Logify.Debug("Detected STOCKS: " + symbolName);
                return ASSET_TYPE_STOCK;
            }
        }

        // ETF detection (restored)
        if(StringFind(nameUpper, "ETF") >= 0 ||
           StringFind(description, "ETF") >= 0 ||
           StringFind(nameUpper, "SPY") >= 0 || StringFind(nameUpper, "QQQ") >= 0 ||
           StringFind(nameUpper, "VOO") >= 0 || StringFind(nameUpper, "LQD") >= 0 ||
           StringFind(nameUpper, "GLD") >= 0)
        {
            Logify.Debug("Detected ETF: " + symbolName);
            return ASSET_TYPE_ETF;
        }

        // FUTURES detection (restored)
        if(StringFind(nameUpper, "FUT") >= 0 || StringFind(nameUpper, "M2K") >= 0 ||
           StringFind(nameUpper, "MES") >= 0 || StringFind(nameUpper, "MGC") >= 0 ||
           StringFind(description, "FUTURE") >= 0)
        {
            Logify.Debug("Detected FUTURES: " + symbolName);
            return ASSET_TYPE_FUTURES;
        }

        Logify.Debug("Category UNKNOWN for: " + symbolName);
        return ASSET_TYPE_UNKNOWN;
    }

    //+------------------------------------------------------------------+
    //| Detect Currencies (from CEnhancedIndexer)                       |
    //+------------------------------------------------------------------+
    void DetectCurrencies(const string symbolName, CFinancialAsset* asset)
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
                if(asset.baseCurrency == "")
                {
                    asset.baseCurrency = currencies[i];
                }
                else
                {
                    asset.quoteCurrency = currencies[i];
                    break;
                }
            }
        }

        // If currencies not detected, use name as is
        if(asset.baseCurrency == "") asset.baseCurrency = nameUpper;
        if(asset.quoteCurrency == "") asset.quoteCurrency = "UNKNOWN";

        Logify.Debug("Currencies detected - Base: " + asset.baseCurrency + ", Quote: " + asset.quoteCurrency);
    }

    //+------------------------------------------------------------------+
    //| Normalize Name (from basic CIndexer)                             |
    //+------------------------------------------------------------------+
    string NormalizeName(const string name)
    {
        Logify.Debug("Normalizing asset name: " + name);

        string result = name;

        // Remove unwanted characters
        StringReplace(result, ".", "");
        StringReplace(result, "-", "_");
        StringReplace(result, " ", "_");
        StringReplace(result, "/", "_");

        // Convert to uppercase
        StringToUpper(result);

        // Add prefix if necessary
        if(StringLen(result) > 0 && (result[0] >= '0' && result[0] <= '9'))
            result = "SYMBOL_" + result;

        string finalResult = "SYMBOL_" + result;
        Logify.Debug("Normalized: " + name + " -> " + finalResult);

        return finalResult;
    }

    //+------------------------------------------------------------------+
    //| Search Methods (Unified from both indexers)                     |
    //+------------------------------------------------------------------+

    // HashMap search (from basic CIndexer for compatibility)
    CFinancialAsset* FindAssetByName(string name)
    {
        CFinancialAsset* asset = NULL;
        if(m_assetsMap.TryGetValue(name, asset))
            return asset;
        return NULL;
    }

    // Array-based search by serial (from basic CIndexer)
    CFinancialAsset* FindAssetBySerial(int serial)
    {
        for(int i = 0; i < m_symbolsArray.Total(); i++)
        {
            CObject* obj = m_symbolsArray.At(i);
            CFinancialAsset* asset = obj;
            if(asset != NULL && asset.GetSerialNumber() == serial)
                return asset;
        }
        return NULL;
    }

    // Category search (from CEnhancedIndexer)
    CArrayObj* FindAssetsByCategory(ENUM_ASSET_TYPE category)
    {
        Logify.Debug("Searching for assets by category: " + GetAssetTypeName(category));
        CArrayObj* result = NULL;
        if(m_categoryMap.TryGetValue((int)category, result))
            return result;
        return NULL;
    }

    // Currency search (from CEnhancedIndexer)
    CArrayObj* FindAssetsByCurrency(const string currency, bool searchBase = true)
    {
        Logify.Debug("Searching for assets by currency: " + currency + " (base: " + (searchBase ? "true" : "false") + ")");

        CArrayObj* result = new CArrayObj();
        string currencyUpper = currency;
        StringToUpper(currencyUpper);

        for(int i = 0; i < m_symbolsArray.Total(); i++)
        {
            CFinancialAsset* asset = m_symbolsArray.At(i);

            if(searchBase && asset.baseCurrency == currencyUpper)
            {
                result.Add(asset);
            }
            else if(!searchBase && asset.quoteCurrency == currencyUpper)
            {
                result.Add(asset);
            }
        }

        Logify.Debug("Found " + IntegerToString(result.Total()) + " assets for currency: " + currency);
        return result;
    }

    //+------------------------------------------------------------------+
    //| Analytics Methods (Enhanced from CEnhancedIndexer)              |
    //+------------------------------------------------------------------+

    int GetCategoryCount(ENUM_ASSET_TYPE category)
    {
        CArrayObj* categoryArray = NULL;
        if(m_categoryMap.TryGetValue((int)category, categoryArray))
            return (categoryArray != NULL) ? categoryArray.Total() : 0;
        return 0;
    }

    void PrintDetailedStatistics()
    {
        Logify.Info("=== Unified Financial Assets Indexer V2.0 Statistics ===");
        Logify.Info("Total Assets: " + IntegerToString(m_symbolsArray.Total()));
        Logify.Info("Last Update: " + TimeToString(m_lastUpdate));
        Logify.Info("Initialization Status: " + (m_isInitialized ? "Complete" : "Incomplete"));
        Logify.Info("Serial Counter: " + IntegerToString(m_serialCounter));

        // Category breakdown (all 8 categories)
        Logify.Info("\\nCategory Breakdown:");
        Logify.Info("  FOREX Pairs: " + IntegerToString(GetCategoryCount(ASSET_TYPE_FOREX)));
        Logify.Info("  Commodities: " + IntegerToString(GetCategoryCount(ASSET_TYPE_COMMODITY)));
        Logify.Info("  Cryptocurrencies: " + IntegerToString(GetCategoryCount(ASSET_TYPE_CRYPTO)));
        Logify.Info("  Stocks: " + IntegerToString(GetCategoryCount(ASSET_TYPE_STOCK)));
        Logify.Info("  Indices: " + IntegerToString(GetCategoryCount(ASSET_TYPE_INDEX)));
        Logify.Info("  ETFs: " + IntegerToString(GetCategoryCount(ASSET_TYPE_ETF)));
        Logify.Info("  Futures: " + IntegerToString(GetCategoryCount(ASSET_TYPE_FUTURES)));
        Logify.Info("  Unknown: " + IntegerToString(GetCategoryCount(ASSET_TYPE_UNKNOWN)));

        // Trading status (from CEnhancedIndexer)
        int tradableCount = 0;
        for(int i = 0; i < m_symbolsArray.Total(); i++)
        {
            CFinancialAsset* asset = m_symbolsArray.At(i);
            if(asset.IsTradable()) tradableCount++;
        }
        Logify.Info("\\nTrading Status:");
        Logify.Info("  Tradable Assets: " + IntegerToString(tradableCount));
        Logify.Info("  Non-Tradable Assets: " + IntegerToString(m_symbolsArray.Total() - tradableCount));

        Logify.Info("\\nStorage Details:");
        Logify.Info("  Name HashMap Size: " + IntegerToString(m_assetsMap.Count()));
        Logify.Info("  Serial Index Map Size: " + IntegerToString(m_nameToIndex.Count()));
        Logify.Info("  Normalized Index Map Size: " + IntegerToString(m_normalizedToIndex.Count()));
        Logify.Info("  Category Maps Count: " + IntegerToString(m_categoryMap.Count()));
    }

    //+------------------------------------------------------------------+
    //| Export Methods (Combined from both indexers)                    |
    //+------------------------------------------------------------------+

    string ExportToJSON(bool includeDetails = true)
    {
        // Fallback logging if Logify is not available
        #ifdef LOGIFY_AVAILABLE
            Logify.Debug("Exporting to enhanced JSON with details: " + (includeDetails ? "true" : "false"));
        #else
            Print("DEBUG: Exporting to enhanced JSON with details: " + (includeDetails ? "true" : "false"));
        #endif

        // Check if JSON library is available
        MQL5_Json::JsonDocument rootDoc;

        #ifdef JSONLIB_AVAILABLE
            // Create JSON document
            rootDoc = MQL5_Json::JsonNewObject();
        #else
            // Fallback to simple JSON-like string format
            Print("WARNING: JSON library not available, using fallback format");
            string fallbackResult = "{\n";
            fallbackResult += "  \"version\": \"2.0.0\",\n";
            fallbackResult += "  \"total_assets\": " + IntegerToString(m_symbolsArray.Total()) + ",\n";
            fallbackResult += "  \"generated_date\": \"" + TimeToString(TimeCurrent()) + "\",\n";
            fallbackResult += "  \"platform\": \"MT5\",\n";
            fallbackResult += "  \"exporter\": \"Unified CIndexer V2.0\",\n";
            fallbackResult += "  \"assets\": [\n";

            for(int i = 0; i < m_symbolsArray.Total(); i++)
            {
                CFinancialAsset* asset = m_symbolsArray.At(i);
                if(asset == NULL) continue;

                fallbackResult += "    {\n";
                fallbackResult += "      \"serial_number\": " + IntegerToString(asset.GetSerialNumber()) + ",\n";
                fallbackResult += "      \"asset_name\": \"" + asset.GetAssetName() + "\",\n";
                fallbackResult += "      \"normalized_name\": \"" + asset.GetNormalizedName() + "\",\n";
                fallbackResult += "      \"asset_type\": " + IntegerToString(asset.GetAssetType()) + ",\n";
                fallbackResult += "      \"asset_type_name\": \"" + GetAssetTypeName(asset.GetAssetType()) + "\",\n";
                fallbackResult += "      \"base_currency\": \"" + asset.baseCurrency + "\",\n";
                fallbackResult += "      \"quote_currency\": \"" + asset.quoteCurrency + "\",\n";
                fallbackResult += "      \"is_tradable\": " + (asset.IsTradable() ? "true" : "false") + "\n";

                if(includeDetails)
                {
                    fallbackResult += ",\n      \"trading_details\": {\n";
                    fallbackResult += "        \"point\": " + DoubleToString(asset.GetPoint(), 8) + ",\n";
                    fallbackResult += "        \"tick_size\": " + DoubleToString(asset.GetTickSize(), 8) + ",\n";
                    fallbackResult += "        \"tick_value\": " + DoubleToString(asset.GetTickValue(), 8) + ",\n";
                    fallbackResult += "        \"digits\": " + IntegerToString(asset.GetDigits()) + ",\n";
                    fallbackResult += "        \"contract_size\": " + DoubleToString(asset.GetContractSize(), 2) + ",\n";
                    fallbackResult += "        \"min_lot\": " + DoubleToString(asset.GetMinLot(), 2) + ",\n";
                    fallbackResult += "        \"max_lot\": " + DoubleToString(asset.GetMaxLot(), 2) + ",\n";
                    fallbackResult += "        \"lot_step\": " + DoubleToString(asset.GetLotStep(), 2) + "\n";
                    fallbackResult += "      }\n";
                }
                else
                {
                    fallbackResult += "\n";
                }

                fallbackResult += "    }";
                if(i < m_symbolsArray.Total() - 1)
                    fallbackResult += ",";
                fallbackResult += "\n";
            }

            fallbackResult += "  ]\n";
            fallbackResult += "}\n";
            return fallbackResult;
        #endif

        // V2.0 Schema reference for self-description and cross-platform validation
        rootDoc.GetRoot().Set("$schema", "https://github.com/supernova/mql5-indexer/financial-assets-schema-v2.json");

        // Enhanced header information
        rootDoc.GetRoot().Set("version", "2.0.0");
        rootDoc.GetRoot().Set("generated_date", TimeToString(TimeCurrent()));
        rootDoc.GetRoot().Set("total_assets", (long)m_symbolsArray.Total());
        rootDoc.GetRoot().Set("platform", "MT5");
        rootDoc.GetRoot().Set("exporter", "Unified CIndexer V2.0");

        // Assets array with enhanced schema
        MQL5_Json::JsonDocument assetsArrayDoc = MQL5_Json::JsonNewArray();

        for(int i = 0; i < m_symbolsArray.Total(); i++)
        {
            CFinancialAsset* asset = m_symbolsArray.At(i);
            if(asset == NULL) continue;

            MQL5_Json::JsonDocument assetDoc = MQL5_Json::JsonNewObject();

            // Comprehensive asset information
            assetDoc.GetRoot().Set("serial_number", (long)asset.GetSerialNumber());
            assetDoc.GetRoot().Set("asset_name", asset.GetAssetName());
            assetDoc.GetRoot().Set("normalized_name", asset.GetNormalizedName());
            assetDoc.GetRoot().Set("description", asset.GetDescription());
            assetDoc.GetRoot().Set("enum_symbol", (long)asset.ESymbol);
            assetDoc.GetRoot().Set("asset_type", (long)asset.GetAssetType());
            assetDoc.GetRoot().Set("asset_type_name", GetAssetTypeName(asset.GetAssetType()));
            assetDoc.GetRoot().Set("base_currency", asset.baseCurrency);
            assetDoc.GetRoot().Set("quote_currency", asset.quoteCurrency);
            assetDoc.GetRoot().Set("is_tradable", asset.IsTradable());
            assetDoc.GetRoot().Set("is_visible", asset.IsVisible());

            // Enhanced trading details
            if(includeDetails)
            {
                MQL5_Json::JsonDocument detailsDoc = MQL5_Json::JsonNewObject();
                detailsDoc.GetRoot().Set("point", asset.GetPoint());
                detailsDoc.GetRoot().Set("tick_size", asset.GetTickSize());
                detailsDoc.GetRoot().Set("tick_value", asset.GetTickValue());
                detailsDoc.GetRoot().Set("digits", (long)asset.GetDigits());
                detailsDoc.GetRoot().Set("contract_size", asset.GetContractSize());
                detailsDoc.GetRoot().Set("min_lot", asset.GetMinLot());
                detailsDoc.GetRoot().Set("max_lot", asset.GetMaxLot());
                detailsDoc.GetRoot().Set("lot_step", asset.GetLotStep());
                detailsDoc.GetRoot().Set("margin_rate", asset.GetMarginRate());
                detailsDoc.GetRoot().Set("created_time", TimeToString(asset.GetCreatedTime()));
                detailsDoc.GetRoot().Set("updated_time", TimeToString(asset.GetUpdatedTime()));

                assetDoc.GetRoot().Set("trading_details", detailsDoc.GetRoot());
            }

            assetsArrayDoc.GetRoot().Add(assetDoc.GetRoot());
        }

        #ifdef JSONLIB_AVAILABLE
            rootDoc.GetRoot().Set("financial_assets", assetsArrayDoc.GetRoot());

            // Enhanced statistics
            MQL5_Json::JsonDocument statsDoc = MQL5_Json::JsonNewObject();
            statsDoc.GetRoot().Set("forex_pairs", (long)GetCategoryCount(ASSET_TYPE_FOREX));
            statsDoc.GetRoot().Set("commodities", (long)GetCategoryCount(ASSET_TYPE_COMMODITY));
            statsDoc.GetRoot().Set("cryptocurrencies", (long)GetCategoryCount(ASSET_TYPE_CRYPTO));
            statsDoc.GetRoot().Set("stocks", (long)GetCategoryCount(ASSET_TYPE_STOCK));
            statsDoc.GetRoot().Set("indices", (long)GetCategoryCount(ASSET_TYPE_INDEX));
            statsDoc.GetRoot().Set("etfs", (long)GetCategoryCount(ASSET_TYPE_ETF));
            statsDoc.GetRoot().Set("futures", (long)GetCategoryCount(ASSET_TYPE_FUTURES));
            statsDoc.GetRoot().Set("unknown", (long)GetCategoryCount(ASSET_TYPE_UNKNOWN));

            rootDoc.GetRoot().Set("statistics", statsDoc.GetRoot());

            // Enum definitions (from basic CIndexer)
            MQL5_Json::JsonDocument enumsDoc = MQL5_Json::JsonNewObject();
            const int enumCount = m_symbolsArray.Total();
            string enumKeys[];
            string enumValues[];
            ArrayResize(enumKeys, enumCount);
            ArrayResize(enumValues, enumCount);

            for(int i = 0; i < m_symbolsArray.Total(); i++)
            {
                CFinancialAsset* asset = m_symbolsArray.At(i);
                if(asset)
                {
                    enumKeys[i] = asset.GetNormalizedName();
                    enumValues[i] = IntegerToString(asset.GetSerialNumber());
                }
            }

            if(enumCount > 0)
            {
                MQL5_Json::JsonDocument enumArrayDoc = MQL5_Json::JsonNewArray();
                for(int i = 0; i < enumCount; i++)
                {
                    MQL5_Json::JsonDocument enumItemDoc = MQL5_Json::JsonNewObject();
                    enumItemDoc.GetRoot().Set("name", enumKeys[i]);
                    enumItemDoc.GetRoot().Set("value", enumValues[i]);
                    enumArrayDoc.GetRoot().Add(enumItemDoc.GetRoot());
                }
                enumsDoc.GetRoot().Set("defined_enums", enumArrayDoc.GetRoot());
            }

            rootDoc.GetRoot().Set("enum_definitions", enumsDoc.GetRoot());

            // Enhanced metadata
            MQL5_Json::JsonDocument metadataDoc = MQL5_Json::JsonNewObject();
            MQL5_Json::JsonDocument versionDoc = MQL5_Json::JsonNewObject();
            versionDoc.GetRoot().Set("value", "2.0.0");
            metadataDoc.GetRoot().Set("version", versionDoc.GetRoot());
            metadataDoc.GetRoot().Set("unified_indexer", true);
            metadataDoc.GetRoot().Set("total_categories", (long)8);
            metadataDoc.GetRoot().Set("last_update", TimeToString(m_lastUpdate));

            rootDoc.GetRoot().Set("metadata", metadataDoc.GetRoot());
        #endif

        // Convert to string
        string result;
        if(rootDoc.IsValid())
        {
            result = rootDoc.ToString(m_exportConfig.prettyPrint);
            Logify.Debug("Unified JSON export completed with " + IntegerToString(m_symbolsArray.Total()) + " assets");
            return result;
        }
        else
        {
            Logify.Error("Failed to create valid JSON document");
            return "{}";
        }
    }

    // Other export methods (kept for compatibility)
    string ExportToCStruct()
    {
        #ifdef LOGIFY_AVAILABLE
            Logify.Debug("Exporting to C structure");
        #else
            Print("DEBUG: Exporting to C structure");
        #endif

        string result = "// Unified Financial Assets Structure\n";
        result += "// Generated on: " + TimeToString(TimeCurrent()) + "\n\n";

        result += "typedef struct {\n";
        result += "    int serial_number;\n";
        result += "    char asset_name[64];\n";
        result += "    char normalized_name[64];\n";
        result += "    int asset_type;\n";
        result += "    time_t timestamp;\n";
        result += "    double point;\n";
        result += "    double contract_size;\n";
        result += "} EnhancedAsset;\n\n";

        result += "EnhancedAsset assets[] = {\n";

        for(int i = 0; i < m_symbolsArray.Total(); i++)
        {
            CFinancialAsset* asset = m_symbolsArray.At(i);
            if(asset)
            {
                string assetLine = "    {" +
                                 IntegerToString(asset.GetSerialNumber()) + ", " +
                                 "\"" + asset.GetAssetName() + "\", " +
                                 "\"" + asset.GetNormalizedName() + "\", " +
                                 IntegerToString(asset.GetAssetType()) + ", " +
                                 IntegerToString(asset.GetCreatedTime()) + ", " +
                                 DoubleToString(asset.GetPoint(), 5) + ", " +
                                 DoubleToString(asset.GetContractSize(), 2) + "}";

                result += assetLine;

                if(i < m_symbolsArray.Total() - 1)
                    result += ",\n";
                else
                    result += "\n";
            }
        }

        result += "};\n";
        result += "const int TOTAL_ASSETS = " + IntegerToString(m_symbolsArray.Total()) + ";\n";

        return result;
    }

    // Export with custom destination (from CEnhancedIndexer)
    bool ExportToDestination(ENUM_EXPORT_DESTINATION destination, string& result)
    {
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
                return false;
        }
    }

    //+------------------------------------------------------------------+
    //| Memory Management                                                |
    //+------------------------------------------------------------------+

    void Clear()
    {
        Logify.Debug("Clearing unified indexer data");

        // Clear array objects (assets)
        for(int i = 0; i < m_symbolsArray.Total(); i++)
        {
            CFinancialAsset* asset = m_symbolsArray.At(i);
            if(asset) delete asset;
        }
        m_symbolsArray.Clear();

        // Clear HashMaps
        m_nameToIndex.Clear();
        m_normalizedToIndex.Clear();
        m_assetsMap.Clear();

        // Clear category arrays
        for(int i = ASSET_TYPE_FOREX; i <= ASSET_TYPE_UNKNOWN; i++)
        {
            CArrayObj* categoryArray = NULL;
            if(m_categoryMap.TryGetValue(i, categoryArray) && categoryArray != NULL)
                categoryArray.Clear();
        }

        m_serialCounter = 1000;
        m_isInitialized = false;

        Logify.Debug("Unified indexer cleared");
    }

    //+------------------------------------------------------------------+
    //| Utility Methods                                                  |
    //+------------------------------------------------------------------+

    string GetAssetTypeName(ENUM_ASSET_TYPE assetType)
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

    int GetTotalAssetCount()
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

    // Export implementation (from CEnhancedIndexer)
    bool ExportToFile(string& result)
    {
        #ifdef LOGIFY_AVAILABLE
            Logify.Debug("Exporting to file: " + m_exportConfig.filePath);
        #else
            Print("DEBUG: Exporting to file: " + m_exportConfig.filePath);
        #endif

        string data = ExportToJSON();
        int fileHandle = FileOpen(m_exportConfig.filePath, FILE_WRITE|FILE_TXT);

        if(fileHandle != INVALID_HANDLE)
        {
            FileWriteString(fileHandle, data);
            FileClose(fileHandle);
            result = "Data exported to file: " + m_exportConfig.filePath;
            #ifdef LOGIFY_AVAILABLE
                Logify.Debug("File export successful");
            #else
                Print("DEBUG: File export successful");
            #endif
            return true;
        }
        else
        {
            result = "Failed to open file: " + m_exportConfig.filePath + " (Error: " + IntegerToString(GetLastError()) + ")";
            #ifdef LOGIFY_AVAILABLE
                Logify.Debug("File export failed");
            #else
                Print("DEBUG: File export failed");
            #endif
            return false;
        }
    }

    // Export stubs (for interface completeness)
    bool ExportToDatabase(string& result) { result = "Database export not implemented"; return false; }
    bool ExportToWebSocket(string& result) { result = "WebSocket export not implemented"; return false; }

    //+------------------------------------------------------------------+
    //| LightIndex Methods (High-performance mode) - Temporarily disabled |
    //+------------------------------------------------------------------+
    // Temporarily disabled due to MQL5 compatibility issues
    /*
    // Check if light index mode is enabled - Temporarily disabled
    // bool IsLightIndexEnabled() const { return m_useLightIndex; }

    // Get reference to light indexer (for advanced usage) - Temporarily disabled
    // CLightIndexer* GetLightIndexer() const { return m_lightIndexer; }

    // Enable/disable light index mode (call before BuildIndex)
    void EnableLightIndex(bool enable = true)
    {
        if(enable != m_useLightIndex)
        {
            m_useLightIndex = enable;
            if(enable)
            {
                InitializeLightIndex();
            }
            else
            {
                if(m_lightIndexer != NULL)
                {
                    delete m_lightIndexer;
                    m_lightIndexer = NULL;
                }
            }
            Logify.Info("LightIndex mode " + (enable ? "enabled" : "disabled"));
        }
    }

    // Build index with optional activation of light index - Temporarily disabled
    // bool BuildIndexEnhanced(bool includeAllSymbols = true, bool enableLightIndex = false) { return BuildIndex(includeAllSymbols); }
    */

    //+------------------------------------------------------------------+
    //| Hybrid Methods (Unified API for both modes) - Temporarily disabled |
    //+------------------------------------------------------------------+
    // Temporarily disabled due to MQL5 compatibility issues
    /*
    // Get symbol enum (uses light index if available, falls back to full index)
    ENUM_LIGHT_SYMBOLS GetSymbolEnum_Light(string symbol)
    {
        if(m_useLightIndex && m_lightIndexer != NULL)
        {
            return m_lightIndexer.GetSymbolEnum(symbol);
        }

        // Fallback to full index mapping (const-safe)
        return LIGHT_SYMBOL_UNKNOWN; // Simplified for const safety
    }

    // Get symbol name (uses light index if available, falls back to full index)
    string GetSymbolName_Light(ENUM_LIGHT_SYMBOLS enumSymbol)
    {
        if(m_useLightIndex && m_lightIndexer != NULL)
        {
            return m_lightIndexer.GetSymbolName(enumSymbol);
        }

        // Fallback to full index lookup by serial (const-safe)
        return ""; // Simplified for const safety
    }

    // Enhanced statistics including light index info - Temporarily disabled
    // void PrintEnhancedStatistics() { PrintDetailedStatistics(); }
    */
};

#endif // __CINDEXER_V2_MQH__
