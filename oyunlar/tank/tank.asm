; ============================================================
; TANK DÜELLOSU (iki kişilik)
; 1. oyuncu: A sola dön, D sağa dön, W ilerle, Q ateş
; 2. oyuncu: 1 sola dön, 3 sağa dön, 2 ilerle, 4 ateş
; (PC klavyesindeki tuşlar; CHIP-8 tuş takımında 7 9 5 4 ve 1 3 2 C)
; Rakibi vuran 1 puan alır; 5 puana ilk ulaşan kazanır.
; ============================================================

; Arena y 6 - 31 arasında, çerçeveli. Ortada bir sütun ve iki tarafta
; birbirinin 180 derece döndürülmüş hali olan duvarlar var: iki oyuncu da
; aynı arenayı görür.
.TANIM ARENA_UST     6
.TANIM ARENA_ALT     31
.TANIM ADIM          3          ; tank bir güncellemede kaç piksel ilerler
.TANIM MERMI_ADIM    6          ; mermi her tur 6 piksel (6 piksellik çizgi)
.TANIM KAZANMA       5
; İki tank ve iki mermi bir turda ~140 komut: 700 komut/sn hızında 12 kare
.TANIM TUR_SURESI    12
.TANIM EKSI1         0xFF

; Tank kaydı (8 bayt, bellekte):
;   x, y, yön x 5 (0 yukarı, 5 sağ, 10 aşağı, 15 sol: sprite tablosundaki yeri),
;   sola dön tuşu, sağa dön tuşu, ilerle tuşu, ateş tuşu,
;   dönüş tuşlarının bir önceki turdaki durumu (bit 0 sol, bit 1 sağ)
; Her tur iki tank da güncellenir.
; Yazmaçlar
;   V0 - V7  güncellenen tankın kaydı
;   V8       vurulan tank: 0 yok, 1 birinci, 9 ikinci (kaydın yeri + 1)
;   V9       güncellenen tankın kaydının yeri (0 / 8)
;   VA - VC  tankın eski x, y, yönü

baslangic:
    CALL baslik
    LD V0, 0
    LD V1, 0
    LD I, skorlar
    LD [I], V1

; Her raunt: arena, skorlar, tanklar başlangıç yerlerinde, mermi yok
raunt:
    CLS
    CALL arenayi_ciz
    CALL skorlari_ciz
    LD V0, 0
    LD V1, 0
    LD V2, 0
    LD V3, 0
    LD V4, 0
    LD V5, 0
    LD V6, 0
    LD V7, 0
    LD I, mermiler
    LD [I], V3
    LD I, mermiler + 8
    LD [I], V3              ; iki mermi kaydı
    CALL tanklari_kur
    LD V8, 0

dongu:
    LD VA, TUR_SURESI
    CALL tur_basla
    LD V9, 0
    CALL tank_guncelle
    CALL mermi_guncelle
    SE V8, 0
    JP vuruldu
    LD V9, 8
    CALL tank_guncelle
    CALL mermi_guncelle
    SE V8, 0
    JP vuruldu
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
    ADD V2, 15              ; sola: yön - 1
    LD VE, 2
    AND VE, VD
    SE VE, 0
    ADD V2, 5               ; sağa: yön + 1
    LD VD, V2
    LD VE, 20
    SUB VD, VE
    SE VF, 0
    LD V2, VD               ; 20 ve üstü: bir tur döndü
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
    LD I, tank_spritelari
    SE V9, 0
    LD I, tank_spritelari + 20
    ADD I, VC
    DRW VA, VB, 5           ; eski hal silinir
    CALL sprite_yeni
    DRW V0, V1, 5
    SNE VF, 0
    JP tank_kaydet
    DRW V0, V1, 5           ; bir şeye değdi: geri al
    LD I, tank_spritelari
    SE V9, 0
    LD I, tank_spritelari + 20
    ADD I, VC
    DRW VA, VB, 5
    LD V0, VA
    LD V1, VB
    LD V2, VC
tank_kaydet:
    LD I, tanklar
    ADD I, V9
    LD [I], V7
    SKP V6
    RET

; ------------------------------------------------------------
; Ateş: mermi uçmuyorsa namlunun önünde 6 piksellik bir çizgi olarak çıkar
; ------------------------------------------------------------
    LD VC, V2
    LD VA, V0
    ADD VA, 2
    LD VB, V1
    ADD VB, 2               ; tankın ortası
    SNE V2, 0
    ADD VB, 0xF8            ; yukarı: y - 6
    SNE V2, 5
    ADD VA, 3               ; sağa: x + 5
    SNE V2, 10
    ADD VB, 3               ; aşağı: y + 5
    SE V2, 15
    JP ates_mermi
    LD VD, V0
    LD VE, 7
    SUB VD, VE
    SNE VF, 0
    RET                     ; sol duvara dayalı: namlu ekran dışına taşar
    ADD VA, 0xF8            ; sola: x - 6
ates_mermi:
    CALL mermi_adresi
    LD V3, [I]
    SE V3, 0
    RET                     ; mermi zaten uçuyor
    LD V0, VA
    LD V1, VB
    LD V2, VC
    LD V3, 1
    CALL bip_kisa
    CALL mermi_sprite
    DRW V0, V1, 6
    SE VF, 0
    JP mermi_carpti         ; namlunun önü dolu
    JP mermi_kaydet

; ------------------------------------------------------------
; Mermi (kayıt: x, y, yön, uçuyor mu): her tur MERMI_ADIM ilerler.
; Çizgi bir turda geçtiği yolun tamamını kapladığı için ince duvarların
; içinden geçemez. Bir şeye değerse silinir; değdiği yer bir tanksa V8.
; ------------------------------------------------------------
mermi_guncelle:
    CALL mermi_adresi
    LD V3, [I]
    SNE V3, 0
    RET
    CALL mermi_sprite
    DRW V0, V1, 6           ; eski yer
    SNE V2, 0
    ADD V1, 256 - MERMI_ADIM
    SNE V2, 5
    ADD V0, MERMI_ADIM
    SNE V2, 10
    ADD V1, MERMI_ADIM
    SNE V2, 15
    ADD V0, 256 - MERMI_ADIM
    DRW V0, V1, 6
    SE VF, 0
    JP mermi_carpti
mermi_kaydet:
    CALL mermi_adresi
    LD [I], V3
    RET
mermi_carpti:
    DRW V0, V1, 6           ; mermi silinir, değdiği pikseller geri gelir
    CALL vurulan_bul
    LD V3, 0
    JP mermi_kaydet

; I = bu tankın mermi kaydı (tank kaydıyla aynı aralıkta: 8 bayt)
mermi_adresi:
    LD I, mermiler
    ADD I, V9
    RET

; I = mermi çizgisi: yukarı / aşağı dikey, sağa / sola yatay
mermi_sprite:
    LD I, mermi_dikey
    LD VD, 1
    AND VD, V2
    SE VD, 0
    LD I, mermi_yatay
    RET

; Mermi çizgisi (V0, V1, yön V2) hangi tankın kutusuna değiyor? V8'e yazar.
vurulan_bul:
    LD VA, V0
    LD VB, V1
    LD VC, V0
    LD VE, V1
    LD VD, 1
    AND VD, V2
    SE VD, 0
    ADD VC, 5               ; yatay çizgi: x .. x+5
    SNE VD, 0
    ADD VE, 5               ; dikey çizgi: y .. y+5
    LD I, tanklar
    LD V1, [I]
    CALL kesisir
    SE VD, 0
    LD V8, 1
    LD I, tanklar + 8
    LD V1, [I]
    CALL kesisir
    SE VD, 0
    LD V8, 9
    RET

; Çizgi kutusu (VA..VC, VB..VE) ile tank kutusu (V0..V0+4, V1..V1+4)
; kesişiyor mu? VD = 1 kesişiyor
kesisir:
    LD VD, VC
    SUB VD, V0
    SNE VF, 0
    JP kesismez
    LD VD, V0
    ADD VD, 4
    SUB VD, VA
    SNE VF, 0
    JP kesismez
    LD VD, VE
    SUB VD, V1
    SNE VF, 0
    JP kesismez
    LD VD, V1
    ADD VD, 4
    SUB VD, VB
    SNE VF, 0
    JP kesismez
    LD VD, 1
    RET
kesismez:
    LD VD, 0
    RET

; ------------------------------------------------------------
; Tank vuruldu: yanıp söner, öbür oyuncu puan alır
; ------------------------------------------------------------
vuruldu:
    LD V9, V8
    ADD V9, EKSI1           ; vurulan tankın kaydı
    LD I, tanklar
    ADD I, V9
    LD V2, [I]
    CALL bip_uzun
    LD V8, 8
patlama:
    CALL sprite_yeni
    DRW V0, V1, 5
    LD VA, 5
    CALL kare_bekle
    ADD V8, EKSI1
    SE V8, 0
    JP patlama
    ; puan: öbür tank (kayıt yeri 0 / 8 -> skor 0 / 1)
    CALL skorlari_ciz       ; eski skorlar silinir
    LD I, skorlar
    LD V1, [I]
    SE V9, 0
    ADD V0, 1
    SNE V9, 0
    ADD V1, 1
    LD I, skorlar
    LD [I], V1
    CALL skorlari_ciz
    LD VA, 40
    CALL kare_bekle
    SNE V0, KAZANMA
    JP birinci_kazandi
    SNE V1, KAZANMA
    JP ikinci_kazandi
    JP raunt

; Üstte: her oyuncunun tankı ve puanı (XOR)
skorlari_ciz:
    LD I, tank_spritelari
    LD VA, 0
    LD VB, 0
    DRW VA, VB, 5
    LD I, tank_spritelari + 20
    LD VA, 52
    DRW VA, VB, 5
    LD I, skorlar
    LD V1, [I]
    LD F, V0
    LD VA, 7
    DRW VA, VB, 5
    LD F, V1
    LD VA, 59
    DRW VA, VB, 5
    RET

ilerle:
    SNE V2, 0
    ADD V1, 256 - ADIM
    SNE V2, 5
    ADD V0, ADIM
    SNE V2, 10
    ADD V1, ADIM
    SNE V2, 15
    ADD V0, 256 - ADIM
    RET

; I = bu tankın yön sprite'ı. İkinci tankın sprite'ları 20 bayt ileride.
sprite_yeni:
    LD I, tank_spritelari
    SE V9, 0
    LD I, tank_spritelari + 20
    ADD I, V2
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
; Başlık ve kazanan ekranı
; ------------------------------------------------------------
baslik:
    CLS
    LD VB, 22
    LD VC, 3
    LD I, harf_T
    CALL harf_yaz
    ADD VB, EKSI1
    LD I, harf_A
    CALL harf_yaz
    LD I, harf_N
    CALL harf_yaz
    LD I, harf_K
    CALL harf_yaz
    LD VB, 12
    LD VC, 10
    LD I, harf_D
    CALL harf_yaz
    LD I, harf_U
    CALL harf_yaz
    LD I, harf_E
    CALL harf_yaz
    LD I, harf_L
    CALL harf_yaz
    LD I, harf_L
    CALL harf_yaz
    LD I, harf_O
    CALL harf_yaz
    LD I, harf_S
    CALL harf_yaz
    LD I, harf_U
    CALL harf_yaz
    LD VB, 14
    LD VC, 22
    LD I, tank_spritelari + 5      ; sağa bakan 1. tank
    DRW VB, VC, 5
    LD VB, 45
    LD I, tank_spritelari + 35     ; sola bakan 2. tank
    DRW VB, VC, 5
    LD VD, K
    RET

birinci_kazandi:
    LD V5, 1
    JP kazandi
ikinci_kazandi:
    LD V5, 2
kazandi:
    CALL bip_uzun
    LD VA, 30
    CALL kare_bekle
    CLS
    LD VB, 12
    LD VC, 6
    LD I, harf_O
    CALL harf_yaz
    LD I, harf_Y
    CALL harf_yaz
    LD I, harf_U
    CALL harf_yaz
    LD I, harf_N
    CALL harf_yaz
    LD I, harf_C
    CALL harf_yaz
    LD I, harf_U
    CALL harf_yaz
    ADD VB, 3
    LD F, V5
    DRW VB, VC, 5
    LD VB, 14
    LD VC, 15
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
    ; kazananın tankı
    LD I, tank_spritelari
    SE V5, 1
    LD I, tank_spritelari + 20
    LD VB, 30
    LD VC, 24
    DRW VB, VC, 5
    LD VA, 60
    CALL kare_bekle
    LD VD, K
    JP baslangic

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
    .DB 55, 8, 10, 0x1, 0x3, 0x2, 0xC, 0
mermi_dikey:  .DB 0x80, 0x80, 0x80, 0x80, 0x80, 0x80
mermi_yatay:  .DB 0xFC, 0x00, 0x00, 0x00, 0x00, 0x00
skorlar:      .DB 0, 0
mermiler:     .DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
tanklar:
