//+------------------------------------------------------------------+
//|                    CLightIndexerBuilder.mqh                       |
//|                    Automated construction from MT5 symbols        |
//|                    Copyright 2023, MetaQuotes Ltd.                 |
//+------------------------------------------------------------------+
#property copyright "Copyright 2023, MetaQuotes Ltd."
#property link      "https://www.mql5.com"

// Include required components
#include "CLightIndexer.mqh"

class CLightIndexerBuilder
{
private:
    CLightIndexer* m_indexer;       // Target indexer to populate
    int m_startingEnumValue;        // Starting enum value for assignment
    int m_nextEnumValue;            // Next available enum value
    int m_symbolsProcessed;         // Counter for processed symbols
    int m_symbolsAdded;             // Counter for successfully added symbols

public:
    //+------------------------------------------------------------------+
    //| Constructor & Configuration                                     |
    //+------------------------------------------------------------------+
    CLightIndexerBuilder(CLightIndexer* indexer, int startingEnum = 1000)
    {
        m_indexer = indexer;
        m_startingEnumValue = startingEnum;
        m_nextEnumValue = startingEnum;
        m_symbolsProcessed = 0;
        m_symbolsAdded = 0;
    }

    ~CLightIndexerBuilder()
    {
        // No cleanup needed
    }

    //+------------------------------------------------------------------+
    //| Main Construction Methods                                       |
    //+------------------------------------------------------------------+

    // Build index from MT5 SymbolsTotal() enumeration
    bool BuildFromMT5Symbols(bool includeAllSymbols = true)
    {
        Print("=== CLightIndexerBuilder: Building from MT5 symbols ===");

        // Reset counters
        ResetCounters();

        // Get total symbol count from MT5
        int totalSymbols = SymbolsTotal(includeAllSymbols);
        Print("Found ", IntegerToString(totalSymbols), " symbols in MT5 terminal");

        if(totalSymbols <= 0)
        {
            Print("ERROR: No symbols available from MT5");
            return false;
        }

        // Process each symbol
        bool success = true;
        for(int i = 0; i < totalSymbols; i++)
        {
            string symbolName = SymbolName(i, includeAllSymbols);

            if(symbolName == "")
            {
                Print("WARNING: Empty symbol name at index ", IntegerToString(i));
                continue;
            }

            m_symbolsProcessed++;

            // Validate and add symbol
            if(ValidateSymbol(symbolName) && ShouldIncludeSymbol(symbolName))
            {
                if(CreateRecordForSymbol(symbolName, m_nextEnumValue))
                {
                    m_symbolsAdded++;
                    m_nextEnumValue++;  // Increment for next symbol
                }
            }

            // Progress indicator for large symbol counts
            if(m_symbolsProcessed % 1000 == 0 || m_symbolsProcessed == totalSymbols)
            {
                Print("Processed ", IntegerToString(m_symbolsProcessed), " symbols, added ", IntegerToString(m_symbolsAdded));
            }
        }

        Print("=== Build Summary ===");
        Print("Total symbols processed: ", IntegerToString(m_symbolsProcessed));
        Print("Successfully added: ", IntegerToString(m_symbolsAdded));
        Print("Final enum value: ", IntegerToString(m_nextEnumValue - 1));

        if(m_symbolsAdded == 0)
        {
            Print("ERROR: No symbols were successfully added to index");
            success = false;
        }

        return success;
    }

    // Build index from custom symbol array
    bool BuildFromCustomList(const string& symbols[])
    {
        Print("=== CLightIndexerBuilder: Building from custom symbol list ===");

        // Reset counters
        ResetCounters();

        // Validate input array
        int totalSymbols = ArraySize(symbols);
        if(totalSymbols <= 0)
        {
            Print("ERROR: Empty symbol array provided");
            return false;
        }

        Print("Processing ", IntegerToString(totalSymbols), " custom symbols");

        // Process each symbol from array
        bool success = false;
        for(int i = 0; i < totalSymbols; i++)
        {
            string symbolName = symbols[i];

            if(symbolName == "")
            {
                Print("WARNING: Empty symbol name at index ", IntegerToString(i));
                continue;
            }

            m_symbolsProcessed++;

            // For custom lists, be more permissive with validation
            if(CreateRecordForSymbol(symbolName, m_nextEnumValue))
            {
                m_symbolsAdded++;
                m_nextEnumValue++;
                success = true;
            }
        }

        Print("=== Custom List Build Summary ===");
        Print("Total symbols processed: ", IntegerToString(m_symbolsProcessed));
        Print("Successfully added: ", IntegerToString(m_symbolsAdded));

        return success && (m_symbolsAdded > 0);
    }

    //+------------------------------------------------------------------+
    //| Validation and Filtering Methods                                |
    //+------------------------------------------------------------------+

    // Validate symbol for inclusion in light index
    bool ValidateSymbol(string symbol) const
    {
        if(StringLen(symbol) == 0)
            return false;

        // Check if symbol exists in terminal and is accessible
        if(!SymbolInfoInteger(symbol, SYMBOL_SELECT))
        {
            // Try to select the symbol
            if(!SymbolSelect(symbol, true))
            {
                return false;  // Symbol not available
            }
        }

        // Check for valid symbol properties
        double point = SymbolInfoDouble(symbol, SYMBOL_POINT);
        if(point <= 0)
            return false;  // Invalid point size

        int digits = (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS);
        if(digits < 0)
            return false;  // Invalid digits

        return true;
    }

    // Determine if symbol should be included (filtering logic)
    bool ShouldIncludeSymbol(string symbol) const
    {
        // Exclude problematic symbols
        if(StringFind(symbol, " ") >= 0)
            return false;  // No spaces in symbol names

        if(StringLen(symbol) > 20)
            return false;  // Reasonable length limit

        // Additional filtering can be implemented here
        // For example, exclude certain asset classes, etc.

        return true;
    }

    //+------------------------------------------------------------------+
    //| Symbol Processing Methods                                       |
    //+------------------------------------------------------------------+

    // Create and add a record for a symbol
    bool CreateRecordForSymbol(string symbolName, int enumValue)
    {
        // Create the record
        CLightAssetRecord* record = new CLightAssetRecord((ENUM_LIGHT_SYMBOLS)enumValue, symbolName);

        if(record == NULL)
        {
            Print("ERROR: Failed to create record for symbol ", symbolName);
            return false;
        }

        // Validate record
        if(!record.IsValid())
        {
            Print("ERROR: Invalid record created for symbol ", symbolName);
            delete record;
            return false;
        }

        // Add record to indexer
        if(!m_indexer.AddRecord(record))
        {
            Print("ERROR: Failed to add record for symbol ", symbolName, " (duplicate?)");
            delete record;
            return false;
        }

        return true;
    }

    //+------------------------------------------------------------------+
    //| Configuration Methods                                           |
    //+------------------------------------------------------------------+

    // Set the starting enum value for auto-assignment
    void SetStartingEnumValue(int value)
    {
        m_startingEnumValue = value;
        m_nextEnumValue = value;
    }

    // Get current configuration
    int GetStartingEnumValue() const
    {
        return m_startingEnumValue;
    }

    int GetNextEnumValue() const
    {
        return m_nextEnumValue;
    }

    //+------------------------------------------------------------------+
    //| Statistics and Monitoring                                       |
    //+------------------------------------------------------------------+

    // Get processing statistics
    int GetSymbolsProcessed() const
    {
        return m_symbolsProcessed;
    }

    int GetSymbolsAdded() const
    {
        return m_symbolsAdded;
    }

    double GetSuccessRate() const
    {
        if(m_symbolsProcessed == 0)
            return 0.0;

        return (double)m_symbolsAdded / (double)m_symbolsProcessed * 100.0;
    }

    // Print build statistics
    void PrintBuildStatistics() const
    {
        Print("=== CLightIndexerBuilder Statistics ===");
        Print("Starting enum value: ", IntegerToString(m_startingEnumValue));
        Print("Final enum value: ", IntegerToString(m_nextEnumValue - 1));
        Print("Symbols processed: ", IntegerToString(m_symbolsProcessed));
        Print("Symbols added: ", IntegerToString(m_symbolsAdded));
        Print("Success rate: ", DoubleToString(GetSuccessRate(), 1), "%");
        Print("========================================");
    }

    //+------------------------------------------------------------------+
    //| Utility Methods                                                 |
    //+------------------------------------------------------------------+

private:
    // Reset processing counters
    void ResetCounters()
    {
        m_nextEnumValue = m_startingEnumValue;
        m_symbolsProcessed = 0;
        m_symbolsAdded = 0;
    }

    // Validate indexer reference
    bool ValidateIndexer() const
    {
        if(m_indexer == NULL)
        {
            Print("ERROR: Invalid indexer reference");
            return false;
        }

        return true;
    }
};

//+------------------------------------------------------------------+
//| Utility Functions                                                |
//+------------------------------------------------------------------+

// Convenience function to build light index from MT5 symbols
bool BuildLightIndex(CLightIndexer& indexer, bool includeAllSymbols = true, int startingEnum = 1000)
{
    CLightIndexerBuilder builder(GetPointer(indexer), startingEnum);
    return builder.BuildFromMT5Symbols(includeAllSymbols);
}

// Convenience function to build light index from custom symbols
bool BuildLightIndexFromList(CLightIndexer& indexer, const string& symbols[], int startingEnum = 1000)
{
    CLightIndexerBuilder builder(GetPointer(indexer), startingEnum);
    return builder.BuildFromCustomList(symbols);
}

//+------------------------------------------------------------------+
