; ============================================================
; KANAT
; W kanat çırpar. Boruların arasındaki geçitten geç,
; yere ya da borulara çarpma. Her geçilen boru 1 puan.
; ============================================================

; Oyun alanı y = 0 - 24, altında zemin çizgisi ve skor.
.TANIM ZEMIN_Y       25
.TANIM SKOR_X        25
.TANIM SKOR_Y        27
.TANIM KUS_X         12         ; kuş 5 x 3 piksel: x 12 - 16
.TANIM KUS_BOY       3

; Boru 4 piksel genişliğinde, ortasında BOSLUK piksellik bir geçit var.
; Boru 2 piksel adımla sola kayar; sol kenara gelince sağda yeni bir
; geçitle yeniden çıkar. Ekranda hep tek boru olur: 700 komut/sn hızında
; iki boru kuşu yavaşlatıyordu.
.TANIM BOSLUK        11
.TANIM BORU_GIRIS_X  60
.TANIM GECIS_X       KUS_X - 4  ; boru bu x'e gelince kuşun arkasında kalmıştır
.TANIM BEKLEYEN      0xFF       ; boru silindi, yenisi bir sonraki turda çıkacak

; Kuşun dikey konumu 8 ile çarpılmış tutulur (alt piksel hassasiyeti).
.TANIM ZIPLAMA       0xF4       ; -12: kanat çırpınca hız
.TANIM YERCEKIMI     2
.TANIM EN_HIZLI      16         ; düşüş hızı sınırı (tur başına 2 piksel)

.TANIM TUR_SURESI    6
.TANIM TUS_KANAT     0x5        ; W
.TANIM EKSI1         0xFF

; Yazmaçlar
;   V0       kuşun yeni y'si      V1 kuşun ekrandaki y'si
;   V2       kuşun y'si x 8       V3 kuşun dikey hızı (x 8, işaretli)
;   V4       borunun x'i          V5 boru tablosunda okuma kayması (14 - geçit üstü)
;   V6, V7   sabit 0 ve 15 (boru çiziminde satırlar)
;   V8       skor                 V9 W bir önceki turda basılı mıydı
;
; Tur döngüsü az komutla yazıldı: her tur 6 karede (70 komut) bitmeli.

baslangic:
    CLS
    LD V6, 0                ; boru çiziminde sabit satırlar
    LD V7, 15
    CALL zemini_ciz
    CALL basligi_ciz
    LD V8, 0
    CALL skoru_ciz
    LD V0, 10
    LD V1, 10
    LD V2, 10 * 8
    LD V3, 0
    LD I, kus
    LD VD, KUS_X
    DRW VD, V1, KUS_BOY
    LD V4, BORU_GIRIS_X
    LD V5, 7                ; ilk geçit ortada
    LD I, boru_tam
    CALL boru_ciz
    LD VD, K
    CALL basligi_ciz        ; başlık silinir
    LD V9, 1
    LD V3, ZIPLAMA          ; başlatan tuş ilk kanat çırpışı
    JP kanat

; ------------------------------------------------------------
; Tur döngüsü. Her tur bir önceki turda hazırlanan çizimle başlar:
; kare sınırı beklenir ve boru ile kuş hemen, aynı kare içinde çizilir.
; Böylece ekrana yarım çizilmiş (yırtık) boru ya da kuş hiç yansımaz.
; Çizimden önce hazır olanlar: VB borunun x'i, I boru tablosu, VC = KUS_X,
; V0 kuşun yeni y'si, VA tur süresi.
; ------------------------------------------------------------
tur_sonu:
    LD VE, DT
    SE VE, 0
    JP tur_sonu
    LD DT, VA
    DRW VB, V6, 15
    ADD I, V7
    DRW VB, V7, ZEMIN_Y - 15
    LD I, kus
    DRW VC, V1, KUS_BOY     ; eski yer silinir
    DRW VC, V0, KUS_BOY
    LD V1, V0

    ; Puan üç tura bölünerek yazılır; tek turda skoru silip yeniden
    ; çizmek turu uzatıp kuşu takılmış gibi gösteriyordu
    SNE V4, GECIS_X
    CALL skor_ustunu_sil
    SNE V4, GECIS_X - 2
    CALL birleri_yenile
    SNE V4, GECIS_X - 4
    CALL skor_tamam

    ; Çarpışma: boru kuşun hizasındaysa (x 10 - 16) kuş geçitte mi?
    LD VD, V4
    ADD VD, 0xF6            ; x - 10
    LD VE, 6
    SUB VE, VD
    SE VF, 0
    JP dikey_kontrol

    ; Kanat sadece W'ye yeni basıldığında çırpılır
kanat:
    LD VD, TUS_KANAT
    SKNP VD
    JP tus_basili
    LD V9, 0

kus_hareketi:
    ADD V2, V3
    SE V3, EN_HIZLI
    ADD V3, YERCEKIMI
    LD V0, V2
    SHR V0
    SHR V0
    SHR V0                  ; bir sonraki turda çizilecek y
    LD VD, V0
    LD VE, ZEMIN_Y - KUS_BOY + 1
    SUB VD, VE
    SE VF, 0
    JP kus_sinirda

; Boru 2 piksel sola kayar: sadece değişen sütunlar çizilecek. Soldaki
; iki sütun eklenir, sağdaki iki sütun silinir (0xCC deseni).
boru_hazirla:
    SNE V4, 0
    JP boru_sil
    SNE V4, BEKLEYEN
    JP boru_dogur
    ADD V4, 0xFE
    LD VB, V4
    LD I, boru_fark
    ADD I, V5
tur_hazir:
    LD VA, TUR_SURESI
    LD VC, KUS_X
    JP tur_sonu

tus_basili:
    SE V9, 0
    JP kus_hareketi
    LD V9, 1
    LD V3, ZIPLAMA
    JP kus_hareketi

; y 23 ve üstü: 28'den büyükse konum eksiye düşmüştür (tavan), değilse zemin
kus_sinirda:
    LD VE, 5
    SUB VD, VE
    SNE VF, 0
    JP oyun_bitti
    LD V0, 0
    LD V2, 0
    LD V3, 0
    JP boru_hazirla

; Sol kenara gelen boru silinir; bir sonraki turda sağda yeni bir
; geçitle çıkar
boru_sil:
    LD VB, 0
    LD V4, BEKLEYEN
    LD I, boru_tam
    ADD I, V5
    JP tur_hazir
boru_dogur:
    LD V4, BORU_GIRIS_X
    LD VB, V4
bosluk_sec:
    RND V5, 15
    LD VD, V5
    LD VE, 11
    SUB VD, VE
    SE VF, 0
    JP bosluk_sec
    ADD V5, 2               ; 2 - 12
    LD I, boru_tam
    ADD I, V5
    JP tur_hazir

; Kuşun boşluğun üstüne uzaklığı: y - (14 - V5); 0 - (BOSLUK - KUS_BOY) olmalı
dikey_kontrol:
    LD VD, V1
    ADD VD, V5
    ADD VD, 0xF2            ; - 14
    LD VE, BOSLUK - KUS_BOY
    SUB VE, VD
    SE VF, 0
    JP kanat
    JP oyun_bitti

; Tablo, BOSLUK satır boşluklu 14 + 14 satırlık bir sütundur. V5 satır
; ileriden okununca boşluk 14 - V5'ten başlar: 25 satır, iki DRW.
boru_ciz:
    ADD I, V5
    DRW V4, V6, 15
    ADD I, V7
    DRW V4, V7, ZEMIN_Y - 15
    RET

; Skor üç basamak (XOR ile). Basamaklar FX33 ile belleğe yazılır ve
; tek tek okunur: LD V2, [I] kuşun durumunu tutan V1 ve V2'yi bozardı.
;   1. tur: skor artar, eski yüzler ve onlar silinir
;   2. tur: eski birler silinir, yenisi çizilir
;   3. tur: yeni yüzler ve onlar çizilir, bip
skor_ustunu_sil:
    LD I, basamaklar
    LD B, V8
    SE V8, 255
    ADD V8, 1
skor_ustunu_ciz:
    LD VC, SKOR_Y
    LD I, basamaklar
    LD V0, [I]
    LD F, V0
    LD VB, SKOR_X
    DRW VB, VC, 5
    LD I, basamaklar + 1
    LD V0, [I]
    LD F, V0
    LD VB, SKOR_X + 5
    DRW VB, VC, 5
    RET

skor_tamam:
    CALL bip_kisa
    JP skor_ustunu_ciz

birleri_yenile:
    CALL birleri_ciz        ; eski birler silinir
    LD I, basamaklar
    LD B, V8
birleri_ciz:
    LD VC, SKOR_Y
    LD I, basamaklar + 2
    LD V0, [I]
    LD F, V0
    LD VB, SKOR_X + 10
    DRW VB, VC, 5
    RET

skoru_ciz:
    LD I, basamaklar
    LD B, V8
    CALL skor_ustunu_ciz
    JP birleri_ciz

zemini_ciz:
    LD I, zemin
    LD VD, 0
    LD VE, ZEMIN_Y
zemin_dongu:
    DRW VD, VE, 1
    ADD VD, 8
    SE VD, 64
    JP zemin_dongu
    RET

; "KANAT" (XOR: ikinci çağrı siler)
basligi_ciz:
    LD VB, 21
    LD VC, 4
    LD I, harf_K
    CALL harf_yaz
    LD I, harf_A
    CALL harf_yaz
    LD I, harf_N
    CALL harf_yaz
    LD I, harf_A
    CALL harf_yaz
    LD I, harf_T
    JP harf_yaz

; ------------------------------------------------------------
; Oyun bitti: OYUN BITTI, skor ve rekor
; ------------------------------------------------------------
oyun_bitti:
    CALL bip_uzun
    LD I, rekor
    LD V0, [I]
    LD VD, V0
    SUB VD, V8              ; VF = 0 ise rekor geçildi
    SE VF, 0
    JP rekor_tamam
    LD V0, V8
    LD I, rekor
    LD [I], V0
rekor_tamam:
    LD VA, 60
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

    LD VB, 13
    LD VC, 14
    LD I, harf_S
    CALL harf_yaz
    LD I, harf_K
    CALL harf_yaz
    LD I, harf_O
    CALL harf_yaz
    LD I, harf_R
    CALL harf_yaz
    ADD VB, 3
    LD VA, V8
    CALL sayi_ciz3

    LD VB, 8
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
    CALL sayi_ciz3

    LD VA, 60
    CALL kare_bekle
    LD VD, K
    JP baslangic

.EKLE "../ortak/ortak.asm"

; ------------------------------------------------------------
; Veri
; ------------------------------------------------------------
kus:   .DB 0b01100000
       .DB 0b11111000
       .DB 0b01110000
zemin: .DB 0xFF

; Boru sütunları: 14 dolu satır, BOSLUK boş satır, 14 dolu satır
boru_tam:
    .DB 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0
    .BOSLUK BOSLUK
    .DB 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0
boru_fark:
    .DB 0xCC, 0xCC, 0xCC, 0xCC, 0xCC, 0xCC, 0xCC, 0xCC, 0xCC, 0xCC, 0xCC, 0xCC, 0xCC, 0xCC
    .BOSLUK BOSLUK
    .DB 0xCC, 0xCC, 0xCC, 0xCC, 0xCC, 0xCC, 0xCC, 0xCC, 0xCC, 0xCC, 0xCC, 0xCC, 0xCC, 0xCC
rekor: .DB 0
basamaklar: .DB 0, 0, 0
