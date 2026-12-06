; ============================================================
; YILAN
; W yukarı, A sol, S aşağı, D sağ
; ============================================================

; Oyun alanı 2x2 piksellik hücrelerden oluşur: 31 x 12 hücre.
; Hücre (x, y) ekranda (1 + 2x, ALAN_Y + 2y) pikselinden başlar.
.TANIM ALAN_GENISLIK 31
.TANIM ALAN_YUKSEKLIK 12
.TANIM ALAN_Y        7
.TANIM BASLANGIC_BOYU 4
.TANIM TUR_SURESI    8          ; kare; saniyede 7.5 adım

; Yönler
.TANIM YUKARI 0
.TANIM SAG    1
.TANIM ASAGI  2
.TANIM SOL    3

.TANIM TUS_YUKARI 0x5           ; W
.TANIM TUS_SOL    0x7           ; A
.TANIM TUS_ASAGI  0x8           ; S
.TANIM TUS_SAG    0x9           ; D
.TANIM EKSI1      0xFF

; Yazmaçlar
;   V0, V1  bellekle veri alışverişi (LD V1, [I] / LD [I], V1)
;   V2, V3  başın x, y hücresi
;   V4      gidilen yön          V5 oyuncunun istediği yön
;   V6      halka tamponda başın sırası
;   V7      halka tamponda kuyruğun sırası
;   V8      daha kaç hücre uzanacak
;
; Gövde "halka tampon"da (ring buffer) tutulur: her hücre (x, y) olarak 2 bayt.
; Baş ilerledikçe yeni hücre başa yazılır, kuyruktaki hücre silinir. Sıra
; numaraları 8 bit olduğu için 255'ten sonra kendiliğinden 0'a döner.

baslangic:
    CLS
    CALL cerceve_ciz
    CALL yilani_kur

dongu:
    LD VA, TUR_SURESI
    CALL tur_basla
    CALL yon_sec
    CALL ilerle
    CALL tuslarla_bekle
    JP dongu

; ------------------------------------------------------------
; Tur beklenirken tuşlar okunur; kısa basışlar da kaçmasın
; ------------------------------------------------------------
tuslarla_bekle:
    LD VD, TUS_YUKARI
    SKNP VD
    LD V5, YUKARI
    LD VD, TUS_SAG
    SKNP VD
    LD V5, SAG
    LD VD, TUS_ASAGI
    SKNP VD
    LD V5, ASAGI
    LD VD, TUS_SOL
    SKNP VD
    LD V5, SOL
    LD VA, DT
    SE VA, 0
    JP tuslarla_bekle
    RET

; İstenen yön geldiği yönün tam tersiyse yok sayılır.
; Yönler 0-3 arası: zıt yönlerin XOR'u her zaman 2'dir.
yon_sec:
    LD VD, V5
    XOR VD, V4
    SNE VD, 2
    RET
    LD V4, V5
    RET

; ------------------------------------------------------------
; Bir adım: başı ilerlet, yeni başı çiz ve kaydet, kuyruğu sil
; ------------------------------------------------------------
ilerle:
    SNE V4, YUKARI
    ADD V3, EKSI1
    SNE V4, SAG
    ADD V2, 1
    SNE V4, ASAGI
    ADD V3, 1
    SNE V4, SOL
    ADD V2, EKSI1

    ; Kenardan çıkan karşıdan girer (duvar çarpışması bir sonraki adımda)
    SNE V2, EKSI1
    LD V2, ALAN_GENISLIK - 1
    SNE V2, ALAN_GENISLIK
    LD V2, 0
    SNE V3, EKSI1
    LD V3, ALAN_YUKSEKLIK - 1
    SNE V3, ALAN_YUKSEKLIK
    LD V3, 0

    LD V0, V2
    LD V1, V3
    CALL hucre_ciz
    ADD V6, 1
    CALL basi_kaydet

    ; Uzayacaksa kuyruk yerinde kalır
    SE V8, 0
    JP uzan
    CALL kuyrugu_oku
    CALL hucre_ciz
    ADD V7, 1
    RET
uzan:
    ADD V8, EKSI1
    RET

; I = govde + 2 * sira
basi_kaydet:
    LD I, govde
    ADD I, V6
    ADD I, V6
    LD [I], V1
    RET

kuyrugu_oku:
    LD I, govde
    ADD I, V7
    ADD I, V7
    LD V1, [I]
    RET

; (V0, V1) hücresine 2x2 blok çizer (XOR: aynı yere tekrar çizmek siler)
hucre_ciz:
    LD VD, V0
    ADD VD, V0
    ADD VD, 1
    LD VE, V1
    ADD VE, V1
    ADD VE, ALAN_Y
    LD I, blok
    DRW VD, VE, 2
    RET

; ------------------------------------------------------------
; Başlangıç: ortada sağa giden 4 hücrelik yılan
; ------------------------------------------------------------
yilani_kur:
    LD V4, SAG
    LD V5, SAG
    LD V8, 0
    LD V7, 0
    LD V6, EKSI1            ; ilk kayıtta 0 olacak
    LD V2, 12
    LD V3, 6
yilani_kur_dongu:
    LD V0, V2
    LD V1, V3
    CALL hucre_ciz
    ADD V6, 1
    CALL basi_kaydet
    ADD V2, 1
    SE V6, BASLANGIC_BOYU - 1
    JP yilani_kur_dongu
    ADD V2, EKSI1           ; baş son çizilen hücre
    RET

; Oyun alanının çevresine 1 piksellik çerçeve
cerceve_ciz:
    LD I, cizgi_yatay
    LD VD, 0
cerceve_yatay:
    LD VE, ALAN_Y - 1
    DRW VD, VE, 1
    LD VE, 31
    DRW VD, VE, 1
    ADD VD, 8
    SE VD, 64
    JP cerceve_yatay
    LD I, cizgi_dikey
    LD VD, 0
    LD VE, ALAN_Y
    DRW VD, VE, 12
    LD VE, ALAN_Y + 12
    DRW VD, VE, 12
    LD VD, 63
    LD VE, ALAN_Y
    DRW VD, VE, 12
    LD VE, ALAN_Y + 12
    DRW VD, VE, 12
    RET

.EKLE "../ortak/ortak.asm"

; ------------------------------------------------------------
; Veri
; ------------------------------------------------------------
blok:        .DB 0xC0, 0xC0
cizgi_yatay: .DB 0xFF
cizgi_dikey: .DB 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80

; Gövde tamponu (256 hücre x 2 bayt) ROM'un bittiği yerden başlar. ROM dosyasına
; yazılmaz; emülatör belleği sıfırla başlattığı için yer ayırmaya gerek yok.
govde:
