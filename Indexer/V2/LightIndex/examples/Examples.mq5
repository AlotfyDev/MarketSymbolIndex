//+------------------------------------------------------------------+
//|                    CLightIndex Examples.mq5                        |
//|                    Comprehensive usage examples                    |
//|                    Copyright 2023, MetaQuotes Ltd.                 |
//+------------------------------------------------------------------+
#property copyright "Copyright 2023, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property version   "1.00"
#property strict

#include "CLightIndexerBuilder.mqh"

//+------------------------------------------------------------------+
//| Expert Advisor for CLightIndex demonstrations                    |
//+------------------------------------------------------------------+
class CLightIndexExampleEA
{
private:
    CLightIndexer m_indexer;
    bool m_initialized;

public:
    CLightIndexExampleEA() : m_initialized(false) {}
    ~CLightIndexExampleEA() {}

    //+------------------------------------------------------------------+
    //| Initialization                                                  |
    //+------------------------------------------------------------------+
    void OnInit()
    {
        Print("=== CLightIndex Examples Started ===");

        // Initialize the light indexer
        if(InitializeLightIndexer())
        {
            Print("CLightIndex initialized successfully");

            // Run comprehensive examples
            DemonstrateCoreFeatures();
            DemonstrateMT5Integration();
            DemonstratePerformance();
            DemonstrateTradingScenarios();

            Print("\\n=== All Examples Completed ===");
            m_indexer.PrintStatistics();
        }
        else
        {
            Print("ERROR: Failed to initialize CLightIndex");
            ExpertRemove();
        }
    }

    //+------------------------------------------------------------------+
    //| Deinitialization                                                |
    //+------------------------------------------------------------------+
    void OnDeinit(const int reason)
    {
        Print("=== CLightIndex Examples Ended ===");
    }

private:
    //+------------------------------------------------------------------+
    //| Initialization Methods                                          |
    //+------------------------------------------------------------------+

    bool InitializeLightIndexer()
    {
        Print("\\n--- Initializing CLightIndexer ---");

        // Build index from MT5 symbols
        if(!m_indexer.BuildIndex(true))  // Include all symbols
        {
            Print("ERROR: Failed to build light index");
            return false;
        }

        m_initialized = true;
        return true;
    }

    //+------------------------------------------------------------------+
    //| Core Feature Demonstrations                                     |
    //+------------------------------------------------------------------+

    void DemonstrateCoreFeatures()
    {
        Print("\\n--- Core Features Demonstration ---");

        // Basic symbol translation
        DemonstrateBasicTranslation();

        // Bidirectional lookups
        DemonstrateBidirectionalLookups();

        // Validation and error handling
        DemonstrateValidation();

        // Bulk operations
        DemonstrateBulkOperations();
    }

    void DemonstrateBasicTranslation()
    {
        Print("\\n  Basic Symbol Translation:");

        // Common forex pairs
        string symbols[5] = {"EURUSD", "GBPUSD", "USDJPY", "AUDUSD", "USDCAD"};

        for(int i = 0; i < ArraySize(symbols); i++)
        {
            ENUM_LIGHT_SYMBOLS symbolEnum = m_indexer.GetSymbolEnum(symbols[i]);
            string symbolName = m_indexer.GetSymbolName(symbolEnum);

            if(symbolEnum != LIGHT_SYMBOL_UNKNOWN)
            {
                Print("    ", symbols[i], " -> Enum: ", IntegerToString((int)symbolEnum), " -> Symbol: ", symbolName);
            }
            else
            {
                Print("    ", symbols[i], " -> NOT FOUND");
            }
        }
    }

    void DemonstrateBidirectionalLookups()
    {
        Print("\\n  Bidirectional Lookup Verification:");

        // Test round-trip consistency
        string testSymbols[3] = {"EURUSD", "GBPUSD", "USDJPY"};

        for(int i = 0; i < ArraySize(testSymbols); i++)
        {
            // Symbol -> Enum -> Symbol
            ENUM_LIGHT_SYMBOLS enumValue = m_indexer.GetSymbolEnum(testSymbols[i]);
            string roundTripSymbol = m_indexer.GetSymbolName(enumValue);

            bool consistent = (roundTripSymbol == testSymbols[i]);

            Print("    ", testSymbols[i], " -> ", IntegerToString((int)enumValue), " -> ", roundTripSymbol,
                  " [", consistent ? "CONSISTENT" : "ERROR", "]");
        }
    }

    void DemonstrateValidation()
    {
        Print("\\n  Validation Examples:");

        // Valid symbols
        string validSymbols[2] = {"EURUSD", "GBPUSD"};
        for(int i = 0; i < ArraySize(validSymbols); i++)
        {
            bool isValid = m_indexer.IsValidSymbol(validSymbols[i]);
            Print("    ", validSymbols[i], " valid: ", isValid ? "YES" : "NO");
        }

        // Invalid symbols
        string invalidSymbols[2] = {"INVALID", ""};
        for(int i = 0; i < ArraySize(invalidSymbols); i++)
        {
            bool isValid = m_indexer.IsValidSymbol(invalidSymbols[i]);
            Print("    '", invalidSymbols[i], "' valid: ", isValid ? "YES" : "NO");
        }
    }

    void DemonstrateBulkOperations()
    {
        Print("\\n  Bulk Operations Example:");

        // Get 10 consecutive enum values and convert to symbols
        int bulkCount = MathMin(10, m_indexer.GetSymbolCount());
        ENUM_LIGHT_SYMBOLS bulkEnums[];

        ArrayResize(bulkEnums, bulkCount);

        // Create array of consecutive enums starting from 1000
        for(int i = 0; i < bulkCount; i++)
        {
            bulkEnums[i] = (ENUM_LIGHT_SYMBOLS)(1000 + i);
        }

        Print("    Converting ", IntegerToString(bulkCount), " enum values to symbols:");
        for(int i = 0; i < bulkCount; i++)
        {
            string symbolName = m_indexer.GetSymbolName(bulkEnums[i]);
            if(symbolName != "")
            {
                Print("      ", IntegerToString((int)bulkEnums[i]), " -> ", symbolName);
            }
        }
    }

    //+------------------------------------------------------------------+
    //| MT5 API Integration Demonstrations                              |
    //+------------------------------------------------------------------+

    void DemonstrateMT5Integration()
    {
        Print("\\n--- MT5 API Integration ---");

        // Tick data retrieval
        DemonstrateTickRetrieval();

        // Price data access
        DemonstratePriceData();

        // Symbol properties
        DemonstrateSymbolProperties();
    }

    void DemonstrateTickRetrieval()
    {
        Print("\\n  Tick Data Retrieval:");

        string testSymbols[3] = {"EURUSD", "GBPUSD", "USDJPY"};

        for(int i = 0; i < ArraySize(testSymbols); i++)
        {
            ENUM_LIGHT_SYMBOLS symbolEnum = m_indexer.GetSymbolEnum(testSymbols[i]);

            if(m_indexer.IsValidEnum(symbolEnum))
            {
                MqlTick tick;
                if(m_indexer.GetLatestTick(symbolEnum, tick))
                {
                    Print("    ", testSymbols[i], " tick - Bid: ", DoubleToString(tick.bid, 5),
                          ", Ask: ", DoubleToString(tick.ask, 5),
                          ", Spread: ", DoubleToString((tick.ask - tick.bid) * 100000, 1), " pips");
                }
                else
                {
                    Print("    ", testSymbols[i], " - No tick data available");
                }
            }
        }
    }

    void DemonstratePriceData()
    {
        Print("\\n  Price Data Access:");

        ENUM_LIGHT_SYMBOLS eurusd = m_indexer.GetSymbolEnum("EURUSD");
        if(m_indexer.IsValidEnum(eurusd))
        {
            double bid = m_indexer.GetBidPrice(eurusd);
            double ask = m_indexer.GetAskPrice(eurusd);

            if(bid > 0 && ask > 0)
            {
                Print("    EURUSD - Bid: ", DoubleToString(bid, 5), ", Ask: ", DoubleToString(ask, 5));
            }
            else
            {
                Print("    EURUSD - Price data not available");
            }
        }
    }

    void DemonstrateSymbolProperties()
    {
        Print("\\n  Symbol Properties:");

        string testSymbols[2] = {"EURUSD", "XAUUSD"};

        for(int i = 0; i < ArraySize(testSymbols); i++)
        {
            ENUM_LIGHT_SYMBOLS symbolEnum = m_indexer.GetSymbolEnum(testSymbols[i]);

            if(m_indexer.IsValidEnum(symbolEnum))
            {
                double point = m_indexer.GetPointSize(symbolEnum);
                int digits = m_indexer.GetDigits(symbolEnum);
                double contractSize = m_indexer.GetContractSize(symbolEnum);

                Print("    ", testSymbols[i], " - Point: ", DoubleToString(point, 6),
                      ", Digits: ", IntegerToString(digits),
                      ", Contract Size: ", DoubleToString(contractSize, 0));
            }
        }
    }

    //+------------------------------------------------------------------+
    //| Performance Demonstrations                                      |
    //+------------------------------------------------------------------+

    void DemonstratePerformance()
    {
        Print("\\n--- Performance Benchmark ---");

        // Quick lookup speed test
        DemonstrateLookupSpeed();

        // Memory usage
        DemonstrateMemoryUsage();

        // Initialization time
        DemonstrateInitializationTime();
    }

    void DemonstrateLookupSpeed()
    {
        Print("\\n  Lookup Speed Test:");

        string testSymbols[5] = {"EURUSD", "GBPUSD", "USDJPY", "AUDUSD", "USDCAD"};

        const int iterations = 1000;
        ulong startTime = GetMicrosecondCount();

        // Perform multiple lookups
        for(int i = 0; i < iterations; i++)
        {
            for(int j = 0; j < ArraySize(testSymbols); j++)
            {
                ENUM_LIGHT_SYMBOLS symbol = m_indexer.GetSymbolEnum(testSymbols[j]);
                string name = m_indexer.GetSymbolName(symbol);
            }
        }

        ulong endTime = GetMicrosecondCount();
        double totalMicroseconds = endTime - startTime;
        double avgPerLookup = totalMicroseconds / (iterations * ArraySize(testSymbols));

        Print("    Performed ", IntegerToString(iterations), " iterations with ", IntegerToString(ArraySize(testSymbols)), " symbols");
        Print("    Total time: ", DoubleToString(totalMicroseconds / 1000.0, 2), " ms");
        Print("    Average lookup time: ", DoubleToString(avgPerLookup, 3), " microseconds");
        Print("    Lookups per second: ", IntegerToString((int)(1000000 / avgPerLookup)));
    }

    void DemonstrateMemoryUsage()
    {
        Print("\\n  Memory Usage:");

        string memoryUsage = m_indexer.GetMemoryUsageString();
        Print("    Estimated memory usage: ", memoryUsage);
        Print("    Total indexed symbols: ", IntegerToString(m_indexer.GetSymbolCount()));

        if(m_indexer.GetSymbolCount() > 0)
        {
            int bytesPerSymbol = (int)((long)m_indexer.GetSymbolCount() * 32 / m_indexer.GetSymbolCount());
            Print("    Average bytes per symbol: ", IntegerToString(bytesPerSymbol));
        }
    }

    void DemonstrateInitializationTime()
    {
        Print("\\n  Initialization Performance:");

        ulong initTime = m_indexer.GetInitializationTime();
        Print("    Initialization time: ", DoubleToString(initTime / 1000.0, 2), " ms");
        Print("    Last update: ", TimeToString(m_indexer.GetLastUpdate()));
    }

    //+------------------------------------------------------------------+
    //| Trading Scenario Demonstrations                                 |
    //+------------------------------------------------------------------+

    void DemonstrateTradingScenarios()
    {
        Print("\\n--- Trading Scenarios ---");

        // Arbitrage detection simulation
        DemonstrateArbitrageDetection();

        // Portfolio position tracking
        DemonstratePortfolioTracking();
    }

    void DemonstrateArbitrageDetection()
    {
        Print("\\n  Arbitrage Detection Scenario:");

        // Triangular arbitrage detection using EURUSD-GBPUSD-EURGBP
        ENUM_LIGHT_SYMBOLS eurusd = m_indexer.GetSymbolEnum("EURUSD");
        ENUM_LIGHT_SYMBOLS gbpusd = m_indexer.GetSymbolEnum("GBPUSD");
        ENUM_LIGHT_SYMBOLS eurgbp = m_indexer.GetSymbolEnum("EURGBP");

        if(m_indexer.IsValidEnum(eurusd) && m_indexer.IsValidEnum(gbpusd) && m_indexer.IsValidEnum(eurgbp))
        {
            double eurusd_rate = m_indexer.GetBidPrice(eurusd);
            double gbpusd_rate = m_indexer.GetBidPrice(gbpusd);
            double eurgbp_rate = m_indexer.GetBidPrice(eurgbp);

            Print("    EURUSD: ", DoubleToString(eurusd_rate, 5));
            Print("    GBPUSD: ", DoubleToString(gbpusd_rate, 5));
            Print("    EURGBP: ", DoubleToString(eurgbp_rate, 5));

            // Check for triangular arbitrage opportunity
            // EUR -> GBP -> USD -> EUR
            double synthetic_rate = eurusd_rate / (gbpusd_rate * eurgbp_rate);
            double arbitrage_opportunity = synthetic_rate - eurusd_rate;

            Print("    Synthetic EURUSD: ", DoubleToString(synthetic_rate, 5));
            Print("    Arbitrage opportunity: ", DoubleToString(arbitrage_opportunity * 100000, 1), " pips");

            if(MathAbs(arbitrage_opportunity) > 0.0001) // 1 pip opportunity
            {
                Print("    *** ARBITRAGE OPPORTUNITY DETECTED ***");
            }
            else
            {
                Print("    No significant arbitrage opportunity");
            }
        }
        else
        {
            Print("    Required symbols not available for arbitrage detection");
        }
    }

    void DemonstratePortfolioTracking()
    {
        Print("\\n  Portfolio Tracking Scenario:");

        // Simulate a portfolio with positions in multiple symbols
        struct PortfolioPosition
        {
            ENUM_LIGHT_SYMBOLS symbol;
            double volume;
            double entryPrice;
        };

        PortfolioPosition positions[3];

        // Build portfolio - this would normally come from trading history
        positions[0].symbol = m_indexer.GetSymbolEnum("EURUSD");
        positions[0].volume = 10000;  // 10K EURUSD
        positions[0].entryPrice = 1.0850;

        positions[1].symbol = m_indexer.GetSymbolEnum("GBPUSD");
        positions[1].volume = -5000;  // -5K GBPUSD
        positions[1].entryPrice = 1.2650;

        positions[2].symbol = m_indexer.GetSymbolEnum("XAUUSD");
        positions[2].volume = 10;     // 10 oz Gold
        positions[2].entryPrice = 1950.00;

        double totalValue = 0;
        double totalPnL = 0;

        Print("    Portfolio Positions:");
        for(int i = 0; i < ArraySize(positions); i++)
        {
            if(m_indexer.IsValidEnum(positions[i].symbol))
            {
                string symbolName = m_indexer.GetSymbolName(positions[i].symbol);
                double currentPrice = positions[i].volume > 0 ?
                    m_indexer.GetBidPrice(positions[i].symbol) :
                    m_indexer.GetAskPrice(positions[i].symbol);

                double positionValue = positions[i].volume * currentPrice;
                double entryValue = positions[i].volume * positions[i].entryPrice;
                double pnl = positionValue - entryValue;

                Print("      ", symbolName, " - Volume: ", DoubleToString(positions[i].volume, 0),
                      ", Current: ", DoubleToString(currentPrice, 5),
                      ", PnL: ", DoubleToString(pnl, 2));

                totalValue += positionValue;
                totalPnL += pnl;
            }
        }

        Print("    Portfolio Summary:");
        Print("      Total Value: ", DoubleToString(totalValue, 2));
        Print("      Total PnL: ", DoubleToString(totalPnL, 2));
        Print("      Return %: ", DoubleToString((totalPnL / (totalValue - totalPnL)) * 100, 2), "%");
    }
};

//+------------------------------------------------------------------+
//| Global Functions                                                 |
//+------------------------------------------------------------------+

CLightIndexExampleEA* g_lightIndexEA = NULL;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
    g_lightIndexEA = new CLightIndexExampleEA();
    if(g_lightIndexEA != NULL)
    {
        g_lightIndexEA.OnInit();
        return INIT_SUCCEEDED;
    }

    return INIT_FAILED;
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
    if(g_lightIndexEA != NULL)
    {
        g_lightIndexEA.OnDeinit(reason);
        delete g_lightIndexEA;
        g_lightIndexEA = NULL;
    }
}

//+------------------------------------------------------------------+
