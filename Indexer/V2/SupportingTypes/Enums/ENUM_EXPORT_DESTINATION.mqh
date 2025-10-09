#ifndef __ENUM_EXPORT_DESTINATION_V2_MQH__
#define __ENUM_EXPORT_DESTINATION_V2_MQH__

//+------------------------------------------------------------------+
//| Export Destination Enumeration V2.0                             |
//+------------------------------------------------------------------+
enum ENUM_EXPORT_DESTINATION
{
    EXPORT_DESTINATION_FILE = 0,      // Export to file
    EXPORT_DESTINATION_DATABASE = 1,  // Export to database
    EXPORT_DESTINATION_WEBSOCKET = 2, // Export via WebSocket
    EXPORT_DESTINATION_MEMORY = 3     // Export to memory/string
};

//+------------------------------------------------------------------+
//| Get Export Destination Name                                      |
//+------------------------------------------------------------------+
string GetExportDestinationName(ENUM_EXPORT_DESTINATION destination)
{
    switch(destination)
    {
        case EXPORT_DESTINATION_FILE: return "FILE";
        case EXPORT_DESTINATION_DATABASE: return "DATABASE";
        case EXPORT_DESTINATION_WEBSOCKET: return "WEBSOCKET";
        case EXPORT_DESTINATION_MEMORY: return "MEMORY";
        default: return "UNKNOWN";
    }
}

//+------------------------------------------------------------------+
//| Get Export Destination Description                              |
//+------------------------------------------------------------------+
string GetExportDestinationDescription(ENUM_EXPORT_DESTINATION destination)
{
    switch(destination)
    {
        case EXPORT_DESTINATION_FILE: return "Export data to file system";
        case EXPORT_DESTINATION_DATABASE: return "Export data to database";
        case EXPORT_DESTINATION_WEBSOCKET: return "Export data via WebSocket connection";
        case EXPORT_DESTINATION_MEMORY: return "Export data to memory/string";
        default: return "Unknown export destination";
    }
}

#endif // __ENUM_EXPORT_DESTINATION_V2_MQH__