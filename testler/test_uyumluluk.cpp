#include "test_cercevesi.hpp"
#include "uygulama/secenekler.hpp"
#include "yardimcilar.hpp"

#include <stdexcept>

using chip8::Uyumluluk;

static const Uyumluluk COSMAC = Uyumluluk::cosmac();
static const Uyumluluk MODERN = Uyumluluk::modern();

// vfSifirla (8XY1 / 8XY2 / 8XY3)

TEST(cosmac_mantik_islemi_vf_yi_sifirlar)
{
    auto makine = romlaBaslat({0x6F, 0x05, 0x61, 0x0C, 0x62, 0x0A, 0x81, 0x21}, COSMAC);
    adimAt(makine, 4);
    KONTROL_ESIT(0x0E, makine.yazmac(1));
    KONTROL_ESIT(0, makine.yazmac(0xF));
}

TEST(modern_mantik_islemi_vf_ye_dokunmaz)
{
    auto makine = romlaBaslat({0x6F, 0x05, 0x61, 0x0C, 0x62, 0x0A, 0x81, 0x21}, MODERN);
    adimAt(makine, 4);
    KONTROL_ESIT(5, makine.yazmac(0xF));
}

// kaydirmaVyKullanir (8XY6 / 8XYE)

TEST(cosmac_kaydirma_vy_kullanir)
{
    // V1 = 0xFF, V2 = 0x04  ->  V1 = V2 >> 1 = 0x02
    auto makine = romlaBaslat({0x61, 0xFF, 0x62, 0x04, 0x81, 0x26}, COSMAC);
    adimAt(makine, 3);
    KONTROL_ESIT(0x02, makine.yazmac(1));
    KONTROL_ESIT(0, makine.yazmac(0xF));
}

TEST(modern_kaydirma_vx_kullanir)
{
    // V1 = 0xFF, V2 = 0x04  ->  V1 = V1 >> 1 = 0x7F
    auto makine = romlaBaslat({0x61, 0xFF, 0x62, 0x04, 0x81, 0x26}, MODERN);
    adimAt(makine, 3);
    KONTROL_ESIT(0x7F, makine.yazmac(1));
    KONTROL_ESIT(1, makine.yazmac(0xF));
}

TEST(modern_sola_kaydirma_vx_kullanir)
{
    auto makine = romlaBaslat({0x61, 0x81, 0x62, 0x00, 0x81, 0x2E}, MODERN);
    adimAt(makine, 3);
    KONTROL_ESIT(0x02, makine.yazmac(1));
    KONTROL_ESIT(1, makine.yazmac(0xF));
}

// bellekIndeksiArtar (FX55 / FX65)

TEST(cosmac_fx55_indeksi_artirir)
{
    auto makine = romlaBaslat({0xA3, 0x00, 0xF2, 0x55}, COSMAC);
    adimAt(makine, 2);
    KONTROL_ESIT(0x303, makine.indeks());
}

TEST(modern_fx65_indeksi_degistirmez)
{
    auto makine = romlaBaslat({0xA3, 0x00, 0xF2, 0x65}, MODERN);
    adimAt(makine, 2);
    KONTROL_ESIT(0x300, makine.indeks());
}

// atlamaVxKullanir (BNNN / BXNN)

TEST(cosmac_bnnn_v0_kullanir)
{
    auto makine = romlaBaslat({0x60, 0x04, 0x62, 0x10, 0xB2, 0x20}, COSMAC);
    adimAt(makine, 3);
    KONTROL_ESIT(0x224, makine.programSayaci());
}

TEST(modern_bxnn_vx_kullanir)
{
    auto makine = romlaBaslat({0x60, 0x04, 0x62, 0x10, 0xB2, 0x20}, MODERN);
    adimAt(makine, 3);
    KONTROL_ESIT(0x230, makine.programSayaci());
}

// kenardaKirp (DXYN)

TEST(sarma_acikken_sprite_karsi_kenardan_devam_eder)
{
    Uyumluluk sarmali = COSMAC;
    sarmali.kenardaKirp = false;

    // "0" karakterini (62, 31) konumuna çiz
    auto makine = romlaBaslat({0x60, 0x3E, 0x61, 0x1F, 0xA0, 0x50, 0xD0, 0x15}, sarmali);
    adimAt(makine, 4);

    int acik = 0;
    for (auto piksel : makine.ekran()) {
        acik += piksel;
    }
    KONTROL_ESIT(14, acik);
    KONTROL_ESIT(1, makine.ekran()[31 * 64 + 0]); // sağdan sola sarıldı
    KONTROL_ESIT(1, makine.ekran()[0 * 64 + 1]);  // alttan üste sarıldı
}

TEST(uyumluluk_sifirlamada_korunur)
{
    chip8::Makine makine;
    makine.uyumlulukAyarla(MODERN);
    makine.romYukle(std::vector<std::uint8_t>{0x00, 0xE0});
    makine.yenidenBaslat();
    KONTROL(!makine.uyumluluk().vfSifirla);
    KONTROL(makine.uyumluluk().atlamaVxKullanir);
}

// Komut satırından profil seçimi

static chip8::Secenekler oku(std::vector<const char*> argumanlar)
{
    argumanlar.insert(argumanlar.begin(), "chip8");
    return chip8::secenekleriOku(static_cast<int>(argumanlar.size()),
                                 const_cast<char**>(argumanlar.data()));
}

TEST(varsayilan_profil_cosmac)
{
    auto secenekler = oku({"oyun.ch8"});
    KONTROL(secenekler.uyumluluk.vfSifirla);
    KONTROL(secenekler.profilAdi == "cosmac");
}

TEST(profil_modern_secilir)
{
    auto secenekler = oku({"-p", "modern", "oyun.ch8"});
    KONTROL(!secenekler.uyumluluk.kaydirmaVyKullanir);
    KONTROL(secenekler.profilAdi == "modern");
}

TEST(sar_secenegi_profilden_once_de_calisir)
{
    auto secenekler = oku({"--sar", "-p", "modern", "oyun.ch8"});
    KONTROL(!secenekler.uyumluluk.kenardaKirp);
}

TEST(bilinmeyen_profil_hata_verir)
{
    bool hataVerdi = false;
    try {
        oku({"-p", "superchip", "oyun.ch8"});
    } catch (const std::invalid_argument&) {
        hataVerdi = true;
    }
    KONTROL(hataVerdi);
}
