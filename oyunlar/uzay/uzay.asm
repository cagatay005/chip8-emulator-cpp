; ============================================================
; UZAY İSTİLASI
; A sol, D sağ, W ateş. Ekranda aynı anda tek mermi olabilir.
; ============================================================

.TANIM GEMI_Y        28
.TANIM GEMI_EN_SAG   64 - 5
.TANIM MERMI_Y       GEMI_Y - 1
.TANIM MERMI_UST     6          ; mermi bu y'ye gelince kaybolur
.TANIM SIGINAK_Y     21
.TANIM SIGINAK_ALT   SIGINAK_Y + 4
.TANIM TUR_SURESI    3
.TANIM TUS_SOL       0x7        ; A
.TANIM TUS_SAG       0x9        ; D
.TANIM TUS_ATES      0x5        ; W
.TANIM EKSI1         0xFF

; Yazmaçlar
;   V0 - V2  bellekle veri alışverişi ve geçici
;   V3       geminin x'i
;   V4, V5   oyuncu mermisinin x, y'si (V5 = 0: mermi yok)

baslangic:
    CLS
    CALL siginaklari_ciz
    LD V3, 30
    LD V5, 0
    LD VE, GEMI_Y
    LD I, gemi
    DRW V3, VE, 3

dongu:
    LD VA, TUR_SURESI
    CALL tur_basla
    CALL gemiyi_oynat
    CALL mermiyi_oynat
    CALL tur_bitir
    JP dongu

; ------------------------------------------------------------
; Gemi: 1 piksel sağa/sola. Gemi 3 satır olduğu için kaydırma
; sil-çiz ile yapılır; iki DRW art arda olduğundan titreme fark edilmez.
; ------------------------------------------------------------
gemiyi_oynat:
    LD VE, GEMI_Y
    LD I, gemi
    LD VD, TUS_SOL
    SKNP VD
    CALL gemi_sola
    LD VD, TUS_SAG
    SKNP VD
    CALL gemi_saga
    LD VD, TUS_ATES
    SKNP VD
    CALL ates_et
    RET

gemi_sola:
    SNE V3, 0
    RET
    DRW V3, VE, 3
    ADD V3, EKSI1
    DRW V3, VE, 3
    RET

gemi_saga:
    SNE V3, GEMI_EN_SAG
    RET
    DRW V3, VE, 3
    ADD V3, 1
    DRW V3, VE, 3
    RET

; Mermi yoksa geminin ucundan yeni mermi çıkar
ates_et:
    SE V5, 0
    RET
    LD V4, V3
    ADD V4, 2
    LD V5, MERMI_Y
    LD I, nokta
    DRW V4, V5, 1
    JP bip_kisa

; ------------------------------------------------------------
; Mermi her turda 1 piksel yükselir. Yeni yerinde bir şeye
; çarparsa (çarpışma bayrağı) neye çarptığına bakılır.
; ------------------------------------------------------------
mermiyi_oynat:
    SNE V5, 0
    RET
    LD I, nokta
    DRW V4, V5, 1           ; eski yeri sil
    ADD V5, EKSI1
    SNE V5, MERMI_UST
    JP mermi_bitti
    DRW V4, V5, 1
    SE VF, 0
    JP mermi_carpti
    RET

mermi_carpti:
    DRW V4, V5, 1           ; mermiyi geri al, çarptığı piksel yerine gelsin
    ; Sığınak bölgesindeyse sığınaktan bir piksel koparır
    LD VD, SIGINAK_Y - 1
    SUB VD, V5              ; VF = 1 ise mermi sığınakların üstünde
    SE VF, 0
    JP mermi_bitti
    LD VD, SIGINAK_ALT
    SUB VD, V5              ; VF = 0 ise mermi sığınakların altında
    SE VF, 1
    JP mermi_bitti
    DRW V4, V5, 1           ; sığınağın o pikseli silinir
mermi_bitti:
    LD V5, 0
    RET

; ------------------------------------------------------------
; 4 sığınak
; ------------------------------------------------------------
siginaklari_ciz:
    LD I, siginak
    LD VD, 5
    LD VE, SIGINAK_Y
siginak_dongu:
    DRW VD, VE, 4
    ADD VD, 16
    SE VD, 69
    JP siginak_dongu
    RET

.EKLE "../ortak/ortak.asm"

; ------------------------------------------------------------
; Sprite'lar
; ------------------------------------------------------------
gemi:    .DB 0b00100000, 0b01110000, 0b11111000
siginak: .DB 0b01111000, 0b11111100, 0b11111100, 0b11001100
nokta:   .DB 0x80
