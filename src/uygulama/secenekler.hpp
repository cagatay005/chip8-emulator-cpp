#pragma once

#include "chip8/sabitler.hpp"
#include "chip8/uyumluluk.hpp"
#include "platform/renkler.hpp"

#include <string>

namespace chip8 {

// Komut satırından okunan ayarlar
struct Secenekler {
    std::string romYolu;
    int olcek = 12;                        // pencere = 64x32 * olcek
    int komutHizi = VARSAYILAN_KOMUT_HIZI; // saniyedeki komut sayısı
    Uyumluluk uyumluluk = Uyumluluk::cosmac();
    std::string profilAdi = "cosmac";
    Renkler renkler;
    bool adimAdim = false;  // duraklatılmış başlar, N ile tek adım
    bool tersDerle = false; // pencere açmadan ROM'u konsola ters derler
    bool yardim = false;
    bool surum = false;
};

// Hatalı kullanımda std::invalid_argument fırlatır
Secenekler secenekleriOku(int argc, char* argv[]);

void yardimYazdir();

} // namespace chip8
