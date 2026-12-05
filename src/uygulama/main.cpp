// SDL'in kendi main() sarmalayıcısını kullanmıyoruz
#define SDL_MAIN_HANDLED
#include <SDL.h>

#include "chip8/makine.hpp"
#include "chip8/sabitler.hpp"

#include <exception>
#include <iostream>
#include <string>

// Ekran tamponunu konsola '#' (açık) ve ' ' (kapalı) olarak çizer
static void ekraniYazdir(const chip8::Makine& makine)
{
    const auto& ekran = makine.ekran();
    std::cout << '+' << std::string(chip8::EKRAN_GENISLIK, '-') << "+\n";
    for (std::size_t y = 0; y < chip8::EKRAN_YUKSEKLIK; ++y) {
        std::cout << '|';
        for (std::size_t x = 0; x < chip8::EKRAN_GENISLIK; ++x) {
            std::cout << (ekran[y * chip8::EKRAN_GENISLIK + x] ? '#' : ' ');
        }
        std::cout << "|\n";
    }
    std::cout << '+' << std::string(chip8::EKRAN_GENISLIK, '-') << "+\n";
}

int main(int argc, char* argv[])
{
    SDL_SetMainReady();

    SDL_version surum;
    SDL_GetVersion(&surum);
    std::cout << "CHIP-8 Emulatoru v0.1.0 (SDL " << int(surum.major) << "." << int(surum.minor)
              << "." << int(surum.patch) << ")\n";

    if (argc < 2) {
        std::cout << "Kullanim: chip8 <rom_dosyasi> [adim_sayisi]\n";
        return 1;
    }

    chip8::Makine makine;
    try {
        makine.romYukle(argv[1]);
    } catch (const std::exception& hata) {
        std::cerr << "Hata: " << hata.what() << "\n";
        return 1;
    }

    // Grafik arayüz gelene kadar ROM belirli sayıda adım çalıştırılıp ekran konsola basılır
    int adimSayisi = argc >= 3 ? std::stoi(argv[2]) : 1000;

    // Zamanlayıcılar 60 Hz, işlemci saniyede ~700 komut: her ~11 komutta bir tık
    const int tikBasinaKomut = chip8::VARSAYILAN_KOMUT_HIZI / chip8::ZAMANLAYICI_FREKANSI;
    for (int i = 0; i < adimSayisi; ++i) {
        makine.adim();
        if ((i + 1) % tikBasinaKomut == 0) {
            makine.zamanlayicilariGuncelle();
        }
    }

    std::cout << "ROM: " << argv[1] << " (" << makine.romBoyutu() << " bayt), " << adimSayisi
              << " adim calistirildi\n";
    ekraniYazdir(makine);
    return 0;
}
