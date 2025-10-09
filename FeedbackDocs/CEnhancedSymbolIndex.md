//+------------------------------------------------------------------+
//| فئة مدير الفهرس المعزز                          |
//+------------------------------------------------------------------+
class CEnhancedSymbolIndex {
private:
    CArrayObj m_symbolsArray;              // مصفوفة جميع الرموز
    CHashMap<string, int> m_nameToIndex;   // خريطة الاسم إلى الفهرس
    CHashMap<string, int> m_normalizedToIndex; // خريطة الاسم المقنن إلى الفهرس
    CHashMap<int, CArrayObj*> m_categoryMap; // خريطة التصنيفات
    int m_serialCounter;                   // عداد تسلسلي
    bool m_isInitialized;                  // حالة التهيئة
    
public:
    //+------------------------------------------------------------------+
    //| المُنشئ                                           |
    //+------------------------------------------------------------------+
    CEnhancedSymbolIndex() : m_serialCounter(1000), m_isInitialized(false) {
        InitializeCategoryMap();
    }
    
    //+------------------------------------------------------------------+
    //| المُدمّر                                          |
    //+------------------------------------------------------------------+
    ~CEnhancedSymbolIndex() {
        Clear();
    }
    
    //+------------------------------------------------------------------+
    //| تهيئة خريطة التصنيفات                           |
    //+------------------------------------------------------------------+
    void InitializeCategoryMap() {
        for(int i = SYMBOL_CATEGORY_FOREX; i <= SYMBOL_CATEGORY_UNKNOWN; i++) {
            m_categoryMap.Add(i, new CArrayObj());
        }
    }
    
    //+------------------------------------------------------------------+
    //| بناء الفهرس                                    |
    //+------------------------------------------------------------------+
    bool BuildIndex(bool includeAllSymbols = true) {
        Print("بدء بناء الفهرس المعزز...");
        
        Clear();
        int totalSymbols = SymbolsTotal(includeAllSymbols);
        int loadedCount = 0;
        
        for(int i = 0; i < totalSymbols; i++) {
            string symbolName = SymbolName(i, includeAllSymbols);
            
            if(AddSymbol(symbolName)) {
                loadedCount++;
            }
        }
        
        m_isInitialized = true;
        PrintFormat("تم تحميل %d من %d رمز بنجاح", loadedCount, totalSymbols);
        return loadedCount > 0;
    }
    
    //+------------------------------------------------------------------+
    //| إضافة رمز جديد                                  |
    //+------------------------------------------------------------------+
    bool AddSymbol(const string symbolName) {
        // التحقق من التكرار
        if(m_nameToIndex.ContainsKey(symbolName)) {
            return false;
        }
        
        // إنشاء هيكل البيانات
        EnhancedMarketSymbol* symbol = new EnhancedMarketSymbol();
        symbol.serialNumber = ++m_serialCounter;
        symbol.name = symbolName;
        symbol.normalizedName = NormalizeSymbolName(symbolName);
        symbol.description = SymbolInfoString(symbolName, SYMBOL_DESCRIPTION);
        
        // تعبئة بيانات الرمز
        if(!PopulateSymbolData(symbolName, symbol)) {
            delete symbol;
            return false;
        }
        
        // إضافة إلى الهياكل
        m_symbolsArray.Add(symbol);
        m_nameToIndex.Add(symbolName, symbol.serialNumber);
        m_normalizedToIndex.Add(symbol.normalizedName, symbol.serialNumber);
        
        // إضافة إلى خريطة التصنيف
        CArrayObj* categoryArray = m_categoryMap.Get(symbol.category);
        if(categoryArray != NULL) {
            categoryArray.Add(symbol);
        }
        
        return true;
    }
    
    //+------------------------------------------------------------------+
    //| تعبئة بيانات الرمز                              |
    //+------------------------------------------------------------------+
    bool PopulateSymbolData(const string symbolName, EnhancedMarketSymbol& symbol) {
        // التحقق من صحة الرمز
        if(!SymbolInfoInteger(symbolName, SYMBOL_SELECT)) {
            symbol.status = SYMBOL_STATUS_SUSPENDED;
            symbol.isTradable = false;
        }
        
        // كشف التصنيف
        symbol.category = DetectSymbolCategory(symbolName);
        
        // بيانات التداول
        symbol.point = SymbolInfoDouble(symbolName, SYMBOL_POINT);
        symbol.tickSize = SymbolInfoDouble(symbolName, SYMBOL_TRADE_TICK_SIZE);
        symbol.tickValue = SymbolInfoDouble(symbolName, SYMBOL_TRADE_TICK_VALUE);
        symbol.digits = (int)SymbolInfoInteger(symbolName, SYMBOL_DIGITS);
        symbol.contractSize = SymbolInfoDouble(symbolName, SYMBOL_TRADE_CONTRACT_SIZE);
        symbol.minLot = SymbolInfoDouble(symbolName, SYMBOL_VOLUME_MIN);
        symbol.maxLot = SymbolInfoDouble(symbolName, SYMBOL_VOLUME_MAX);
        symbol.lotStep = SymbolInfoDouble(symbolName, SYMBOL_VOLUME_STEP);
        symbol.marginRate = SymbolInfoDouble(symbolName, SYMBOL_MARGIN_INITIAL);
        
        // كشف العملات
        DetectCurrencies(symbolName, symbol);
        
        symbol.updatedTime = TimeCurrent();
        
        return true;
    }
    
    //+------------------------------------------------------------------+
    //| كشف تصنيف الرمز                                |
    //+------------------------------------------------------------------+
    ENUM_SYMBOL_CATEGORY DetectSymbolCategory(const string symbolName) {
        string nameUpper = symbolName;
        StringToUpper(nameUpper);
        string description = SymbolInfoString(symbolName, SYMBOL_DESCRIPTION);
        StringToUpper(description);
        
        // كشف أزواج الفوركس
        string majorPairs[] = {"EURUSD", "GBPUSD", "USDJPY", "USDCHF", "USDCAD", "AUDUSD", "NZDUSD"};
        for(int i = 0; i < ArraySize(majorPairs); i++) {
            if(nameUpper == majorPairs[i]) return SYMBOL_CATEGORY_FOREX;
        }
        
        if(StringFind(nameUpper, "USD") >= 0 && StringLen(nameUpper) == 6) {
            return SYMBOL_CATEGORY_FOREX;
        }
        
        // كشف العملات الرقمية
        if(StringFind(nameUpper, "BTC") >= 0 || StringFind(nameUpper, "ETH") >= 0 ||
           StringFind(nameUpper, "XRP") >= 0 || StringFind(nameUpper, "LTC") >= 0) {
            return SYMBOL_CATEGORY_CRYPTO;
        }
        
        // كشف المؤشرات
        if(StringFind(description, "INDEX") >= 0 || StringFind(nameUpper, "INDEX") >= 0 ||
           StringFind(nameUpper, ".IO") >= 0) {
            return SYMBOL_CATEGORY_INDICES;
        }
        
        // كشف السلع
        if(StringFind(nameUpper, "XAU") >= 0 || StringFind(nameUpper, "XAG") >= 0 ||
           StringFind(nameUpper, "OIL") >= 0 || StringFind(nameUpper, "GOLD") >= 0 ||
           StringFind(nameUpper, "SILVER") >= 0) {
            return SYMBOL_CATEGORY_COMMODITIES;
        }
        
        return SYMBOL_CATEGORY_UNKNOWN;
    }
    
    //+------------------------------------------------------------------+
    //| كشف العملات                                    |
    //+------------------------------------------------------------------+
    void DetectCurrencies(const string symbolName, EnhancedMarketSymbol& symbol) {
        string nameUpper = symbolName;
        StringToUpper(nameUpper);
        
        // قائمة العملات الرئيسية
        string currencies[] = {"USD", "EUR", "GBP", "JPY", "CHF", "CAD", "AUD", "NZD",
                              "CNY", "HKD", "SGD", "NOK", "SEK", "DKK", "TRY", "ZAR",
                              "MXN", "RUB", "INR", "BRL"};
        
        for(int i = 0; i < ArraySize(currencies); i++) {
            int pos = StringFind(nameUpper, currencies[i]);
            if(pos >= 0) {
                if(symbol.baseCurrency == "") {
                    symbol.baseCurrency = currencies[i];
                } else {
                    symbol.quoteCurrency = currencies[i];
                    break;
                }
            }
        }
        
        // إذا لم يتم كشف العملات، استخدام الاسم كما هو
        if(symbol.baseCurrency == "") symbol.baseCurrency = nameUpper;
        if(symbol.quoteCurrency == "") symbol.quoteCurrency = "UNKNOWN";
    }
    
    //+------------------------------------------------------------------+
    //| تقنين اسم الرمز                                 |
    //+------------------------------------------------------------------+
    string NormalizeSymbolName(const string symbolName) {
        string result = symbolName;
        
        // إزالة الأحرف غير المرغوبة
        StringReplace(result, ".", "");
        StringReplace(result, "-", "_");
        StringReplace(result, " ", "_");
        StringReplace(result, "/", "_");
        StringReplace(result, ":", "_");
        
        // تحويل إلى أحرف كبيرة
        StringToUpper(result);
        
        // إضافة بادئة إذا بدأ الرمز برقم
        if(StringLen(result) > 0 && (result[0] >= '0' && result[0] <= '9')) {
            result = "SYMBOL_" + result;
        }
        
        return "SYM_" + result;
    }