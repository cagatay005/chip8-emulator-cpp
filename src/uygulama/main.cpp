// SDL'in kendi main() sarmalayıcısını kullanmıyoruz
#define SDL_MAIN_HANDLED
#include <SDL.h>

#include "chip8/makine.hpp"
#include "chip8/sabitler.hpp"
#include "platform/pencere.hpp"

#include <exception>
#include <iostream>

int main(int argc, char* argv[])
{
    SDL_SetMainReady();
    std::cout << "CHIP-8 Emulatoru v0.1.0\n";

    if (argc < 2) {
        std::cout << "Kullanim: chip8 <rom_dosyasi>\n";
        return 1;
    }

    try {
        chip8::Makine makine;
        makine.romYukle(argv[1]);

        chip8::Pencere pencere("CHIP-8", 12);

        // Geçici döngü: her karede ~11 komut + 1 zamanlayıcı tıkı, yaklaşık 60 kare/sn
        const int kareBasinaKomut = chip8::VARSAYILAN_KOMUT_HIZI / chip8::ZAMANLAYICI_FREKANSI;
        while (!pencere.kapatildiMi()) {
            pencere.olaylariIsle(makine);
            for (int i = 0; i < kareBasinaKomut; ++i) {
                makine.adim();
            }
            makine.zamanlayicilariGuncelle();
            pencere.ciz(makine.ekran(), makine.ekranDegistiMi());
            makine.ekranCizildi();
            SDL_Delay(16);
        }
    } catch (const std::exception& hata) {
        std::cerr << "Hata: " << hata.what() << "\n";
        SDL_Quit();
        return 1;
    }

    SDL_Quit();
    return 0;
}
