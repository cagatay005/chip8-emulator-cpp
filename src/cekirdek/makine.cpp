#include "chip8/makine.hpp"

namespace chip8 {

Makine::Makine() = default;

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
