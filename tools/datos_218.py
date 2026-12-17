#!/usr/bin/env python3
"""2.1.18: auditoría original vs port III.
OJO: en el cliente la mayoría de iconos del capítulo mecánico son una imagen de relleno repetida (la del Mago esqueleto
fusionado) y los modelos de sus élites y jefes son todos el mismo retrato: solo se añaden los que tienen arte propio. El capítulo mecánico (appearChapter 500 del original) en la Legión mecánica
(mapa 11) y en el Sin Fin: sus monstruos (icono original), las versiones «pesadas» (sin icono propio en el cliente: el
icono de su versión normal, más grande y oscuro), las élites «Súper» y los jefes con arte en el cliente (unitmodels).
Uso: python3 -I tools/datos_218.py <extract> <repo>"""
import collections, json, os, shutil, statistics, sys
from PIL import Image

EX, REPO = sys.argv[1], sys.argv[2]
L = lambda n: json.load(open(os.path.join(EX, "configs", n + ".txt"), encoding="utf-8-sig"))
U = {u["id"]: u for u in L("UnitConfig")}
TX = {x["id"]: (x.get("spanish_spain") or "") for x in L("TextConfig_Unit")}
ICON = os.path.join(EX, "res/textures/uniticons")
MODEL = os.path.join(EX, "res/textures/unitmodels")
import hashlib
_h = lambda f: hashlib.md5(open(f, "rb").read()).hexdigest()
RELLENO = {_h(os.path.join(ICON, "105622.png"))}
# un modelo repetido en varias unidades es de relleno
_hm = collections.Counter(_h(os.path.join(MODEL, f)) for f in os.listdir(MODEL))
RELLENO |= {h for h, c in _hm.items() if c > 2}
tiene = lambda d, i: os.path.exists(os.path.join(d, "%d.png" % i)) and _h(os.path.join(d, "%d.png" % i)) not in RELLENO
ENEM = os.path.join(REPO, "data/enemigos.json")
PISOS = os.path.join(REPO, "data/pisos.json")
SF = os.path.join(REPO, "data/sin_fin.json")
enemigos = json.load(open(ENEM, encoding="utf-8"))
pisos = json.load(open(PISOS, encoding="utf-8"))
sf = json.load(open(SF, encoding="utf-8"))
mapa = [m for m in pisos if m["id"] == 11][0]

def ia_de(u):
    if u["moveSpeed"] <= 0:
        return "disparar"
    if u["isFly"]:
        return "volar"
    if u["moveSpeed"] >= 7:
        return "embestir"
    if u["moveSpeed"] >= 4.5:
        return "rapido"
    return ["caminar", "caminar", "saltar", "disparar"][u["id"] % 4] if u["moveSpeed"] < 3 else "caminar"

# IA a mano para los que el original hace distinto (torretas quietas que disparan, drones que se lanzan...)
IA = {130201: "disparar", 130501: "disparar", 130601: "disparar", 130901: "disparar", 131101: "disparar", 131201: "volar",
      131301: "disparar", 131701: "embestir", 132101: "embestir", 132301: "disparar", 132401: "disparar", 131001: "saltar"}

def arte(k, src):
    dst = os.path.join(REPO, "assets/enemigos", k)
    os.makedirs(dst, exist_ok=True)
    shutil.copy(src, os.path.join(dst, "0.png"))

def pesado(src, dst_k):
    """Versión pesada: el icono de la normal, más oscura y con un borde rojizo (en el cliente no tiene icono propio)."""
    im = Image.open(src).convert("RGBA")
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            px[x, y] = (min(255, int(r * 0.78 + 18)), int(g * 0.7), int(b * 0.7), a)
    dst = os.path.join(REPO, "assets/enemigos", dst_k)
    os.makedirs(dst, exist_ok=True)
    im.save(os.path.join(dst, "0.png"))

def nombre(uid):
    return TX.get(12000000 + uid, "")

# escala de vida del mapa 11 (la de su roster actual respecto al original)
ks = [enemigos[k]["vida"] / U[enemigos[k]["id"]]["maxHP"] for k in mapa["roster"] if k in enemigos and U.get(enemigos[k]["id"], {}).get("maxHP", 0) > 0]
esc = statistics.median(ks)
mec = sorted((u for u in U.values() if u.get("appearChapter") == 500), key=lambda u: u["id"])
roster, elites, sin_arte, informe = [], [], [], collections.OrderedDict()
for u in mec:
    uid = u["id"]
    if u["unitType"] == 3 and u["maxHP"] < 1e6:
        k = "u%d" % uid
        n = nombre(uid)
        base = uid - 1
        if tiene(ICON, uid):
            arte(k, os.path.join(ICON, "%d.png" % uid))
            tam = round(0.8 + (max(Image.open(os.path.join(ICON, "%d.png" % uid)).size) / 128.0) * 0.5, 2)
        elif "pesad" in n.lower() and tiene(ICON, base):
            pesado(os.path.join(ICON, "%d.png" % base), k)
            tam = round((0.8 + (max(Image.open(os.path.join(ICON, "%d.png" % base)).size) / 128.0) * 0.5) * 1.3, 2)
        else:
            sin_arte.append(n or str(uid))
            continue
        enemigos[k] = {"id": uid, "vida": max(8, round(u["maxHP"] * esc)), "velocidad": min(5.5, max(1.0, u["moveSpeed"])),
                       "empuje": max(0.0, u["knockbackRatio"]) or 0.3, "vuela": bool(u["isFly"]), "ia": IA.get(uid, IA.get(base, ia_de(u))), "tipo": 3,
                       "restos": u["corpseCount"], "tipo_restos": u["corpseType"], "sonidos_muerte": u.get("deadSEs") or ["SE_Dead_Rock"],
                       "efecto_muerte": u["deadEF"], "tam": tam, "icono": True, "nombre": n, "auditoria": "2.1.18"}
        d = TX.get(13000000 + uid, "")
        if d:
            enemigos[k]["desc"] = d
        roster.append(k)
    elif u["unitType"] == 4 and tiene(MODEL, uid):
        k = "u%d" % uid
        arte(k, os.path.join(MODEL, "%d.png" % uid))
        enemigos[k] = {"id": uid, "vida": round((mapa.get("vida_ref") or 90) * 14), "velocidad": min(4.0, max(2.0, u["moveSpeed"] * 0.6)),
                       "empuje": 0.0, "vuela": bool(u["isFly"]), "ia": "elite_carga", "tipo": 4, "restos": 12, "tipo_restos": u["corpseType"],
                       "sonidos_muerte": u.get("deadSEs") or ["SE_Dead_Rock"], "efecto_muerte": u["deadEF"], "tam": 2.4, "icono": True,
                       "nombre": nombre(uid), "auditoria": "2.1.18"}
        elites.append(k)
    elif u["unitType"] == 4:
        sin_arte.append(nombre(uid) or str(uid))

# jefes con arte en el cliente
JEFES_NUEVOS = {
    "j_hexapoda": {"id": 505301, "vida": 10000, "velocidad": 2.0, "tam": 3.8, "patrones": ["lluvia", "embestida", "abanico", "espiral"]},
    "j_artilleria": {"id": 505501, "vida": 11000, "velocidad": 2.6, "tam": 3.8, "patrones": ["lluvia", "anillo", "abanico", "teleporte"]},
    "j_nucleo": {"id": 505701, "vida": 12500, "velocidad": 2.2, "tam": 3.8, "patrones": ["espiral", "anillo", "invocar", "lluvia"]},
}
JEFES_NUEVOS = {k: d for k, d in JEFES_NUEVOS.items() if tiene(MODEL, d["id"])}
for d in [{"id": 505301}, {"id": 505501}, {"id": 505701}]:
    if not tiene(MODEL, d["id"]):
        sin_arte.append(nombre(d["id"]))
for jk, d in JEFES_NUEVOS.items():
    arte(jk, os.path.join(MODEL, "%d.png" % d["id"]))
    enemigos[jk] = {"id": d["id"], "vida": d["vida"], "velocidad": d["velocidad"], "empuje": 0.0, "vuela": bool(U[d["id"]]["isFly"]),
                    "ia": "jefe_fases", "tipo": 5, "restos": 24, "tipo_restos": 1, "sonidos_muerte": ["SE_Boss13Explosion_Big_01"],
                    "efecto_muerte": "EF_Dead_Blood", "tam": d["tam"], "patrones": d["patrones"], "nombre": nombre(d["id"]), "auditoria": "2.1.18"}
for idj in (505801, 505802, 505901):
    sin_arte.append(nombre(idj))

# crías mecánicas de los jefes que invocan (Matriz defensiva, Comandante y Núcleo)
crias = [k for k in ("u130101", "u130201", "u132101", "u130401", "u131201") if k in enemigos]
for jk in ("j_matriz", "j_comandante"):
    if jk in enemigos:
        enemigos[jk]["crias"] = crias

# la Legión mecánica: sus propios enemigos, élites y los 8 jefes del capítulo
nuevos_mec = list(roster)
roster = roster + [k for k in mapa["roster"] if k not in roster]
roster.sort(key=lambda k: enemigos[k]["vida"])
mapa["roster"] = roster
if elites:
    mapa["elites"] = elites
n = len(roster)
oleadas = []
tiempos = [(0, 2.8, 2), (2, 2.4, 3), (5, 2.2, 3), (9, 1.9, 4), (14, 1.5, 4), (20, 1.25, 5), (25, 1.05, 5)]
for i, (desde, cada, grupo) in enumerate(tiempos):
    a = int(i / 7 * (n - 5)); b = min(n, a + 6 + i // 2)
    oleadas.append({"desde": desde, "cada_seg": cada, "grupo": grupo, "tipos": {roster[j]: 3 + (j - a) % 3 for j in range(a, b)}})
mapa["oleadas"] = oleadas
esc_elite = elites[0] if elites else "u300601"
orden = [(4, "j_horno", 0.3), (8, "j_hexapoda", 0.35), (12, "j_tanque", 0.5), (16, "j_artilleria", 0.6), (20, "j_pionero", 1.0),
         (24, "j_nucleo", 0.9), (27, "j_matriz", 1.3), (30, "j_comandante", 2.4)]
orden = [x for x in orden if x[1] in enemigos]
mapa["jefes"] = [{"minuto": m, "tipo": t, "vida_mult": v, "escolta": [esc_elite] * min(3, i // 2), "final": t == "j_comandante"}
                 for i, (m, t, v) in enumerate(orden)]
mapa["jefes"][0]["ajuste_10"] = True

# Sin Fin: las unidades del original ya no usan sustitutos si ahora existen
cambios = 0
for e in sf["unidades"]:
    k = "u%d" % e["id"]
    if k in enemigos and e.get("enemigo") != k:
        e["enemigo"] = k
        cambios += 1
for lista in sf["jefes"]:
    for jk in JEFES_NUEVOS:
        if jk not in lista and "j_tanque" in lista:
            lista.append(jk)

json.dump(enemigos, open(ENEM, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
json.dump(pisos, open(PISOS, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
json.dump(sf, open(SF, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("monstruos mecánicos (%d): %s" % (len(nuevos_mec), ", ".join(enemigos[k]["nombre"] for k in nuevos_mec)))
print("élites (%d): %s" % (len(elites), ", ".join(enemigos[k]["nombre"] for k in elites)))
print("jefes nuevos: %s" % ", ".join(enemigos[k]["nombre"] for k in JEFES_NUEVOS))
print("Sin Fin: %d unidades ya con su enemigo original" % cambios)
print("sin arte en el cliente (%d): %s" % (len(sin_arte), ", ".join(x for x in sin_arte if x)))
