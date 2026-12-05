#include "test_cercevesi.hpp"
#include "yardimcilar.hpp"

// 6XNN / 7XNN

TEST(yukle_6xnn)
{
    auto makine = romlaBaslat({0x6A, 0x42});
    adimAt(makine, 1);
    KONTROL_ESIT(0x42, makine.yazmac(0xA));
}

TEST(ekle_7xnn_tasmada_basa_sarar_vf_degismez)
{
    auto makine = romlaBaslat({0x61, 0xF0, 0x6F, 0x00, 0x71, 0x20});
    adimAt(makine, 3);
    KONTROL_ESIT(0x10, makine.yazmac(1));
    KONTROL_ESIT(0, makine.yazmac(0xF));
}

// 8XY0 - 8XY3

TEST(kopyala_8xy0)
{
    auto makine = romlaBaslat({0x62, 0x7B, 0x81, 0x20});
    adimAt(makine, 2);
    KONTROL_ESIT(0x7B, makine.yazmac(1));
}

TEST(mantik_islemleri_8xy1_8xy2_8xy3)
{
    // V1 = 0x0C, V2 = 0x0A  ->  OR = 0x0E, AND = 0x08, XOR = 0x06
    auto makine = romlaBaslat({0x61, 0x0C, 0x62, 0x0A, 0x83, 0x10, 0x83, 0x21, 0x84, 0x10, 0x84,
                               0x22, 0x85, 0x10, 0x85, 0x23});
    adimAt(makine, 8);
    KONTROL_ESIT(0x0E, makine.yazmac(3));
    KONTROL_ESIT(0x08, makine.yazmac(4));
    KONTROL_ESIT(0x06, makine.yazmac(5));
}

// 8XY4

TEST(topla_8xy4_eldesiz)
{
    auto makine = romlaBaslat({0x61, 0x10, 0x62, 0x20, 0x81, 0x24});
    adimAt(makine, 3);
    KONTROL_ESIT(0x30, makine.yazmac(1));
    KONTROL_ESIT(0, makine.yazmac(0xF));
}

TEST(topla_8xy4_eldeli)
{
    auto makine = romlaBaslat({0x61, 0xF0, 0x62, 0x20, 0x81, 0x24});
    adimAt(makine, 3);
    KONTROL_ESIT(0x10, makine.yazmac(1));
    KONTROL_ESIT(1, makine.yazmac(0xF));
}

TEST(topla_8xy4_vf_hedef_oldugunda_bayrak_kazanir)
{
    auto makine = romlaBaslat({0x6F, 0xFF, 0x62, 0x02, 0x8F, 0x24});
    adimAt(makine, 3);
    KONTROL_ESIT(1, makine.yazmac(0xF));
}

// 8XY5 / 8XY7

TEST(cikar_8xy5_oduncsuz)
{
    auto makine = romlaBaslat({0x61, 0x30, 0x62, 0x10, 0x81, 0x25});
    adimAt(makine, 3);
    KONTROL_ESIT(0x20, makine.yazmac(1));
    KONTROL_ESIT(1, makine.yazmac(0xF));
}

TEST(cikar_8xy5_oduncle)
{
    auto makine = romlaBaslat({0x61, 0x10, 0x62, 0x30, 0x81, 0x25});
    adimAt(makine, 3);
    KONTROL_ESIT(0xE0, makine.yazmac(1));
    KONTROL_ESIT(0, makine.yazmac(0xF));
}

TEST(cikar_8xy5_esit_sayilarda_vf_1)
{
    auto makine = romlaBaslat({0x61, 0x22, 0x62, 0x22, 0x81, 0x25});
    adimAt(makine, 3);
    KONTROL_ESIT(0, makine.yazmac(1));
    KONTROL_ESIT(1, makine.yazmac(0xF));
}

TEST(ters_cikar_8xy7)
{
    auto makine = romlaBaslat({0x61, 0x10, 0x62, 0x30, 0x81, 0x27});
    adimAt(makine, 3);
    KONTROL_ESIT(0x20, makine.yazmac(1));
    KONTROL_ESIT(1, makine.yazmac(0xF));
}

TEST(ters_cikar_8xy7_oduncle)
{
    auto makine = romlaBaslat({0x61, 0x30, 0x62, 0x10, 0x81, 0x27});
    adimAt(makine, 3);
    KONTROL_ESIT(0xE0, makine.yazmac(1));
    KONTROL_ESIT(0, makine.yazmac(0xF));
}

// 8XY6 / 8XYE

TEST(saga_kaydir_8xy6)
{
    auto makine = romlaBaslat({0x62, 0x81, 0x81, 0x26});
    adimAt(makine, 2);
    KONTROL_ESIT(0x40, makine.yazmac(1));
    KONTROL_ESIT(1, makine.yazmac(0xF));
}

TEST(sola_kaydir_8xye)
{
    auto makine = romlaBaslat({0x62, 0x81, 0x81, 0x2E});
    adimAt(makine, 2);
    KONTROL_ESIT(0x02, makine.yazmac(1));
    KONTROL_ESIT(1, makine.yazmac(0xF));
}

TEST(sola_kaydir_8xye_tasma_yok)
{
    auto makine = romlaBaslat({0x62, 0x40, 0x81, 0x2E});
    adimAt(makine, 2);
    KONTROL_ESIT(0x80, makine.yazmac(1));
    KONTROL_ESIT(0, makine.yazmac(0xF));
}

// CXNN

TEST(rastgele_cxnn_maskeye_uyar)
{
    for (int i = 0; i < 100; ++i) {
        auto makine = romlaBaslat({0xC1, 0x0F});
        makine.rastgeleTohumAyarla(static_cast<std::uint32_t>(i));
        adimAt(makine, 1);
        KONTROL_ESIT(0, makine.yazmac(1) & 0xF0);
    }
}
