#pragma once

#include <cstdint>

namespace chip8 {

// 16 bitlik bir CHIP-8 komutu ve alanları
//
//   ham   = 0xDXYN
//   grup  = D       (en üst 4 bit, komut ailesi)
//   x     = X       (ikinci 4 bit, yazmaç numarası)
//   y     = Y       (üçüncü 4 bit, yazmaç numarası)
//   n     = N       (en alt 4 bit)
//   nn    = YN      (en alt 8 bit, sabit sayı)
//   nnn   = XYN     (en alt 12 bit, bellek adresi)
struct Komut {
    std::uint16_t ham = 0;

    constexpr std::uint8_t grup() const { return static_cast<std::uint8_t>((ham >> 12) & 0xF); }
    constexpr std::uint8_t x() const { return static_cast<std::uint8_t>((ham >> 8) & 0xF); }
    constexpr std::uint8_t y() const { return static_cast<std::uint8_t>((ham >> 4) & 0xF); }
    constexpr std::uint8_t n() const { return static_cast<std::uint8_t>(ham & 0xF); }
    constexpr std::uint8_t nn() const { return static_cast<std::uint8_t>(ham & 0xFF); }
    constexpr std::uint16_t nnn() const { return static_cast<std::uint16_t>(ham & 0x0FFF); }
};

// İki bayttan komut oluşturur (CHIP-8 big-endian: önce yüksek bayt)
constexpr Komut komutOlustur(std::uint8_t yuksek, std::uint8_t dusuk)
{
    return Komut{static_cast<std::uint16_t>((yuksek << 8) | dusuk)};
}

// Derleme anında kendi kendini kontrol
static_assert(Komut{0xD12F}.grup() == 0xD);
static_assert(Komut{0xD12F}.x() == 0x1);
static_assert(Komut{0xD12F}.y() == 0x2);
static_assert(Komut{0xD12F}.n() == 0xF);
static_assert(Komut{0xD12F}.nn() == 0x2F);
static_assert(Komut{0xD12F}.nnn() == 0x12F);
static_assert(komutOlustur(0xA2, 0x2A).ham == 0xA22A);

} // namespace chip8
