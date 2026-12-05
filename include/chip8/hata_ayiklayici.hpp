#pragma once

#include "chip8/makine.hpp"

#include <string>

namespace chip8 {

// İşlemci durumunu okunabilir, çok satırlı bir metin olarak verir:
//   PC=0x20A  I=0x050  SP=1  DT=00  ST=00
//   V0=0C V1=18 ... V7=00
//   V8=00 ...       VF=00
//   Yigin: 0x202
//   Siradaki: 0x20A  6008  LD V0, 0x08
std::string durumDokumu(const Makine& makine);

} // namespace chip8
