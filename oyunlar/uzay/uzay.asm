; ============================================================
; UZAY İSTİLASI
; A sol, D sağ, W ateş. Ekranda aynı anda tek mermi olabilir.
; Üst sıradaki uzaylılar 3, ortadakiler 2, alttakiler 1 puan.
; Uzaylılar gemiye kadar inerse ya da canlar biterse oyun biter.
; ============================================================

.TANIM GEMI_Y        29
.TANIM GEMI_EN_SAG   64 - 5
.TANIM MERMI_Y       GEMI_Y - 1
.TANIM MERMI_UST     6          ; mermi bu y'ye gelince kaybolur
.TANIM SIGINAK_Y     22
.TANIM SIGINAK_ALT   SIGINAK_Y + 4
.TANIM TUR_SURESI    3
.TANIM TUS_SOL       0x7        ; A
.TANIM TUS_SAG       0x9        ; D
.TANIM TUS_ATES      0x5        ; W
.TANIM EKSI1         0xFF

; Filo: 3 sıra x 6 uzaylı. Uzaylı 5x3 piksel; sütunlar 8, sıralar 4 piksel arayla.
.TANIM SUTUN         6
.TANIM UZAYLI_SAYISI 18
.TANIM FILO_X        4
.TANIM FILO_Y        6
.TANIM UZAYLI_EN_SAG 58         ; filo 2 piksel adımla yürür, x hep çift
.TANIM ADIM          2
.TANIM OLU           0x80       ; tablodaki y'nin bu biti: uzaylı vurulmuş
.TANIM ISGAL_Y       GEMI_Y - 11  ; filonun üstü buraya inince alt sıra gemiye değer
.TANIM CAN_SAYISI    3
.TANIM CAN_X         52

; V7 bayrakları
.TANIM FAZ_ASAGI     0b001      ; bu turda filo aşağı iniyor
.TANIM KARE_B        0b010      ; uzaylılar ikinci animasyon karesinde
.TANIM KENAR         0b100      ; bir uzaylı kenara değdi

; Yazmaçlar
;   V0, V1   bellekle veri alışverişi ve geçici
;   V2       sıradaki hareket edecek uzaylı
;   V3       geminin x'i
;   V4, V5   oyuncu mermisinin x, y'si (V5 = 0: mermi yok)
;   V6       filonun adımı (2 ya da -2)
;   V7       bayraklar (FAZ_ASAGI, KARE_B, KENAR)
;   V8, V9   uzaylı mermisinin x, y'si (V9 = 0: mermi yok)
;
; Uzaylılar orijinal oyundaki gibi her turda BİR uzaylı hareket ettirilerek
; yürür. Bütün filoyu her turda yeniden çizmek CHIP-8'de çok yavaş olurdu;
; bu yöntemde uzaylılar azaldıkça filo kendiliğinden hızlanır.
; Tabloda her uzaylı (x, y) olarak 2 bayt tutulur; vurulan uzaylının y'sine
; OLU biti eklenir. Ölü uzaylılar çizilmez ama konumları güncellenmeye devam
; eder; böylece bir uzaylının yeri sırasından ve sütunundan bulunabilir.

baslangic:
    LD V0, 0
    LD I, skor
    LD [I], V0
    LD V0, CAN_SAYISI
    LD I, can
    LD [I], V0

dalga_baslat:
    CLS
    CALL siginaklari_ciz
    CALL ust_bilgi_ciz
    CALL filoyu_kur
    LD V3, 30
    LD V5, 0
    LD V9, 0
    LD VE, GEMI_Y
    LD I, gemi
    DRW V3, VE, 3

dongu:
    LD VA, TUR_SURESI
    CALL tur_basla
    CALL gemiyi_oynat
    CALL mermiyi_oynat
    CALL uzayli_adimi       ; VB = 1: uzaylılar gemiye indi
    CALL uzayli_ates        ; VB = 3: gemi vuruldu
    SNE VB, 1
    JP oyun_bitti
    SNE VB, 3
    JP vuruldu
    LD I, kalan
    LD V0, [I]
    SNE V0, 0
    JP dalga_bitti
    CALL tur_bitir
    JP dongu

dalga_bitti:
    LD VA, 60
    CALL kare_bekle
    JP dalga_baslat

; Gemi vuruldu: can azalır, kısa bir ara verilir
vuruldu:
    CALL bip_uzun
    CALL can_ciz            ; eski can sayısını sil
    LD I, can
    LD V0, [I]
    ADD V0, EKSI1
    LD I, can
    LD [I], V0
    CALL can_ciz
    LD I, can
    LD V0, [I]
    SNE V0, 0
    JP oyun_bitti
    LD VA, 60
    CALL kare_bekle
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
; Oyuncunun mermisi her turda 1 piksel yükselir. Yeni yerinde bir şeye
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
    LD VD, SIGINAK_Y - 1
    SUB VD, V5              ; VF = 1 ise mermi sığınakların üstünde: uzaylı mı?
    SE VF, 0
    JP uzayli_vurulmus_mu
    LD VD, SIGINAK_ALT
    SUB VD, V5              ; VF = 0 ise mermi sığınakların altında
    SE VF, 1
    JP mermi_bitti
    DRW V4, V5, 1           ; sığınağın o pikseli silinir
mermi_bitti:
    LD V5, 0
    RET

; ------------------------------------------------------------
; Merminin çarptığı uzaylıyı bulur.
;   sütun = (mermi_x - filo_x + k) / 8; bu turda hareket etmiş uzaylılar
;           2 piksel kaymış olabileceği için k sağa giderken 1, sola giderken 2
;   sıra  = (mermi_y - filo_y) / 4; filo aşağı inerken inmiş uzaylılar 2
;           piksel aşağıda olduğu için (mermi_y - filo_y - 2) / 4 de denenir.
; Aday uzaylının tablodaki gerçek konumu her seferinde kontrol edilir.
; ------------------------------------------------------------
uzayli_vurulmus_mu:
    LD I, filo_konumu
    LD V1, [I]              ; V0 = filo_x, V1 = filo_y
    LD VC, V4
    ADD VC, 1
    SE V6, ADIM
    ADD VC, 1
    SUB VC, V0
    SE VF, 1
    JP mermi_bitti          ; filonun solunda
    SHR VC
    SHR VC
    SHR VC                  ; VC = sütun
    LD VD, SUTUN - 1
    SUB VD, VC
    SE VF, 1
    JP mermi_bitti          ; filonun sağında

    LD VE, V5
    SUB VE, V1              ; VE = filo içindeki y
    SE VF, 1
    JP mermi_bitti
    LD VB, VE               ; ikinci deneme için sakla
    CALL aday_dene
    SNE VE, 1
    JP mermi_bitti          ; vuruldu
    LD VE, VB
    LD VD, 2
    SUB VE, VD
    SE VF, 1
    JP mermi_bitti
    CALL aday_dene
    JP mermi_bitti

; Girdi: VE = filo içindeki y, VC = sütun.
; Uzaylı bulunursa öldürülür ve VE = 1 döner.
aday_dene:
    SHR VE
    SHR VE                  ; VE = sıra
    LD VD, 2
    SUB VD, VE
    SE VF, 1
    JP aday_yok             ; sıra 2'den büyük
    LD VA, VE               ; numara = sıra * 6 + sütun
    ADD VA, VE
    ADD VA, VE
    ADD VA, VA
    ADD VA, VC
    LD VD, VE               ; VD = sıra (puan için)
    LD I, tablo
    ADD I, VA
    ADD I, VA
    LD V1, [I]              ; V0 = x, V1 = y
    LD VE, OLU
    AND VE, V1
    SE VE, 0
    JP aday_yok             ; zaten ölü
    LD VE, V4
    SUB VE, V0              ; mermi_x - x: 0-4 arası olmalı
    SE VF, 1
    JP aday_yok
    LD VC, 4
    SUB VC, VE              ; VF = 1 ise 4 >= fark
    SE VF, 1
    JP aday_yok
    LD VE, V5
    SUB VE, V1              ; mermi_y - y: 0-2 arası olmalı
    SE VF, 1
    JP aday_yok
    LD VC, 2
    SUB VC, VE
    SE VF, 1
    JP aday_yok

    ; Vuruldu: uzaylıyı sil, tabloda öldür, puan ver
    LD VC, 3                ; puan: üst sıra 3, orta 2, alt 1
    SUB VC, VD
    CALL uzayli_karesi      ; I = uzaylının şu an çizili olduğu kare (VD, VE değişir)
    DRW V0, V1, 3
    LD VE, OLU
    OR V1, VE
    LD I, tablo
    ADD I, VA
    ADD I, VA
    LD [I], V1
    LD VE, VC
    CALL skora_ekle
    LD I, kalan
    LD V0, [I]
    ADD V0, EKSI1
    LD I, kalan
    LD [I], V0
    CALL bip_kisa
    LD VE, 1
    RET
aday_yok:
    LD VE, 0
    RET

; I = VA numaralı uzaylının şu an çizildiği animasyon karesi.
; Bu turda hareket etmiş olanlar (numara < V2) şimdiki karede, diğerleri eskide.
uzayli_karesi:
    LD VD, KARE_B
    AND VD, V7              ; şimdiki kare (0 ya da KARE_B)
    LD VE, VA
    SUB VE, V2              ; VF = 1 ise henüz hareket etmedi
    SE VF, 0
    JP eski_kare
yeni_kare:
    LD I, uzayli_a
    SE VD, 0
    LD I, uzayli_b
    RET
eski_kare:
    LD I, uzayli_b
    SE VD, 0
    LD I, uzayli_a
    RET

; ------------------------------------------------------------
; Filo: her turda bir uzaylı. Yatay turda x yön kadar değişir,
; aşağı turda y 2 artar. Bütün uzaylılar bir kez hareket edince
; filonun konumu, yönü ve fazı güncellenir.
; ------------------------------------------------------------
uzayli_adimi:
    LD VB, 0
    LD I, tablo
    ADD I, V2
    ADD I, V2
    LD V1, [I]              ; V0 = x, V1 = y (+ OLU)
    LD VE, OLU
    AND VE, V1
    SE VE, 0
    JP olu_uzayli

    LD VD, KARE_B
    AND VD, V7
    CALL eski_kare
    DRW V0, V1, 3           ; eski yerden sil
    CALL yer_degistir
    CALL yeni_kare
    DRW V0, V1, 3           ; yeni yere çiz

    ; Yatay turda kenara değdiyse işaretle
    LD VE, FAZ_ASAGI
    AND VE, V7
    SE VE, 0
    JP uzayli_kaydet
    SNE V0, 0
    JP kenar_isaretle
    SNE V0, UZAYLI_EN_SAG
    JP kenar_isaretle
    JP uzayli_kaydet
kenar_isaretle:
    LD VE, KENAR
    OR V7, VE
    JP uzayli_kaydet

olu_uzayli:
    CALL yer_degistir

uzayli_kaydet:
    LD I, tablo
    ADD I, V2
    ADD I, V2
    LD [I], V1
    ADD V2, 1
    SE V2, UZAYLI_SAYISI
    RET

    ; Bütün filo hareket etti
    LD V2, 0
    LD I, filo_konumu
    LD V1, [I]              ; V0 = filo_x, V1 = filo_y
    LD VE, FAZ_ASAGI
    AND VE, V7
    SE VE, 0
    JP asagi_inildi
    ADD V0, V6
    LD VE, KENAR
    AND VE, V7
    SE VE, 0
    CALL asagiya_gec
    JP filo_turu_bitti
asagi_inildi:
    ADD V1, 2
    LD VE, FAZ_ASAGI
    XOR V7, VE              ; tekrar yatay
filo_turu_bitti:
    LD VE, 0xFF ^ KENAR
    AND V7, VE              ; KENAR bayrağı silinir
    LD VE, KARE_B
    XOR V7, VE              ; animasyon karesi değişir
    LD I, filo_konumu
    LD [I], V1
    ; Filo gemiye indi mi?
    LD VE, V1
    LD VD, ISGAL_Y
    SUB VE, VD              ; VF = 1 ise filo_y >= ISGAL_Y
    SE VF, 0
    LD VB, 1
    RET

asagiya_gec:
    LD VE, FAZ_ASAGI
    OR V7, VE
    LD VE, 0
    SUBN V6, VE             ; yön ters döner
    RET

; Konumu faza göre değiştirir (ölüler için de)
yer_degistir:
    LD VE, FAZ_ASAGI
    AND VE, V7
    SE VE, 0
    ADD V1, 2
    SNE VE, 0
    ADD V0, V6
    RET

; ------------------------------------------------------------
; Uzaylı ateşi: ekranda tek uzaylı mermisi olur. Mermi yoksa
; her turda 1/8 olasılıkla rastgele bir canlı uzaylı ateş eder.
; ------------------------------------------------------------
uzayli_ates:
    SE V9, 0
    JP dusman_mermisi_oynat
    RND VD, 7
    SE VD, 0
    RET
    RND VA, 31
    LD VD, UZAYLI_SAYISI - 1
    SUB VD, VA              ; VF = 0 ise numara 17'den büyük
    SE VF, 1
    RET
    LD I, tablo
    ADD I, VA
    ADD I, VA
    LD V1, [I]
    LD VE, OLU
    AND VE, V1
    SE VE, 0
    RET
    LD V8, V0
    ADD V8, 2
    LD V9, V1
    ADD V9, 3
    LD I, nokta
    DRW V8, V9, 1
    RET

dusman_mermisi_oynat:
    LD I, nokta
    DRW V8, V9, 1           ; eski yeri sil
    ADD V9, 1
    SNE V9, 32
    JP dusman_mermisi_bitti
    DRW V8, V9, 1
    SE VF, 0
    JP dusman_mermisi_carpti
    RET

dusman_mermisi_carpti:
    ; Gemi hizasında: gemi vuruldu
    LD VD, V9
    LD VE, GEMI_Y
    SUB VD, VE              ; VF = 1 ise y >= GEMI_Y
    SE VF, 0
    JP gemi_vuruldu
    ; Sığınakların üstünde: oyuncunun mermisine mi çarptı?
    LD VD, SIGINAK_Y - 1
    SUB VD, V9
    SE VF, 1
    JP siginaga_carpti
    SE V8, V4
    RET                     ; bir uzaylının üstünden geçiyor, devam
    SE V9, V5
    RET
    DRW V8, V9, 1           ; iki mermi çarpıştı: ikisi de silinir
    LD I, nokta
    DRW V4, V5, 1
    LD V5, 0
    JP dusman_mermisi_bitti

siginaga_carpti:
    DRW V8, V9, 1           ; mermiyi geri al
    DRW V8, V9, 1           ; sığınağın pikselini sil
    JP dusman_mermisi_bitti

gemi_vuruldu:
    DRW V8, V9, 1           ; mermiyi geri al, gemi bozulmasın
    LD V9, 0
    LD VB, 3
    RET

dusman_mermisi_bitti:
    LD V9, 0
    RET

; ------------------------------------------------------------
; Skor ve can
; ------------------------------------------------------------
; VE kadar puan ekler. V0, V1 değişir.
skora_ekle:
    LD I, skor
    LD V0, [I]
    LD V1, V0               ; eski skor
    ADD V0, VE
    LD I, skor
    LD [I], V0
    LD VA, V1
    LD VB, 0
    LD VC, 0
    CALL sayi_ciz3          ; eskiyi sil
    LD I, skor
    LD V0, [I]
    LD VA, V0
    LD VB, 0
    LD VC, 0
    JP sayi_ciz3

can_ciz:
    LD I, can
    LD V0, [I]
    LD VB, CAN_X + 7
    LD VC, 0
    LD F, V0
    DRW VB, VC, 5
    RET

ust_bilgi_ciz:
    LD I, skor
    LD V0, [I]
    LD VA, V0
    LD VB, 0
    LD VC, 0
    CALL sayi_ciz3
    LD VB, CAN_X
    LD VC, 1
    LD I, gemi
    DRW VB, VC, 3
    JP can_ciz

; ------------------------------------------------------------
; Filoyu ve tabloyu hazırlar, uzaylıları çizer
; ------------------------------------------------------------
filoyu_kur:
    LD V6, ADIM
    LD V7, 0
    LD V2, 0
    LD V0, FILO_X
    LD V1, FILO_Y
    LD I, filo_konumu
    LD [I], V1
    LD V0, UZAYLI_SAYISI
    LD I, kalan
    LD [I], V0

    LD VA, 0                ; numara
    LD V1, FILO_Y
filo_sira:
    LD V0, FILO_X
filo_sutun:
    LD I, tablo
    ADD I, VA
    ADD I, VA
    LD [I], V1
    LD I, uzayli_b          ; ilk turda "eski kare" B sayılır
    DRW V0, V1, 3
    ADD V0, 8
    ADD VA, 1
    SE V0, FILO_X + 8 * SUTUN
    JP filo_sutun
    ADD V1, 4
    SE VA, UZAYLI_SAYISI
    JP filo_sira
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

; ------------------------------------------------------------
; Oyun sonu
; ------------------------------------------------------------
oyun_bitti:
    CALL bip_uzun
    LD VA, 60
    CALL kare_bekle
    CLS
    LD VB, 8
    LD VC, 8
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

    LD VB, 14
    LD VC, 18
    LD I, harf_S
    CALL harf_yaz
    LD I, harf_K
    CALL harf_yaz
    LD I, harf_O
    CALL harf_yaz
    LD I, harf_R
    CALL harf_yaz
    ADD VB, 3
    LD I, skor
    LD V0, [I]
    LD VA, V0
    CALL sayi_ciz3
    LD VA, 60
    CALL kare_bekle
    LD VD, K
    JP baslangic

.EKLE "../ortak/ortak.asm"

; ------------------------------------------------------------
; Sprite'lar
; ------------------------------------------------------------
gemi:     .DB 0b00100000, 0b01110000, 0b11111000
siginak:  .DB 0b01111000, 0b11111100, 0b11111100, 0b11001100
uzayli_a: .DB 0b01110000, 0b10101000, 0b10001000
uzayli_b: .DB 0b01110000, 0b10101000, 0b01010000
nokta:    .DB 0x80

; Değişkenler
skor:        .DB 0
can:         .DB CAN_SAYISI
kalan:       .DB UZAYLI_SAYISI
filo_konumu: .DB FILO_X, FILO_Y

; Uzaylı tablosu (18 x 2 bayt) ROM'un bittiği yerden başlar
tablo:
