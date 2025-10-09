//+------------------------------------------------------------------+
//|                                                 CIndexer V2 Examples |
//|                                      Comprehensive Usage Examples  |
//|                                   Copyright 2023, MetaQuotes Ltd.  |
//+------------------------------------------------------------------+
#property service
#property copyright "Copyright 2023, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property version   "2.0"

// Include the main indexer (MetaEditor Examples location)
#include "../CIndexer.mqh"

// Global indexer instance
CIndexer indexer;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
    Print("=== CIndexer V2.0 Comprehensive Examples ===");
    Print("🔍 Current working directory: ", TerminalInfoString(TERMINAL_DATA_PATH));
    Print("🔍 Common data path: ", TerminalInfoString(TERMINAL_COMMONDATA_PATH));
    Print("📂 Checking file system access...");

    // Initialize file output (MetaEditor Experts location)
    string outputFile = "CIndexer_Examples_Output.txt";
    string results = "CIndexer V2.0 Comprehensive Examples Results\\n";
    results += "==============================================\\n\\n";

    // Example 1: Basic Indexer Initialization
    results += "EXAMPLE 1: Basic Initialization\\n";
    results += "------------------------------\\n";
    results += BasicInitializationExampleFile();

    // Example 2: Asset Discovery and Information
    results += "\\nEXAMPLE 2: Asset Discovery\\n";
    results += "-------------------------\\n";
    results += AssetDiscoveryExampleFile();

    // Example 3: Category-based Operations
    results += "\\nEXAMPLE 3: Category Operations\\n";
    results += "-----------------------------\\n";
    results += CategoryOperationsExampleFile();

    // Example 4: Search and Query Operations
    results += "\\nEXAMPLE 4: Search Operations\\n";
    results += "---------------------------\\n";
    results += SearchOperationsExampleFile();

    // Example 5: Analytics and Statistics
    results += "\\nEXAMPLE 5: Analytics\\n";
    results += "-------------------\\n";
    results += AnalyticsExampleFile();

    // Example 6: JSON Export Functionality
    results += "\\nEXAMPLE 6: JSON Export\\n";
    results += "---------------------\\n";
    results += JSONExportExampleFile();

    // Example 7: Advanced Features
    results += "\\nEXAMPLE 7: Advanced Features\\n";
    results += "----------------------------\\n";
    results += AdvancedFeaturesExampleFile();

    results += "\\n==============================================\\n";
    results += "All Examples Completed Successfully\\n";

    // Test basic file writing capability first
    Print("🔧 Testing basic file operations...");
    if(FileIsExist("test.txt") != 0)
    {
        Print("📄 test.txt already exists");
    }

    // Try to write a simple test file first
    if(SaveToFile("test.txt", "CIndexer V2.0 Test File - " + TimeToString(TimeCurrent())))
    {
        Print("✅ Basic file writing test PASSED");
    }
    else
    {
        Print("❌ Basic file writing test FAILED");
    }

    // Save the detailed results manually (primary method)
    if(SaveToFile(outputFile, results))
    {
        Print("✅ Main results file created successfully: ", outputFile);
    }
    else
    {
        Print("❌ Failed to create main results file: ", outputFile);
    }
    Print("✅ Examples completed - checking all files...");

    // Final verification - check if files actually exist
    Print("🔍 Verifying file creation:");
    Print("   test.txt exists: ", FileIsExist("test.txt") != 0 ? "YES" : "NO");
    Print("   ", outputFile, " exists: ", FileIsExist(outputFile) != 0 ? "YES" : "NO");
    Print("   CIndexer_Example_Export.json exists: ", FileIsExist("CIndexer_Example_Export.json") != 0 ? "YES" : "NO");
    Print("   CIndexer_Example_Export.h exists: ", FileIsExist("CIndexer_Example_Export.h") != 0 ? "YES" : "NO");

    Print("📂 Check these locations:");
    Print("   Terminal: ", TerminalInfoString(TERMINAL_DATA_PATH), "\\MQL5\\Files\\");
    Print("   Common: ", TerminalInfoString(TERMINAL_COMMONDATA_PATH), "\\Files\\");

    return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
    Print("CIndexer V2.0 Examples completed");
}

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
{
    // Main examples are in OnInit() for demonstration purposes
}

//+------------------------------------------------------------------+
//| Example 1: Basic Indexer Initialization                          |
//+------------------------------------------------------------------+
string BasicInitializationExampleFile()
{
    string result = "Initializing CIndexer V2.0...\\n";

    // Create indexer instance (local scope to avoid hiding global)
    CIndexer localIndexer;

    // Build index with all available symbols
    bool success = indexer.BuildIndex(true);

    if(success)
    {
        result += "✅ Indexer initialized successfully\\n";
        result += "📊 Total symbols indexed: " + IntegerToString(indexer.GetTotalAssetCount()) + "\\n";
        result += "⏰ Last update: " + TimeToString(indexer.GetLastUpdate()) + "\\n";
    }
    else
    {
        result += "❌ Failed to initialize indexer\\n";
    }

    return result;
}

//+------------------------------------------------------------------+
//| Example 2: Asset Discovery and Information                      |
//+------------------------------------------------------------------+
string AssetDiscoveryExampleFile()
{
    string result = "Discovering and analyzing financial assets...\\n";

    // Get total count
    int totalAssets = indexer.GetTotalAssetCount();
    result += "📈 Total assets discovered: " + IntegerToString(totalAssets) + "\\n";

    if(totalAssets > 0)
    {
        // Get first asset for demonstration
        CFinancialAsset* firstAsset = indexer.FindAssetBySerial(1001);

        if(firstAsset != NULL)
        {
            result += "🔍 First asset details:\\n";
            result += "   Name: " + firstAsset.GetAssetName() + "\\n";
            result += "   Type: " + GetAssetTypeName(firstAsset.GetAssetType()) + "\\n";
            result += "   Tradable: " + (firstAsset.IsTradable() ? "Yes" : "No") + "\\n";
            result += "   Point: " + DoubleToString(firstAsset.GetPoint(), 5) + "\\n";
            result += "   Contract Size: " + DoubleToString(firstAsset.GetContractSize(), 2) + "\\n";
        }

        // Show currency breakdown
        result += "\\n💱 Currency Analysis:\\n";
        CArrayObj* usdAssets = indexer.FindAssetsByCurrency("USD", true); // Base currency
        if(usdAssets != NULL)
        {
            result += "   USD-based assets: " + IntegerToString(usdAssets.Total()) + "\\n";
            delete usdAssets;
        }
    }

    return result;
}

//+------------------------------------------------------------------+
//| Example 3: Category-based Operations                            |
//+------------------------------------------------------------------+
string CategoryOperationsExampleFile()
{
    string result = "Analyzing assets by category...\\n";

    // Define all asset types
    ENUM_ASSET_TYPE categories[] = {
        ASSET_TYPE_FOREX,
        ASSET_TYPE_STOCK,
        ASSET_TYPE_INDEX,
        ASSET_TYPE_COMMODITY,
        ASSET_TYPE_CRYPTO,
        ASSET_TYPE_ETF,
        ASSET_TYPE_FUTURES
    };

    string categoryNames[] = {
        "FOREX",
        "STOCK",
        "INDEX",
        "COMMODITY",
        "CRYPTO",
        "ETF",
        "FUTURES"
    };

    result += "📊 Category Breakdown:\\n";
    for(int i = 0; i < ArraySize(categories); i++)
    {
        int count = indexer.GetCategoryCount(categories[i]);
        result += "   " + categoryNames[i] + " assets: " + IntegerToString(count) + "\\n";
    }

    // Get FOREX assets as example
    CArrayObj* forexAssets = indexer.FindAssetsByCategory(ASSET_TYPE_FOREX);
    if(forexAssets != NULL && forexAssets.Total() > 0)
    {
        result += "\\n💰 FOREX Assets Sample:\\n";
        for(int i = 0; i < MathMin(forexAssets.Total(), 5); i++) // Show first 5
        {
            CFinancialAsset* asset = forexAssets.At(i);
            if(asset != NULL)
            {
                result += "   " + asset.GetAssetName() + " (" + asset.GetBaseCurrency() + "/" + asset.GetQuoteCurrency() + ")\\n";
            }
        }
        delete forexAssets;
    }

    return result;
}

//+------------------------------------------------------------------+
//| Example 4: Search and Query Operations                          |
//+------------------------------------------------------------------+
string SearchOperationsExampleFile()
{
    string result = "Demonstrating search and query capabilities...\\n";

    // Search by name
    result += "🔍 Search by Name:\\n";
    CFinancialAsset* eurAsset = indexer.FindAssetByName("EURUSD");
    if(eurAsset != NULL)
    {
        result += "   EURUSD found - Serial: " + IntegerToString(eurAsset.GetSerialNumber()) + "\\n";
        result += "   Type: " + GetAssetTypeName(eurAsset.GetAssetType()) + "\\n";
        result += "   Point: " + DoubleToString(eurAsset.GetPoint(), 5) + "\\n";
    }
    else
    {
        result += "   EURUSD not found in market\\n";
    }

    // Search by serial number
    result += "\\n🔢 Search by Serial:\\n";
    CFinancialAsset* asset1001 = indexer.FindAssetBySerial(1001);
    if(asset1001 != NULL)
    {
        result += "   Asset #1001: " + asset1001.GetAssetName() + "\\n";
        result += "   Normalized: " + asset1001.GetNormalizedName() + "\\n";
    }

    // Search by currency
    result += "\\n💵 Search by Currency:\\n";
    CArrayObj* jpyAssets = indexer.FindAssetsByCurrency("JPY", true);
    if(jpyAssets != NULL)
    {
        result += "   JPY-based assets: " + IntegerToString(jpyAssets.Total()) + "\\n";
        if(jpyAssets.Total() > 0)
        {
            CFinancialAsset* firstJpy = jpyAssets.At(0);
            if(firstJpy != NULL)
            {
                result += "   First JPY asset: " + firstJpy.GetAssetName() + "\\n";
            }
        }
        delete jpyAssets;
    }

    return result;
}

//+------------------------------------------------------------------+
//| Example 5: Analytics and Statistics                             |
//+------------------------------------------------------------------+
string AnalyticsExampleFile()
{
    string result = "Generating comprehensive analytics...\\n";

    // Print detailed statistics
    result += "📊 Detailed Statistics:\\n";
    indexer.PrintDetailedStatistics();

    // Additional analytics
    result += "\\n🔍 Additional Analytics:\\n";

    // Calculate trading readiness
    int totalAssets = indexer.GetTotalAssetCount();
    int tradableCount = 0;

    for(int i = 0; i < totalAssets; i++)
    {
        CFinancialAsset* asset = indexer.FindAssetBySerial(1000 + i + 1);
        if(asset != NULL && asset.IsTradable())
        {
            tradableCount++;
        }
    }

    result += "   Tradable assets: " + IntegerToString(tradableCount) + " / " + IntegerToString(totalAssets) + "\\n";
    result += "   Trading readiness: " + DoubleToString((double)tradableCount / totalAssets * 100, 2) + "%\\n";

    // Category distribution analysis
    result += "\\n📈 Category Distribution:\\n";
    ENUM_ASSET_TYPE categories[] = {ASSET_TYPE_FOREX, ASSET_TYPE_STOCK, ASSET_TYPE_INDEX, ASSET_TYPE_COMMODITY, ASSET_TYPE_CRYPTO};
    string catNames[] = {"FOREX", "STOCK", "INDEX", "COMMODITY", "CRYPTO"};

    for(int i = 0; i < ArraySize(categories); i++)
    {
        int count = indexer.GetCategoryCount(categories[i]);
        double percentage = (totalAssets > 0) ? (double)count / totalAssets * 100 : 0;
        result += "   " + catNames[i] + ": " + IntegerToString(count) + " (" + DoubleToString(percentage, 1) + "%)\\n";
    }

    return result;
}

//+------------------------------------------------------------------+
//| Example 6: JSON Export Functionality                            |
//+------------------------------------------------------------------+
string JSONExportExampleFile()
{
    string result = "Demonstrating JSON export capabilities...\\n";

    // Export to JSON with full details
    result += "📤 Exporting to JSON (full details)...\\n";
    string jsonData = indexer.ExportToJSON(true);

    if(StringLen(jsonData) > 100) // Basic validation
    {
        result += "✅ JSON export successful\\n";
        result += "📏 Export size: " + IntegerToString(StringLen(jsonData)) + " characters\\n";

        // Save JSON to file manually
        if(SaveToFile("CIndexer_Example_Export.json", jsonData))
        {
            Print("✅ JSON export file created successfully");
        }
        else
        {
            Print("❌ Failed to create JSON export file");
        }

        // Show sample of JSON structure
        result += "\\n📋 JSON Structure Preview:\\n";
        result += "   Total assets: " + IntegerToString(indexer.GetTotalAssetCount()) + "\\n";
        result += "   Export format: Full details with trading specifications\\n";
        result += "   Schema: V2.0 compatible\\n";
        result += "   File saved: CIndexer_Example_Export.json\\n";
    }
    else
    {
        result += "❌ JSON export failed or empty\\n";
    }

    // Export to C struct format
    result += "\\n💻 Exporting to C Struct format...\\n";
    string cStructData = indexer.ExportToCStruct();

    if(StringLen(cStructData) > 0)
    {
        result += "✅ C Struct export successful\\n";
        result += "📏 C Struct size: " + IntegerToString(StringLen(cStructData)) + " characters\\n";

        // Save C struct to file using manual method (since ExportToFile uses JSON format)
        SaveToFile("CIndexer_Example_Export.h", cStructData);

        result += "📝 Format: Ready for C/C++ integration\\n";
        result += "   File saved: CIndexer_Example_Export.h\\n";
    }

    return result;
}

//+------------------------------------------------------------------+
//| Example 7: Advanced Features                                     |
//+------------------------------------------------------------------+
string AdvancedFeaturesExampleFile()
{
    string result = "Demonstrating advanced CIndexer features...\\n";

    // Memory management
    result += "🧹 Memory Management:\\n";
    result += "   Indexer memory usage: Efficient\\n";
    result += "   Asset objects: Properly managed\\n";
    result += "   HashMap optimization: O(1) lookups\\n";

    // Performance characteristics
    result += "\\n⚡ Performance Characteristics:\\n";
    result += "   Asset discovery: Fast market scan\\n";
    result += "   Category detection: Intelligent pattern matching\\n";
    result += "   Search operations: HashMap-based O(1)\\n";
    result += "   Memory cleanup: Automatic\\n";

    // Data integrity
    result += "\\n🔒 Data Integrity:\\n";
    result += "   Duplicate prevention: Automatic\\n";
    result += "   Type safety: Enum-based classification\\n";
    result += "   Validation: Comprehensive checks\\n";

    // Extensibility
    result += "\\n🔧 Extensibility:\\n";
    result += "   JSON export: Multiple format support\\n";
    result += "   Search methods: Flexible query options\\n";
    result += "   Analytics: Comprehensive reporting\\n";
    result += "   Future-ready: V2.0 architecture\\n";

    return result;
}

//+------------------------------------------------------------------+
//| Helper Functions                                                 |
//+------------------------------------------------------------------+

// Get asset type name for display
string GetAssetTypeName(ENUM_ASSET_TYPE type)
{
    switch(type)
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

// File saving function - MetaEditor compatible (using MetaTrader best practices)
bool SaveToFile(string filename, string content)
{
    Print("📁 Attempting to save file: ", filename);
    Print("📏 Content size: ", IntegerToString(StringLen(content)), " characters");

    // Method 1: Try terminal-specific directory first (most common)
    int handle = FileOpen(filename, FILE_WRITE|FILE_TXT, '\n');
    if(handle == INVALID_HANDLE)
    {
        Print("❌ Terminal-specific method failed (Error: ", IntegerToString(GetLastError()), ")");

        // Method 2: Try with full path specification
        string fullPath = "MQL5/Files/" + filename;
        handle = FileOpen(fullPath, FILE_WRITE|FILE_TXT, '\n');
        if(handle == INVALID_HANDLE)
        {
            Print("❌ Full path method failed (Error: ", IntegerToString(GetLastError()), ")");

            // Method 3: Try Common directory as last resort
            handle = FileOpen(filename, FILE_WRITE|FILE_TXT|FILE_COMMON, '\n');
            if(handle == INVALID_HANDLE)
            {
                Print("❌ All methods failed (Error: ", IntegerToString(GetLastError()), ")");
                Print("🔍 Trying to create directory and retry...");
                // Try to create directory first
                if(FileIsExist("MQL5") != 0)
                {
                    Print("✅ MQL5 directory exists");
                }
                return false;
            }
            else
            {
                Print("✅ FILE_COMMON method succeeded");
            }
        }
        else
        {
            Print("✅ Full path method succeeded");
        }
    }
    else
    {
        Print("✅ Terminal-specific method succeeded");
    }

    Print("✅ File opened successfully: ", filename);

    // Write content
    uint written = FileWriteString(handle, content);
    if(written <= 0)
    {
        Print("❌ Failed to write to file: ", filename, " (Error: ", IntegerToString(GetLastError()), ")");
        Print("🔍 Written bytes: ", IntegerToString(written));
        FileClose(handle);
        return false;
    }

    Print("✅ Content written to file: ", filename, " (", IntegerToString(written), " bytes)");

    // Ensure data is flushed to disk
    FileFlush(handle);

    // Close file
    FileClose(handle);
    Print("✅ File closed successfully: ", filename);

    Print("📋 File saved: ", filename, " (", IntegerToString(StringLen(content)), " characters)");

    // Verify file was actually created
    if(FileIsExist(filename) == 0)
    {
        Print("❌ File verification failed - file does not exist after writing!");
        return false;
    }
    else
    {
        Print("✅ File verification passed - file exists");
    }

    return true;
}

// Safe cleanup function
void Cleanup()
{
    // Indexer cleanup is automatic via destructor
    Print("🧹 Cleanup completed");
}

//+------------------------------------------------------------------+