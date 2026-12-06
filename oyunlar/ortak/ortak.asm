; ============================================================
; Ortak kütüphane: oyunların paylaştığı alt programlar ve sprite'lar
;
; Kullanım: oyunun kodundan sonra, oyunun sprite verisinden önce eklenir
; (program akışı buraya düşmesin, komutlar çift adreslerde kalsın diye)
;     .EKLE "../ortak/ortak.asm"
;
; Yazmaç kuralı:
;   V0 - V9  oyunun kendi değişkenleri, ortak kod bunlara dokunmaz
;   VA - VE  alt programların girdileri ve geçici değerleri
;   VF       bayrak, her komut değiştirebilir
; ============================================================

; ------------------------------------------------------------
; kare_bekle: VA kadar kare (1/60 sn) bekler
;   girdi: VA = kare sayısı
; ------------------------------------------------------------
kare_bekle:
    LD DT, VA
kare_bekle_dongu:
    LD VA, DT
    SE VA, 0
    JP kare_bekle_dongu
    RET

; ------------------------------------------------------------
; tur_basla / tur_bitir: oyun döngüsünü sabit hızda tutar
;   Turun başında tur_basla (VA = tur süresi, kare), sonunda tur_bitir çağrılır.
;   Bekleme turun işi bittikten sonra kalan süre kadardır; iş uzun sürse de
;   tur süresi uzamaz (kare_bekle'den farkı bu).
; ------------------------------------------------------------
tur_basla:
    LD DT, VA
    RET

tur_bitir:
    LD VA, DT
    SE VA, 0
    JP tur_bitir
    RET

; ------------------------------------------------------------
; bip_kisa / bip_uzun: ses zamanlayıcısını kurar, beklemez
; ------------------------------------------------------------
bip_kisa:
    LD VA, 2
    LD ST, VA
    RET

bip_uzun:
    LD VA, 12
    LD ST, VA
    RET

; ------------------------------------------------------------
; sayi_ciz: 0-99 arası sayıyı iki basamak olarak çizer
;   girdi: VA = sayı, VB = x, VC = y
;   XOR ile çizer: aynı sayıyı aynı yere tekrar çizmek onu siler.
;   VA, VB, VD, VE değişir.
; ------------------------------------------------------------
sayi_ciz:
    LD VD, 0                ; onlar basamağı
sayi_ciz_onlar:
    LD VE, 10
    SUB VA, VE              ; VF = 1 ise sayı 10'dan büyük ya da eşitti
    SE VF, 1
    JP sayi_ciz_birler
    ADD VD, 1
    JP sayi_ciz_onlar
sayi_ciz_birler:
    ADD VA, VE              ; son çıkarma geri alınır, VA = birler basamağı
    LD F, VD
    DRW VB, VC, 5
    ADD VB, 5
    LD F, VA
    DRW VB, VC, 5
    RET

; ------------------------------------------------------------
; sayi_ciz3: 0-255 arası sayıyı üç basamak olarak çizer
;   girdi: VA = sayı, VB = x, VC = y
; ------------------------------------------------------------
sayi_ciz3:
    LD VD, 0                ; yüzler basamağı
sayi_ciz3_yuzler:
    LD VE, 100
    SUB VA, VE
    SE VF, 1
    JP sayi_ciz3_yaz
    ADD VD, 1
    JP sayi_ciz3_yuzler
sayi_ciz3_yaz:
    ADD VA, VE
    LD F, VD
    DRW VB, VC, 5
    ADD VB, 5
    JP sayi_ciz             ; kalan iki basamak sayi_ciz ile çizilir (oradaki RET döner)

; ------------------------------------------------------------
; harf_yaz: I'nin gösterdiği harfi (VB, VC) konumuna çizer ve VB'yi 5 ilerletir
;   LD I, harf_O
;   CALL harf_yaz
; ------------------------------------------------------------
harf_yaz:
    DRW VB, VC, 5
    ADD VB, 5
    RET

; ------------------------------------------------------------
; Harfler: 4x5 piksel, oyun adları ve "OYUN BITTI" gibi yazılar için
;   LD I, harf_O
;   DRW V1, V2, 5
; ------------------------------------------------------------
harf_A: .DB 0b01100000, 0b10010000, 0b11110000, 0b10010000, 0b10010000
harf_B: .DB 0b11100000, 0b10010000, 0b11100000, 0b10010000, 0b11100000
harf_C: .DB 0b01110000, 0b10000000, 0b10000000, 0b10000000, 0b01110000
harf_D: .DB 0b11100000, 0b10010000, 0b10010000, 0b10010000, 0b11100000
harf_E: .DB 0b11110000, 0b10000000, 0b11100000, 0b10000000, 0b11110000
harf_F: .DB 0b11110000, 0b10000000, 0b11100000, 0b10000000, 0b10000000
harf_G: .DB 0b01110000, 0b10000000, 0b10110000, 0b10010000, 0b01110000
harf_H: .DB 0b10010000, 0b10010000, 0b11110000, 0b10010000, 0b10010000
harf_I: .DB 0b11100000, 0b01000000, 0b01000000, 0b01000000, 0b11100000
harf_K: .DB 0b10010000, 0b10100000, 0b11000000, 0b10100000, 0b10010000
harf_L: .DB 0b10000000, 0b10000000, 0b10000000, 0b10000000, 0b11110000
harf_M: .DB 0b10010000, 0b11110000, 0b11110000, 0b10010000, 0b10010000
harf_N: .DB 0b10010000, 0b11010000, 0b10110000, 0b10010000, 0b10010000
harf_O: .DB 0b01100000, 0b10010000, 0b10010000, 0b10010000, 0b01100000
harf_P: .DB 0b11100000, 0b10010000, 0b11100000, 0b10000000, 0b10000000
harf_R: .DB 0b11100000, 0b10010000, 0b11100000, 0b10100000, 0b10010000
harf_S: .DB 0b01110000, 0b10000000, 0b01100000, 0b00010000, 0b11100000
harf_T: .DB 0b11100000, 0b01000000, 0b01000000, 0b01000000, 0b01000000
harf_U: .DB 0b10010000, 0b10010000, 0b10010000, 0b10010000, 0b01100000
harf_V: .DB 0b10010000, 0b10010000, 0b10010000, 0b01100000, 0b01100000
harf_Y: .DB 0b10010000, 0b10010000, 0b01100000, 0b01000000, 0b01000000
harf_Z: .DB 0b11110000, 0b00100000, 0b01000000, 0b10000000, 0b11110000
