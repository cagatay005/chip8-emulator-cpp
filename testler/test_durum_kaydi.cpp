#include "test_cercevesi.hpp"
#include "yardimcilar.hpp"

#include <stdexcept>

// Biraz çalışmış, ekranında çizim olan bir makine hazırlar
static chip8::Makine calismisMakine()
{
    auto makine = romlaBaslat({
        0x60, 0x0A, 0x61, 0x05, 0xA0, 0x50, 0xD0, 0x15, // "0" çiz
        0x6A, 0x42, 0x6B, 0x3C, 0xFB, 0x15,             // VA, DT
        0x22, 0x12, 0x00, 0x00, 0x12, 0x12,             // CALL 212 / JP 212
    });
    adimAt(makine, 8);
    return makine;
}

TEST(durum_kaydi_geri_yuklenince_ayni_durum)
{
    auto makine = calismisMakine();
    auto kayit = makine.durumuKaydet();

    chip8::Makine yeni;
    yeni.durumuYukle(kayit);

    KONTROL_ESIT(makine.programSayaci(), yeni.programSayaci());
    KONTROL_ESIT(makine.indeks(), yeni.indeks());
    KONTROL_ESIT(makine.yiginIsaretcisi(), yeni.yiginIsaretcisi());
    KONTROL_ESIT(makine.yiginElemani(0), yeni.yiginElemani(0));
    KONTROL_ESIT(makine.gecikmeZamanlayici(), yeni.gecikmeZamanlayici());
    KONTROL_ESIT(0x42, yeni.yazmac(0xA));
    KONTROL(makine.ekran() == yeni.ekran());
    KONTROL(makine.rom() == yeni.rom());
    KONTROL(yeni.durumuKaydet() == kayit);
}

TEST(durum_kaydi_yuklenince_calismaya_devam_eder)
{
    auto makine = calismisMakine();
    auto kayit = makine.durumuKaydet();
    adimAt(makine, 1);
    std::uint8_t beklenen = makine.yazmac(0xA);

    chip8::Makine yeni;
    yeni.durumuYukle(kayit);
    adimAt(yeni, 1);
    KONTROL_ESIT(beklenen, yeni.yazmac(0xA));
    KONTROL_ESIT(makine.programSayaci(), yeni.programSayaci());
}

TEST(bozuk_durum_kaydi_reddedilir_ve_durum_bozulmaz)
{
    auto makine = calismisMakine();
    auto kayit = makine.durumuKaydet();
    kayit.resize(kayit.size() / 2);

    chip8::Makine hedef = romlaBaslat({0x61, 0x07});
    bool hataVerdi = false;
    try {
        hedef.durumuYukle(kayit);
    } catch (const std::runtime_error&) {
        hataVerdi = true;
    }
    KONTROL(hataVerdi);
    KONTROL_ESIT(0x200, hedef.programSayaci());
    KONTROL_ESIT(0x61, hedef.bellekOku(0x200));
}

TEST(yanlis_tanitici_reddedilir)
{
    chip8::Makine makine;
    bool hataVerdi = false;
    try {
        makine.durumuYukle({'X', 'Y', 'Z', 'W', 1});
    } catch (const std::runtime_error&) {
        hataVerdi = true;
    }
    KONTROL(hataVerdi);
}
