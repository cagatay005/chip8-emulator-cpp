#include "araclar/gif.hpp"

#include <fstream>
#include <stdexcept>
#include <unordered_map>

namespace chip8 {

namespace {

// Kodları en düşük bitten başlayarak bayt dizisine yazar
class BitYazici {
  public:
    void yaz(std::uint32_t kod, int bitSayisi)
    {
        tampon_ |= kod << doluBit_;
        doluBit_ += bitSayisi;
        while (doluBit_ >= 8) {
            baytlar.push_back(static_cast<std::uint8_t>(tampon_ & 0xFF));
            tampon_ >>= 8;
            doluBit_ -= 8;
        }
    }

    void bitir()
    {
        if (doluBit_ > 0) {
            baytlar.push_back(static_cast<std::uint8_t>(tampon_ & 0xFF));
        }
        tampon_ = 0;
        doluBit_ = 0;
    }

    std::vector<std::uint8_t> baytlar;

  private:
    std::uint32_t tampon_ = 0;
    int doluBit_ = 0;
};

void kucukUcluEkle(std::vector<std::uint8_t>& hedef, int deger)
{
    hedef.push_back(static_cast<std::uint8_t>(deger & 0xFF));
    hedef.push_back(static_cast<std::uint8_t>((deger >> 8) & 0xFF));
}

} // namespace

// LZW: tekrar eden piksel dizileri sözlüğe eklenir ve tek bir kodla yazılır.
// Sözlük 4096 koda ulaşınca "temizle" kodu gönderilip baştan başlanır.
std::vector<std::uint8_t> lzwSikistir(const std::vector<std::uint8_t>& indeksler,
                                      int enKucukKodBoyu)
{
    const std::uint32_t temizleKodu = 1u << enKucukKodBoyu;
    const std::uint32_t bitisKodu = temizleKodu + 1;

    BitYazici cikti;
    std::unordered_map<std::uint32_t, std::uint32_t> sozluk;
    int kodBoyu = enKucukKodBoyu + 1;
    std::uint32_t sonrakiKod = bitisKodu + 1;

    cikti.yaz(temizleKodu, kodBoyu);
    if (indeksler.empty()) {
        cikti.yaz(bitisKodu, kodBoyu);
        cikti.bitir();
        return cikti.baytlar;
    }

    std::uint32_t onEk = indeksler[0];
    for (std::size_t i = 1; i < indeksler.size(); ++i) {
        std::uint32_t anahtar = (onEk << 8) | indeksler[i];
        auto bulunan = sozluk.find(anahtar);
        if (bulunan != sozluk.end()) {
            onEk = bulunan->second;
            continue;
        }

        cikti.yaz(onEk, kodBoyu);
        if (sonrakiKod < 4096) {
            sozluk[anahtar] = sonrakiKod++;
            // Çözücü bir adım geriden geldiği için kod boyu bir kod sonra büyür
            if (sonrakiKod > (1u << kodBoyu) && kodBoyu < 12) {
                ++kodBoyu;
            }
        } else {
            cikti.yaz(temizleKodu, kodBoyu);
            sozluk.clear();
            kodBoyu = enKucukKodBoyu + 1;
            sonrakiKod = bitisKodu + 1;
        }
        onEk = indeksler[i];
    }

    cikti.yaz(onEk, kodBoyu);
    cikti.yaz(bitisKodu, kodBoyu);
    cikti.bitir();
    return cikti.baytlar;
}

GifYazici::GifYazici(int genislik, int yukseklik, std::array<std::uint32_t, 2> renkler)
    : genislik_(genislik), yukseklik_(yukseklik), renkler_(renkler)
{
}

void GifYazici::kareEkle(const std::vector<std::uint8_t>& pikseller, int sureSantisaniye)
{
    if (!kareler_.empty() && kareler_.back().pikseller == pikseller) {
        kareler_.back().sure += sureSantisaniye;
        return;
    }
    kareler_.push_back({pikseller, sureSantisaniye});
}

void GifYazici::kaydet(const std::string& dosyaYolu) const
{
    std::vector<std::uint8_t> dosya = {'G', 'I', 'F', '8', '9', 'a'};

    // Mantıksal ekran: boyut, 2 renkli genel renk tablosu
    kucukUcluEkle(dosya, genislik_);
    kucukUcluEkle(dosya, yukseklik_);
    dosya.insert(dosya.end(), {0x80, 0, 0});
    for (std::uint32_t renk : renkler_) {
        dosya.push_back(static_cast<std::uint8_t>(renk >> 16));
        dosya.push_back(static_cast<std::uint8_t>(renk >> 8));
        dosya.push_back(static_cast<std::uint8_t>(renk));
    }

    // NETSCAPE2.0 uzantısı: animasyon sonsuz döngüde oynar
    dosya.insert(dosya.end(), {0x21, 0xFF, 0x0B, 'N', 'E', 'T', 'S', 'C', 'A', 'P', 'E', '2', '.',
                               '0', 0x03, 0x01, 0x00, 0x00, 0x00});

    for (const Kare& kare : kareler_) {
        // Grafik kontrol uzantısı: karenin ekranda kalma süresi
        dosya.insert(dosya.end(), {0x21, 0xF9, 0x04, 0x00});
        kucukUcluEkle(dosya, kare.sure);
        dosya.insert(dosya.end(), {0x00, 0x00});

        // Görüntü tanımlayıcı: tam ekran, yerel renk tablosu yok
        dosya.push_back(0x2C);
        kucukUcluEkle(dosya, 0);
        kucukUcluEkle(dosya, 0);
        kucukUcluEkle(dosya, genislik_);
        kucukUcluEkle(dosya, yukseklik_);
        dosya.push_back(0x00);

        // Sıkıştırılmış veri en fazla 255 baytlık alt bloklar halinde yazılır
        const int enKucukKodBoyu = 2;
        dosya.push_back(enKucukKodBoyu);
        std::vector<std::uint8_t> veri = lzwSikistir(kare.pikseller, enKucukKodBoyu);
        for (std::size_t konum = 0; konum < veri.size(); konum += 255) {
            std::size_t uzunluk = std::min<std::size_t>(255, veri.size() - konum);
            dosya.push_back(static_cast<std::uint8_t>(uzunluk));
            dosya.insert(dosya.end(), veri.begin() + static_cast<std::ptrdiff_t>(konum),
                         veri.begin() + static_cast<std::ptrdiff_t>(konum + uzunluk));
        }
        dosya.push_back(0x00);
    }
    dosya.push_back(0x3B);

    std::ofstream cikis(dosyaYolu, std::ios::binary);
    if (!cikis) {
        throw std::runtime_error("GIF dosyasi yazilamadi: " + dosyaYolu);
    }
    cikis.write(reinterpret_cast<const char*>(dosya.data()),
                static_cast<std::streamsize>(dosya.size()));
}

} // namespace chip8
