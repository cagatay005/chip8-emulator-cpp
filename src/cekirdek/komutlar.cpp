#include "chip8/makine.hpp"

namespace chip8 {

// Ana atlama tablosu (0x0 - 0xF)
// Henüz yazılmamış komut grupları bilinmeyenKomut'a gider.
const std::array<Makine::KomutIsleyici, 16> Makine::ANA_TABLO = {
    &Makine::bilinmeyenKomut, // 0___
    &Makine::bilinmeyenKomut, // 1NNN
    &Makine::bilinmeyenKomut, // 2NNN
    &Makine::bilinmeyenKomut, // 3XNN
    &Makine::bilinmeyenKomut, // 4XNN
    &Makine::bilinmeyenKomut, // 5XY0
    &Makine::bilinmeyenKomut, // 6XNN
    &Makine::bilinmeyenKomut, // 7XNN
    &Makine::bilinmeyenKomut, // 8XYN
    &Makine::bilinmeyenKomut, // 9XY0
    &Makine::bilinmeyenKomut, // ANNN
    &Makine::bilinmeyenKomut, // BNNN
    &Makine::bilinmeyenKomut, // CXNN
    &Makine::bilinmeyenKomut, // DXYN
    &Makine::bilinmeyenKomut, // EX__
    &Makine::bilinmeyenKomut, // FX__
};

// Tanınmayan komut: şimdilik yok sayılır
void Makine::bilinmeyenKomut(Komut komut)
{
    (void)komut;
}

} // namespace chip8
