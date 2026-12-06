; ============================================================
; TUĞLA KIRMA
; A sol, D sağ. Top raketin sol yarısına gelirse sola, sağ yarısına
; gelirse sağa doğru seker. 3 can var. Her seviyede bir sıra tuğla
; daha eklenir (en fazla 6) ve oyun hızlanır.
; ============================================================

.TANIM TUGLA_Y       6          ; ilk tuğla sırasının y'si
.TANIM SATIR_ARALIK  3          ; tuğla 2 piksel + 1 piksel boşluk
.TANIM EN_COK_SATIR  6
.TANIM TUGLA_ALT     TUGLA_Y + EN_COK_SATIR * SATIR_ARALIK
.TANIM CAN_SAYISI    3
.TANIM CAN_X         49
.TANIM SEVIYE_X      30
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
;   V8      skor                 V9 kalan can
;   V0 tur dışında bellek okuma/yazma için de kullanılır

baslangic:
    LD V8, 0
    LD V9, CAN_SAYISI
    LD V0, 1
    LD I, seviye
    LD [I], V0

seviye_baslat:
    CALL seviye_ekrani
    CLS
    CALL ust_bilgi_ciz
    CALL tuglalari_diz
    LD V6, 28
    CALL raketi_ciz
    CALL topu_raketin_ustune_koy

dongu:
    LD I, hiz
    LD V0, [I]
    LD VA, V0
    CALL tur_basla
    CALL raketi_oynat
    CALL topu_oynat
    SNE VB, 2               ; bütün tuğlalar kırıldı
    JP sonraki_seviye
    SNE VB, 1               ; top kaçtı
    JP can_kaybet
tur_sonu:
    CALL tur_bitir
    JP dongu

can_kaybet:
    CALL can_ciz            ; eski can sayısını sil
    ADD V9, EKSI1
    CALL can_ciz
    SNE V9, 0
    JP oyun_bitti
    CALL topu_raketin_ustune_koy
    JP tur_sonu

sonraki_seviye:
    LD VA, 60
    CALL kare_bekle
    LD I, seviye
    LD V0, [I]
    ADD V0, 1
    LD I, seviye            ; LD V0, [I] cosmac profilinde I'yi ilerletir, tekrar kurulur
    LD [I], V0
    JP seviye_baslat

; ------------------------------------------------------------
; Tuğlalar: 4 sıra, her sırada 7 piksellik 8 tuğla
; ------------------------------------------------------------
; Satır sayısı = seviye + 3 (en fazla 6); her satırda 8 tuğla
tuglalari_diz:
    LD I, seviye
    LD V0, [I]
    LD VC, V0
    ADD VC, 3
    LD VD, EN_COK_SATIR + 1
    SUB VD, VC              ; VF = 0 ise satır sayısı 6'yı geçti
    SE VF, 1
    LD VC, EN_COK_SATIR
    LD V7, 0
    LD I, tugla
    LD VE, TUGLA_Y
tugla_satiri:
    LD VD, 0
tugla_sutunu:
    DRW VD, VE, 2
    ADD V7, 1
    ADD VD, 8
    SE VD, 64
    JP tugla_sutunu
    ADD VE, SATIR_ARALIK
    ADD VC, EKSI1
    SE VC, 0
    JP tugla_satiri

    ; Hız: 1. seviyede tur 3 kare, sonraki seviyelerde 2 kare
    LD I, seviye
    LD V0, [I]
    SE V0, 1
    LD V0, 2
    SNE V0, 1
    LD V0, 3
    LD I, hiz
    LD [I], V0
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

    SNE V3, RAKET_Y + 1
    JP top_kacti
    SNE V3, RAKET_Y - 1
    CALL raket_kontrol
    ; Duvarlar raketten sonra: raket köşede topu duvara doğru yollarsa duvar düzeltir
    SNE V2, 0
    LD V4, 1
    SNE V2, 63
    LD V4, EKSI1
    SNE V3, 0
    LD V5, 1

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
    CALL skoru_artir
    LD VB, 0                ; sayi_ciz3 VB'yi değiştirdi
    SNE V7, 0
    LD VB, 2                ; tuğla kalmadı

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

skoru_artir:
    LD VA, V8
    LD VB, 0
    LD VC, 0
    CALL sayi_ciz3          ; eskisini sil
    ADD V8, 1
    LD VA, V8
    LD VB, 0
    LD VC, 0
    JP sayi_ciz3

can_ciz:
    LD VB, CAN_X + 10
    LD VC, 0
    LD F, V9
    DRW VB, VC, 5
    RET

; Üst bilgi:  skor   seviye   ♥ can
ust_bilgi_ciz:
    LD VA, V8
    LD VB, 0
    LD VC, 0
    CALL sayi_ciz3
    LD I, seviye
    LD V0, [I]
    LD VB, SEVIYE_X
    LD F, V0
    DRW VB, VC, 5
    LD VB, CAN_X
    LD I, kalp
    DRW VB, VC, 5
    JP can_ciz

; "SEVIYE n" yazıp bir saniye bekler
seviye_ekrani:
    CLS
    LD VB, 14
    LD VC, 13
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
    LD I, seviye
    LD V0, [I]
    LD F, V0
    DRW VB, VC, 5
    LD VA, 60
    JP kare_bekle

oyun_bitti:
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
    LD VA, V8
    ADD VB, 3
    CALL sayi_ciz3
    LD VA, 60
    CALL kare_bekle
    LD VD, K
    JP baslangic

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
kalp:  .DB 0b01101100, 0b11111110, 0b01111100, 0b00111000, 0b00010000

; Değişkenler
seviye: .DB 1
hiz:    .DB 3                   ; bir turun kare sayısı
