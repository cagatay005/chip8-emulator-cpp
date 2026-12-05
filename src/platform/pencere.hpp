#pragma once

#include "chip8/makine.hpp"
#include "chip8/sabitler.hpp"

#include <array>
#include <cstdint>
#include <string>

struct SDL_Window;
struct SDL_Renderer;
struct SDL_Texture;

namespace chip8 {

// SDL penceresi ve çizicisi. Kurucu açar, yıkıcı kapatır (RAII).
class Pencere {
  public:
    Pencere(const std::string& baslik, int olcek);
    ~Pencere();

    Pencere(const Pencere&) = delete;
    Pencere& operator=(const Pencere&) = delete;

    // Bekleyen SDL olaylarını işler: kapatma, ESC ve CHIP-8 tuşları
    void olaylariIsle(Makine& makine);
    bool kapatildiMi() const { return kapatildi_; }

    // CHIP-8 ekran tamponunu pencereye çizer.
    // tamponuGuncelle false ise doku değiştirilmez, son görüntü tekrar basılır.
    void ciz(const std::array<std::uint8_t, PIKSEL_SAYISI>& ekran, bool tamponuGuncelle);

  private:
    SDL_Window* pencere_ = nullptr;
    SDL_Renderer* cizici_ = nullptr;
    SDL_Texture* doku_ = nullptr;

    // Her piksel için 32 bit renk (ARGB)
    std::array<std::uint32_t, PIKSEL_SAYISI> renkTamponu_{};
    bool kapatildi_ = false;
};

} // namespace chip8
