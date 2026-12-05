#pragma once

#include "chip8/makine.hpp"
#include "platform/pencere.hpp"
#include "platform/ses.hpp"

#include <string>

namespace chip8 {

// Ana döngü: olayları işler, işlemciyi ve zamanlayıcıları doğru hızda çalıştırır, ekranı çizer
class Emulator {
  public:
    Emulator(Makine& makine, Pencere& pencere, Ses& ses, int komutHizi);

    // Pencere başlığında gösterilecek bilgiler. ROM yolu hızlı kayıt dosyası için de kullanılır.
    void bilgiAyarla(const std::string& romYolu, const std::string& profilAdi);

    // Hata ayıklama: emülatör duraklatılmış başlar, N ile adım adım ilerlenir
    void duraklatilmisBasla();

    // Pencere kapanana kadar döner
    void calistir();

  private:
    void kareIsle();
    void kisayoluUygula(Kisayol kisayol);
    void basligiGuncelle();
    void birakilanRomuYukle(const std::string& yol);
    std::string kayitDosyasi() const;
    void hizliKaydet();
    void hizliYukle();

    Makine& makine_;
    Pencere& pencere_;
    Ses& ses_;
    int komutHizi_;            // saniyedeki komut sayısı
    double komutBirikimi_ = 0; // karelere tam bölünmeyen komut kesirleri burada birikir
    bool duraklatildi_ = false;
    bool hataBildirildi_ = false;

    std::string romYolu_;
    std::string romAdi_;
    std::string profilAdi_;
    int fps_ = 0;
};

} // namespace chip8
