if(
    NOT DEFINED ROOT
    OR NOT DEFINED ARCH
)
    message(
        FATAL_ERROR
        "Assert: ROOT = ${ROOT}; ARCH = ${ARCH}"
    )
endif()

# Enforce 64-bit builds only
if(NOT ARCH STREQUAL "amd64")
    message(
        FATAL_ERROR
        "Only amd64 builds are supported by these scripts. ARCH = ${ARCH}"
    )
endif()

set(
    PROJECT_ROOT_PATH
    "${CMAKE_CURRENT_LIST_DIR}/.."
)

set(
    ROGII_FOLDER_PATH
    "${CMAKE_CURRENT_LIST_DIR}"
)

if(NOT DEFINED GIT_COMMIT)
    set(
        GIT_COMMIT
        000000
    )

    if(DEFINED ENV{GIT_COMMIT})
        set(
            GIT_COMMIT
            $ENV{GIT_COMMIT}
        )
    else()
        find_package(Git)
        if(Git_FOUND)
            execute_process(
                COMMAND
                    ${GIT_EXECUTABLE} rev-parse --short HEAD
                OUTPUT_VARIABLE
                    GIT_COMMIT
                OUTPUT_STRIP_TRAILING_WHITESPACE
                WORKING_DIRECTORY
                    ${PROJECT_ROOT_PATH}
            )
        endif()
    endif()
endif()

set(
    TAG
    ""
)

if(DEFINED ENV{TAG})
    set(
        TAG
        "$ENV{TAG}"
    )
else()
    set(
        TAG
        "_${GIT_COMMIT}"
    )
endif()

# Read SQLite version from VERSION file
file(READ "${PROJECT_ROOT_PATH}/VERSION" SQLITE_VERSION_STR)
string(STRIP "${SQLITE_VERSION_STR}" SQLITE_VERSION_STR)

# Build number may be provided externally; default to 0
if(NOT DEFINED BUILD_NUMBER)
    if(DEFINED ENV{BUILD_NUMBER})
        set(
            BUILD_NUMBER
            $ENV{BUILD_NUMBER}
        )
    else()
        set(
            BUILD_NUMBER
            0
        )
    endif()
endif()

set(
    PACKAGE_NAME
    "sqlite-${SQLITE_VERSION_STR}-${ARCH}-${BUILD_NUMBER}${TAG}"
)

set(
    BUILD_PATH
    "${PROJECT_ROOT_PATH}/build"
)
file(REMOVE_RECURSE "${BUILD_PATH}")

set(
    AMALGAMATION_PATH
    "${ROGII_FOLDER_PATH}/amalgamation"
)

file(
    STRINGS
        "${AMALGAMATION_PATH}/sqlite3.h"
    AMALGAMATION_VERSION
    REGEX
        "^#define SQLITE_VERSION +\"${SQLITE_VERSION_STR}\"$"
)
if(NOT AMALGAMATION_VERSION)
    message(
        FATAL_ERROR
        "The amalgamation is not of version ${SQLITE_VERSION_STR}"
    )
endif()

foreach(BUILD_TYPE Debug RelWithDebInfo)
    execute_process(
        COMMAND
            "${CMAKE_COMMAND}"
            -G Ninja
            -S "${ROGII_FOLDER_PATH}"
            -B "${BUILD_PATH}/${BUILD_TYPE}"
            "-DCMAKE_BUILD_TYPE=${BUILD_TYPE}"
            "-DCMAKE_INSTALL_PREFIX=${ROOT}/${PACKAGE_NAME}"
        COMMAND_ERROR_IS_FATAL
            ANY
    )
    execute_process(
        COMMAND
            "${CMAKE_COMMAND}" --build "${BUILD_PATH}/${BUILD_TYPE}" --target install
        COMMAND_ERROR_IS_FATAL
            ANY
    )
endforeach()

file(
    COPY
        "${ROGII_FOLDER_PATH}/package.cmake"
    DESTINATION
        "${ROOT}/${PACKAGE_NAME}"
)

execute_process(
    COMMAND
        "${CMAKE_COMMAND}" -E tar cf "${PACKAGE_NAME}.7z" --format=7zip -- "${PACKAGE_NAME}"
    WORKING_DIRECTORY
        "${ROOT}"
    COMMAND_ERROR_IS_FATAL
        ANY
)
