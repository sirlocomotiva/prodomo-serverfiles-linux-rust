cmake_minimum_required(VERSION 3.16)
project(metin2_native LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(ZLIB REQUIRED)
find_package(Threads REQUIRED)

# Link audited libsodium statically so libmetin2_native.macos.dylib has zero external Homebrew dylib dependencies.
find_path(LIBSODIUM_INCLUDE_DIR
    NAMES sodium.h
    HINTS /opt/homebrew/opt/libsodium/include /usr/local/opt/libsodium/include
    REQUIRED
)
find_library(LIBSODIUM_STATIC
    NAMES libsodium.a sodium
    HINTS /opt/homebrew/opt/libsodium/lib /usr/local/opt/libsodium/lib
    REQUIRED
)

add_library(metin2_native SHARED
    src/eter_pack.cpp
    src/proto_mde_image.cpp
    src/gr2_decompress.cpp
    src/gr2_parser.cpp
    src/spt_terrain.cpp
    src/modern_terrain.cpp
    src/modern_aead.cpp
    src/gd_bridge.cpp
)

target_include_directories(metin2_native PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/include
    ${CMAKE_CURRENT_SOURCE_DIR}/src
    ${LIBSODIUM_INCLUDE_DIR}
)

target_compile_options(metin2_native PRIVATE
    -O2 -Wall -Wextra -Wno-unused-parameter
)

target_compile_definitions(metin2_native PRIVATE SODIUM_STATIC)

target_link_libraries(metin2_native PRIVATE ZLIB::ZLIB ${LIBSODIUM_STATIC})

if(APPLE AND CMAKE_OSX_ARCHITECTURES)
    execute_process(
        COMMAND lipo -archs "${LIBSODIUM_STATIC}"
        OUTPUT_VARIABLE _SODIUM_ARCHS_RAW
        OUTPUT_STRIP_TRAILING_WHITESPACE
        RESULT_VARIABLE _SODIUM_LIPO_RC
    )
    if(_SODIUM_LIPO_RC EQUAL 0 AND _SODIUM_ARCHS_RAW)
        string(REPLACE " " ";" _SODIUM_ARCHS "${_SODIUM_ARCHS_RAW}")
        set(_NATIVE_ARCHS "")
        foreach(_arch IN LISTS CMAKE_OSX_ARCHITECTURES)
            if(_arch IN_LIST _SODIUM_ARCHS)
                list(APPEND _NATIVE_ARCHS "${_arch}")
            endif()
        endforeach()
        if(_NATIVE_ARCHS AND NOT "${_NATIVE_ARCHS}" STREQUAL "${CMAKE_OSX_ARCHITECTURES}")
            message(STATUS "metin2_native: restricting OSX_ARCHITECTURES to ${_NATIVE_ARCHS} (matching ${LIBSODIUM_STATIC})")
            set_target_properties(metin2_native PROPERTIES OSX_ARCHITECTURES "${_NATIVE_ARCHS}")
        endif()
    endif()
endif()

set_target_properties(metin2_native PROPERTIES
    PREFIX "lib"
    OUTPUT_NAME "metin2_native.macos"
    LIBRARY_OUTPUT_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/../bin"
)

add_executable(metin2_convert_all
    tools/metin2_convert_all.cpp
    src/eter_pack.cpp
    src/proto_mde_image.cpp
    src/gr2_decompress.cpp
    src/gr2_parser.cpp
    src/spt_terrain.cpp
)

target_include_directories(metin2_convert_all PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src
)

target_compile_options(metin2_convert_all PRIVATE
    -O2 -Wall -Wextra -Wno-unused-parameter -Wno-missing-field-initializers
)

target_link_libraries(metin2_convert_all PRIVATE ZLIB::ZLIB Threads::Threads)
