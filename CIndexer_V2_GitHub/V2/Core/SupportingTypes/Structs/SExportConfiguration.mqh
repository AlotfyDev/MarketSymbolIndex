#ifndef __SEXPORT_CONFIGURATION_V2_MQH__
#define __SEXPORT_CONFIGURATION_V2_MQH__

//+------------------------------------------------------------------+
//| Export Configuration Structure V2.0                             |
//+------------------------------------------------------------------+

// Basic MQL5 includes for standard functions
#include <Object.mqh>
#include "../Enums/ENUM_EXPORT_DESTINATION.mqh"

//+------------------------------------------------------------------+
//| Export Configuration Structure                                   |
//+------------------------------------------------------------------+
struct SExportConfiguration
{
    ENUM_EXPORT_DESTINATION destination;  // Where to export
    string filePath;                      // File path (for file export)
    string databaseConnection;            // DB connection string (for DB export)
    string webSocketUrl;                  // WebSocket URL (for WS export)
    bool includeDetails;                  // Include detailed trading info
    bool prettyPrint;                     // Pretty-print JSON output
    string format;                        // Export format (JSON, XML, CSV, etc.)

    // Constructor
    void SExportConfiguration()
    {
        destination = EXPORT_DESTINATION_FILE;
        filePath = "assets_export.json";
        databaseConnection = "";
        webSocketUrl = "";
        includeDetails = true;
        prettyPrint = true;
        format = "JSON";
    }

    // Set default configuration
    void SetDefaults()
    {
        destination = EXPORT_DESTINATION_FILE;
        filePath = "assets_export.json";
        databaseConnection = "";
        webSocketUrl = "";
        includeDetails = true;
        prettyPrint = true;
        format = "JSON";
    }

    // Validate configuration
    bool IsValid()
    {
        switch(destination)
        {
            case EXPORT_DESTINATION_FILE:
                return (filePath != "");
            case EXPORT_DESTINATION_DATABASE:
                return (databaseConnection != "");
            case EXPORT_DESTINATION_WEBSOCKET:
                return (webSocketUrl != "");
            case EXPORT_DESTINATION_MEMORY:
                return true; // Always valid
            default:
                return false;
        }
    }
};

#endif // __SEXPORT_CONFIGURATION_V2_MQH__