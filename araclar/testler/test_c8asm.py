"""c8asm testleri.

Çalıştırmak için (repo kök klasöründen):
    python -m unittest discover -s araclar/testler -v

CHIP8_EXE ortam değişkeni emülatörün yolunu gösterirse ters derleyiciyle
gidiş-dönüş testi de çalışır.
"""

import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from c8asm import Assembler, AssemblerHatasi  # noqa: E402


def derle(kaynak):
    assembler = Assembler()
    assembler.kaynak_ekle(kaynak, "test.asm")
    return assembler.derle()


def kelimeler(rom):
    return [(rom[i] << 8) | rom[i + 1] for i in range(0, len(rom), 2)]


class KomutTestleri(unittest.TestCase):
    def test_tum_komut_bicimleri(self):
        ornekler = {
            "CLS": 0x00E0,
            "RET": 0x00EE,
            "SYS 0x0FF": 0x00FF,
            "JP 0x228": 0x1228,
            "JP V0, 0x300": 0xB300,
            "CALL 0x300": 0x2300,
            "SE VA, 0x42": 0x3A42,
            "SNE VA, 0x42": 0x4A42,
            "SE V1, V2": 0x5120,
            "SNE V1, V2": 0x9120,
            "LD VA, 0x42": 0x6A42,
            "LD V1, V2": 0x8120,
            "LD I, 0x22A": 0xA22A,
            "LD V3, DT": 0xF307,
            "LD V3, K": 0xF30A,
            "LD DT, V3": 0xF315,
            "LD ST, V3": 0xF318,
            "LD F, V3": 0xF329,
            "LD B, V3": 0xF333,
            "LD [I], V3": 0xF355,
            "LD V3, [I]": 0xF365,
            "ADD VA, 0x01": 0x7A01,
            "ADD V1, V2": 0x8124,
            "ADD I, V3": 0xF31E,
            "OR V1, V2": 0x8121,
            "AND V1, V2": 0x8122,
            "XOR V1, V2": 0x8123,
            "SUB V1, V2": 0x8125,
            "SUBN V1, V2": 0x8127,
            "SHR V1, V2": 0x8126,
            "SHL V1, V2": 0x812E,
            "RND V1, 0x0F": 0xC10F,
            "DRW V1, V2, 5": 0xD125,
            "SKP V1": 0xE19E,
            "SKNP V1": 0xE1A1,
        }
        for kaynak, beklenen in ornekler.items():
            with self.subTest(kaynak=kaynak):
                self.assertEqual(kelimeler(derle(kaynak)), [beklenen])

    def test_tek_argumanli_kaydirma_y_x_olur(self):
        self.assertEqual(kelimeler(derle("SHR V3\nSHL VA")), [0x8336, 0x8AAE])

    def test_buyuk_kucuk_harf_farketmez(self):
        self.assertEqual(derle("ld v1, 5\ndrw v1, v2, 1"), derle("LD V1, 5\nDRW V1, V2, 1"))


class EtiketVeYonergeTestleri(unittest.TestCase):
    def test_ileri_ve_geri_etiket(self):
        rom = derle("""
            ; yorum satiri
            bas:  CALL alt   ; satir sonu yorumu
                  JP bas
            alt:  RET
        """)
        self.assertEqual(kelimeler(rom), [0x2204, 0x1200, 0x00EE])

    def test_db_dw_bosluk(self):
        rom = derle(".DB 1, 0b10000001, 0xFF\n.DW 0x1234\n.BOSLUK 2")
        self.assertEqual(rom, bytes([1, 0x81, 0xFF, 0x12, 0x34, 0, 0]))

    def test_tanim_ve_ifadeler(self):
        rom = derle("""
            .TANIM GENISLIK 64
            .TANIM ORTA (GENISLIK - 8) / 2
                LD V1, ORTA
                LD I, veri + 1
                DRW V1, V1, son - veri - 1
            veri: .DB 0, 0xFF, 0xFF
            son:
        """)
        self.assertEqual(kelimeler(rom[:6]), [0x611C, 0xA207, 0xD112])

    def test_ekle(self):
        with tempfile.TemporaryDirectory() as klasor:
            klasor = Path(klasor)
            (klasor / "ortak").mkdir()
            (klasor / "ortak" / "ortak.asm").write_text("bip:\n  LD ST, V0\n  RET\n", encoding="utf-8")
            ana = klasor / "oyun.asm"
            ana.write_text('CALL bip\nJP 0x200\n.EKLE "ortak/ortak.asm"\n', encoding="utf-8")

            assembler = Assembler()
            assembler.dosya_ekle(ana)
            self.assertEqual(kelimeler(assembler.derle()), [0x2204, 0x1200, 0xF018, 0x00EE])

    def test_dongusel_ekleme_yakalanir(self):
        with tempfile.TemporaryDirectory() as klasor:
            a = Path(klasor) / "a.asm"
            a.write_text('.EKLE "a.asm"\n', encoding="utf-8")
            with self.assertRaises(AssemblerHatasi):
                Assembler().dosya_ekle(a)


class HataTestleri(unittest.TestCase):
    def hata_vermeli(self, kaynak, parca):
        with self.assertRaises(AssemblerHatasi) as baglam:
            derle(kaynak)
        self.assertIn(parca, str(baglam.exception))

    def test_bilinmeyen_komut(self):
        self.hata_vermeli("XYZ", "bilinmeyen komut")

    def test_aralik_disi_degerler(self):
        self.hata_vermeli("LD V0, 256", "8 bite")
        self.hata_vermeli("DRW V0, V1, 16", "4 bite")
        self.hata_vermeli("JP 0x1000", "12 bite")

    def test_cift_etiket(self):
        self.hata_vermeli("a:\na:", "iki kez")

    def test_bilinmeyen_etiket(self):
        self.hata_vermeli("JP yok", "bilinmeyen")

    def test_arguman_sayisi(self):
        self.hata_vermeli("CLS V0", "arguman")

    def test_satir_numarasi_mesajda(self):
        self.hata_vermeli("CLS\n\nXYZ", "test.asm:3")

    def test_ifade_kod_calistiramaz(self):
        self.hata_vermeli("LD V0, __import__('os')", "gecersiz ifade")


@unittest.skipUnless(os.environ.get("CHIP8_EXE"), "CHIP8_EXE tanimli degil")
class GidisDonusTesti(unittest.TestCase):
    """Ters derleyicinin çıktısı tekrar derlenince aynı ROM çıkmalı."""

    def test_ters_derleme_ve_tekrar_derleme(self):
        rom = bytearray()
        for x in range(16):
            for y in (0, 7, 15):
                kodlar = [0x3042, 0x4042, 0x5000, 0x607F, 0x7001, 0x9000, 0xC00F, 0xD005, 0xE09E, 0xE0A1]
                kodlar += [0x8000 | n for n in (0, 1, 2, 3, 4, 5, 6, 7, 0xE)]
                kodlar += [0xF000 | nn for nn in (0x07, 0x0A, 0x15, 0x18, 0x1E, 0x29, 0x33, 0x55, 0x65)]
                for kod in kodlar:
                    if kod & 0xF000 in (0x5000, 0x8000, 0x9000, 0xD000):
                        kod |= y << 4
                    kod |= x << 8
                    rom += bytes([kod >> 8, kod & 0xFF])
        rom += bytes([0x00, 0xE0, 0x00, 0xEE, 0x12, 0x28, 0x23, 0x00, 0xB3, 0x00, 0xA2, 0x2A])
        # Sprite verisi gibi komut olmayan baytlar ve tek kalan son bayt
        rom += bytes([0x00, 0xFF, 0x81, 0xFF, 0xF0, 0x90, 0x5A, 0xA5, 0x33])

        with tempfile.TemporaryDirectory() as klasor:
            yol = Path(klasor) / "rom.ch8"
            yol.write_bytes(bytes(rom))
            cikti = subprocess.run([os.environ["CHIP8_EXE"], "-d", str(yol)],
                                   capture_output=True, text=True, check=True).stdout

        # "0x200  A22A  LD I, 0x22A" satırından komut kısmı alınır
        kaynak = "\n".join(satir.split("  ", 2)[2] for satir in cikti.splitlines())
        self.assertEqual(derle(kaynak), bytes(rom))


if __name__ == "__main__":
    unittest.main()
