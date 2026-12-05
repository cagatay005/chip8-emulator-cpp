#include "chip8/makine.hpp"

namespace chip8 {

// Ana atlama tablosu (0x0 - 0xF)
// Henüz yazılmamış komut grupları bilinmeyenKomut'a gider.
const std::array<Makine::KomutIsleyici, 16> Makine::ANA_TABLO = {
    &Makine::grup0,               // 0___
    &Makine::atla,                // 1NNN
    &Makine::altProgramCagir,     // 2NNN
    &Makine::esitseAtla,          // 3XNN
    &Makine::esitDegilseAtla,     // 4XNN
    &Makine::yazmaclarEsitseAtla, // 5XY0
    &Makine::yazmacaYukle,        // 6XNN
    &Makine::yazmacaEkle,         // 7XNN
    &Makine::bilinmeyenKomut,     // 8XYN
    &Makine::bilinmeyenKomut,     // 9XY0
    &Makine::bilinmeyenKomut,     // ANNN
    &Makine::bilinmeyenKomut,     // BNNN
    &Makine::bilinmeyenKomut,     // CXNN
    &Makine::bilinmeyenKomut,     // DXYN
    &Makine::bilinmeyenKomut,     // EX__
    &Makine::bilinmeyenKomut,     // FX__
};

// Tanınmayan komut: şimdilik yok sayılır
void Makine::bilinmeyenKomut(Komut komut)
{
    (void)komut;
}

// 0 grubu: 00E0 ve 00EE, diğerleri (0NNN) eski makine kodu çağrısıdır ve desteklenmez
void Makine::grup0(Komut komut)
{
    switch (komut.ham) {
    case 0x00E0:
        ekraniTemizle(komut);
        break;
    case 0x00EE:
        altProgramdanDon(komut);
        break;
    default:
        bilinmeyenKomut(komut);
        break;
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

} // namespace chip8
