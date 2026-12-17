#!/usr/bin/env python3
"""2.1.8: partículas originales de los hechizos de Magicraft -> data/hechizos_fx.json + assets/fx/orig/*.png

Basado en el extractor de AnimonSurvivor (tools/fx/skillfx_extract.py + compilar_fx.py), adaptado a Magicraft:
los efectos de los hechizos están en resources.assets como prefabs con nombre "<familia>_<Tipo>_<Elemento>"
(1001_Trail_Fire, 1007_Explosion_Void, 1018_FallExplosion_Thunder...). Cada prefab es una jerarquía de
ParticleSystem; de cada uno se guarda lo que Godot necesita para rehacerlo con CPUParticles2D:
vida, velocidad, tamaño, rotación, color inicial, ráfagas y tasa, forma (radio y ángulo), color y tamaño a lo
largo de la vida, hoja de animación (UV), gravedad, modo de mezcla y la textura.

Uso: python3 -I tools/fx/magicraft_fx.py   (lee el cliente en /home/claude/cliente/Magicraft)
Las texturas se reducen a 256 px como mucho (móvil).
"""
import json, os, re, sys
import UnityPy
from PIL import Image

UnityPy.config.FALLBACK_UNITY_VERSION = "2022.3.20f1"
CLIENTE = os.environ.get("MAGICRAFT", "/home/claude/cliente/Magicraft/Magicraft_Data/")
RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT_TEX = os.path.join(RAIZ, "assets/fx/orig")
os.makedirs(OUT_TEX, exist_ok=True)
NOMBRE = re.compile(r"^(\d{4,5})_([A-Za-z0-9]+(?:_\d)?)_?([A-Za-z]+(?:_H)?)?$")
ELEMENTOS = {"Player", "Fire", "Frozen", "Thunder", "Venom", "Mucus", "Void", "Monster", "Monster_H"}

env = UnityPy.load(CLIENTE + "resources.assets")
objs = {o.path_id: o for o in env.objects}
go_tr, tr_go, hijos, trs = {}, {}, {}, {}
for o in env.objects:
    if o.type.name in ("Transform", "RectTransform"):
        t = o.read_typetree(); g = t["m_GameObject"]["m_PathID"]
        go_tr[g] = o.path_id; tr_go[o.path_id] = g; hijos[o.path_id] = [c["m_PathID"] for c in t["m_Children"]]; trs[o.path_id] = t
nombres = {o.path_id: o.peek_name() for o in env.objects if o.type.name == "GameObject"}

def curva(c):
    st = c.get("minMaxState", 0); s = float(c.get("scalar", 1.0)); mn = float(c.get("minScalar", s))
    ks = [(round(k["time"], 3), round(k["value"], 4)) for k in c.get("maxCurve", {}).get("m_Curve", [])]
    if st == 3: return {"min": min(mn, s), "max": max(mn, s)}
    if st in (1, 2) and ks: return {"min": s, "max": s, "curva": ks}
    return {"min": s, "max": s}

def col(c): return [round(c["r"], 3), round(c["g"], 3), round(c["b"], 3), round(c["a"], 3)]

def grad(g):
    return {"c": [(round(g["ctime%d" % i] / 65535, 3), col(g["key%d" % i])[:3]) for i in range(g["m_NumColorKeys"])],
            "a": [(round(g["atime%d" % i] / 65535, 3), round(g["key%d" % i]["a"], 3)) for i in range(g["m_NumAlphaKeys"])]}

def color_inicial(c):
    st = c["minMaxState"]
    if st == 0: return [col(c["maxColor"])]
    if st == 2: return [col(c["minColor"]), col(c["maxColor"])]
    g = grad(c["maxGradient"])   # degradado aleatorio: se toman sus extremos
    a0 = g["a"][0][1]; a1 = g["a"][-1][1]
    return [g["c"][0][1] + [a0], g["c"][-1][1] + [a1]]

_tex = {}
def textura(mat_ptr):
    """(ruta res://, aditivo) o (None, _) si la textura está en otro archivo"""
    if mat_ptr["m_FileID"] != 0 or mat_ptr["m_PathID"] == 0 or mat_ptr["m_PathID"] not in objs:
        return None, False
    mo = objs[mat_ptr["m_PathID"]]
    m = mo.read_typetree()
    nombre_mat = str(m.get("m_Name", "")).lower()
    sh = ""
    if m["m_Shader"]["m_FileID"] == 0 and m["m_Shader"]["m_PathID"] in objs:
        try: sh = objs[m["m_Shader"]["m_PathID"]].peek_name() or ""
        except Exception: sh = ""
    floats = dict(m["m_SavedProperties"].get("m_Floats", []))
    # mezcla aditiva: shaders "Additive"/"Add" o el destino de mezcla = One (1)
    aditivo = "add" in sh.lower() or "additive" in nombre_mat or "add" in nombre_mat.split("_") or float(floats.get("_DstBlend", 10)) == 1.0
    for k, v in m["m_SavedProperties"]["m_TexEnvs"]:
        if k in ("_MainTex", "_BaseMap") and v["m_Texture"]["m_PathID"]:
            tp = v["m_Texture"]
            if tp["m_FileID"] != 0 or tp["m_PathID"] not in objs:
                return None, aditivo
            pid = tp["m_PathID"]
            if pid not in _tex:
                d = objs[pid].read()
                nombre = re.sub(r"[^A-Za-z0-9_\-]", "_", d.m_Name)
                ruta = os.path.join(OUT_TEX, nombre + ".png")
                try:
                    im = d.image.convert("RGBA")
                    a = im.getchannel("A")
                    if a.getextrema()[0] > 250:   # sin alfa: alfa por luminancia
                        im.putalpha(im.convert("L"))
                    if max(im.size) > 256:
                        im.thumbnail((256, 256), Image.LANCZOS)
                    im.save(ruta)
                    _tex[pid] = "res://assets/fx/orig/%s.png" % nombre
                except Exception:
                    _tex[pid] = None
            return _tex[pid], aditivo
    return None, aditivo

def emisores(raiz_go):
    res = []
    def rec(t, pos, esc, activo):
        tt = trs[t]; lp = tt["m_LocalPosition"]; ls = tt["m_LocalScale"]
        p = (pos[0] + lp["x"] * esc, pos[1] + lp["y"] * esc); e = esc * abs(ls["x"] or 1.0)
        g = tr_go[t]; go = objs[g].read_typetree()
        activo = activo and bool(go.get("m_IsActive", 1))
        ps = rd = None
        for c in go["m_Component"]:
            o = objs.get(c["component"]["m_PathID"])
            if o is None: continue
            if o.type.name == "ParticleSystem": ps = o.read_typetree()
            elif o.type.name == "ParticleSystemRenderer": rd = o.read_typetree()
        if activo and ps and rd and rd.get("m_Enabled", 1) and rd.get("m_Materials"):
            I = ps["InitialModule"]; E = ps["EmissionModule"]; S = ps["ShapeModule"]; uv = ps.get("UVModule", {})
            tex, adi = textura(rd["m_Materials"][0])
            if tex:
                rafagas = [(round(b["time"], 3), float(b["countCurve"]["scalar"]), int(b.get("cycleCount", 1)), round(float(b.get("repeatInterval", 0.01)), 3))
                           for b in E.get("m_Bursts", [])] if E["enabled"] else []
                rad = S.get("radius", 0)
                rad = rad.get("value", 0) if isinstance(rad, dict) else rad
                res.append({
                    "n": nombres[g], "pos": [round(p[0], 3), round(p[1], 3)], "esc": round(e, 3),
                    "dur": round(ps["lengthInSec"], 3), "loop": bool(ps["looping"]), "retardo": curva(ps.get("startDelay", {"minMaxState": 0, "scalar": 0}))["max"],
                    "vida": curva(I["startLifetime"]), "vel": curva(I["startSpeed"]), "tam": curva(I["startSize"]),
                    "rot": curva(I["startRotation"]), "color": color_inicial(I["startColor"]),
                    "grav": curva(I.get("gravityModifier", {"minMaxState": 0, "scalar": 0}))["max"],
                    "max": int(I["maxNumParticles"]),
                    "tasa": curva(E["rateOverTime"])["max"] if E["enabled"] else 0.0,
                    "tasa_dist": curva(E.get("rateOverDistance", {"minMaxState": 0, "scalar": 0}))["max"] if E["enabled"] else 0.0,
                    "rafagas": rafagas,
                    "forma": {"on": bool(S["enabled"]), "tipo": int(S["type"]), "radio": round(float(rad or 0), 3), "angulo": round(float(S.get("angle", 0)), 2)},
                    "col_vida": grad(ps["ColorModule"]["gradient"]["maxGradient"]) if ps["ColorModule"]["enabled"] else None,
                    "tam_vida": curva(ps["SizeModule"]["curve"]) if ps["SizeModule"]["enabled"] else None,
                    "uv": [int(uv.get("tilesX", 1)), int(uv.get("tilesY", 1))] if uv.get("enabled") else [1, 1],
                    "tex": tex, "add": bool(adi), "estirada": int(rd.get("m_RenderMode", 0)) == 1,
                })
        for h in hijos.get(t, []):
            rec(h, p, e, activo)
    rec(go_tr[raiz_go], (0.0, 0.0), 1.0, True)
    return res

efectos = {}
n_prefabs = 0
for g, n in nombres.items():
    if not n or g not in go_tr or trs[go_tr[g]]["m_Father"]["m_PathID"] != 0:
        continue
    m = re.match(r"^(\d{4,5})_(.+)$", n)
    if not m:
        continue
    n_prefabs += 1
    em = emisores(g)
    if em:
        efectos[n] = em
# índice: familia -> tipo -> elemento -> nombre del prefab
indice = {}
for n in efectos:
    partes = n.split("_")
    fam = partes[0][:4]
    resto = partes[1:]
    elem = "Player"
    if resto and resto[-1] == "H" and len(resto) >= 2:
        elem = resto[-2] + "_H"; resto = resto[:-2]
    elif resto and resto[-1] in ELEMENTOS:
        elem = resto[-1]; resto = resto[:-1]
    tipo = "_".join(resto) or "Spell"
    indice.setdefault(fam, {}).setdefault(tipo, {}).setdefault(elem, n)
json.dump({"_nota": "Partículas originales de los hechizos (Magicraft). Generado por tools/fx/magicraft_fx.py",
           "efectos": efectos, "indice": indice},
          open(os.path.join(RAIZ, "data/hechizos_fx.json"), "w"), ensure_ascii=False, separators=(",", ":"))
print("prefabs", n_prefabs, "con partículas", len(efectos), "familias", len(indice), "texturas", len([v for v in _tex.values() if v]))
