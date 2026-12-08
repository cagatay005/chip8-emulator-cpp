#!/usr/bin/env python3
"""Oyunların README görsellerini üretir.

Her oyun için chip8_kayit ile bir GIF (oynanıştan birkaç saniye) ve bir PNG
(tek kare) kaydedilir: docs/oyunlar/<oyun>.gif ve docs/oyunlar/<oyun>.png

Tuş senaryoları araclar/gorsel_senaryolari.json dosyasındadır. Senaryolar her
oyunu oynayan küçük botların bastığı tuşlar kaydedilerek hazırlandı; chip8_kayit
rastgele sayıları hep aynı tohumla ürettiği için aynı senaryo her seferinde aynı
oyunu oynar. Bir oyunun kodu değişirse senaryosu da güncellenmelidir.

Kullanım:
    python araclar/gorselleri_uret.py                    # hepsi
    python araclar/gorselleri_uret.py yilan kanat        # sadece bunlar
    python araclar/gorselleri_uret.py --kayit build/Release/chip8_kayit.exe
"""

import argparse
import json
import shutil
import struct
import subprocess
import sys
import zlib
from pathlib import Path

KOK = Path(__file__).resolve().parent.parent
SENARYOLAR = KOK / "araclar" / "gorsel_senaryolari.json"
CIKIS = KOK / "docs" / "oyunlar"
OLCEK = 4  # 64x32 -> 256x128


def kayit_aracini_bul(verilen):
    if verilen:
        return Path(verilen)
    adaylar = [
        KOK / "build" / "chip8_kayit",
        KOK / "build" / "chip8_kayit.exe",
        KOK / "build" / "Release" / "chip8_kayit.exe",
        KOK / "build" / "Debug" / "chip8_kayit.exe",
    ]
    for aday in adaylar:
        if aday.exists():
            return aday
    yol = shutil.which("chip8_kayit")
    if yol:
        return Path(yol)
    sys.exit("chip8_kayit bulunamadı: önce derleyin (cmake --build build) ya da --kayit ile yolunu verin")


def png_sikistir(yol):
    """chip8_kayit PNG'yi sıkıştırmadan yazar; IDAT'ı zlib ile yeniden sıkıştırır."""
    veri = yol.read_bytes()
    parcalar = []
    idat = b""
    i = 8
    while i < len(veri):
        uzunluk = struct.unpack(">I", veri[i:i + 4])[0]
        tur = veri[i + 4:i + 8]
        icerik = veri[i + 8:i + 8 + uzunluk]
        if tur == b"IDAT":
            idat += icerik
        else:
            parcalar.append((tur, icerik))
        i += 12 + uzunluk

    def parca(tur, icerik):
        crc = zlib.crc32(tur + icerik) & 0xFFFFFFFF
        return struct.pack(">I", len(icerik)) + tur + icerik + struct.pack(">I", crc)

    sikisik = zlib.compress(zlib.decompress(idat), 9)
    cikti = veri[:8]
    for tur, icerik in parcalar:
        if tur == b"IEND":
            cikti += parca(b"IDAT", sikisik)
        cikti += parca(tur, icerik)
    yol.write_bytes(cikti)


def calistir(arac, rom, cikis, kare, tus, gif_bas=None):
    komut = [str(arac), str(rom), "-o", str(cikis), "--kare", str(kare),
             "--olcek", str(OLCEK)]
    if tus:
        komut += ["--tus", tus]
    if gif_bas is not None:
        komut += ["--gif-bas", str(gif_bas)]
    sonuc = subprocess.run(komut, capture_output=True, text=True)
    if sonuc.returncode != 0 or "Uyari" in sonuc.stderr:
        sys.exit(f"{rom.name}: chip8_kayit hata verdi:\n{sonuc.stderr}")


def main():
    ayrac = argparse.ArgumentParser(description="Oyun görsellerini üretir")
    ayrac.add_argument("oyunlar", nargs="*", help="sadece bu oyunlar (varsayılan: hepsi)")
    ayrac.add_argument("--kayit", help="chip8_kayit programının yolu")
    secenek = ayrac.parse_args()

    arac = kayit_aracini_bul(secenek.kayit)
    senaryolar = json.loads(SENARYOLAR.read_text(encoding="utf-8"))
    secilen = secenek.oyunlar or list(senaryolar)
    bilinmeyen = [ad for ad in secilen if ad not in senaryolar]
    if bilinmeyen:
        sys.exit("senaryosu olmayan oyun: " + ", ".join(bilinmeyen))

    CIKIS.mkdir(parents=True, exist_ok=True)
    for ad in secilen:
        s = senaryolar[ad]
        rom = KOK / "oyunlar" / ad / f"{ad}.ch8"
        gif_bas, gif_son = s["gif"]
        gif = CIKIS / f"{ad}.gif"
        png = CIKIS / f"{ad}.png"
        calistir(arac, rom, gif, gif_son, s["tus"], gif_bas)
        calistir(arac, rom, png, s["png"], s["tus"])
        png_sikistir(png)
        print(f"{ad:10} {gif.stat().st_size // 1024:4} KB gif, "
              f"{png.stat().st_size // 1024:3} KB png")


if __name__ == "__main__":
    main()
