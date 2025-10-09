#ifndef __ENUM_MARKET_SYMBOLS_V2_MQH__
#define __ENUM_MARKET_SYMBOLS_V2_MQH__

//+------------------------------------------------------------------+
//| Market Symbols Enumeration V2.0                                 |
//+------------------------------------------------------------------+
enum ENUM_MARKET_SYMBOLS
{
    SYMBOL_UNKNOWN = 0
    // Dynamic symbols will be added by the indexer
};

//+------------------------------------------------------------------+
//| Get Symbol Name from Enum                                        |
//+------------------------------------------------------------------+
string GetSymbolNameFromEnum(ENUM_MARKET_SYMBOLS symbolEnum)
{
    // This would be populated dynamically by the indexer
    // For now, return the enum value as string
    return IntegerToString(symbolEnum);
}

//+------------------------------------------------------------------+
//| Get Enum from Symbol Name                                        |
//+------------------------------------------------------------------+
ENUM_MARKET_SYMBOLS GetEnumFromSymbolName(string symbolName)
{
    // This would be implemented by the indexer to map names to enums
    // For now, return UNKNOWN
    return SYMBOL_UNKNOWN;
}

#endif // __ENUM_MARKET_SYMBOLS_V2_MQH__