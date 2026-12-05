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

# Çekirdek kütüphane: ekran/ses bağımlılığı yok, testlerde de kullanılır
add_library(chip8_cekirdek STATIC
    src/cekirdek/makine.cpp
    src/cekirdek/komutlar.cpp
)
target_include_directories(chip8_cekirdek PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
target_compile_options(chip8_cekirdek PRIVATE ${CHIP8_UYARILAR})

# Çalıştırılabilir uygulama
add_executable(chip8
    src/uygulama/main.cpp
)
target_link_libraries(chip8 PRIVATE chip8_cekirdek)
target_compile_options(chip8 PRIVATE ${CHIP8_UYARILAR})

# Testler
option(CHIP8_TESTLER "Test programını derle" ON)
if(CHIP8_TESTLER)
    enable_testing()
    add_executable(chip8_testler
        testler/test_main.cpp
        testler/test_makine.cpp
        testler/test_aritmetik.cpp
        testler/test_akis.cpp
        testler/test_cizim_bellek.cpp
    )
    target_link_libraries(chip8_testler PRIVATE chip8_cekirdek)
    target_compile_options(chip8_testler PRIVATE ${CHIP8_UYARILAR})
    add_test(NAME chip8_testler COMMAND chip8_testler)
endif()
