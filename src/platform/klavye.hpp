#pragma once

#include <SDL.h>

namespace chip8 {

// PC klavyesindeki tuşu CHIP-8 tuş takımına çevirir, karşılığı yoksa -1 döner.
//
//   CHIP-8 tuş takımı      PC klavyesi
//   1 2 3 C                1 2 3 4
//   4 5 6 D                Q W E R
//   7 8 9 E                A S D F
//   A 0 B F                Z X C V
//
// Scancode kullanıldığı için klavye dilinden (Türkçe Q, F, İngilizce) bağımsız çalışır.
int chip8Tusu(SDL_Scancode tarama);

} // namespace chip8
