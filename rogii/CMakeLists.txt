cmake_minimum_required(VERSION 3.25)

project(
    sqlite
    LANGUAGES
        C
)

add_library(
    sqlite3
    STATIC
        amalgamation/sqlite3.c
)

# https://sqlite.org/compile.html#recommended_compile_time_options, except:
# SQLITE_THREADSAFE stays 1, consumers write from a background thread;
# SQLITE_DEFAULT_WAL_SYNCHRONOUS stays FULL, consumers choose the durability;
# SQLITE_OMIT_AUTOINIT would crash a consumer that does not call sqlite3_initialize().
target_compile_definitions(
    sqlite3
    PRIVATE
        SQLITE_THREADSAFE=1
        SQLITE_DQS=0
        SQLITE_DEFAULT_MEMSTATUS=0
        SQLITE_LIKE_DOESNT_MATCH_BLOBS
        SQLITE_MAX_EXPR_DEPTH=0
        SQLITE_OMIT_DECLTYPE
        SQLITE_OMIT_DEPRECATED
        SQLITE_OMIT_LOAD_EXTENSION
        SQLITE_OMIT_PROGRESS_CALLBACK
        SQLITE_OMIT_SHARED_CACHE
        SQLITE_STRICT_SUBTYPE=1
)

# Hidden symbols keep this copy apart from the SQLite of Python and PROJ in the same process.
set_target_properties(
    sqlite3
    PROPERTIES
        C_VISIBILITY_PRESET
            hidden
        POSITION_INDEPENDENT_CODE
            ON
        MSVC_DEBUG_INFORMATION_FORMAT
            Embedded
        DEBUG_POSTFIX
            d
)

install(
    TARGETS
        sqlite3
    ARCHIVE
        DESTINATION
            lib
)

install(
    FILES
        amalgamation/sqlite3.h
    DESTINATION
        include
)
