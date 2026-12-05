#pragma once

#include "chip8/sabitler.hpp"

#include <string>

namespace chip8 {

// Komut satırından okunan ayarlar
struct Secenekler {
    std::string romYolu;
    int olcek = 12;                        // pencere = 64x32 * olcek
    int komutHizi = VARSAYILAN_KOMUT_HIZI; // saniyedeki komut sayısı
    bool yardim = false;
};

// Hatalı kullanımda std::invalid_argument fırlatır
Secenekler secenekleriOku(int argc, char* argv[]);

void yardimYazdir();

} // namespace chip8
