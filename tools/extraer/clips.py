"""Extrae los cuadros de sprite de los AnimationClip de Magicraft a PNG + json.
Uso: python3 -I clips.py <Magicraft_Data> <salida> <prefijo> [<prefijo> ...]
Cada clip -> <salida>/<clip>/<n>.png y <salida>/<clip>/clip.json (fps, duración, pivote)."""
import UnityPy, os, sys, json
from UnityPy.enums import ClassIDType
d, out, prefs = sys.argv[1], sys.argv[2], sys.argv[3:]
files=[os.path.join(d,f) for f in sorted(os.listdir(d)) if f.endswith(".assets") or f.startswith("level")]
env=UnityPy.load(*files)
hechos=0
for o in env.objects:
    if o.type.name!="AnimationClip": continue
    try: n=o.peek_name()
    except Exception: continue
    if not any(n.startswith(p) for p in prefs): continue
    c=o.read()
    maps=c.m_ClipBindingConstant.pptrCurveMapping
    if not maps: continue
    carpeta=os.path.join(out,n); os.makedirs(carpeta,exist_ok=True)
    frames=[]
    for i,pp in enumerate(maps):
        try:
            sp=pp.deref_parse_as_object() if hasattr(pp,"deref_parse_as_object") else pp.read()
            img=sp.image
            img.save(os.path.join(carpeta,"%02d.png"%i))
            r=sp.m_Rect; pv=sp.m_Pivot
            frames.append({"w":r.width,"h":r.height,"pivot":[pv.x,pv.y],"ppu":sp.m_PixelsToUnits})
        except Exception as e:
            frames.append({"error":str(e)[:80]})
    json.dump({"clip":n,"fps":c.m_SampleRate,"loop":bool(getattr(c.m_MuscleClip,"m_LoopTime",False)) if hasattr(c,"m_MuscleClip") else True,
               "duracion":c.m_MuscleClip.m_StopTime if hasattr(c,"m_MuscleClip") else 0,"frames":frames},
              open(os.path.join(carpeta,"clip.json"),"w"),ensure_ascii=False)
    hechos+=1
print("clips:",hechos)
