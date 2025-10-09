#ifndef __ENUM_SYMBOL_STATUS_V2_MQH__
#define __ENUM_SYMBOL_STATUS_V2_MQH__

//+------------------------------------------------------------------+
//| Symbol Status Enumeration V2.0                                  |
//+------------------------------------------------------------------+
enum ENUM_SYMBOL_STATUS
{
    SYMBOL_STATUS_ACTIVE = 0,     // Symbol is active and tradable
    SYMBOL_STATUS_SUSPENDED = 1,  // Symbol is temporarily suspended
    SYMBOL_STATUS_CLOSED = 2,     // Symbol is permanently closed
    SYMBOL_STATUS_EXPIRED = 3     // Symbol has expired (futures, options)
};

//+------------------------------------------------------------------+
//| Get Symbol Status Name                                           |
//+------------------------------------------------------------------+
string GetSymbolStatusName(ENUM_SYMBOL_STATUS status)
{
    switch(status)
    {
        case SYMBOL_STATUS_ACTIVE: return "ACTIVE";
        case SYMBOL_STATUS_SUSPENDED: return "SUSPENDED";
        case SYMBOL_STATUS_CLOSED: return "CLOSED";
        case SYMBOL_STATUS_EXPIRED: return "EXPIRED";
        default: return "UNKNOWN";
    }
}

//+------------------------------------------------------------------+
//| Get Symbol Status Description                                    |
//+------------------------------------------------------------------+
string GetSymbolStatusDescription(ENUM_SYMBOL_STATUS status)
{
    switch(status)
    {
        case SYMBOL_STATUS_ACTIVE: return "Symbol is active and available for trading";
        case SYMBOL_STATUS_SUSPENDED: return "Symbol is temporarily suspended by broker or exchange";
        case SYMBOL_STATUS_CLOSED: return "Symbol is permanently closed or delisted";
        case SYMBOL_STATUS_EXPIRED: return "Symbol has expired (typically futures or options contracts)";
        default: return "Unknown symbol status";
    }
}

#endif // __ENUM_SYMBOL_STATUS_V2_MQH__