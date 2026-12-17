#!/usr/bin/env python3
"""2.1.19: auditoría IV. Los 19 monstruos de la colaboración del original con Enter the Gungeon («挺进地牢», las 50 salas
del escenario 207 del cliente) en un piso extra propio, la Armería (mapa 12).
El arte sale del propio prefab de cada unidad (cuerpo, mano y arma compuestos en su pose por defecto,
tools/extraer/compone_prefab.py), de sus AnimationClip cuando los tiene (murciélagos, Doncella de plomo) o de su Spine
(Artillero de cadena y Maníaco de las armas, tools/spine/render.mjs). Los de pixel art se agrandan sin suavizar.
El original no tiene jefes en esas salas: los jefes y élites de la Armería son versiones grandes de sus monstruos.
Uso: python3 -I tools/datos_219.py <extract> <compuestos> <clips> <spine107> <repo>"""
import json, os, shutil, sys
from PIL import Image

EX, COMP, CLIPS, SP107, REPO = sys.argv[1:6]
L = lambda n: json.load(open(os.path.join(EX, "configs", n + ".txt"), encoding="utf-8-sig"))
U = {u["id"]: u for u in L("UnitConfig")}
TX = {x["id"]: (x.get("spanish_spain") or "") for x in L("TextConfig_Unit")}
ENEM = os.path.join(REPO, "data/enemigos.json")
PISOS = os.path.join(REPO, "data/pisos.json")
enemigos = json.load(open(ENEM, encoding="utf-8"))
pisos = json.load(open(PISOS, encoding="utf-8"))
ESC = 0.12   # vida del port / vida del original (como los pisos 5-6 del port)

# IA y arma de cada uno, según su descripción del original
ARMAS = {
    110101: ("pistolero", {"patron": "abanico", "n": 5, "abanico": 50, "cada": 2.6, "vel": 5.5, "dist": 4.0}),
    110102: ("pistolero", {"patron": "abanico", "n": 4, "abanico": 70, "cada": 2.4, "vel": 5.5, "dist": 4.5}),
    110103: ("pistolero", {"patron": "abanico", "n": 5, "abanico": 45, "cada": 2.4, "vel": 6.0, "dist": 4.5, "prever": True}),
    110201: ("pistolero", {"patron": "simple", "cada": 2.2, "vel": 6.0, "dist": 5.0}),
    110202: ("pistolero", {"patron": "rafaga", "n": 4, "cada": 2.8, "vel": 6.5, "dist": 5.0}),
    110203: ("pistolero", {"patron": "simple", "n": 1, "cada": 1.9, "vel": 7.0, "dist": 5.5, "prever": True}),
    110301: ("pistolero", {"patron": "simple", "cada": 3.4, "vel": 12.0, "dist": 8.0, "apuntar": 0.8}),
    110401: ("kamikaze", {"radio": 1.8, "dano": 2.5, "acelera": 1.5}),
    110501: ("pistolero", {"patron": "rafaga", "n": 6, "rafaga_cada": 0.09, "cada": 3.0, "vel": 5.5, "dist": 6.0, "teleporte": True}),
    110601: ("pistolero", {"patron": "simple", "cada": 2.4, "vel": 5.5, "dist": 4.0}),
    110602: ("pistolero", {"patron": "rafaga", "n": 2, "cada": 2.4, "vel": 6.0, "dist": 4.5}),
    110603: ("pistolero", {"patron": "abanico", "n": 7, "abanico": 90, "cada": 3.0, "vel": 5.0, "dist": 5.0}),
    110701: ("pistolero", {"patron": "rafaga", "n": 7, "rafaga_cada": 0.1, "cada": 3.2, "vel": 6.0, "dist": 5.0}),
    110702: ("pistolero", {"patron": "cadena", "n": 3, "cada": 2.4, "vel": 5.0, "dist": 1.6}),
    110801: ("pistolero", {"patron": "anillo", "n": 12, "cada": 3.0, "vel": 4.5, "dist": 3.5}),
    110901: ("pistolero", {"patron": "huevo", "n": 8, "cada": 3.4, "dist": 6.0}),
    111001: ("embestir", None),
    111101: ("pistolero", {"patron": "simple", "n": 3, "cada": 2.6, "vel": 6.0, "dist": 5.0, "invisible": True}),
    111201: ("kamikaze", {"radio": 2.2, "dano": 3.0, "acelera": 1.0, "chillido": True}),
}
VUELA = {110601, 110602, 110603, 111101, 111201}
# animación: clip del original (cuerpo) o Spine
CLIP = {110601: "Monster106_idle", 110602: "Monster106_2_idle", 110603: "Monster106_3_idle", 110801: "Monster108_move"}
SPINE = {110701, 110702}

def cuadros(uid):
    if uid in SPINE:
        hoja = Image.open(os.path.join(SP107, "MoveFront.png")).convert("RGBA")
        m = json.load(open(os.path.join(SP107, "meta.json")))["anims"]["MoveFront"]
        res = []
        for i in range(m["frames"]):
            c, f = i % m["cols"], i // m["cols"]
            res.append(hoja.crop((c * m["w"], f * m["h"], (c + 1) * m["w"], (f + 1) * m["h"])))
        if uid == 110701:   # el Maníaco usa el mismo Spine que el Artillero: armadura rojiza para distinguirlo
            res = [Image.merge("RGBA", (r.point(lambda v: min(255, int(v * 1.05))), g.point(lambda v: int(v * 0.72)),
                                        b.point(lambda v: int(v * 0.68)), a)) for r, g, b, a in (x.split() for x in res)]
        return res
    if uid in CLIP:
        d = os.path.join(CLIPS, CLIP[uid])
        fs = sorted((f for f in os.listdir(d) if f.endswith(".png")), key=lambda f: int(f[:-4]))
        return [Image.open(os.path.join(d, f)).convert("RGBA") for f in fs]
    return [Image.open(os.path.join(COMP, "%d.png" % uid)).convert("RGBA")]

def guardar(k, ims):
    dst = os.path.join(REPO, "assets/enemigos", k)
    if os.path.isdir(dst):
        shutil.rmtree(dst)
    os.makedirs(dst)
    # el pixel art (Kiki, cubo de hielo, bala fantasmal, banshee) se agranda sin suavizar
    lado = max(ims[0].size)
    f = 1 if lado >= 64 else max(2, round(128 / lado))
    for i, im in enumerate(ims):
        if f > 1:
            im = im.resize((im.width * f, im.height * f), Image.NEAREST)
        im.save(os.path.join(dst, "%d.png" % i))
    return max(ims[0].size) * f

def base(uid, vida, tipo):
    u = U[uid]
    return {"id": uid, "vida": vida, "velocidad": min(5.0, max(1.2, u["moveSpeed"])) if uid != 111001 else 4.2,
            "empuje": max(0.0, u["knockbackRatio"]) or 0.5, "vuela": uid in VUELA, "tipo": tipo,
            "restos": u["corpseCount"] if tipo == 3 else 14, "tipo_restos": u["corpseType"],
            "sonidos_muerte": u.get("deadSEs") or ["SE_Dead_Flesh"], "efecto_muerte": u["deadEF"] or "EF_Dead_Blood",
            "icono": True, "nombre": TX.get(12000000 + uid, ""), "desc": TX.get(13000000 + uid, ""), "auditoria": "2.1.19", "gungeon": True}

TAM = {110401: 1.1, 110601: 1.0, 110602: 1.0, 110603: 1.6, 110702: 1.6, 110701: 1.5, 110801: 1.5, 110901: 1.1, 111001: 1.2, 111101: 1.1, 111201: 1.3}
roster = []
for uid, (ia, arma) in ARMAS.items():
    k = "u%d" % uid
    ims = cuadros(uid)
    guardar(k, ims)
    e = base(uid, max(8, round(U[uid]["maxHP"] * ESC)), 3)
    e["ia"] = ia
    e["tam"] = TAM.get(uid, 1.3)
    if arma:
        e["arma"] = arma
    enemigos[k] = e
    roster.append(k)

# élites: versiones grandes con el arma reforzada (como las élites del resto de pisos)
ELITES = {
    "u110801_elite": (110801, "Doncella de plomo de hierro", {"patron": "anillo", "n": 18, "cada": 2.4, "vel": 4.5, "dist": 3.5}),
    "u110603_elite": (110603, "Monstruo murciélago rey furioso", {"patron": "abanico", "n": 11, "abanico": 120, "cada": 2.4, "vel": 5.0, "dist": 5.0}),
    "u110501_elite": (110501, "Mago pistolero", {"patron": "rafaga", "n": 10, "rafaga_cada": 0.07, "cada": 2.6, "vel": 6.0, "dist": 6.0, "teleporte": True}),
}
for k, (uid, nombre, arma) in ELITES.items():
    guardar(k, cuadros(uid))
    e = base(uid, 1000, 4)
    e.update({"ia": "pistolero", "tam": 2.3, "arma": arma, "nombre": nombre, "empuje": 0.0})
    enemigos[k] = e

# jefes (el original no tiene jefes en la Armería: versiones gigantes de sus monstruos, con los patrones de jefe del port)
JEFES = {
    "j_doncella": (110801, "Doncella de plomo colosal", 9000, 3.4, ["anillo", "espiral", "lluvia"], ["u110201", "u110202"], False),
    "j_rey_murcielago": (110603, "Rey de los murciélagos bala", 10000, 3.4, ["abanico", "invocar", "anillo", "embestida"], ["u110601", "u110602"], True),
    "j_artillero": (110702, "Gran artillero de cadena", 11000, 3.6, ["embestida", "anillo", "lluvia", "abanico"], ["u110101", "u110102"], False),
    "j_mago_pistolero": (110501, "Archimago pistolero", 16000, 3.4, ["teleporte", "espiral", "abanico", "invocar", "lluvia"], ["u110201", "u110301", "u110501"], False),
}
for k, (uid, nombre, vida, tam, patrones, crias, vuela) in JEFES.items():
    guardar(k, cuadros(uid))
    e = base(uid, vida, 5)
    e.update({"ia": "jefe_fases", "tam": tam, "patrones": patrones, "crias": crias, "nombre": nombre, "vuela": vuela, "empuje": 0.0,
              "restos": 24, "sonidos_muerte": ["SE_Dead_Flesh5"]})
    enemigos[k] = e

def oleadas(r):
    # se van sumando monstruos por grupos, como en el resto de pisos
    tramos = [(0, 2.6, 2, r[0:5]), (2, 2.3, 3, r[2:8]), (5, 2.1, 3, r[4:11]), (9, 1.8, 4, r[6:13]),
              (14, 1.5, 4, r[8:16]), (20, 1.25, 5, r[10:19]), (25, 1.05, 5, r[12:19])]
    return [{"desde": d, "cada_seg": c, "grupo": g, "tipos": {k: 3 + (i % 3) for i, k in enumerate(ks)}} for d, c, g, ks in tramos]

orden = ["u110201", "u110101", "u110601", "u110401", "u110202", "u110102", "u110901", "u110602", "u110301", "u111001", "u110203",
         "u110103", "u110801", "u110701", "u111101", "u110501", "u110603", "u110702", "u111201"]
mapa = {"id": 12, "nombre": "La Armería", "pisos_originales": [], "tema": "ruinas", "musica": "BGM_Chapter3", "ambiente": "Ambient_T5",
        "vida_mult": 1.35, "roster": orden, "elites": list(ELITES), "oleadas": oleadas(orden),
        "jefes": [{"minuto": 6, "tipo": "j_doncella", "vida_mult": 0.4, "escolta": [], "final": False, "ajuste_10": True},
                  {"minuto": 14, "tipo": "j_rey_murcielago", "vida_mult": 0.6, "escolta": [], "final": False},
                  {"minuto": 22, "tipo": "j_artillero", "vida_mult": 1.0, "escolta": ["u110801_elite"], "final": False},
                  {"minuto": 30, "tipo": "j_mago_pistolero", "vida_mult": 2.2, "escolta": ["u110501_elite", "u110603_elite"], "final": True}],
        "extra": True, "colaboracion": "Enter the Gungeon", "icono": "u110201"}
pisos = [p for p in pisos if p["id"] != 12] + [mapa]
json.dump(enemigos, open(ENEM, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
json.dump(pisos, open(PISOS, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("monstruos", len(roster), "élites", len(ELITES), "jefes", len(JEFES))
