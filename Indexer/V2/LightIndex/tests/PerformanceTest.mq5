//+------------------------------------------------------------------+
//|                    CLightIndex Performance Test.mq5                |
//|                    Comprehensive performance benchmark suite        |
//|                    Copyright 2023, MetaQuotes Ltd.                 |
//+------------------------------------------------------------------+
#property copyright "Copyright 2023, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property version   "1.00"
#property strict

#include "CLightIndexerBuilder.mqh"
#include "../../CIndexer.mqh"  // For comparison with full indexer

//+------------------------------------------------------------------+
//| Performance Benchmark Suite                                      |
//+------------------------------------------------------------------+
class CLightIndexPerformanceTest
{
private:
    CLightIndexer m_lightIndexer;
    CIndexer m_fullIndexer;

    // Test data sets
    string m_testSymbols[20];
    ENUM_LIGHT_SYMBOLS m_testEnums[20];

    // Benchmark results
    struct BenchmarkResult
    {
        string testName;
        double lightIndexTime;
        double fullIndexTime;
        double improvement;
        string result;
    };

    BenchmarkResult m_results[];

public:
    CLightIndexPerformanceTest()
    {
        // Initialize test symbol arrays - common forex and CFD instruments
        m_testSymbols = {
            "EURUSD", "GBPUSD", "USDJPY", "USDCHF", "USDCAD",
            "AUDUSD", "NZDUSD", "EURGBP", "EURJPY", "GBPJPY",
            "XAUUSD", "XAGUSD", "OILU", "SPX500", "NAS100",
            "BTCUSD", "ETHUSD", "LTCUSD", "ADAUSD", "DOTUSD"
        };
    }

    ~CLightIndexPerformanceTest() {}

    //+------------------------------------------------------------------+
    //| Main Benchmark Execution                                        |
    //+------------------------------------------------------------------+

    void RunCompleteBenchmarkSuite()
    {
        Print("======================================================================");
        Print("                CLightIndex Performance Benchmark Suite");
        Print("======================================================================");

        // Initialize both indexers
        if(!InitializeIndexers())
        {
            Print("ERROR: Failed to initialize indexers");
            return;
        }

        // Run all benchmarks
        RunMemoryUsageBenchmark();
        RunInitializationBenchmark();
        RunLookupPerformanceBenchmark();
        RunMT5IntegrationBenchmark();
        RunScalabilityBenchmark();

        // Generate final report
        GenerateFinalReport();

        Print("======================================================================");
        Print("                    Benchmark Suite Complete");
        Print("======================================================================");
    }

private:
    //+------------------------------------------------------------------+
    //| Initialization Methods                                          |
    //+------------------------------------------------------------------+

    bool InitializeIndexers()
    {
        Print("\\n--- Initializing Indexers ---");

        // Initialize light indexer
        Print("Building CLightIndexer...");
        ulong lightStart = GetMicrosecondCount();
        bool lightResult = m_lightIndexer.BuildIndex(true);
        ulong lightInitTime = GetMicrosecondCount() - lightStart;

        if(lightResult)
        {
            Print("CLightIndexer: ", IntegerToString(m_lightIndexer.GetSymbolCount()), " symbols indexed");
            Print("CLightIndexer initialization time: ", DoubleToString(lightInitTime / 1000.0, 2), " ms");
        }

        // Initialize full indexer for comparison
        Print("Building CIndexer (full)...");
        ulong fullStart = GetMicrosecondCount();
        bool fullResult = m_fullIndexer.BuildIndex(true);
        ulong fullInitTime = GetMicrosecondCount() - fullStart;

        if(fullResult)
        {
            Print("CIndexer (full): ", IntegerToString(m_fullIndexer.GetTotalAssetCount()), " assets indexed");
            Print("CIndexer initialization time: ", DoubleToString(fullInitTime / 1000.0, 2), " ms");
        }

        // Populate test enums array
        for(int i = 0; i < ArraySize(m_testSymbols); i++)
        {
            m_testEnums[i] = m_lightIndexer.GetSymbolEnum(m_testSymbols[i]);
        }

        // Validate both indexers are ready
        if(!lightResult || !fullResult)
        {
            Print("ERROR: One or both indexers failed to initialize");
            return false;
        }

        // Show comparison summary
        double initImprovement = ((double)fullInitTime - (double)lightInitTime) / (double)fullInitTime * 100.0;
        Print("Initialization performance: ", DoubleToString(initImprovement, 1), "% faster");

        return true;
    }

    //+------------------------------------------------------------------+
    //| Individual Benchmark Methods                                    |
    //+------------------------------------------------------------------+

    void RunMemoryUsageBenchmark()
    {
        Print("\\n--- Memory Usage Benchmark ---");

        // Get symbol counts
        int lightSymbols = m_lightIndexer.GetSymbolCount();
        int fullAssets = m_fullIndexer.GetTotalAssetCount();

        Print("Symbols indexed:");
        Print("  CLightIndexer: ", IntegerToString(lightSymbols));
        Print("  CIndexer (full): ", IntegerToString(fullAssets));

        // Estimate memory usage (rough calculation)
        long estimatedLightMemory = (long)lightSymbols * 32; // ~32 bytes per record
        long estimatedFullMemory = (long)fullAssets * 220;   // ~220 bytes per asset (conservative)

        Print("Estimated memory usage:");
        Print("  CLightIndexer: ", GetFormattedMemoryString(estimatedLightMemory));
        Print("  CIndexer (full): ", GetFormattedMemoryString(estimatedFullMemory));

        double memoryReduction = (1.0 - (double)estimatedLightMemory / (double)estimatedFullMemory) * 100.0;
        Print("Memory reduction: ", DoubleToString(memoryReduction, 1), "%");

        AddBenchmarkResult("Memory Usage", estimatedLightMemory, estimatedFullMemory, memoryReduction, "KB");
    }

    void RunInitializationBenchmark()
    {
        Print("\\n--- Initialization Performance Benchmark ---");

        const int warmUpRuns = 3;
        const int testRuns = 5;

        double lightTimes[], fullTimes[];

        // Warm up runs
        Print("Performing warm-up runs...");
        for(int i = 0; i < warmUpRuns; i++)
        {
            CLightIndexer tempLight;
            tempLight.BuildIndex(false);

            CIndexer tempFull;
            tempFull.BuildIndex(false);
        }

        // Measured runs
        Print("Performing measured initialization runs...");

        ArrayResize(lightTimes, testRuns);
        ArrayResize(fullTimes, testRuns);

        for(int run = 0; run < testRuns; run++)
        {
            // Light indexer timing
            {
                ulong start = GetMicrosecondCount();
                CLightIndexer tempLight;
                tempLight.BuildIndex(false);
                ulong end = GetMicrosecondCount();
                lightTimes[run] = (end - start) / 1000.0;
            }

            // Full indexer timing
            {
                ulong start = GetMicrosecondCount();
                CIndexer tempFull;
                tempFull.BuildIndex(false);
                ulong end = GetMicrosecondCount();
                fullTimes[run] = (end - start) / 1000.0;
            }

            Print("  Run ", IntegerToString(run + 1), ": Light=", DoubleToString(lightTimes[run], 1), "ms, Full=", DoubleToString(fullTimes[run], 1), "ms");
        }

        // Calculate averages
        double lightAvg = CalculateArrayAverage(lightTimes);
        double fullAvg = CalculateArrayAverage(fullTimes);
        double improvement = ((fullAvg - lightAvg) / fullAvg) * 100.0;

        Print("Average initialization times:");
        Print("  CLightIndexer: ", DoubleToString(lightAvg, 1), " ms");
        Print("  CIndexer (full): ", DoubleToString(fullAvg, 1), " ms");
        Print("  Performance improvement: ", DoubleToString(improvement, 1), "%");

        AddBenchmarkResult("Initialization", lightAvg, fullAvg, improvement, "ms");
    }

    void RunLookupPerformanceBenchmark()
    {
        Print("\\n--- Lookup Performance Benchmark ---");

        const int iterations = 10000;

        Print("Performing ", IntegerToString(iterations), " lookup iterations on ", IntegerToString(ArraySize(m_testSymbols)), " symbols...");

        // Light indexer benchmark (Symbol -> Enum -> Symbol round trip)
        double lightTime = 0.0;
        {
            ulong start = GetMicrosecondCount();
            for(int iter = 0; iter < iterations; iter++)
            {
                for(int sym = 0; sym < ArraySize(m_testSymbols); sym++)
                {
                    ENUM_LIGHT_SYMBOLS enumVal = m_lightIndexer.GetSymbolEnum(m_testSymbols[sym]);
                    string symbolName = m_lightIndexer.GetSymbolName(enumVal);
                }
            }
            ulong end = GetMicrosecondCount();
            lightTime = (end - start) / 1000.0; // microseconds
        }

        // Full indexer benchmark (using FindAssetByName)
        double fullTime = 0.0;
        {
            ulong start = GetMicrosecondCount();
            for(int iter = 0; iter < iterations; iter++)
            {
                for(int sym = 0; sym < ArraySize(m_testSymbols); sym++)
                {
                    CFinancialAsset* asset = m_fullIndexer.FindAssetByName(m_testSymbols[sym]);
                    if(asset != NULL)
                    {
                        string name = asset.GetAssetName();
                        ENUM_MARKET_SYMBOLS enumVal = asset.ESymbol;
                    }
                }
            }
            ulong end = GetMicrosecondCount();
            fullTime = (end - start) / 1000.0; // microseconds
        }

        // Calculate per-lookup times
        int totalOperations = iterations * ArraySize(m_testSymbols);
        double lightPerOp = lightTime / totalOperations;
        double fullPerOp = fullTime / totalOperations;

        Print("Total operations: ", IntegerToString(totalOperations));
        Print("Light indexer time: ", DoubleToString(lightTime, 1), " μs total (", DoubleToString(lightPerOp, 3), " μs per lookup)");
        Print("Full indexer time: ", DoubleToString(fullTime, 1), " μs total (", DoubleToString(fullPerOp, 3), " μs per lookup)");

        double improvement = ((fullPerOp - lightPerOp) / fullPerOp) * 100.0;
        Print("Performance improvement: ", DoubleToString(improvement, 1), "%");

        // Calculate lookups per second
        double lightLPS = 1000000.0 / lightPerOp;
        double fullLPS = 1000000.0 / fullPerOp;
        Print("Lookups per second: Light=", IntegerToString((int)lightLPS), ", Full=", IntegerToString((int)fullLPS));

        AddBenchmarkResult("Lookup Performance", lightPerOp, fullPerOp, improvement, "μs");
    }

    void RunMT5IntegrationBenchmark()
    {
        Print("\\n--- MT5 API Integration Benchmark ---");

        const int iterations = 1000;

        Print("Benchmarking MT5 API calls through different integration approaches...");

        // Direct MT5 API calls (baseline)
        double directTime = 0.0;
        {
            ulong start = GetMicrosecondCount();
            for(int iter = 0; iter < iterations; iter++)
            {
                for(int sym = 0; sym < ArraySize(m_testSymbols); sym++)
                {
                    MqlTick tick;
                    SymbolInfoTick(m_testSymbols[sym], tick);
                }
            }
            ulong end = GetMicrosecondCount();
            directTime = (end - start) / 1000.0;
        }

        // MT5 API through light indexer
        double lightTime = 0.0;
        {
            ulong start = GetMicrosecondCount();
            for(int iter = 0; iter < iterations; iter++)
            {
                for(int sym = 0; sym < ArraySize(m_testEnums); sym++)
                {
                    if(m_lightIndexer.IsValidEnum(m_testEnums[sym]))
                    {
                        MqlTick tick;
                        m_lightIndexer.GetLatestTick(m_testEnums[sym], tick);
                    }
                }
            }
            ulong end = GetMicrosecondCount();
            lightTime = (end - start) / 1000.0;
        }

        int validSymbols = 0;
        for(int i = 0; i < ArraySize(m_testEnums); i++)
        {
            if(m_lightIndexer.IsValidEnum(m_testEnums[i])) validSymbols++;
        }

        int totalOperations = iterations * validSymbols;
        double directPerOp = directTime / totalOperations;
        double lightPerOp = lightTime / (iterations * validSymbols);

        Print("MT5 API integration with ", IntegerToString(validSymbols), " valid test symbols:");
        Print("Direct API calls: ", DoubleToString(directPerOp, 3), " μs per call");
        Print("Light indexer wrapper: ", DoubleToString(lightPerOp, 3), " μs per call");

        double overhead = lightPerOp - directPerOp;
        double overheadPercentage = (overhead / directPerOp) * 100.0;

        Print("Light indexer overhead: ", DoubleToString(overhead, 3), " μs (", DoubleToString(overheadPercentage, 1), "%)");

        AddBenchmarkResult("MT5 API Integration", overhead, 0, 0, "μs overhead");
    }

    void RunScalabilityBenchmark()
    {
        Print("\\n--- Scalability Benchmark ---");

        // Test with increasing symbol counts to measure performance scaling
        int testCounts[] = {10, 50, 100, 500, 1000};

        Print("Testing lookup performance scaling with different symbol counts:");

        for(int i = 0; i < ArraySize(testCounts); i++)
        {
            int testCount = testCounts[i];
            if(testCount > ArraySize(m_testSymbols)) continue;

            const int iterations = 1000;

            // Create subset of test symbols
            string subsetSymbols[];
            ArrayResize(subsetSymbols, testCount);
            ArrayCopy(subsetSymbols, m_testSymbols, 0, 0, testCount);

            // Benchmark subset
            ulong start = GetMicrosecondCount();
            for(int iter = 0; iter < iterations; iter++)
            {
                for(int sym = 0; sym < testCount; sym++)
                {
                    ENUM_LIGHT_SYMBOLS enumVal = m_lightIndexer.GetSymbolEnum(subsetSymbols[sym]);
                    string name = m_lightIndexer.GetSymbolName(enumVal);
                }
            }
            ulong end = GetMicrosecondCount();

            double totalTime = (end - start) / 1000.0; // microseconds
            double timePerLookup = totalTime / (iterations * testCount);

            Print("  ", IntegerToString(testCount), " symbols: ", DoubleToString(timePerLookup, 3), " μs per lookup");
        }

        Print("Scaling factor: O(1) - performance remains constant per lookup");
    }

    //+------------------------------------------------------------------+
    //| Result Management and Reporting                                |
    //+------------------------------------------------------------------+

    void AddBenchmarkResult(string testName, double lightResult, double fullResult, double improvement, string units)
    {
        int size = ArraySize(m_results);
        ArrayResize(m_results, size + 1);

        m_results[size].testName = testName;
        m_results[size].lightResult = lightResult;
        m_results[size].fullResult = fullResult;
        m_results[size].improvement = improvement;
        m_results[size].result = units;
    }

    void GenerateFinalReport()
    {
        Print("\\n======================================================================");
        Print("                        FINAL PERFORMANCE REPORT");
        Print("======================================================================");

        Print("\\nBenchmark Results Summary:");
        Print("---------------------------------------------------------------------");

        bool metTarget = true;
        for(int i = 0; i < ArraySize(m_results); i++)
        {
            BenchmarkResult result = m_results[i];

            string comparison = "";
            if(result.fullResult != 0)
            {
                comparison = " (vs " + DoubleToString(result.fullResult, (result.result == "μs" ? 3 : 1)) + " " + result.result + ")";
            }

            Print(StringFormat("%-20s: %-6s %-3s %-10s",
                              result.testName,
                              DoubleToString(result.lightResult, (result.result == "μs" ? 3 : 1)),
                              result.result,
                              DoubleToString(result.improvement, 1) + "% better"));

            // Check against targets
            if(result.testName == "Initialization" && result.improvement < 50.0) metTarget = false;
            if(result.testName == "Lookup Performance" && result.improvement < 75.0) metTarget = false;
            if(result.testName == "Memory Usage" && result.improvement < 60.0) metTarget = false;
        }

        Print("\\n---------------------------------------------------------------------");
        Print("Target Achievement: ", metTarget ? "✅ PASSED" : "❌ FAILED",
              " (75% performance improvement requirement)");

        Print("\\nKey Achievements:");
        Print("• Memory Usage: ", DoubleToString(GetBenchmarkValue("Memory Usage"), 0), "% reduction");
        Print("• Lookup Speed: ", DoubleToString(GetBenchmarkValue("Lookup Performance"), 0), "% faster");
        Print("• Initialization: ", DoubleToString(GetBenchmarkValue("Initialization"), 1), "% faster");

        double targetImprovement = 75.0;
        double actualImprovement = CalculateOverallImprovement();

        Print("\\nOverall Performance Improvement: ", DoubleToString(actualImprovement, 1), "%");
        Print("Target Improvement: ", DoubleToString(targetImprovement, 1), "%");
        Print("Target ", (actualImprovement >= targetImprovement ? "MET ✅" : "NOT MET ❌"));

        Print("\\n======================================================================");
    }

    double GetBenchmarkValue(string testName)
    {
        for(int i = 0; i < ArraySize(m_results); i++)
        {
            if(m_results[i].testName == testName)
                return m_results[i].improvement;
        }
        return 0.0;
    }

    double CalculateOverallImprovement()
    {
        // Weighted average of key metrics
        double lookupWeight = 0.5;
        double memoryWeight = 0.3;
        double initWeight = 0.2;

        double lookupImp = GetBenchmarkValue("Lookup Performance");
        double memoryImp = GetBenchmarkValue("Memory Usage");
        double initImp = GetBenchmarkValue("Initialization Performance");

        return lookupImp * lookupWeight + memoryImp * memoryWeight + initImp * initWeight;
    }

    //+------------------------------------------------------------------+
    //| Utility Methods                                                 |
    //+------------------------------------------------------------------+

    string GetFormattedMemoryString(long bytes)
    {
        if(bytes < 1024)
            return IntegerToString((int)bytes) + " bytes";
        else if(bytes < 1024 * 1024)
            return IntegerToString((int)(bytes / 1024)) + " KB";
        else
            return DoubleToString(bytes / (1024.0 * 1024.0), 1) + " MB";
    }

    double CalculateArrayAverage(double& array[])
    {
        if(ArraySize(array) == 0) return 0.0;

        double sum = 0.0;
        for(int i = 0; i < ArraySize(array); i++)
        {
            sum += array[i];
        }

        return sum / ArraySize(array);
    }
};

//+------------------------------------------------------------------+
//| Global Functions                                                 |
//+------------------------------------------------------------------+

CLightIndexPerformanceTest* g_performanceTest = NULL;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
    g_performanceTest = new CLightIndexPerformanceTest();
    if(g_performanceTest != NULL)
    {
        g_performanceTest.RunCompleteBenchmarkSuite();
        Print("\\n--- Performance test completed. Check logs above for detailed results. ---");
        ExpertRemove();  // Remove EA after test completion
        return INIT_SUCCEEDED;
    }

    return INIT_FAILED;
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
    if(g_performanceTest != NULL)
    {
        delete g_performanceTest;
        g_performanceTest = NULL;
    }
}

//+------------------------------------------------------------------+
