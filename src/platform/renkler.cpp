#include "platform/renkler.hpp"

#include <cctype>

namespace chip8 {

struct Tema {
    const char* ad;
    Renkler renkler;
};

static const Tema TEMALAR[] = {
    {"klasik", {0xFFE8E6D9, 0xFF141414}},
    {"yesil", {0xFF33FF66, 0xFF0A1A0F}}, // yeşil fosforlu eski monitör
    {"amber", {0xFFFFB000, 0xFF1A1000}}, // amber monitör
    {"mavi", {0xFF8FD3FF, 0xFF0B1A2E}},
    {"gameboy", {0xFF0F380F, 0xFF9BBC0F}}, // ilk Game Boy'un yeşil ekranı
};

bool temaBul(const std::string& ad, Renkler& renkler)
{
    for (const auto& tema : TEMALAR) {
        if (ad == tema.ad) {
            renkler = tema.renkler;
            return true;
        }
    }
    return false;
}

bool renkCoz(const std::string& metin, std::uint32_t& renk)
{
    std::string onaltilik = (!metin.empty() && metin[0] == '#') ? metin.substr(1) : metin;
    if (onaltilik.size() != 6) {
        return false;
    }
    for (char karakter : onaltilik) {
        if (!std::isxdigit(static_cast<unsigned char>(karakter))) {
            return false;
        }
    }
    renk = 0xFF000000u | static_cast<std::uint32_t>(std::stoul(onaltilik, nullptr, 16));
    return true;
}

} // namespace chip8
