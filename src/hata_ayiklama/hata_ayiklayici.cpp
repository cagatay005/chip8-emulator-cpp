#include "chip8/hata_ayiklayici.hpp"

#include "chip8/ters_derleyici.hpp"

#include <cstdio>

namespace chip8 {

std::string durumDokumu(const Makine& makine)
{
    char satir[96];
    std::string metin;

    std::snprintf(satir, sizeof(satir), "PC=0x%03X  I=0x%03X  SP=%d  DT=%02X  ST=%02X\n",
                  makine.programSayaci(), makine.indeks(), makine.yiginIsaretcisi(),
                  makine.gecikmeZamanlayici(), makine.sesZamanlayici());
    metin += satir;

    // Yazmaçlar sekizerli iki satırda
    for (std::size_t i = 0; i < YAZMAC_SAYISI; ++i) {
        std::snprintf(satir, sizeof(satir), "V%X=%02X", static_cast<unsigned>(i), makine.yazmac(i));
        metin += satir;
        metin += (i % 8 == 7) ? "\n" : " ";
    }

    metin += "Yigin:";
    if (makine.yiginIsaretcisi() == 0) {
        metin += " (bos)";
    }
    for (std::size_t i = 0; i < makine.yiginIsaretcisi(); ++i) {
        std::snprintf(satir, sizeof(satir), " 0x%03X", makine.yiginElemani(i));
        metin += satir;
    }
    metin += "\n";

    metin += "Siradaki: " + tersDerlenmisSatir(makine.programSayaci(), makine.siradakiKomut());
    metin += "\n";
    return metin;
}

} // namespace chip8
