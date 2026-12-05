#pragma once

#include <string>

struct SDL_Window;
struct SDL_Renderer;

namespace chip8 {

// SDL penceresi ve çizicisi. Kurucu açar, yıkıcı kapatır (RAII).
class Pencere {
  public:
    Pencere(const std::string& baslik, int olcek);
    ~Pencere();

    Pencere(const Pencere&) = delete;
    Pencere& operator=(const Pencere&) = delete;

    // Bekleyen SDL olaylarını işler (kapatma, ESC)
    void olaylariIsle();
    bool kapatildiMi() const { return kapatildi_; }

    // Bir kareyi ekrana basar
    void goster();

  private:
    SDL_Window* pencere_ = nullptr;
    SDL_Renderer* cizici_ = nullptr;
    bool kapatildi_ = false;
};

} // namespace chip8
