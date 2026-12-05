#include "chip8/komut.hpp"
#include "chip8/makine.hpp"
#include "chip8/sabitler.hpp"

#include <algorithm>
#include <exception>
#include <iomanip>
#include <iostream>

// ROM'un ilk baytlarını onaltılık olarak listeler
static void romOnizle(const chip8::Makine& makine, std::size_t baytSayisi)
{
    std::size_t sinir = std::min(baytSayisi, makine.romBoyutu());

    for (std::size_t i = 0; i < sinir; ++i) {
        auto adres = static_cast<std::uint16_t>(chip8::PROGRAM_BASLANGIC + i);
        if (i % 16 == 0) {
            std::cout << "\n  " << std::hex << std::setw(3) << std::setfill('0') << adres << ": ";
        }
        std::cout << std::hex << std::setw(2) << std::setfill('0')
                  << static_cast<int>(makine.bellekOku(adres)) << ' ';
    }
    std::cout << std::dec << "\n";
}

int main(int argc, char* argv[])
{
    std::cout << "CHIP-8 Emulatoru v0.1.0\n";

    if (argc < 2) {
        std::cout << "Kullanim: chip8 <rom_dosyasi>\n";
        return 1;
    }

    chip8::Makine makine;
    try {
        makine.romYukle(argv[1]);
    } catch (const std::exception& hata) {
        std::cerr << "Hata: " << hata.what() << "\n";
        return 1;
    }

    std::cout << "ROM yuklendi: " << argv[1] << " (" << makine.romBoyutu() << " bayt)\n";
    std::cout << "Ilk 64 bayt:";
    romOnizle(makine, 64);

    // İlk komutun alanlarını çözüp göster
    auto ilk = chip8::komutOlustur(makine.bellekOku(chip8::PROGRAM_BASLANGIC),
                                   makine.bellekOku(chip8::PROGRAM_BASLANGIC + 1));
    std::cout << std::hex << std::uppercase;
    std::cout << "\nIlk komut: " << std::setw(4) << std::setfill('0') << ilk.ham << "\n";
    std::cout << "  grup=" << int(ilk.grup()) << " x=" << int(ilk.x()) << " y=" << int(ilk.y())
              << " n=" << int(ilk.n()) << " nn=" << int(ilk.nn()) << " nnn=" << ilk.nnn() << "\n";
    std::cout << std::dec << std::nouppercase;
    return 0;
}
