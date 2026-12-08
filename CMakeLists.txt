cmake_minimum_required(VERSION 3.16)

project(chip8
    VERSION 1.0.0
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
    src/cekirdek/durum_kaydi.cpp
    src/hata_ayiklama/ters_derleyici.cpp
    src/hata_ayiklama/hata_ayiklayici.cpp
)
target_include_directories(chip8_cekirdek PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
target_compile_options(chip8_cekirdek PRIVATE ${CHIP8_UYARILAR})

# Grafik arayüz (SDL2)
option(CHIP8_ARAYUZ "SDL2 ile grafik arayüzlü emülatörü derle" ON)

if(CHIP8_ARAYUZ)
    # Önce sistemde kurulu SDL2 aranır, bulunamazsa kaynak kodu indirilip derlenir
    find_package(SDL2 CONFIG QUIET)

    if(NOT SDL2_FOUND)
        message(STATUS "SDL2 bulunamadi, indiriliyor (ilk derleme biraz surebilir)...")
        include(FetchContent)
        set(SDL_SHARED OFF CACHE BOOL "" FORCE)
        set(SDL_STATIC ON CACHE BOOL "" FORCE)
        set(SDL_TEST OFF CACHE BOOL "" FORCE)
        set(SDL2_DISABLE_INSTALL ON CACHE BOOL "" FORCE)
        set(SDL2_DISABLE_UNINSTALL ON CACHE BOOL "" FORCE)

        # İndirme git ile yapılır: bazı MinGW dağıtımlarındaki CMake'in
        # sertifika deposu olmadığı için doğrudan HTTPS indirmesi başarısız olabiliyor
        FetchContent_Declare(SDL2
            GIT_REPOSITORY https://github.com/libsdl-org/SDL.git
            GIT_TAG release-2.30.9
            GIT_SHALLOW TRUE
            GIT_PROGRESS TRUE
        )
        FetchContent_MakeAvailable(SDL2)
    endif()

    # Hangi SDL2 hedefi varsa onu kullan
    if(TARGET SDL2::SDL2)
        set(CHIP8_SDL_HEDEFI SDL2::SDL2)
    elseif(TARGET SDL2::SDL2-static)
        set(CHIP8_SDL_HEDEFI SDL2::SDL2-static)
    else()
        message(FATAL_ERROR "SDL2 hedefi bulunamadi")
    endif()

    add_executable(chip8
        src/uygulama/main.cpp
        src/uygulama/emulator.cpp
        src/uygulama/secenekler.cpp
        src/platform/pencere.cpp
        src/platform/klavye.cpp
        src/platform/ses.cpp
        src/platform/renkler.cpp
    )
    target_include_directories(chip8 PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/src)
    # Sürüm numarası tek yerden (project) gelir
    target_compile_definitions(chip8 PRIVATE CHIP8_SURUM="${PROJECT_VERSION}")
    target_link_libraries(chip8 PRIVATE chip8_cekirdek ${CHIP8_SDL_HEDEFI})
    target_compile_options(chip8 PRIVATE ${CHIP8_UYARILAR})

    # Windows'ta paylaşımlı (DLL) SDL2 kullanılıyorsa SDL2.dll exe'nin yanına kopyalanır
    if(WIN32 AND CHIP8_SDL_HEDEFI STREQUAL "SDL2::SDL2")
        add_custom_command(TARGET chip8 POST_BUILD
            COMMAND ${CMAKE_COMMAND} -E copy_if_different
                $<TARGET_FILE:SDL2::SDL2> $<TARGET_FILE_DIR:chip8>
        )
    endif()
endif()

# Kayıt aracı: ROM'u pencere açmadan çalıştırıp ekran görüntüsü alır (SDL gerektirmez)
add_executable(chip8_kayit
    src/araclar/kayit.cpp
    src/araclar/png.cpp
    src/araclar/gif.cpp
    src/platform/renkler.cpp
)
target_include_directories(chip8_kayit PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/src)
target_link_libraries(chip8_kayit PRIVATE chip8_cekirdek)
target_compile_options(chip8_kayit PRIVATE ${CHIP8_UYARILAR})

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
        testler/test_uyumluluk.cpp
        testler/test_ters_derleyici.cpp
        testler/test_durum_kaydi.cpp
        # Komut satırı ayrıştırıcısı SDL'e bağımlı değil, testlerde de derlenir
        src/uygulama/secenekler.cpp
        src/platform/renkler.cpp
    )
    target_include_directories(chip8_testler PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/src)
    target_link_libraries(chip8_testler PRIVATE chip8_cekirdek)
    target_compile_options(chip8_testler PRIVATE ${CHIP8_UYARILAR})
    add_test(NAME chip8_testler COMMAND chip8_testler)
endif()

# Assembler ve oyunlar (Python 3 gerekir; yoksa bu kısım atlanır)
find_package(Python3 COMPONENTS Interpreter)

if(Python3_FOUND)
    # cmake --build build --target oyunlar : bütün oyunları derleyip .ch8 dosyalarını günceller
    add_custom_target(oyunlar
        COMMAND Python3::Interpreter ${CMAKE_CURRENT_SOURCE_DIR}/araclar/oyunlari_derle.py
        WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
        COMMENT "Oyunlar derleniyor"
        VERBATIM
    )

    # cmake --build build --target gorseller : README için oyun GIF ve PNG'leri
    add_custom_target(gorseller
        COMMAND Python3::Interpreter ${CMAKE_CURRENT_SOURCE_DIR}/araclar/gorselleri_uret.py
                --kayit $<TARGET_FILE:chip8_kayit>
        DEPENDS chip8_kayit
        WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
        COMMENT "Oyun görselleri üretiliyor"
        VERBATIM
    )

    if(CHIP8_TESTLER)
        # Emülatör derleniyorsa gidiş-dönüş testi için yolu verilir
        if(TARGET chip8)
            set(CHIP8_EXE_ORTAMI "CHIP8_EXE=$<TARGET_FILE:chip8>")
        else()
            set(CHIP8_EXE_ORTAMI "CHIP8_EXE=")
        endif()

        add_test(NAME assembler_testleri
            COMMAND ${CMAKE_COMMAND} -E env ${CHIP8_EXE_ORTAMI}
                    $<TARGET_FILE:Python3::Interpreter> -m unittest discover -s araclar/testler
            WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
        )
        # Repodaki .ch8 dosyaları kaynak kodlarıyla aynı mı?
        add_test(NAME oyun_romlari_guncel
            COMMAND Python3::Interpreter araclar/oyunlari_derle.py --kontrol
            WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
        )
    endif()
else()
    message(STATUS "Python 3 bulunamadi: assembler testleri ve oyun derleme hedefi atlandi")
endif()
