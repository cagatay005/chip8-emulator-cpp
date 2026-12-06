# CHIP-8 Oyunları

Bu klasörde emülatör için yazdığımız oyunlar bulunur. Her oyun kendi klasöründedir:

```
oyunlar/
├── ortak/          Oyunların paylaştığı kod (skor yazdırma, bekleme, rastgele)
└── <oyun>/
    ├── <oyun>.asm  Kaynak kod (Türkçe etiketler ve yorumlar)
    └── <oyun>.ch8  Derlenmiş ROM
```

> 🚧 Oyunlar adım adım ekleniyor.

## Oynamak

Derlenmiş `.ch8` dosyaları repoda olduğu için oynamak için ek bir araç gerekmez:

```bash
chip8 oyunlar/pong/pong.ch8
```

ya da `.ch8` dosyasını emülatör penceresine sürükleyip bırakın.

## Kurallar

Oyunlar her iki uyumluluk profilinde (`cosmac` ve `modern`) aynı çalışacak şekilde yazılır.
Bunun için profile göre farklı davranan komutlar kullanılmaz:

- `8XY6` / `8XYE` sadece X = Y iken kullanılır
- `FX55` / `FX65` sonrasında I yazmacının değerine güvenilmez
- `BNNN` kullanılmaz

## Planlanan oyunlar

| Oyun | Tür |
|---|---|
| Pong | Klasik, bilgisayar rakipli |
| Yılan | Klasik |
| Tuğla Kırma | Klasik |
| Uzay İstilası | Klasik |
| Blok Yağmuru | Klasik, Tetris benzeri |
| Labirent | Klasik, rastgele üretilen |
| Kanat | Klasik, Flappy Bird benzeri |
| Simit ve Martı | Özgün |
| Kumul Koşusu | Özgün |
| Kule Ustası | Özgün |
| Tank Düellosu | Özgün, iki kişilik |
| Hafıza | Özgün, sesli ve ışıklı |
