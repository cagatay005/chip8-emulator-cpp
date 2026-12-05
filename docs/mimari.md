# Mimari

Bu belge emülatörün nasıl katmanlara ayrıldığını ve bir CHIP-8 komutunun
baştan sona nasıl çalıştırıldığını anlatır.

## Katmanlar

Proje dört katmandan oluşur. Oklar "kullanır" anlamına gelir; bağımlılık hep
aşağı doğrudur, çekirdek hiçbir şeye bağlı değildir.

```mermaid
flowchart TD
    U["uygulama<br/>main, Emulator, Secenekler"]
    P["platform<br/>Pencere, Ses, Klavye, Renkler"]
    H["hata_ayiklama<br/>ters derleyici, durum dökümü"]
    C["cekirdek<br/>Makine, Komut, Uyumluluk"]
    S[("SDL2")]
    T["testler"]

    U --> P
    U --> H
    U --> C
    P --> C
    P --> S
    H --> C
    T --> C
    T --> H
```

| Katman | Klasör | Görevi | SDL'e bağlı mı? |
|---|---|---|---|
| Çekirdek | `include/chip8`, `src/cekirdek` | Bellek, yazmaçlar, 35 komut, zamanlayıcılar | Hayır |
| Hata ayıklama | `src/hata_ayiklama` | Ters derleyici, durum dökümü | Hayır |
| Platform | `src/platform` | Pencere, çizim, klavye, ses | Evet |
| Uygulama | `src/uygulama` | Ana döngü, komut satırı, kısayollar | Evet |

Çekirdek ekran, ses ya da klavye hakkında hiçbir şey bilmez. Ekranı bir bayt
dizisi olarak tutar, tuşları `tusBas()` / `tusBirak()` ile alır. Bu sayede:

- testler pencere açmadan çekirdeği doğrudan çalıştırabilir,
- CI'da SDL olmadan derlenebilir (`-DCHIP8_ARAYUZ=OFF`),
- ileride başka bir ön yüz (ör. terminal ya da web) eklemek kolaydır.

## Klasör yapısı

```
chip8-emulator-cpp/
├── include/chip8/        Çekirdeğin dışa açık başlıkları
│   ├── makine.hpp        Makine sınıfı (sanal CHIP-8 bilgisayarı)
│   ├── komut.hpp         16 bitlik komutu alanlarına ayırma
│   ├── sabitler.hpp      Bellek boyutu, ekran çözünürlüğü...
│   ├── yazitipi.hpp      0-F karakter desenleri
│   ├── uyumluluk.hpp     Quirk ayarları ve profiller
│   ├── ters_derleyici.hpp
│   └── hata_ayiklayici.hpp
├── src/
│   ├── cekirdek/         makine.cpp, komutlar.cpp
│   ├── hata_ayiklama/    ters_derleyici.cpp, hata_ayiklayici.cpp
│   ├── platform/         pencere, klavye, ses, renkler
│   └── uygulama/         main, emulator, secenekler
├── testler/              Bağımlılıksız test çerçevesi ve testler
└── docs/                 Belgeler
```

## Bellek haritası

CHIP-8'in 4 KB belleği vardır. Programlar `0x200` adresinden başlar; altındaki
alan eskiden yorumlayıcının kendisine aitti, biz orada sadece yazı tipini tutuyoruz.

```
0x000 ┌─────────────────────────┐
      │ (boş)                   │
0x050 ├─────────────────────────┤
      │ Yazı tipi: 16 × 5 bayt  │  "0".."F" desenleri
0x0A0 ├─────────────────────────┤
      │ (boş)                   │
0x200 ├─────────────────────────┤
      │ ROM                     │  program buraya yüklenir
      │                         │  (en fazla 3584 bayt)
0xFFF └─────────────────────────┘
```

Bellek dışındaki durum `Makine` sınıfının üyelerinde tutulur:

| Üye | CHIP-8 karşılığı |
|---|---|
| `yazmaclar_[16]` | V0 - VF (VF aynı zamanda bayrak) |
| `indeks_` | I |
| `programSayaci_` | PC |
| `yigin_[16]`, `yiginIsaretcisi_` | Çağrı yığını, SP |
| `gecikmeZamanlayici_`, `sesZamanlayici_` | DT, ST |
| `ekran_[64 × 32]` | Görüntü tamponu, her eleman bir piksel |
| `tuslar_[16]` | Tuş takımının durumu |

## Getir - çöz - çalıştır

`Makine::adim()` tek bir komutu işler:

```mermaid
flowchart LR
    A["getir()<br/>bellek[PC], bellek[PC+1]"] --> B["PC += 2"]
    B --> C["çöz<br/>ANA_TABLO[grup]"]
    C --> D["çalıştır<br/>(this->*isleyici)(komut)"]
```

1. **Getir:** program sayacındaki iki bayt birleştirilir (büyük uçlu: önce yüksek bayt).
2. **Çöz:** `Komut` yapısı 16 biti alanlarına ayırır:

   ```
   0xD 1 2 5
     │ │ │ └─ n   (4 bit)
     │ │ └─── y   (4 bit, yazmaç)
     │ └───── x   (4 bit, yazmaç)
     └─────── grup (komut ailesi)

   nn  = alt 8 bit  (0x25)
   nnn = alt 12 bit (0x125)
   ```

3. **Çalıştır:** grup numarası atlama tablosunda sıra numarası olarak kullanılır.

## Atlama tabloları

Uzun bir `switch` yerine üye fonksiyon işaretçisi dizileri kullanılır. Bir komut
en fazla iki tablodan geçer:

```mermaid
flowchart TD
    K["Komut 0x8124"] --> A["ANA_TABLO[0x8]"]
    A -->|grup8| B["ARITMETIK_TABLO[0x4]"]
    B --> C["eldeIleTopla()"]

    K2["Komut 0xF333"] --> A2["ANA_TABLO[0xF]"]
    A2 -->|grupF| B2["F_TABLO[0x33]"]
    B2 --> C2["bcdYaz()"]
```

| Tablo | Boyut | Sıra numarası | Kullanıldığı yer |
|---|---|---|---|
| `ANA_TABLO` | 16 | üst 4 bit (grup) | tüm komutlar |
| `ARITMETIK_TABLO` | 16 | alt 4 bit (n) | 8XYN |
| `F_TABLO` | 256 | alt 8 bit (nn) | FXNN |

0 ve E gruplarında sadece ikişer komut olduğu için küçük birer `switch` yeterlidir.
Tablolarda boş kalan her giriş `bilinmeyenKomut()`'a gider.

## Ana döngü ve zamanlama

`Emulator::calistir()` saniyede 60 kare döner. Her karede:

```mermaid
sequenceDiagram
    participant E as Emulator
    participant P as Pencere
    participant M as Makine
    participant S as Ses

    E->>P: olaylariIsle() (tuşlar, kısayollar, sürükle-bırak)
    loop hız / 60 kez
        E->>M: adim()
    end
    E->>M: zamanlayicilariGuncelle()
    E->>S: calsin(sesCaliyor())
    E->>P: ciz(ekran)
    E->>E: sonraki kareye kadar bekle
```

- İşlemci hızı ile zamanlayıcılar birbirinden bağımsızdır: hız değişse de
  zamanlayıcılar hep 60 Hz azalır, oyunun zamanlaması bozulmaz.
- 700 / 60 tam sayı olmadığı için artan kesirler `komutBirikimi_` içinde toplanır.
- Zaman `SDL_GetPerformanceCounter` ile ölçülür. 100 ms'den fazla geride
  kalınırsa (pencere sürüklendi vb.) yetişmeye çalışılmaz.

## Ses

`Ses` sınıfı SDL'in ses iş parçacığında 440 Hz kare dalga üretir. Ana iş
parçacığı ile tek ortak değişken `std::atomic<bool> caliyor_`'dur. Açılıp
kapanırken genlik birkaç milisaniyede değişir, böylece "çıt" sesi duyulmaz.

## Uyumluluk (quirks)

Farklı CHIP-8 yorumlayıcıları bazı komutları farklı yorumlar. `Uyumluluk`
yapısı bu farkları tek tek açıp kapatır; komutlar çalışırken bu ayarlara bakar.

| Ayar | Komut | `cosmac` | `modern` |
|---|---|---|---|
| `vfSifirla` | 8XY1/2/3 | VF = 0 | değişmez |
| `kaydirmaVyKullanir` | 8XY6/E | VY kaydırılır | VX kaydırılır |
| `bellekIndeksiArtar` | FX55/65 | I += X + 1 | değişmez |
| `atlamaVxKullanir` | BNNN | NNN + V0 | XNN + VX |
| `kenardaKirp` | DXYN | kırpılır | kırpılır |

## Hata yönetimi

Geçersiz komut, yığın taşması ve boş yığından dönüş sessizce geçilmez:
`hataBildir()` mesajı adresle birlikte kaydeder ve makine durur.
Emülatör hatayı ve işlemci durumunu konsola yazar, başlıkta **HATA** gösterir.
F1 ile ROM yeniden başlatılabilir.

## Testler

`testler/` klasöründeki çerçeve harici kütüphane gerektirmez. `TEST(ad)` ile
tanımlanan her test program başlarken kendini bir listeye ekler; `test_main.cpp`
listeyi çalıştırır ve bir test bile kalırsa 1 ile çıkar. Böylece CI başarısız
testi hata olarak görür.
