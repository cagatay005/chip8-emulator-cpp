#pragma once

#include <cstddef>
#include <cstdint>

namespace chip8 {

// Bellek düzeni
inline constexpr std::size_t BELLEK_BOYUTU = 4096;
inline constexpr std::uint16_t PROGRAM_BASLANGIC = 0x200;
inline constexpr std::size_t MAKS_ROM_BOYUTU = BELLEK_BOYUTU - PROGRAM_BASLANGIC;

// Yazı tipi (0-F karakterleri) yorumlayıcı alanında tutulur
inline constexpr std::uint16_t YAZITIPI_BASLANGIC = 0x050;
inline constexpr std::size_t YAZITIPI_KARAKTER_BOYUTU = 5;
inline constexpr std::size_t YAZITIPI_KARAKTER_SAYISI = 16;

inline constexpr std::size_t YAZMAC_SAYISI = 16;
inline constexpr std::size_t YIGIN_DERINLIGI = 16;
inline constexpr std::size_t TUS_SAYISI = 16;

// Ekran 64x32 piksel, her piksel ya açık ya kapalı
inline constexpr std::size_t EKRAN_GENISLIK = 64;
inline constexpr std::size_t EKRAN_YUKSEKLIK = 32;
inline constexpr std::size_t PIKSEL_SAYISI = EKRAN_GENISLIK * EKRAN_YUKSEKLIK;

// Zamanlama
inline constexpr int ZAMANLAYICI_FREKANSI = 60;
inline constexpr int VARSAYILAN_KOMUT_HIZI = 700; // saniyedeki komut sayısı

} // namespace chip8
