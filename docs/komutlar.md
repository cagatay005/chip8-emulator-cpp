# Komut (Opcode) Başvurusu

CHIP-8'de 35 komut vardır. Her komut 2 bayttır ve büyük uçlu (önce yüksek bayt)
olarak saklanır.

## Gösterim

| Simge | Anlamı |
|---|---|
| `NNN` | 12 bitlik adres |
| `NN` | 8 bitlik sabit sayı |
| `N` | 4 bitlik sayı |
| `X`, `Y` | 4 bitlik yazmaç numarası (V0 - VF) |
| `VF` | Bayrak yazmacı: elde, ödünç, çarpışma |
| `I` | 16 bitlik indeks (adres) yazmacı |
| `DT`, `ST` | Gecikme ve ses zamanlayıcısı |

"Fonksiyon" sütunu, komutun `src/cekirdek/komutlar.cpp` içindeki karşılığıdır.
"Assembly" sütunu ters derleyicinin (`chip8 -d oyun.ch8`) çıktısıdır.

## Ekran ve akış kontrolü

| Komut | Assembly | Açıklama | Fonksiyon |
|---|---|---|---|
| `00E0` | `CLS` | Ekranı temizle | `ekraniTemizle` |
| `00EE` | `RET` | Alt programdan dön (yığından PC'yi al) | `altProgramdanDon` |
| `0NNN` | `SYS NNN` | Eski makine kodu çağrısı, **desteklenmez** | `bilinmeyenKomut` |
| `1NNN` | `JP NNN` | NNN adresine atla | `atla` |
| `2NNN` | `CALL NNN` | PC'yi yığına koy, NNN'e atla | `altProgramCagir` |
| `BNNN` | `JP V0, NNN` | NNN + V0 adresine atla ¹ | `konumaGoreAtla` |

## Koşullu atlamalar

Koşul doğruysa sıradaki komut atlanır (PC += 2).

| Komut | Assembly | Koşul | Fonksiyon |
|---|---|---|---|
| `3XNN` | `SE VX, NN` | VX == NN | `esitseAtla` |
| `4XNN` | `SNE VX, NN` | VX != NN | `esitDegilseAtla` |
| `5XY0` | `SE VX, VY` | VX == VY | `yazmaclarEsitseAtla` |
| `9XY0` | `SNE VX, VY` | VX != VY | `yazmaclarFarkliysaAtla` |
| `EX9E` | `SKP VX` | VX numaralı tuş basılı | `tusBasiliysaAtla` |
| `EXA1` | `SKNP VX` | VX numaralı tuş basılı değil | `tusBasiliDegilseAtla` |

## Yazmaç işlemleri

| Komut | Assembly | İşlem | VF | Fonksiyon |
|---|---|---|---|---|
| `6XNN` | `LD VX, NN` | VX = NN | — | `yazmacaYukle` |
| `7XNN` | `ADD VX, NN` | VX += NN (8 bitte sarar) | değişmez | `yazmacaEkle` |
| `8XY0` | `LD VX, VY` | VX = VY | — | `yazmacKopyala` |
| `8XY1` | `OR VX, VY` | VX \|= VY | 0 ² | `yazmacVeya` |
| `8XY2` | `AND VX, VY` | VX &= VY | 0 ² | `yazmacVe` |
| `8XY3` | `XOR VX, VY` | VX ^= VY | 0 ² | `yazmacOzelVeya` |
| `8XY4` | `ADD VX, VY` | VX += VY | 1 = elde var | `eldeIleTopla` |
| `8XY5` | `SUB VX, VY` | VX = VX - VY | 1 = ödünç **yok** | `oduncleCikar` |
| `8XY7` | `SUBN VX, VY` | VX = VY - VX | 1 = ödünç **yok** | `terstenCikar` |
| `8XY6` | `SHR VX, VY` | VX = VY >> 1 ³ | dışarı kayan bit | `sagaKaydir` |
| `8XYE` | `SHL VX, VY` | VX = VY << 1 ³ | dışarı kayan bit | `solaKaydir` |
| `CXNN` | `RND VX, NN` | VX = rastgele & NN | — | `rastgeleUret` |

8XY4 - 8XYE'de VF sonuçtan **sonra** yazılır; X = F olduğunda VF'de bayrak kalır.

## Bellek ve indeks

| Komut | Assembly | İşlem | Fonksiyon |
|---|---|---|---|
| `ANNN` | `LD I, NNN` | I = NNN | `indeksYukle` |
| `FX1E` | `ADD I, VX` | I += VX | `indekseEkle` |
| `FX29` | `LD F, VX` | I = VX rakamının yazı tipi adresi (0x050 + VX × 5) | `karakterAdresi` |
| `FX33` | `LD B, VX` | [I], [I+1], [I+2] = VX'in yüzler, onlar, birler basamağı | `bcdYaz` |
| `FX55` | `LD [I], VX` | V0..VX'i I adresinden itibaren belleğe yaz ⁴ | `yazmaclariKaydet` |
| `FX65` | `LD VX, [I]` | I adresinden itibaren V0..VX'e oku ⁴ | `yazmaclariYukle` |

## Çizim

| Komut | Assembly | İşlem | Fonksiyon |
|---|---|---|---|
| `DXYN` | `DRW VX, VY, N` | I adresindeki N satırlık sprite'ı (VX, VY) konumuna XOR ile çiz. Açık bir piksel kapanırsa VF = 1 ⁵ | `spriteCiz` |

Her sprite satırı bir bayttır, en yüksek bit en soldaki pikseldir:

```
0xF0  ████....
0x90  █..█....
0x90  █..█....      "0" karakteri
0x90  █..█....
0xF0  ████....
```

## Zamanlayıcılar ve tuşlar

| Komut | Assembly | İşlem | Fonksiyon |
|---|---|---|---|
| `FX07` | `LD VX, DT` | VX = gecikme zamanlayıcısı | `gecikmeyiOku` |
| `FX15` | `LD DT, VX` | Gecikme zamanlayıcısı = VX | `gecikmeyiAyarla` |
| `FX18` | `LD ST, VX` | Ses zamanlayıcısı = VX (0'dan büyükken bip çalar) | `sesiAyarla` |
| `FX0A` | `LD VX, K` | Bir tuşa basılıp bırakılmasını bekle, numarasını VX'e yaz | `tusBekle` |

Her iki zamanlayıcı da sıfırdan büyükse saniyede 60 kez birer azalır.

## Uyumluluk notları

Bu komutların davranışı `--profil` seçeneğine göre değişir
(ayrıntılar için [mimari.md](mimari.md#uyumluluk-quirks)):

1. **BNNN** - `modern` profilde `BXNN` olarak çalışır: XNN + VX.
2. **8XY1/2/3** - `cosmac` profilde VF sıfırlanır, `modern` profilde değişmez.
3. **8XY6/E** - `modern` profilde VY yok sayılır, VX'in kendisi kaydırılır.
4. **FX55/65** - `cosmac` profilde işlemden sonra I = I + X + 1 olur, `modern` profilde I değişmez.
5. **DXYN** - `--sar` verilirse ekrandan taşan kısım kırpılmaz, karşı kenardan devam eder.

## Tuş takımı

```
CHIP-8          PC klavyesi
┌─┬─┬─┬─┐       ┌─┬─┬─┬─┐
│1│2│3│C│       │1│2│3│4│
├─┼─┼─┼─┤       ├─┼─┼─┼─┤
│4│5│6│D│       │Q│W│E│R│
├─┼─┼─┼─┤       ├─┼─┼─┼─┤
│7│8│9│E│       │A│S│D│F│
├─┼─┼─┼─┤       ├─┼─┼─┼─┤
│A│0│B│F│       │Z│X│C│V│
└─┴─┴─┴─┘       └─┴─┴─┴─┘
```
