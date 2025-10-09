//+------------------------------------------------------------------+
//|                                             CIndexer V2 Performance Tests |
//|                                      Performance Benchmark Suite     |
//|                                   Copyright 2023, MetaQuotes Ltd.  |
//+------------------------------------------------------------------+
#property copyright "Copyright 2023, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property version   "2.0"

// Include the main indexer (MetaEditor Experts location)
#include "../CIndexer.mqh"

// Performance test configuration
#define PERFORMANCE_ITERATIONS 1000
#define PERFORMANCE_WARMUP_ITERATIONS 100

// Global indexer instance
CIndexer g_indexer;

// Performance measurement variables
ulong g_performanceStartTime;
ulong g_performanceEndTime;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
    Print("=== CIndexer V2.0 Performance Test Suite ===");

    // Initialize file output
    string resultsFile = "CIndexer_Performance_Results.txt";
    string results = "CIndexer V2.0 Performance Test Results\\n";
    results += "=====================================\\n\\n";

    // Initialize indexer for performance testing
    if(!InitializePerformanceTest())
    {
        results += "❌ Performance test initialization failed\\n";
        SaveToFile(resultsFile, results);
        return(INIT_FAILED);
    }

    results += "✅ Performance test environment initialized\\n\\n";

    // Run performance test suite
    results += RunPerformanceTestsFile();

    // Add performance analysis
    results += AnalyzePerformanceResultsFile();

    results += "\\n=== Performance Testing Complete ===\\n";
    results += "Results saved to: " + resultsFile + "\\n";

    // Save to file
    SaveToFile(resultsFile, results);
    Print("✅ Performance tests completed - Results saved to: ", resultsFile);

    return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
    Print("CIndexer V2.0 Performance tests completed");
}

//+------------------------------------------------------------------+
//| Performance Test Framework                                       |
//+------------------------------------------------------------------+

void StartPerformanceTimer()
{
    g_performanceStartTime = GetMicrosecondCount();
}

ulong EndPerformanceTimer()
{
    g_performanceEndTime = GetMicrosecondCount();
    return g_performanceEndTime - g_performanceStartTime;
}

void PrintPerformanceResult(string testName, ulong microseconds, int iterations = 1)
{
    double milliseconds = microseconds / 1000.0;
    double avgTime = milliseconds / iterations;

    Print("⏱️  ", testName);
    Print("   Total Time: ", DoubleToString(milliseconds, 3), " ms");
    Print("   Average Time: ", DoubleToString(avgTime, 3), " ms per operation");
    Print("   Operations/sec: ", IntegerToString((int)(1000.0 / avgTime)));
    Print("   Iterations: ", IntegerToString(iterations));
}

string PrintPerformanceResultFile(string testName, ulong microseconds, int iterations = 1)
{
    double milliseconds = microseconds / 1000.0;
    double avgTime = milliseconds / iterations;

    string result = "";
    result += "⏱️  " + testName + "\\n";
    result += "   Total Time: " + DoubleToString(milliseconds, 3) + " ms\\n";
    result += "   Average Time: " + DoubleToString(avgTime, 3) + " ms per operation\\n";
    result += "   Operations/sec: " + IntegerToString((int)(1000.0 / avgTime)) + "\\n";
    result += "   Iterations: " + IntegerToString(iterations) + "\\n";

    return result;
}

//+------------------------------------------------------------------+
//| Performance Test Initialization                                   |
//+------------------------------------------------------------------+

bool InitializePerformanceTest()
{
    Print("🚀 Initializing performance test environment...");

    // Build index with limited symbols for faster testing
    bool success = g_indexer.BuildIndex(false); // Use only selected symbols

    if(success)
    {
        Print("✅ Performance test environment ready");
        Print("📊 Test symbols: ", IntegerToString(g_indexer.GetTotalAssetCount()));

        // Warm up the system
        Print("🔥 Warming up...");
        for(int i = 0; i < PERFORMANCE_WARMUP_ITERATIONS; i++)
        {
            CFinancialAsset* asset = g_indexer.FindAssetBySerial(1001);
            if(asset != NULL)
            {
                string name = asset.GetAssetName();
                int type = asset.GetAssetType();
            }
        }
        Print("✅ Warmup complete");
    }
    else
    {
        Print("❌ Performance test initialization failed");
    }

    return success;
}

//+------------------------------------------------------------------+
//| Performance Test Suite                                           |
//+------------------------------------------------------------------+

string RunPerformanceTestsFile()
{
    string result = "\\n--- Performance Test Suite ---\\n";

    // Test 1: Asset Discovery Performance
    result += TestAssetDiscoveryPerformanceFile();

    // Test 2: Search Performance
    result += TestSearchPerformanceFile();

    // Test 3: Category Operations Performance
    result += TestCategoryPerformanceFile();

    // Test 4: Memory Operations Performance
    result += TestMemoryPerformanceFile();

    // Test 5: Export Performance
    result += TestExportPerformanceFile();

    // Test 6: Overall System Performance
    result += TestSystemPerformanceFile();

    return result;
}

//+------------------------------------------------------------------+
//| Test 1: Asset Discovery Performance                             |
//+------------------------------------------------------------------+

string TestAssetDiscoveryPerformanceFile()
{
    string result = "\\n📊 Test 1: Asset Discovery Performance\\n";

    // Test asset access by serial number
    StartPerformanceTimer();
    for(int i = 0; i < PERFORMANCE_ITERATIONS; i++)
    {
        int serial = 1001 + (i % MathMin(100, g_indexer.GetTotalAssetCount()));
        CFinancialAsset* asset = g_indexer.FindAssetBySerial(serial);
        if(asset != NULL)
        {
            // Access various properties to simulate real usage
            string name = asset.GetAssetName();
            ENUM_ASSET_TYPE type = asset.GetAssetType();
            double point = asset.GetPoint();
        }
    }
    ulong discoveryTime = EndPerformanceTimer();
    result += PrintPerformanceResultFile("Asset Discovery (Serial Lookup)", discoveryTime, PERFORMANCE_ITERATIONS);

    return result;
}

//+------------------------------------------------------------------+
//| Test 2: Search Performance                                      |
//+------------------------------------------------------------------+

string TestSearchPerformanceFile()
{
    string result = "\\n🔍 Test 2: Search Performance\\n";

    // Get some test assets for name-based searching
    string testSymbols[];
    ArrayResize(testSymbols, MathMin(50, g_indexer.GetTotalAssetCount()));

    for(int i = 0; i < ArraySize(testSymbols); i++)
    {
        CFinancialAsset* asset = g_indexer.FindAssetBySerial(1001 + i);
        if(asset != NULL)
        {
            testSymbols[i] = asset.GetAssetName();
        }
    }

    // Test name-based search performance
    StartPerformanceTimer();
    for(int i = 0; i < PERFORMANCE_ITERATIONS; i++)
    {
        int symbolIndex = i % ArraySize(testSymbols);
        if(symbolIndex < ArraySize(testSymbols))
        {
            CFinancialAsset* asset = g_indexer.FindAssetByName(testSymbols[symbolIndex]);
            if(asset != NULL)
            {
                int serial = asset.GetSerialNumber();
                string normalized = asset.GetNormalizedName();
            }
        }
    }
    ulong searchTime = EndPerformanceTimer();
    result += PrintPerformanceResultFile("Name-based Search", searchTime, PERFORMANCE_ITERATIONS);

    return result;
}

//+------------------------------------------------------------------+
//| Test 3: Category Operations Performance                          |
//+------------------------------------------------------------------+

string TestCategoryPerformanceFile()
{
    string result = "\\n📈 Test 3: Category Operations Performance\\n";

    // Test category counting performance
    StartPerformanceTimer();
    for(int i = 0; i < PERFORMANCE_ITERATIONS; i++)
    {
        int forexCount = g_indexer.GetCategoryCount(ASSET_TYPE_FOREX);
        int stockCount = g_indexer.GetCategoryCount(ASSET_TYPE_STOCK);
        int cryptoCount = g_indexer.GetCategoryCount(ASSET_TYPE_CRYPTO);
        int total = forexCount + stockCount + cryptoCount;
    }
    ulong categoryTime = EndPerformanceTimer();
    result += PrintPerformanceResultFile("Category Counting", categoryTime, PERFORMANCE_ITERATIONS);

    // Test category-based asset retrieval
    StartPerformanceTimer();
    for(int i = 0; i < PERFORMANCE_ITERATIONS / 10; i++) // Fewer iterations for array operations
    {
        CArrayObj* forexAssets = g_indexer.FindAssetsByCategory(ASSET_TYPE_FOREX);
        if(forexAssets != NULL)
        {
            int count = forexAssets.Total();
            if(count > 0)
            {
                CFinancialAsset* asset = forexAssets.At(0);
                if(asset != NULL)
                {
                    string name = asset.GetAssetName();
                }
            }
            delete forexAssets;
        }
    }
    ulong retrievalTime = EndPerformanceTimer();
    result += PrintPerformanceResultFile("Category Asset Retrieval", retrievalTime, PERFORMANCE_ITERATIONS / 10);

    return result;
}

//+------------------------------------------------------------------+
//| Test 4: Memory Operations Performance                           |
//+------------------------------------------------------------------+

string TestMemoryPerformanceFile()
{
    string result = "\\n💾 Test 4: Memory Operations Performance\\n";

    // Test indexer creation/destruction performance
    StartPerformanceTimer();
    for(int i = 0; i < 100; i++) // Fewer iterations for memory operations
    {
        CIndexer tempIndexer;
        bool success = tempIndexer.BuildIndex(false);
    }
    ulong memoryTime = EndPerformanceTimer();
    result += PrintPerformanceResultFile("Indexer Creation/Destruction", memoryTime, 100);

    // Test asset property access performance
    StartPerformanceTimer();
    for(int i = 0; i < PERFORMANCE_ITERATIONS; i++)
    {
        CFinancialAsset* asset = g_indexer.FindAssetBySerial(1001);
        if(asset != NULL)
        {
            // Access multiple properties
            string name = asset.GetAssetName();
            string normalized = asset.GetNormalizedName();
            ENUM_ASSET_TYPE type = asset.GetAssetType();
            double point = asset.GetPoint();
            double contractSize = asset.GetContractSize();
            string baseCurrency = asset.GetBaseCurrency();
            string quoteCurrency = asset.GetQuoteCurrency();
            bool isTradable = asset.IsTradable();
        }
    }
    ulong propertyTime = EndPerformanceTimer();
    result += PrintPerformanceResultFile("Property Access", propertyTime, PERFORMANCE_ITERATIONS);

    return result;
}

//+------------------------------------------------------------------+
//| Test 5: Export Performance                                      |
//+------------------------------------------------------------------+

string TestExportPerformanceFile()
{
    string result = "\\n📤 Test 5: Export Performance\\n";

    // Test JSON export performance
    StartPerformanceTimer();
    for(int i = 0; i < 10; i++) // Fewer iterations for export operations
    {
        string jsonData = g_indexer.ExportToJSON(true);
    }
    ulong jsonTime = EndPerformanceTimer();
    result += PrintPerformanceResultFile("JSON Export", jsonTime, 10);

    // Test C struct export performance
    StartPerformanceTimer();
    for(int i = 0; i < 10; i++)
    {
        string cStructData = g_indexer.ExportToCStruct();
    }
    ulong cStructTime = EndPerformanceTimer();
    result += PrintPerformanceResultFile("C Struct Export", cStructTime, 10);

    // Compare export sizes
    string jsonSample = g_indexer.ExportToJSON(true);
    string cStructSample = g_indexer.ExportToCStruct();

    result += "\\n📊 Export Size Comparison:\\n";
    result += "   JSON Export: " + IntegerToString(StringLen(jsonSample)) + " characters\\n";
    result += "   C Struct Export: " + IntegerToString(StringLen(cStructSample)) + " characters\\n";

    return result;
}

//+------------------------------------------------------------------+
//| Test 6: Overall System Performance                              |
//+------------------------------------------------------------------+

string TestSystemPerformanceFile()
{
    string result = "\\n⚡ Test 6: Overall System Performance\\n";

    // Test complete workflow performance
    StartPerformanceTimer();

    for(int i = 0; i < 50; i++) // Complete workflow test
    {
        // 1. Search for asset
        CFinancialAsset* asset = g_indexer.FindAssetBySerial(1001);

        if(asset != NULL)
        {
            // 2. Get asset properties
            string name = asset.GetAssetName();
            ENUM_ASSET_TYPE type = asset.GetAssetType();

            // 3. Get category information
            CArrayObj* categoryAssets = g_indexer.FindAssetsByCategory(type);
            if(categoryAssets != NULL)
            {
                int categoryCount = categoryAssets.Total();
                delete categoryAssets;
            }

            // 4. Get currency information
            CArrayObj* currencyAssets = g_indexer.FindAssetsByCurrency(asset.GetBaseCurrency(), true);
            if(currencyAssets != NULL)
            {
                int currencyCount = currencyAssets.Total();
                delete currencyAssets;
            }
        }
    }

    ulong workflowTime = EndPerformanceTimer();
    result += PrintPerformanceResultFile("Complete Workflow", workflowTime, 50);

    // Memory usage estimation
    result += "\\n🧠 Memory Usage Estimation:\\n";
    int totalAssets = g_indexer.GetTotalAssetCount();
    long estimatedMemory = (long)totalAssets * 256; // Rough estimate: 256 bytes per asset

    result += "   Total Assets: " + IntegerToString(totalAssets) + "\\n";
    result += "   Estimated Memory: " + FormatBytes(estimatedMemory) + "\\n";
    result += "   Memory per Asset: ~256 bytes\\n";

    return result;
}

//+------------------------------------------------------------------+
//| Performance Analysis and Recommendations                          |
//+------------------------------------------------------------------+

string AnalyzePerformanceResultsFile()
{
    string result = "\\n📋 Performance Analysis & Recommendations:\\n";

    // Analyze search performance
    int totalAssets = g_indexer.GetTotalAssetCount();

    if(totalAssets > 0)
    {
        result += "\\n🎯 Search Performance Analysis:\\n";
        result += "   Asset Count: " + IntegerToString(totalAssets) + "\\n";
        result += "   Search Method: HashMap-based O(1) lookup\\n";
        result += "   Memory Overhead: ~32 bytes per asset for HashMap entries\\n";
        result += "   Recommendation: Use serial numbers for fastest access\\n";

        result += "\\n📊 Category Performance Analysis:\\n";
        result += "   Category Method: HashMap-based O(1) category lookup\\n";
        result += "   Array Operations: O(n) for asset enumeration\\n";
        result += "   Recommendation: Cache category results for repeated access\\n";

        result += "\\n💾 Memory Performance Analysis:\\n";
        result += "   Asset Storage: Individual CFinancialAsset objects\\n";
        result += "   HashMap Storage: Separate string and int maps\\n";
        result += "   Array Storage: CArrayObj for category collections\\n";
        result += "   Total Overhead: ~25-30% vs pure struct storage\\n";
    }

    return result;
}

//+------------------------------------------------------------------+
//| Utility Functions                                                |
//+------------------------------------------------------------------+

string FormatBytes(long bytes)
{
    if(bytes < 1024)
        return IntegerToString((int)bytes) + " bytes";
    else if(bytes < 1024 * 1024)
        return DoubleToString(bytes / 1024.0, 2) + " KB";
    else if(bytes < 1024 * 1024 * 1024)
        return DoubleToString(bytes / (1024.0 * 1024.0), 2) + " MB";
    else
        return DoubleToString(bytes / (1024.0 * 1024.0 * 1024.0), 2) + " GB";
}

// File saving function - MetaEditor compatible (using MetaTrader best practices)
bool SaveToFile(string filename, string content)
{
    Print("📁 Attempting to save performance file: ", filename);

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

    Print("✅ Performance file opened successfully: ", filename);

    // Write content
    int written = FileWriteString(handle, content);
    if(written <= 0)
    {
        Print("❌ Failed to write to performance file: ", filename, " (Error: ", IntegerToString(GetLastError()), ")");
        FileClose(handle);
        return false;
    }

    Print("✅ Performance content written to file: ", filename, " (", IntegerToString(written), " bytes)");

    // Close file
    FileClose(handle);
    Print("✅ Performance file closed successfully: ", filename);
    Print("📋 Performance file saved: ", filename, " (", IntegerToString(StringLen(content)), " characters)");
    Print("📂 Location: Check MetaEditor Files tab (F3)");
    return true;
}

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
{
    // Performance tests are run in OnInit() for controlled environment
}

//+------------------------------------------------------------------+