#pragma once

#include "chip8/sabitler.hpp"

#include <array>
#include <cstdint>

namespace chip8 {

// CHIP-8 sanal makinesi: bellek, yazmaçlar, yığın, zamanlayıcılar ve ekran
class Makine {
  public:
    Makine();

    // Makineyi açılış durumuna getirir, yazı tipini belleğe yükler
    void sifirla();

    // Durum okuma (ön yüz, testler ve hata ayıklayıcı için)
    std::uint8_t yazmac(std::size_t numara) const;
    std::uint16_t indeks() const { return indeks_; }
    std::uint16_t programSayaci() const { return programSayaci_; }
    std::uint8_t yiginIsaretcisi() const { return yiginIsaretcisi_; }
    std::uint8_t gecikmeZamanlayici() const { return gecikmeZamanlayici_; }
    std::uint8_t sesZamanlayici() const { return sesZamanlayici_; }
    std::uint8_t bellekOku(std::uint16_t adres) const;
    const std::array<std::uint8_t, PIKSEL_SAYISI>& ekran() const { return ekran_; }

  private:
    std::array<std::uint8_t, BELLEK_BOYUTU> bellek_{};

    // V0..VF genel amaçlı yazmaçlar, VF aynı zamanda bayrak yazmacı
    std::array<std::uint8_t, YAZMAC_SAYISI> yazmaclar_{};
    std::uint16_t indeks_ = 0; // I yazmacı
    std::uint16_t programSayaci_ = PROGRAM_BASLANGIC;

    // Alt program dönüş adresleri
    std::array<std::uint16_t, YIGIN_DERINLIGI> yigin_{};
    std::uint8_t yiginIsaretcisi_ = 0;

    std::uint8_t gecikmeZamanlayici_ = 0;
    std::uint8_t sesZamanlayici_ = 0;

    // Her eleman bir piksel: 0 = kapalı, 1 = açık
    std::array<std::uint8_t, PIKSEL_SAYISI> ekran_{};
};

} // namespace chip8
