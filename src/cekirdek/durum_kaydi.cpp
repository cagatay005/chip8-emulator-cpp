#include "chip8/makine.hpp"

#include <fstream>
#include <iterator>
#include <stdexcept>

namespace chip8 {

// Dosya biçimi (sürüm 1), çok baytlı sayılar küçük uçlu (little-endian):
//
//   "C8DK"            4 bayt   tanıtıcı
//   sürüm             1 bayt
//   bellek            4096 bayt
//   V0..VF            16 bayt
//   I, PC             2 + 2 bayt
//   yığın             16 x 2 bayt
//   SP, DT, ST        1 + 1 + 1 bayt
//   bekleyen tuş      1 bayt (0xFF = yok)
//   ekran             256 bayt (her bit bir piksel)
//   ROM boyutu        2 bayt
//   ROM               ROM boyutu kadar bayt

static constexpr char TANITICI[4] = {'C', '8', 'D', 'K'};
static constexpr std::uint8_t SURUM = 1;

namespace {

class Yazici {
  public:
    void bayt(std::uint8_t deger) { veri.push_back(deger); }
    void kelime(std::uint16_t deger)
    {
        bayt(static_cast<std::uint8_t>(deger & 0xFF));
        bayt(static_cast<std::uint8_t>(deger >> 8));
    }

    std::vector<std::uint8_t> veri;
};

class Okuyucu {
  public:
    explicit Okuyucu(const std::vector<std::uint8_t>& kaynak) : veri_(kaynak) {}

    std::uint8_t bayt()
    {
        if (konum_ >= veri_.size()) {
            throw std::runtime_error("Durum kaydi eksik ya da bozuk");
        }
        return veri_[konum_++];
    }
    std::uint16_t kelime()
    {
        std::uint8_t dusuk = bayt();
        std::uint8_t yuksek = bayt();
        return static_cast<std::uint16_t>(dusuk | (yuksek << 8));
    }
    bool bitti() const { return konum_ == veri_.size(); }

  private:
    const std::vector<std::uint8_t>& veri_;
    std::size_t konum_ = 0;
};

} // namespace

std::vector<std::uint8_t> Makine::durumuKaydet() const
{
    Yazici yazici;
    for (char harf : TANITICI) {
        yazici.bayt(static_cast<std::uint8_t>(harf));
    }
    yazici.bayt(SURUM);

    for (std::uint8_t deger : bellek_) {
        yazici.bayt(deger);
    }
    for (std::uint8_t deger : yazmaclar_) {
        yazici.bayt(deger);
    }
    yazici.kelime(indeks_);
    yazici.kelime(programSayaci_);
    for (std::uint16_t adres : yigin_) {
        yazici.kelime(adres);
    }
    yazici.bayt(yiginIsaretcisi_);
    yazici.bayt(gecikmeZamanlayici_);
    yazici.bayt(sesZamanlayici_);
    yazici.bayt(bekleyenTus_ < 0 ? 0xFF : static_cast<std::uint8_t>(bekleyenTus_));

    // Ekran 8 pikseli bir bayta sığdırılarak yazılır
    for (std::size_t i = 0; i < PIKSEL_SAYISI; i += 8) {
        std::uint8_t paket = 0;
        for (std::size_t bit = 0; bit < 8; ++bit) {
            paket = static_cast<std::uint8_t>(paket | ((ekran_[i + bit] & 1) << (7 - bit)));
        }
        yazici.bayt(paket);
    }

    yazici.kelime(static_cast<std::uint16_t>(rom_.size()));
    for (std::uint8_t deger : rom_) {
        yazici.bayt(deger);
    }
    return yazici.veri;
}

void Makine::durumuYukle(const std::vector<std::uint8_t>& kayit)
{
    Okuyucu okuyucu(kayit);
    for (char harf : TANITICI) {
        if (okuyucu.bayt() != static_cast<std::uint8_t>(harf)) {
            throw std::runtime_error("Bu dosya bir CHIP-8 durum kaydi degil");
        }
    }
    if (okuyucu.bayt() != SURUM) {
        throw std::runtime_error("Desteklenmeyen durum kaydi surumu");
    }

    // Önce geçici bir makineye oku: kayıt yarıda bozuksa mevcut durum bozulmasın
    Makine yeni = *this;

    for (auto& deger : yeni.bellek_) {
        deger = okuyucu.bayt();
    }
    for (auto& deger : yeni.yazmaclar_) {
        deger = okuyucu.bayt();
    }
    yeni.indeks_ = okuyucu.kelime();
    yeni.programSayaci_ = static_cast<std::uint16_t>(okuyucu.kelime() & 0x0FFF);
    for (auto& adres : yeni.yigin_) {
        adres = okuyucu.kelime();
    }
    yeni.yiginIsaretcisi_ = okuyucu.bayt();
    if (yeni.yiginIsaretcisi_ > YIGIN_DERINLIGI) {
        throw std::runtime_error("Durum kaydi bozuk: gecersiz yigin isaretcisi");
    }
    yeni.gecikmeZamanlayici_ = okuyucu.bayt();
    yeni.sesZamanlayici_ = okuyucu.bayt();
    std::uint8_t tus = okuyucu.bayt();
    yeni.bekleyenTus_ = (tus == 0xFF) ? -1 : (tus & 0xF);

    for (std::size_t i = 0; i < PIKSEL_SAYISI; i += 8) {
        std::uint8_t paket = okuyucu.bayt();
        for (std::size_t bit = 0; bit < 8; ++bit) {
            yeni.ekran_[i + bit] = (paket >> (7 - bit)) & 1;
        }
    }

    std::uint16_t romBoyutu = okuyucu.kelime();
    if (romBoyutu > MAKS_ROM_BOYUTU) {
        throw std::runtime_error("Durum kaydi bozuk: gecersiz ROM boyutu");
    }
    yeni.rom_.resize(romBoyutu);
    for (auto& deger : yeni.rom_) {
        deger = okuyucu.bayt();
    }
    if (!okuyucu.bitti()) {
        throw std::runtime_error("Durum kaydi bozuk: fazladan veri");
    }

    yeni.romBoyutu_ = romBoyutu;
    yeni.tuslar_.fill(false);
    yeni.hataMesaji_.clear();
    yeni.ekranDegisti_ = true;
    *this = yeni;
}

void Makine::durumuDosyayaKaydet(const std::string& dosyaYolu) const
{
    std::vector<std::uint8_t> kayit = durumuKaydet();
    std::ofstream dosya(dosyaYolu, std::ios::binary);
    if (!dosya) {
        throw std::runtime_error("Durum dosyasi yazilamadi: " + dosyaYolu);
    }
    dosya.write(reinterpret_cast<const char*>(kayit.data()),
                static_cast<std::streamsize>(kayit.size()));
}

void Makine::durumuDosyadanYukle(const std::string& dosyaYolu)
{
    std::ifstream dosya(dosyaYolu, std::ios::binary);
    if (!dosya) {
        throw std::runtime_error("Durum dosyasi acilamadi: " + dosyaYolu);
    }
    std::vector<std::uint8_t> kayit((std::istreambuf_iterator<char>(dosya)),
                                    std::istreambuf_iterator<char>());
    durumuYukle(kayit);
}

} // namespace chip8
