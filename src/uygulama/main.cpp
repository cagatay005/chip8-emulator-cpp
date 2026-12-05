// SDL'in kendi main() sarmalayıcısını kullanmıyoruz
#define SDL_MAIN_HANDLED
#include <SDL.h>

#include "chip8/makine.hpp"
#include "chip8/sabitler.hpp"
#include "chip8/ters_derleyici.hpp"
#include "platform/pencere.hpp"
#include "platform/ses.hpp"
#include "uygulama/emulator.hpp"
#include "uygulama/secenekler.hpp"

#include <exception>
#include <filesystem>
#include <iostream>
#include <stdexcept>

int main(int argc, char* argv[])
{
    SDL_SetMainReady();

    // SDL zamanlayıcısı Windows'ta uyku hassasiyetini 1 ms'ye çeker
    SDL_Init(SDL_INIT_TIMER);
    std::cout << "CHIP-8 Emulatoru v0.1.0\n";

    chip8::Secenekler secenekler;
    try {
        secenekler = chip8::secenekleriOku(argc, argv);
    } catch (const std::invalid_argument& hata) {
        std::cerr << "Hata: " << hata.what() << "\n\n";
        chip8::yardimYazdir();
        return 1;
    }

    if (secenekler.yardim) {
        chip8::yardimYazdir();
        return 0;
    }

    try {
        chip8::Makine makine;
        makine.uyumlulukAyarla(secenekler.uyumluluk);

        if (!secenekler.romYolu.empty()) {
            makine.romYukle(secenekler.romYolu);
            std::cout << "ROM: " << secenekler.romYolu << " (" << makine.romBoyutu()
                      << " bayt), profil: " << secenekler.profilAdi
                      << ", hiz: " << secenekler.komutHizi << " komut/sn\n";
        }

        if (secenekler.tersDerle) {
            chip8::romuTersDerle(makine.rom(), std::cout);
            SDL_Quit();
            return 0;
        }

        chip8::Pencere pencere("CHIP-8", secenekler.olcek, secenekler.renkler);

        chip8::Ses ses;

        chip8::Emulator emulator(makine, pencere, ses, secenekler.komutHizi);
        emulator.bilgiAyarla(std::filesystem::path(secenekler.romYolu).filename().string(),
                             secenekler.profilAdi);
        if (secenekler.adimAdim) {
            emulator.duraklatilmisBasla();
        }
        emulator.calistir();
    } catch (const std::exception& hata) {
        std::cerr << "Hata: " << hata.what() << "\n";
        SDL_Quit();
        return 1;
    }

    SDL_Quit();
    return 0;
}
