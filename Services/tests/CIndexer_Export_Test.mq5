//+------------------------------------------------------------------+
//| CIndexer V2 Export Functionality Test                            |
//| Simple focused test to verify export operations                  |
//+------------------------------------------------------------------+
#property service
#property copyright "Export Test"
#property version   "1.0"

// Include the main indexer
#include "../Libraries/AssetsSymbolsIndex/Indexer/V2/CIndexer.mqh"

// Global indexer instance
CIndexer g_indexer;

//+------------------------------------------------------------------+
//| Service start function                                           |
//+------------------------------------------------------------------+
void OnStart()
{
    Print("=== CIndexer V2 Export Functionality Test ===");

    // Step 1: Initialize indexer
    Print("🔧 Initializing indexer...");
    bool initSuccess = g_indexer.BuildIndex(true);

    if(!initSuccess)
    {
        Print("❌ Failed to initialize indexer");
        return;
    }

    int totalAssets = g_indexer.GetTotalAssetCount();
    Print("✅ Indexer initialized with ", totalAssets, " assets");

    if(totalAssets == 0)
    {
        Print("❌ No assets found - cannot test export");
        return;
    }

    // Step 2: Test JSON Export
    Print("\\n📤 Testing JSON Export...");
    string jsonData = g_indexer.ExportToJSON(true);

    if(StringLen(jsonData) > 100)
    {
        Print("✅ JSON export successful (", StringLen(jsonData), " characters)");

        // Try to save JSON file
        bool jsonSaved = SaveToFile("CIndexer_JSON_Export_Test.json", jsonData);
        if(jsonSaved)
        {
            Print("✅ JSON file saved successfully: CIndexer_JSON_Export_Test.json");
        }
        else
        {
            Print("❌ Failed to save JSON file");
        }
    }
    else
    {
        Print("❌ JSON export failed or empty");
    }

    // Step 3: Test C Struct Export
    Print("\\n💻 Testing C Struct Export...");
    string cStructData = g_indexer.ExportToCStruct();

    if(StringLen(cStructData) > 0)
    {
        Print("✅ C Struct export successful (", StringLen(cStructData), " characters)");

        // Try to save C struct file
        bool cStructSaved = SaveToFile("CIndexer_CStruct_Export_Test.h", cStructData);
        if(cStructSaved)
        {
            Print("✅ C Struct file saved successfully: CIndexer_CStruct_Export_Test.h");
        }
        else
        {
            Print("❌ Failed to save C Struct file");
        }
    }
    else
    {
        Print("❌ C Struct export failed or empty");
    }

    // Step 4: Summary
    Print("\\n=== Export Test Summary ===");
    Print("Total assets processed: ", totalAssets);
    Print("JSON export size: ", StringLen(jsonData), " characters");
    Print("C Struct export size: ", StringLen(cStructData), " characters");
    Print("Export test completed");
}

// File saving function with enhanced error reporting
bool SaveToFile(string filename, string content)
{
    Print("📁 Attempting to save file: ", filename);

    // Method 1: Try with FILE_COMMON flag first
    int handle = FileOpen(filename, FILE_WRITE|FILE_TXT|FILE_COMMON, '\\n');
    if(handle == INVALID_HANDLE)
    {
        Print("❌ FILE_COMMON method failed (Error: ", IntegerToString(GetLastError()), ")");

        // Method 2: Try without FILE_COMMON
        handle = FileOpen(filename, FILE_WRITE|FILE_TXT, '\\n');
        if(handle == INVALID_HANDLE)
        {
            Print("❌ Standard method failed (Error: ", IntegerToString(GetLastError()), ")");

            // Method 3: Try with full path in Files directory
            string fullPath = "MQL5/Files/" + filename;
            handle = FileOpen(fullPath, FILE_WRITE|FILE_TXT, '\\n');
            if(handle == INVALID_HANDLE)
            {
                Print("❌ Full path method failed (Error: ", IntegerToString(GetLastError()), ")");

                // Method 4: Try ANSI encoding as last resort
                handle = FileOpen(filename, FILE_WRITE|FILE_TXT|FILE_ANSI, '\\n');
                if(handle == INVALID_HANDLE)
                {
                    Print("❌ All methods failed. Final error: ", IntegerToString(GetLastError()));
                    return false;
                }
                else
                {
                    Print("✅ Using ANSI method as last resort");
                }
            }
            else
            {
                Print("✅ Using MQL5/Files path: ", fullPath);
            }
        }
        else
        {
            Print("✅ Using standard method");
        }
    }
    else
    {
        Print("✅ Using FILE_COMMON method");
    }

    // Write content
    int written = FileWriteString(handle, content);
    if(written <= 0)
    {
        Print("❌ Failed to write content (Error: ", IntegerToString(GetLastError()), ")");
        FileClose(handle);
        return false;
    }

    Print("✅ Content written (", written, " bytes)");

    // Ensure all data is written
    FileFlush(handle);

    // Close file
    FileClose(handle);
    Print("✅ File closed successfully");
    Print("📋 File saved: ", filename, " (", StringLen(content), " characters)");
    Print("📂 Location: Check MetaEditor Files tab or MQL5/Files directory");

    return true;
}

//+------------------------------------------------------------------+