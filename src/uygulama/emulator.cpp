#include "uygulama/emulator.hpp"

#include "chip8/hata_ayiklayici.hpp"
#include "chip8/sabitler.hpp"

#include <SDL.h>

#include <algorithm>
#include <exception>
#include <filesystem>
#include <iostream>

namespace chip8 {

Emulator::Emulator(Makine& makine, Pencere& pencere, Ses& ses, int komutHizi)
    : makine_(makine), pencere_(pencere), ses_(ses), komutHizi_(komutHizi)
{
}

void Emulator::bilgiAyarla(const std::string& romYolu, const std::string& profilAdi)
{
    romYolu_ = romYolu;
    romAdi_ = std::filesystem::path(romYolu).filename().string();
    profilAdi_ = profilAdi;
    basligiGuncelle();
}

// Örnek: "CHIP-8 | pong.ch8 | cosmac | 700 komut/sn | 60 FPS | DURAKLATILDI"
void Emulator::basligiGuncelle()
{
    std::string baslik = "CHIP-8";
    if (makine_.romBoyutu() == 0) {
        pencere_.basligiAyarla(baslik + " | ROM dosyasini pencereye surukleyin");
        return;
    }
    if (!romAdi_.empty()) {
        baslik += " | " + romAdi_;
    }
    if (!profilAdi_.empty()) {
        baslik += " | " + profilAdi_;
    }
    baslik += " | " + std::to_string(komutHizi_) + " komut/sn";
    baslik += " | " + std::to_string(fps_) + " FPS";

    if (makine_.hataVar()) {
        baslik += " | HATA";
    } else if (duraklatildi_) {
        baslik += " | DURAKLATILDI";
    }
    pencere_.basligiAyarla(baslik);
}

void Emulator::duraklatilmisBasla()
{
    duraklatildi_ = true;
    basligiGuncelle();
    std::cout << "Hata ayiklama modu: N = tek adim, P = devam\n" << durumDokumu(makine_);
}

// Sabit adımlı döngü: her kare 1/60 saniye.
// Bir karede komutHizi / 60 komut çalışır ve zamanlayıcılar bir kez azalır.
void Emulator::calistir()
{
    const Uint64 frekans = SDL_GetPerformanceFrequency();
    const Uint64 kareSuresi = frekans / ZAMANLAYICI_FREKANSI;
    Uint64 sonrakiKare = SDL_GetPerformanceCounter();

    // FPS her saniye ölçülür ve başlığa yazılır
    Uint64 olcumBaslangici = sonrakiKare;
    Uint64 kareSayaci = 0;

    while (!pencere_.kapatildiMi()) {
        kareIsle();

        ++kareSayaci;
        Uint64 gecen = SDL_GetPerformanceCounter() - olcumBaslangici;
        if (gecen >= frekans) {
            fps_ = static_cast<int>((kareSayaci * frekans + gecen / 2) / gecen); // yuvarlanmış
            kareSayaci = 0;
            olcumBaslangici += gecen;
            basligiGuncelle();
        }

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
        basligiGuncelle();
    }

    std::string birakilan = pencere_.birakilanDosyayiAl();
    if (!birakilan.empty()) {
        birakilanRomuYukle(birakilan);
    }

    // Henüz ROM yoksa sadece boş ekran çizilir
    if (makine_.romBoyutu() == 0) {
        pencere_.ciz(makine_.ekran(), makine_.ekranDegistiMi());
        makine_.ekranCizildi();
        return;
    }

    if (duraklatildi_) {
        // Adım atılınca ekran değişmiş olabilir
        ses_.calsin(false);
        pencere_.ciz(makine_.ekran(), makine_.ekranDegistiMi());
        makine_.ekranCizildi();
        return;
    }

    komutBirikimi_ += static_cast<double>(komutHizi_) / ZAMANLAYICI_FREKANSI;
    while (komutBirikimi_ >= 1.0) {
        makine_.adim();
        komutBirikimi_ -= 1.0;
    }

    makine_.zamanlayicilariGuncelle();
    ses_.calsin(makine_.sesCaliyor());

    // Hata olursa bir kez bildir ve duraklat; F1 ile ROM yeniden başlatılabilir
    if (makine_.hataVar() && !hataBildirildi_) {
        hataBildirildi_ = true;
        duraklatildi_ = true;
        ses_.calsin(false);
        std::cerr << "HATA " << makine_.hataMesaji() << "\n"
                  << durumDokumu(makine_) << "F1 = yeniden baslat, ESC = cikis\n";
        basligiGuncelle();
    }

    pencere_.ciz(makine_.ekran(), makine_.ekranDegistiMi());
    makine_.ekranCizildi();
}

void Emulator::birakilanRomuYukle(const std::string& yol)
{
    try {
        makine_.romYukle(yol);
    } catch (const std::exception& hata) {
        std::cerr << "Hata: " << hata.what() << "\n";
        return;
    }

    romYolu_ = yol;
    romAdi_ = std::filesystem::path(yol).filename().string();
    komutBirikimi_ = 0;
    duraklatildi_ = false;
    hataBildirildi_ = false;
    ses_.calsin(false);
    std::cout << "ROM yuklendi: " << romAdi_ << " (" << makine_.romBoyutu() << " bayt)\n";
    basligiGuncelle();
}

// Kayıt ROM'un yanına aynı adla yazılır: oyunlar/pong.ch8 -> oyunlar/pong.c8s
std::string Emulator::kayitDosyasi() const
{
    return std::filesystem::path(romYolu_).replace_extension(".c8s").string();
}

void Emulator::hizliKaydet()
{
    if (makine_.romBoyutu() == 0 || romYolu_.empty()) {
        return;
    }
    try {
        makine_.durumuDosyayaKaydet(kayitDosyasi());
        std::cout << "Durum kaydedildi: " << kayitDosyasi() << "\n";
    } catch (const std::exception& hata) {
        std::cerr << "Hata: " << hata.what() << "\n";
    }
}

void Emulator::hizliYukle()
{
    if (romYolu_.empty()) {
        return;
    }
    try {
        makine_.durumuDosyadanYukle(kayitDosyasi());
    } catch (const std::exception& hata) {
        std::cerr << "Hata: " << hata.what() << "\n";
        return;
    }
    komutBirikimi_ = 0;
    hataBildirildi_ = false;
    std::cout << "Durum yuklendi: " << kayitDosyasi() << "\n";
}

void Emulator::kisayoluUygula(Kisayol kisayol)
{
    switch (kisayol) {
    case Kisayol::Duraklat:
        duraklatildi_ = !duraklatildi_;
        if (duraklatildi_) {
            std::cout << "Duraklatildi (N = tek adim)\n" << durumDokumu(makine_);
        } else {
            std::cout << "Devam ediliyor\n";
        }
        break;
    case Kisayol::AdimAt:
        // Sadece duraklatılmışken ve ROM yüklüyken çalışır
        if (duraklatildi_ && makine_.romBoyutu() > 0) {
            makine_.adim();
            std::cout << "----\n" << durumDokumu(makine_);
        }
        break;
    case Kisayol::HizliKaydet: hizliKaydet(); break;
    case Kisayol::HizliYukle: hizliYukle(); break;
    case Kisayol::Sifirla:
        makine_.yenidenBaslat();
        komutBirikimi_ = 0;
        hataBildirildi_ = false;
        duraklatildi_ = false;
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
