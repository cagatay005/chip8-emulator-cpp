#include "platform/pencere.hpp"

#include "chip8/sabitler.hpp"
#include "platform/klavye.hpp"

#include <SDL.h>

#include <stdexcept>

namespace chip8 {

static std::runtime_error sdlHatasi(const std::string& mesaj)
{
    return std::runtime_error(mesaj + ": " + SDL_GetError());
}

Pencere::Pencere(const std::string& baslik, int olcek, const Renkler& renkler) : renkler_(renkler)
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

    // Ekran tamponu her karede bu dokuya kopyalanıp pencereye gerilir
    doku_ = SDL_CreateTexture(cizici_, SDL_PIXELFORMAT_ARGB8888, SDL_TEXTUREACCESS_STREAMING,
                              static_cast<int>(EKRAN_GENISLIK), static_cast<int>(EKRAN_YUKSEKLIK));
    if (!doku_) {
        SDL_DestroyRenderer(cizici_);
        SDL_DestroyWindow(pencere_);
        SDL_QuitSubSystem(SDL_INIT_VIDEO);
        throw sdlHatasi("Doku olusturulamadi");
    }
    renkTamponu_.fill(renkler_.kapali);
}

Pencere::~Pencere()
{
    SDL_DestroyTexture(doku_);
    SDL_DestroyRenderer(cizici_);
    SDL_DestroyWindow(pencere_);
    SDL_QuitSubSystem(SDL_INIT_VIDEO);
}

// Kısayol tuşu ise karşılığını döndürür
static bool kisayolMu(SDL_Scancode tarama, Kisayol& kisayol)
{
    switch (tarama) {
    case SDL_SCANCODE_P: kisayol = Kisayol::Duraklat; return true;
    case SDL_SCANCODE_F1: kisayol = Kisayol::Sifirla; return true;
    case SDL_SCANCODE_N: kisayol = Kisayol::AdimAt; return true;
    case SDL_SCANCODE_F5: kisayol = Kisayol::HizliKaydet; return true;
    case SDL_SCANCODE_F9: kisayol = Kisayol::HizliYukle; return true;
    case SDL_SCANCODE_KP_PLUS:
    case SDL_SCANCODE_PAGEUP: kisayol = Kisayol::Hizlandir; return true;
    case SDL_SCANCODE_KP_MINUS:
    case SDL_SCANCODE_PAGEDOWN: kisayol = Kisayol::Yavaslat; return true;
    default: return false;
    }
}

std::vector<Kisayol> Pencere::olaylariIsle(Makine& makine)
{
    std::vector<Kisayol> kisayollar;
    SDL_Event olay;
    while (SDL_PollEvent(&olay)) {
        if (olay.type == SDL_QUIT) {
            kapatildi_ = true;
            continue;
        }
        if (olay.type == SDL_DROPFILE) {
            // SDL dosya yolunu kendi ayırdığı bellekte verir, kopyalayıp serbest bırakıyoruz
            birakilanDosya_ = olay.drop.file;
            SDL_free(olay.drop.file);
            continue;
        }
        if (olay.type != SDL_KEYDOWN && olay.type != SDL_KEYUP) {
            continue;
        }

        SDL_Scancode tarama = olay.key.keysym.scancode;
        if (tarama == SDL_SCANCODE_ESCAPE) {
            kapatildi_ = true;
            continue;
        }

        Kisayol kisayol{};
        if (kisayolMu(tarama, kisayol)) {
            // Tuş basılı tutulunca gelen tekrar olayları sayılmaz
            if (olay.type == SDL_KEYDOWN && olay.key.repeat == 0) {
                kisayollar.push_back(kisayol);
            }
            continue;
        }

        int tus = chip8Tusu(tarama);
        if (tus < 0) {
            continue;
        }
        if (olay.type == SDL_KEYDOWN) {
            makine.tusBas(static_cast<std::uint8_t>(tus));
        } else {
            makine.tusBirak(static_cast<std::uint8_t>(tus));
        }
    }
    return kisayollar;
}

void Pencere::basligiAyarla(const std::string& baslik)
{
    SDL_SetWindowTitle(pencere_, baslik.c_str());
}

std::string Pencere::birakilanDosyayiAl()
{
    std::string dosya;
    dosya.swap(birakilanDosya_);
    return dosya;
}

void Pencere::ciz(const std::array<std::uint8_t, PIKSEL_SAYISI>& ekran, bool tamponuGuncelle)
{
    if (tamponuGuncelle) {
        for (std::size_t i = 0; i < PIKSEL_SAYISI; ++i) {
            renkTamponu_[i] = ekran[i] ? renkler_.acik : renkler_.kapali;
        }
        int satirBaytSayisi = static_cast<int>(EKRAN_GENISLIK * sizeof(std::uint32_t));
        SDL_UpdateTexture(doku_, nullptr, renkTamponu_.data(), satirBaytSayisi);
    }

    SDL_SetRenderDrawColor(cizici_, 0, 0, 0, 0xFF);
    SDL_RenderClear(cizici_);
    SDL_RenderCopy(cizici_, doku_, nullptr, nullptr);
    SDL_RenderPresent(cizici_);
}

} // namespace chip8
