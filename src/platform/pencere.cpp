#include "platform/pencere.hpp"

#include "chip8/sabitler.hpp"

#include <SDL.h>

#include <stdexcept>

namespace chip8 {

static std::runtime_error sdlHatasi(const std::string& mesaj)
{
    return std::runtime_error(mesaj + ": " + SDL_GetError());
}

Pencere::Pencere(const std::string& baslik, int olcek)
{
    if (SDL_InitSubSystem(SDL_INIT_VIDEO) != 0) {
        throw sdlHatasi("SDL video baslatilamadi");
    }

    int genislik = static_cast<int>(EKRAN_GENISLIK) * olcek;
    int yukseklik = static_cast<int>(EKRAN_YUKSEKLIK) * olcek;

    pencere_ = SDL_CreateWindow(baslik.c_str(), SDL_WINDOWPOS_CENTERED, SDL_WINDOWPOS_CENTERED,
                                genislik, yukseklik, SDL_WINDOW_SHOWN | SDL_WINDOW_RESIZABLE);
    if (!pencere_) {
        SDL_QuitSubSystem(SDL_INIT_VIDEO);
        throw sdlHatasi("Pencere olusturulamadi");
    }

    // Önce ekran kartı hızlandırmalı çizici denenir, olmazsa yazılım çizicisi
    cizici_ = SDL_CreateRenderer(pencere_, -1, SDL_RENDERER_ACCELERATED);
    if (!cizici_) {
        cizici_ = SDL_CreateRenderer(pencere_, -1, SDL_RENDERER_SOFTWARE);
    }
    if (!cizici_) {
        SDL_DestroyWindow(pencere_);
        SDL_QuitSubSystem(SDL_INIT_VIDEO);
        throw sdlHatasi("Cizici olusturulamadi");
    }

    // Çizim hep 64x32 mantıksal boyutta yapılır, SDL pencereye göre ölçekler
    SDL_RenderSetLogicalSize(cizici_, static_cast<int>(EKRAN_GENISLIK),
                             static_cast<int>(EKRAN_YUKSEKLIK));
}

Pencere::~Pencere()
{
    SDL_DestroyRenderer(cizici_);
    SDL_DestroyWindow(pencere_);
    SDL_QuitSubSystem(SDL_INIT_VIDEO);
}

void Pencere::olaylariIsle()
{
    SDL_Event olay;
    while (SDL_PollEvent(&olay)) {
        if (olay.type == SDL_QUIT) {
            kapatildi_ = true;
        } else if (olay.type == SDL_KEYDOWN && olay.key.keysym.scancode == SDL_SCANCODE_ESCAPE) {
            kapatildi_ = true;
        }
    }
}

void Pencere::goster()
{
    SDL_SetRenderDrawColor(cizici_, 0x10, 0x10, 0x10, 0xFF);
    SDL_RenderClear(cizici_);
    SDL_RenderPresent(cizici_);
}

} // namespace chip8
