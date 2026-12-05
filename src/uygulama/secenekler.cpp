#include "uygulama/secenekler.hpp"

#include <iostream>
#include <stdexcept>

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

    for (int i = 1; i < argc; ++i) {
        std::string arguman = argv[i];
        const char* sonraki = (i + 1 < argc) ? argv[i + 1] : nullptr;

        if (arguman == "-h" || arguman == "--yardim") {
            secenekler.yardim = true;
        } else if (arguman == "-o" || arguman == "--olcek") {
            secenekler.olcek = sayiOku(arguman, sonraki, 1, 40);
            ++i;
        } else if (arguman == "-s" || arguman == "--hiz") {
            secenekler.komutHizi = sayiOku(arguman, sonraki, 1, 100000);
            ++i;
        } else if (!arguman.empty() && arguman[0] == '-') {
            throw std::invalid_argument("bilinmeyen secenek: " + arguman);
        } else if (secenekler.romYolu.empty()) {
            secenekler.romYolu = arguman;
        } else {
            throw std::invalid_argument("birden fazla ROM verildi: " + arguman);
        }
    }

    if (!secenekler.yardim && secenekler.romYolu.empty()) {
        throw std::invalid_argument("ROM dosyasi belirtilmedi");
    }
    return secenekler;
}

void yardimYazdir()
{
    std::cout << "Kullanim: chip8 [secenekler] <rom_dosyasi>\n"
                 "\n"
                 "Secenekler:\n"
                 "  -o, --olcek <1-40>       Pencere olcegi (varsayilan 12 -> 768x384)\n"
                 "  -s, --hiz <komut/sn>     Islemci hizi (varsayilan 700)\n"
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
                 "  P                    Duraklat / devam\n"
                 "  F1                   ROM'u yeniden baslat\n"
                 "  Numpad + / Page Up   Hizlandir (+100 komut/sn)\n"
                 "  Numpad - / Page Down Yavaslat (-100 komut/sn)\n"
                 "  ESC                  Cikis\n";
}

} // namespace chip8
