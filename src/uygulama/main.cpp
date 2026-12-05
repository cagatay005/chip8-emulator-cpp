#include "chip8/sabitler.hpp"

#include <iostream>

int main()
{
    std::cout << "CHIP-8 Emulatoru v0.1.0\n";
    std::cout << "Bellek : " << chip8::BELLEK_BOYUTU << " bayt\n";
    std::cout << "Ekran  : " << chip8::EKRAN_GENISLIK << "x" << chip8::EKRAN_YUKSEKLIK << "\n";
    std::cout << "Henuz ROM calistirilamiyor, cekirdek yapim asamasinda.\n";
    return 0;
}
