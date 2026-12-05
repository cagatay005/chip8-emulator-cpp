#include "uygulama/emulator.hpp"

#include "chip8/sabitler.hpp"

#include <SDL.h>

#include <algorithm>
#include <iostream>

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
    for (Kisayol kisayol : pencere_.olaylariIsle(makine_)) {
        kisayoluUygula(kisayol);
    }

    if (duraklatildi_) {
        ses_.calsin(false);
        pencere_.ciz(makine_.ekran(), false);
        return;
    }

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

void Emulator::kisayoluUygula(Kisayol kisayol)
{
    switch (kisayol) {
    case Kisayol::Duraklat:
        duraklatildi_ = !duraklatildi_;
        std::cout << (duraklatildi_ ? "Duraklatildi\n" : "Devam ediliyor\n");
        break;
    case Kisayol::Sifirla:
        makine_.yenidenBaslat();
        komutBirikimi_ = 0;
        std::cout << "ROM yeniden baslatildi\n";
        break;
    case Kisayol::Hizlandir:
        komutHizi_ = std::min(komutHizi_ + 100, 5000);
        std::cout << "Hiz: " << komutHizi_ << " komut/sn\n";
        break;
    case Kisayol::Yavaslat:
        komutHizi_ = std::max(komutHizi_ - 100, 100);
        std::cout << "Hiz: " << komutHizi_ << " komut/sn\n";
        break;
    }
}

} // namespace chip8
