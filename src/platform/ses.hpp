#pragma once

#include <atomic>
#include <cstdint>

namespace chip8 {

// Ses zamanlayıcısı çalışırken kare dalga bip sesi üretir.
// Ses aygıtı açılamazsa program sessiz devam eder.
class Ses {
  public:
    Ses();
    ~Ses();

    Ses(const Ses&) = delete;
    Ses& operator=(const Ses&) = delete;

    void calsin(bool acik) { caliyor_ = acik; }

  private:
    // SDL ses iş parçacığından çağrılır, tamponu örneklerle doldurur
    static void sesGeriCagrisi(void* kullanici, std::uint8_t* tampon, int uzunluk);
    void ornekleriUret(std::int16_t* ornekler, int sayi);

    std::uint32_t aygit_ = 0;
    std::atomic<bool> caliyor_{false};

    // Sadece ses iş parçacığında kullanılır
    double faz_ = 0.0;
    double genlik_ = 0.0;
};

} // namespace chip8
