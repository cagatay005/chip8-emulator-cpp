; ============================================================
; TUĞLA KIRMA
; A sol, D sağ. Top raketin sol yarısına gelirse sola, sağ yarısına
; gelirse sağa doğru seker.
; ============================================================

.TANIM TUGLA_Y       6          ; ilk tuğla sırasının y'si
.TANIM TUGLA_SATIR   4
.TANIM SATIR_ARALIK  3          ; tuğla 2 piksel + 1 piksel boşluk
.TANIM TUGLA_ALT     TUGLA_Y + TUGLA_SATIR * SATIR_ARALIK
.TANIM TUGLA_SAYISI  32         ; 8 sütun x 4 sıra
.TANIM RAKET_Y       30
.TANIM RAKET_EN_SAG  64 - 8
.TANIM TUR_SURESI    3
.TANIM TUS_SOL       0x7        ; A
.TANIM TUS_SAG       0x9        ; D
.TANIM EKSI1         0xFF

; Yazmaçlar
;   V0, V1  topun bir önceki x, y'si
;   V2, V3  topun x, y'si        V4, V5 topun x, y yönü
;   V6      raketin x'i          V7 kalan tuğla
;   V8      skor

baslangic:
    CLS
    LD V8, 0
    CALL tuglalari_diz
    LD V6, 28
    CALL raketi_ciz
    CALL topu_raketin_ustune_koy

dongu:
    LD VA, TUR_SURESI
    CALL tur_basla
    CALL raketi_oynat
    CALL topu_oynat
    SE VB, 0                ; top kaçtı
    CALL topu_raketin_ustune_koy
    CALL tur_bitir
    JP dongu

; ------------------------------------------------------------
; Tuğlalar: 4 sıra, her sırada 7 piksellik 8 tuğla
; ------------------------------------------------------------
tuglalari_diz:
    LD V7, TUGLA_SAYISI
    LD I, tugla
    LD VE, TUGLA_Y
tugla_satiri:
    LD VD, 0
tugla_sutunu:
    DRW VD, VE, 2
    ADD VD, 8
    SE VD, 64
    JP tugla_sutunu
    ADD VE, SATIR_ARALIK
    SE VE, TUGLA_ALT
    JP tugla_satiri
    RET

; ------------------------------------------------------------
; Raket: her turda 2 piksel kayar. Kaydırma, eski ucu silip yeni ucu
; açan iki tek piksellik çizimle yapılır; raketin tamamı yeniden çizilmez.
; ------------------------------------------------------------
raketi_oynat:
    LD VD, TUS_SOL
    SKP VD
    JP raket_sag_tusu
    CALL raket_sola
    CALL raket_sola
raket_sag_tusu:
    LD VD, TUS_SAG
    SKP VD
    RET
    CALL raket_saga
    JP raket_saga

raket_sola:
    SNE V6, 0
    RET
    ADD V6, EKSI1
    LD VE, RAKET_Y
    LD I, nokta
    DRW V6, VE, 1           ; yeni sol uç
    LD VD, V6
    ADD VD, 8
    DRW VD, VE, 1           ; eski sağ uç silinir
    RET

raket_saga:
    SNE V6, RAKET_EN_SAG
    RET
    LD VE, RAKET_Y
    LD I, nokta
    DRW V6, VE, 1           ; eski sol uç silinir
    LD VD, V6
    ADD VD, 8
    DRW VD, VE, 1           ; yeni sağ uç
    ADD V6, 1
    RET

raketi_ciz:
    LD VE, RAKET_Y
    LD I, raket
    DRW V6, VE, 1
    RET

; ------------------------------------------------------------
; Top. Kaçarsa VB = 1 döner.
; Önce yeni yere çizilir: çarpışma bayrağı tuğlaya değip değmediğini söyler.
; ------------------------------------------------------------
topu_oynat:
    LD VB, 0
    LD V0, V2
    LD V1, V3
    ADD V2, V4
    ADD V3, V5

    SNE V2, 0
    LD V4, 1
    SNE V2, 63
    LD V4, EKSI1
    SNE V3, 0
    LD V5, 1
    SNE V3, RAKET_Y + 1
    JP top_kacti
    SNE V3, RAKET_Y - 1
    CALL raket_kontrol

    LD I, top
    DRW V2, V3, 1
    SE VF, 0
    JP carpisma
top_eskisini_sil:
    DRW V0, V1, 1
    RET

; Çarpışma tuğla bölgesindeyse tuğla kırılır; değilse (ör. skor yazısı) yok sayılır
carpisma:
    LD VD, TUGLA_Y - 1
    SUB VD, V3              ; VF = 1 ise top tuğlaların üstünde
    SE VF, 0
    JP top_eskisini_sil
    LD VD, TUGLA_ALT - 1
    SUB VD, V3              ; VF = 0 ise top tuğlaların altında
    SE VF, 1
    JP top_eskisini_sil

    DRW V2, V3, 1           ; topu geri al, tuğlanın pikseli yerine gelsin

    ; Tuğlanın sol üst köşesi: x = (x / 8) * 8,  y = y - (y - TUGLA_Y) % 3
    LD VD, V2
    SHR VD
    SHR VD
    SHR VD
    SHL VD
    SHL VD
    SHL VD
    LD VE, V3
    ADD VE, 0 - TUGLA_Y & 0xFF
tugla_kalan:
    LD VC, SATIR_ARALIK
    SUB VE, VC
    SE VF, 0
    JP tugla_kalan
    ADD VE, VC              ; VE = (y - TUGLA_Y) % 3
    LD VC, V3
    SUB VC, VE

    LD I, tugla
    DRW VD, VC, 2           ; tuğlayı sil
    ADD V7, EKSI1
    ADD V8, 1

    ; Top eski yerinde kalır, dikey yönü döner
    LD V2, V0
    LD V3, V1
    LD VD, 0
    SUBN V5, VD
    JP bip_kisa

; Top raketin üstündeyse geri sektirilir; raketin hangi yarısına
; geldiğine göre sağa ya da sola gider
raket_kontrol:
    SE V5, 1
    RET
    LD VD, V2
    SUB VD, V6              ; VD = topun raket üzerindeki yeri
    SE VF, 1
    RET
    LD VC, VD
    LD VE, 8
    SUB VD, VE
    SE VF, 0
    RET
    LD V5, EKSI1
    LD V4, EKSI1
    LD VE, 4
    SUB VC, VE
    SE VF, 0
    LD V4, 1
    JP bip_kisa

top_kacti:
    LD I, top
    DRW V0, V1, 1
    CALL bip_uzun
    LD VB, 1
    RET

topu_raketin_ustune_koy:
    LD V2, V6
    ADD V2, 4
    LD V3, RAKET_Y - 2
    LD V4, 1
    LD V5, EKSI1
    LD I, top
    DRW V2, V3, 1
    LD VA, 30
    JP kare_bekle

.EKLE "../ortak/ortak.asm"

; ------------------------------------------------------------
; Sprite'lar
; ------------------------------------------------------------
tugla: .DB 0xFE, 0xFE
raket: .DB 0xFF
top:   .DB 0x80
nokta: .DB 0x80
