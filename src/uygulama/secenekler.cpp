#include "uygulama/secenekler.hpp"

#include <iostream>
#include <stdexcept>
#include <utility>
#include <vector>

namespace chip8 {

// "--olcek 10" gibi seçeneklerdeki sayıyı okur ve aralığını kontrol eder
static int sayiOku(const std::string& secenek, const char* deger, int enAz, int enCok)
{
    if (!deger) {
        throw std::invalid_argument(secenek + " icin deger eksik");
    }

    int sayi = 0;
    try {
        std::size_t okunan = 0;
        sayi = std::stoi(deger, &okunan);
        if (okunan != std::string(deger).size()) {
            throw std::invalid_argument("");
        }
    } catch (const std::exception&) {
        throw std::invalid_argument(secenek + " icin gecersiz sayi: " + deger);
    }

    if (sayi < enAz || sayi > enCok) {
        throw std::invalid_argument(secenek + " " + std::to_string(enAz) + " ile " +
                                    std::to_string(enCok) + " arasinda olmali");
    }
    return sayi;
}

Secenekler secenekleriOku(int argc, char* argv[])
{
    Secenekler secenekler;
    bool sar = false;

    // Tek tek verilen renkler temadan sonra uygulanır (true = ön plan)
    std::vector<std::pair<bool, std::uint32_t>> renkSecimleri;

    for (int i = 1; i < argc; ++i) {
        std::string arguman = argv[i];
        const char* sonraki = (i + 1 < argc) ? argv[i + 1] : nullptr;

        if (arguman == "-h" || arguman == "--yardim") {
            secenekler.yardim = true;
        } else if (arguman == "-v" || arguman == "--surum") {
            secenekler.surum = true;
        } else if (arguman == "-o" || arguman == "--olcek") {
            secenekler.olcek = sayiOku(arguman, sonraki, 1, 40);
            ++i;
        } else if (arguman == "-s" || arguman == "--hiz") {
            secenekler.komutHizi = sayiOku(arguman, sonraki, 1, 100000);
            ++i;
        } else if (arguman == "-p" || arguman == "--profil") {
            if (!sonraki) {
                throw std::invalid_argument(arguman + " icin deger eksik");
            }
            std::string profil = sonraki;
            if (profil == "cosmac") {
                secenekler.uyumluluk = Uyumluluk::cosmac();
            } else if (profil == "modern") {
                secenekler.uyumluluk = Uyumluluk::modern();
            } else {
                throw std::invalid_argument("bilinmeyen profil: " + profil +
                                            " (cosmac veya modern)");
            }
            secenekler.profilAdi = profil;
            ++i;
        } else if (arguman == "-a" || arguman == "--adim") {
            secenekler.adimAdim = true;
        } else if (arguman == "-d" || arguman == "--ters-derle") {
            secenekler.tersDerle = true;
        } else if (arguman == "-t" || arguman == "--tema") {
            if (!sonraki || !temaBul(sonraki, secenekler.renkler)) {
                throw std::invalid_argument("gecersiz tema (klasik, yesil, amber, mavi, gameboy)");
            }
            ++i;
        } else if (arguman == "--on-renk" || arguman == "--arka-renk") {
            std::uint32_t renk = 0;
            if (!sonraki || !renkCoz(sonraki, renk)) {
                throw std::invalid_argument(arguman + " RRGGBB biciminde olmali (or. 33FF66)");
            }
            renkSecimleri.push_back({arguman == "--on-renk", renk});
            ++i;
        } else if (arguman == "--sar") {
            sar = true;
        } else if (!arguman.empty() && arguman[0] == '-') {
            throw std::invalid_argument("bilinmeyen secenek: " + arguman);
        } else if (secenekler.romYolu.empty()) {
            secenekler.romYolu = arguman;
        } else {
            throw std::invalid_argument("birden fazla ROM verildi: " + arguman);
        }
    }

    // Profil ve tema hangi sırada verilirse verilsin bu ayarlar en son uygulanır
    if (sar) {
        secenekler.uyumluluk.kenardaKirp = false;
    }
    for (const auto& [onPlan, renk] : renkSecimleri) {
        (onPlan ? secenekler.renkler.acik : secenekler.renkler.kapali) = renk;
    }

    // Pencere modunda ROM sonradan sürüklenebilir, ters derlemede ise şart
    if (secenekler.tersDerle && secenekler.romYolu.empty()) {
        throw std::invalid_argument("ters derleme icin ROM dosyasi belirtilmedi");
    }
    return secenekler;
}

void yardimYazdir()
{
    std::cout << "Kullanim: chip8 [secenekler] [rom_dosyasi]\n"
                 "ROM verilmezse bos pencere acilir, .ch8 dosyasini pencereye surukleyin.\n"
                 "\n"
                 "Secenekler:\n"
                 "  -o, --olcek <1-40>       Pencere olcegi (varsayilan 12 -> 768x384)\n"
                 "  -s, --hiz <komut/sn>     Islemci hizi (varsayilan 700)\n"
                 "  -p, --profil <ad>        Uyumluluk profili: cosmac (varsayilan) veya modern\n"
                 "      --sar                Ekrandan tasan sprite'lari karsi kenara sar\n"
                 "  -t, --tema <ad>          Renk temasi: klasik, yesil, amber, mavi, gameboy\n"
                 "      --on-renk RRGGBB     Acik piksel rengi (or. 33FF66)\n"
                 "      --arka-renk RRGGBB   Arka plan rengi (or. 000000)\n"
                 "  -d, --ters-derle         Pencere acmadan ROM'u assembly olarak listele\n"
                 "  -a, --adim               Duraklatilmis basla, N ile adim adim ilerle\n"
                 "  -v, --surum              Surum bilgisini goster\n"
                 "  -h, --yardim             Bu yardimi goster\n"
                 "\n"
                 "Tuslar:\n"
                 "  CHIP-8     Klavye\n"
                 "  1 2 3 C    1 2 3 4\n"
                 "  4 5 6 D    Q W E R\n"
                 "  7 8 9 E    A S D F\n"
                 "  A 0 B F    Z X C V\n"
                 "\n"
                 "Kisayollar:\n"
                 "  P                    Duraklat / devam (duraklatinca durum yazdirilir)\n"
                 "  N                    Duraklatilmisken tek komut calistir\n"
                 "  F5 / F9              Hizli kaydet / hizli yukle (ROM'un yanina .c8s)\n"
                 "  F1                   ROM'u yeniden baslat\n"
                 "  Numpad + / Page Up   Hizlandir (+100 komut/sn)\n"
                 "  Numpad - / Page Down Yavaslat (-100 komut/sn)\n"
                 "  ESC                  Cikis\n";
}

} // namespace chip8
