; ============================================================
; LABİRENT
; W yukarı, A sol, S aşağı, D sağ
; Sol üstten başla, sağ alttaki çıkışı süre bitmeden bul.
; Her seviyede yeni bir labirent kazılır ve süre biraz kısalır.
; ============================================================

; Labirent 15 x 6 hücre. Hücreler arasında 2x2 piksellik duvar blokları var,
; yani ekranda 31 x 13 blok (62 x 26 piksel).
; Hücre (cx, cy) ekranda (4cx + 3, 4cy + 2) pikselinde.
.TANIM SUTUN         15
.TANIM SATIR         6
.TANIM SON_SUTUN     SUTUN - 1
.TANIM CIKIS_X       4 * SON_SUTUN + 5      ; son hücrenin sağındaki duvar
.TANIM CIKIS_Y       4 * (SATIR - 1) + 2
.TANIM BASLA_X       3
.TANIM BASLA_Y       2

.TANIM TUR_SURESI    4
.TANIM SANIYE_TUR    14         ; 14 tur + süreyi yeniden çizen uzun tur = 1 sn
.TANIM TEKRAR_SURESI 1          ; tuş basılı tutulunca kaç turda bir adım
.TANIM SURE_ILK      45         ; ilk seviyede saniye
.TANIM SURE_EN_AZ    20
.TANIM HUD_Y         27

.TANIM TUS_YUKARI    0x5        ; W
.TANIM TUS_SOL       0x7        ; A
.TANIM TUS_ASAGI     0x8        ; S
.TANIM TUS_SAG       0x9        ; D
.TANIM EKSI1         0xFF

; Yazmaçlar
;   V0 - V2  geçici                 V3, V4 oyuncunun x, y pikseli
;   V5       seviye                 V6 kalan süre (saniye)
;   V7       saniye sayacı (tur)    V8 tuş tekrar sayacı
;   Üretim sırasında: V1 cx, V2 cy, V3 koşu başı, V4 / V9 hücre pikseli

baslangic:
    LD V5, 1

yeni_seviye:
    CLS
    CALL labirent_uret
    CALL sureyi_kur
    LD V7, SANIYE_TUR
    LD V8, 0
    LD V3, BASLA_X
    LD V4, BASLA_Y
    LD I, oyuncu
    DRW V3, V4, 2
    CALL yazilari_ciz
    CALL seviyeyi_ciz
    CALL sureyi_ciz

dongu:
    LD VA, TUR_SURESI
    CALL tur_basla
    CALL tuslari_isle
    SNE V3, CIKIS_X
    JP seviye_bitti
    ADD V7, EKSI1
    SE V7, 0
    JP dongu_sonu
    LD V7, SANIYE_TUR
    CALL sure_azalt
    SE VB, 0
    JP sure_bitti
dongu_sonu:
    CALL tur_bitir
    JP dongu

seviye_bitti:
    CALL bip_uzun
    LD VA, 40
    CALL kare_bekle
    SE V5, 99
    ADD V5, 1
    JP yeni_seviye

; ------------------------------------------------------------
; Labirent üretimi ("sidewinder" yöntemi)
; Ekran önce tamamen duvarla doldurulur, sonra hücreler satır satır kazılır.
; İlk satır baştan sona açık bir koridordur. Diğer satırlarda her hücre
; ya doğusundaki hücreye açılır ya da o ana kadar biriken "koşu"dan rastgele
; bir hücre kuzeye açılır ve yeni koşu başlar. Böylece her hücreden ilk
; satıra tek bir yol çıkar: labirentte döngü ve kapalı alan olmaz.
; ------------------------------------------------------------
labirent_uret:
    CALL duvarla_doldur
    LD V2, 0
uretim_satiri:
    LD V1, 0
    LD V3, 0
uretim_hucresi:
    LD V4, V1
    SHL V4
    SHL V4
    ADD V4, 3
    LD V9, V2
    SHL V9
    SHL V9
    ADD V9, 2
    SNE V2, 0
    JP ilk_satir
    SNE V1, SON_SUTUN
    JP kosuyu_kapat
    RND V0, 1
    SE V0, 0
    JP doguya_ac

kosuyu_kapat:
    LD I, hucre
    DRW V4, V9, 2
    ; koşudan rastgele bir hücre: k = koşu başı + (0 .. uzunluk - 1)
    LD VD, V1
    SUB VD, V3
    ADD VD, 1
rastgele_hucre:
    RND VE, 15
    LD V0, VE
    SUB V0, VD              ; VF = 1 ise sayı koşudan uzun, yeniden
    SE VF, 0
    JP rastgele_hucre
    ADD VE, V3
    SHL VE
    SHL VE
    ADD VE, 3
    LD V0, V9
    ADD V0, 0xFE            ; hücrenin üstündeki duvar
    DRW VE, V0, 2
    LD V3, V1
    ADD V3, 1
    JP uretim_sonraki

ilk_satir:
    SNE V1, SON_SUTUN
    JP sadece_hucre
doguya_ac:
    LD I, hucre_ve_dogu
    DRW V4, V9, 2
    JP uretim_sonraki
sadece_hucre:
    LD I, hucre
    DRW V4, V9, 2

uretim_sonraki:
    ADD V1, 1
    SE V1, SUTUN
    JP uretim_hucresi
    ADD V2, 1
    SE V2, SATIR
    JP uretim_satiri

    ; çıkış kapısı
    LD V4, CIKIS_X
    LD V9, CIKIS_Y
    LD I, hucre
    DRW V4, V9, 2
    RET

; 62 x 26 piksellik alanı doldurur: 7 sütun 8 piksel + 1 sütun 6 piksel
duvarla_doldur:
    LD I, dolu
    LD VD, 1
doldur_sutun:
    LD VE, 0
    DRW VD, VE, 15
    LD VE, 15
    DRW VD, VE, 11
    ADD VD, 8
    SE VD, 57
    JP doldur_sutun
    LD I, dolu_son
    LD VE, 0
    DRW VD, VE, 15
    LD VE, 15
    DRW VD, VE, 11
    RET

; ------------------------------------------------------------
; Hareket: oyuncu silinir, yeni yerine çizilir. Duvara değerse
; (çarpışma bayrağı) eski yerine döner. Basılı tutunca adım tekrarlanır.
; ------------------------------------------------------------
tuslari_isle:
    LD VD, TUS_YUKARI
    SKNP VD
    JP yukari
    LD VD, TUS_ASAGI
    SKNP VD
    JP asagi
    LD VD, TUS_SOL
    SKNP VD
    JP sola
    LD VD, TUS_SAG
    SKNP VD
    JP saga
    LD V8, 0
    RET
yukari:
    LD V1, 0
    LD V2, 0xFE
    JP hareket
asagi:
    LD V1, 0
    LD V2, 2
    JP hareket
sola:
    LD V1, 0xFE
    LD V2, 0
    JP hareket
saga:
    LD V1, 2
    LD V2, 0

hareket:
    SE V8, 0
    JP tekrar_bekle
    LD V8, TEKRAR_SURESI
    LD I, oyuncu
    DRW V3, V4, 2
    ADD V3, V1
    ADD V4, V2
    DRW V3, V4, 2
    SNE VF, 0
    RET
    DRW V3, V4, 2           ; duvar: geri dön
    LD V0, 0
    SUBN V1, V0
    SUBN V2, V0
    ADD V3, V1
    ADD V4, V2
    DRW V3, V4, 2
    RET
tekrar_bekle:
    ADD V8, EKSI1
    RET

; ------------------------------------------------------------
; Süre: SURE_ILK + 2 - 2 * seviye, en az SURE_EN_AZ
; ------------------------------------------------------------
sureyi_kur:
    LD V0, V5
    ADD V0, V5
    LD V6, SURE_ILK + 2
    SUB V6, V0
    SNE VF, 0
    JP sure_en_az
    LD V0, V6
    LD V1, SURE_EN_AZ
    SUB V0, V1              ; VF = 0 ise en azdan kısa
    SE VF, 0
    RET
sure_en_az:
    LD V6, SURE_EN_AZ
    RET

; Bir saniye geçti. Süre biterse VB = 1. Son 5 saniyede her saniye bip.
sure_azalt:
    CALL sureyi_ciz
    ADD V6, EKSI1
    CALL sureyi_ciz
    LD V0, V6
    LD V1, 6
    SUB V0, V1
    SNE VF, 0
    CALL bip_kisa
    LD VB, 0
    SNE V6, 0
    LD VB, 1
    RET

; ------------------------------------------------------------
; Alt satır: SEV nn   SURE nn
; ------------------------------------------------------------
yazilari_ciz:
    LD VB, 1
    LD VC, HUD_Y
    LD I, harf_S
    CALL harf_yaz
    LD I, harf_E
    CALL harf_yaz
    LD I, harf_V
    CALL harf_yaz
    LD VB, 33
    LD I, harf_S
    CALL harf_yaz
    LD I, harf_U
    CALL harf_yaz
    LD I, harf_R
    CALL harf_yaz
    LD I, harf_E
    JP harf_yaz

seviyeyi_ciz:
    LD VA, V5
    LD VB, 18
    LD VC, HUD_Y
    JP sayi_ciz

sureyi_ciz:
    LD VA, V6
    LD VB, 55
    LD VC, HUD_Y
    JP sayi_ciz

; ------------------------------------------------------------
; Süre bitti: SURE BITTI, ulaşılan seviye ve rekor
; ------------------------------------------------------------
sure_bitti:
    CALL bip_uzun
    LD I, rekor
    LD V0, [I]
    SUB V0, V5              ; VF = 0 ise rekor geçildi
    SE VF, 0
    JP rekor_tamam
    LD V0, V5
    LD I, rekor
    LD [I], V0
rekor_tamam:
    LD VA, 60
    CALL kare_bekle
    CLS
    LD VB, 9
    LD VC, 6
    LD I, harf_S
    CALL harf_yaz
    LD I, harf_U
    CALL harf_yaz
    LD I, harf_R
    CALL harf_yaz
    LD I, harf_E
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

    LD VB, 11
    LD VC, 15
    LD I, harf_S
    CALL harf_yaz
    LD I, harf_E
    CALL harf_yaz
    LD I, harf_V
    CALL harf_yaz
    LD I, harf_I
    CALL harf_yaz
    ADD VB, EKSI1
    LD I, harf_Y
    CALL harf_yaz
    LD I, harf_E
    CALL harf_yaz
    ADD VB, 3
    LD VA, V5
    CALL sayi_ciz

    LD VB, 13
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
    CALL sayi_ciz

    LD VA, 60
    CALL kare_bekle
    LD VD, K
    JP baslangic

.EKLE "../ortak/ortak.asm"

; ------------------------------------------------------------
; Veri
; ------------------------------------------------------------
oyuncu:        .DB 0x80, 0x40   ; çapraz iki piksel: dolu duvardan ayırt edilir
hucre:         .DB 0xC0, 0xC0
hucre_ve_dogu: .DB 0xF0, 0xF0
dolu:          .DB 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF
dolu_son:      .DB 0xFC, 0xFC, 0xFC, 0xFC, 0xFC, 0xFC, 0xFC, 0xFC, 0xFC, 0xFC, 0xFC, 0xFC, 0xFC, 0xFC, 0xFC
rekor:         .DB 0            ; oyun yeniden başlasa da korunur
