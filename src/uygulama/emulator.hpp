#pragma once

#include "chip8/makine.hpp"
#include "platform/pencere.hpp"
#include "platform/ses.hpp"

namespace chip8 {

// Ana döngü: olayları işler, işlemciyi ve zamanlayıcıları doğru hızda çalıştırır, ekranı çizer
class Emulator {
  public:
    Emulator(Makine& makine, Pencere& pencere, Ses& ses, int komutHizi);

    // Hata ayıklama: emülatör duraklatılmış başlar, N ile adım adım ilerlenir
    void duraklatilmisBasla();

    // Pencere kapanana kadar döner
    void calistir();

  private:
    void kareIsle();
    void kisayoluUygula(Kisayol kisayol);

    Makine& makine_;
    Pencere& pencere_;
    Ses& ses_;
    int komutHizi_;            // saniyedeki komut sayısı
    double komutBirikimi_ = 0; // karelere tam bölünmeyen komut kesirleri burada birikir
    bool duraklatildi_ = false;
    bool hataBildirildi_ = false;
};

} // namespace chip8
