    //+------------------------------------------------------------------+
    //| البحث بالاسم                                    |
    //+------------------------------------------------------------------+
    EnhancedMarketSymbol* FindByName(const string symbolName) {
        if(m_nameToIndex.ContainsKey(symbolName)) {
            int serial = m_nameToIndex.Get(symbolName);
            return FindBySerial(serial);
        }
        return NULL;
    }
    
    //+------------------------------------------------------------------+
    //| البحث بالاسم المقنن                             |
    //+------------------------------------------------------------------+
    EnhancedMarketSymbol* FindByNormalizedName(const string normalizedName) {
        if(m_normalizedToIndex.ContainsKey(normalizedName)) {
            int serial = m_normalizedToIndex.Get(normalizedName);
            return FindBySerial(serial);
        }
        return NULL;
    }
    
    //+------------------------------------------------------------------+
    //| البحث بالرقم التسلسلي                           |
    //+------------------------------------------------------------------+
    EnhancedMarketSymbol* FindBySerial(const int serialNumber) {
        for(int i = 0; i < m_symbolsArray.Total(); i++) {
            EnhancedMarketSymbol* symbol = m_symbolsArray.At(i);
            if(symbol.serialNumber == serialNumber) {
                return symbol;
            }
        }
        return NULL;
    }
    
    //+------------------------------------------------------------------+
    //| البحث بالتصنيف                                  |
    //+------------------------------------------------------------------+
    CArrayObj* FindByCategory(ENUM_SYMBOL_CATEGORY category) {
        return m_categoryMap.Get(category);
    }
    
    //+------------------------------------------------------------------+
    //| البحث بالعملة                                   |
    //+------------------------------------------------------------------+
    CArrayObj* FindByCurrency(const string currency, bool searchBase = true) {
        CArrayObj* result = new CArrayObj();
        string currencyUpper = currency;
        StringToUpper(currencyUpper);
        
        for(int i = 0; i < m_symbolsArray.Total(); i++) {
            EnhancedMarketSymbol* symbol = m_symbolsArray.At(i);
            
            if(searchBase && symbol.baseCurrency == currencyUpper) {
                result.Add(symbol);
            } else if(!searchBase && symbol.quoteCurrency == currencyUpper) {
                result.Add(symbol);
            }
        }
        
        return result;
    }
    
    //+------------------------------------------------------------------+
    //| الحصول على عدد الرموز في تصنيف معين           |
    //+------------------------------------------------------------------+
    int GetCategoryCount(ENUM_SYMBOL_CATEGORY category) {
        CArrayObj* categoryArray = m_categoryMap.Get(category);
        return (categoryArray != NULL) ? categoryArray.Total() : 0;
    }
    
    //+------------------------------------------------------------------+
    //| طباعة إحصائيات مفصلة                           |
    //+------------------------------------------------------------------+
    void PrintDetailedStatistics() {
        Print("=== إحصائيات الفهرس المعزز ===");
        PrintFormat("إجمالي الرموز: %d", m_symbolsArray.Total());
        PrintFormat("أزواج فوركس: %d", GetCategoryCount(SYMBOL_CATEGORY_FOREX));
        PrintFormat("مؤشرات: %d", GetCategoryCount(SYMBOL_CATEGORY_INDICES));
        PrintFormat("سلع: %d", GetCategoryCount(SYMBOL_CATEGORY_COMMODITIES));
        PrintFormat("عملات رقمية: %d", GetCategoryCount(SYMBOL_CATEGORY_CRYPTO));
        PrintFormat("أسهم: %d", GetCategoryCount(SYMBOL_CATEGORY_STOCKS));
        PrintFormat("صناديق: %d", GetCategoryCount(SYMBOL_CATEGORY_ETF));
        PrintFormat("عقود مستقبلية: %d", GetCategoryCount(SYMBOL_CATEGORY_FUTURES));
        PrintFormat("غير معروف: %d", GetCategoryCount(SYMBOL_CATEGORY_UNKNOWN));
        
        // رموز قابلة للتداول
        int tradableCount = 0;
        for(int i = 0; i < m_symbolsArray.Total(); i++) {
            EnhancedMarketSymbol* symbol = m_symbolsArray.At(i);
            if(symbol.isTradable) tradableCount++;
        }
        PrintFormat("رموز قابلة للتداول: %d", tradableCount);
    }
    
    //+------------------------------------------------------------------+
    //| مسح الذاكرة                                     |
    //+------------------------------------------------------------------+
    void Clear() {
        for(int i = 0; i < m_symbolsArray.Total(); i++) {
            delete m_symbolsArray.At(i);
        }
        m_symbolsArray.Clear();
        m_nameToIndex.Clear();
        m_normalizedToIndex.Clear();
        
        // مسح مصفوفات التصنيفات
        for(int i = SYMBOL_CATEGORY_FOREX; i <= SYMBOL_CATEGORY_UNKNOWN; i++) {
            CArrayObj* categoryArray = m_categoryMap.Get(i);
            if(categoryArray != NULL) {
                categoryArray.Clear();
            }
        }
        
        m_serialCounter = 1000;
        m_isInitialized = false;
    }
};