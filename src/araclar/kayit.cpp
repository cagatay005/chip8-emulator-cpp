// chip8_kayit: bir ROM'u pencere açmadan çalıştırıp ekranın görüntüsünü kaydeder.
// README'lerdeki oyun görselleri bu araçla üretilir.
//
//   chip8_kayit oyun.ch8 -o oyun.png --kare 180 --olcek 8 --tema amber

#include "araclar/png.hpp"
#include "chip8/makine.hpp"
#include "chip8/sabitler.hpp"
#include "chip8/uyumluluk.hpp"
#include "platform/renkler.hpp"

#include <exception>
#include <iostream>
#include <string>
#include <vector>

namespace {

struct KayitAyarlari {
    std::string romYolu;
    std::string cikisYolu = "ekran.png";
    int kareSayisi = 120; // 60 kare = 1 saniye
    int olcek = 8;
    int komutHizi = chip8::VARSAYILAN_KOMUT_HIZI;
    chip8::Renkler renkler;
    chip8::Uyumluluk uyumluluk = chip8::Uyumluluk::cosmac();
};

void kullanimYazdir()
{
    std::cout << "Kullanim: chip8_kayit <rom> [secenekler]\n"
                 "  -o <dosya.png>     Cikis dosyasi (varsayilan ekran.png)\n"
                 "  --kare <sayi>      Kac kare calistirilsin, 60 kare = 1 sn (varsayilan 120)\n"
                 "  --olcek <1-40>     Piksel buyutme (varsayilan 8)\n"
                 "  --hiz <komut/sn>   Islemci hizi (varsayilan 700)\n"
                 "  --tema <ad>        klasik, yesil, amber, mavi, gameboy\n"
                 "  --profil <ad>      cosmac ya da modern\n";
}

int sayiOku(const std::string& secenek, const char* deger, int enAz, int enCok)
{
    if (!deger) {
        throw std::invalid_argument(secenek + " icin deger eksik");
    }
    int sayi = 0;
    try {
        sayi = std::stoi(deger);
    } catch (const std::exception&) {
        throw std::invalid_argument(secenek + " icin gecersiz sayi: " + deger);
    }
    if (sayi < enAz || sayi > enCok) {
        throw std::invalid_argument(secenek + " " + std::to_string(enAz) + " ile " +
                                    std::to_string(enCok) + " arasinda olmali");
    }
    return sayi;
}

KayitAyarlari ayarlariOku(int argc, char* argv[])
{
    KayitAyarlari ayarlar;
    for (int i = 1; i < argc; ++i) {
        std::string arguman = argv[i];
        const char* sonraki = (i + 1 < argc) ? argv[i + 1] : nullptr;

        if (arguman == "-o") {
            if (!sonraki) {
                throw std::invalid_argument("-o icin dosya adi eksik");
            }
            ayarlar.cikisYolu = sonraki;
            ++i;
        } else if (arguman == "--kare") {
            ayarlar.kareSayisi = sayiOku(arguman, sonraki, 0, 60 * 60 * 10);
            ++i;
        } else if (arguman == "--olcek") {
            ayarlar.olcek = sayiOku(arguman, sonraki, 1, 40);
            ++i;
        } else if (arguman == "--hiz") {
            ayarlar.komutHizi = sayiOku(arguman, sonraki, 1, 100000);
            ++i;
        } else if (arguman == "--tema") {
            if (!sonraki || !chip8::temaBul(sonraki, ayarlar.renkler)) {
                throw std::invalid_argument("gecersiz tema");
            }
            ++i;
        } else if (arguman == "--profil") {
            std::string profil = sonraki ? sonraki : "";
            if (profil == "cosmac") {
                ayarlar.uyumluluk = chip8::Uyumluluk::cosmac();
            } else if (profil == "modern") {
                ayarlar.uyumluluk = chip8::Uyumluluk::modern();
            } else {
                throw std::invalid_argument("gecersiz profil (cosmac ya da modern)");
            }
            ++i;
        } else if (ayarlar.romYolu.empty()) {
            ayarlar.romYolu = arguman;
        } else {
            throw std::invalid_argument("bilinmeyen arguman: " + arguman);
        }
    }
    if (ayarlar.romYolu.empty()) {
        throw std::invalid_argument("ROM dosyasi belirtilmedi");
    }
    return ayarlar;
}

// Ekran tamponunu ölçeklenmiş RGB piksellere çevirir
std::vector<std::uint8_t> rgbGoruntu(const chip8::Makine& makine, const KayitAyarlari& ayarlar)
{
    const int genislik = static_cast<int>(chip8::EKRAN_GENISLIK) * ayarlar.olcek;
    const int yukseklik = static_cast<int>(chip8::EKRAN_YUKSEKLIK) * ayarlar.olcek;
    std::vector<std::uint8_t> pikseller;
    pikseller.reserve(static_cast<std::size_t>(genislik * yukseklik * 3));

    for (int y = 0; y < yukseklik; ++y) {
        for (int x = 0; x < genislik; ++x) {
            std::size_t sira = static_cast<std::size_t>(y / ayarlar.olcek) * chip8::EKRAN_GENISLIK +
                               static_cast<std::size_t>(x / ayarlar.olcek);
            std::uint32_t renk =
                makine.ekran()[sira] ? ayarlar.renkler.acik : ayarlar.renkler.kapali;
            pikseller.push_back(static_cast<std::uint8_t>(renk >> 16));
            pikseller.push_back(static_cast<std::uint8_t>(renk >> 8));
            pikseller.push_back(static_cast<std::uint8_t>(renk));
        }
    }
    return pikseller;
}

} // namespace

int main(int argc, char* argv[])
{
    KayitAyarlari ayarlar;
    try {
        ayarlar = ayarlariOku(argc, argv);
    } catch (const std::exception& hata) {
        std::cerr << "Hata: " << hata.what() << "\n\n";
        kullanimYazdir();
        return 1;
    }

    try {
        chip8::Makine makine;
        makine.rastgeleTohumAyarla(2026); // aynı ROM her seferinde aynı görüntüyü versin
        makine.uyumlulukAyarla(ayarlar.uyumluluk);
        makine.romYukle(ayarlar.romYolu);

        // Emülatörün ana döngüsüyle aynı zamanlama: kare başına hiz / 60 komut ve bir tık
        double komutBirikimi = 0;
        for (int kare = 0; kare < ayarlar.kareSayisi && !makine.hataVar(); ++kare) {
            komutBirikimi += static_cast<double>(ayarlar.komutHizi) / chip8::ZAMANLAYICI_FREKANSI;
            while (komutBirikimi >= 1.0) {
                makine.adim();
                komutBirikimi -= 1.0;
            }
            makine.zamanlayicilariGuncelle();
        }
        if (makine.hataVar()) {
            std::cerr << "Uyari: ROM hata verdi: " << makine.hataMesaji() << "\n";
        }

        const int genislik = static_cast<int>(chip8::EKRAN_GENISLIK) * ayarlar.olcek;
        const int yukseklik = static_cast<int>(chip8::EKRAN_YUKSEKLIK) * ayarlar.olcek;
        chip8::pngKaydet(ayarlar.cikisYolu, genislik, yukseklik, rgbGoruntu(makine, ayarlar));
        std::cout << ayarlar.cikisYolu << " kaydedildi (" << genislik << "x" << yukseklik << ", "
                  << ayarlar.kareSayisi << ". kare)\n";
    } catch (const std::exception& hata) {
        std::cerr << "Hata: " << hata.what() << "\n";
        return 1;
    }
    return 0;
}
