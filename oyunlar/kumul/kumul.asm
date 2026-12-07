; ============================================================
; KUMUL KOŞUSU
; W zıpla
; Çölde koşuyorsun: kaktüslerin ve kum tepelerinin üstünden atla.
; ============================================================

; Ekran:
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

.TANIM TUR_SURESI    5
.TANIM TUS_ZIPLA     0x5        ; W
.TANIM EKSI1         0xFF

; Yazmaçlar
;   V0       koşucunun yeni y'si   V1 koşucunun ekrandaki y'si
;   V2       ekrandaki koşucu karesi (0, 8, 16)
;   V3       dikey hız (işaretli)  V4 yeni kare
;   V5       engelin x'i           V6 engelin türü (tabloda 0, 8, 16)
;   V7       kayma adımı (2 / 3)   V8 bu adımın fark tablosu
;   V9       koşucunun x'i (sabit)
;   VB, VC   bu turda çizilecek engelin x'i ve tablodaki yeri
;
; Her tur bir önceki turda hazırlanan çizimle başlar: kare sınırı beklenir,
; koşucu ve engel hemen çizilir. Koşucu her tur silinip yeniden çizildiği için
; çarpışma bayrağı engele değip değmediğini söyler.

baslangic:
    CLS
    CALL zemini_ciz
    LD V9, KOSUCU_X
    LD V0, ZEMIN_Y
    LD V1, ZEMIN_Y
    LD V2, 0
    LD V3, 0
    LD V4, 0
    LD I, kosucu
    DRW V9, V1, 8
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
    DRW V9, V1, 8           ; eski koşucu (I hazır)
    LD I, kosucu
    ADD I, V4
    DRW V9, V0, 8
    SE VF, 0
    JP carpti
    LD V1, V0
    LD V2, V4
    LD VA, ZEMIN_Y
    LD I, engeller
    ADD I, VC
    DRW VB, VA, 8

    ; Zıplama: sadece yerdeyken
    SE V1, ZEMIN_Y
    JP havada
    LD V3, 0
    LD VD, TUS_ZIPLA
    SKNP VD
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
    LD V4, 0
    SNE V2, 0
    LD V4, 8
    JP engel
ziplama_karesi:
    LD V4, 16

; Engel V7 piksel sola kayar. Sağda görünmeyen bölgedeyse çizilmez,
; görünür alana ilk girdiğinde tam çizilir, sonra sadece fark çizilir.
engel:
    SNE V5, 0
    JP engel_bitti
    SUB V5, V7
    LD VB, V5
    LD VC, BOS
    LD VD, SON_GORUNUR
    SUB VD, V5
    SNE VF, 0
    JP tur_hazir_i          ; henüz görünmüyor
    LD VC, V6
    ADD VC, V8              ; kayma farkı
    LD VD, V5
    ADD VD, V7              ; eski x
    LD VE, SON_GORUNUR
    SUB VE, VD
    SNE VF, 0
    LD VC, V6               ; ekrana yeni girdi: tam çizim
tur_hazir_i:
    LD I, kosucu
    ADD I, V2
tur_hazir:
    LD VA, TUR_SURESI
    JP tur_sonu

; Sol kenara gelen engel silinir, sağda görünmeyen bölgede yenisi kurulur
engel_bitti:
    LD VB, 0
    LD VC, V6
    CALL engeli_yeniden_kur
    JP tur_hazir_i

; Yeni engel: rastgele tür, x = 60 + 6k (hem 2'nin hem 3'ün katı: engel
; hangi adımla kayarsa kaysın tam 0'a ulaşır)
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

carpti:
    CALL bip_uzun
    LD VA, 90
    CALL kare_bekle
    JP baslangic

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
