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

    # --- Argüman çözümleme ---

    def _sayi(self, satir, metin, en_cok, ne):
        """Sayıyı ya da etiketi çözer ve [0, en_cok] aralığında olduğunu kontrol eder."""
        if metin in self.etiketler:
            deger = self.etiketler[metin]
        else:
            try:
                deger = int(metin, 0)
            except ValueError:
                raise satir.hata(f"bilinmeyen etiket ya da sayi: '{metin}'") from None
        if not 0 <= deger <= en_cok:
            raise satir.hata(f"{ne} sigmiyor (0-{en_cok}): {metin}")
        return deger

    def _adres(self, satir, metin):
        return self._sayi(satir, metin, 0xFFF, "adres 12 bite")

    def _bayt(self, satir, metin):
        return self._sayi(satir, metin, 0xFF, "deger 8 bite")

    def _yarim_bayt(self, satir, metin):
        return self._sayi(satir, metin, 0xF, "deger 4 bite")

    @staticmethod
    def _yazmac_mi(metin):
        """'V0'..'VF' ise yazmaç numarasını, değilse None döndürür."""
        m = re.fullmatch(r"[Vv]([0-9A-Fa-f])", metin)
        return int(m.group(1), 16) if m else None

    def _yazmac(self, satir, metin):
        numara = self._yazmac_mi(metin)
        if numara is None:
            raise satir.hata(f"yazmac bekleniyor (V0-VF): '{metin}'")
        return numara

    def _arguman_sayisi(self, satir, *beklenenler):
        if len(satir.argumanlar) not in beklenenler:
            sayilar = " ya da ".join(str(b) for b in beklenenler)
            raise satir.hata(
                f"{satir.komut} {sayilar} arguman bekliyor, {len(satir.argumanlar)} verildi")

    # --- Komutlar ---

    def _komut_kodu(self, satir):
        isleyici = getattr(self, "_k_" + satir.komut, None)
        if isleyici is None:
            raise satir.hata(f"bilinmeyen komut: {satir.komut}")
        return isleyici(satir)

    def _k_CLS(self, s):
        self._arguman_sayisi(s, 0)
        return 0x00E0

    def _k_RET(self, s):
        self._arguman_sayisi(s, 0)
        return 0x00EE

    def _k_JP(self, s):
        self._arguman_sayisi(s, 1, 2)
        if len(s.argumanlar) == 2:
            # JP V0, adres: profile göre farklı çalıştığı için oyunlarda kullanılmaz
            if self._yazmac_mi(s.argumanlar[0]) != 0:
                raise s.hata("JP iki argumanla sadece 'JP V0, adres' olarak kullanilir")
            return 0xB000 | self._adres(s, s.argumanlar[1])
        return 0x1000 | self._adres(s, s.argumanlar[0])

    def _k_CALL(self, s):
        self._arguman_sayisi(s, 1)
        return 0x2000 | self._adres(s, s.argumanlar[0])

    # SE / SNE: ikinci argüman yazmaçsa 5XY0 / 9XY0, sayıysa 3XNN / 4XNN
    def _karsilastir(self, s, sabitli, yazmacli):
        self._arguman_sayisi(s, 2)
        x = self._yazmac(s, s.argumanlar[0])
        y = self._yazmac_mi(s.argumanlar[1])
        if y is not None:
            return yazmacli | (x << 8) | (y << 4)
        return sabitli | (x << 8) | self._bayt(s, s.argumanlar[1])

    def _k_SE(self, s):
        return self._karsilastir(s, 0x3000, 0x5000)

    def _k_SNE(self, s):
        return self._karsilastir(s, 0x4000, 0x9000)

    def _k_LD(self, s):
        self._arguman_sayisi(s, 2)
        hedef, kaynak = s.argumanlar
        hedef_u, kaynak_u = hedef.upper(), kaynak.upper()

        if hedef_u == "I":
            return 0xA000 | self._adres(s, kaynak)
        if hedef_u == "DT":
            return 0xF015 | (self._yazmac(s, kaynak) << 8)
        if hedef_u == "ST":
            return 0xF018 | (self._yazmac(s, kaynak) << 8)
        if hedef_u == "F":
            return 0xF029 | (self._yazmac(s, kaynak) << 8)
        if hedef_u == "B":
            return 0xF033 | (self._yazmac(s, kaynak) << 8)
        if hedef_u == "[I]":
            return 0xF055 | (self._yazmac(s, kaynak) << 8)

        x = self._yazmac(s, hedef)
        if kaynak_u == "DT":
            return 0xF007 | (x << 8)
        if kaynak_u == "K":
            return 0xF00A | (x << 8)
        if kaynak_u == "[I]":
            return 0xF065 | (x << 8)
        y = self._yazmac_mi(kaynak)
        if y is not None:
            return 0x8000 | (x << 8) | (y << 4)
        return 0x6000 | (x << 8) | self._bayt(s, kaynak)

    def _k_ADD(self, s):
        self._arguman_sayisi(s, 2)
        if s.argumanlar[0].upper() == "I":
            return 0xF01E | (self._yazmac(s, s.argumanlar[1]) << 8)
        x = self._yazmac(s, s.argumanlar[0])
        y = self._yazmac_mi(s.argumanlar[1])
        if y is not None:
            return 0x8004 | (x << 8) | (y << 4)
        return 0x7000 | (x << 8) | self._bayt(s, s.argumanlar[1])

    # 8XYN ailesi: iki yazmaç alan aritmetik ve mantık işlemleri
    def _iki_yazmac(self, s, n):
        self._arguman_sayisi(s, 2)
        x = self._yazmac(s, s.argumanlar[0])
        y = self._yazmac(s, s.argumanlar[1])
        return 0x8000 | (x << 8) | (y << 4) | n

    def _k_OR(self, s):
        return self._iki_yazmac(s, 0x1)

    def _k_AND(self, s):
        return self._iki_yazmac(s, 0x2)

    def _k_XOR(self, s):
        return self._iki_yazmac(s, 0x3)

    def _k_SUB(self, s):
        return self._iki_yazmac(s, 0x5)

    def _k_SUBN(self, s):
        return self._iki_yazmac(s, 0x7)

    # SHR / SHL tek argümanla yazılırsa Y = X olur; bu hali her iki profilde aynı çalışır
    def _kaydir(self, s, n):
        self._arguman_sayisi(s, 1, 2)
        x = self._yazmac(s, s.argumanlar[0])
        y = self._yazmac(s, s.argumanlar[1]) if len(s.argumanlar) == 2 else x
        return 0x8000 | (x << 8) | (y << 4) | n

    def _k_SHR(self, s):
        return self._kaydir(s, 0x6)

    def _k_SHL(self, s):
        return self._kaydir(s, 0xE)

    def _k_RND(self, s):
        self._arguman_sayisi(s, 2)
        return 0xC000 | (self._yazmac(s, s.argumanlar[0]) << 8) | self._bayt(s, s.argumanlar[1])

    def _k_DRW(self, s):
        self._arguman_sayisi(s, 3)
        x = self._yazmac(s, s.argumanlar[0])
        y = self._yazmac(s, s.argumanlar[1])
        return 0xD000 | (x << 8) | (y << 4) | self._yarim_bayt(s, s.argumanlar[2])

    def _k_SKP(self, s):
        self._arguman_sayisi(s, 1)
        return 0xE09E | (self._yazmac(s, s.argumanlar[0]) << 8)

    def _k_SKNP(self, s):
        self._arguman_sayisi(s, 1)
        return 0xE0A1 | (self._yazmac(s, s.argumanlar[0]) << 8)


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
