; ============================================================
; HAFIZA
; Dört kutu: 1 sol üst, 2 sağ üst, Q sol alt, W sağ alt
; Kutular sırayla yanar, sen aynı sırayla bas. Her turda dizi bir uzar
; ve gösterim biraz hızlanır. Yanlış basarsan oyun biter.
; ============================================================

; Kutu 16 x 11 piksel: çerçeve hep görünür, yanınca içi dolar.
; Her kutunun ses süresi farklı: kısa sesten uzun sese.
.TANIM EN_UZUN       99         ; dizinin en fazla uzunluğu
.TANIM GOSTERIM      24         ; ilk turlarda kutu kaç kare yanar
.TANIM EN_HIZLI      8
.TANIM ARA           8          ; iki kutu arası kare
.TANIM CEVAP_SURESI  10         ; basılan kutu kaç kare yanar
.TANIM SKOR_X        27
.TANIM EKSI1         0xFF

; Yazmaçlar
;   V5  dizinin uzunluğu     V6 dizide sıra     V7 yanma süresi (kare)
;   VB  kutu (0 - 3)         V0, V1 geçici

baslangic:
    CALL baslik

oyun:
    CLS
    LD VB, 0
cerceve_dongu:
    CALL kutu_cercevesi
    ADD VB, 1
    SE VB, 4
    JP cerceve_dongu
    LD V5, 0
    CALL skoru_ciz

; Yeni tur: diziye rastgele bir kutu eklenir, bütün dizi gösterilir
tur:
    RND V0, 3
    LD I, dizi
    ADD I, V5
    LD [I], V0
    CALL skoru_ciz          ; eski uzunluk silinir
    ADD V5, 1
    CALL skoru_ciz
    LD VA, 30
    CALL kare_bekle

    ; Yanma süresi dizi uzadıkça kısalır: GOSTERIM - uzunluk, en az EN_HIZLI
    LD V7, EN_HIZLI
    LD V0, GOSTERIM - EN_HIZLI
    SUB V0, V5              ; VF = 1 ise uzunluk henüz küçük
    SE VF, 0
    ADD V7, V0

    LD V6, 0
goster:
    LD I, dizi
    ADD I, V6
    LD V0, [I]
    LD VB, V0
    LD VA, V7
    CALL kutu_cal
    LD VA, ARA
    CALL kare_bekle
    ADD V6, 1
    SE V6, V5
    JP goster

; Oyuncunun sırası: her basış bir sonraki kutuyla karşılaştırılır
    LD V6, 0
cevap:
    LD V0, K
    LD I, tus_kutu
    ADD I, V0
    LD V0, [I]
    SNE V0, 0xFF
    JP cevap                ; kutulardan biri değil
    LD VB, V0
    LD VA, CEVAP_SURESI
    CALL kutu_cal
    LD I, dizi
    ADD I, V6
    LD V0, [I]
    SE V0, VB
    JP yanlis
    ADD V6, 1
    SE V6, V5
    JP cevap
    SNE V5, EN_UZUN
    JP dizi_tamam           ; en uzun diziye ulaşıldı
    LD VA, 20
    CALL kare_bekle
    JP tur

; ------------------------------------------------------------
; Yanlış: doğru kutu üç kez yanıp söner, oyun biter.
; Skor tamamlanan dizi uzunluğu (V5 - 1).
; ------------------------------------------------------------
yanlis:
    LD VA, 30
    LD ST, VA
    LD VB, V0               ; doğru kutu
    LD V6, 3
yanlis_dongu:
    LD VA, 10
    CALL kutu_cal_sessiz
    LD VA, 6
    CALL kare_bekle
    ADD V6, EKSI1
    SE V6, 0
    JP yanlis_dongu
    ADD V5, EKSI1
dizi_tamam:
    ; rekor
    LD I, rekor
    LD V0, [I]
    LD V1, V0
    SUB V1, V5              ; VF = 0 ise rekor geçildi
    SE VF, 0
    JP rekor_tamam
    LD V0, V5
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

    LD VB, 16
    LD VC, 14
    LD I, harf_D
    CALL harf_yaz
    LD I, harf_I
    CALL harf_yaz
    ADD VB, EKSI1
    LD I, harf_Z
    CALL harf_yaz
    LD I, harf_I
    CALL harf_yaz
    ADD VB, 3
    LD VA, V5
    CALL sayi_ciz

    LD VB, 11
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
    JP oyun

; ------------------------------------------------------------
; Kutular
; ------------------------------------------------------------
; V0, V1 = VB. kutunun sol üst köşesi
kutu_yeri:
    LD I, kutu_konumlari
    ADD I, VB
    ADD I, VB
    LD V1, [I]
    RET

kutu_cercevesi:
    CALL kutu_yeri
    LD I, cerceve_sol
    DRW V0, V1, 11
    ADD V0, 8
    LD I, cerceve_sag
    DRW V0, V1, 11
    RET

; Kutunun içi XOR ile doldurulur (ikinci çağrı söndürür)
kutu_icini_ciz:
    CALL kutu_yeri
    ADD V1, 1
    LD I, dolgu_sol
    DRW V0, V1, 9
    ADD V0, 8
    LD I, dolgu_sag
    DRW V0, V1, 9
    RET

; VB kutusu VA kare yanar; kendi uzunluğunda ses çalar
kutu_cal:
    LD I, kutu_sesleri
    ADD I, VB
    LD V0, [I]
    LD ST, V0
kutu_cal_sessiz:
    CALL kutu_icini_ciz
    CALL kare_bekle
    JP kutu_icini_ciz

skoru_ciz:
    LD VA, V5
    LD VB, SKOR_X
    LD VC, 0
    JP sayi_ciz

; ------------------------------------------------------------
; Başlık: HAFIZA, dört kutu sırayla yanar; bir tuşla başlar
; ------------------------------------------------------------
baslik:
    CLS
    LD VB, 17
    LD VC, 2
    LD I, harf_H
    CALL harf_yaz
    LD I, harf_A
    CALL harf_yaz
    LD I, harf_F
    CALL harf_yaz
    LD I, harf_I
    CALL harf_yaz
    ADD VB, EKSI1
    LD I, harf_Z
    CALL harf_yaz
    LD I, harf_A
    CALL harf_yaz
    ; dört küçük kare
    LD VB, 22
    LD VC, 12
    LD I, kucuk_kutu
    DRW VB, VC, 7
    LD VB, 34
    DRW VB, VC, 7
    LD VC, 21
    DRW VB, VC, 7
    LD VB, 22
    DRW VB, VC, 7
    LD VD, K
    RET

.EKLE "../ortak/ortak.asm"

; ------------------------------------------------------------
; Veri
; ------------------------------------------------------------
cerceve_sol:
    .DB 0xFF, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0xFF
cerceve_sag:
    .DB 0xFF, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0xFF
dolgu_sol:
    .DB 0x7F, 0x7F, 0x7F, 0x7F, 0x7F, 0x7F, 0x7F, 0x7F, 0x7F
dolgu_sag:
    .DB 0xFE, 0xFE, 0xFE, 0xFE, 0xFE, 0xFE, 0xFE, 0xFE, 0xFE
kucuk_kutu:
    .DB 0xFE, 0x82, 0x82, 0x82, 0x82, 0x82, 0xFE

; Kutuların yeri (x, y): sol üst, sağ üst, sol alt, sağ alt
kutu_konumlari:
    .DB 14, 6,   34, 6,   14, 19,   34, 19
; Ses süreleri (kare)
kutu_sesleri:
    .DB 4, 7, 10, 13
; CHIP-8 tuşu -> kutu (0xFF: kutu değil). 1, 2, 4 (Q), 5 (W)
tus_kutu:
    .DB 0xFF, 0, 1, 0xFF, 2, 3, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF
rekor: .DB 0
; Dizi ROM'un bittiği yerden başlar
dizi:
