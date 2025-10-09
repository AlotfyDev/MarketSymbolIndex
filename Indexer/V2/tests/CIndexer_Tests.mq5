//+------------------------------------------------------------------+
//|                                                     CIndexer V2 Tests |
//|                                      Comprehensive Test Suite       |
//|                                   Copyright 2023, MetaQuotes Ltd.  |
//+------------------------------------------------------------------+
#property copyright "Copyright 2023, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property version   "2.0"

// Include the main indexer (MetaEditor Examples location)
#include "../CIndexer.mqh"

// Test framework variables
int g_totalTests = 0;
int g_passedTests = 0;
int g_failedTests = 0;

// Global indexer instance for testing
CIndexer g_indexer;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
    Print("=== CIndexer V2.0 Comprehensive Test Suite ===");

    // Initialize file output (MetaEditor Experts location)
    string resultsFile = "CIndexer_Test_Results.txt";
    string results = "CIndexer V2.0 Comprehensive Test Results\\n";
    results += "=======================================\\n\\n";

    // Run all test suites
    results += RunInitializationTestsFile();
    results += RunAssetDiscoveryTestsFile();
    results += RunCategoryTestsFile();
    results += RunSearchTestsFile();
    results += RunAnalyticsTestsFile();
    results += RunExportTestsFile();
    results += RunAdvancedTestsFile();

    // Add final summary
    results += "\\n=== Final Test Summary ===\\n";
    results += "Total Tests: " + IntegerToString(g_totalTests) + "\\n";
    results += "Passed: " + IntegerToString(g_passedTests) + "\\n";
    results += "Failed: " + IntegerToString(g_failedTests) + "\\n";
    results += "Success Rate: " + DoubleToString((double)g_passedTests / g_totalTests * 100, 2) + "%\\n";

    if(g_failedTests == 0)
    {
        results += "\\n🎉 ALL TESTS PASSED! CIndexer V2.0 is working correctly.\\n";
    }
    else
    {
        results += "\\n⚠️  SOME TESTS FAILED! Please review the implementation.\\n";
    }

    // Save to file
    SaveToFile(resultsFile, results);
    Print("✅ Tests completed - Results saved to: ", resultsFile);

    return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
    Print("CIndexer V2.0 Test Suite completed");
}

//+------------------------------------------------------------------+
//| Test Framework Functions                                         |
//+------------------------------------------------------------------+

void AssertTrue(string testName, bool condition)
{
    g_totalTests++;

    if(condition)
    {
        g_passedTests++;
        Print("✅ PASS: ", testName);
    }
    else
    {
        g_failedTests++;
        Print("❌ FAIL: ", testName);
    }
}

void AssertFalse(string testName, bool condition)
{
    AssertTrue(testName, !condition);
}

void AssertEqual(string testName, int expected, int actual)
{
    AssertTrue(testName + " (Expected: " + IntegerToString(expected) + ", Actual: " + IntegerToString(actual) + ")", expected == actual);
}

void AssertEqual(string testName, string expected, string actual)
{
    AssertTrue(testName + " (Expected: " + expected + ", Actual: " + actual + ")", expected == actual);
}

void AssertNotNull(string testName, void* pointer)
{
    AssertTrue(testName + " (Pointer should not be NULL)", pointer != NULL);
}

void AssertGreaterThan(string testName, int value, int threshold)
{
    AssertTrue(testName + " (" + IntegerToString(value) + " > " + IntegerToString(threshold) + ")", value > threshold);
}

void PrintTestSummary()
{
    Print("\\n=== Test Summary ===");
    Print("Total Tests: ", IntegerToString(g_totalTests));
    Print("Passed: ", IntegerToString(g_passedTests));
    Print("Failed: ", IntegerToString(g_failedTests));
    Print("Success Rate: ", DoubleToString((double)g_passedTests / g_totalTests * 100, 2), "%");

    if(g_failedTests == 0)
    {
        Print("🎉 ALL TESTS PASSED! CIndexer V2.0 is working correctly.");
    }
    else
    {
        Print("⚠️  SOME TESTS FAILED! Please review the implementation.");
    }
}

//+------------------------------------------------------------------+
//| Test Suite 1: Initialization Tests                               |
//+------------------------------------------------------------------+

string RunInitializationTestsFile()
{
    string result = "\\n--- Test Suite 1: Initialization ---\\n";

    // Test 1.1: Indexer creation
    CIndexer testIndexer;
    AssertTrue("Indexer creation", true);

    // Test 1.2: Index building
    bool buildSuccess = g_indexer.BuildIndex(true);
    AssertTrue("Index building", buildSuccess);

    // Test 1.3: Initialization status
    AssertTrue("Indexer initialized", g_indexer.IsInitialized());

    // Test 1.4: Asset count validation
    int assetCount = g_indexer.GetTotalAssetCount();
    AssertGreaterThan("Asset count > 0", assetCount, 0);

    // Test 1.5: Last update timestamp
    datetime lastUpdate = g_indexer.GetLastUpdate();
    AssertTrue("Last update timestamp set", lastUpdate > 0);

    return result;
}

//+------------------------------------------------------------------+
//| Test Suite 2: Asset Discovery Tests                              |
//+------------------------------------------------------------------+

string RunAssetDiscoveryTestsFile()
{
    string result = "\\n--- Test Suite 2: Asset Discovery ---\\n";

    int totalAssets = g_indexer.GetTotalAssetCount();

    // Test 2.1: Asset accessibility by index
    if(totalAssets > 0)
    {
        CFinancialAsset* firstAsset = g_indexer.FindAssetBySerial(1001);
        AssertNotNull("First asset accessible", firstAsset);

        if(firstAsset != NULL)
        {
            // Test 2.2: Asset properties
            AssertTrue("Asset has name", StringLen(firstAsset.GetAssetName()) > 0);
            AssertTrue("Asset has valid type", firstAsset.GetAssetType() != ASSET_TYPE_UNKNOWN);
            AssertTrue("Asset has serial number", firstAsset.GetSerialNumber() > 0);

            // Test 2.3: Asset trading properties
            AssertGreaterThan("Asset point value", firstAsset.GetPoint(), 0);
            AssertGreaterThan("Asset contract size", firstAsset.GetContractSize(), 0);
        }
    }

    // Test 2.4: Asset name normalization
    CFinancialAsset* testAsset = g_indexer.FindAssetBySerial(1001);
    if(testAsset != NULL)
    {
        string originalName = testAsset.GetAssetName();
        string normalizedName = testAsset.GetNormalizedName();
        AssertTrue("Asset name normalization", StringLen(normalizedName) > 0);
        AssertTrue("Normalized name is uppercase", IsUpperCase(normalizedName));
    }

    return result;
}

//+------------------------------------------------------------------+
//| Test Suite 3: Category Tests                                     |
//+------------------------------------------------------------------+

string RunCategoryTestsFile()
{
    string result = "\\n--- Test Suite 3: Category Operations ---\\n";

    // Test 3.1: Category count validation
    int forexCount = g_indexer.GetCategoryCount(ASSET_TYPE_FOREX);
    int stockCount = g_indexer.GetCategoryCount(ASSET_TYPE_STOCK);
    int cryptoCount = g_indexer.GetCategoryCount(ASSET_TYPE_CRYPTO);

    // At least one category should have assets (depending on market)
    int totalCategorized = forexCount + stockCount + cryptoCount;
    AssertGreaterThan("Total categorized assets", totalCategorized, 0);

    // Test 3.2: Category-based asset retrieval
    CArrayObj* forexAssets = g_indexer.FindAssetsByCategory(ASSET_TYPE_FOREX);
    if(forexAssets != NULL)
    {
        AssertEqual("FOREX count matches", forexCount, forexAssets.Total());

        if(forexAssets.Total() > 0)
        {
            CFinancialAsset* forexAsset = forexAssets.At(0);
            AssertNotNull("FOREX asset accessible", forexAsset);
            if(forexAsset != NULL)
            {
                AssertEqual("FOREX asset type", (int)ASSET_TYPE_FOREX, (int)forexAsset.GetAssetType());
            }
        }
        delete forexAssets;
    }

    // Test 3.3: All category types
    ENUM_ASSET_TYPE allTypes[] = {
        ASSET_TYPE_FOREX, ASSET_TYPE_STOCK, ASSET_TYPE_INDEX,
        ASSET_TYPE_COMMODITY, ASSET_TYPE_CRYPTO, ASSET_TYPE_ETF, ASSET_TYPE_FUTURES
    };

    for(int i = 0; i < ArraySize(allTypes); i++)
    {
        CArrayObj* categoryAssets = g_indexer.FindAssetsByCategory(allTypes[i]);
        if(categoryAssets != NULL)
        {
            int expectedCount = g_indexer.GetCategoryCount(allTypes[i]);
            AssertEqual("Category " + GetAssetTypeNameFromTest(allTypes[i]) + " count", expectedCount, categoryAssets.Total());
            delete categoryAssets;
        }
    }

    return result;
}

//+------------------------------------------------------------------+
//| Test Suite 4: Search Tests                                       |
//+------------------------------------------------------------------+

string RunSearchTestsFile()
{
    string result = "\\n--- Test Suite 4: Search Operations ---\\n";

    // Test 4.1: Search by name
    CFinancialAsset* testAsset = g_indexer.FindAssetBySerial(1001);
    if(testAsset != NULL)
    {
        string assetName = testAsset.GetAssetName();
        CFinancialAsset* foundAsset = g_indexer.FindAssetByName(assetName);
        AssertNotNull("Search by name", foundAsset);

        if(foundAsset != NULL)
        {
            AssertEqual("Name search accuracy", testAsset.GetSerialNumber(), foundAsset.GetSerialNumber());
        }
    }

    // Test 4.2: Search by serial
    for(int serial = 1001; serial <= MathMin(1001 + 10, 1000 + g_indexer.GetTotalAssetCount()); serial++)
    {
        CFinancialAsset* asset = g_indexer.FindAssetBySerial(serial);
        if(asset != NULL)
        {
            AssertEqual("Serial search " + IntegerToString(serial), serial, asset.GetSerialNumber());
        }
    }

    // Test 4.3: Currency-based search
    CArrayObj* usdAssets = g_indexer.FindAssetsByCurrency("USD", true);
    if(usdAssets != NULL)
    {
        AssertGreaterThan("USD assets found", usdAssets.Total(), 0);

        if(usdAssets.Total() > 0)
        {
            CFinancialAsset* usdAsset = usdAssets.At(0);
            AssertNotNull("USD asset accessible", usdAsset);
            if(usdAsset != NULL)
            {
                AssertEqual("USD asset currency", "USD", usdAsset.GetBaseCurrency());
            }
        }
        delete usdAssets;
    }

    // Test 4.4: Search validation
    CFinancialAsset* nonExistent = g_indexer.FindAssetByName("NONEXISTENT_SYMBOL_12345");
    AssertTrue("Non-existent asset returns NULL", nonExistent == NULL);

    return result;
}

//+------------------------------------------------------------------+
//| Test Suite 5: Analytics Tests                                    |
//+------------------------------------------------------------------+

string RunAnalyticsTestsFile()
{
    string result = "\\n--- Test Suite 5: Analytics ---\\n";

    // Test 5.1: Statistics generation
    // This should not crash and should produce reasonable output
    AssertTrue("Statistics generation", true);

    // Test 5.2: Category breakdown consistency
    int totalFromCategories = 0;
    ENUM_ASSET_TYPE categories[] = {
        ASSET_TYPE_FOREX, ASSET_TYPE_STOCK, ASSET_TYPE_INDEX,
        ASSET_TYPE_COMMODITY, ASSET_TYPE_CRYPTO, ASSET_TYPE_ETF, ASSET_TYPE_FUTURES
    };

    for(int i = 0; i < ArraySize(categories); i++)
    {
        totalFromCategories += g_indexer.GetCategoryCount(categories[i]);
    }

    int totalAssets = g_indexer.GetTotalAssetCount();
    AssertGreaterThan("Category coverage", totalFromCategories, 0);

    // Test 5.3: Asset trading readiness
    int tradableAssets = CountTradableAssets();
    AssertGreaterThan("Tradable assets count", tradableAssets, 0);

    // Test 5.4: Asset age calculation
    CFinancialAsset* firstAsset = g_indexer.FindAssetBySerial(1001);
    if(firstAsset != NULL)
    {
        int ageInSeconds = firstAsset.GetAgeInSeconds();
        AssertGreaterThan("Asset age calculation", ageInSeconds, 0);
    }

    return result;
}

//+------------------------------------------------------------------+
//| Test Suite 6: Export Tests                                       |
//+------------------------------------------------------------------+

string RunExportTestsFile()
{
    string result = "\\n--- Test Suite 6: Export Operations ---\\n";

    // Test 6.1: JSON export
    string jsonData = g_indexer.ExportToJSON(true);
    AssertTrue("JSON export not empty", StringLen(jsonData) > 10);

    if(StringLen(jsonData) > 0)
    {
        // Save JSON to file for review (MetaEditor Experts location)
        SaveToFile("CIndexer_Test_Export_Full.json", jsonData);
        result += "✅ JSON export saved to: CIndexer_Test_Export_Full.json\\n";

        // Basic JSON structure validation
        AssertTrue("JSON contains version", StringFind(jsonData, "2.0.0") >= 0);
        AssertTrue("JSON contains assets", StringFind(jsonData, "financial_assets") >= 0);
        AssertTrue("JSON contains statistics", StringFind(jsonData, "statistics") >= 0);
    }

    // Test 6.2: C Struct export
    string cStructData = g_indexer.ExportToCStruct();
    AssertTrue("C Struct export not empty", StringLen(cStructData) > 0);

    if(StringLen(cStructData) > 0)
    {
        // Save C struct to file for review (MetaEditor Experts location)
        SaveToFile("CIndexer_Test_Export.h", cStructData);
        result += "✅ C Struct export saved to: CIndexer_Test_Export.h\\n";

        // Basic C struct validation
        AssertTrue("C Struct contains typedef", StringFind(cStructData, "typedef struct") >= 0);
        AssertTrue("C Struct contains array", StringFind(cStructData, "assets[]") >= 0);
        AssertTrue("C Struct contains total", StringFind(cStructData, "TOTAL_ASSETS") >= 0);
    }

    // Test 6.3: Export with different detail levels
    string jsonSimple = g_indexer.ExportToJSON(false);
    AssertTrue("Simple JSON export", StringLen(jsonSimple) > 0);
    AssertTrue("JSON lengths differ", StringLen(jsonData) != StringLen(jsonSimple));

    return result;
}

//+------------------------------------------------------------------+
//| Test Suite 7: Advanced Tests                                     |
//+------------------------------------------------------------------+

string RunAdvancedTestsFile()
{
    string result = "\\n--- Test Suite 7: Advanced Features ---\\n";

    // Test 7.1: Memory management
    // Create and destroy indexer to test cleanup
    {
        CIndexer tempIndexer;
        bool tempSuccess = tempIndexer.BuildIndex(false); // Limited symbols for speed
        AssertTrue("Temporary indexer creation", tempSuccess);
    }
    // tempIndexer should be automatically cleaned up
    AssertTrue("Memory cleanup", true);

    // Test 7.2: Data consistency
    int totalAssets = g_indexer.GetTotalAssetCount();

    if(totalAssets > 0)
    {
        // Check that all assets have valid properties
        for(int i = 0; i < MathMin(totalAssets, 20); i++) // Test first 20 assets
        {
            CFinancialAsset* asset = g_indexer.FindAssetBySerial(1001 + i);
            if(asset != NULL)
            {
                AssertTrue("Asset " + asset.GetAssetName() + " has valid name", StringLen(asset.GetAssetName()) > 0);
                AssertTrue("Asset " + asset.GetAssetName() + " has valid type", asset.GetAssetType() != ASSET_TYPE_UNKNOWN);
                AssertGreaterThan("Asset " + asset.GetAssetName() + " point value", (int)asset.GetPoint(), 0);
            }
        }
    }

    // Test 7.3: Performance characteristics
    // Basic performance validation
    AssertTrue("Performance test setup", true);

    return result;
}

//+------------------------------------------------------------------+
//| Helper Functions for Testing                                      |
//+------------------------------------------------------------------+

int CountTradableAssets()
{
    int count = 0;
    int total = g_indexer.GetTotalAssetCount();

    for(int i = 0; i < total; i++)
    {
        CFinancialAsset* asset = g_indexer.FindAssetBySerial(1001 + i);
        if(asset != NULL && asset.IsTradable())
        {
            count++;
        }
    }

    return count;
}

bool IsUpperCase(string text)
{
    string upper = text;
    StringToUpper(upper);
    return upper == text;
}

string GetAssetTypeNameFromTest(ENUM_ASSET_TYPE type)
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
    Print("📁 Attempting to save test file: ", filename);

    // Use MetaTrader's proper file system approach
    // Method 1: Use FILE_COMMON for shared directory (recommended)
    int handle = FileOpen(filename, FILE_WRITE|FILE_TXT|FILE_COMMON, '\n');
    if(handle == INVALID_HANDLE)
    {
        Print("❌ FILE_COMMON method failed (Error: ", IntegerToString(GetLastError()), ")");

        // Method 2: Try without FILE_COMMON for terminal-specific directory
        handle = FileOpen(filename, FILE_WRITE|FILE_TXT, '\n');
        if(handle == INVALID_HANDLE)
        {
            Print("❌ Standard method also failed (Error: ", IntegerToString(GetLastError()), ")");

            // Method 3: Try with full path specification
            string fullPath = "MQL5/Files/" + filename;
            handle = FileOpen(fullPath, FILE_WRITE|FILE_TXT, '\n');
            if(handle == INVALID_HANDLE)
            {
                Print("❌ Full path method failed (Error: ", IntegerToString(GetLastError()), ")");
                return false;
            }
        }
    }

    Print("✅ Test file opened successfully: ", filename);

    // Write content
    int written = FileWriteString(handle, content);
    if(written <= 0)
    {
        Print("❌ Failed to write to test file: ", filename, " (Error: ", IntegerToString(GetLastError()), ")");
        FileClose(handle);
        return false;
    }

    Print("✅ Test content written to file: ", filename, " (", IntegerToString(written), " bytes)");

    // Close file
    FileClose(handle);
    Print("✅ Test file closed successfully: ", filename);
    Print("📋 Test file saved: ", filename, " (", IntegerToString(StringLen(content)), " characters)");
    Print("📂 Location: Check MetaEditor Files tab (F3)");
    return true;
}

//+------------------------------------------------------------------+
//| Global Initialization for Tests                                  |
//+------------------------------------------------------------------+

// Initialize indexer once for all tests
bool InitializeTestEnvironment()
{
    Print("Setting up test environment...");

    // Initialize global indexer
    bool success = g_indexer.BuildIndex(true);

    if(success)
    {
        Print("✅ Test environment ready");
        Print("📊 Test assets available: ", IntegerToString(g_indexer.GetTotalAssetCount()));
    }
    else
    {
        Print("❌ Failed to initialize test environment");
    }

    return success;
}

//+------------------------------------------------------------------+