# ornekler/merhaba.ch8 üretir: çerçeve, "CHIP-8" yazısı ve sekerek bip çalan bir top
import sys
kod=[]; etiket={}; duzelt=[]
def k(h): kod.append(h)
def adr(): return 0x200+2*len(kod)
def et(ad): etiket[ad]=adr()
def ref(op, ad): duzelt.append((len(kod), op, ad)); k(0)
# --- statik çizim ---
k(0x00E0)
# üst ve alt çizgi
k(0x6000); k(0x6100); k(0x621F)
ref(0xA000,'yatay')
et('yatay_dongu'); k(0xD011); k(0xD021); k(0x7008); k(0x3040); ref(0x1000,'yatay_dongu')
# sol ve sağ çizgi (15 satırlık dikey sprite iki kez)
ref(0xA000,'dikey'); k(0x6000); k(0x613F); k(0x6201)
k(0xD02F); k(0xD12F); k(0x6210); k(0xD02F); k(0xD12F)
# "CHIP-8"
k(0x6011); k(0x6206)
for h in ['C','H','I','P','-','8']:
    ref(0xA000,'harf_'+h); k(0xD025); k(0x7005)
# top
k(0x600A); k(0x6114); k(0x6201); k(0x6301)
ref(0xA000,'top'); k(0xD012)
# --- ana döngü ---
et('dongu')
k(0x6402); k(0xF415)
et('bekle'); k(0xF407); k(0x3400); ref(0x1000,'bekle')
ref(0xA000,'top'); k(0xD012)
k(0x8024); k(0x8134)
k(0x403D); ref(0x2000,'sola')
k(0x4001); ref(0x2000,'saga')
k(0x411D); ref(0x2000,'yukari')
k(0x410D); ref(0x2000,'asagi')
ref(0xA000,'top'); k(0xD012)
ref(0x1000,'dongu')
# alt programlar
et('sola'); k(0x62FF); ref(0x2000,'bip'); k(0x00EE)
et('saga'); k(0x6201); ref(0x2000,'bip'); k(0x00EE)
et('yukari'); k(0x63FF); ref(0x2000,'bip'); k(0x00EE)
et('asagi'); k(0x6301); ref(0x2000,'bip'); k(0x00EE)
et('bip'); k(0x6503); k(0xF518); k(0x00EE)
# --- veriler ---
veri=bytearray()
def veri_et(ad, baytlar):
    etiket[ad]=0x200+2*len(kod)+len(veri); veri.extend(baytlar)
veri_et('yatay',[0xFF]); veri_et('dikey',[0x80]*15)
harfler={'C':[0xF0,0x80,0x80,0x80,0xF0],'H':[0x90,0x90,0xF0,0x90,0x90],'I':[0xE0,0x40,0x40,0x40,0xE0],
 'P':[0xF0,0x90,0xF0,0x80,0x80],'-':[0,0,0xF0,0,0],'8':[0xF0,0x90,0xF0,0x90,0xF0]}
for h,b in harfler.items(): veri_et('harf_'+h,b)
veri_et('top',[0xC0,0xC0])
for i,op,ad in duzelt: kod[i]=op|etiket[ad]
rom=bytearray()
for h in kod: rom += bytes([h>>8, h&0xFF])
rom+=veri
open(sys.argv[1],'wb').write(rom); print(len(rom),'bayt')
