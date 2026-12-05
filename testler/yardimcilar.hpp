#pragma once

#include "chip8/makine.hpp"

#include <cstdint>
#include <vector>

// Verilen baytları ROM olarak yükleyip hazır bir makine döndürür
inline chip8::Makine romlaBaslat(const std::vector<std::uint8_t>& rom)
{
    chip8::Makine makine;
    makine.rastgeleTohumAyarla(1234);
    makine.romYukle(rom);
    return makine;
}

inline void adimAt(chip8::Makine& makine, int adimSayisi)
{
    for (int i = 0; i < adimSayisi; ++i) {
        makine.adim();
    }
}
