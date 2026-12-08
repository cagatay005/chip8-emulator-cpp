; ============================================================
; TANK DÜELLOSU (iki kişilik)
; 1. oyuncu: A sola dön, D sağa dön, W ilerle, Q ateş
; 2. oyuncu: 1 sola dön, 3 sağa dön, 2 ilerle, 4 ateş
; (PC klavyesindeki tuşlar; CHIP-8 tuş takımında 7 9 5 4 ve 1 3 2 C)
; ============================================================

; Arena y 6 - 31 arasında, çerçeveli. Ortada bir sütun ve iki tarafta
; birbirinin 180 derece döndürülmüş hali olan duvarlar var: iki oyuncu da
; aynı arenayı görür.
.TANIM ARENA_UST     6
.TANIM ARENA_ALT     31
.TANIM ADIM          2          ; tank bir güncellemede kaç piksel ilerler
.TANIM TUR_SURESI    8
.TANIM EKSI1         0xFF

; Tank kaydı (8 bayt, bellekte):
;   x, y, yön (0 yukarı, 1 sağ, 2 aşağı, 3 sol),
;   sola dön tuşu, sağa dön tuşu, ilerle tuşu, ateş tuşu,
;   dönüş tuşlarının bir önceki turdaki durumu (bit 0 sol, bit 1 sağ)
; Her tur iki tank da güncellenir.
; Yazmaçlar
;   V0 - V7  güncellenen tankın kaydı
;   V9       güncellenen tankın kaydının yeri (0 / 8)
;   VA - VC  tankın eski x, y, yönü

baslangic:
    CLS
    CALL arenayi_ciz
    CALL tanklari_kur

dongu:
    LD VA, TUR_SURESI
    CALL tur_basla
    LD V9, 0
    CALL tank_guncelle
    LD V9, 8
    CALL tank_guncelle
    CALL tur_bitir
    JP dongu

; ------------------------------------------------------------
; Tank: dönüş tuşlarına yeni basıldıysa 90 derece döner, ilerle
; basılıysa ADIM piksel ilerler. Yeni hali duvara ya da öbür tanka
; değerse (çarpışma bayrağı) eski haline döner.
; ------------------------------------------------------------
tank_guncelle:
    LD I, tanklar
    ADD I, V9
    LD V7, [I]
    LD VA, V0
    LD VB, V1
    LD VC, V2

    ; Dönüş tuşları: bir önceki turda basılı olmayan yeni basıştır
    LD VD, 0
    SKNP V3
    LD VD, 1
    LD VE, 2
    SKNP V4
    OR VD, VE
    SNE VD, V7
    JP donus_yok            ; durum değişmedi
    LD VE, V7
    LD V7, VD
    XOR VE, VD
    AND VD, VE              ; yeni basılanlar
    LD VE, 1
    AND VE, VD
    SE VE, 0
    ADD V2, 3               ; sola: yön - 1
    LD VE, 2
    AND VE, VD
    SE VE, 0
    ADD V2, 1               ; sağa: yön + 1
    LD VE, 3
    AND V2, VE
donus_yok:
    SKNP V5
    CALL ilerle

    ; Değişen bir şey yoksa çizim de yok
    SE V0, VA
    JP tank_ciz
    SE V1, VB
    JP tank_ciz
    SE V2, VC
    JP tank_ciz
    JP tank_kaydet
tank_ciz:
    CALL sprite_eski
    DRW VA, VB, 5           ; eski hal silinir
    CALL sprite_yeni
    DRW V0, V1, 5
    SNE VF, 0
    JP tank_kaydet
    DRW V0, V1, 5           ; bir şeye değdi: geri al
    CALL sprite_eski
    DRW VA, VB, 5
    LD V0, VA
    LD V1, VB
    LD V2, VC
tank_kaydet:
    LD I, tanklar
    ADD I, V9
    LD [I], V7
    RET

ilerle:
    SNE V2, 0
    ADD V1, 256 - ADIM
    SNE V2, 1
    ADD V0, ADIM
    SNE V2, 2
    ADD V1, ADIM
    SNE V2, 3
    ADD V0, 256 - ADIM
    RET

; I = bu tankın yön sprite'ı (5 bayt). İkinci tankın sprite'ları 20 bayt ileride.
sprite_eski:
    LD VD, VC
    JP sprite_bul
sprite_yeni:
    LD VD, V2
sprite_bul:
    LD VE, VD
    ADD VD, VD
    ADD VD, VD
    ADD VD, VE              ; yön * 5
    SE V9, 0
    ADD VD, 20
    LD I, tank_spritelari
    ADD I, VD
    RET

; Başlangıç kayıtları kopyalanır ve iki tank çizilir
tanklari_kur:
    LD I, ilk_tanklar
    LD V7, [I]
    LD I, tanklar
    LD [I], V7
    LD V9, 0
    CALL tanki_ciz
    LD I, ilk_tanklar + 8
    LD V7, [I]
    LD I, tanklar + 8
    LD [I], V7
    LD V9, 8
    CALL tanki_ciz
    LD V9, 0
    RET
tanki_ciz:
    CALL sprite_yeni
    DRW V0, V1, 5
    RET

; ------------------------------------------------------------
; Arena: çerçeve ve iç duvarlar (tablodan: x, y, sprite, yükseklik)
; ------------------------------------------------------------
arenayi_ciz:
    LD VA, 0
duvar_dongu:
    LD I, duvarlar
    ADD I, VA
    LD V3, [I]              ; V0 x, V1 y, V2 sprite yeri, V3 yükseklik
    SNE V0, 0xFF
    RET
    LD I, duvar_spritelari
    ADD I, V2
    LD VD, V3
    SNE VD, 1
    JP duvar_1
    SNE VD, 2
    JP duvar_2
    SNE VD, 6
    JP duvar_6
    SNE VD, 8
    JP duvar_8
    DRW V0, V1, 12
    JP duvar_sonraki
duvar_1:
    DRW V0, V1, 1
    JP duvar_sonraki
duvar_2:
    DRW V0, V1, 2
    JP duvar_sonraki
duvar_6:
    DRW V0, V1, 6
    JP duvar_sonraki
duvar_8:
    DRW V0, V1, 8
duvar_sonraki:
    ADD VA, 4
    JP duvar_dongu

.EKLE "../ortak/ortak.asm"

; ------------------------------------------------------------
; Veri
; ------------------------------------------------------------
tank_spritelari:
; 1. tank (dolu)
    .DB 0b00100000, 0b10101000, 0b11111000, 0b11111000, 0b10001000   ; yukarı
    .DB 0b11110000, 0b01100000, 0b01111000, 0b01100000, 0b11110000   ; sağ
    .DB 0b10001000, 0b11111000, 0b11111000, 0b10101000, 0b00100000   ; aşağı
    .DB 0b01111000, 0b00110000, 0b11110000, 0b00110000, 0b01111000   ; sol
; 2. tank (gövdesi delikli)
    .DB 0b00100000, 0b10101000, 0b11011000, 0b11111000, 0b10001000   ; yukarı
    .DB 0b11110000, 0b01100000, 0b01011000, 0b01100000, 0b11110000   ; sağ
    .DB 0b10001000, 0b11111000, 0b11011000, 0b10101000, 0b00100000   ; aşağı
    .DB 0b01111000, 0b00110000, 0b11010000, 0b00110000, 0b01111000   ; sol

; Duvar sprite'ları (tablodaki yerleri: 0 yatay, 2 dikey, 14 sütun, 22 blok)
duvar_spritelari:
    .DB 0xFF, 0xFF
    .DB 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80
    .DB 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0
    .DB 0xC0, 0xC0, 0xC0, 0xC0, 0xC0, 0xC0

; x, y, sprite yeri, yükseklik (1, 2, 6, 8 ya da 12; x = 0xFF: son)
duvarlar:
    ; üst ve alt çizgi: 8 x 8 piksel
    .DB 0, ARENA_UST, 0, 1,   8, ARENA_UST, 0, 1,   16, ARENA_UST, 0, 1,   24, ARENA_UST, 0, 1
    .DB 32, ARENA_UST, 0, 1,  40, ARENA_UST, 0, 1,  48, ARENA_UST, 0, 1,   56, ARENA_UST, 0, 1
    .DB 0, ARENA_ALT, 0, 1,   8, ARENA_ALT, 0, 1,   16, ARENA_ALT, 0, 1,   24, ARENA_ALT, 0, 1
    .DB 32, ARENA_ALT, 0, 1,  40, ARENA_ALT, 0, 1,  48, ARENA_ALT, 0, 1,   56, ARENA_ALT, 0, 1
    ; sol ve sağ kenar: 7 - 30 arası, 12 + 12 satır
    .DB 0, 7, 2, 12,   0, 19, 2, 12,   63, 7, 2, 12,   63, 19, 2, 12
    ; ortadaki sütun ve 180 derece simetrik duvar çiftleri
    .DB 30, 15, 14, 8
    .DB 10, 11, 0, 2,   46, 24, 0, 2
    .DB 18, 22, 22, 6,  44, 9, 22, 6
    .DB 0xFF, 0, 0, 0

; Başlangıç: 1. tank sol altta yukarı bakar, 2. tank sağ üstte aşağı bakar
ilk_tanklar:
    .DB 4, 24, 0, 0x7, 0x9, 0x5, 0x4, 0
    .DB 55, 8, 2, 0x1, 0x3, 0x2, 0xC, 0
tanklar:
