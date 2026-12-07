; ============================================================
; KUMUL KOŞUSU
; W zıpla
; Çölde koşuyorsun: kaktüslerin ve kum tepelerinin üstünden atla.
; Skor koşulan mesafedir; 100'den sonra engeller hızlanır.
; ============================================================

; Ekran:
;   y 0 - 4    skor (sağ üstte, 4 basamak)
;   y 1 - 7    güneş (koşucunun zıplama sütununa denk gelmez)
;   y 18 - 25  koşucu (yerde) ve engeller
;   y 26       zemin çizgisi
.TANIM ZEMIN_Y       18         ; yerdeki koşucunun ve engellerin üst satırı
.TANIM CIZGI_Y       26
.TANIM KOSUCU_X      8
.TANIM ZIPLAMA       0xFB       ; -5: zıplayınca hız (tur başına piksel)
.TANIM SON_GORUNUR   57         ; engelin görünebileceği en sağ x

; Engel tablosu: 3 tam çizim, 3 + 3 kayma farkı, 1 boş çizim (8'er bayt)
.TANIM FARK_2        24
.TANIM FARK_3        48
.TANIM BOS           72
.TANIM ENGEL_TURU    3

.TANIM SKOR_X        44
.TANIM SKOR_ARALIGI  5          ; kaç turda bir skor artar (saniyede 2)
.TANIM ELDE          0xF0       ; skor sayacında: onlar basamağı bu tur artacak

.TANIM TUR_SURESI    6
.TANIM TUS_ZIPLA     0x5        ; W
.TANIM EKSI1         0xFF

; Yazmaçlar
;   V0       koşucunun yeni y'si   V1 koşucunun ekrandaki y'si
;   V2       ekrandaki koşucu karesi (0, 8, 16)
;   V3       dikey hız (işaretli)  V4 yeni kare
;   V5       engelin x'i           V6 engelin türü (tabloda 0, 8, 16)
;   V7       kayma adımı (2 / 3)   V8 bu adımın fark tablosu
;   V9       skor sayacı (tur) ya da ELDE
;   VB, VC   bu turda çizilecek engelin x'i ve tablodaki yeri
;
; Her tur bir önceki turda hazırlanan çizimle başlar: kare sınırı beklenir,
; koşucu ve engel hemen çizilir. Koşucu her tur silinip yeniden çizildiği için
; çarpışma bayrağı engele değip değmediğini söyler.

baslangic:
    CALL baslik
    CLS
    CALL zemini_ciz
    LD VD, 28
    LD VE, 1
    LD I, gunes
    DRW VD, VE, 7
    LD V0, 0
    LD V1, 0
    LD V2, 0
    LD V3, 0
    LD I, skor_b
    LD [I], V3
    CALL skoru_ciz
    LD V9, SKOR_ARALIGI
    LD V0, ZEMIN_Y
    LD V1, ZEMIN_Y
    LD V2, 0
    LD V3, 0
    LD V4, 0
    LD I, kosucu
    LD VD, KOSUCU_X
    DRW VD, V1, 8
    LD V7, 2
    LD V8, FARK_2
    CALL engeli_yeniden_kur
    LD VB, 0
    LD VC, BOS
    LD I, kosucu
    JP tur_hazir

; ------------------------------------------------------------
; Tur
; ------------------------------------------------------------
tur_sonu:
    LD VF, DT
    SE VF, 0
    JP tur_sonu
    LD DT, VA
    LD VA, KOSUCU_X
    DRW VA, V1, 8           ; eski koşucu (I hazır)
    LD I, kosucu
    ADD I, V4
    DRW VA, V0, 8
    SE VF, 0
    JP carpti
    LD V1, V0
    LD V2, V4
    LD VA, ZEMIN_Y
    LD I, engeller
    ADD I, VC
    DRW VB, VA, 8

    ; Zıplama: sadece yerdeyken. Yerde ve zıplamıyorsa konum değişmez.
    SE V1, ZEMIN_Y
    JP havada
    LD VD, TUS_ZIPLA
    SKP VD
    JP yerde
    LD V3, ZIPLAMA
havada:
    LD V0, V1
    ADD V0, V3
    ADD V3, 1
    LD VD, V0
    LD VE, ZEMIN_Y
    SUB VD, VE              ; VF = 1 ise zemine ulaştı
    SNE VF, 0
    JP ziplama_karesi
    LD V0, ZEMIN_Y
    LD V3, 0

    ; Yerde iki koşu karesi sırayla, havada zıplama karesi
yerde:
    LD V4, 0
    SNE V2, 0
    LD V4, 8
    JP mesafe
ziplama_karesi:
    LD V4, 16

; Her SKOR_ARALIGI turda skor 1 artar
mesafe:
    SNE V9, ELDE
    JP elde_turu
    ADD V9, EKSI1
    SE V9, 0
    JP engel
    LD V9, SKOR_ARALIGI
    CALL skor_artir
    JP engel
elde_turu:
    LD V9, SKOR_ARALIGI - 1
    CALL elde_isle

; Engel V7 piksel sola kayar. Sağda görünmeyen bölgedeyse çizilmez,
; görünür alana ilk girdiğinde tam çizilir, sonra sadece fark çizilir.
engel:
    LD VD, V5
    SUB VD, V7              ; VF = 0 ise engel sol kenardan çıkıyor
    SNE VF, 0
    JP engel_bitti
    LD V5, VD
    LD VB, V5
    LD VC, BOS
    LD VD, SON_GORUNUR
    SUB VD, V5
    SNE VF, 0
    JP tur_hazir_i          ; henüz görünmüyor
    LD VC, V6               ; ekrana bu tur girdiyse tam çizim
    SUB VD, V7
    SE VF, 0
    ADD VC, V8              ; girmişse sadece kayma farkı
tur_hazir_i:
    LD I, kosucu
    ADD I, V2
tur_hazir:
    LD VA, TUR_SURESI
    JP tur_sonu

; Sol kenara gelen engel silinir, sağda görünmeyen bölgede yenisi kurulur
engel_bitti:
    LD VB, V5
    LD VC, V6
    CALL engeli_yeniden_kur
    JP tur_hazir_i

; Yeni engel: rastgele tür, x = 60 + 6k
engeli_yeniden_kur:
    RND V6, 3
    SNE V6, ENGEL_TURU
    LD V6, 0                ; en sık büyük kaktüs
    SHL V6
    SHL V6
    SHL V6
    RND VD, 7
    ADD VD, VD
    LD VE, VD
    ADD VE, VE
    ADD VD, VE              ; 6k
    LD V5, 60
    ADD V5, VD
    RET

; ------------------------------------------------------------
; Skor: 4 ondalık basamak bellekte (skor_b). Sadece değişen basamaklar
; silinip yeniden çizilir; çoğu zaman yalnız birler basamağı.
; V0 koşucunun yeni y'sidir, korunur.
; ------------------------------------------------------------
skor_artir:
    LD VE, V0
    ; Çoğu zaman sadece birler değişir: kısa yol
    LD I, skor_b + 3
    LD V0, [I]
    LD VA, SKOR_X + 15
    LD VB, 0
    LD F, V0
    DRW VA, VB, 5
    ADD V0, 1
    SNE V0, 10
    JP birler_elde
    LD F, V0
    DRW VA, VB, 5
    LD I, skor_b + 3
    LD [I], V0
    LD V0, VE
    RET
birler_elde:
    ; Elde var: birler 0 olur, onlar bir sonraki turda artar (aynı turda
    ; ikisi birden turu uzatıyordu)
    LD V0, 0
    LD F, V0
    DRW VA, VB, 5
    LD I, skor_b + 3
    LD [I], V0
    LD V9, ELDE
    LD V0, VE
    RET
elde_isle:
    LD VE, V0
    LD VD, 2
basamak_artir:
    LD VA, VD
    ADD VA, VA
    ADD VA, VA
    ADD VA, VD
    ADD VA, SKOR_X          ; basamağın x'i: SKOR_X + 5 * sıra
    LD VB, 0
    LD I, skor_b
    ADD I, VD
    LD V0, [I]
    LD F, V0
    DRW VA, VB, 5           ; eski rakam silinir
    ADD V0, 1
    SNE V0, 10
    LD V0, 0
    LD F, V0
    DRW VA, VB, 5
    LD I, skor_b
    ADD I, VD
    LD [I], V0
    SE V0, 0
    JP skor_bitti           ; elde yok
    ADD VD, EKSI1
    SE VD, EKSI1
    JP basamak_artir
skor_bitti:
    ; 100'ü geçince engeller 3 piksel adımla gelir
    SE VD, 1
    JP skor_cik
    LD V7, 3
    LD V8, FARK_3
skor_cik:
    LD V0, VE
    RET

; Skoru baştan çizer (V0 - V3 bozulur)
skoru_ciz:
    LD I, skor_b
    LD V3, [I]
    LD VA, SKOR_X
    LD VB, 0
    LD F, V0
    DRW VA, VB, 5
    ADD VA, 5
    LD F, V1
    DRW VA, VB, 5
    ADD VA, 5
    LD F, V2
    DRW VA, VB, 5
    ADD VA, 5
    LD F, V3
    DRW VA, VB, 5
    RET

; ------------------------------------------------------------
; Başlık: KUMUL KOSUSU, koşucu, kaktüs ve güneş; bir tuşla başlar
; ------------------------------------------------------------
baslik:
    CLS
    LD VB, 20
    LD VC, 3
    LD I, harf_K
    CALL harf_yaz
    LD I, harf_U
    CALL harf_yaz
    LD I, harf_M
    CALL harf_yaz
    LD I, harf_U
    CALL harf_yaz
    LD I, harf_L
    CALL harf_yaz
    LD VB, 17
    LD VC, 10
    LD I, harf_K
    CALL harf_yaz
    LD I, harf_O
    CALL harf_yaz
    LD I, harf_S
    CALL harf_yaz
    LD I, harf_U
    CALL harf_yaz
    LD I, harf_S
    CALL harf_yaz
    LD I, harf_U
    CALL harf_yaz
    CALL zemini_ciz
    LD VB, KOSUCU_X
    LD VC, ZEMIN_Y
    LD I, kosucu
    DRW VB, VC, 8
    LD VB, 44
    LD I, engeller
    DRW VB, VC, 8
    LD VB, 52
    LD VC, 2
    LD I, gunes
    DRW VB, VC, 7
    LD VD, K
    RET

; ------------------------------------------------------------
; Çarpma: OYUN BITTI, skor ve rekor (4 basamak, soldan karşılaştırılır)
; ------------------------------------------------------------
carpti:
    CALL bip_uzun
    LD VD, 0
rekor_karsilastir:
    LD I, skor_b
    ADD I, VD
    LD V0, [I]
    LD V1, V0
    LD I, rekor_b
    ADD I, VD
    LD V0, [I]
    SE V0, V1
    JP rekor_farkli
    ADD VD, 1
    SE VD, 4
    JP rekor_karsilastir
    JP rekor_tamam          ; eşit
rekor_farkli:
    SUB V0, V1              ; VF = 0 ise skor rekordan büyük
    SE VF, 0
    JP rekor_tamam
    LD I, skor_b
    LD V3, [I]
    LD I, rekor_b
    LD [I], V3
rekor_tamam:
    LD VA, 60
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

    LD VB, 8
    LD VC, 14
    LD I, harf_S
    CALL harf_yaz
    LD I, harf_K
    CALL harf_yaz
    LD I, harf_O
    CALL harf_yaz
    LD I, harf_R
    CALL harf_yaz
    ADD VB, 8
    LD I, skor_b
    CALL dort_basamak

    LD VB, 3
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
    ADD VB, 8
    LD I, rekor_b
    CALL dort_basamak

    LD VA, 60
    CALL kare_bekle
    LD VD, K
    JP baslangic

; I'deki 4 basamağı (VB, VC) konumuna yazar
dort_basamak:
    LD V3, [I]
    LD F, V0
    DRW VB, VC, 5
    ADD VB, 5
    LD F, V1
    DRW VB, VC, 5
    ADD VB, 5
    LD F, V2
    DRW VB, VC, 5
    ADD VB, 5
    LD F, V3
    DRW VB, VC, 5
    RET

zemini_ciz:
    LD I, cizgi
    LD VD, 0
    LD VE, CIZGI_Y
zemin_dongu:
    DRW VD, VE, 1
    ADD VD, 8
    SE VD, 64
    JP zemin_dongu
    RET

.EKLE "../ortak/ortak.asm"

; ------------------------------------------------------------
; Veri
; ------------------------------------------------------------
kosucu:
    .DB 0b00110000, 0b00110000, 0b01111000, 0b10110100   ; koşu 1
    .DB 0b00110000, 0b01001000, 0b01001000, 0b10000100
    .DB 0b00110000, 0b00110000, 0b01111000, 0b10110100   ; koşu 2
    .DB 0b00110000, 0b00110000, 0b01010000, 0b00010000
    .DB 0b00110000, 0b00110000, 0b11111100, 0b00110000   ; zıplama
    .DB 0b00110000, 0b01111000, 0b10000100, 0b00000000
cizgi: .DB 0xFF
gunes:
    .DB 0b00010000
    .DB 0b01010100
    .DB 0b00111000
    .DB 0b11111110
    .DB 0b00111000
    .DB 0b01010100
    .DB 0b00010000
skor_b:  .DB 0, 0, 0, 0     ; binler, yüzler, onlar, birler
rekor_b: .DB 0, 0, 0, 0

engeller:
; Tam çizimler (silmek için de kullanılır): 3 engel x 8 bayt
    .DB 0b00100000, 0b00101000, 0b10101000, 0b10111000, 0b11100000, 0b00100000, 0b00100000, 0b00100000   ; büyük kaktüs
    .DB 0b00000000, 0b00000000, 0b00000000, 0b01000000, 0b01010000, 0b11010000, 0b01110000, 0b01000000   ; küçük kaktüs
    .DB 0b00000000, 0b00000000, 0b00000000, 0b00000000, 0b00000000, 0b00100000, 0b01110000, 0b11111000   ; kum tepesi
; 2 piksel kayma farkı: S XOR (S >> 2), yeni yerde tek DRW
    .DB 0x28, 0x22, 0x82, 0x96, 0xD8, 0x28, 0x28, 0x28
    .DB 0x00, 0x00, 0x00, 0x50, 0x44, 0xE4, 0x6C, 0x50
    .DB 0x00, 0x00, 0x00, 0x00, 0x00, 0x28, 0x6C, 0xC6
; 3 piksel kayma farkı: S XOR (S >> 3), yeni yerde tek DRW
    .DB 0x24, 0x2D, 0xBD, 0xAF, 0xFC, 0x24, 0x24, 0x24
    .DB 0x00, 0x00, 0x00, 0x48, 0x5A, 0xCA, 0x7E, 0x48
    .DB 0x00, 0x00, 0x00, 0x00, 0x00, 0x24, 0x7E, 0xE7
; Boş çizim (engel henüz görünmüyor)
    .DB 0, 0, 0, 0, 0, 0, 0, 0
