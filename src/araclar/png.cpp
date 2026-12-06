#include "araclar/png.hpp"

#include <array>
#include <fstream>
#include <stdexcept>

namespace chip8 {

// PNG parçalarının sağlamasında kullanılan CRC-32 (polinom 0xEDB88320)
static std::uint32_t crc32(const std::uint8_t* veri, std::size_t uzunluk, std::uint32_t crc = 0)
{
    static const std::array<std::uint32_t, 256> tablo = [] {
        std::array<std::uint32_t, 256> t{};
        for (std::uint32_t i = 0; i < 256; ++i) {
            std::uint32_t c = i;
            for (int k = 0; k < 8; ++k) {
                c = (c & 1) ? 0xEDB88320u ^ (c >> 1) : c >> 1;
            }
            t[i] = c;
        }
        return t;
    }();

    crc = ~crc;
    for (std::size_t i = 0; i < uzunluk; ++i) {
        crc = tablo[(crc ^ veri[i]) & 0xFF] ^ (crc >> 8);
    }
    return ~crc;
}

// zlib akışının sonundaki Adler-32 sağlaması
static std::uint32_t adler32(const std::vector<std::uint8_t>& veri)
{
    std::uint32_t a = 1;
    std::uint32_t b = 0;
    for (std::uint8_t bayt : veri) {
        a = (a + bayt) % 65521;
        b = (b + a) % 65521;
    }
    return (b << 16) | a;
}

static void buyukUcluEkle(std::vector<std::uint8_t>& hedef, std::uint32_t deger)
{
    hedef.push_back(static_cast<std::uint8_t>(deger >> 24));
    hedef.push_back(static_cast<std::uint8_t>(deger >> 16));
    hedef.push_back(static_cast<std::uint8_t>(deger >> 8));
    hedef.push_back(static_cast<std::uint8_t>(deger));
}

// Parça: uzunluk + tür + veri + CRC(tür + veri)
static void parcaEkle(std::vector<std::uint8_t>& dosya, const char tur[4],
                      const std::vector<std::uint8_t>& veri)
{
    buyukUcluEkle(dosya, static_cast<std::uint32_t>(veri.size()));
    std::vector<std::uint8_t> turVeVeri(tur, tur + 4);
    turVeVeri.insert(turVeVeri.end(), veri.begin(), veri.end());
    dosya.insert(dosya.end(), turVeVeri.begin(), turVeVeri.end());
    buyukUcluEkle(dosya, crc32(turVeVeri.data(), turVeVeri.size()));
}

// Sıkıştırmasız zlib akışı: en fazla 65535 baytlık "stored" bloklar
static std::vector<std::uint8_t> zlibSikistirmasiz(const std::vector<std::uint8_t>& ham)
{
    std::vector<std::uint8_t> akis = {0x78, 0x01};
    std::size_t konum = 0;
    do {
        std::size_t uzunluk = std::min<std::size_t>(65535, ham.size() - konum);
        bool son = konum + uzunluk == ham.size();
        akis.push_back(son ? 1 : 0);
        akis.push_back(static_cast<std::uint8_t>(uzunluk));
        akis.push_back(static_cast<std::uint8_t>(uzunluk >> 8));
        akis.push_back(static_cast<std::uint8_t>(~uzunluk));
        akis.push_back(static_cast<std::uint8_t>(~uzunluk >> 8));
        akis.insert(akis.end(), ham.begin() + static_cast<std::ptrdiff_t>(konum),
                    ham.begin() + static_cast<std::ptrdiff_t>(konum + uzunluk));
        konum += uzunluk;
    } while (konum < ham.size());
    buyukUcluEkle(akis, adler32(ham));
    return akis;
}

void pngKaydet(const std::string& dosyaYolu, int genislik, int yukseklik,
               const std::vector<std::uint8_t>& pikseller)
{
    const std::size_t satirBayti = static_cast<std::size_t>(genislik) * 3;

    // Her satırın başına filtre türü 0 (filtre yok) eklenir
    std::vector<std::uint8_t> ham;
    ham.reserve((satirBayti + 1) * static_cast<std::size_t>(yukseklik));
    for (int y = 0; y < yukseklik; ++y) {
        ham.push_back(0);
        auto bas = pikseller.begin() +
                   static_cast<std::ptrdiff_t>(static_cast<std::size_t>(y) * satirBayti);
        ham.insert(ham.end(), bas, bas + static_cast<std::ptrdiff_t>(satirBayti));
    }

    std::vector<std::uint8_t> dosya = {0x89, 'P', 'N', 'G', '\r', '\n', 0x1A, '\n'};

    std::vector<std::uint8_t> baslik;
    buyukUcluEkle(baslik, static_cast<std::uint32_t>(genislik));
    buyukUcluEkle(baslik, static_cast<std::uint32_t>(yukseklik));
    baslik.insert(baslik.end(), {8, 2, 0, 0, 0}); // 8 bit, RGB, sıkıştırma/filtre/geçmeli yok

    parcaEkle(dosya, "IHDR", baslik);
    parcaEkle(dosya, "IDAT", zlibSikistirmasiz(ham));
    parcaEkle(dosya, "IEND", {});

    std::ofstream cikis(dosyaYolu, std::ios::binary);
    if (!cikis) {
        throw std::runtime_error("PNG dosyasi yazilamadi: " + dosyaYolu);
    }
    cikis.write(reinterpret_cast<const char*>(dosya.data()),
                static_cast<std::streamsize>(dosya.size()));
}

} // namespace chip8
