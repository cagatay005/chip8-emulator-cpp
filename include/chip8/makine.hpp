#pragma once

#include "chip8/komut.hpp"
#include "chip8/sabitler.hpp"
#include "chip8/uyumluluk.hpp"

#include <array>
#include <cstdint>
#include <random>
#include <string>
#include <vector>

namespace chip8 {

// CHIP-8 sanal makinesi: bellek, yazmaçlar, yığın, zamanlayıcılar ve ekran
class Makine {
  public:
    Makine();

    // Makineyi açılış durumuna getirir, yazı tipini belleğe yükler
    void sifirla();

    // ROM'u 0x200 adresine yükler, hata olursa std::runtime_error fırlatır
    void romYukle(const std::string& dosyaYolu);
    void romYukle(const std::vector<std::uint8_t>& veri);

    // Son yüklenen ROM'u baştan başlatır
    void yenidenBaslat();

    // Durum kaydı (save state): makinenin tüm durumu bayt dizisine çevrilir.
    // Uyumluluk ayarları ve basılı tuşlar kayda girmez.
    std::vector<std::uint8_t> durumuKaydet() const;
    void durumuYukle(const std::vector<std::uint8_t>& kayit); // hatalıysa std::runtime_error

    void durumuDosyayaKaydet(const std::string& dosyaYolu) const;
    void durumuDosyadanYukle(const std::string& dosyaYolu);

    // Tek bir getir-çöz-çalıştır adımı. Hata oluştuysa makine durur, adim() bir şey yapmaz.
    void adim();

    // Geçersiz komut ya da yığın hatası olduysa açıklaması
    bool hataVar() const { return !hataMesaji_.empty(); }
    const std::string& hataMesaji() const { return hataMesaji_; }

    // Saniyede 60 kez çağrılır: sıfırdan büyük zamanlayıcılar birer azalır
    void zamanlayicilariGuncelle();

    // Ses zamanlayıcısı çalışırken ön yüz bip sesi çalar
    bool sesCaliyor() const { return sesZamanlayici_ > 0; }

    // Program sayacındaki komutu, makineyi değiştirmeden okur
    Komut siradakiKomut() const;

    // Uyumluluk ayarları sıfırlamada değişmez
    void uyumlulukAyarla(const Uyumluluk& uyumluluk) { uyumluluk_ = uyumluluk; }
    const Uyumluluk& uyumluluk() const { return uyumluluk_; }

    // Tuş takımı: tuşlar 0x0 - 0xF arasında numaralanır
    void tusBas(std::uint8_t tus);
    void tusBirak(std::uint8_t tus);
    bool tusBasiliMi(std::uint8_t tus) const { return tuslar_[tus & 0xF]; }

    // Testlerde aynı rastgele sayıları elde etmek için tohum ayarlanabilir
    void rastgeleTohumAyarla(std::uint32_t tohum) { rastgele_.seed(tohum); }

    // Durum okuma (ön yüz, testler ve hata ayıklayıcı için)
    std::uint8_t yazmac(std::size_t numara) const;
    std::uint16_t indeks() const { return indeks_; }
    std::uint16_t programSayaci() const { return programSayaci_; }
    std::uint8_t yiginIsaretcisi() const { return yiginIsaretcisi_; }
    std::uint16_t yiginElemani(std::size_t sira) const { return yigin_[sira % YIGIN_DERINLIGI]; }
    std::uint8_t gecikmeZamanlayici() const { return gecikmeZamanlayici_; }
    std::uint8_t sesZamanlayici() const { return sesZamanlayici_; }
    std::uint8_t bellekOku(std::uint16_t adres) const;
    std::size_t romBoyutu() const { return romBoyutu_; }
    const std::vector<std::uint8_t>& rom() const { return rom_; }
    const std::array<std::uint8_t, PIKSEL_SAYISI>& ekran() const { return ekran_; }

    // Ekran değiştiyse ön yüz yeniden çizer, sonra bayrağı indirir
    bool ekranDegistiMi() const { return ekranDegisti_; }
    void ekranCizildi() { ekranDegisti_ = false; }

  private:
    Komut getir();
    void calistir(Komut komut);

    // Çağrı yığını yardımcıları
    void yiginaIt(std::uint16_t adres);
    std::uint16_t yigindanCek();

    // Adres 12 bite sarılarak belleğe yazar
    void bellegeYaz(std::uint16_t adres, std::uint8_t deger);

    // Hatayı kaydeder ve makineyi durdurur
    void hataBildir(const std::string& mesaj);

    // Koşullu komutlar için sıradaki komutun üzerinden geçer
    void komutuAtla();

    // Komut işleyicileri, komutlar.cpp içinde tanımlı
    void bilinmeyenKomut(Komut komut);
    void grup0(Komut komut);
    void ekraniTemizle(Komut komut);          // 00E0
    void altProgramdanDon(Komut komut);       // 00EE
    void atla(Komut komut);                   // 1NNN
    void altProgramCagir(Komut komut);        // 2NNN
    void esitseAtla(Komut komut);             // 3XNN
    void esitDegilseAtla(Komut komut);        // 4XNN
    void yazmaclarEsitseAtla(Komut komut);    // 5XY0
    void yazmacaYukle(Komut komut);           // 6XNN
    void yazmacaEkle(Komut komut);            // 7XNN
    void grup8(Komut komut);                  // 8XYN, alt tabloya yönlendirir
    void yazmacKopyala(Komut komut);          // 8XY0
    void yazmacVeya(Komut komut);             // 8XY1
    void yazmacVe(Komut komut);               // 8XY2
    void yazmacOzelVeya(Komut komut);         // 8XY3
    void eldeIleTopla(Komut komut);           // 8XY4
    void oduncleCikar(Komut komut);           // 8XY5
    void terstenCikar(Komut komut);           // 8XY7
    void sagaKaydir(Komut komut);             // 8XY6
    void solaKaydir(Komut komut);             // 8XYE
    void yazmaclarFarkliysaAtla(Komut komut); // 9XY0
    void indeksYukle(Komut komut);            // ANNN
    void konumaGoreAtla(Komut komut);         // BNNN
    void rastgeleUret(Komut komut);           // CXNN
    void spriteCiz(Komut komut);              // DXYN
    void grupE(Komut komut);                  // EX9E / EXA1
    void tusBasiliysaAtla(Komut komut);       // EX9E
    void tusBasiliDegilseAtla(Komut komut);   // EXA1
    void grupF(Komut komut);                  // FXNN, alt tabloya yönlendirir
    void gecikmeyiOku(Komut komut);           // FX07
    void gecikmeyiAyarla(Komut komut);        // FX15
    void sesiAyarla(Komut komut);             // FX18
    void tusBekle(Komut komut);               // FX0A
    void indekseEkle(Komut komut);            // FX1E
    void karakterAdresi(Komut komut);         // FX29
    void bcdYaz(Komut komut);                 // FX33
    void yazmaclariKaydet(Komut komut);       // FX55
    void yazmaclariYukle(Komut komut);        // FX65

    // Atlama tablosu: komutun üst 4 biti (grup) ile doğru işleyici seçilir
    using KomutIsleyici = void (Makine::*)(Komut);
    static const std::array<KomutIsleyici, 16> ANA_TABLO;

    // 8XYN alt tablosu: son hane (N) ile işlem seçilir
    static const std::array<KomutIsleyici, 16> ARITMETIK_TABLO;

    // FXNN alt tablosu: son iki hane (NN) ile işlem seçilir, 256 giriş
    static const std::array<KomutIsleyici, 256> F_TABLO;
    static std::array<KomutIsleyici, 256> fTablosuOlustur();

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
    bool ekranDegisti_ = true;

    // true = basılı
    std::array<bool, TUS_SAYISI> tuslar_{};

    // FX0A için: basılıp bırakılması beklenen tuş, -1 = yok
    int bekleyenTus_ = -1;

    Uyumluluk uyumluluk_;

    std::string hataMesaji_;

    std::size_t romBoyutu_ = 0;
    std::vector<std::uint8_t> rom_; // yeniden başlatmak için ROM'un kopyası

    std::mt19937 rastgele_{std::random_device{}()};
};

} // namespace chip8
