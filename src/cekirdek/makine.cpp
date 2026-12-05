#include "chip8/makine.hpp"
#include "chip8/yazitipi.hpp"

#include <algorithm>

namespace chip8 {

Makine::Makine()
{
    sifirla();
}

void Makine::sifirla()
{
    bellek_.fill(0);
    yazmaclar_.fill(0);
    yigin_.fill(0);
    ekran_.fill(0);

    indeks_ = 0;
    programSayaci_ = PROGRAM_BASLANGIC;
    yiginIsaretcisi_ = 0;
    gecikmeZamanlayici_ = 0;
    sesZamanlayici_ = 0;

    // Yazı tipi 0x050 adresinden itibaren belleğe kopyalanır
    std::copy(YAZITIPI.begin(), YAZITIPI.end(), bellek_.begin() + YAZITIPI_BASLANGIC);
}

std::uint8_t Makine::yazmac(std::size_t numara) const
{
    return yazmaclar_[numara & 0xF];
}

// Adres 12 bit olduğu için 4096'yı aşan kısım sarılır
std::uint8_t Makine::bellekOku(std::uint16_t adres) const
{
    return bellek_[adres & 0x0FFF];
}

} // namespace chip8
