cmake_minimum_required(VERSION 3.16)
project(metin2_native LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(ZLIB REQUIRED)
find_package(Threads REQUIRED)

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
)

target_compile_options(metin2_native PRIVATE
    -O2 -Wall -Wextra -Wno-unused-parameter
)

target_link_libraries(metin2_native PRIVATE ZLIB::ZLIB)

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
