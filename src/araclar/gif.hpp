#pragma once

#include <array>
#include <cstdint>
#include <string>
#include <vector>

namespace chip8 {

// İki renkli, sonsuz döngüde oynayan animasyonlu GIF yazar.
// Harici kütüphane kullanmaz; görüntü verisi LZW ile sıkıştırılır.
class GifYazici {
  public:
    // renkler: {kapali, acik} olarak 0xRRGGBB
    GifYazici(int genislik, int yukseklik, std::array<std::uint32_t, 2> renkler);

    // Her eleman bir piksel: 0 = kapalı renk, 1 = açık renk.
    // Bir önceki kareyle aynı olan kare yeni kare olarak yazılmaz, öncekinin süresi uzar.
    void kareEkle(const std::vector<std::uint8_t>& pikseller, int sureSantisaniye);

    // Yazılamazsa std::runtime_error fırlatır
    void kaydet(const std::string& dosyaYolu) const;

    std::size_t kareSayisi() const { return kareler_.size(); }

  private:
    struct Kare {
        std::vector<std::uint8_t> pikseller;
        int sure;
    };

    int genislik_;
    int yukseklik_;
    std::array<std::uint32_t, 2> renkler_;
    std::vector<Kare> kareler_;
};

// GIF'in kullandığı değişken uzunluklu LZW sıkıştırması (testler için dışarı açık)
std::vector<std::uint8_t> lzwSikistir(const std::vector<std::uint8_t>& indeksler,
                                      int enKucukKodBoyu);

} // namespace chip8
