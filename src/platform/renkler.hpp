#pragma once

#include <cstdint>
#include <string>

namespace chip8 {

// Piksel renkleri (ARGB, 0xAARRGGBB)
struct Renkler {
    std::uint32_t acik = 0xFFE8E6D9;   // sıcak beyaz
    std::uint32_t kapali = 0xFF141414; // koyu gri
};

// Hazır temalar: klasik, yesil, amber, mavi, gameboy
// Tema bulunamazsa false döner
bool temaBul(const std::string& ad, Renkler& renkler);

// "RRGGBB" ya da "#RRGGBB" biçimindeki rengi çözer, hatalıysa false döner
bool renkCoz(const std::string& metin, std::uint32_t& renk);

} // namespace chip8
