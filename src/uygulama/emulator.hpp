#pragma once

#include "chip8/makine.hpp"
#include "platform/pencere.hpp"

namespace chip8 {

// Ana döngü: olayları işler, işlemciyi ve zamanlayıcıları doğru hızda çalıştırır, ekranı çizer
class Emulator {
  public:
    Emulator(Makine& makine, Pencere& pencere, int komutHizi);

    // Pencere kapanana kadar döner
    void calistir();

  private:
    void kareIsle();

    Makine& makine_;
    Pencere& pencere_;
    int komutHizi_;            // saniyedeki komut sayısı
    double komutBirikimi_ = 0; // karelere tam bölünmeyen komut kesirleri burada birikir
};

} // namespace chip8
