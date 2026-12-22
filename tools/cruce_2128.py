# 2.1.28: crossover con Wizards and Guns Survivor. El Gunmancer jugable en MagicCraft: sus sprites (del repo de Guns),
# sus armas como varitas (revólver, trabuco y carabina, con tambor = ranuras y recarga = enfriamiento), su reliquia
# «Gunmancer» (la esquiva del original con cargas + críticos) y su Árbol de investigación (data/arbol_gunmancer.json).
# Uso: python3 tools/cruce_2128.py [ruta del repo de Guns]
import json, os, sys
from PIL import Image
G = sys.argv[1] if len(sys.argv) > 1 else "/home/claude/wizardsandguns-survivor"
def rd(f): return json.load(open("data/" + f))
def wr(f, d): json.dump(d, open("data/" + f, "w"), ensure_ascii=False, indent=1)
PID = 13
# ---- sprites: las hojas del Gunmancer tal cual (mismo formato de hoja + meta); la escala y el lado los dice el meta
src = G + "/assets/sprites/gunmancer"
out = "assets/personajes/%d" % PID
os.makedirs(out, exist_ok=True)
gm = json.load(open(src + "/meta.json"))
NOM = {"idle": "GroundIdleDown", "idle_atras": "GroundIdleUp", "mover": "GroundWalkDown", "mover_atras": "GroundWalkUp", "morir": "Dead"}
meta = {"fps": 12, "anims": {}, "escala": 1.75, "mira_izquierda": True, "sin_capas": True,
        "_nota": "Crossover: el Gunmancer de Wizards and Guns Survivor (sus hojas del Spine original)"}
for k, n in NOM.items():
    a = gm["anims"][k]
    Image.open("%s/%s.png" % (src, k)).save("%s/%s.png" % (out, n))
    meta["anims"][n] = {"frames": a["frames"], "cols": a["cols"], "w": a["w"], "h": a["h"], "pivot": a["pivot"], "loop": k != "morir"}
json.dump(meta, open(out + "/meta.json", "w"), ensure_ascii=False, indent=1)
# ---- iconos de las armas (del repo de Guns) como iconos de varita
ICV = "assets/iconos/varitas"
ARMAS = {9141: "pistol-1-crafted", 9142: "shotgun-1-crafted", 9143: "rifle-1-crafted"}
for ic, arma in ARMAS.items():
    p = "%s/assets/iconos/armas/%s.png" % (G, arma)
    if not os.path.exists(p):
        p = "%s/assets/iconos/armas/pistol-1-crafted.png" % G
    Image.open(p).convert("RGBA").save("%s/%d.png" % (ICV, ic))
Image.open(G + "/assets/iconos/armas/pistol-5-offensive.png").convert("RGBA").save("assets/iconos/reliquias/940.png")
# ---- varitas: el tambor es la fila de ranuras, la recarga el enfriamiento (como en Wizard with a Gun)
V = rd("varitas.json")
V = [x for x in V if int(x["id"]) not in (141, 142, 143)]
base = {"dropStage": 999, "angle": 0, "mpRecovery": 14, "criticalChance": 8, "priceCoin": 0, "int1": 0, "int2": 0, "int3": 0,
        "float1": 0, "float2": 0, "float3": 0, "PostSlotTriggerChargeRatio": 0, "secundarias": [], "secundarias_bloqueadas": [],
        "gatillo": 0, "habilidad": 0, "desc": "", "conjunto": PID}
V.append(dict(base, id=141, icon=9141, nombre="Revólver del Gunmancer", shootInterval=0.12, coolDown=1.1, maxMP=70, shootCount=1,
              damageCorrection=105, costCorrection=80, ranuras=[10011, 10011, 10011, 10011, 10011, 10011], bloqueadas=[False] * 6))
V.append(dict(base, id=142, icon=9142, nombre="Trabuco del Gunmancer", shootInterval=0.3, coolDown=1.3, maxMP=80, shootCount=1, angle=18,
              damageCorrection=100, costCorrection=90, ranuras=[30021, 10011, 30031, 10311, 10011], bloqueadas=[False] * 5))
V.append(dict(base, id=143, icon=9143, nombre="Carabina del Gunmancer", shootInterval=0.2, coolDown=1.2, maxMP=90, shootCount=1,
              criticalChance=15, damageCorrection=115, costCorrection=85, ranuras=[30061, 10011, 10011, 31051, 10011, 10011], bloqueadas=[False] * 6))
wr("varitas.json", V)
# ---- reliquia de personaje
R = rd("reliquias.json")
R = [x for x in R if int(x["id"]) != 940]
R.append({"id": 940, "efecto": "pj_gunmancer", "max": 3, "rareza": 9, "personaje": True, "int1": [1, 1], "int2": [5, 5], "int3": [0, 0],
          "float1": [2.2, -0.4], "float2": [0, 0], "icono": "940", "nombre": "Gunmancer",
          "desc": "Esquiva del Gunmancer: int1 cargas; cada una evita un golpe entero y te aparta, y se recarga en float1 s. Críticos +int2 %.",
          "precio": 30})
wr("reliquias.json", R)
# ---- personaje
P = rd("personajes.json")
P = [x for x in P if int(x["id"]) != PID]
P.append({"id": PID, "nombre": "Gunmancer", "crossover": "Crossover de \"Wizards and Guns Survivor\"", "varitas": [141, 142, 143],
          "reliquia": 940, "costes": [150, 300],
          "desbloqueo": {"tipo": "mundo_estrellas", "n": 4, "texto": "Termina el Mundo completo (los 10 pisos seguidos) en ★★★★ o más"}})
wr("personajes.json", P)
# ---- Árbol de investigación del Gunmancer (como el de la Torre de Wizard with a Gun): se compra con diamantes
A = {"_nota": "2.1.28: Árbol de investigación del Gunmancer (crossover con Wizards and Guns). Vale solo para él, en todas las partidas.",
     "nodos": [
         {"id": "recamara", "fila": 1, "nombre": "Recámara extra", "desc": "Tu arma inicial lleva una ranura más con una Bala mágica.", "coste": 120, "requiere": []},
         {"id": "recarga", "fila": 1, "nombre": "Recarga rápida", "desc": "Tus armas iniciales recargan un 15 % más rápido.", "coste": 120, "requiere": []},
         {"id": "fuego", "fila": 2, "nombre": "Balas de fuego", "desc": "Tu arma inicial lleva un Cristal de llama.", "coste": 200, "requiere": ["recamara"]},
         {"id": "hielo", "fila": 2, "nombre": "Balas de escarcha", "desc": "Tu arma inicial lleva un Cristal glacial.", "coste": 200, "requiere": ["recamara"]},
         {"id": "rayo", "fila": 2, "nombre": "Balas de chispa", "desc": "Tu arma inicial lleva una Cadena de rayos.", "coste": 200, "requiere": ["recamara"]},
         {"id": "veneno", "fila": 2, "nombre": "Balas venenosas", "desc": "Tu arma inicial lleva un Cristal de veneno.", "coste": 200, "requiere": ["recamara"]},
         {"id": "esquiva", "fila": 2, "nombre": "Esquiva entrenada", "desc": "Una carga de esquiva más.", "coste": 220, "requiere": ["recarga"]},
         {"id": "rastreo", "fila": 3, "nombre": "Balas buscadoras", "desc": "Tu arma inicial lleva Rastreo.", "coste": 300, "requiere": ["fuego", "hielo", "rayo", "veneno"], "uno_de": True},
         {"id": "segunda", "fila": 3, "nombre": "Segunda arma", "desc": "Empiezas también con el Trabuco del Gunmancer.", "coste": 350, "requiere": ["esquiva"]},
         {"id": "tercera", "fila": 4, "nombre": "Arsenal completo", "desc": "Empiezas también con la Carabina del Gunmancer.", "coste": 500, "requiere": ["segunda", "rastreo"]},
     ],
     "hechizos": {"recamara": 10011, "fuego": 31111, "hielo": 30141, "rayo": 30071, "veneno": 30051, "rastreo": 30101}}
wr("arbol_gunmancer.json", A)
print("ok")
