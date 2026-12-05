#include "chip8/makine.hpp"
#include "chip8/sabitler.hpp"

#include <iostream>

// Bellekteki yazı tipinden bir karakteri konsola '#' ve '.' ile çizer
static void karakteriYazdir(const chip8::Makine& makine, std::uint16_t karakter)
{
    auto baslangic = static_cast<std::uint16_t>(chip8::YAZITIPI_BASLANGIC +
                                                karakter * chip8::YAZITIPI_KARAKTER_BOYUTU);

    for (std::uint16_t satir = 0; satir < chip8::YAZITIPI_KARAKTER_BOYUTU; ++satir) {
        std::uint8_t bayt = makine.bellekOku(static_cast<std::uint16_t>(baslangic + satir));
        for (int bit = 7; bit >= 4; --bit) {
            std::cout << (((bayt >> bit) & 1) ? '#' : '.');
        }
        std::cout << '\n';
    }
}

int main()
{
    std::cout << "CHIP-8 Emulatoru v0.1.0\n";
    std::cout << "Bellek : " << chip8::BELLEK_BOYUTU << " bayt\n";
    std::cout << "Ekran  : " << chip8::EKRAN_GENISLIK << "x" << chip8::EKRAN_YUKSEKLIK << "\n\n";

    chip8::Makine makine;
    std::cout << "Program sayaci baslangici: 0x" << std::hex << makine.programSayaci() << std::dec
              << "\n\n";

    std::cout << "Bellekten okunan yazi tipi (8):\n";
    karakteriYazdir(makine, 8);
    return 0;
}
