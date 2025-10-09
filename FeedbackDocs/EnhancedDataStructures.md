//+------------------------------------------------------------------+
//| MarketSymbolIndex.mqh - Enhanced Version                        |
//+------------------------------------------------------------------+
#include <Arrays\ArrayObj.mqh>
#include <Arrays\HashMap.mqh>

//+------------------------------------------------------------------+
//| أنواع الأصول المعززة                               |
//+------------------------------------------------------------------+
enum ENUM_SYMBOL_CATEGORY {
    SYMBOL_CATEGORY_FOREX,       // أزواج العملات
    SYMBOL_CATEGORY_INDICES,     // المؤشرات
    SYMBOL_CATEGORY_COMMODITIES, // السلع
    SYMBOL_CATEGORY_CRYPTO,      // العملات الرقمية
    SYMBOL_CATEGORY_STOCKS,      // الأسهم
    SYMBOL_CATEGORY_ETF,         // الصناديق
    SYMBOL_CATEGORY_FUTURES,     // العقود المستقبلية
    SYMBOL_CATEGORY_UNKNOWN      // غير معروف
};

enum ENUM_SYMBOL_STATUS {
    SYMBOL_STATUS_ACTIVE,        // نشط
    SYMBOL_STATUS_SUSPENDED,     // موقوف
    SYMBOL_STATUS_CLOSED,        // مغلق
    SYMBOL_STATUS_EXPIRED        // منتهي
};

//+------------------------------------------------------------------+
//| هيكل البيانات المعزز للأصل                    |
//+------------------------------------------------------------------+
struct EnhancedMarketSymbol {
    int serialNumber;           // الرقم التسلسلي الفريد
    string name;                // اسم الأصل
    string normalizedName;      // الاسم المقنن
    string description;         // الوصف
    ENUM_SYMBOL_CATEGORY category; // التصنيف
    ENUM_SYMBOL_STATUS status;  // الحالة
    string baseCurrency;        // العملة الأساس
    string quoteCurrency;       // عملة التسعير
    string assetClass;          // فئة الأصل
    double point;               // قيمة النقطة
    double tickSize;            // حجم الحركة
    double tickValue;           // قيمة الحركة
    int digits;                 // المنازل العشرية
    double contractSize;        // حجم العقد
    double minLot;              // الحد الأدنى للعقد
    double maxLot;              // الحد الأقصى للعقد
    double lotStep;             // خطوة حجم العقد
    double marginRate;          // نسبة الهامش
    datetime createdTime;       // وقت الإنشاء
    datetime updatedTime;       // وقت التحديث
    bool isTradable;            // قابلة للتداول
    bool isVisible;             // مرئي في القائمة
    
    //+------------------------------------------------------------------+
    //| المُنشئ                                           |
    //+------------------------------------------------------------------+
    EnhancedMarketSymbol() {
        serialNumber = 0;
        category = SYMBOL_CATEGORY_UNKNOWN;
        status = SYMBOL_STATUS_ACTIVE;
        point = 0.0;
        tickSize = 0.0;
        tickValue = 0.0;
        digits = 2;
        contractSize = 1.0;
        minLot = 0.01;
        maxLot = 100.0;
        lotStep = 0.01;
        marginRate = 1.0;
        createdTime = TimeCurrent();
        updatedTime = TimeCurrent();
        isTradable = true;
        isVisible = true;
    }
};

//+------------------------------------------------------------------+
//| إينام الأصول الديناميكي                          |
//+------------------------------------------------------------------+
enum ENUM_DYNAMIC_SYMBOLS {
    SYMBOL_UNKNOWN = 0
    // سيتم إضافة الرموز ديناميكياً
};