; ============================================================
; KULE USTASI
; W bloğu bırak
; Üstte kayan bloğu alttaki katın tam üstüne bırak. Dışarı taşan
; kısım kesilip düşer, kule daralır. Bloğu tamamen kaçırırsan oyun biter.
; Kat yükseldikçe blok hızlanır.
; ============================================================

; Her kat 2 piksel yüksekliğinde bir çubuk. Ekranın en altındaki kat
; "taban" sırasındaki kattır; kule yukarı ulaşınca görüntü 8 kat aşağı kayar.
.TANIM ALT_Y         30         ; tabandaki katın y'si
.TANIM UST_SINIR     8          ; blok bu y'nin üstüne çıkarsa görüntü kayar
.TANIM KAYDIRMA      8          ; görüntü kaç kat kayar
.TANIM ILK_X         20
.TANIM ILK_GENISLIK  24
.TANIM HIZ_ILK       3          ; blok kaç karede bir piksel kayar
.TANIM HIZLANMA      8          ; kaç katta bir hızlanır
.TANIM TUS_BIRAK     0x5        ; W
.TANIM EKSI1         0xFF

; Yazmaçlar
;   V3, V4   kayan bloğun x'i ve genişliği    V5 yönü (+1 / -1)
;   V6       kayan bloğun y'si
;   V7, V8   en üst katın x'i ve genişliği    V9 kat sayısı (skor)
;   V2       W bir önceki turda basılı mıydı
;   V0, V1, VA - VE geçici

baslangic:
    CALL baslik
    LD V0, 0
    LD V1, HIZ_ILK
    LD I, taban
    LD [I], V1              ; taban, hız
    LD V0, ILK_X
    LD V1, ILK_GENISLIK
    LD I, katlar
    LD [I], V1              ; 0. kat
    LD V9, 0
    LD V7, ILK_X
    LD V8, ILK_GENISLIK
    CALL ekrani_ciz
    LD V2, 1
    CALL yeni_blok

dongu:
    LD I, hiz
    LD V0, [I]
    LD VA, V0
    CALL tur_basla
    LD VD, TUS_BIRAK
    SKP VD
    LD V2, 0
    SKNP VD
    JP tus_basili
blok_kay:
    CALL hareket
    CALL tur_bitir
    JP dongu

; Bırakma sadece W'ye yeni basıldığında
tus_basili:
    SE V2, 0
    JP blok_kay
    LD V2, 1
    CALL birak
    SE V0, 0
    JP oyun_bitti
    CALL tur_bitir
    JP dongu

; ------------------------------------------------------------
; Blok 1 piksel kayar: sadece iki sütun değişir. Sağa giderken soldaki
; sütun silinir, sağa yeni sütun eklenir; sola giderken tersi.
; ------------------------------------------------------------
hareket:
    LD I, sutun
    SE V5, 1
    JP sola_kay
    LD VD, V3
    ADD VD, V4
    SNE VD, 64
    JP yonu_cevir
    DRW V3, V6, 2
    DRW VD, V6, 2
    ADD V3, 1
    RET
sola_kay:
    SNE V3, 0
    JP yonu_cevir
    ADD V3, EKSI1
    LD VD, V3
    ADD VD, V4
    DRW V3, V6, 2
    DRW VD, V6, 2
    RET
yonu_cevir:
    LD VD, 0
    SUBN V5, VD             ; V5 = -V5
    RET

; ------------------------------------------------------------
; Bırakma: blok ile üst katın kesişimi yeni kat olur.
; Bir pikselden az kaymışsa blok tam üste oturtulur (mükemmel).
; Çıkış: V0 = 1 ise blok tamamen ıskaladı.
; ------------------------------------------------------------
birak:
    ; |x - kat x| <= 1 ise mükemmel
    LD VD, V3
    SUB VD, V7
    ADD VD, 1               ; -1, 0, +1 -> 0, 1, 2
    LD VE, 2
    SUB VE, VD
    SNE VF, 0
    JP kes
    LD VB, V3               ; blok eski yerinden silinir, kat hizasına çizilir
    LD VC, V6
    LD VD, V4
    CALL cubuk_ciz
    LD V3, V7
    LD VB, V3
    LD VC, V6
    LD VD, V4
    CALL cubuk_ciz
    LD VA, 8
    LD ST, VA               ; mükemmel sesi
    JP kat_ekle

kes:
    LD V5, V3
    ADD V5, V4              ; bloğun eski sağ kenarı (yön artık gerekmiyor)
    ; sol = büyük (blok x, kat x), sağ = küçük (blok sağı, kat sağı)
    LD VB, V3
    LD VD, V7
    SUB VD, V3
    SE VF, 0
    LD VB, V7
    LD VC, V3
    ADD VC, V4
    LD VD, V7
    ADD VD, V8
    LD VE, VD
    SUB VE, VC
    SNE VF, 0
    LD VC, VD
    LD VD, VC
    SUB VD, VB              ; yeni genişlik
    SNE VF, 0
    JP iskaladi
    SNE VD, 0
    JP iskaladi

    ; Sol taşma: x .. sol
    LD V0, V3
    LD V1, VB
    SUB V1, V3
    LD V3, VB               ; yeni kat x
    LD V4, VD               ; yeni kat genişliği
    SE V1, 0
    CALL parca_dus
    ; Sağ taşma: yeni sağ .. eski sağ
    LD V0, V3
    ADD V0, V4
    LD V1, V5
    SUB V1, V0
    SE V1, 0
    CALL parca_dus
    CALL bip_kisa

kat_ekle:
    LD V7, V3
    LD V8, V4
    ; Yerleşen blok düz çubuktan tuğla desenine döner
    LD VB, V3
    LD VC, V6
    LD VD, V4
    CALL cubuk_ciz
    LD VB, V3
    LD VC, V6
    LD VD, V4
    CALL tugla_ciz
    CALL skoru_ciz          ; eski skor silinir
    SE V9, 255
    ADD V9, 1
    CALL skoru_ciz
    ; katlar[V9] = (x, genişlik)
    LD I, katlar
    ADD I, V9
    ADD I, V9
    LD V0, V7
    LD V1, V8
    LD [I], V1
    ; Her HIZLANMA katta blok hızlanır (en hızlı her karede 1 piksel)
    LD V0, V9
hiz_bak:
    LD VD, HIZLANMA
    SUB V0, VD
    SNE VF, 0
    JP yeni_blok_ve_don     ; HIZLANMA'nın katı değil
    SE V0, 0
    JP hiz_bak
    LD I, hiz
    LD V0, [I]
    SE V0, 1
    ADD V0, EKSI1
    LD I, hiz
    LD [I], V0
yeni_blok_ve_don:
    CALL yeni_blok
    LD V0, 0
    RET

iskaladi:
    ; Bütün blok düşer
    LD V0, V3
    LD V1, V4
    CALL parca_dus
    LD V0, 1
    RET

; ------------------------------------------------------------
; Yeni blok: üst katın genişliğinde, bir üst sırada. Tek katlar soldan,
; çiftler sağdan gelir. Blok üst sınıra çıkacaksa görüntü aşağı kayar.
; ------------------------------------------------------------
yeni_blok:
    CALL blok_y_bul
    LD VD, V6
    LD VE, UST_SINIR
    SUB VD, VE              ; VF = 0 ise üst sınırı geçti
    SE VF, 0
    JP blok_koy
    LD I, taban
    LD V0, [I]
    ADD V0, KAYDIRMA
    LD I, taban
    LD [I], V0
    CALL ekrani_ciz
    CALL blok_y_bul
blok_koy:
    LD V4, V8
    LD V3, 0
    LD V5, 1
    LD VD, V9
    LD VE, 1
    AND VD, VE
    SE VD, 0
    JP blok_ciz
    LD V3, 64               ; sağdan: x = 64 - genişlik
    SUB V3, V4
    LD V5, EKSI1
blok_ciz:
    LD VB, V3
    LD VC, V6
    LD VD, V4
    JP cubuk_ciz

; V6 = bir sonraki katın y'si: ALT_Y - 2 * (V9 + 1 - taban)
blok_y_bul:
    LD I, taban
    LD V0, [I]
    LD V6, V9
    ADD V6, 1
    SUB V6, V0
    ADD V6, V6
    LD V0, ALT_Y
    SUB V0, V6
    LD V6, V0
    RET

; Tüm ekran: skor ve tabandan en üste kadar katlar
ekrani_ciz:
    CLS
    CALL skoru_ciz
    LD I, taban
    LD V0, [I]
    LD VA, V0               ; çizilecek kat
    LD VC, ALT_Y
kat_ciz_dongu:
    LD I, katlar
    ADD I, VA
    ADD I, VA
    LD V1, [I]
    LD VB, V0
    LD VD, V1
    CALL tugla_ciz
    ADD VC, 0xFE
    SNE VA, V9
    RET
    ADD VA, 1
    JP kat_ciz_dongu

; ------------------------------------------------------------
; Çubuk: (VB, VC) konumuna VD genişliğinde 2 satırlık çubuk (XOR).
; 8 piksellik tam parçalar, sonra kalan kadar maskeli parça.
; VB, VD, VE bozulur.
; ------------------------------------------------------------
cubuk_ciz:
    LD VE, 7
    SUB VE, VD              ; VF = 0 ise en az 8 piksel kaldı
    SE VF, 0
    JP cubuk_son
    LD I, dolu8
    DRW VB, VC, 2
    ADD VB, 8
    ADD VD, 0xF8
    JP cubuk_ciz
cubuk_son:
    SNE VD, 0
    RET
    LD I, maskeler
    ADD I, VD
    ADD I, VD
    DRW VB, VC, 2
    RET

; Aynısı, kat için tuğla deseniyle: üst satır düz, alt satır derzli
tugla_ciz:
    LD VE, 7
    SUB VE, VD
    SE VF, 0
    JP tugla_son
    LD I, tugla8
    DRW VB, VC, 2
    ADD VB, 8
    ADD VD, 0xF8
    JP tugla_ciz
tugla_son:
    SNE VD, 0
    RET
    LD I, tugla_maskeler
    ADD I, VD
    ADD I, VD
    DRW VB, VC, 2
    RET

; ------------------------------------------------------------
; Kesilen parça (V0 = x, V1 = genişlik) bloğun sırasından aşağı düşer.
; Düşerken altındaki katların üstünden geçer; her adım silindiği için
; arkada iz bırakmaz.
; ------------------------------------------------------------
parca_dus:
    LD VA, V6
parca_dus_dongu:
    LD VB, V0
    LD VC, VA
    LD VD, V1
    CALL cubuk_ciz          ; bu yerden silinir
    ADD VA, 3
    LD VD, VA
    LD VE, 29
    SUB VE, VD              ; VF = 0 ise ekranın altına ulaştı
    SNE VF, 0
    RET
    LD VB, V0
    LD VC, VA
    LD VD, V1
    CALL cubuk_ciz          ; yeni yerinde çizilir
    LD VE, 2
    LD DT, VE
parca_bekle:
    LD VE, DT
    SE VE, 0
    JP parca_bekle
    JP parca_dus_dongu

skoru_ciz:
    LD VA, V9
    LD VB, 0
    LD VC, 0
    JP sayi_ciz3

; ------------------------------------------------------------
; Başlık ve oyun sonu
; ------------------------------------------------------------
baslik:
    CLS
    LD VB, 20
    LD VC, 3
    LD I, harf_K
    CALL harf_yaz
    LD I, harf_U
    CALL harf_yaz
    LD I, harf_L
    CALL harf_yaz
    LD I, harf_E
    CALL harf_yaz
    LD VB, 18
    LD VC, 10
    LD I, harf_U
    CALL harf_yaz
    LD I, harf_S
    CALL harf_yaz
    LD I, harf_T
    CALL harf_yaz
    ADD VB, EKSI1
    LD I, harf_A
    CALL harf_yaz
    LD I, harf_S
    CALL harf_yaz
    LD I, harf_I
    CALL harf_yaz
    ; küçük bir kule
    LD VB, 22
    LD VC, 30
    LD VD, 20
    CALL tugla_ciz
    LD VB, 24
    LD VC, 28
    LD VD, 16
    CALL tugla_ciz
    LD VB, 25
    LD VC, 26
    LD VD, 13
    CALL tugla_ciz
    LD VB, 27
    LD VC, 24
    LD VD, 10
    CALL tugla_ciz
    LD VB, 28
    LD VC, 22
    LD VD, 7
    CALL tugla_ciz
    LD VD, K
    RET

oyun_bitti:
    CALL bip_uzun
    LD I, rekor
    LD V0, [I]
    LD VD, V0
    SUB VD, V9              ; VF = 0 ise rekor geçildi
    SE VF, 0
    JP rekor_tamam
    LD V0, V9
    LD I, rekor
    LD [I], V0
rekor_tamam:
    LD VA, 40
    CALL kare_bekle
    CLS
    LD VB, 8
    LD VC, 4
    LD I, harf_O
    CALL harf_yaz
    LD I, harf_Y
    CALL harf_yaz
    LD I, harf_U
    CALL harf_yaz
    LD I, harf_N
    CALL harf_yaz
    ADD VB, 3
    LD I, harf_B
    CALL harf_yaz
    LD I, harf_I
    CALL harf_yaz
    ADD VB, EKSI1
    LD I, harf_T
    CALL harf_yaz
    ADD VB, EKSI1
    LD I, harf_T
    CALL harf_yaz
    ADD VB, EKSI1
    LD I, harf_I
    CALL harf_yaz

    LD VB, 18
    LD VC, 14
    LD I, harf_K
    CALL harf_yaz
    LD I, harf_A
    CALL harf_yaz
    LD I, harf_T
    CALL harf_yaz
    ADD VB, 3
    LD VA, V9
    CALL sayi_ciz3

    LD VB, 8
    LD VC, 23
    LD I, harf_R
    CALL harf_yaz
    LD I, harf_E
    CALL harf_yaz
    LD I, harf_K
    CALL harf_yaz
    LD I, harf_O
    CALL harf_yaz
    LD I, harf_R
    CALL harf_yaz
    ADD VB, 3
    LD I, rekor
    LD V0, [I]
    LD VA, V0
    CALL sayi_ciz3

    LD VA, 60
    CALL kare_bekle
    LD VD, K
    JP baslangic

.EKLE "../ortak/ortak.asm"

; ------------------------------------------------------------
; Veri
; ------------------------------------------------------------
sutun:    .DB 0x80, 0x80
dolu8:    .DB 0xFF, 0xFF
; maskeler[n]: soldan n piksel (n = 0 - 7), ikişer satır
maskeler:
    .DB 0x00, 0x00, 0x80, 0x80, 0xC0, 0xC0, 0xE0, 0xE0
    .DB 0xF0, 0xF0, 0xF8, 0xF8, 0xFC, 0xFC, 0xFE, 0xFE
tugla8:   .DB 0xFF, 0xEE
tugla_maskeler:
    .DB 0x00, 0x00, 0x80, 0x80, 0xC0, 0xC0, 0xE0, 0xE0
    .DB 0xF0, 0xE0, 0xF8, 0xE8, 0xFC, 0xEC, 0xFE, 0xEE
taban:    .DB 0                 ; ekranın altındaki kat
hiz:      .DB HIZ_ILK
rekor:    .DB 0
; Katlar ROM'un bittiği yerden başlar: her kat (x, genişlik)
katlar:
