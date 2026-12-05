#pragma once

namespace chip8 {

// CHIP-8 yorumlayıcıları yıllar içinde bazı komutları farklı yorumladı.
// Oyunlar yazıldıkları yorumlayıcının davranışını beklediği için bu farklar ayarlanabilir.
struct Uyumluluk {
    // 8XY1 / 8XY2 / 8XY3 sonrası VF = 0 olur
    bool vfSifirla = true;

    // 8XY6 / 8XYE kaydırırken kaynak VY'dir (false: VX kendisi kaydırılır)
    bool kaydirmaVyKullanir = true;

    // FX55 / FX65 sonrası I = I + X + 1 olur (false: I değişmez)
    bool bellekIndeksiArtar = true;

    // BNNN, V0 yerine VX kullanır: BXNN -> XNN + VX
    bool atlamaVxKullanir = false;

    // Sprite ekran kenarından taşarsa kırpılır (false: karşı kenardan devam eder)
    bool kenardaKirp = true;

    // 1977 COSMAC VIP üzerindeki orijinal yorumlayıcı
    static constexpr Uyumluluk cosmac() { return Uyumluluk{}; }

    // SUPER-CHIP ve günümüz yorumlayıcılarının çoğu
    static constexpr Uyumluluk modern()
    {
        Uyumluluk u;
        u.vfSifirla = false;
        u.kaydirmaVyKullanir = false;
        u.bellekIndeksiArtar = false;
        u.atlamaVxKullanir = true;
        u.kenardaKirp = true;
        return u;
    }
};

} // namespace chip8
