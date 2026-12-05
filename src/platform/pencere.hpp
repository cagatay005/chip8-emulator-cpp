#pragma once

#include "chip8/makine.hpp"
#include "chip8/sabitler.hpp"
#include "platform/renkler.hpp"

#include <array>
#include <cstdint>
#include <string>
#include <vector>

struct SDL_Window;
struct SDL_Renderer;
struct SDL_Texture;

namespace chip8 {

// Emülatörü yöneten kısayol tuşları
enum class Kisayol {
    Duraklat,    // P
    Sifirla,     // F1
    Hizlandir,   // Numpad + veya Page Up
    Yavaslat,    // Numpad - veya Page Down
    AdimAt,      // N: duraklatılmışken tek komut çalıştırır
    HizliKaydet, // F5
    HizliYukle,  // F9
};

// SDL penceresi ve çizicisi. Kurucu açar, yıkıcı kapatır (RAII).
class Pencere {
  public:
    Pencere(const std::string& baslik, int olcek, const Renkler& renkler = Renkler{});
    ~Pencere();

    Pencere(const Pencere&) = delete;
    Pencere& operator=(const Pencere&) = delete;

    // Bekleyen SDL olaylarını işler: kapatma, ESC ve CHIP-8 tuşları.
    // Basılan kısayolları döndürür.
    std::vector<Kisayol> olaylariIsle(Makine& makine);
    bool kapatildiMi() const { return kapatildi_; }

    void basligiAyarla(const std::string& baslik);

    // Pencereye dosya sürüklenip bırakıldıysa yolunu döndürür ve sıfırlar, yoksa boş döner
    std::string birakilanDosyayiAl();

    // CHIP-8 ekran tamponunu pencereye çizer.
    // tamponuGuncelle false ise doku değiştirilmez, son görüntü tekrar basılır.
    void ciz(const std::array<std::uint8_t, PIKSEL_SAYISI>& ekran, bool tamponuGuncelle);

  private:
    SDL_Window* pencere_ = nullptr;
    SDL_Renderer* cizici_ = nullptr;
    SDL_Texture* doku_ = nullptr;

    Renkler renkler_;

    // Her piksel için 32 bit renk (ARGB)
    std::array<std::uint32_t, PIKSEL_SAYISI> renkTamponu_{};
    bool kapatildi_ = false;
    std::string birakilanDosya_;
};

} // namespace chip8
