; ============================================================
; BLOK YAĞMURU
; A sol, D sağ, W döndür, S hızlı düşür
; Dolan satırlar silinir.
; ============================================================

; Kuyu 10 x 15 hücre; bir hücre 2x2 piksel.
; Hücre (c, r) ekranda (KUYU_X + 2c, 2r) pikselinde.
.TANIM KUYU_X        22
.TANIM KUYU_SATIR    15
.TANIM SOL_DUVAR     KUYU_X - 1
.TANIM SAG_DUVAR     KUYU_X + 20
.TANIM ZEMIN_Y       30
.TANIM BASLANGIC_X   KUYU_X + 6 ; parça 3. sütundan başlar
.TANIM TUR_SURESI    2
.TANIM DUSME_SURESI  12         ; kaç turda bir satır düşer
.TANIM TEKRAR_SURESI 4          ; tuş basılı tutulunca kaç turda bir kayar
.TANIM TUS_SOL       0x7        ; A
.TANIM TUS_SAG       0x9        ; D
.TANIM TUS_ASAGI     0x8        ; S
.TANIM TUS_DONDUR    0x5        ; W
.TANIM EKSI1         0xFF

; Yazmaçlar
;   V0 - V2  bellekle veri alışverişi
;   V3, V4   parçanın sol üst köşesi (piksel)
;   V5       parçanın türü (0-6)     V6 dönüşü (0-3)
;   V7       düşme sayacı            V8 tuş tekrar sayacı
;   V9       W bir önceki turda basılı mıydı (döndürme bir basışta bir kez)
;
; Ekran tek başına yeterli değil: CHIP-8 ekrandan okuma yapamaz. Yere oturan
; parçalar "kuyu" tablosuna da işlenir. Her satır 3 parçalık bir bit
; desenidir (24 piksel, 20'si kullanılır); 2 piksel yükseklikte tek DRW ile
; çizilebilsin diye her bayt iki kez yazılır: satır başına 6 bayt.

baslangic:
    CLS
    CALL kuyuyu_temizle
    CALL duvarlari_ciz
    CALL yeni_parca

dongu:
    LD VA, TUR_SURESI
    CALL tur_basla
    CALL tuslari_isle
    ADD V7, EKSI1
    SE V7, 0
    JP dongu_sonu
    CALL bir_satir_dusur
    SE VB, 0                ; yeni parça sığmadı
    JP baslangic
dongu_sonu:
    CALL tur_bitir
    JP dongu

; ------------------------------------------------------------
; Tuşlar: A / D kaydırır (basılı tutulursa TEKRAR_SURESI'nde bir),
; S düşmeyi hızlandırır
; ------------------------------------------------------------
tuslari_isle:
    LD VD, TUS_ASAGI
    SKNP VD
    CALL hizli_dus

    ; Döndürme sadece W'ye yeni basıldığında
    LD VD, TUS_DONDUR
    SKP VD
    LD V9, 0
    SKNP VD
    CALL dondur_tusu
    LD VD, TUS_SOL
    SKP VD
    JP sag_tusu
    SE V8, 0
    JP tekrar_say
    LD VC, 0xFE             ; - 2
    CALL yana_kay
    LD V8, TEKRAR_SURESI
    RET
sag_tusu:
    LD VD, TUS_SAG
    SKP VD
    JP tus_yok
    SE V8, 0
    JP tekrar_say
    LD VC, 2
    CALL yana_kay
    LD V8, TEKRAR_SURESI
    RET
tus_yok:
    LD V8, 0
    RET
tekrar_say:
    ADD V8, EKSI1
    RET

dondur_tusu:
    SE V9, 0
    RET
    LD V9, 1
    JP dondur

; S basılıyken düşme sayacı en fazla 1 olur
hizli_dus:
    LD V7, 1
    RET

; ------------------------------------------------------------
; Hareket: parça silinir, yeni yerine çizilir. Çarpışma bayrağı
; kalkarsa (duvar ya da oturmuş blok) hareket geri alınır.
; ------------------------------------------------------------
; VC = x farkı
yana_kay:
    CALL parca_ciz          ; sil
    ADD V3, VC
    CALL parca_ciz
    SNE VF, 0
    RET
    CALL parca_ciz          ; olmadı: geri al
    LD VD, 0
    SUBN VC, VD
    ADD V3, VC
    JP parca_ciz

; Saat yönünde döndürür. Sığmazsa bir hücre sola, sonra sağa itmeyi dener
; (duvar tekmesi); hiçbiri olmazsa döndürme geri alınır.
dondur:
    CALL parca_ciz
    ADD V6, 1
    LD VD, 3
    AND V6, VD
    CALL parca_ciz
    SNE VF, 0
    RET
    CALL parca_ciz
    ADD V3, 0xFE            ; bir hücre sola
    CALL parca_ciz
    SNE VF, 0
    RET
    CALL parca_ciz
    ADD V3, 4               ; bir hücre sağa
    CALL parca_ciz
    SNE VF, 0
    RET
    CALL parca_ciz          ; olmadı: eski yer ve eski dönüş
    ADD V3, 0xFE
    ADD V6, EKSI1
    LD VD, 3
    AND V6, VD
    JP parca_ciz

; Parça bir satır iner; inemezse yere oturur. Yeni parça sığmazsa VB = 1.
bir_satir_dusur:
    LD VB, 0
    LD V7, DUSME_SURESI
    CALL parca_ciz
    ADD V4, 2
    CALL parca_ciz
    SNE VF, 0
    RET
    CALL parca_ciz
    ADD V4, 0xFE
    CALL parca_ciz
    CALL kilitle
    CALL satirlari_temizle
    JP yeni_parca

; Rastgele bir parça seçip kuyunun tepesine koyar
yeni_parca:
    RND V5, 7
    SNE V5, 7
    JP yeni_parca
    LD V6, 0
    LD V3, BASLANGIC_X
    LD V4, 0
    LD V7, DUSME_SURESI
    LD VB, 0
    CALL parca_ciz
    SE VF, 0
    LD VB, 1                ; başladığı yer dolu: oyun bitti
    RET

; I = parcalar + (tür * 4 + dönüş) * 8
parca_adresi:
    LD VD, V5
    SHL VD
    SHL VD
    ADD VD, V6
    SHL VD
    SHL VD
    SHL VD
    LD I, parcalar
    ADD I, VD
    RET

parca_ciz:
    CALL parca_adresi
    DRW V3, V4, 8
    RET

; ------------------------------------------------------------
; Yere oturan parçayı kuyu tablosuna işler.
; Parçanın her dolu hücre satırı (8 bitlik desen b) kuyu satırına
; ox = x - KUYU_X kaydırılarak eklenir: b >> (ox % 8) ox/8. baytına,
; taşan kısım b << (8 - ox % 8) bir sonraki bayta.
; ------------------------------------------------------------
kilitle:
    LD VC, 0                ; parçanın hücre satırı (0-3)
kilitle_satir:
    CALL parca_adresi
    ADD I, VC
    ADD I, VC
    LD V0, [I]
    SNE V0, 0
    JP kilitle_sonraki
    LD VA, V0               ; VA = desen

    ; Kuyu satırı r = y / 2 + i; tablodaki yeri VB = r * 6
    LD VB, V4
    SHR VB
    ADD VB, VC
    LD VD, VB
    ADD VB, VD
    ADD VB, VD
    ADD VB, VB

    ; ox = x - KUYU_X; eksiyse desen sola kaydırılır ve ox = 0 olur
    LD VE, V3
    LD VD, KUYU_X
    SUB VE, VD
    SE VF, 0
    JP kilitle_ox_hazir
    LD VD, 0
    SUBN VE, VD             ; VE = -ox
kilitle_sola:
    SHL VA
    ADD VE, EKSI1
    SE VE, 0
    JP kilitle_sola
kilitle_ox_hazir:
    ; VD = bayt sırası (ox / 8) * 2, VE = ox % 8
    LD VD, VE
    SHR VD
    SHR VD
    SHR VD
    SHL VD
    ADD VD, VB              ; VD = satır içi bayt yeri
    LD V2, 7
    AND VE, V2
    LD V2, VA               ; V2 = desen (sağ taşma için saklanır)
    LD V7, VE               ; V7 = kayma (düşme sayacı yeni parçada zaten kurulur)
kilitle_saga:
    SNE VE, 0
    JP kilitle_yaz
    SHR VA
    ADD VE, EKSI1
    JP kilitle_saga
kilitle_yaz:
    CALL kuyuya_ekle
    SNE V7, 0
    JP kilitle_sonraki      ; kayma yoksa taşma da yok
    ; Taşan kısım: desen << (8 - kayma), sonraki bayta
    LD VE, 8
    SUB VE, V7
    LD VA, V2
kilitle_tasma:
    SHL VA
    ADD VE, EKSI1
    SE VE, 0
    JP kilitle_tasma
    ADD VD, 2
    CALL kuyuya_ekle

kilitle_sonraki:
    ADD VC, 1
    SE VC, 4
    JP kilitle_satir
    RET

; kuyu[VD] ve kuyu[VD + 1] baytlarına VA bitlerini ekler (V0, V1 değişir)
kuyuya_ekle:
    SNE VA, 0
    RET
    LD I, kuyu
    ADD I, VD
    LD V0, [I]
    OR V0, VA
    LD V1, V0
    LD I, kuyu
    ADD I, VD
    LD [I], V1
    RET

; ------------------------------------------------------------
; Satır silme: parçanın kapladığı 4 satır alttan yukarı kontrol edilir.
; Dolu satır silinince üstündeki satırlar bir aşağı kayar ve aynı satır
; (artık bir üstteki satırın içeriği) tekrar kontrol edilir.
; V0 - V5 bozulur; yeni parça bunları zaten yeniden kurar.
; ------------------------------------------------------------
satirlari_temizle:
    LD VC, V4
    SHR VC
    ADD VC, 3               ; parçanın en alt satırı
    LD VB, 4                ; kontrol edilecek satır sayısı
satir_kontrol:
    LD VD, KUYU_SATIR - 1
    SUB VD, VC              ; VF = 0 ise satır kuyunun altında
    SE VF, 1
    JP satir_sonraki
    CALL satir_dolu_mu
    SE VE, 1
    JP satir_sonraki
    CALL satiri_sil
    CALL bip_kisa
    ADD VB, EKSI1           ; aynı satıra tekrar bakılır, bir satır eksik
    SE VB, 0
    JP satir_kontrol
    RET
satir_sonraki:
    ADD VC, EKSI1
    ADD VB, EKSI1
    SE VB, 0
    JP satir_kontrol
    RET

; VC satırı dolu mu? VE = 1 dolu. 10 hücre = 20 piksel: FF FF F0
satir_dolu_mu:
    LD VE, 0
    LD VA, VC
    ADD VA, VC
    ADD VA, VC
    ADD VA, VA              ; VA = VC * 6
    LD I, kuyu
    ADD I, VA
    LD V4, [I]              ; V0, V2, V4 satırın üç baytı
    SE V0, 0xFF
    RET
    SE V2, 0xFF
    RET
    SE V4, 0xF0
    RET
    LD VE, 1
    RET

; VC satırını siler: 0..VC satırları ekrandan silinir (XOR), tabloda
; bir aşağı kaydırılır, sonra yeniden çizilir
satiri_sil:
    CALL ust_satirlari_ciz
    LD VD, VC
satir_kaydir:
    SNE VD, 0
    JP en_ust_satiri_bosalt
    LD VA, VD
    ADD VA, EKSI1
    LD VE, VA
    ADD VA, VE
    ADD VA, VE
    ADD VA, VA              ; VA = (VD - 1) * 6
    LD I, kuyu
    ADD I, VA
    LD V5, [I]              ; üstteki satır (6 bayt)
    ADD VA, 6
    LD I, kuyu
    ADD I, VA
    LD [I], V5              ; bu satıra yazılır
    ADD VD, EKSI1
    JP satir_kaydir
en_ust_satiri_bosalt:
    LD V0, 0
    LD V1, 0
    LD V2, 0
    LD V3, 0
    LD V4, 0
    LD V5, 0
    LD I, kuyu
    LD [I], V5
    ; yeni satırlar çizilir: akış ust_satirlari_ciz'e düşer, oradaki RET döner

; 0..VC satırlarını tablodan çizer (XOR). Her satır üç sprite parçası.
ust_satirlari_ciz:
    LD VD, 0
ust_satir_dongu:
    LD VA, VD
    ADD VA, VD
    ADD VA, VD
    ADD VA, VA              ; tablodaki yer
    LD VE, VD
    ADD VE, VD              ; ekrandaki y
    LD V0, KUYU_X
    LD V1, 2
    LD I, kuyu
    ADD I, VA
    DRW V0, VE, 2
    ADD V0, 8
    ADD I, V1
    DRW V0, VE, 2
    ADD V0, 8
    ADD I, V1
    DRW V0, VE, 2
    SNE VD, VC
    RET
    ADD VD, 1
    JP ust_satir_dongu

; Kuyu tablosunu sıfırlar: 15 satır x 6 bayt
kuyuyu_temizle:
    LD V0, 0
    LD V1, 0
    LD V2, 0
    LD VD, 0
kuyu_temizle_dongu:
    LD I, kuyu
    ADD I, VD
    LD [I], V2              ; 3 bayt
    ADD VD, 3
    SE VD, KUYU_SATIR * 6
    JP kuyu_temizle_dongu
    RET

; ------------------------------------------------------------
; Duvarlar ve zemin
; ------------------------------------------------------------
duvarlari_ciz:
    LD I, dikey_cizgi
    LD VD, SOL_DUVAR
    LD VE, 0
    DRW VD, VE, 15
    LD VE, 15
    DRW VD, VE, 15
    LD VD, SAG_DUVAR
    DRW VD, VE, 15
    LD VE, 0
    DRW VD, VE, 15
    LD VE, ZEMIN_Y
    LD VD, SOL_DUVAR
    LD I, zemin
    DRW VD, VE, 1
    ADD VD, 8
    DRW VD, VE, 1
    ADD VD, 8
    LD I, zemin_son
    DRW VD, VE, 1
    RET

.EKLE "../ortak/ortak.asm"

; ------------------------------------------------------------
; Veri
; ------------------------------------------------------------
dikey_cizgi: .DB 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80
zemin:       .DB 0xFF
zemin_son:   .DB 0xFC           ; 22 piksel: 8 + 8 + 6

; ------------------------------------------------------------
; Parça tabloları: 7 parça x 4 dönüş x 8 bayt.
; Her parça 4x4 hücrelik bir kutuda; bir hücre ekranda 2x2 piksel olduğu için
; bir dönüş tek bir 8x8 sprite'tır ve tek DRW komutuyla çizilir.
; ------------------------------------------------------------
parcalar:
    .DB 0x00, 0x00, 0xFF, 0xFF, 0x00, 0x00, 0x00, 0x00   ; I0  .... #### .... ....
    .DB 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C   ; I1  ..#. ..#. ..#. ..#.
    .DB 0x00, 0x00, 0x00, 0x00, 0xFF, 0xFF, 0x00, 0x00   ; I2  .... .... #### ....
    .DB 0x30, 0x30, 0x30, 0x30, 0x30, 0x30, 0x30, 0x30   ; I3  .#.. .#.. .#.. .#..
    .DB 0x3C, 0x3C, 0x3C, 0x3C, 0x00, 0x00, 0x00, 0x00   ; O0  .##. .##. .... ....
    .DB 0x3C, 0x3C, 0x3C, 0x3C, 0x00, 0x00, 0x00, 0x00   ; O1  .##. .##. .... ....
    .DB 0x3C, 0x3C, 0x3C, 0x3C, 0x00, 0x00, 0x00, 0x00   ; O2  .##. .##. .... ....
    .DB 0x3C, 0x3C, 0x3C, 0x3C, 0x00, 0x00, 0x00, 0x00   ; O3  .##. .##. .... ....
    .DB 0x30, 0x30, 0xFC, 0xFC, 0x00, 0x00, 0x00, 0x00   ; T0  .#.. ###. .... ....
    .DB 0x30, 0x30, 0x3C, 0x3C, 0x30, 0x30, 0x00, 0x00   ; T1  .#.. .##. .#.. ....
    .DB 0x00, 0x00, 0xFC, 0xFC, 0x30, 0x30, 0x00, 0x00   ; T2  .... ###. .#.. ....
    .DB 0x30, 0x30, 0xF0, 0xF0, 0x30, 0x30, 0x00, 0x00   ; T3  .#.. ##.. .#.. ....
    .DB 0x3C, 0x3C, 0xF0, 0xF0, 0x00, 0x00, 0x00, 0x00   ; S0  .##. ##.. .... ....
    .DB 0x30, 0x30, 0x3C, 0x3C, 0x0C, 0x0C, 0x00, 0x00   ; S1  .#.. .##. ..#. ....
    .DB 0x00, 0x00, 0x3C, 0x3C, 0xF0, 0xF0, 0x00, 0x00   ; S2  .... .##. ##.. ....
    .DB 0xC0, 0xC0, 0xF0, 0xF0, 0x30, 0x30, 0x00, 0x00   ; S3  #... ##.. .#.. ....
    .DB 0xF0, 0xF0, 0x3C, 0x3C, 0x00, 0x00, 0x00, 0x00   ; Z0  ##.. .##. .... ....
    .DB 0x0C, 0x0C, 0x3C, 0x3C, 0x30, 0x30, 0x00, 0x00   ; Z1  ..#. .##. .#.. ....
    .DB 0x00, 0x00, 0xF0, 0xF0, 0x3C, 0x3C, 0x00, 0x00   ; Z2  .... ##.. .##. ....
    .DB 0x30, 0x30, 0xF0, 0xF0, 0xC0, 0xC0, 0x00, 0x00   ; Z3  .#.. ##.. #... ....
    .DB 0xC0, 0xC0, 0xFC, 0xFC, 0x00, 0x00, 0x00, 0x00   ; J0  #... ###. .... ....
    .DB 0x3C, 0x3C, 0x30, 0x30, 0x30, 0x30, 0x00, 0x00   ; J1  .##. .#.. .#.. ....
    .DB 0x00, 0x00, 0xFC, 0xFC, 0x0C, 0x0C, 0x00, 0x00   ; J2  .... ###. ..#. ....
    .DB 0x30, 0x30, 0x30, 0x30, 0xF0, 0xF0, 0x00, 0x00   ; J3  .#.. .#.. ##.. ....
    .DB 0x0C, 0x0C, 0xFC, 0xFC, 0x00, 0x00, 0x00, 0x00   ; L0  ..#. ###. .... ....
    .DB 0x30, 0x30, 0x30, 0x30, 0x3C, 0x3C, 0x00, 0x00   ; L1  .#.. .#.. .##. ....
    .DB 0x00, 0x00, 0xFC, 0xFC, 0xC0, 0xC0, 0x00, 0x00   ; L2  .... ###. #... ....
    .DB 0xF0, 0xF0, 0x30, 0x30, 0x30, 0x30, 0x00, 0x00   ; L3  ##.. .#.. .#.. ....

; Kuyu tablosu (15 satır x 6 bayt) ROM'un bittiği yerden başlar
kuyu:
