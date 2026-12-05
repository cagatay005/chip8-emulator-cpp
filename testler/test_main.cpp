#include "test_cercevesi.hpp"

#include <exception>
#include <iostream>

int main()
{
    int basarili = 0;
    int basarisiz = 0;

    for (const auto& kayit : test::kayitliTestler()) {
        try {
            kayit.fonksiyon();
            ++basarili;
            std::cout << "[ GECTI ] " << kayit.ad << "\n";
        } catch (const test::TestHatasi& hata) {
            ++basarisiz;
            std::cout << "[ KALDI ] " << kayit.ad << "\n          " << hata.mesaj << "\n";
        } catch (const std::exception& hata) {
            ++basarisiz;
            std::cout << "[ KALDI ] " << kayit.ad << "\n          istisna: " << hata.what() << "\n";
        }
    }

    std::cout << "\n" << basarili << " test gecti, " << basarisiz << " test kaldi.\n";
    return basarisiz == 0 ? 0 : 1;
}
