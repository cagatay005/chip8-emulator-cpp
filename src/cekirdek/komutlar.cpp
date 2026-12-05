#include "chip8/makine.hpp"

#include <cstdio>

namespace chip8 {

// Ana atlama tablosu (0x0 - 0xF)
// Henüz yazılmamış komut grupları bilinmeyenKomut'a gider.
const std::array<Makine::KomutIsleyici, 16> Makine::ANA_TABLO = {
    &Makine::grup0,                  // 0___
    &Makine::atla,                   // 1NNN
    &Makine::altProgramCagir,        // 2NNN
    &Makine::esitseAtla,             // 3XNN
    &Makine::esitDegilseAtla,        // 4XNN
    &Makine::yazmaclarEsitseAtla,    // 5XY0
    &Makine::yazmacaYukle,           // 6XNN
    &Makine::yazmacaEkle,            // 7XNN
    &Makine::grup8,                  // 8XYN
    &Makine::yazmaclarFarkliysaAtla, // 9XY0
    &Makine::indeksYukle,            // ANNN
    &Makine::konumaGoreAtla,         // BNNN
    &Makine::rastgeleUret,           // CXNN
    &Makine::spriteCiz,              // DXYN
    &Makine::grupE,                  // EX__
    &Makine::grupF,                  // FX__
};

// 8XYN alt tablosu (0x0 - 0xF)
const std::array<Makine::KomutIsleyici, 16> Makine::ARITMETIK_TABLO = {
    &Makine::yazmacKopyala,   // 8XY0
    &Makine::yazmacVeya,      // 8XY1
    &Makine::yazmacVe,        // 8XY2
    &Makine::yazmacOzelVeya,  // 8XY3
    &Makine::eldeIleTopla,    // 8XY4
    &Makine::oduncleCikar,    // 8XY5
    &Makine::sagaKaydir,      // 8XY6
    &Makine::terstenCikar,    // 8XY7
    &Makine::bilinmeyenKomut, // -
    &Makine::bilinmeyenKomut, // -
    &Makine::bilinmeyenKomut, // -
    &Makine::bilinmeyenKomut, // -
    &Makine::bilinmeyenKomut, // -
    &Makine::bilinmeyenKomut, // -
    &Makine::solaKaydir,      // 8XYE
    &Makine::bilinmeyenKomut, // -
};

// FXNN alt tablosu
// Komutlar seyrek olduğu için tablo önce bilinmeyenKomut ile doldurulur,
// sonra sadece kullanılan girişler yazılır.
std::array<Makine::KomutIsleyici, 256> Makine::fTablosuOlustur()
{
    std::array<KomutIsleyici, 256> tablo{};
    tablo.fill(&Makine::bilinmeyenKomut);
    tablo[0x07] = &Makine::gecikmeyiOku;     // FX07
    tablo[0x0A] = &Makine::tusBekle;         // FX0A
    tablo[0x15] = &Makine::gecikmeyiAyarla;  // FX15
    tablo[0x18] = &Makine::sesiAyarla;       // FX18
    tablo[0x1E] = &Makine::indekseEkle;      // FX1E
    tablo[0x29] = &Makine::karakterAdresi;   // FX29
    tablo[0x33] = &Makine::bcdYaz;           // FX33
    tablo[0x55] = &Makine::yazmaclariKaydet; // FX55
    tablo[0x65] = &Makine::yazmaclariYukle;  // FX65
    return tablo;
}

const std::array<Makine::KomutIsleyici, 256> Makine::F_TABLO = fTablosuOlustur();

// Tanınmayan komut: makine durdurulur
void Makine::bilinmeyenKomut(Komut komut)
{
    char mesaj[48];
    std::snprintf(mesaj, sizeof(mesaj), "Gecersiz komut %04X", komut.ham);
    hataBildir(mesaj);
}

// 0 grubu: 00E0 ve 00EE, diğerleri (0NNN) eski makine kodu çağrısıdır ve desteklenmez
void Makine::grup0(Komut komut)
{
    switch (komut.ham) {
    case 0x00E0: ekraniTemizle(komut); break;
    case 0x00EE: altProgramdanDon(komut); break;
    default: bilinmeyenKomut(komut); break;
    }
}

// 00E0 - CLS: tüm pikselleri kapatır
void Makine::ekraniTemizle(Komut)
{
    ekran_.fill(0);
    ekranDegisti_ = true;
}

// 00EE - RET: alt programı çağıran yere geri döner
void Makine::altProgramdanDon(Komut)
{
    programSayaci_ = yigindanCek();
}

// 1NNN - JP: NNN adresine atlar
void Makine::atla(Komut komut)
{
    programSayaci_ = komut.nnn();
}

// 2NNN - CALL: dönüş adresini (sıradaki komut) yığına koyar ve NNN'e atlar
void Makine::altProgramCagir(Komut komut)
{
    yiginaIt(programSayaci_);
    programSayaci_ = komut.nnn();
}

// 3XNN - SE: VX == NN ise sıradaki komutu atlar
void Makine::esitseAtla(Komut komut)
{
    if (yazmaclar_[komut.x()] == komut.nn()) {
        komutuAtla();
    }
}

// 4XNN - SNE: VX != NN ise sıradaki komutu atlar
void Makine::esitDegilseAtla(Komut komut)
{
    if (yazmaclar_[komut.x()] != komut.nn()) {
        komutuAtla();
    }
}

// 5XY0 - SE: VX == VY ise sıradaki komutu atlar (son hane 0 olmalı)
void Makine::yazmaclarEsitseAtla(Komut komut)
{
    if (komut.n() != 0) {
        bilinmeyenKomut(komut);
        return;
    }
    if (yazmaclar_[komut.x()] == yazmaclar_[komut.y()]) {
        komutuAtla();
    }
}

// 6XNN - LD: VX = NN
void Makine::yazmacaYukle(Komut komut)
{
    yazmaclar_[komut.x()] = komut.nn();
}

// 7XNN - ADD: VX += NN, taşma olursa 8 bitte başa sarar ve VF değişmez
void Makine::yazmacaEkle(Komut komut)
{
    yazmaclar_[komut.x()] = static_cast<std::uint8_t>(yazmaclar_[komut.x()] + komut.nn());
}

// 8XYN: ikinci seviye atlama tablosu, ANA_TABLO ile aynı mantık
void Makine::grup8(Komut komut)
{
    KomutIsleyici isleyici = ARITMETIK_TABLO[komut.n()];
    (this->*isleyici)(komut);
}

// 8XY0 - LD: VX = VY
void Makine::yazmacKopyala(Komut komut)
{
    yazmaclar_[komut.x()] = yazmaclar_[komut.y()];
}

// 8XY1 - OR: VX = VX | VY
void Makine::yazmacVeya(Komut komut)
{
    yazmaclar_[komut.x()] |= yazmaclar_[komut.y()];
    if (uyumluluk_.vfSifirla) {
        yazmaclar_[0xF] = 0;
    }
}

// 8XY2 - AND: VX = VX & VY
void Makine::yazmacVe(Komut komut)
{
    yazmaclar_[komut.x()] &= yazmaclar_[komut.y()];
    if (uyumluluk_.vfSifirla) {
        yazmaclar_[0xF] = 0;
    }
}

// 8XY3 - XOR: VX = VX ^ VY
void Makine::yazmacOzelVeya(Komut komut)
{
    yazmaclar_[komut.x()] ^= yazmaclar_[komut.y()];
    if (uyumluluk_.vfSifirla) {
        yazmaclar_[0xF] = 0;
    }
}

// 8XY4 - ADD: VX = VX + VY, toplam 255'i geçerse VF = 1 (elde)
// VF en son yazılır, böylece X = F olsa bile sonuç bayrak olur
void Makine::eldeIleTopla(Komut komut)
{
    unsigned toplam = yazmaclar_[komut.x()] + yazmaclar_[komut.y()];
    yazmaclar_[komut.x()] = static_cast<std::uint8_t>(toplam & 0xFF);
    yazmaclar_[0xF] = toplam > 0xFF ? 1 : 0;
}

// 8XY5 - SUB: VX = VX - VY, ödünç alınmadıysa (VX >= VY) VF = 1
void Makine::oduncleCikar(Komut komut)
{
    std::uint8_t vx = yazmaclar_[komut.x()];
    std::uint8_t vy = yazmaclar_[komut.y()];
    yazmaclar_[komut.x()] = static_cast<std::uint8_t>(vx - vy);
    yazmaclar_[0xF] = vx >= vy ? 1 : 0;
}

// 8XY7 - SUBN: VX = VY - VX, ödünç alınmadıysa (VY >= VX) VF = 1
void Makine::terstenCikar(Komut komut)
{
    std::uint8_t vx = yazmaclar_[komut.x()];
    std::uint8_t vy = yazmaclar_[komut.y()];
    yazmaclar_[komut.x()] = static_cast<std::uint8_t>(vy - vx);
    yazmaclar_[0xF] = vy >= vx ? 1 : 0;
}

// 8XY6 - SHR: VX = VY >> 1, dışarı kayan en düşük bit VF'ye yazılır
// (modern yorumlayıcılarda kaynak VX'in kendisidir)
void Makine::sagaKaydir(Komut komut)
{
    std::uint8_t deger = yazmaclar_[uyumluluk_.kaydirmaVyKullanir ? komut.y() : komut.x()];
    yazmaclar_[komut.x()] = static_cast<std::uint8_t>(deger >> 1);
    yazmaclar_[0xF] = deger & 0x01;
}

// 8XYE - SHL: VX = VY << 1, dışarı kayan en yüksek bit VF'ye yazılır
void Makine::solaKaydir(Komut komut)
{
    std::uint8_t deger = yazmaclar_[uyumluluk_.kaydirmaVyKullanir ? komut.y() : komut.x()];
    yazmaclar_[komut.x()] = static_cast<std::uint8_t>(deger << 1);
    yazmaclar_[0xF] = (deger >> 7) & 0x01;
}

// 9XY0 - SNE: VX != VY ise sıradaki komutu atlar (son hane 0 olmalı)
void Makine::yazmaclarFarkliysaAtla(Komut komut)
{
    if (komut.n() != 0) {
        bilinmeyenKomut(komut);
        return;
    }
    if (yazmaclar_[komut.x()] != yazmaclar_[komut.y()]) {
        komutuAtla();
    }
}

// ANNN - LD I: I = NNN
void Makine::indeksYukle(Komut komut)
{
    indeks_ = komut.nnn();
}

// BNNN - JP V0: NNN + V0 adresine atlar (programlarda atlama tablosu kurmak için)
// SUPER-CHIP'te BXNN olarak çalışır: XNN + VX
void Makine::konumaGoreAtla(Komut komut)
{
    std::uint8_t yazmac = uyumluluk_.atlamaVxKullanir ? yazmaclar_[komut.x()] : yazmaclar_[0];
    programSayaci_ = static_cast<std::uint16_t>((komut.nnn() + yazmac) & 0x0FFF);
}

// CXNN - RND: VX = rastgele bayt & NN
void Makine::rastgeleUret(Komut komut)
{
    std::uniform_int_distribution<int> dagilim(0, 255);
    auto sayi = static_cast<std::uint8_t>(dagilim(rastgele_));
    yazmaclar_[komut.x()] = sayi & komut.nn();
}

// DXYN - DRW: I adresindeki N satırlık sprite'ı (VX, VY) konumuna çizer
// Pikseller XOR ile çizilir; açık bir piksel kapanırsa VF = 1 (çarpışma)
// Başlangıç konumu ekranın etrafından sarılır; taşan kısım kırpılır ya da karşı kenara sarılır
void Makine::spriteCiz(Komut komut)
{
    std::size_t baslangicX = yazmaclar_[komut.x()] % EKRAN_GENISLIK;
    std::size_t baslangicY = yazmaclar_[komut.y()] % EKRAN_YUKSEKLIK;
    yazmaclar_[0xF] = 0;

    for (std::size_t satir = 0; satir < komut.n(); ++satir) {
        std::size_t y = baslangicY + satir;
        if (y >= EKRAN_YUKSEKLIK) {
            if (uyumluluk_.kenardaKirp) {
                break;
            }
            y %= EKRAN_YUKSEKLIK;
        }

        std::uint8_t spriteBayti = bellekOku(static_cast<std::uint16_t>(indeks_ + satir));
        for (std::size_t sutun = 0; sutun < 8; ++sutun) {
            std::size_t x = baslangicX + sutun;
            if (x >= EKRAN_GENISLIK) {
                if (uyumluluk_.kenardaKirp) {
                    break;
                }
                x %= EKRAN_GENISLIK;
            }

            bool spritePikseli = (spriteBayti >> (7 - sutun)) & 0x1;
            if (!spritePikseli) {
                continue;
            }

            std::uint8_t& piksel = ekran_[y * EKRAN_GENISLIK + x];
            if (piksel) {
                yazmaclar_[0xF] = 1;
            }
            piksel ^= 1;
        }
    }
    ekranDegisti_ = true;
}

// E grubu: son iki haneye göre tuş komutları
void Makine::grupE(Komut komut)
{
    switch (komut.nn()) {
    case 0x9E: tusBasiliysaAtla(komut); break;
    case 0xA1: tusBasiliDegilseAtla(komut); break;
    default: bilinmeyenKomut(komut); break;
    }
}

// EX9E - SKP: VX numaralı tuş basılıysa sıradaki komutu atlar
void Makine::tusBasiliysaAtla(Komut komut)
{
    if (tusBasiliMi(yazmaclar_[komut.x()])) {
        komutuAtla();
    }
}

// EXA1 - SKNP: VX numaralı tuş basılı değilse sıradaki komutu atlar
void Makine::tusBasiliDegilseAtla(Komut komut)
{
    if (!tusBasiliMi(yazmaclar_[komut.x()])) {
        komutuAtla();
    }
}

// FXNN: üçüncü seviye atlama tablosu
void Makine::grupF(Komut komut)
{
    KomutIsleyici isleyici = F_TABLO[komut.nn()];
    (this->*isleyici)(komut);
}

// FX07 - LD Vx, DT: VX = gecikme zamanlayıcısı
void Makine::gecikmeyiOku(Komut komut)
{
    yazmaclar_[komut.x()] = gecikmeZamanlayici_;
}

// FX15 - LD DT, Vx: gecikme zamanlayıcısı = VX
void Makine::gecikmeyiAyarla(Komut komut)
{
    gecikmeZamanlayici_ = yazmaclar_[komut.x()];
}

// FX18 - LD ST, Vx: ses zamanlayıcısı = VX (sıfırdan büyük olduğu sürece bip çalar)
void Makine::sesiAyarla(Komut komut)
{
    sesZamanlayici_ = yazmaclar_[komut.x()];
}

// FX0A - LD Vx, K: bir tuşa basılıp bırakılana kadar bekler, tuş numarasını VX'e yazar
// Bekleme, program sayacını geri alıp aynı komutu tekrar çalıştırarak yapılır.
// Böylece beklerken zamanlayıcılar ve ekran çalışmaya devam eder.
void Makine::tusBekle(Komut komut)
{
    std::uint16_t buKomut = static_cast<std::uint16_t>((programSayaci_ - 2) & 0x0FFF);

    if (bekleyenTus_ < 0) {
        for (std::uint8_t tus = 0; tus < TUS_SAYISI; ++tus) {
            if (tuslar_[tus]) {
                bekleyenTus_ = tus;
                break;
            }
        }
        programSayaci_ = buKomut;
        return;
    }

    // Tuş hâlâ basılıysa bırakılmasını bekle
    if (tuslar_[static_cast<std::size_t>(bekleyenTus_)]) {
        programSayaci_ = buKomut;
        return;
    }

    yazmaclar_[komut.x()] = static_cast<std::uint8_t>(bekleyenTus_);
    bekleyenTus_ = -1;
}

// FX1E - ADD I, Vx: I += VX (VF değişmez)
void Makine::indekseEkle(Komut komut)
{
    indeks_ = static_cast<std::uint16_t>(indeks_ + yazmaclar_[komut.x()]);
}

// FX29 - LD F, Vx: I = VX'teki onaltılık rakamın (0-F) yazı tipi deseninin adresi
void Makine::karakterAdresi(Komut komut)
{
    std::uint8_t karakter = yazmaclar_[komut.x()] & 0xF;
    indeks_ = static_cast<std::uint16_t>(YAZITIPI_BASLANGIC + karakter * YAZITIPI_KARAKTER_BOYUTU);
}

// FX33 - LD B, Vx: VX'in onluk basamaklarını belleğe yazar
// Örnek: VX = 157  ->  [I] = 1, [I+1] = 5, [I+2] = 7
void Makine::bcdYaz(Komut komut)
{
    std::uint8_t deger = yazmaclar_[komut.x()];
    bellegeYaz(indeks_, static_cast<std::uint8_t>(deger / 100));
    bellegeYaz(static_cast<std::uint16_t>(indeks_ + 1),
               static_cast<std::uint8_t>((deger / 10) % 10));
    bellegeYaz(static_cast<std::uint16_t>(indeks_ + 2), static_cast<std::uint8_t>(deger % 10));
}

// FX55 - LD [I], Vx: V0..VX yazmaçlarını I adresinden itibaren belleğe kaydeder
// Orijinal COSMAC VIP davranışında işlem sonunda I = I + X + 1 olur
void Makine::yazmaclariKaydet(Komut komut)
{
    for (std::uint8_t i = 0; i <= komut.x(); ++i) {
        bellegeYaz(static_cast<std::uint16_t>(indeks_ + i), yazmaclar_[i]);
    }
    if (uyumluluk_.bellekIndeksiArtar) {
        indeks_ = static_cast<std::uint16_t>(indeks_ + komut.x() + 1);
    }
}

// FX65 - LD Vx, [I]: I adresinden itibaren belleği V0..VX yazmaçlarına yükler
void Makine::yazmaclariYukle(Komut komut)
{
    for (std::uint8_t i = 0; i <= komut.x(); ++i) {
        yazmaclar_[i] = bellekOku(static_cast<std::uint16_t>(indeks_ + i));
    }
    if (uyumluluk_.bellekIndeksiArtar) {
        indeks_ = static_cast<std::uint16_t>(indeks_ + komut.x() + 1);
    }
}

} // namespace chip8
