if(TARGET SQLite::SQLite3)
    return()
endif()

add_library(SQLite::SQLite3 STATIC IMPORTED)

set_target_properties(
    SQLite::SQLite3
    PROPERTIES
        INTERFACE_INCLUDE_DIRECTORIES
            "${CMAKE_CURRENT_LIST_DIR}/include"
)

if(CMAKE_CXX_COMPILER_ID STREQUAL "MSVC")
    set_target_properties(
        SQLite::SQLite3
        PROPERTIES
            IMPORTED_LOCATION
                "${CMAKE_CURRENT_LIST_DIR}/lib/sqlite3.lib"
            IMPORTED_LOCATION_DEBUG
                "${CMAKE_CURRENT_LIST_DIR}/lib/sqlite3d.lib"
    )
elseif(CMAKE_CXX_COMPILER_ID STREQUAL "GNU")
    set_target_properties(
        SQLite::SQLite3
        PROPERTIES
            IMPORTED_LOCATION
                "${CMAKE_CURRENT_LIST_DIR}/lib/libsqlite3.a"
            IMPORTED_LOCATION_DEBUG
                "${CMAKE_CURRENT_LIST_DIR}/lib/libsqlite3d.a"
            INTERFACE_LINK_LIBRARIES
                pthread
    )
endif()
