#include "test_cercevesi.hpp"
#include "yardimcilar.hpp"

// 1NNN / BNNN

TEST(atla_1nnn)
{
    auto makine = romlaBaslat({0x13, 0x45});
    adimAt(makine, 1);
    KONTROL_ESIT(0x345, makine.programSayaci());
}

TEST(v0_ile_atla_bnnn)
{
    auto makine = romlaBaslat({0x60, 0x04, 0xB3, 0x00});
    adimAt(makine, 2);
    KONTROL_ESIT(0x304, makine.programSayaci());
}

// 2NNN / 00EE

TEST(cagir_ve_don)
{
    // 200: CALL 206   202: JP 202   206: RET
    auto makine = romlaBaslat({0x22, 0x06, 0x12, 0x02, 0x00, 0x00, 0x00, 0xEE});

    adimAt(makine, 1);
    KONTROL_ESIT(0x206, makine.programSayaci());
    KONTROL_ESIT(1, makine.yiginIsaretcisi());

    adimAt(makine, 1);
    KONTROL_ESIT(0x202, makine.programSayaci());
    KONTROL_ESIT(0, makine.yiginIsaretcisi());
}

TEST(ic_ice_cagrilar)
{
    // 200: CALL 204   204: CALL 208   206: RET   208: RET
    auto makine = romlaBaslat({0x22, 0x04, 0x00, 0x00, 0x22, 0x08, 0x00, 0xEE, 0x00, 0xEE});
    adimAt(makine, 2);
    KONTROL_ESIT(2, makine.yiginIsaretcisi());
    adimAt(makine, 2);
    KONTROL_ESIT(0x202, makine.programSayaci());
    KONTROL_ESIT(0, makine.yiginIsaretcisi());
}

// 3XNN / 4XNN / 5XY0 / 9XY0

TEST(esitse_atla_3xnn)
{
    auto atlar = romlaBaslat({0x61, 0x05, 0x31, 0x05});
    adimAt(atlar, 2);
    KONTROL_ESIT(0x206, atlar.programSayaci());

    auto atlamaz = romlaBaslat({0x61, 0x05, 0x31, 0x06});
    adimAt(atlamaz, 2);
    KONTROL_ESIT(0x204, atlamaz.programSayaci());
}

TEST(esit_degilse_atla_4xnn)
{
    auto atlar = romlaBaslat({0x61, 0x05, 0x41, 0x06});
    adimAt(atlar, 2);
    KONTROL_ESIT(0x206, atlar.programSayaci());

    auto atlamaz = romlaBaslat({0x61, 0x05, 0x41, 0x05});
    adimAt(atlamaz, 2);
    KONTROL_ESIT(0x204, atlamaz.programSayaci());
}

TEST(yazmaclar_esitse_atla_5xy0)
{
    auto atlar = romlaBaslat({0x61, 0x07, 0x62, 0x07, 0x51, 0x20});
    adimAt(atlar, 3);
    KONTROL_ESIT(0x208, atlar.programSayaci());

    auto atlamaz = romlaBaslat({0x61, 0x07, 0x62, 0x08, 0x51, 0x20});
    adimAt(atlamaz, 3);
    KONTROL_ESIT(0x206, atlamaz.programSayaci());
}

TEST(yazmaclar_farkliysa_atla_9xy0)
{
    auto atlar = romlaBaslat({0x61, 0x07, 0x62, 0x08, 0x91, 0x20});
    adimAt(atlar, 3);
    KONTROL_ESIT(0x208, atlar.programSayaci());

    auto atlamaz = romlaBaslat({0x61, 0x07, 0x62, 0x07, 0x91, 0x20});
    adimAt(atlamaz, 3);
    KONTROL_ESIT(0x206, atlamaz.programSayaci());
}

// EX9E / EXA1

TEST(tus_basiliysa_atla_ex9e)
{
    auto basili = romlaBaslat({0x61, 0x05, 0xE1, 0x9E});
    basili.tusBas(0x5);
    adimAt(basili, 2);
    KONTROL_ESIT(0x206, basili.programSayaci());

    auto basiliDegil = romlaBaslat({0x61, 0x05, 0xE1, 0x9E});
    adimAt(basiliDegil, 2);
    KONTROL_ESIT(0x204, basiliDegil.programSayaci());
}

TEST(tus_basili_degilse_atla_exa1)
{
    auto basiliDegil = romlaBaslat({0x61, 0x05, 0xE1, 0xA1});
    adimAt(basiliDegil, 2);
    KONTROL_ESIT(0x206, basiliDegil.programSayaci());

    auto basili = romlaBaslat({0x61, 0x05, 0xE1, 0xA1});
    basili.tusBas(0x5);
    adimAt(basili, 2);
    KONTROL_ESIT(0x204, basili.programSayaci());
}

// FX0A

TEST(tus_bekle_fx0a_basip_birakinca_devam_eder)
{
    auto makine = romlaBaslat({0xF3, 0x0A});

    adimAt(makine, 5);
    KONTROL_ESIT(0x200, makine.programSayaci());

    makine.tusBas(0xB);
    adimAt(makine, 3);
    KONTROL_ESIT(0x200, makine.programSayaci());

    makine.tusBirak(0xB);
    adimAt(makine, 1);
    KONTROL_ESIT(0x202, makine.programSayaci());
    KONTROL_ESIT(0xB, makine.yazmac(3));
}
