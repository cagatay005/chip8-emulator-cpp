# CHIP-8 Oyunları

Bu klasörde emülatör için sıfırdan yazdığımız 12 oyun var: yedisi klasiklerin
yeniden yorumu, beşi tamamen özgün. Hepsi Türkçe etiketlerle CHIP-8 assembly'sinde
yazıldı ve repodaki assembler (`araclar/c8asm.py`) ile derlendi.

```
oyunlar/
├── ortak/            Oyunların paylaştığı kod (bekleme, ses, sayı ve harf çizme)
└── <oyun>/
    ├── <oyun>.asm    Kaynak kod
    └── <oyun>.ch8    Derlenmiş ROM
```

## Oynamak

Derlenmiş `.ch8` dosyaları repoda olduğu için ek bir araç gerekmez:

```bash
chip8 oyunlar/yilan/yilan.ch8          # Linux / macOS
build\chip8.exe oyunlar\yilan\yilan.ch8   # Windows
```

ya da `.ch8` dosyasını emülatör penceresine sürükleyip bırakın. Oyunlar varsayılan
hızda (saniyede 700 komut) ve iki uyumluluk profilinde de (`cosmac`, `modern`)
aynı oynanır. Oyun bitince sonuç ekranından bir tuşla yeniden başlanır.

Tuşlar klavyenin sol tarafındaki 4×4 bloktur. Aşağıdaki tablolarda **PC klavyesindeki**
tuşlar yazıyor:

```
PC klavyesi     CHIP-8
1 2 3 4         1 2 3 C
Q W E R         4 5 6 D
A S D F         7 8 9 E
Z X C V         A 0 B F
```

## Oyunlar

| Oyun | Tür | Kontroller | Amaç |
|---|---|---|---|
| [Pong](pong/pong.asm) | Klasik, 1-2 kişi | Sol: `1` / `Q`, sağ: `4` / `R` | 9 sayıya ilk ulaşan kazanır |
| [Yılan](yilan/yilan.asm) | Klasik | `W` `A` `S` `D` | Yemleri ye, duvara ve kendine çarpma |
| [Tuğla Kırma](tugla/tugla.asm) | Klasik | `A` `D` | Bütün tuğlaları kır, topu düşürme |
| [Uzay İstilası](uzay/uzay.asm) | Klasik | `A` `D`, `W` ateş | Uzaylılar inmeden hepsini vur |
| [Blok Yağmuru](blok/blok.asm) | Klasik, Tetris benzeri | `A` `D`, `W` döndür, `S` düşür | Satırları doldurup sil |
| [Labirent](labirent/labirent.asm) | Klasik, rastgele | `W` `A` `S` `D` | Süre bitmeden çıkışı bul |
| [Kanat](kanat/kanat.asm) | Klasik, Flappy Bird benzeri | `W` kanat çırp | Boruların arasından geç |
| [Simit ve Martı](simit/simit.asm) | **Özgün** | `A` `D`, `W` şemsiye | Martıları kovala, simitleri koru |
| [Kumul Koşusu](kumul/kumul.asm) | **Özgün** | `W` zıpla | Kaktüslerin üstünden atla, uzağa koş |
| [Kule Ustası](kule/kule.asm) | **Özgün** | `W` bırak | Blokları üst üste dizip kuleyi yükselt |
| [Tank Düellosu](tank/tank.asm) | **Özgün**, 2 kişi | Aşağıda | Rakip tankı 5 kez vur |
| [Hafıza](hafiza/hafiza.asm) | **Özgün**, sesli | `1` `2` `Q` `W` | Yanan kutuların sırasını tekrarla |

### Pong
Açılışta `1` tek kişilik (sağ raket bilgisayarda), `2` iki kişilik oyunu seçer.
Bilgisayar topu sadece kendi yarı sahasına geçince görür ve her turda hareket
etmez, yani yenilebilir.

### Yılan
31×12 hücrelik alanda yılan her yemde iki hücre uzar. Her 5 yemde hızlanır.
Rekor sağ üstte durur ve oyun yeniden başlasa da korunur.

### Tuğla Kırma
Top raketin sol yarısına gelirse sola, sağ yarısına gelirse sağa seker. 3 can var.
Her seviyede bir sıra tuğla daha eklenir (en fazla 6) ve top hızlanır.

### Uzay İstilası
18 uzaylı sağa sola kayar, kenara değince bir sıra iner; arada sana ateş ederler.
Ekranda aynı anda tek mermin olabilir. Üst sıra 3, orta sıra 2, alt sıra 1 puan.

### Blok Yağmuru
10×15 hücrelik kuyuda yedi parça. Duvara dayanan parça döndürülünce bir hücre
içeri itilmeyi dener. Tek seferde silinen satır sayısına göre 1, 3, 5, 8 puan, hız ile
çarpılır. Her 10 satırda hız artar, sağda sıradaki parça görünür.

### Labirent
Her seviyede 15×6 hücrelik yeni bir labirent kazılır (her noktadan çıkışa tek yol
vardır). İlk seviyede 45 saniye var, her seviyede 2 saniye azalır (en az 20).

### Kanat
Her `W` basışı kuşu yukarı iter, yerçekimi aşağı çeker. Boru geçitleri rastgele
yüksekliktedir. Yere ya da boruya değmek oyunu bitirir.

### Simit ve Martı
Simitçisin, tablanda 6 simit var. Martılar tepede uçup bir simite dalar. Dalan
martının altına gidip **tam zamanında** şemsiyeyi açarsan martı kaçar (1 puan).
Şemsiye kısa süre açık kalır, sonra bir süre açılamaz; kapalıyken altında durmak
işe yaramaz, martı simiti elinden kapar. 10 ve 25 puanda yeni martı gelir, her
15 puanda fırından taze simit çıkar. Simitler biterse oyun biter.

### Kumul Koşusu
Koşucu sabit, büyük kaktüs, küçük kaktüs ve kum tepeleri üstüne gelir. Skor koşulan
mesafedir (saniyede 2). 100'den sonra engeller hızlanır.

### Kule Ustası
Üstte kayan blok sırayla bir soldan bir sağdan gelir. Bırakınca alttaki katın
dışına taşan kısım kesilip düşer ve kule daralır. 1 piksele kadar kaymış blok tam
üste oturtulur (mükemmel). Kule yükseldikçe görüntü aşağı kayar, her 8 katta blok
hızlanır.

### Tank Düellosu
İki kişiliktir. Her basış tankı 90° döndürür, her tankın aynı anda bir mermisi olabilir.

| | Sola dön | Sağa dön | İlerle | Ateş |
|---|---|---|---|---|
| 1. oyuncu | `A` | `D` | `W` | `Q` |
| 2. oyuncu | `1` | `3` | `2` | `4` |

Arena 180° simetrik, iki oyuncu da aynı duvarları görür. Mermiler duvarlarda
patlar, rakibi vuran 1 puan alır.

### Hafıza
Dört kutunun yeri tuşların yerine denk gelir: `1` sol üst, `2` sağ üst, `Q` sol alt,
`W` sağ alt. Her kutunun ses süresi farklıdır. Her turda dizi bir uzar ve gösterim
hızlanır. Skor, tamamlanan en uzun dizidir.

## Kendi oyununu yazmak

### Derleme

```bash
python araclar/c8asm.py oyunum.asm -o oyunum.ch8   # tek dosya
python araclar/oyunlari_derle.py                  # oyunlar/ altındaki bütün oyunlar
python araclar/oyunlari_derle.py --kontrol        # .ch8 dosyaları kaynakla aynı mı
```

CMake de aynı işi yapar: `cmake --build build --target oyunlar`. `ctest`, repodaki
ROM'ların kaynaklarıyla güncel olduğunu da kontrol eder.

README'deki oyun görselleri (`docs/oyunlar/`) şöyle yeniden üretilir:

```bash
cmake --build build --target gorseller
python araclar/gorselleri_uret.py yilan        # ya da sadece bir oyun
```

Her oyunun tuş senaryosu `araclar/gorsel_senaryolari.json` dosyasındadır.

### Assembler

Komutlar Cowgod'un söz dizimiyle yazılır (`LD V0, 5`, `DRW V1, V2, 8`, `SKNP VD` ...).
Bunlara ek olarak:

| Yazım | Anlamı |
|---|---|
| `etiket:` | Adres etiketi (ileriye de başvurulabilir) |
| `.TANIM AD deger` | Sabit; ifadelerde kullanılabilir (`KUS_X - 4`, `4 * (SATIR - 1)`) |
| `.DB 1, 0x20, 0b1010` | Bayt verisi |
| `.DW 0x1234` | 16 bitlik veri |
| `.BOSLUK n` | n tane sıfır bayt |
| `.EKLE "dosya.asm"` | Başka bir dosyayı buraya ekler |
| `; yorum` | Satır sonuna kadar yorum |

### Ortak kütüphane

`ortak/ortak.asm` oyunun kodundan sonra, sprite verisinden önce eklenir:

```asm
    ... oyunun kodu ...
.EKLE "../ortak/ortak.asm"
    ... sprite'lar ve tablolar ...
```

| Alt program | Ne yapar | Girdi |
|---|---|---|
| `kare_bekle` | VA kare bekler | VA |
| `tur_basla` / `tur_bitir` | Oyun döngüsünü sabit hızda tutar | VA = tur süresi (kare) |
| `bip_kisa` / `bip_uzun` | Kısa / uzun ses | |
| `sayi_ciz` | 0-99 arası sayıyı iki basamak çizer (XOR) | VA sayı, VB x, VC y |
| `sayi_ciz3` | 0-255 arası, üç basamak | VA sayı, VB x, VC y |
| `harf_yaz` | I'deki harfi çizer, VB'yi 5 ilerletir | I = `harf_A` ... `harf_Z`, VB x, VC y |

Ortak kod sadece **VA - VE** yazmaçlarını kullanır; **V0 - V9** oyunundur.
Harf sprite'ları 4×5 boyutundadır; J, Q, W ve X yoktur.

### Kurallar ve ipuçları

Oyunların iki profilde de aynı çalışması için:

- `SHR` / `SHL` sadece tek yazmaçla (`SHR V0`, yani X = Y) kullanılır.
- `LD [I], Vx` ve `LD Vx, [I]` sonrasında I'ya güvenilmez, gerekirse yeniden yüklenir.
- `AND` / `OR` / `XOR` sonrası VF'ye güvenilmez; `BNNN` kullanılmaz.
- Kod çift adreslerde kalsın diye veriler `.EKLE` satırından sonra gelir.
- ROM'a sığması gerekmeyen büyük tablolar (yılanın gövdesi, kule katları)
  dosyanın sonundaki bir etiketten başlar; ROM'da yer kaplamaz.

Hız ve görüntü için öğrendiklerimiz:

- 700 komut/sn hızında bir kareye yaklaşık **11 komut** düşer. Tur başına komut
  sayısını hesaplayıp `tur_basla` / `tur_bitir` ile sabit tutun; tur süresini aşan
  iş oyunu takılmış gibi gösterir.
- Bütün sprite'ı silip yeniden çizmek yerine sadece **farkı** çizin: kayan bir
  boru ya da blok için değişen iki sütun yeter (`S XOR (S >> adım)`).
- Silme ve çizmeyi art arda yapın, arada başka iş koymayın: ekran ikisinin
  arasında yenilenirse sprite titrer.
- Silip yeniden çizilen bir sprite'ın çarpışma bayrağı (VF) neye değdiğini
  piksel piksel söyler; çarpışmayı ayrıca hesaplamaya gerek kalmaz.
- Skor gibi pahalı çizimleri birkaç tura bölün.
- Oyun sonu bir alt programın içinden `JP` ile değil, ana döngüye dönen bir
  bayrakla haber verilir; yoksa yığın taşar.
