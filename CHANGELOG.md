# Değişiklik Günlüğü

Bu dosyadaki tüm önemli değişiklikler burada listelenir.
Biçim [Keep a Changelog](https://keepachangelog.com/tr-TR/1.1.0/) önerisine,
sürüm numaraları [Anlamsal Sürümleme](https://semver.org/lang/tr/) kurallarına uyar.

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

[1.0.0]: https://github.com/cagatay005/chip8-emulator-cpp/releases/tag/v1.0.0
