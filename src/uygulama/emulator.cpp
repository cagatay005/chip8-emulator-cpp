#include "uygulama/emulator.hpp"

#include "chip8/sabitler.hpp"

#include <SDL.h>

namespace chip8 {

Emulator::Emulator(Makine& makine, Pencere& pencere, Ses& ses, int komutHizi)
    : makine_(makine), pencere_(pencere), ses_(ses), komutHizi_(komutHizi)
{
}

// Sabit adımlı döngü: her kare 1/60 saniye.
// Bir karede komutHizi / 60 komut çalışır ve zamanlayıcılar bir kez azalır.
void Emulator::calistir()
{
    const Uint64 frekans = SDL_GetPerformanceFrequency();
    const Uint64 kareSuresi = frekans / ZAMANLAYICI_FREKANSI;
    Uint64 sonrakiKare = SDL_GetPerformanceCounter();

    while (!pencere_.kapatildiMi()) {
        kareIsle();

        sonrakiKare += kareSuresi;
        Uint64 simdi = SDL_GetPerformanceCounter();

        if (simdi < sonrakiKare) {
            // Sonraki kareye kadar bekle (milisaniye hassasiyetinde)
            Uint64 kalanMs = (sonrakiKare - simdi) * 1000 / frekans;
            SDL_Delay(static_cast<Uint32>(kalanMs));
        } else if (simdi - sonrakiKare > frekans / 10) {
            // 100 ms'den fazla geride kaldıysak (ör. pencere sürüklendi) yetişmeye çalışma
            sonrakiKare = simdi;
        }
    }
}

void Emulator::kareIsle()
{
    pencere_.olaylariIsle(makine_);

    komutBirikimi_ += static_cast<double>(komutHizi_) / ZAMANLAYICI_FREKANSI;
    while (komutBirikimi_ >= 1.0) {
        makine_.adim();
        komutBirikimi_ -= 1.0;
    }

    makine_.zamanlayicilariGuncelle();
    ses_.calsin(makine_.sesCaliyor());

    pencere_.ciz(makine_.ekran(), makine_.ekranDegistiMi());
    makine_.ekranCizildi();
}

} // namespace chip8
