#include "chip8/sabitler.hpp"
#include "test_cercevesi.hpp"
#include "yardimcilar.hpp"

using chip8::EKRAN_GENISLIK;

static int acikPikselSayisi(const chip8::Makine& makine)
{
    int sayi = 0;
    for (auto piksel : makine.ekran()) {
        sayi += piksel;
    }
    return sayi;
}

static int piksel(const chip8::Makine& makine, std::size_t x, std::size_t y)
{
    return makine.ekran()[y * EKRAN_GENISLIK + x];
}

// 00E0 / DXYN

TEST(ekrani_temizle_00e0)
{
    // "0" karakterini çiz, sonra temizle
    auto makine = romlaBaslat({0xA0, 0x50, 0xD0, 0x15, 0x00, 0xE0});
    adimAt(makine, 2);
    KONTROL(acikPikselSayisi(makine) > 0);
    adimAt(makine, 1);
    KONTROL_ESIT(0, acikPikselSayisi(makine));
}

TEST(sprite_ciz_dxyn_dogru_konuma)
{
    // V0 = 10, V1 = 5, I = "0" karakteri
    auto makine = romlaBaslat({0x60, 0x0A, 0x61, 0x05, 0xA0, 0x50, 0xD0, 0x15});
    adimAt(makine, 4);
    // "0" karakteri: 14 piksel, sol üst köşesi (10, 5)
    KONTROL_ESIT(14, acikPikselSayisi(makine));
    KONTROL_ESIT(1, piksel(makine, 10, 5));
    KONTROL_ESIT(1, piksel(makine, 13, 9));
    KONTROL_ESIT(0, piksel(makine, 11, 6));
    KONTROL_ESIT(0, makine.yazmac(0xF));
}

TEST(sprite_iki_kez_cizilince_silinir_ve_vf_1)
{
    auto makine = romlaBaslat({0xA0, 0x50, 0xD0, 0x15, 0xD0, 0x15});
    adimAt(makine, 3);
    KONTROL_ESIT(0, acikPikselSayisi(makine));
    KONTROL_ESIT(1, makine.yazmac(0xF));
}

TEST(sprite_kenarda_kirpilir)
{
    // (62, 31) konumuna çiz: sadece 2 piksel ekranda kalır
    auto makine = romlaBaslat({0x60, 0x3E, 0x61, 0x1F, 0xA0, 0x50, 0xD0, 0x15});
    adimAt(makine, 4);
    KONTROL_ESIT(2, acikPikselSayisi(makine));
    KONTROL_ESIT(1, piksel(makine, 62, 31));
    KONTROL_ESIT(1, piksel(makine, 63, 31));
}

TEST(sprite_baslangic_konumu_sarilir)
{
    // X = 64 + 2 = 66 -> 2 olarak sarılır
    auto makine = romlaBaslat({0x60, 0x42, 0x61, 0x00, 0xA0, 0x50, 0xD0, 0x11});
    adimAt(makine, 4);
    KONTROL_ESIT(1, piksel(makine, 2, 0));
}

TEST(cizim_ekran_degisti_bayragini_kaldirir)
{
    auto makine = romlaBaslat({0xA0, 0x50, 0xD0, 0x15});
    makine.ekranCizildi();
    adimAt(makine, 2);
    KONTROL(makine.ekranDegistiMi());
}

// ANNN / FX1E / FX29 / FX33 / FX55 / FX65

TEST(indeks_yukle_annn)
{
    auto makine = romlaBaslat({0xA2, 0x2A});
    adimAt(makine, 1);
    KONTROL_ESIT(0x22A, makine.indeks());
}

TEST(indekse_ekle_fx1e)
{
    auto makine = romlaBaslat({0xA3, 0x00, 0x65, 0x10, 0xF5, 0x1E});
    adimAt(makine, 3);
    KONTROL_ESIT(0x310, makine.indeks());
}

TEST(karakter_adresi_fx29)
{
    auto makine = romlaBaslat({0x60, 0x0A, 0xF0, 0x29});
    adimAt(makine, 2);
    KONTROL_ESIT(chip8::YAZITIPI_BASLANGIC + 0xA * 5, makine.indeks());
}

TEST(bcd_fx33)
{
    auto makine = romlaBaslat({0xA3, 0x00, 0x64, 157, 0xF4, 0x33});
    adimAt(makine, 3);
    KONTROL_ESIT(1, makine.bellekOku(0x300));
    KONTROL_ESIT(5, makine.bellekOku(0x301));
    KONTROL_ESIT(7, makine.bellekOku(0x302));
}

TEST(yazmaclari_kaydet_ve_yukle_fx55_fx65)
{
    auto makine = romlaBaslat({
        0x60, 0x11, 0x61, 0x22, 0x62, 0x33, // V0..V2
        0xA3, 0x00, 0xF2, 0x55,             // kaydet
        0x60, 0x00, 0x61, 0x00, 0x62, 0x00, // sıfırla
        0xA3, 0x00, 0xF2, 0x65,             // yükle
    });
    adimAt(makine, 5);
    KONTROL_ESIT(0x33, makine.bellekOku(0x302));
    KONTROL_ESIT(0x00, makine.bellekOku(0x303));

    adimAt(makine, 5);
    KONTROL_ESIT(0x11, makine.yazmac(0));
    KONTROL_ESIT(0x22, makine.yazmac(1));
    KONTROL_ESIT(0x33, makine.yazmac(2));
}

// Zamanlayıcılar

TEST(zamanlayicilar_ayarlanir_ve_okunur)
{
    auto makine = romlaBaslat({0x61, 0x3C, 0xF1, 0x15, 0xF1, 0x18, 0xF2, 0x07});
    adimAt(makine, 4);
    KONTROL_ESIT(60, makine.gecikmeZamanlayici());
    KONTROL_ESIT(60, makine.sesZamanlayici());
    KONTROL_ESIT(60, makine.yazmac(2));
}

TEST(zamanlayicilar_azalir_ve_sifirda_durur)
{
    auto makine = romlaBaslat({0x61, 0x02, 0xF1, 0x15, 0xF1, 0x18});
    adimAt(makine, 3);
    KONTROL(makine.sesCaliyor());

    makine.zamanlayicilariGuncelle();
    KONTROL_ESIT(1, makine.gecikmeZamanlayici());

    makine.zamanlayicilariGuncelle();
    makine.zamanlayicilariGuncelle();
    KONTROL_ESIT(0, makine.gecikmeZamanlayici());
    KONTROL_ESIT(0, makine.sesZamanlayici());
    KONTROL(!makine.sesCaliyor());
}
