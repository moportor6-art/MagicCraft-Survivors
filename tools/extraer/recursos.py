"""Exporta recursos por su ruta de Resources (como los carga el juego).
Uso: python3 -I recursos.py <Magicraft_Data> <salida> <prefijo_ruta> [...]
ej.: textures/spellicons textures/wandicons textures/unitmodels"""
import UnityPy, os, sys, json
d, out, prefs = sys.argv[1], sys.argv[2], sys.argv[3:]
g=UnityPy.load(os.path.join(d,"globalgamemanagers"))
ext=None; cont=None
for o in g.objects:
    if o.type.name=="ResourceManager": cont=o.read().m_Container
gf=list(g.files.values())[0]
externos=[e.path for e in gf.externals]
cache={}
def objeto(fid,pid):
    nombre=os.path.basename(externos[fid-1]) if fid>0 else "globalgamemanagers"
    if nombre not in cache: cache[nombre]=UnityPy.load(os.path.join(d,nombre))
    env=cache[nombre]
    for f in env.files.values():
        if hasattr(f,"objects") and pid in f.objects: return f.objects[pid]
    return None
meta={}; n=0
for ruta,pp in cont:
    if not any(ruta.startswith(p) for p in prefs): continue
    o=objeto(pp.m_FileID,pp.m_PathID)
    if o is None or o.type.name not in ("Sprite","Texture2D","AudioClip","TextAsset"): continue
    x=o.read(); dst=os.path.join(out,ruta); os.makedirs(os.path.dirname(dst),exist_ok=True)
    if o.type.name in ("Sprite","Texture2D"):
        x.image.save(dst+".png"); n+=1
        if o.type.name=="Sprite": meta[ruta]={"pivot":[x.m_Pivot.x,x.m_Pivot.y],"ppu":x.m_PixelsToUnits,"w":x.m_Rect.width,"h":x.m_Rect.height}
    elif o.type.name=="AudioClip":
        for nm,data in x.samples.items(): open(dst+os.path.splitext(nm)[1],"wb").write(data); n+=1
json.dump(meta,open(os.path.join(out,"_meta_%s.json"%prefs[0].replace("/","_")),"w"),ensure_ascii=False)
print("exportados",n)
