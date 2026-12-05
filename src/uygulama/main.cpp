// SDL'in kendi main() sarmalayıcısını kullanmıyoruz
#define SDL_MAIN_HANDLED
#include <SDL.h>

#include "chip8/makine.hpp"
#include "chip8/sabitler.hpp"
#include "platform/pencere.hpp"
#include "uygulama/emulator.hpp"

#include <exception>
#include <iostream>

int main(int argc, char* argv[])
{
    SDL_SetMainReady();

    // SDL zamanlayıcısı Windows'ta uyku hassasiyetini 1 ms'ye çeker
    SDL_Init(SDL_INIT_TIMER);
    std::cout << "CHIP-8 Emulatoru v0.1.0\n";

    if (argc < 2) {
        std::cout << "Kullanim: chip8 <rom_dosyasi>\n";
        return 1;
    }

    try {
        chip8::Makine makine;
        makine.romYukle(argv[1]);

        chip8::Pencere pencere("CHIP-8", 12);

        chip8::Emulator emulator(makine, pencere, chip8::VARSAYILAN_KOMUT_HIZI);
        emulator.calistir();
    } catch (const std::exception& hata) {
        std::cerr << "Hata: " << hata.what() << "\n";
        SDL_Quit();
        return 1;
    }

    SDL_Quit();
    return 0;
}
