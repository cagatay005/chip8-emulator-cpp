#include "chip8/sabitler.hpp"
#include "test_cercevesi.hpp"
#include "yardimcilar.hpp"

#include <stdexcept>

using chip8::Makine;

TEST(sifirlama_sonrasi_program_sayaci_0x200)
{
    Makine makine;
    KONTROL_ESIT(0x200, makine.programSayaci());
    KONTROL_ESIT(0, makine.indeks());
    KONTROL_ESIT(0, makine.yiginIsaretcisi());
}

TEST(yazi_tipi_bellege_yuklenir)
{
    Makine makine;
    // "0" karakterinin ilk satırı ve "F" karakterinin son satırı
    KONTROL_ESIT(0xF0, makine.bellekOku(chip8::YAZITIPI_BASLANGIC));
    KONTROL_ESIT(0x80, makine.bellekOku(chip8::YAZITIPI_BASLANGIC + 79));
}

TEST(rom_0x200_adresine_yuklenir)
{
    Makine makine = romlaBaslat({0x12, 0x34, 0x56});
    KONTROL_ESIT(0x12, makine.bellekOku(0x200));
    KONTROL_ESIT(0x56, makine.bellekOku(0x202));
    KONTROL_ESIT(3, makine.romBoyutu());
}

TEST(bos_rom_hata_verir)
{
    Makine makine;
    bool hataVerdi = false;
    try {
        makine.romYukle(std::vector<std::uint8_t>{});
    } catch (const std::runtime_error&) {
        hataVerdi = true;
    }
    KONTROL(hataVerdi);
}

TEST(cok_buyuk_rom_hata_verir)
{
    Makine makine;
    bool hataVerdi = false;
    try {
        makine.romYukle(std::vector<std::uint8_t>(chip8::MAKS_ROM_BOYUTU + 1, 0));
    } catch (const std::runtime_error&) {
        hataVerdi = true;
    }
    KONTROL(hataVerdi);
}

TEST(getir_program_sayacini_2_artirir)
{
    Makine makine = romlaBaslat({0x60, 0x01, 0x61, 0x02});
    adimAt(makine, 1);
    KONTROL_ESIT(0x202, makine.programSayaci());
}

TEST(yeniden_baslat_romu_bastan_calistirir)
{
    Makine makine = romlaBaslat({0x61, 0x05, 0x12, 0x02});
    adimAt(makine, 3);
    KONTROL_ESIT(5, makine.yazmac(1));

    makine.yenidenBaslat();
    KONTROL_ESIT(0x200, makine.programSayaci());
    KONTROL_ESIT(0, makine.yazmac(1));
    KONTROL_ESIT(0x61, makine.bellekOku(0x200));
}

TEST(gecersiz_komut_makineyi_durdurur)
{
    Makine makine = romlaBaslat({0x61, 0x05, 0xE1, 0xFF, 0x62, 0x07});
    adimAt(makine, 3);
    KONTROL(makine.hataVar());
    KONTROL(makine.hataMesaji().find("E1FF") != std::string::npos);
    KONTROL(makine.hataMesaji().find("0x202") != std::string::npos);
    // Hatadan sonraki komut çalışmamalı
    KONTROL_ESIT(0, makine.yazmac(2));
}

TEST(bos_yigindan_donus_hata_verir)
{
    Makine makine = romlaBaslat({0x00, 0xEE});
    adimAt(makine, 1);
    KONTROL(makine.hataVar());
}

TEST(yigin_tasmasi_hata_verir)
{
    // 200: CALL 200 -> sonsuz özyineleme
    Makine makine = romlaBaslat({0x22, 0x00});
    adimAt(makine, 16);
    KONTROL(!makine.hataVar());
    adimAt(makine, 1);
    KONTROL(makine.hataVar());
}

TEST(yeniden_baslat_hatayi_temizler)
{
    Makine makine = romlaBaslat({0xFF, 0xFF});
    adimAt(makine, 1);
    KONTROL(makine.hataVar());
    makine.yenidenBaslat();
    KONTROL(!makine.hataVar());
}
