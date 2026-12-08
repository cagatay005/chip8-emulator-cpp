# CHIP-8 Emülatörü (C++17)

[![CI](https://github.com/cagatay005/chip8-emulator-cpp/actions/workflows/ci.yml/badge.svg)](https://github.com/cagatay005/chip8-emulator-cpp/actions/workflows/ci.yml)
![C++17](https://img.shields.io/badge/C%2B%2B-17-blue.svg)
![SDL2](https://img.shields.io/badge/SDL-2.30-green.svg)
![Lisans: MIT](https://img.shields.io/badge/lisans-MIT-lightgrey.svg)

Modern C++17 ile sıfırdan yazılmış bir CHIP-8 yorumlayıcısı / emülatörü.
Kod tamamen Türkçe isimlendirme ve Türkçe yorum satırlarıyla yazılmıştır.

Emülatörün yanında, kendi assembler'ımızla yazdığımız **12 oyun** da var: yedisi
klasiklerin yeniden yorumu, beşi tamamen özgün. [Oyun galerisine git](#oyunlar)

![Dört farklı renk temasıyla ornekler/merhaba.ch8](docs/ekran-goruntusu.png)

## Özellikler

- **35 komutun tamamı**, getir - çöz - çalıştır döngüsü
- Uzun `switch` yerine **üye fonksiyon işaretçisi tablolarıyla** komut yönlendirme
- Saniyede ayarlanabilir komut hızı, işlemciden bağımsız **60 Hz zamanlayıcılar**
- SDL2 ile ölçeklenebilir pencere, **kare dalga bip sesi**, klavye dilinden bağımsız tuş eşleme
- **Uyumluluk profilleri** (`cosmac` / `modern`) ve ekran kenarında sarma seçeneği
- **Ters derleyici** (disassembler) ve **adım adım hata ayıklayıcı**
- **Hızlı kaydet / yükle** (F5 / F9), sürükle-bırak ile ROM açma, 5 renk teması
- Geçersiz komut ve yığın hatalarında adresli hata bildirimi
- Harici kütüphane gerektirmeyen test çerçevesi ile **79 test**
- GitHub Actions ile Linux (gcc, clang) ve Windows (MSVC) üzerinde sürekli derleme
- Türkçe etiketli **CHIP-8 assembler**'ı (Python) ve onunla yazılmış **12 oyun**
- Pencere açmadan ROM çalıştırıp PNG / GIF kaydeden **kayıt aracı** (`chip8_kayit`)

## Oyunlar

Bütün oyunlar [`oyunlar/`](oyunlar) klasöründe, kaynak kodlarıyla birlikte. Kontroller,
kurallar ve kendi oyununu yazma rehberi için [oyunlar/README.md](oyunlar/README.md).

```bash
chip8 oyunlar/kule/kule.ch8              # Windows: build\chip8.exe oyunlar\kule\kule.ch8
```

<table>
  <tr>
    <td align="center"><img src="docs/oyunlar/pong.gif" width="256" alt="Pong"><br><b>Pong</b><br>Bilgisayara ya da arkadaşına karşı</td>
    <td align="center"><img src="docs/oyunlar/yilan.gif" width="256" alt="Yılan"><br><b>Yılan</b><br>Ye, uza, kendine çarpma</td>
    <td align="center"><img src="docs/oyunlar/tugla.gif" width="256" alt="Tuğla Kırma"><br><b>Tuğla Kırma</b><br>Seviye seviye artan tuğla sıraları</td>
  </tr>
  <tr>
    <td align="center"><img src="docs/oyunlar/uzay.gif" width="256" alt="Uzay İstilası"><br><b>Uzay İstilası</b><br>18 uzaylı, sığınaklar, karşı ateş</td>
    <td align="center"><img src="docs/oyunlar/blok.gif" width="256" alt="Blok Yağmuru"><br><b>Blok Yağmuru</b><br>Döndür, yerleştir, satırları sil</td>
    <td align="center"><img src="docs/oyunlar/labirent.gif" width="256" alt="Labirent"><br><b>Labirent</b><br>Her seviyede yeni kazılan labirent</td>
  </tr>
  <tr>
    <td align="center"><img src="docs/oyunlar/kanat.gif" width="256" alt="Kanat"><br><b>Kanat</b><br>Boruların arasından süzül</td>
    <td align="center"><img src="docs/oyunlar/simit.gif" width="256" alt="Simit ve Martı"><br><b>Simit ve Martı</b> ✨<br>Şemsiyeyle martıları kovala</td>
    <td align="center"><img src="docs/oyunlar/kumul.gif" width="256" alt="Kumul Koşusu"><br><b>Kumul Koşusu</b> ✨<br>Kaktüslerin üstünden atla</td>
  </tr>
  <tr>
    <td align="center"><img src="docs/oyunlar/kule.gif" width="256" alt="Kule Ustası"><br><b>Kule Ustası</b> ✨<br>Taşan kısım kesilir, kule daralır</td>
    <td align="center"><img src="docs/oyunlar/tank.gif" width="256" alt="Tank Düellosu"><br><b>Tank Düellosu</b> ✨<br>İki kişilik arena savaşı</td>
    <td align="center"><img src="docs/oyunlar/hafiza.gif" width="256" alt="Hafıza"><br><b>Hafıza</b> ✨<br>Işıklı ve sesli dizi oyunu</td>
  </tr>
</table>

✨ Özgün oyunlar. Görseller `cmake --build build --target gorseller` ile yeniden üretilir.

## Derleme

### Gereksinimler

- C++17 destekleyen bir derleyici: GCC 9+, Clang 10+ ya da Visual Studio 2019+
- CMake 3.16+
- Git (SDL2'yi indirmek için)

SDL2'yi ayrıca kurmana gerek yok: sistemde bulunamazsa CMake onu kaynak koddan
indirip projeyle birlikte statik olarak derler. İlk derleme bu yüzden birkaç dakika sürebilir.

### Windows

```powershell
cmake -B build
cmake --build build --config Release
```

Çalıştırılabilir dosya MinGW / Ninja ile `build\chip8.exe`,
Visual Studio ile `build\Release\chip8.exe` olarak oluşur.

### Linux

```bash
sudo apt install libsdl2-dev   # isteğe bağlı, yoksa kaynak koddan derlenir
cmake -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build
```

Sadece çekirdeği ve testleri SDL olmadan derlemek için: `cmake -B build -DCHIP8_ARAYUZ=OFF`

## Kullanım

```bash
chip8 ornekler/merhaba.ch8               # örnek ROM'u aç
chip8 -p modern -s 1000 oyun.ch8         # modern profil, saniyede 1000 komut
chip8 -t yesil -o 16 oyun.ch8            # yeşil fosfor teması, büyük pencere
chip8 -d oyun.ch8                        # ROM'u assembly olarak listele
chip8 -a oyun.ch8                        # duraklatılmış başla, N ile adım adım
chip8                                    # boş pencere aç, ROM'u sürükleyip bırak
```

### Komut satırı seçenekleri

| Seçenek | Açıklama | Varsayılan |
|---|---|---|
| `-o`, `--olcek <1-40>` | Pencere ölçeği (64×32 × ölçek) | 12 |
| `-s`, `--hiz <komut/sn>` | İşlemci hızı | 700 |
| `-p`, `--profil <ad>` | Uyumluluk profili: `cosmac` ya da `modern` | `cosmac` |
| `--sar` | Ekrandan taşan sprite'ları karşı kenara sar | kapalı |
| `-t`, `--tema <ad>` | `klasik`, `yesil`, `amber`, `mavi`, `gameboy` | `klasik` |
| `--on-renk RRGGBB` | Açık piksel rengi | |
| `--arka-renk RRGGBB` | Arka plan rengi | |
| `-d`, `--ters-derle` | Pencere açmadan ROM'u listele | |
| `-a`, `--adim` | Hata ayıklama: duraklatılmış başla | |
| `-v`, `--surum` | Sürüm bilgisini göster | |
| `-h`, `--yardim` | Yardımı göster | |

### Tuşlar

CHIP-8'in 16 tuşlu tuş takımı klavyenin sol tarafına eşlenmiştir. Tuşlar fiziksel
konumlarıyla okunduğu için Türkçe Q, Türkçe F ve İngilizce klavyelerde aynı çalışır.

```
CHIP-8          Klavye
1 2 3 C         1 2 3 4
4 5 6 D         Q W E R
7 8 9 E         A S D F
A 0 B F         Z X C V
```

### Kısayollar

| Tuş | İşlev |
|---|---|
| `P` | Duraklat / devam (duraklatınca işlemci durumu yazdırılır) |
| `N` | Duraklatılmışken tek komut çalıştır |
| `F1` | ROM'u yeniden başlat |
| `F5` / `F9` | Hızlı kaydet / hızlı yükle (ROM'un yanına `.c8s` dosyası) |
| `Numpad +` / `Page Up` | Hızlandır (+100 komut/sn) |
| `Numpad -` / `Page Down` | Yavaşlat (-100 komut/sn) |
| `ESC` | Çıkış |

## Uyumluluk profilleri

CHIP-8 1977'de COSMAC VIP için yazıldı; sonraki yorumlayıcılar bazı komutları
farklı yorumladı. Oyunlar yazıldıkları yorumlayıcının davranışını beklediği için
bir oyun düzgün çalışmıyorsa diğer profili denemek çoğu zaman sorunu çözer.

| Komut | `cosmac` | `modern` |
|---|---|---|
| `8XY1/2/3` | VF sıfırlanır | VF değişmez |
| `8XY6/E` | VY kaydırılır | VX kaydırılır |
| `FX55/65` | I = I + X + 1 | I değişmez |
| `BNNN` | NNN + V0 | XNN + VX |

## Hata ayıklama

`-a` ile başlatınca ya da `P` ile duraklatınca terminalde işlemcinin durumu görünür,
`N`'ye her basışta bir komut ilerler:

```
PC=0x204  I=0x000  SP=1  DT=00  ST=00
V0=00 V1=00 V2=00 V3=00 V4=00 V5=00 V6=00 V7=00
V8=00 V9=00 VA=42 VB=00 VC=00 VD=00 VE=00 VF=00
Yigin: 0x202
Siradaki: 0x204  A050  LD I, 0x050
```

Geçersiz bir komutla karşılaşılırsa emülatör durur ve hatanın adresini bildirir:
`HATA 0x2A6: Gecersiz komut E1FF`

## Testler

```bash
cmake --build build
ctest --test-dir build --output-on-failure      # ya da: build/chip8_testler
```

Testler 35 komutun tamamını, uyumluluk profillerini, ters derleyiciyi,
durum kaydını ve komut satırı ayrıştırıcısını kapsar. Python 3 kuruluysa `ctest`
ayrıca assembler testlerini çalıştırır ve repodaki oyun ROM'larının kaynak
kodlarıyla güncel olduğunu kontrol eder.

## Proje yapısı

```
include/chip8/     Çekirdeğin başlıkları (Makine, Komut, Uyumluluk...)
src/cekirdek/      Makine, 35 komut, durum kaydı
src/hata_ayiklama/ Ters derleyici, durum dökümü
src/platform/      SDL penceresi, klavye, ses, renkler
src/uygulama/      Ana döngü, komut satırı
src/araclar/       chip8_kayit: pencere açmadan PNG / GIF kaydı
testler/           Test çerçevesi ve testler
oyunlar/           12 oyunun kaynak kodu (.asm) ve ROM'u (.ch8)
ornekler/          Örnek ROM
araclar/           Assembler, oyun derleme ve görsel üretme betikleri
docs/              Belgeler ve oyun görselleri
```

Ayrıntılar için:

- [docs/mimari.md](docs/mimari.md): katmanlar, bellek haritası, atlama tabloları, ana döngü
- [docs/komutlar.md](docs/komutlar.md): 35 komutun başvuru tablosu

## ROM'lar

Bu projenin kendi oyunları [`oyunlar/`](oyunlar) klasöründedir (yukarıdaki galeri).
`ornekler/merhaba.ch8` ise küçük bir demodur: çerçeve, yazı ve
kenarlara çarptıkça bip çalan bir top. ROM'un nasıl üretildiği `araclar/merhaba_rom.py`
dosyasında görülebilir.

Başka oyunlar ve test ROM'ları için GitHub'da "chip8 roms" ve "chip8 test suite"
aramaları birçok ücretsiz derleme bulur. İndirdiğin ROM'ları `roms/` klasörüne
koyabilirsin; bu klasördeki `.ch8` dosyaları repoya eklenmez.

## Sonraki adım

CHIP-8'den sonra doğal ilerleme bir **Game Boy (DMG)** emülatörüdür: daha geniş bir
komut kümesi, bellek bankaları, kesmeler ve gerçek bir grafik işlemcisi.

## Lisans

[MIT](LICENSE)
