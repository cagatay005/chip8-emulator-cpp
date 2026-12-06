#!/usr/bin/env python3
"""CHIP-8 assembler.

Yazım, emülatörün ters derleyicisiyle (chip8 -d) aynıdır:

    ; yorum
    baslangic:          ; etiket
        CLS
        CALL ciz
        JP baslangic

Kullanım:
    python araclar/c8asm.py oyun.asm -o oyun.ch8
"""

import argparse
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

PROGRAM_BASLANGIC = 0x200
BELLEK_SONU = 0x1000


class AssemblerHatasi(Exception):
    """Kaynak koddaki bir hatayı dosya ve satır bilgisiyle taşır."""


@dataclass
class Satir:
    dosya: str
    no: int
    etiket: str = ""
    komut: str = ""
    argumanlar: list = field(default_factory=list)
    adres: int = 0

    def hata(self, mesaj):
        return AssemblerHatasi(f"{self.dosya}:{self.no}: {mesaj}")


ETIKET_DESENI = re.compile(r"^\s*([A-Za-z_]\w*)\s*:")


def satiri_ayristir(metin, dosya, no):
    """Tek bir kaynak satırını etiket, komut ve argümanlara ayırır."""
    metin = metin.split(";", 1)[0].strip()
    satir = Satir(dosya, no)
    if not metin:
        return satir

    eslesme = ETIKET_DESENI.match(metin)
    if eslesme:
        satir.etiket = eslesme.group(1)
        metin = metin[eslesme.end():].strip()

    if metin:
        parcalar = metin.split(None, 1)
        satir.komut = parcalar[0].upper()
        if len(parcalar) > 1:
            satir.argumanlar = [a.strip() for a in parcalar[1].split(",")]
    return satir


class Assembler:
    def __init__(self):
        self.satirlar = []
        self.etiketler = {}

    def kaynak_ekle(self, metin, dosya="<kaynak>"):
        for no, satir_metni in enumerate(metin.splitlines(), start=1):
            self.satirlar.append(satiri_ayristir(satir_metni, dosya, no))

    def derle(self):
        self._birinci_gecis()
        return self._ikinci_gecis()

    # Birinci geçiş: her satırın adresini ve etiketlerin değerini bulur
    def _birinci_gecis(self):
        adres = PROGRAM_BASLANGIC
        for satir in self.satirlar:
            satir.adres = adres
            if satir.etiket:
                if satir.etiket in self.etiketler:
                    raise satir.hata(f"'{satir.etiket}' etiketi iki kez tanimlanmis")
                self.etiketler[satir.etiket] = adres
            if satir.komut:
                adres += self._boyut(satir)
            if adres > BELLEK_SONU:
                raise satir.hata("program bellege sigmiyor")

    # İkinci geçiş: etiketler artık bilindiği için baytlar üretilir
    def _ikinci_gecis(self):
        cikti = bytearray()
        for satir in self.satirlar:
            if satir.komut:
                cikti += self._uret(satir)
        return bytes(cikti)

    def _boyut(self, satir):
        return 2

    def _uret(self, satir):
        komut = self._komut_kodu(satir)
        return bytes([komut >> 8, komut & 0xFF])

    def _adres(self, satir, metin):
        if metin in self.etiketler:
            return self.etiketler[metin]
        try:
            deger = int(metin, 0)
        except ValueError:
            raise satir.hata(f"bilinmeyen etiket ya da sayi: '{metin}'") from None
        if not 0 <= deger <= 0xFFF:
            raise satir.hata(f"adres 12 bite sigmiyor: {metin}")
        return deger

    def _arguman_sayisi(self, satir, beklenen):
        if len(satir.argumanlar) != beklenen:
            raise satir.hata(
                f"{satir.komut} {beklenen} arguman bekliyor, {len(satir.argumanlar)} verildi")

    def _komut_kodu(self, satir):
        k = satir.komut
        if k == "CLS":
            self._arguman_sayisi(satir, 0)
            return 0x00E0
        if k == "RET":
            self._arguman_sayisi(satir, 0)
            return 0x00EE
        if k == "JP":
            self._arguman_sayisi(satir, 1)
            return 0x1000 | self._adres(satir, satir.argumanlar[0])
        if k == "CALL":
            self._arguman_sayisi(satir, 1)
            return 0x2000 | self._adres(satir, satir.argumanlar[0])
        raise satir.hata(f"bilinmeyen komut: {k}")


def main(argv=None):
    ayristirici = argparse.ArgumentParser(description="CHIP-8 assembler")
    ayristirici.add_argument("giris", help=".asm kaynak dosyasi")
    ayristirici.add_argument("-o", "--cikis", help="yazilacak .ch8 dosyasi")
    secenekler = ayristirici.parse_args(argv)

    giris = Path(secenekler.giris)
    cikis = Path(secenekler.cikis) if secenekler.cikis else giris.with_suffix(".ch8")

    assembler = Assembler()
    try:
        assembler.kaynak_ekle(giris.read_text(encoding="utf-8"), str(giris))
        rom = assembler.derle()
    except (AssemblerHatasi, OSError) as hata:
        print(f"Hata: {hata}", file=sys.stderr)
        return 1

    cikis.write_bytes(rom)
    print(f"{giris} -> {cikis} ({len(rom)} bayt)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
