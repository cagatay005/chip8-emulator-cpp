cmake_minimum_required(VERSION 3.16)

project(chip8
    VERSION 0.1.0
    DESCRIPTION "Modern C++17 ile CHIP-8 emülatörü"
    LANGUAGES CXX
)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    set(CMAKE_BUILD_TYPE Release CACHE STRING "Derleme türü" FORCE)
endif()

# Derleyiciye göre uyarı seviyeleri
if(MSVC)
    set(CHIP8_UYARILAR /W4 /permissive- /utf-8)
else()
    set(CHIP8_UYARILAR -Wall -Wextra -Wpedantic -Wshadow -Wconversion)
endif()

add_executable(chip8
    src/uygulama/main.cpp
)

target_include_directories(chip8 PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/include)
target_compile_options(chip8 PRIVATE ${CHIP8_UYARILAR})
