#!/usr/bin/env python3
"""oyunlar/ klasöründeki bütün oyunları derler.

Her oyun kendi klasöründedir ve kaynağı klasörle aynı adı taşır:
    oyunlar/pong/pong.asm  ->  oyunlar/pong/pong.ch8

Kullanım:
    python araclar/oyunlari_derle.py            derle ve .ch8 dosyalarını yaz
    python araclar/oyunlari_derle.py --kontrol  yazmadan karşılaştır (CI için)
"""

import argparse
import sys
from pathlib import Path

from c8asm import Assembler, AssemblerHatasi

KOK = Path(__file__).resolve().parent.parent
OYUNLAR = KOK / "oyunlar"


def oyun_kaynaklari():
    """Klasör adıyla aynı adı taşıyan .asm dosyalarını bulur (ortak/ hariç)."""
    for klasor in sorted(OYUNLAR.iterdir()):
        kaynak = klasor / f"{klasor.name}.asm"
        if klasor.is_dir() and klasor.name != "ortak" and kaynak.exists():
            yield kaynak


def main(argv=None):
    ayristirici = argparse.ArgumentParser(description="Butun oyunlari derler")
    ayristirici.add_argument("--kontrol", action="store_true",
                             help="dosya yazmadan, repodaki .ch8 dosyalarinin guncel oldugunu kontrol et")
    secenekler = ayristirici.parse_args(argv)

    hata_var = False
    kaynaklar = list(oyun_kaynaklari())
    if not kaynaklar:
        print("Derlenecek oyun yok.")
        return 0

    for kaynak in kaynaklar:
        rom_yolu = kaynak.with_suffix(".ch8")
        ad = kaynak.relative_to(KOK).as_posix()
        try:
            assembler = Assembler()
            assembler.dosya_ekle(kaynak)
            rom = assembler.derle()
        except AssemblerHatasi as hata:
            print(f"HATA  {hata}")
            hata_var = True
            continue

        if secenekler.kontrol:
            if not rom_yolu.exists() or rom_yolu.read_bytes() != rom:
                print(f"ESKI  {ad}: .ch8 dosyasi kaynakla ayni degil, oyunlari tekrar derleyin")
                hata_var = True
            else:
                print(f"TAMAM {ad}")
        else:
            rom_yolu.write_bytes(rom)
            print(f"{ad} -> {rom_yolu.name} ({len(rom)} bayt)")

    return 1 if hata_var else 0


if __name__ == "__main__":
    sys.exit(main())
