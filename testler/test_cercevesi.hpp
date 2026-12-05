#pragma once

// Harici kütüphane gerektirmeyen küçük bir test çerçevesi.
//
// Kullanım:
//   TEST(toplama_calisir) {
//       KONTROL(1 + 1 == 2);
//       KONTROL_ESIT(2 + 2, 4);
//   }

#include <string>
#include <vector>

namespace test {

struct TestKaydi {
    const char* ad;
    void (*fonksiyon)();
};

// Tüm testler program başlarken bu listeye kendini ekler
inline std::vector<TestKaydi>& kayitliTestler()
{
    static std::vector<TestKaydi> liste;
    return liste;
}

struct Kaydedici {
    Kaydedici(const char* ad, void (*fonksiyon)()) { kayitliTestler().push_back({ad, fonksiyon}); }
};

// Başarısız kontrol bu hatayı fırlatır, test çalıştırıcı yakalar
struct TestHatasi {
    std::string mesaj;
};

inline std::string konum(const char* dosya, int satir)
{
    return std::string(dosya) + ":" + std::to_string(satir);
}

} // namespace test

#define TEST(ad)                                                                                   \
    static void ad();                                                                              \
    static const test::Kaydedici ad##_kaydi(#ad, ad);                                              \
    static void ad()

#define KONTROL(kosul)                                                                             \
    do {                                                                                           \
        if (!(kosul)) {                                                                            \
            throw test::TestHatasi{test::konum(__FILE__, __LINE__) + "  KONTROL(" #kosul ")"};     \
        }                                                                                          \
    } while (0)

#define KONTROL_ESIT(beklenen, gercek)                                                             \
    do {                                                                                           \
        auto beklenen_ = (beklenen);                                                               \
        auto gercek_ = (gercek);                                                                   \
        if (static_cast<long long>(beklenen_) != static_cast<long long>(gercek_)) {                \
            throw test::TestHatasi{test::konum(__FILE__, __LINE__) + "  " #gercek " beklenen " +   \
                                   std::to_string(static_cast<long long>(beklenen_)) +             \
                                   ", gelen " + std::to_string(static_cast<long long>(gercek_))};  \
        }                                                                                          \
    } while (0)
