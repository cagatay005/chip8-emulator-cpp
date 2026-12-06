#pragma once

#include <cstdint>
#include <string>
#include <vector>

namespace chip8 {

// 24 bit RGB görüntüyü PNG olarak kaydeder. Harici kütüphane kullanmaz:
// sıkıştırma yapılmaz (deflate "stored" blokları), dosya biraz büyük olur ama her
// görüntüleyici açar. pikseller: satır satır, her piksel için R, G, B baytları.
// Yazılamazsa std::runtime_error fırlatır.
void pngKaydet(const std::string& dosyaYolu, int genislik, int yukseklik,
               const std::vector<std::uint8_t>& pikseller);

} // namespace chip8
