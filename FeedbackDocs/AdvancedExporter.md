    //+------------------------------------------------------------------+
    //| تصدير إلى JSON مع سكيما متقدمة                 |
    //+------------------------------------------------------------------+
    string ExportToJSON(bool includeDetails = true) {
        CJsonSerializer serializer;
        CJsonObject jsonRoot;
        
        // البيانات الأساسية
        jsonRoot.AddString("version", "2.0.0");
        jsonRoot.AddString("generated_date", TimeToString(TimeCurrent(), TIME_DATE|TIME_SECONDS));
        jsonRoot.AddInteger("total_symbols", m_symbolsArray.Total());
        jsonRoot.AddString("platform", "MT5");
        
        // مصفوفة الرموز
        CJsonArray jsonSymbols;
        for(int i = 0; i < m_symbolsArray.Total(); i++) {
            EnhancedMarketSymbol* symbol = m_symbolsArray.At(i);
            CJsonObject jsonSymbol;
            
            jsonSymbol.AddInteger("serial_number", symbol.serialNumber);
            jsonSymbol.AddString("name", symbol.name);
            jsonSymbol.AddString("normalized_name", symbol.normalizedName);
            jsonSymbol.AddString("description", symbol.description);
            jsonSymbol.AddInteger("category", symbol.category);
            jsonSymbol.AddInteger("status", symbol.status);
            jsonSymbol.AddString("base_currency", symbol.baseCurrency);
            jsonSymbol.AddString("quote_currency", symbol.quoteCurrency);
            jsonSymbol.AddString("asset_class", symbol.assetClass);
            jsonSymbol.AddBool("is_tradable", symbol.isTradable);
            jsonSymbol.AddBool("is_visible", symbol.isVisible);
            
            if(includeDetails) {
                CJsonObject jsonDetails;
                jsonDetails.AddDouble("point", symbol.point);
                jsonDetails.AddDouble("tick_size", symbol.tickSize);
                jsonDetails.AddDouble("tick_value", symbol.tickValue);
                jsonDetails.AddInteger("digits", symbol.digits);
                jsonDetails.AddDouble("contract_size", symbol.contractSize);
                jsonDetails.AddDouble("min_lot", symbol.minLot);
                jsonDetails.AddDouble("max_lot", symbol.maxLot);
                jsonDetails.AddDouble("lot_step", symbol.lotStep);
                jsonDetails.AddDouble("margin_rate", symbol.marginRate);
                jsonDetails.AddString("created_time", TimeToString(symbol.createdTime));
                jsonDetails.AddString("updated_time", TimeToString(symbol.updatedTime));
                
                jsonSymbol.AddObject("trading_details", jsonDetails);
            }
            
            jsonSymbols.Add(jsonSymbol);
        }
        
        jsonRoot.AddArray("symbols", jsonSymbols);
        
        // الإحصائيات
        CJsonObject jsonStats;
        jsonStats.AddInteger("forex_pairs", GetCategoryCount(SYMBOL_CATEGORY_FOREX));
        jsonStats.AddInteger("indices", GetCategoryCount(SYMBOL_CATEGORY_INDICES));
        jsonStats.AddInteger("commodities", GetCategoryCount(SYMBOL_CATEGORY_COMMODITIES));
        jsonStats.AddInteger("crypto", GetCategoryCount(SYMBOL_CATEGORY_CRYPTO));
        jsonStats.AddInteger("stocks", GetCategoryCount(SYMBOL_CATEGORY_STOCKS));
        jsonStats.AddInteger("etfs", GetCategoryCount(SYMBOL_CATEGORY_ETF));
        jsonStats.AddInteger("futures", GetCategoryCount(SYMBOL_CATEGORY_FUTURES));
        jsonStats.AddInteger("unknown", GetCategoryCount(SYMBOL_CATEGORY_UNKNOWN));
        
        jsonRoot.AddObject("statistics", jsonStats);
        
        return serializer.Serialize(jsonRoot);
    }
    
    //+------------------------------------------------------------------+
    //| تصدير إلى C Structure مع تعليقات                 |
    //+------------------------------------------------------------------+
    string ExportToCStruct() {
        string header = "// ==============================================\n";
        header += "// Financial Symbols Index - Auto Generated\n";
        header += "// Version: 2.0.0\n";
        header += "// Generated: " + TimeToString(TimeCurrent()) + "\n";
        header += "// Total Symbols: " + IntegerToString(m_symbolsArray.Total()) + "\n";
        header += "// ==============================================\n\n";
        
        header += "#ifndef SYMBOL_INDEX_H\n#define SYMBOL_INDEX_H\n\n";
        header += "#include <stdint.h>\n#include <time.h>\n\n";
        
        // الإنومات
        header += "// Symbol Categories\n";
        header += "typedef enum {\n";
        header += "    SYMBOL_CATEGORY_FOREX = 0,\n";
        header += "    SYMBOL_CATEGORY_INDICES = 1,\n";
        header += "    SYMBOL_CATEGORY_COMMODITIES = 2,\n";
        header += "    SYMBOL_CATEGORY_CRYPTO = 3,\n";
        header += "    SYMBOL_CATEGORY_STOCKS = 4,\n";
        header += "    SYMBOL_CATEGORY_ETF = 5,\n";
        header += "    SYMBOL_CATEGORY_FUTURES = 6,\n";
        header += "    SYMBOL_CATEGORY_UNKNOWN = 7\n";
        header += "} SymbolCategory;\n\n";
        
        header += "// Symbol Status\n";
        header += "typedef enum {\n";
        header += "    SYMBOL_STATUS_ACTIVE = 0,\n";
        header += "    SYMBOL_STATUS_SUSPENDED = 1,\n";
        header += "    SYMBOL_STATUS_CLOSED = 2,\n";
        header += "    SYMBOL_STATUS_EXPIRED = 3\n";
        header += "} SymbolStatus;\n\n";
        
        // الهيكل الرئيسي
        header += "// Symbol Structure\n";
        header += "typedef struct {\n";
        header += "    int32_t serial_number;\n";
        header += "    char name[32];\n";
        header += "    char normalized_name[32];\n";
        header += "    char description[128];\n";
        header += "    SymbolCategory category;\n";
        header += "    SymbolStatus status;\n";
        header += "    char base_currency[8];\n";
        header += "    char quote_currency[8];\n";
        header += "    char asset_class[16];\n";
        header += "    double point;\n";
        header += "    double tick_size;\n";
        header += "    double tick_value;\n";
        header += "    int32_t digits;\n";
        header += "    double contract_size;\n";
        header += "    double min_lot;\n";
        header += "    double max_lot;\n";
        header += "    double lot_step;\n";
        header += "    double margin_rate;\n";
        header += "    time_t created_time;\n";
        header += "    time_t updated_time;\n";
        header += "    bool is_tradable;\n";
        header += "    bool is_visible;\n";
        header += "} EnhancedMarketSymbol;\n\n";
        
        // بيانات الرموز
        header += "// Symbols Database\n";
        header += "EnhancedMarketSymbol g_symbols[] = {\n";
        
        for(int i = 0; i < m_symbolsArray.Total(); i++) {
            EnhancedMarketSymbol* symbol = m_symbolsArray.At(i);
            
            string symbolStruct = "    {\n";
            symbolStruct += "        " + IntegerToString(symbol.serialNumber) + ", // serial_number\n";
            symbolStruct += "        \"" + symbol.name + "\", // name\n";
            symbolStruct += "        \"" + symbol.normalizedName + "\", // normalized_name\n";
            symbolStruct += "        \"" + symbol.description + "\", // description\n";
            symbolStruct += "        " + IntegerToString(symbol.category) + ", // category\n";
            symbolStruct += "        " + IntegerToString(symbol.status) + ", // status\n";
            symbolStruct += "        \"" + symbol.baseCurrency + "\", // base_currency\n";
            symbolStruct += "        \"" + symbol.quoteCurrency + "\", // quote_currency\n";
            symbolStruct += "        \"" + symbol.assetClass + "\", // asset_class\n";
            symbolStruct += "        " + DoubleToString(symbol.point, 10) + ", // point\n";
            symbolStruct += "        " + DoubleToString(symbol.tickSize, 10) + ", // tick_size\n";
            symbolStruct += "        " + DoubleToString(symbol.tickValue, 10) + ", // tick_value\n";
            symbolStruct += "        " + IntegerToString(symbol.digits) + ", // digits\n";
            symbolStruct += "        " + DoubleToString(symbol.contractSize, 2) + ", // contract_size\n";
            symbolStruct += "        " + DoubleToString(symbol.minLot, 2) + ", // min_lot\n";
            symbolStruct += "        " + DoubleToString(symbol.maxLot, 2) + ", // max_lot\n";
            symbolStruct += "        " + DoubleToString(symbol.lotStep, 2) + ", // lot_step\n";
            symbolStruct += "        " + DoubleToString(symbol.marginRate, 2) + ", // margin_rate\n";
            symbolStruct += "        " + IntegerToString(symbol.createdTime) + ", // created_time\n";
            symbolStruct += "        " + IntegerToString(symbol.updatedTime) + ", // updated_time\n";
            symbolStruct += "        " + (symbol.isTradable ? "true" : "false") + ", // is_tradable\n";
            symbolStruct += "        " + (symbol.isVisible ? "true" : "false") + "  // is_visible\n";
            symbolStruct += "    }";
            
            if(i < m_symbolsArray.Total() - 1) {
                symbolStruct += ",\n";
            } else {
                symbolStruct += "\n";
            }
            
            header += symbolStruct;
        }
        
        header += "};\n\n";
        header += "const int TOTAL_SYMBOLS = " + IntegerToString(m_symbolsArray.Total()) + ";\n\n";
        header += "#endif // SYMBOL_INDEX_H\n";
        
        return header;
    }