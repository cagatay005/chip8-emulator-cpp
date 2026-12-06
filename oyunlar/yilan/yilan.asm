; ============================================================
; YILAN
; W yukarı, A sol, S aşağı, D sağ
; Yemleri ye, uza. Duvara ya da kendine çarpma. Her 5 yemde hızlanır.
; ============================================================

; Oyun alanı 2x2 piksellik hücrelerden oluşur: 31 x 12 hücre.
; Hücre (x, y) ekranda (1 + 2x, ALAN_Y + 2y) pikselinden başlar.
.TANIM ALAN_GENISLIK 31
.TANIM ALAN_YUKSEKLIK 12
.TANIM ALAN_Y        7
.TANIM BASLANGIC_BOYU 4
.TANIM BASLANGIC_HIZI 8         ; bir adım 8 kare (saniyede 7.5 adım)
.TANIM EN_HIZLI      3          ; bir adım en az 3 kare
.TANIM BUYUME        2          ; yem yiyince kaç hücre daha uzanır
.TANIM SKOR_X        1
.TANIM REKOR_X       48

; Yönler
.TANIM YUKARI 0
.TANIM SAG    1
.TANIM ASAGI  2
.TANIM SOL    3

.TANIM TUS_YUKARI 0x5           ; W
.TANIM TUS_SOL    0x7           ; A
.TANIM TUS_ASAGI  0x8           ; S
.TANIM TUS_SAG    0x9           ; D
.TANIM EKSI1      0xFF

; Yazmaçlar
;   V0, V1  bellekle veri alışverişi (LD V1, [I] / LD [I], V1)
;   V2, V3  başın x, y hücresi
;   V4      gidilen yön          V5 oyuncunun istediği yön
;   V6      halka tamponda başın sırası
;   V7      halka tamponda kuyruğun sırası
;   V8      daha kaç hücre uzanacak
;   V9      skor
;
; Gövde "halka tampon"da (ring buffer) tutulur: her hücre (x, y) olarak 2 bayt.
; Baş ilerledikçe yeni hücre başa yazılır, kuyruktaki hücre silinir. Sıra
; numaraları 8 bit olduğu için 255'ten sonra kendiliğinden 0'a döner.

baslangic:
    CLS
    LD V9, 0
    LD V0, BASLANGIC_HIZI
    LD I, hiz
    LD [I], V0
    CALL ust_cubuk_ciz
    CALL cerceve_ciz
    CALL yilani_kur
    CALL yem_koy

dongu:
    LD I, hiz
    LD V0, [I]
    LD VA, V0
    CALL tur_basla
    CALL yon_sec
    CALL ilerle
    SE VB, 0                ; ilerle çarpışmada VB = 1 döndürür
    JP oyun_bitti
    CALL tuslarla_bekle
    JP dongu

; ------------------------------------------------------------
; Tur beklenirken tuşlar okunur; kısa basışlar da kaçmasın
; ------------------------------------------------------------
tuslarla_bekle:
    LD VD, TUS_YUKARI
    SKNP VD
    LD V5, YUKARI
    LD VD, TUS_SAG
    SKNP VD
    LD V5, SAG
    LD VD, TUS_ASAGI
    SKNP VD
    LD V5, ASAGI
    LD VD, TUS_SOL
    SKNP VD
    LD V5, SOL
    LD VA, DT
    SE VA, 0
    JP tuslarla_bekle
    RET

; İstenen yön geldiği yönün tam tersiyse yok sayılır.
; Yönler 0-3 arası: zıt yönlerin XOR'u her zaman 2'dir.
yon_sec:
    LD VD, V5
    XOR VD, V4
    SNE VD, 2
    RET
    LD V4, V5
    RET

; ------------------------------------------------------------
; Bir adım: başı ilerlet, çarpışmaları ve yemi kontrol et.
; Çarpışmada VB = 1 döner. Oyun sonuna buradan JP ile gidilmez: alt
; programdan dönülmeden atlanırsa yığında dönüş adresi kalır ve her
; yeni oyunda yığın biraz daha dolar.
; ------------------------------------------------------------
ilerle:
    LD VB, 0
    SNE V4, YUKARI
    ADD V3, EKSI1
    SNE V4, SAG
    ADD V2, 1
    SNE V4, ASAGI
    ADD V3, 1
    SNE V4, SOL
    ADD V2, EKSI1

    ; Duvar: alanın dışı (0'ın altı 8 bitte 255 olur)
    SNE V2, EKSI1
    JP carpti
    SNE V2, ALAN_GENISLIK
    JP carpti
    SNE V3, EKSI1
    JP carpti
    SNE V3, ALAN_YUKSEKLIK
    JP carpti

    ; Yem: baş yemin üstüne geldiyse yem zaten çizili, baş olarak kalır
    LD I, yem
    LD V1, [I]
    SE V0, V2
    JP yemedi
    SE V1, V3
    JP yemedi
    JP yem_yendi

yemedi:
    ; Önce kuyruk silinir; baş, az önce boşalan kuyruk hücresine girebilir
    SE V8, 0
    JP uzan
    CALL kuyrugu_oku
    CALL hucre_ciz
    ADD V7, 1
    JP basi_ciz
uzan:
    ADD V8, EKSI1

basi_ciz:
    LD V0, V2
    LD V1, V3
    CALL hucre_ciz
    SE VF, 0                ; dolu bir hücreye çizildi: yılan kendine çarptı
    JP carpti
    ADD V6, 1
    JP basi_kaydet

carpti:
    LD VB, 1
    RET

yem_yendi:
    ADD V6, 1
    LD V0, V2
    LD V1, V3
    CALL basi_kaydet
    ADD V8, BUYUME
    CALL bip_kisa

    LD VA, V9               ; eski skoru sil, yenisini çiz
    LD VB, SKOR_X
    LD VC, 0
    CALL sayi_ciz3
    ADD V9, 1
    LD VA, V9
    LD VB, SKOR_X
    LD VC, 0
    CALL sayi_ciz3
    LD VB, 0                ; sayi_ciz3 VB'yi değiştirdi, çarpışma yok

    ; Her 5 yemde bir adım süresi bir kare kısalır
    LD VD, V9
yem_bes_kontrol:
    SNE VD, 0
    JP hizlan
    SNE VD, 1
    JP yem_koy
    SNE VD, 2
    JP yem_koy
    SNE VD, 3
    JP yem_koy
    SNE VD, 4
    JP yem_koy
    ADD VD, 0xFB            ; - 5
    JP yem_bes_kontrol
hizlan:
    LD I, hiz
    LD V0, [I]
    SE V0, EN_HIZLI
    ADD V0, EKSI1
    LD I, hiz
    LD [I], V0
    JP yem_koy

; I = govde + 2 * sira
basi_kaydet:
    LD I, govde
    ADD I, V6
    ADD I, V6
    LD [I], V1
    RET

kuyrugu_oku:
    LD I, govde
    ADD I, V7
    ADD I, V7
    LD V1, [I]
    RET

; (V0, V1) hücresine 2x2 blok çizer (XOR: aynı yere tekrar çizmek siler)
hucre_ciz:
    LD VD, V0
    ADD VD, V0
    ADD VD, 1
    LD VE, V1
    ADD VE, V1
    ADD VE, ALAN_Y
    LD I, blok
    DRW VD, VE, 2
    RET

; ------------------------------------------------------------
; Yem: rastgele boş bir hücreye konur
; ------------------------------------------------------------
yem_koy:
    RND V0, 31
    SNE V0, ALAN_GENISLIK   ; 0-30 arası olmalı
    JP yem_koy
    RND V1, 15
    LD VD, V1
    LD VE, ALAN_YUKSEKLIK
    SUB VD, VE              ; VF = 1 ise y >= 12, alan dışı
    SE VF, 0
    JP yem_koy
    CALL hucre_ciz
    SE VF, 0                ; yılanın üstüne geldi: geri al, tekrar dene
    JP yem_geri_al
    LD I, yem
    LD [I], V1
    RET
yem_geri_al:
    CALL hucre_ciz
    JP yem_koy

; ------------------------------------------------------------
; Üst çubuk:  skor  YILAN  rekor
; ------------------------------------------------------------
ust_cubuk_ciz:
    LD VA, V9
    LD VB, SKOR_X
    LD VC, 0
    CALL sayi_ciz3
    LD VB, 20
    LD VC, 0
    LD I, harf_Y
    CALL harf_yaz
    LD I, harf_I
    CALL harf_yaz
    ADD VB, EKSI1
    LD I, harf_L
    CALL harf_yaz
    LD I, harf_A
    CALL harf_yaz
    LD I, harf_N
    CALL harf_yaz
    LD I, rekor
    LD V0, [I]
    LD VA, V0
    LD VB, REKOR_X
    LD VC, 0
    JP sayi_ciz3

; ------------------------------------------------------------
; Oyun sonu:  OYUN BITTI / SKOR nnn / REKOR nnn
; ------------------------------------------------------------
oyun_bitti:
    CALL bip_uzun
    LD VA, 60
    CALL kare_bekle

    ; Rekor kırıldıysa kaydet
    LD I, rekor
    LD V0, [I]
    LD VD, V0
    SUB VD, V9              ; VF = 0 ise skor rekordan büyük
    SE VF, 0
    JP sonuc_ekrani
    LD V0, V9
    LD I, rekor
    LD [I], V0

sonuc_ekrani:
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

    LD VB, 12
    LD VC, 14
    LD I, harf_S
    CALL harf_yaz
    LD I, harf_K
    CALL harf_yaz
    LD I, harf_O
    CALL harf_yaz
    LD I, harf_R
    CALL harf_yaz
    LD VA, V9
    LD VB, 41
    CALL sayi_ciz3

    LD VB, 12
    LD VC, 22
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
    LD I, rekor
    LD V0, [I]
    LD VA, V0
    LD VB, 41
    LD VC, 22
    CALL sayi_ciz3

    LD VA, 60
    CALL kare_bekle
    LD VD, K
    JP baslangic

; ------------------------------------------------------------
; Başlangıç: ortada sağa giden 4 hücrelik yılan
; ------------------------------------------------------------
yilani_kur:
    LD V4, SAG
    LD V5, SAG
    LD V8, 0
    LD V7, 0
    LD V6, EKSI1            ; ilk kayıtta 0 olacak
    LD V2, 12
    LD V3, 6
yilani_kur_dongu:
    LD V0, V2
    LD V1, V3
    CALL hucre_ciz
    ADD V6, 1
    CALL basi_kaydet
    ADD V2, 1
    SE V6, BASLANGIC_BOYU - 1
    JP yilani_kur_dongu
    ADD V2, EKSI1           ; baş son çizilen hücre
    RET

; Oyun alanının çevresine 1 piksellik çerçeve
cerceve_ciz:
    LD I, cizgi_yatay
    LD VD, 0
cerceve_yatay:
    LD VE, ALAN_Y - 1
    DRW VD, VE, 1
    LD VE, 31
    DRW VD, VE, 1
    ADD VD, 8
    SE VD, 64
    JP cerceve_yatay
    LD I, cizgi_dikey
    LD VD, 0
    LD VE, ALAN_Y
    DRW VD, VE, 12
    LD VE, ALAN_Y + 12
    DRW VD, VE, 12
    LD VD, 63
    LD VE, ALAN_Y
    DRW VD, VE, 12
    LD VE, ALAN_Y + 12
    DRW VD, VE, 12
    RET

.EKLE "../ortak/ortak.asm"

; ------------------------------------------------------------
; Veri
; ------------------------------------------------------------
blok:        .DB 0xC0, 0xC0

; Değişkenler (ROM'daki bu baytlar oyun sırasında değişir)
yem:         .DB 0, 0           ; yemin x, y hücresi
hiz:         .DB BASLANGIC_HIZI ; bir adımın kare sayısı
rekor:       .DB 0              ; oyun yeniden başlasa da korunur
cizgi_yatay: .DB 0xFF
cizgi_dikey: .DB 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80

; Gövde tamponu (256 hücre x 2 bayt) ROM'un bittiği yerden başlar. ROM dosyasına
; yazılmaz; emülatör belleği sıfırla başlattığı için yer ayırmaya gerek yok.
govde:
