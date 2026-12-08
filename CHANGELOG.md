# Değişiklik Günlüğü

Bu dosyadaki tüm önemli değişiklikler burada listelenir.
Biçim [Keep a Changelog](https://keepachangelog.com/tr-TR/1.1.0/) önerisine,
sürüm numaraları [Anlamsal Sürümleme](https://semver.org/lang/tr/) kurallarına uyar.

## [1.1.0] - 2026-12-08

Oyun sürümü: kendi assembler'ımız ve onunla yazılmış 12 oyun.

### Oyunlar
- Klasik oyunların yeniden yorumu: Pong (bilgisayar rakipli ya da iki kişilik), Yılan,
  Tuğla Kırma, Uzay İstilası, Blok Yağmuru (Tetris benzeri), Labirent (her seviyede
  rastgele üretilen), Kanat (Flappy Bird benzeri)
- Özgün oyunlar: Simit ve Martı, Kumul Koşusu, Kule Ustası, Tank Düellosu (iki kişilik),
  Hafıza (sesli ve ışıklı)
- Oyunların paylaştığı ortak kütüphane: sabit hızlı oyun döngüsü, ses, sayı ve harf çizme
- Bütün oyunlar varsayılan hızda (saniyede 700 komut) ve iki uyumluluk profilinde de
  aynı çalışır; botlarla oynatılarak ve 20 dakikalık rastgele tuş testleriyle denendi
- `oyunlar/README.md`: kontroller, kurallar ve kendi oyununu yazma rehberi

### Araçlar
- CHIP-8 assembler'ı (`araclar/c8asm.py`): iki geçişli, etiketler, ifadeli sabitler
  (`.TANIM`), veri yönergeleri (`.DB`, `.DW`, `.BOSLUK`) ve dosya ekleme (`.EKLE`)
- `araclar/oyunlari_derle.py`: bütün oyunları derler; `--kontrol` ile repodaki
  ROM'ların kaynak koduyla güncel olduğunu doğrular
- `chip8_kayit`: pencere açmadan ROM çalıştırıp PNG ekran görüntüsü ya da animasyonlu
  GIF kaydeden araç; tuş senaryosu (`--tus "60-120:5,200:A"`) desteği. PNG ve GIF
  kodlayıcıları harici kütüphane kullanmaz
- `araclar/gorselleri_uret.py`: README'deki oyun GIF ve PNG'lerini tek komutla üretir

### Değişenler
- `--ters-derle` çıktısı artık sadece assembly satırlarından oluşur (sürüm ve ROM
  bilgisi yazılmaz); çıktı doğrudan `.asm` dosyası olarak kaydedilebilir

### Geliştirme
- CMake hedefleri: `oyunlar` (oyunları derler) ve `gorseller` (görselleri üretir)
- `ctest`'e assembler testleri (16 test, ters derleyiciyle gidiş-dönüş dahil) ve
  oyun ROM'larının güncelliği kontrolü eklendi
- README'ye oyun galerisi eklendi

## [1.0.0] - 2026-12-06

İlk kararlı sürüm.

### Çekirdek
- CHIP-8'in 35 komutunun tamamı
- 4 KB bellek, 16 yazmaç, 16 seviyeli çağrı yığını, yerleşik 0-F yazı tipi
- Üç seviyeli atlama tablosu ile komut yönlendirme (`ANA_TABLO`, `ARITMETIK_TABLO`, `F_TABLO`)
- 60 Hz gecikme ve ses zamanlayıcıları
- Uyumluluk profilleri: `cosmac` (orijinal) ve `modern`, ayrıca ekran kenarında sarma
- Geçersiz komut, yığın taşması ve boş yığından dönüşte adresli hata bildirimi
- Durum kaydetme ve yükleme (`.c8s` dosya biçimi, sürüm 1)

### Arayüz
- SDL2 penceresi, ölçeklenebilir görüntü, 5 renk teması ve özel renkler
- Klavye dilinden bağımsız tuş eşleme (scancode)
- 440 Hz kare dalga bip sesi, yumuşak açılış/kapanış
- Sabit adımlı ana döngü: ayarlanabilir işlemci hızı, 60 kare/sn
- Kısayollar: duraklat (P), tek adım (N), yeniden başlat (F1), hızlı kaydet/yükle (F5/F9), hız ayarı
- Sürükle-bırak ile ROM açma
- Pencere başlığında ROM adı, profil, hız, FPS ve durum

### Hata ayıklama
- Ters derleyici ve `--ters-derle` modu
- Adım adım çalıştırma ve işlemci durumu dökümü (`--adim`)

### Geliştirme
- CMake derleme sistemi; SDL2 sistemde yoksa kaynak koddan derlenir
- Harici kütüphane gerektirmeyen test çerçevesi ve 79 test
- GitHub Actions: Linux (gcc, clang), Windows (MSVC) ve kod biçimi kontrolü
- Belgeler: mimari genel bakış ve komut başvuru tablosu
- Örnek ROM (`ornekler/merhaba.ch8`) ve onu üreten Python betiği

[1.1.0]: https://github.com/cagatay005/chip8-emulator-cpp/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/cagatay005/chip8-emulator-cpp/releases/tag/v1.0.0
