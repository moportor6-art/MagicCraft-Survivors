"""Exporta Sprites/Texture2D por nombre (prefijos) usando idx/index.json.
Uso: python3 -I nombres.py <Magicraft_Data> <index.json> <salida> <prefijo> [...]"""
import UnityPy, os, sys, json
d, idx, out, prefs = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4:]
ix = json.load(open(idx))
por_archivo = {}
for tipo in ("Sprite", "Texture2D"):
    for f, pid, n in ix[tipo]:
        if any(n.startswith(p) for p in prefs):
            por_archivo.setdefault(f, []).append((tipo, pid, n))
os.makedirs(out, exist_ok=True)
hechos = set()
for f, lst in por_archivo.items():
    env = UnityPy.load(os.path.join(d, f))
    objs = {}
    for fo in env.files.values():
        if hasattr(fo, "objects"):
            objs.update(fo.objects)
    for tipo, pid, n in sorted(lst):  # Sprite antes que Texture2D: el recorte del sprite gana
        if n in hechos or pid not in objs:
            continue
        try:
            img = objs[pid].read().image
        except Exception:
            continue
        if img is None or img.width < 4:
            continue
        img.save(os.path.join(out, n.replace(" ", "_") + ".png"))
        hechos.add(n)
print(len(hechos))
