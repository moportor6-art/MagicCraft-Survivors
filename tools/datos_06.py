"""0.6: reliquias nuevas (con su efecto en el survivor), pociones y arte del mercader.
Ejecutar DESPUÉS de tools/datos_01.py (que reescribe reliquias.json).
Uso: python3 -I tools/datos_06.py <extract> <repo>"""
import json, os, sys, re, shutil

EX, REPO = sys.argv[1], sys.argv[2]
L = lambda n: json.load(open(os.path.join(EX, "configs", n + ".txt"), encoding="utf-8-sig"))
def limpio(t): return re.sub(r"<[^>]+>", "", str(t) if t else "").replace("\\n", "\n").replace("\\", "\n").strip()
TR = {x["id"]: x for x in L("TextConfig_Relic")}
TP = {x["id"]: x for x in L("TextConfig_Potion")}
es = lambda T, i: limpio((T.get(i) or {}).get("spanish_spain") or (T.get(i) or {}).get("english"))

# reliquia -> (efecto en el survivor, texto adaptado si el original habla de puertas/salas)
NUEVAS = {
    2: ("velocidad", None),
    4: ("quieto", None),
    8: ("escudo_muerte", "Al morir un enemigo, hay una probabilidad del int1% de ganar 1 punto de escudo (máx. 10)."),
    9: ("corona", None),
    10: ("cola", None),
    12: ("duendes", "Invocas int1 duendecillo(s) que orbitan a tu alrededor e interceptan las balas enemigas."),
    15: ("atuendo", None),
    16: ("hombreras_oseas", None),
    17: ("minuto_escudo", "Ganas int1 puntos de escudo cada minuto."),
    18: ("minuto_oro", "Cada minuto ganas monedas equivalentes al int1% de las que tienes, hasta int2."),
    19: ("minuto_cura", "Si tus PS no están al máximo, cada minuto restauras int1 PS."),
    20: ("segadora", None),
    21: ("tobillera", None),
    24: ("opciones_rel", "Opciones al elegir mejoras +int1."),
    25: ("barba", "Límite de invocaciones propias ×int1."),
    26: ("cinturon_cura", None),
    27: ("elixir", None),
    30: ("minuto_escudo", "Ganas int1 de escudo cada minuto."),
    31: ("grilletes", None),
    33: ("corazon_demoniaco", None),
    35: ("gota", None),
    36: ("corona_osea", None),
    38: ("renovar", "Cada vez que eliges una mejora, puedes renovar las opciones int1 veces."),
    40: ("tesoro", None),
    43: ("pico", None),
    49: ("semilla", None),
    50: ("cazador", "Aumenta la distancia de visión (la cámara se aleja)."),
    54: ("yelmo", "El daño que recibe el jugador de un solo golpe se limita a float1 punto(s)."),
    58: ("fisico", None),
    60: ("ira", None),
    63: ("snap", "Cada 60 segundos, los Guantes Finitos chasquean y matan a la mitad de los enemigos no jefes."),
    65: ("infusion", None),
    66: ("marca", "Un objeto aleatorio de la tienda del mercader es gratis."),
    68: ("cofre_inf", None),
    71: ("oido", None),
    72: ("multicolor", "Los hechizos aplican al azar quemadura, congelación o ralentización (int1% de probabilidad)."),
    74: ("alas", "Al recibir daño, +int1% de velocidad de movimiento durante 10 segundos."),
    78: ("espejo", None),
    79: ("bolsa_valor", "Huecos de pociones int1\nMonedas +int3"),
    81: ("tonico", "La curación de los altares +int1%."),
    82: ("campana", "Las monedas de eventos y desafíos +int1%."),
    84: ("cinturon_pociones", None),
    901: ("opciones_hech", "Opciones al elegir mejoras +int1 (solo hechizos)."),
    902: ("renovar", "Cada vez que eliges una mejora, puedes renovar las opciones int1 veces."),
}
v2 = lambda r, k: [r[k]["value"], r[k]["valueUpgrade"]] if isinstance(r.get(k), dict) else [0, 0]
rel = json.load(open(os.path.join(REPO, "data/reliquias.json")))
ya = {r["id"] for r in rel}
precio = {r["id"]: r["priceCoin"] for r in L("RelicConfig")}
for r in rel:
    r["precio"] = precio.get(r["id"], 15)
for r in L("RelicConfig"):
    if r["id"] not in NUEVAS or r["id"] in ya:
        continue
    ef, txt = NUEVAS[r["id"]]
    rel.append({"id": r["id"], "efecto": ef, "max": min(r["maxCount"], 10), "rareza": r["dropType"],
                "int1": v2(r, "int1"), "int2": v2(r, "int2"), "int3": v2(r, "int3"), "float1": v2(r, "float1"), "float2": v2(r, "float2"),
                "icono": str(r["id"]), "nombre": es(TR, 4000000 + r["id"]), "desc": txt or es(TR, 4100000 + r["id"]), "precio": r["priceCoin"]})
json.dump(rel, open(os.path.join(REPO, "data/reliquias.json"), "w"), ensure_ascii=False, indent=1)

# pociones que tienen sentido en un survivor
POCIONES = {1: "hidra", 2: "protectora", 4: "reforja", 6: "despertar", 9: "midas", 10: "descuento", 12: "invisibilidad",
            13: "invencibilidad", 14: "petrificadora", 15: "agilidad", 17: "cristal", 18: "roja", 19: "azul", 21: "riqueza",
            23: "reliquia", 25: "sacrificio", 28: "duplicadora", 29: "poder", 30: "cofre", 34: "emergencia", 35: "conversion",
            36: "critica", 38: "definitiva", 39: "proliferativa"}
TEXTO_POC = {9: "Transforma en monedas a todos los enemigos no jefes cercanos.", 10: "La próxima visita al mercader tiene un 30 % de descuento.",
             12: "Durante float1 segundos los enemigos pierden tu rastro.", 28: "Duplica las monedas, gemas y corazones que haya en el suelo cerca de ti.",
             4: "Reforja todos los hechizos de la bolsa en otros del mismo nivel."}
P = []
ico = os.path.join(EX, "res/textures/potionicons")
os.makedirs(os.path.join(REPO, "assets/iconos/pociones"), exist_ok=True)
for p in L("PotionConfig"):
    if p["id"] not in POCIONES:
        continue
    P.append({"id": p["id"], "efecto": POCIONES[p["id"]], "precio": p["priceCoin"], "int1": p["int1"], "int2": p["int2"],
              "float1": p["float1"], "float2": p["float2"], "nombre": es(TP, 3000000 + p["id"]),
              "desc": TEXTO_POC.get(p["id"]) or es(TP, 3100000 + p["id"])})
    shutil.copy(os.path.join(ico, "%d.png" % p["id"]), os.path.join(REPO, "assets/iconos/pociones/%d.png" % p["id"]))
json.dump(P, open(os.path.join(REPO, "data/pociones.json"), "w"), ensure_ascii=False, indent=1)
os.makedirs(os.path.join(REPO, "assets/npc"), exist_ok=True)
shutil.copy(os.path.join(EX, "res/textures/portraits/301.png"), os.path.join(REPO, "assets/npc/mercader.png"))
print("reliquias", len(rel), "pociones", len(P))
