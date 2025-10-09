//+------------------------------------------------------------------+
//|                    CLightAssetRecord.mqh                          |
//|                    Minimal data structure for symbol↔enum pairing |
//|                    Copyright 2023, MetaQuotes Ltd.                 |
//+------------------------------------------------------------------+
#property copyright "Copyright 2023, MetaQuotes Ltd."
#property link      "https://www.mql5.com"

// Local enum definition for CLightIndex - will be mapped to main enum later
enum ENUM_LIGHT_SYMBOLS
{
    LIGHT_SYMBOL_UNKNOWN = 0,
    // Dynamic symbols will be added starting from 1000
    LIGHT_SYMBOL_START = 1000
};

//+------------------------------------------------------------------+
//| CLightAssetRecord Class                                          |
//| Purpose: Minimal data storage for symbol↔enum translation        |
//| Memory: ~32 bytes per record (83% reduction vs full SFinancialAsset) |
//+------------------------------------------------------------------+
class CLightAssetRecord
{
private:
    ENUM_LIGHT_SYMBOLS  m_enumValue;    // Enum constant (4 bytes)
    string              m_symbolName;   // MT5 symbol name (reference to string pool)

public:
    //+------------------------------------------------------------------+
    //| Constructor                                                       |
    //+------------------------------------------------------------------+
    CLightAssetRecord(ENUM_LIGHT_SYMBOLS enumValue, string symbolName)
    {
        m_enumValue = enumValue;
        m_symbolName = symbolName;
    }

    //+------------------------------------------------------------------+
    //| Destructor                                                        |
    //+------------------------------------------------------------------+
    ~CLightAssetRecord()
    {
        // String is reference-counted, no manual cleanup needed
    }

    //+------------------------------------------------------------------+
    //| Property Access Methods                                          |
    //+------------------------------------------------------------------+

    // Get the enum value for this symbol
    ENUM_LIGHT_SYMBOLS EnumValue() const
    {
        return m_enumValue;
    }

    // Get the symbol name
    string SymbolName() const
    {
        return m_symbolName;
    }

    //+------------------------------------------------------------------+
    //| Validation Methods                                               |
    //+------------------------------------------------------------------+

    // Check if the record is valid (has both enum and symbol)
    bool IsValid() const
    {
        return (m_enumValue != LIGHT_SYMBOL_UNKNOWN && StringLen(m_symbolName) > 0);
    }

    //+------------------------------------------------------------------+
    //| Utility Methods                                                  |
    //+------------------------------------------------------------------+

    // Convert record to string representation for debugging
    string ToString() const
    {
        return StringFormat("CLightAssetRecord(Symbol: %s, Enum: %d)",
                           m_symbolName, (int)m_enumValue);
    }

    // Get memory footprint estimate (for diagnostics)
    int GetMemoryFootprint() const
    {
        // Enum value: 4 bytes
        // String reference: 8 bytes (MQL5 string reference overhead)
        // Object overhead: ~16 bytes
        // Total estimate: ~32 bytes
        return 32;
    }
};

//+------------------------------------------------------------------+
//| Global Helper Functions                                          |
//+------------------------------------------------------------------+

// Create a light asset record for a symbol with auto-generated enum
CLightAssetRecord* CreateLightAssetRecord(string symbolName, int enumValue)
{
    return new CLightAssetRecord((ENUM_LIGHT_SYMBOLS)enumValue, symbolName);
}

// Validate symbol name for use in light index
bool ValidateSymbolForLightIndex(string symbol)
{
    if(StringLen(symbol) == 0) return false;

    // Check for valid MT5 symbol characters (alphanumeric, underscore, hyphen)
    for(int i = 0; i < StringLen(symbol); i++)
    {
        ushort ch = StringGetCharacter(symbol, i);
        if(!((ch >= 'A' && ch <= 'Z') || (ch >= 'a' && ch <= 'z') ||
             (ch >= '0' && ch <= '9') || ch == '_' || ch == '-' ||
             ch == '.' || ch == '/'))
        {
            return false;
        }
    }

    return true;
}

//+------------------------------------------------------------------+
