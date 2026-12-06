; ============================================================
; PONG
; Sol raket: 1 (yukarı) / Q (aşağı)
; Sağ raket: 4 (yukarı) / R (aşağı)
; ============================================================

.TANIM SOL_X        2
.TANIM SAG_X        61
.TANIM RAKET_BOYU   6
.TANIM RAKET_EN_ALT 32 - RAKET_BOYU
.TANIM TUS_SOL_YUKARI 0x1
.TANIM TUS_SOL_ASAGI  0x4
.TANIM TUS_SAG_YUKARI 0xC
.TANIM TUS_SAG_ASAGI  0xD
.TANIM TUR_SURESI   3          ; bir tur 3 kare sürer (saniyede 20 tur)
.TANIM EKSI1        0xFF       ; 8 bitte -1

; Yazmaçlar
;   V0 sol raketin y'si     V1 sağ raketin y'si
;   V2 topun x'i            V3 topun y'si
;   V4 topun x yönü (1 ya da -1)   V5 topun y yönü
;   V6 geçici

baslangic:
    CLS
    CALL file_ciz
    LD V0, 13
    LD V1, 13
    LD V6, SOL_X
    LD I, raket
    DRW V6, V0, RAKET_BOYU
    LD V6, SAG_X
    DRW V6, V1, RAKET_BOYU
    LD V4, 1
    CALL topu_ortala

; ------------------------------------------------------------
; Oyun döngüsü
; ------------------------------------------------------------
dongu:
    LD VA, TUR_SURESI
    CALL tur_basla
    CALL raketleri_oynat
    CALL topu_oynat
    CALL tur_bitir
    JP dongu

; ------------------------------------------------------------
; Raketler: tuşa basılıysa bir piksel kaydırılır
; ------------------------------------------------------------
raketleri_oynat:
    LD V6, TUS_SOL_YUKARI
    SKNP V6
    CALL sol_yukari
    LD V6, TUS_SOL_ASAGI
    SKNP V6
    CALL sol_asagi
    LD V6, TUS_SAG_YUKARI
    SKNP V6
    CALL sag_yukari
    LD V6, TUS_SAG_ASAGI
    SKNP V6
    CALL sag_asagi
    RET

; Her hareket: eski yerdeki raketi sil, y'yi değiştir, yeni yere çiz
sol_yukari:
    SNE V0, 0
    RET
    CALL sol_raketi_ciz
    ADD V0, EKSI1
    JP sol_raketi_ciz

sol_asagi:
    SNE V0, RAKET_EN_ALT
    RET
    CALL sol_raketi_ciz
    ADD V0, 1
    JP sol_raketi_ciz

sag_yukari:
    SNE V1, 0
    RET
    CALL sag_raketi_ciz
    ADD V1, EKSI1
    JP sag_raketi_ciz

sag_asagi:
    SNE V1, RAKET_EN_ALT
    RET
    CALL sag_raketi_ciz
    ADD V1, 1
    JP sag_raketi_ciz

sol_raketi_ciz:
    LD V6, SOL_X
    LD I, raket
    DRW V6, V0, RAKET_BOYU
    RET

sag_raketi_ciz:
    LD V6, SAG_X
    LD I, raket
    DRW V6, V1, RAKET_BOYU
    RET

; ------------------------------------------------------------
; Top: sil, ilerlet, sekmeleri kontrol et, çiz
; ------------------------------------------------------------
topu_oynat:
    LD I, top
    DRW V2, V3, 1
    ADD V2, V4
    ADD V3, V5

    ; Üst ve alt duvar
    SNE V3, 0
    CALL asagi_sek
    SNE V3, 31
    CALL yukari_sek

    ; Raketler
    SNE V2, SOL_X + 1
    CALL sol_raket_kontrol
    SNE V2, SAG_X - 1
    CALL sag_raket_kontrol

    ; Top sahadan çıktı mı?
    SNE V2, 0
    JP top_disarida
    SNE V2, 63
    JP top_disarida

    LD I, top
    DRW V2, V3, 1
    RET

top_disarida:
    CALL bip_uzun
    ; Top kaçıran tarafa doğru değil, karşıya doğru yeniden başlar
    LD V6, 0
    SUBN V4, V6             ; V4 = 0 - V4, yön ters döner
    JP topu_ortala

asagi_sek:
    LD V5, 1
    JP bip_kisa

yukari_sek:
    LD V5, EKSI1
    JP bip_kisa

; Top raketin y aralığındaysa (raket_y <= top_y < raket_y + boy) geri sektirir
;   VD = top_y - raket_y; VF = 1 ise top raketin altında değil
sol_raket_kontrol:
    SE V4, EKSI1        ; sadece sola giderken
    RET
    LD VD, V3
    SUB VD, V0
    JP raket_isabeti

sag_raket_kontrol:
    SE V4, 1                ; sadece sağa giderken
    RET
    LD VD, V3
    SUB VD, V1

raket_isabeti:
    SE VF, 1                ; top raketin üstünde kaldı
    RET
    LD VE, RAKET_BOYU
    SUB VD, VE              ; VF = 1 ise top raketin altında kaldı
    SE VF, 0
    RET
    LD V6, 0
    SUBN V4, V6             ; x yönü ters döner
    JP bip_kisa

; Topu ortaya koyar, y'sini ve dikey yönünü rastgele seçer
topu_ortala:
    LD V2, 32
    RND V3, 15
    ADD V3, 8
    LD V5, 1
    RND V6, 1
    SE V6, 0
    LD V5, EKSI1
    LD I, top
    DRW V2, V3, 1
    RET

; Ortadaki kesikli file
file_ciz:
    LD V6, 31
    LD VE, 0
    LD I, file
file_ciz_dongu:
    DRW V6, VE, 2
    ADD VE, 4
    SE VE, 32
    JP file_ciz_dongu
    RET

.EKLE "../ortak/ortak.asm"

; ------------------------------------------------------------
; Sprite'lar (veri en sonda: tek sayıda bayt kodun hizasını bozmasın)
; ------------------------------------------------------------
raket: .DB 0x80, 0x80, 0x80, 0x80, 0x80, 0x80
top:   .DB 0x80
file:  .DB 0x80, 0x80
