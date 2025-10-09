#ifndef __ENUM_SYMBOL_CATEGORY_MQH__
#define __ENUM_SYMBOL_CATEGORY_MQH__

//+------------------------------------------------------------------+
//| Includes                                                         |
//+------------------------------------------------------------------+
#include <Object.mqh>

//+------------------------------------------------------------------+
//| Enhanced Symbol Categories                                       |
//+------------------------------------------------------------------+
enum ENUM_SYMBOL_CATEGORY {
    SYMBOL_CATEGORY_FOREX = 0,        // Currency pairs (EURUSD, GBPJPY, etc.)
    SYMBOL_CATEGORY_INDICES = 1,      // Market indices (SPX500, NASDAQ, etc.)
    SYMBOL_CATEGORY_COMMODITIES = 2,  // Commodities (XAUUSD, XTIUSD, etc.)
    SYMBOL_CATEGORY_CRYPTO = 3,       // Cryptocurrencies (BTCUSD, ETHUSD, etc.)
    SYMBOL_CATEGORY_STOCKS = 4,       // Individual stocks (AAPL, GOOGL, etc.)
    SYMBOL_CATEGORY_ETF = 5,          // Exchange-Traded Funds
    SYMBOL_CATEGORY_FUTURES = 6,      // Futures contracts
    SYMBOL_CATEGORY_OPTIONS = 7,      // Options contracts
    SYMBOL_CATEGORY_BONDS = 8,        // Bonds and fixed income
    SYMBOL_CATEGORY_UNKNOWN = 9       // Unclassified or unknown symbols
};

//+------------------------------------------------------------------+
//| Get Symbol Category Name                                         |
//+------------------------------------------------------------------+
string GetSymbolCategoryName(ENUM_SYMBOL_CATEGORY category) {
    switch(category) {
        case SYMBOL_CATEGORY_FOREX: return "FOREX";
        case SYMBOL_CATEGORY_INDICES: return "INDICES";
        case SYMBOL_CATEGORY_COMMODITIES: return "COMMODITIES";
        case SYMBOL_CATEGORY_CRYPTO: return "CRYPTO";
        case SYMBOL_CATEGORY_STOCKS: return "STOCKS";
        case SYMBOL_CATEGORY_ETF: return "ETF";
        case SYMBOL_CATEGORY_FUTURES: return "FUTURES";
        case SYMBOL_CATEGORY_OPTIONS: return "OPTIONS";
        case SYMBOL_CATEGORY_BONDS: return "BONDS";
        default: return "UNKNOWN";
    }
}

//+------------------------------------------------------------------+
//| Get Symbol Category Description                                  |
//+------------------------------------------------------------------+
string GetSymbolCategoryDescription(ENUM_SYMBOL_CATEGORY category) {
    switch(category) {
        case SYMBOL_CATEGORY_FOREX: return "Currency pairs and forex instruments";
        case SYMBOL_CATEGORY_INDICES: return "Stock market indices and benchmarks";
        case SYMBOL_CATEGORY_COMMODITIES: return "Physical commodities and futures";
        case SYMBOL_CATEGORY_CRYPTO: return "Cryptocurrencies and digital assets";
        case SYMBOL_CATEGORY_STOCKS: return "Individual company stocks";
        case SYMBOL_CATEGORY_ETF: return "Exchange-Traded Funds";
        case SYMBOL_CATEGORY_FUTURES: return "Futures contracts";
        case SYMBOL_CATEGORY_OPTIONS: return "Options contracts";
        case SYMBOL_CATEGORY_BONDS: return "Bonds and fixed income securities";
        default: return "Unknown or unclassified symbols";
    }
}

#endif // __ENUM_SYMBOL_CATEGORY_MQH__