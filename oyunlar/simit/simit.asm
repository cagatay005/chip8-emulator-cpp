; ============================================================
; SİMİT VE MARTI
; A sol, D sağ, W şemsiyeyi aç
; Simitçisin. Martılar tepede dolaşıp tablandaki simitlere dalıyor.
; Dalan martının altına git ve tam zamanında şemsiyeyi açıp martıyı kovala.
; Şemsiye kapalıyken altında durmak işe yaramaz: martı simiti elinden kapar.
; 10 ve 25 puanda yeni martı gelir; her 15 puanda fırından taze simit çıkar.
; Simitler biterse oyun biter.
; ============================================================

; Ekran:
;   y 0 - 4    skor
;   y 5, 8, 11 martıların uçtuğu hatlar (her martının kendi hattı)
;   y 19 - 27  simitçi (şemsiyenin üstü y 19)
;   y 28 - 31  simitler (6 tane, x = 4 + 10k)
.TANIM GOK_Y         5          ; ilk martının hattı, sonrakiler 3 piksel aşağıda
.TANIM MARTI_BOY     3
.TANIM MARTI_EN_SAG  58         ; martı 6 piksel genişliğinde
.TANIM SEMSIYE_Y     19
.TANIM OYUNCU_BOY    9
.TANIM OYUNCU_EN_SAG 56
.TANIM SIMIT_Y       28
.TANIM SIMIT_SAYISI  6
.TANIM DALIS_SONU    SIMIT_Y - MARTI_BOY   ; martı simitin hemen üstünde
.TANIM KONTROL_Y     SEMSIYE_Y - MARTI_BOY ; bir adım daha inerse şemsiyeye değer

; Martı durumları
.TANIM UCUS          0
.TANIM DALIS         1
.TANIM KACIS         2

; Olaylar (VC): martı güncellenirken olur, döngüde işlenir
.TANIM OLAY_PUAN     1
.TANIM OLAY_SIMIT    2
.TANIM OLAY_YAZ      3          ; puanın ikinci turu: yeni skor yazılır

.TANIM ACIK_SURE     6          ; şemsiye kaç tur açık kalır
.TANIM BEKLEME_SURESI 6         ; kapandıktan sonra kaç tur açılamaz
.TANIM EN_COK_MARTI  3
.TANIM IKINCI_MARTI  10         ; bu puanlarda yeni martı gelir
.TANIM UCUNCU_MARTI  25
.TANIM TAZE_SIMIT    15         ; her bu kadar puanda bir simit geri gelir
.TANIM BEKLEME_EN_AZ 8          ; martı dalmadan önce en az kaç adım uçar
.TANIM TUR_SURESI    6
.TANIM TUS_SOL       0x7        ; A
.TANIM TUS_SAG       0x9        ; D
.TANIM TUS_SEMSIYE   0x5        ; W
.TANIM EKSI1         0xFF

; Yazmaçlar
;   V0 - V5  güncellenen martının kaydı (bellekte 6 bayt):
;            x, y, durum, yön (+1 / -1), kanat (0 / 3), bekleme ya da hedef simit
;   V6       simitçinin x'i        V7 kalan simitler (bit k = k. simit)
;   V8       şemsiye sayacı: BEKLEME_SURESI'nden büyükse açık, 1 - BEKLEME_SURESI
;            arası kapalı ve beklemede, 0 ise açılmaya hazır
;   V9       sıradaki martının kaydının yeri (0, 6, 12)
;   VA, VB   martının eski x, y'si (silmek için)
;   VC       olay: martı güncellenince oluşur, bir sonraki tur işlenir

baslangic:
    CALL baslik
    CLS
    LD V0, 0
    LD V1, 6
    LD V2, TAZE_SIMIT
    LD I, skor
    LD [I], V2              ; skor, martı kayıtlarının sonu, taze simit sayacı
    CALL skoru_ciz
    CALL simitleri_diz
    LD V6, 28
    LD I, oyuncu
    LD VB, SEMSIYE_Y
    DRW V6, VB, OYUNCU_BOY
    LD V9, 0
    CALL marti_kur
    LD V8, 0
    LD VC, 0

; Bir turda ya bir martı güncellenir ya da bir önceki turun olayı işlenir
; (skor yazmak, yeni martı, taze simit): ikisi aynı turda turu uzatıyordu.
dongu:
    LD VA, TUR_SURESI
    CALL tur_basla
    CALL semsiye
    CALL oyuncu_hareket
    SE VC, 0
    JP olay_turu
    CALL marti_guncelle
tur_sonu:
    CALL tur_bitir
    JP dongu
olay_turu:
    CALL olaylari_isle
    SNE V7, 0
    JP oyun_bitti
    JP tur_sonu

; ------------------------------------------------------------
; Şemsiye: W ile ACIK_SURE tur açılır, sonra kapanır ve BEKLEME_SURESI tur
; açılamaz. W basılı tutulursa bekleme bitmez: her açış yeni bir basış ister.
; Açıp kapamak sadece üstteki 3 satırın farkını çizmektir.
; ------------------------------------------------------------
semsiye:
    SE V8, 0
    JP semsiye_say
    LD VD, TUS_SEMSIYE
    SKNP VD
    JP semsiye_ac
    RET
semsiye_ac:
    LD V8, ACIK_SURE + BEKLEME_SURESI
    JP semsiye_ciz
semsiye_say:
    SE V8, 1
    JP semsiye_azalt
    LD VD, TUS_SEMSIYE
    SKNP VD
    RET
semsiye_azalt:
    ADD V8, EKSI1
    SE V8, BEKLEME_SURESI
    RET
semsiye_ciz:
    LD I, semsiye_fark
    LD VD, SEMSIYE_Y
    DRW V6, VD, 3
    RET

; ------------------------------------------------------------
; Simitçi: A / D ile 2 piksel kayar. Yeni yerinde martıya değerse
; (çarpışma bayrağı) geri döner: dalmış martının içinden geçilmez.
; ------------------------------------------------------------
oyuncu_hareket:
    LD VD, TUS_SOL
    SKNP VD
    JP sola
    LD VD, TUS_SAG
    SKNP VD
    JP saga
    RET
sola:
    SNE V6, 0
    RET
    LD VA, 0xFE
    JP oyuncu_kay
saga:
    SNE V6, OYUNCU_EN_SAG
    RET
    LD VA, 2
oyuncu_kay:
    LD I, oyuncu
    LD VD, V8
    LD VE, BEKLEME_SURESI + 1
    SUB VD, VE              ; VF = 1 ise şemsiye açık
    SE VF, 0
    LD I, oyuncu_acik
    LD VB, SEMSIYE_Y
    LD VD, V6
    ADD V6, VA
    DRW VD, VB, OYUNCU_BOY  ; eski yer silinir
    DRW V6, VB, OYUNCU_BOY
    SNE VF, 0
    RET
    DRW V6, VB, OYUNCU_BOY  ; martıya değdi: geri
    DRW VD, VB, OYUNCU_BOY
    LD V6, VD
    RET

; ------------------------------------------------------------
; Martılar: her tur bir martı güncellenir (sırayla). Her martı kendi
; hattında uçar: hat = GOK_Y + 3 * sıra.
;   UÇUŞ:  yatay uçar, kenarda döner. Bekleme bitince altındaki
;          simite hizalandığı an dalışa geçer.
;   DALIŞ: aşağı iner. Simitçinin üstüne gelince şemsiye açıksa
;          kovalanır (puan), kapalıysa simiti elinden kapar.
;          Simitçi yoksa simite kadar iner ve kapar.
;   KAÇIŞ: yukarı çıkar, hatta varınca yeniden uçar.
; ------------------------------------------------------------
marti_guncelle:
    LD I, marti_sonu
    LD V0, [I]
    ADD V9, 6
    SNE V9, V0
    LD V9, 0
    LD I, martilar
    ADD I, V9
    LD V5, [I]
    LD VA, V0
    LD VB, V1
    LD VC, 0
    LD VD, 3
    XOR V4, VD              ; kanat çırpar
    SNE V2, DALIS
    JP dalis
    SNE V2, KACIS
    JP kacis

    ADD V0, V3
    SNE V0, 0
    CALL yonu_cevir
    SNE V0, MARTI_EN_SAG
    CALL yonu_cevir
    SE V5, 0
    JP bekleme_azalt
    ; Hizada simit var mı? hiza tablosu x'e göre simitin bitini verir
    LD VD, V0
    LD I, hiza
    ADD I, VD
    LD V0, [I]
    LD VE, V0
    LD V0, VD
    AND VE, V7
    SNE VE, 0
    JP marti_ciz
    LD V2, DALIS
    LD V5, VE               ; hedef simitin biti
    JP marti_ciz
bekleme_azalt:
    ADD V5, EKSI1
    JP marti_ciz

dalis:
    SE V1, KONTROL_Y
    JP dalis_in
    ; Simitçi martının altında mı? (x aralıkları kesişiyor mu)
    LD VD, V0
    ADD VD, 5
    SUB VD, V6              ; martı x + 5 - simitçi x
    SNE VF, 0
    JP dalis_in
    LD VE, 12
    SUB VE, VD
    SNE VF, 0
    JP dalis_in
    LD V2, KACIS
    LD VD, V8
    LD VE, BEKLEME_SURESI + 1
    SUB VD, VE
    SNE VF, 0
    JP simiti_kap           ; şemsiye kapalı
    LD VC, OLAY_PUAN        ; kovalandı
    JP marti_ciz
dalis_in:
    ADD V1, 1
    SE V1, DALIS_SONU
    JP marti_ciz
    LD V2, KACIS
simiti_kap:
    LD VD, V5
    AND VD, V7
    SNE VD, 0
    JP marti_ciz            ; simit başka martıya gitmiş
    XOR V7, V5              ; simit kapıldı
    LD VC, OLAY_SIMIT
    LD VD, V0
    ADD VD, 1
    LD VE, SIMIT_Y
    LD I, simit
    DRW VD, VE, 4
    JP marti_ciz

kacis:
    ADD V1, EKSI1
    CALL hat_bul
    SE V1, VD
    JP marti_ciz
    LD V2, UCUS
    RND V5, 15
    ADD V5, BEKLEME_EN_AZ

; Eski kare silinir, yenisi çizilir; kayıt belleğe geri yazılır
marti_ciz:
    LD VE, 3
    XOR VE, V4              ; eski kanat
    LD I, marti_kareleri
    ADD I, VE
    DRW VA, VB, MARTI_BOY
    LD I, marti_kareleri
    ADD I, V4
    DRW V0, V1, MARTI_BOY
    LD I, martilar
    ADD I, V9
    LD [I], V5
    RET

yonu_cevir:
    LD VD, 0
    SUBN V3, VD             ; V3 = -V3
    RET

; VD = martının hattı: GOK_Y + 3 * sıra = GOK_Y + V9 / 2
hat_bul:
    LD VD, V9
    SHR VD
    ADD VD, GOK_Y
    RET

; V9'daki martı kendi hattında, rastgele bir yerde ve beklemeyle başlar
marti_kur:
    RND V0, 31
    ADD V0, 12
    CALL hat_bul
    LD V1, VD
    LD V2, UCUS
    LD V3, 1
    LD V4, 0
    RND V5, 31
    ADD V5, BEKLEME_EN_AZ
    LD I, martilar
    ADD I, V9
    LD [I], V5
    LD I, marti_kareleri
    DRW V0, V1, MARTI_BOY
    RET

; ------------------------------------------------------------
; Olaylar, skor ve simitler
; ------------------------------------------------------------
; Puan iki turda işlenir: önce eski skor silinip skor artar,
; sonraki turda yenisi yazılır ve yeni martı / taze simit kontrol edilir.
olaylari_isle:
    SE VC, OLAY_PUAN
    JP skor_yaz
    LD VC, OLAY_YAZ
    CALL bip_kisa
    CALL skoru_ciz          ; eski skor silinir
    LD I, skor
    LD V2, [I]              ; V0 skor, V1 martıların sonu, V2 taze simit sayacı
    SE V0, 255
    ADD V0, 1
    ADD V2, EKSI1
    LD I, skor
    LD [I], V2
    RET
skor_yaz:
    SE VC, OLAY_YAZ
    JP simit_gitti
    LD VC, 0
    CALL skoru_ciz
    LD I, skor
    LD V2, [I]
    SNE V2, 0
    CALL taze_simit
    SNE V0, IKINCI_MARTI
    JP yeni_marti
    SNE V0, UCUNCU_MARTI
    JP yeni_marti
    RET
simit_gitti:
    LD VC, 0
    JP bip_uzun

; Martı sayısı bir artar, yeni martı kendi hattında belirir
yeni_marti:
    LD VB, V9
    LD I, marti_sonu
    LD V0, [I]
    LD V9, V0
    ADD V0, 6
    LD I, marti_sonu
    LD [I], V0
    CALL marti_kur
    LD V9, VB
    JP bip_uzun

; Eksik ilk simit geri gelir (hepsi yerindeyse bir şey olmaz)
taze_simit:
    LD V2, TAZE_SIMIT
    LD I, skor
    LD [I], V2
    LD VD, 1
    LD VE, 4
taze_ara:
    LD VA, V7
    AND VA, VD
    SNE VA, 0
    JP taze_koy
    SHL VD
    ADD VE, 10
    SE VE, 4 + 10 * SIMIT_SAYISI
    JP taze_ara
    RET
taze_koy:
    OR V7, VD
    LD VA, SIMIT_Y
    LD I, simit
    DRW VE, VA, 4
    RET

; Skor üç basamak, sol üstte (XOR)
skoru_ciz:
    LD I, skor
    LD V0, [I]
    LD I, basamaklar
    LD B, V0
    LD V2, [I]
    LD VD, 0
    LD VE, 0
    LD F, V0
    DRW VD, VE, 5
    ADD VD, 5
    LD F, V1
    DRW VD, VE, 5
    ADD VD, 5
    LD F, V2
    DRW VD, VE, 5
    RET

; ------------------------------------------------------------
; Başlık: SIMIT VE MARTI, bir martı ve bir simit; bir tuşla başlar
; ------------------------------------------------------------
baslik:
    CLS
    LD VB, 20
    LD VC, 3
    LD I, harf_S
    CALL harf_yaz
    LD I, harf_I
    CALL harf_yaz
    ADD VB, EKSI1
    LD I, harf_M
    CALL harf_yaz
    LD I, harf_I
    CALL harf_yaz
    ADD VB, EKSI1
    LD I, harf_T
    CALL harf_yaz
    LD VB, 27
    LD VC, 10
    LD I, harf_V
    CALL harf_yaz
    LD I, harf_E
    CALL harf_yaz
    LD VB, 20
    LD VC, 17
    LD I, harf_M
    CALL harf_yaz
    LD I, harf_A
    CALL harf_yaz
    LD I, harf_R
    CALL harf_yaz
    LD I, harf_T
    CALL harf_yaz
    ADD VB, EKSI1
    LD I, harf_I
    CALL harf_yaz
    LD VB, 48
    LD VC, 6
    LD I, marti_kareleri
    DRW VB, VC, MARTI_BOY
    LD VB, 10
    LD VC, 24
    LD I, simit
    DRW VB, VC, 4
    LD VD, K
    RET

; ------------------------------------------------------------
; Oyun bitti: OYUN BITTI, skor ve rekor; bir tuşla yeniden
; ------------------------------------------------------------
oyun_bitti:
    CALL bip_uzun
    LD I, skor
    LD V0, [I]
    LD V8, V0
    LD I, rekor
    LD V0, [I]
    SUB V0, V8              ; VF = 0 ise rekor geçildi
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

simitleri_diz:
    LD V7, 0b00111111
    LD I, simit
    LD VD, 4
    LD VE, SIMIT_Y
simit_dongu:
    DRW VD, VE, 4
    ADD VD, 10
    SE VD, 4 + 10 * SIMIT_SAYISI
    JP simit_dongu
    RET

.EKLE "../ortak/ortak.asm"

; ------------------------------------------------------------
; Veri
; ------------------------------------------------------------
oyuncu:
    .DB 0b00010000          ;   ...#....   kapalı şemsiye
    .DB 0b00111000          ;   ..###...
    .DB 0b00111000          ;   ..###...
    .DB 0b00010000          ;   ...#....   sap
    .DB 0b00111000          ;   ..###...   baş
    .DB 0b00111000
    .DB 0b00010000
    .DB 0b00111000          ;   gövde
    .DB 0b00101000          ;   bacaklar
oyuncu_acik:
    .DB 0b00111100          ;   ..####..   açık şemsiye
    .DB 0b01111110          ;   .######.
    .DB 0b11111111          ;   ########
    .DB 0b00010000
    .DB 0b00111000
    .DB 0b00111000
    .DB 0b00010000
    .DB 0b00111000
    .DB 0b00101000
semsiye_fark:               ; kapalı XOR açık
    .DB 0b00101100
    .DB 0b01000110
    .DB 0b11000111

marti_kareleri:
    .DB 0b10000100          ; kanatlar yukarıda
    .DB 0b01001000
    .DB 0b00110000
    .DB 0b00000000          ; kanatlar açık
    .DB 0b11111100
    .DB 0b00110000

simit:
    .DB 0b01100000
    .DB 0b10010000
    .DB 0b10010000
    .DB 0b01100000

; hiza[x]: martı x'teyken tam altında duran simitin biti (yoksa 0)
hiza:
    .DB 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x02, 0x00, 0x00
    .DB 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x04, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00
    .DB 0x00, 0x08, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x10, 0x00, 0x00, 0x00, 0x00
    .DB 0x00, 0x00, 0x00, 0x00, 0x00, 0x20, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00

; Oyun durumu: sırası önemli, tek LD ile okunur
skor:         .DB 0
marti_sonu:   .DB 6             ; martı sayısı x 6
taze_sayac:   .DB TAZE_SIMIT
basamaklar:   .DB 0, 0, 0
rekor:        .DB 0
; Martı kayıtları ROM'un bittiği yerden başlar (6 bayt x EN_COK_MARTI)
martilar:
