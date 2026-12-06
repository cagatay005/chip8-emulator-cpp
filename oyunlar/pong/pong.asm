; ============================================================
; PONG
; Açılışta 1: tek kişilik (sağ raket bilgisayarda), 2: iki kişilik
; Sol raket: 1 (yukarı) / Q (aşağı)
; Sağ raket: 4 (yukarı) / R (aşağı)
; 9 sayıya ulaşan kazanır.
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
.TANIM KAZANMA_SKORU 9
.TANIM BILGISAYAR_GORUS 32     ; top fileyi geçince bilgisayar tepki verir
.TANIM SKOR_Y       1
.TANIM SOL_SKOR_X   24
.TANIM SAG_SKOR_X   36

; Yazmaçlar
;   V0 sol raketin y'si     V1 sağ raketin y'si
;   V2 topun x'i            V3 topun y'si
;   V4 topun x yönü (1 ya da -1)   V5 topun y yönü
;   V6 geçici
;   V7 oyuncu sayısı (1 ya da 2)
;   V8 sol skor             V9 sağ skor

baslangic:
    CALL menu
    CLS
    LD V8, 0
    LD V9, 0
    CALL skorlari_ciz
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
    SE VB, 0                ; topu_oynat oyun bitince VB = 1 döndürür
    JP oyun_bitti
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
    SE V7, 2
    JP bilgisayar_oynat     ; tek kişilikte sağ raketi bilgisayar oynar
    LD V6, TUS_SAG_YUKARI
    SKNP V6
    CALL sag_yukari
    LD V6, TUS_SAG_ASAGI
    SKNP V6
    CALL sag_asagi
    RET

; Bilgisayar: top kendine gelirken raketin ortasını topa doğru götürür.
; Top sahanın sağ tarafına (BILGISAYAR_GORUS) gelene kadar tepki vermez;
; bu gecikme bilgisayarı yenilebilir yapar.
bilgisayar_oynat:
    SE V4, 1
    RET
    LD VD, BILGISAYAR_GORUS - 1
    SUB VD, V2              ; VF = 1 ise top henüz görüş çizgisinin solunda
    SE VF, 0
    RET
    LD VD, 3
    AND VD, V2              ; 4 turda 3 kez hareket eder (toptan biraz yavaş)
    SNE VD, 0
    RET
    LD VD, V1
    ADD VD, 2               ; raketin ortası
    LD VE, V3
    SUB VE, VD              ; VF = 0 ise top ortanın üstünde
    SE VF, 1
    JP sag_yukari
    SE VE, 0
    JP sag_asagi
    RET

; Raket kaydırma tek DRW komutuyla yapılır: raket_kaydir sprite'ı sadece iki
; pikseli (yeni uç ve eski uç) XOR'lar. Sil-çiz arasında kare çizilip raketin
; titremesi (flicker) böylece önlenir.
sol_yukari:
    SNE V0, 0
    RET
    ADD V0, EKSI1
    LD V6, SOL_X
    LD I, raket_kaydir
    DRW V6, V0, RAKET_BOYU + 1
    RET

sol_asagi:
    SNE V0, RAKET_EN_ALT
    RET
    LD V6, SOL_X
    LD I, raket_kaydir
    DRW V6, V0, RAKET_BOYU + 1
    ADD V0, 1
    RET

sag_yukari:
    SNE V1, 0
    RET
    ADD V1, EKSI1
    LD V6, SAG_X
    LD I, raket_kaydir
    DRW V6, V1, RAKET_BOYU + 1
    RET

sag_asagi:
    SNE V1, RAKET_EN_ALT
    RET
    LD V6, SAG_X
    LD I, raket_kaydir
    DRW V6, V1, RAKET_BOYU + 1
    ADD V1, 1
    RET

; ------------------------------------------------------------
; Top: ilerlet, önce yeni yere çiz sonra eskisini sil (top hiç kaybolmasın),
; sonra sekmeleri kontrol et
; ------------------------------------------------------------
topu_oynat:
    LD VB, 0
    LD VD, V2
    LD VE, V3
    ADD V2, V4
    ADD V3, V5
    LD I, top
    DRW V2, V3, 1
    DRW VD, VE, 1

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
    RET

top_disarida:
    LD I, top
    DRW V2, V3, 1           ; topu sil
    CALL bip_uzun
    CALL skorlari_ciz       ; eski skorları sil
    SNE V2, 0
    ADD V9, 1               ; sol kaçırdı: sağa sayı
    SNE V2, 63
    ADD V8, 1               ; sağ kaçırdı: sola sayı
    CALL skorlari_ciz
    ; Oyun sonuna alt programın içinden atlanmaz (yığında dönüş adresi kalırdı)
    SNE V8, KAZANMA_SKORU
    LD VB, 1
    SNE V9, KAZANMA_SKORU
    LD VB, 1
    SE VB, 0
    RET
    ; Top kaçıran tarafa doğru değil, karşıya doğru yeniden başlar
    LD V6, 0
    SUBN V4, V6             ; V4 = 0 - V4, yön ters döner
    LD VA, 30
    CALL kare_bekle         ; yarım saniye ara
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

skorlari_ciz:
    LD VE, SKOR_Y
    LD VD, SOL_SKOR_X
    LD F, V8
    DRW VD, VE, 5
    LD VD, SAG_SKOR_X
    LD F, V9
    DRW VD, VE, 5
    RET

; ------------------------------------------------------------
; Açılış menüsü:  PONG / 1 TEK / 2 IKI
; ------------------------------------------------------------
menu:
    CLS
    LD VB, 22
    LD VC, 4
    LD I, harf_P
    CALL harf_yaz
    LD I, harf_O
    CALL harf_yaz
    LD I, harf_N
    CALL harf_yaz
    LD I, harf_G
    CALL harf_yaz

    LD VB, 18
    LD VC, 14
    LD V6, 1
    LD F, V6
    CALL harf_yaz
    ADD VB, 3
    LD I, harf_T
    CALL harf_yaz
    LD I, harf_E
    CALL harf_yaz
    LD I, harf_K
    CALL harf_yaz

    LD VB, 18
    LD VC, 22
    LD V6, 2
    LD F, V6
    CALL harf_yaz
    ADD VB, 3
    LD I, harf_I
    CALL harf_yaz
    ADD VB, 0xFF            ; I dar harf, bir piksel geri
    LD I, harf_K
    CALL harf_yaz
    LD I, harf_I
    CALL harf_yaz

menu_tus:
    LD V7, K
    SNE V7, 1
    RET
    SNE V7, 2
    RET
    JP menu_tus

; ------------------------------------------------------------
; Oyun sonu:  SOL KAZANDI  ya da  SAG KAZANDI
; ------------------------------------------------------------
oyun_bitti:
    CALL bip_uzun
    CLS
    LD VB, 2
    LD VC, 13
    LD I, harf_S
    CALL harf_yaz
    SE V8, KAZANMA_SKORU
    JP sag_yaz
    LD I, harf_O
    CALL harf_yaz
    LD I, harf_L
    CALL harf_yaz
    JP kazandi_yaz
sag_yaz:
    LD I, harf_A
    CALL harf_yaz
    LD I, harf_G
    CALL harf_yaz
kazandi_yaz:
    ADD VB, 3
    LD I, harf_K
    CALL harf_yaz
    LD I, harf_A
    CALL harf_yaz
    LD I, harf_Z
    CALL harf_yaz
    LD I, harf_A
    CALL harf_yaz
    LD I, harf_N
    CALL harf_yaz
    LD I, harf_D
    CALL harf_yaz
    LD I, harf_I
    CALL harf_yaz
    LD VA, 90
    CALL kare_bekle         ; tuşa yanlışlıkla hemen basılmasın
    LD V6, K
    JP baslangic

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
raket_kaydir: .DB 0x80, 0, 0, 0, 0, 0, 0x80
top:   .DB 0x80
file:  .DB 0x80, 0x80
