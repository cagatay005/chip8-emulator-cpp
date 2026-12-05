#pragma once

#include "chip8/komut.hpp"

#include <cstdint>
#include <ostream>
#include <string>
#include <vector>

namespace chip8 {

// Bir komutu okunabilir assembly karşılığına çevirir.
// Örnek: 0xA22A -> "LD I, 0x22A",  0xD125 -> "DRW V1, V2, 5"
// Tanınmayan komutlar ham veri olarak gösterilir: ".DW 0xXXXX"
std::string tersDerle(Komut komut);

// Adres ve ham baytlarla birlikte tek satır üretir.
// Örnek: "0x200  A22A  LD I, 0x22A"
std::string tersDerlenmisSatir(std::uint16_t adres, Komut komut);

// ROM'un tamamını 0x200'den başlayarak satır satır yazdırır
void romuTersDerle(const std::vector<std::uint8_t>& rom, std::ostream& cikti);

} // namespace chip8
