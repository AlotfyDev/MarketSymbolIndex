//+------------------------------------------------------------------+
//| سكريبت الاختبار                                   |
//+------------------------------------------------------------------+
void OnStart() {
    CEnhancedSymbolIndex symbolIndex;
    
    // بناء الفهرس
    if(symbolIndex.BuildIndex(true)) {
        // طباعة الإحصائيات
        symbolIndex.PrintDetailedStatistics();
        
        // التصدير إلى JSON
        string jsonData = symbolIndex.ExportToJSON(true);
        Print("=== تصدير JSON ===");
        Print(jsonData);
        
        // حفظ إلى ملف
        int handle = FileOpen("EnhancedSymbolIndex.json", FILE_WRITE|FILE_TXT|FILE_ANSI);
        if(handle != INVALID_HANDLE) {
            FileWrite(handle, jsonData);
            FileClose(handle);
            Print("تم حفظ الفهرس في EnhancedSymbolIndex.json");
        }
        
        // التصدير إلى C Structure
        string cStruct = symbolIndex.ExportToCStruct();
        handle = FileOpen("symbol_index.h", FILE_WRITE|FILE_TXT|FILE_ANSI);
        if(handle != INVALID_HANDLE) {
            FileWrite(handle, cStruct);
            FileClose(handle);
            Print("تم حفظ الهيكل في symbol_index.h");
        }
        
        // اختبار البحث
        EnhancedMarketSymbol* eurusd = symbolIndex.FindByName("EURUSD");
        if(eurusd != NULL) {
            PrintFormat("تم العثور على EURUSD: الرقم التسلسلي %d, التصنيف %d", 
                       eurusd.serialNumber, eurusd.category);
        }
        
        // البحث بالتصنيف
        CArrayObj* forexPairs = symbolIndex.FindByCategory(SYMBOL_CATEGORY_FOREX);
        if(forexPairs != NULL) {
            PrintFormat("عدد أزواج الفوركس: %d", forexPairs.Total());
        }
    } else {
        Print("فشل في بناء الفهرس!");
    }
}