#include "chip8/makine.hpp"
#include "chip8/yazitipi.hpp"

#include <algorithm>
#include <cstdio>
#include <fstream>
#include <iterator>
#include <stdexcept>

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
    ekranDegisti_ = true;
    tuslar_.fill(false);
    bekleyenTus_ = -1;
    hataMesaji_.clear();

    indeks_ = 0;
    programSayaci_ = PROGRAM_BASLANGIC;
    yiginIsaretcisi_ = 0;
    gecikmeZamanlayici_ = 0;
    sesZamanlayici_ = 0;

    // Yazı tipi 0x050 adresinden itibaren belleğe kopyalanır
    std::copy(YAZITIPI.begin(), YAZITIPI.end(), bellek_.begin() + YAZITIPI_BASLANGIC);
    romBoyutu_ = 0;
}

void Makine::romYukle(const std::string& dosyaYolu)
{
    std::ifstream dosya(dosyaYolu, std::ios::binary);
    if (!dosya) {
        throw std::runtime_error("ROM dosyasi acilamadi: " + dosyaYolu);
    }

    std::vector<std::uint8_t> veri((std::istreambuf_iterator<char>(dosya)),
                                   std::istreambuf_iterator<char>());
    romYukle(veri);
}

void Makine::romYukle(const std::vector<std::uint8_t>& veri)
{
    if (veri.empty()) {
        throw std::runtime_error("ROM bos");
    }
    if (veri.size() > MAKS_ROM_BOYUTU) {
        throw std::runtime_error("ROM cok buyuk: " + std::to_string(veri.size()) +
                                 " bayt (en fazla " + std::to_string(MAKS_ROM_BOYUTU) + ")");
    }

    // Önceki programdan bir şey kalmasın diye önce sıfırla
    sifirla();
    std::copy(veri.begin(), veri.end(), bellek_.begin() + PROGRAM_BASLANGIC);
    romBoyutu_ = veri.size();
    rom_ = veri;
}

void Makine::yenidenBaslat()
{
    if (rom_.empty()) {
        sifirla();
        return;
    }
    // Kopya üzerinden yükle, çünkü romYukle rom_'u da değiştirir
    std::vector<std::uint8_t> kopya = rom_;
    romYukle(kopya);
}

// Getir: program sayacındaki iki baytı okur ve sayacı bir sonraki komuta ilerletir
Komut Makine::getir()
{
    Komut komut = siradakiKomut();
    programSayaci_ = static_cast<std::uint16_t>((programSayaci_ + 2) & 0x0FFF);
    return komut;
}

Komut Makine::siradakiKomut() const
{
    return komutOlustur(bellekOku(programSayaci_),
                        bellekOku(static_cast<std::uint16_t>(programSayaci_ + 1)));
}

void Makine::adim()
{
    if (hataVar()) {
        return;
    }
    Komut komut = getir();
    calistir(komut);
}

void Makine::zamanlayicilariGuncelle()
{
    if (gecikmeZamanlayici_ > 0) {
        --gecikmeZamanlayici_;
    }
    if (sesZamanlayici_ > 0) {
        --sesZamanlayici_;
    }
}

// Çöz + çalıştır: grup numarası tablodaki indekstir, if/switch zincirine gerek kalmaz
void Makine::calistir(Komut komut)
{
    KomutIsleyici isleyici = ANA_TABLO[komut.grup()];
    (this->*isleyici)(komut);
}

// Yığın dolu ya da boşsa hata bildirilir, böylece bellek dışına taşma olmaz
void Makine::yiginaIt(std::uint16_t adres)
{
    if (yiginIsaretcisi_ >= YIGIN_DERINLIGI) {
        hataBildir("Yigin tasmasi: 16 seviyeden fazla ic ice CALL");
        return;
    }
    yigin_[yiginIsaretcisi_++] = adres;
}

std::uint16_t Makine::yigindanCek()
{
    if (yiginIsaretcisi_ == 0) {
        hataBildir("Bos yigindan donus: CALL olmadan RET");
        return programSayaci_;
    }
    return yigin_[--yiginIsaretcisi_];
}

// Mesajın başına hatalı komutun adresi eklenir (program sayacı çoktan ilerlemiştir)
void Makine::hataBildir(const std::string& mesaj)
{
    char adres[16];
    std::snprintf(adres, sizeof(adres), "0x%03X: ", (programSayaci_ - 2) & 0x0FFF);
    hataMesaji_ = adres + mesaj;
}

void Makine::tusBas(std::uint8_t tus)
{
    tuslar_[tus & 0xF] = true;
}

void Makine::tusBirak(std::uint8_t tus)
{
    tuslar_[tus & 0xF] = false;
}

void Makine::komutuAtla()
{
    programSayaci_ = static_cast<std::uint16_t>((programSayaci_ + 2) & 0x0FFF);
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

void Makine::bellegeYaz(std::uint16_t adres, std::uint8_t deger)
{
    bellek_[adres & 0x0FFF] = deger;
}

} // namespace chip8
