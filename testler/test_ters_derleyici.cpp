#include "chip8/hata_ayiklayici.hpp"
#include "chip8/ters_derleyici.hpp"
#include "platform/renkler.hpp"
#include "test_cercevesi.hpp"
#include "yardimcilar.hpp"

#include <sstream>
#include <string>

using chip8::Komut;
using chip8::tersDerle;

static bool esit(std::uint16_t ham, const std::string& beklenen)
{
    return tersDerle(Komut{ham}) == beklenen;
}

TEST(ters_derle_akis_komutlari)
{
    KONTROL(esit(0x00E0, "CLS"));
    KONTROL(esit(0x00EE, "RET"));
    KONTROL(esit(0x1228, "JP 0x228"));
    KONTROL(esit(0x2300, "CALL 0x300"));
    KONTROL(esit(0xB300, "JP V0, 0x300"));
}

TEST(ters_derle_kosullu_atlamalar)
{
    KONTROL(esit(0x3A42, "SE VA, 0x42"));
    KONTROL(esit(0x4A42, "SNE VA, 0x42"));
    KONTROL(esit(0x5120, "SE V1, V2"));
    KONTROL(esit(0x9120, "SNE V1, V2"));
    KONTROL(esit(0xE19E, "SKP V1"));
    KONTROL(esit(0xE1A1, "SKNP V1"));
}

TEST(ters_derle_aritmetik)
{
    KONTROL(esit(0x6A42, "LD VA, 0x42"));
    KONTROL(esit(0x7A01, "ADD VA, 0x01"));
    KONTROL(esit(0x8120, "LD V1, V2"));
    KONTROL(esit(0x8121, "OR V1, V2"));
    KONTROL(esit(0x8122, "AND V1, V2"));
    KONTROL(esit(0x8123, "XOR V1, V2"));
    KONTROL(esit(0x8124, "ADD V1, V2"));
    KONTROL(esit(0x8125, "SUB V1, V2"));
    KONTROL(esit(0x8126, "SHR V1, V2"));
    KONTROL(esit(0x8127, "SUBN V1, V2"));
    KONTROL(esit(0x812E, "SHL V1, V2"));
    KONTROL(esit(0xC10F, "RND V1, 0x0F"));
}

TEST(ters_derle_bellek_ve_cizim)
{
    KONTROL(esit(0xA22A, "LD I, 0x22A"));
    KONTROL(esit(0xD125, "DRW V1, V2, 5"));
    KONTROL(esit(0xF307, "LD V3, DT"));
    KONTROL(esit(0xF30A, "LD V3, K"));
    KONTROL(esit(0xF315, "LD DT, V3"));
    KONTROL(esit(0xF318, "LD ST, V3"));
    KONTROL(esit(0xF31E, "ADD I, V3"));
    KONTROL(esit(0xF329, "LD F, V3"));
    KONTROL(esit(0xF333, "LD B, V3"));
    KONTROL(esit(0xF355, "LD [I], V3"));
    KONTROL(esit(0xF365, "LD V3, [I]"));
}

TEST(ters_derle_bilinmeyenler_veri_olarak_gosterilir)
{
    KONTROL(esit(0x5121, ".DW 0x5121"));
    KONTROL(esit(0x812F, ".DW 0x812F"));
    KONTROL(esit(0xE1FF, ".DW 0xE1FF"));
    KONTROL(esit(0xF3FF, ".DW 0xF3FF"));
}

TEST(ters_derlenmis_satir_bicimi)
{
    KONTROL(chip8::tersDerlenmisSatir(0x200, Komut{0xA22A}) == "0x200  A22A  LD I, 0x22A");
}

TEST(rom_ters_derleme_tek_bayti_veri_yazar)
{
    std::ostringstream cikti;
    chip8::romuTersDerle({0x00, 0xE0, 0xFF}, cikti);
    KONTROL(cikti.str() == "0x200  00E0  CLS\n0x202  FF    .DB 0xFF\n");
}

TEST(durum_dokumu_yazmaclari_ve_yigini_gosterir)
{
    // CALL 0x204, sonra VA = 0x42
    auto makine = romlaBaslat({0x22, 0x04, 0x00, 0x00, 0x6A, 0x42});
    adimAt(makine, 2);
    std::string dokum = chip8::durumDokumu(makine);

    KONTROL(dokum.find("PC=0x206") != std::string::npos);
    KONTROL(dokum.find("SP=1") != std::string::npos);
    KONTROL(dokum.find("VA=42") != std::string::npos);
    KONTROL(dokum.find("Yigin: 0x202") != std::string::npos);
}

TEST(renk_temalari_ve_renk_cozme)
{
    chip8::Renkler renkler;
    KONTROL(chip8::temaBul("amber", renkler));
    KONTROL(renkler.acik == 0xFFFFB000u);
    KONTROL(!chip8::temaBul("pembe", renkler));

    std::uint32_t renk = 0;
    KONTROL(chip8::renkCoz("#33ff66", renk));
    KONTROL(renk == 0xFF33FF66u);
    KONTROL(chip8::renkCoz("000000", renk));
    KONTROL(renk == 0xFF000000u);
    KONTROL(!chip8::renkCoz("12345", renk));
    KONTROL(!chip8::renkCoz("GG0000", renk));
}
