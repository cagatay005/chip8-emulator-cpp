#include "platform/ses.hpp"

#include <SDL.h>

#include <algorithm>
#include <iostream>

namespace chip8 {

static constexpr int ORNEKLEME_HIZI = 44100;
static constexpr double FREKANS = 440.0; // La notası
static constexpr double SES_SEVIYESI = 3000.0;
static constexpr double GECIS_ADIMI = 30.0; // açılıp kapanırken çıt sesi olmasın diye yumuşak geçiş

Ses::Ses()
{
    if (SDL_InitSubSystem(SDL_INIT_AUDIO) != 0) {
        std::cerr << "Uyari: ses baslatilamadi (" << SDL_GetError() << "), sessiz devam ediliyor\n";
        return;
    }

    SDL_AudioSpec istenen{};
    istenen.freq = ORNEKLEME_HIZI;
    istenen.format = AUDIO_S16SYS;
    istenen.channels = 1;
    istenen.samples = 512;
    istenen.callback = &Ses::sesGeriCagrisi;
    istenen.userdata = this;

    aygit_ = SDL_OpenAudioDevice(nullptr, 0, &istenen, nullptr, 0);
    if (aygit_ == 0) {
        std::cerr << "Uyari: ses aygiti acilamadi (" << SDL_GetError()
                  << "), sessiz devam ediliyor\n";
        SDL_QuitSubSystem(SDL_INIT_AUDIO);
        return;
    }

    SDL_PauseAudioDevice(aygit_, 0);
}

Ses::~Ses()
{
    if (aygit_ != 0) {
        SDL_CloseAudioDevice(aygit_);
        SDL_QuitSubSystem(SDL_INIT_AUDIO);
    }
}

void Ses::sesGeriCagrisi(void* kullanici, std::uint8_t* tampon, int uzunluk)
{
    auto* ses = static_cast<Ses*>(kullanici);
    ses->ornekleriUret(reinterpret_cast<std::int16_t*>(tampon),
                       uzunluk / static_cast<int>(sizeof(std::int16_t)));
}

// Kare dalga: periyodun ilk yarısı +genlik, ikinci yarısı -genlik
void Ses::ornekleriUret(std::int16_t* ornekler, int sayi)
{
    const double hedefGenlik = caliyor_ ? SES_SEVIYESI : 0.0;
    const double fazArtisi = FREKANS / ORNEKLEME_HIZI;

    for (int i = 0; i < sayi; ++i) {
        if (genlik_ < hedefGenlik) {
            genlik_ = std::min(genlik_ + GECIS_ADIMI, hedefGenlik);
        } else if (genlik_ > hedefGenlik) {
            genlik_ = std::max(genlik_ - GECIS_ADIMI, hedefGenlik);
        }

        double deger = faz_ < 0.5 ? genlik_ : -genlik_;
        ornekler[i] = static_cast<std::int16_t>(deger);

        faz_ += fazArtisi;
        if (faz_ >= 1.0) {
            faz_ -= 1.0;
        }
    }
}

} // namespace chip8
