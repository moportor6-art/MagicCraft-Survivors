"""Copia y adapta los recursos extraídos del primer piso a assets/ del proyecto (Android: tamaños contenidos).
Uso: python3 -I tools/preparar_01.py <carpeta_extract> <raiz_proyecto>"""
import sys, os, shutil, json, glob
from PIL import Image
EX, PR = sys.argv[1], sys.argv[2]
A = os.path.join(PR, "assets")
def put(src, dst, maxlado=None, recorte=None):
    dst=os.path.join(A,dst); os.makedirs(os.path.dirname(dst),exist_ok=True)
    im=Image.open(src).convert("RGBA")
    if recorte: im=im.crop(recorte)
    bb=im.getbbox()
    if bb and not dst.endswith(("suelo0.png","suelo1.png")): im=im.crop(bb)
    if maxlado and max(im.size)>maxlado:
        r=maxlado/max(im.size); im=im.resize((max(1,int(im.width*r)),max(1,int(im.height*r))),Image.LANCZOS)
    im.save(dst)
T=lambda *p: os.path.join(EX,*p)
# mago (Spine pre-renderizado)
for f in glob.glob(T("mago","*.png"))+[T("mago","meta.json")]:
    d=os.path.join(A,"mago"); os.makedirs(d,exist_ok=True); shutil.copy(f,d)
# enemigos del piso 1
en={
 "limo_agua":["tex2/Monster4_Water1.png","tex2/Monster4_Water2.png","tex2/Monster4_Water3.png","tex2/Monster4_WaterSpitBefore.png","tex2/Monster4_WaterSpit.png"],
 "limo_moco":["tex2/Monster4_Mucus1.png","tex2/Monster4_Mucus2.png","tex2/Monster4_Mucus3.png","tex2/Monster4_MucusSpitBefore.png","tex2/Monster4_MucusSpit.png"],
 "limo_fuego":["tex2/Monster4_Fire1.png","tex2/Monster4_Fire2.png","tex2/Monster4_Fire3.png","tex2/Monster4_FireSpitBefore.png","tex2/Monster4_FireSpit.png"],
 "seta":["tex2/Monster8_01_1.png","tex2/Monster8_01_2.png","tex2/Monster8_01_3.png"],
 "seta_roja":["tex2/Monster8_03_1.png","tex2/Monster8_03_2.png","tex2/Monster8_03_3.png"],
 "bolita":["tex2/Monster5_01_Normal.png"],
 "bolita_b":["tex2/Monster5_02_Normal.png","tex2/Monster5_02_Attack.png"],
 "esfera_morada":["tex3/Monster10_05.png"], "esfera_amarilla":["tex3/Monster10_06.png"],
 "piedra":["tex3/Monster16_1.png"],
 "calamar":["tex2/Monster23_1.png","tex2/Monster23_2.png"],
 "ojo":["tex3/Monster20_01_Head.png"],
 "arana":["tex2/Monster1_01.png","tex2/Monster1_01_Leg.png"],
 "gusano":["tex3/Elite2_%d.png"%i for i in range(1,7)],
}
for k,lst in en.items():
    for i,f in enumerate(lst):
        mx=220 if k=="gusano" else 128
        put(T(f),"enemigos/%s/%d.png"%(k,i),mx)
# jefe 1 (mitad izquierda de la hoja = cuerpo)
put(T("tex3/Boss1.png"),"enemigos/jefe1/0.png",320,(0,0,512,512))
put(T("tex3/Boss1.png"),"enemigos/jefe1/1.png",320,(512,0,1024,512))
# mapa
put(T("tex3/T3_Tile0.png"),"mapa/suelo0.png",512); put(T("tex3/T3_Tile1.png"),"mapa/suelo1.png",512)
for f in sorted(glob.glob(T("tex3","T3_D*.png"))):
    n=os.path.basename(f)
    if "Dave" in n: continue
    put(f,"mapa/deco/"+n.replace("T3_","").lower(),160)
# fx
for n in ["ShadowCircle","Glow1","Glow_001","Flare04","Flare_FatDot","Trail01","Circle_ChunkyBorder","Circle93","Lightning_Spark_002"]:
    put(T("tex3",n+".png"),"fx/%s.png"%n.lower(),128)
# iconos
R=os.path.join(EX,"res","textures")
for sub,dst in [("spellicons","iconos/hechizos"),("wandicons","iconos/varitas"),("relicicons","iconos/reliquias")]:
    for f in glob.glob(os.path.join(R,sub,"*.png")):
        put(f,os.path.join(dst,os.path.basename(f)),96)
for n in ["11","12","13","31","32","33","21"]:
    put(os.path.join(R,"resourceicons",n+".png"),"iconos/recursos/%s.png"%n,64)
for n in ["0","1","3","4"]:
    put(os.path.join(R,"levelreward",n+".png"),"iconos/recompensa/%s.png"%n,128)
# audio
d=os.path.join(A,"audio"); os.makedirs(d,exist_ok=True)
for f in glob.glob(os.path.join(EX,"audio","*.ogg")):
    n=os.path.basename(f)
    if any(x in n for x in ["Dave","Frog","Girl","Horse","Huang","Activate","Talent","Research","Training","Chapter","DeadMusic"]) and not n.startswith("BGM_Chapter1"): continue
    shutil.copy(f,d)
print("listo")
