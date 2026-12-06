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
#include <iostream>
#include <stdexcept>

#ifndef CHIP8_SURUM
#define CHIP8_SURUM "bilinmiyor"
#endif

int main(int argc, char* argv[])
{
    SDL_SetMainReady();

    // SDL zamanlayıcısı Windows'ta uyku hassasiyetini 1 ms'ye çeker
    SDL_Init(SDL_INIT_TIMER);

    chip8::Secenekler secenekler;
    try {
        secenekler = chip8::secenekleriOku(argc, argv);
    } catch (const std::invalid_argument& hata) {
        std::cerr << "Hata: " << hata.what() << "\n\n";
        chip8::yardimYazdir();
        return 1;
    }

    if (secenekler.surum) {
        std::cout << "CHIP-8 Emulatoru v" CHIP8_SURUM "\n";
        SDL_version sdl;
        SDL_GetVersion(&sdl);
        std::cout << "SDL " << int(sdl.major) << "." << int(sdl.minor) << "." << int(sdl.patch)
                  << "\n";
        return 0;
    }

    if (secenekler.yardim) {
        std::cout << "CHIP-8 Emulatoru v" CHIP8_SURUM "\n";
        chip8::yardimYazdir();
        return 0;
    }

    try {
        chip8::Makine makine;
        makine.uyumlulukAyarla(secenekler.uyumluluk);

        if (!secenekler.romYolu.empty()) {
            makine.romYukle(secenekler.romYolu);
        }

        // Ters derleme çıktısı sadece assembly satırlarından oluşur, doğrudan .asm olarak
        // kaydedilebilir
        if (secenekler.tersDerle) {
            chip8::romuTersDerle(makine.rom(), std::cout);
            SDL_Quit();
            return 0;
        }

        std::cout << "CHIP-8 Emulatoru v" CHIP8_SURUM "\n";
        if (!secenekler.romYolu.empty()) {
            std::cout << "ROM: " << secenekler.romYolu << " (" << makine.romBoyutu()
                      << " bayt), profil: " << secenekler.profilAdi
                      << ", hiz: " << secenekler.komutHizi << " komut/sn\n";
        }

        chip8::Pencere pencere("CHIP-8", secenekler.olcek, secenekler.renkler);

        chip8::Ses ses;

        chip8::Emulator emulator(makine, pencere, ses, secenekler.komutHizi);
        emulator.bilgiAyarla(secenekler.romYolu, secenekler.profilAdi);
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
