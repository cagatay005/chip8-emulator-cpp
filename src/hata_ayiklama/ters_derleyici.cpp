#include "chip8/ters_derleyici.hpp"

#include "chip8/sabitler.hpp"

#include <cstdarg>
#include <cstdio>

namespace chip8 {

// printf biçiminde std::string üretir
static std::string bicimle(const char* bicim, ...)
{
    char tampon[64];
    va_list argumanlar;
    va_start(argumanlar, bicim);
    std::vsnprintf(tampon, sizeof(tampon), bicim, argumanlar);
    va_end(argumanlar);
    return tampon;
}

static std::string veri(Komut komut)
{
    return bicimle(".DW 0x%04X", komut.ham);
}

static std::string grup8(Komut k)
{
    int x = k.x();
    int y = k.y();
    switch (k.n()) {
    case 0x0: return bicimle("LD V%X, V%X", x, y);
    case 0x1: return bicimle("OR V%X, V%X", x, y);
    case 0x2: return bicimle("AND V%X, V%X", x, y);
    case 0x3: return bicimle("XOR V%X, V%X", x, y);
    case 0x4: return bicimle("ADD V%X, V%X", x, y);
    case 0x5: return bicimle("SUB V%X, V%X", x, y);
    case 0x6: return bicimle("SHR V%X, V%X", x, y);
    case 0x7: return bicimle("SUBN V%X, V%X", x, y);
    case 0xE: return bicimle("SHL V%X, V%X", x, y);
    default: return veri(k);
    }
}

static std::string grupF(Komut k)
{
    int x = k.x();
    switch (k.nn()) {
    case 0x07: return bicimle("LD V%X, DT", x);
    case 0x0A: return bicimle("LD V%X, K", x);
    case 0x15: return bicimle("LD DT, V%X", x);
    case 0x18: return bicimle("LD ST, V%X", x);
    case 0x1E: return bicimle("ADD I, V%X", x);
    case 0x29: return bicimle("LD F, V%X", x);
    case 0x33: return bicimle("LD B, V%X", x);
    case 0x55: return bicimle("LD [I], V%X", x);
    case 0x65: return bicimle("LD V%X, [I]", x);
    default: return veri(k);
    }
}

std::string tersDerle(Komut k)
{
    int x = k.x();
    int y = k.y();

    switch (k.grup()) {
    case 0x0:
        if (k.ham == 0x00E0) {
            return "CLS";
        }
        if (k.ham == 0x00EE) {
            return "RET";
        }
        return bicimle("SYS 0x%03X", k.nnn());
    case 0x1: return bicimle("JP 0x%03X", k.nnn());
    case 0x2: return bicimle("CALL 0x%03X", k.nnn());
    case 0x3: return bicimle("SE V%X, 0x%02X", x, k.nn());
    case 0x4: return bicimle("SNE V%X, 0x%02X", x, k.nn());
    case 0x5: return k.n() == 0 ? bicimle("SE V%X, V%X", x, y) : veri(k);
    case 0x6: return bicimle("LD V%X, 0x%02X", x, k.nn());
    case 0x7: return bicimle("ADD V%X, 0x%02X", x, k.nn());
    case 0x8: return grup8(k);
    case 0x9: return k.n() == 0 ? bicimle("SNE V%X, V%X", x, y) : veri(k);
    case 0xA: return bicimle("LD I, 0x%03X", k.nnn());
    case 0xB: return bicimle("JP V0, 0x%03X", k.nnn());
    case 0xC: return bicimle("RND V%X, 0x%02X", x, k.nn());
    case 0xD: return bicimle("DRW V%X, V%X, %d", x, y, k.n());
    case 0xE:
        if (k.nn() == 0x9E) {
            return bicimle("SKP V%X", x);
        }
        if (k.nn() == 0xA1) {
            return bicimle("SKNP V%X", x);
        }
        return veri(k);
    default: return grupF(k);
    }
}

std::string tersDerlenmisSatir(std::uint16_t adres, Komut komut)
{
    return bicimle("0x%03X  %04X  ", adres, komut.ham) + tersDerle(komut);
}

void romuTersDerle(const std::vector<std::uint8_t>& rom, std::ostream& cikti)
{
    std::size_t i = 0;
    for (; i + 1 < rom.size(); i += 2) {
        auto adres = static_cast<std::uint16_t>(PROGRAM_BASLANGIC + i);
        cikti << tersDerlenmisSatir(adres, komutOlustur(rom[i], rom[i + 1])) << '\n';
    }

    // Tek sayıda bayt varsa son bayt veri olarak yazılır
    if (i < rom.size()) {
        auto adres = static_cast<unsigned>(PROGRAM_BASLANGIC + i);
        cikti << bicimle("0x%03X  %02X    .DB 0x%02X", adres, rom[i], rom[i]) << '\n';
    }
}

} // namespace chip8
