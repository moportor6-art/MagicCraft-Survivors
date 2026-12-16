"""0.11: personajes (conjuntos de SetConfig), sus varitas iniciales, sus reliquias de personaje, aspectos y logros.
Ejecutar DESPUÉS de datos_01, datos_pisos y datos_06.
Uso: python3 -I tools/datos_11.py <extract> <repo>"""
import json, os, sys, re, shutil

EX, REPO = sys.argv[1], sys.argv[2]
L = lambda n: json.load(open(os.path.join(EX, "configs", n + ".txt"), encoding="utf-8-sig"))
def limpio(t): return re.sub(r"<[^>]+>", "", str(t) if t else "").replace("\\n", "\n").replace("\\", "\n").strip()
T = {}
for n in ["TextConfig_Set", "TextConfig_Wand", "TextConfig_Relic"]:
    for x in L(n):
        T[x["id"]] = x
es = lambda i: limpio((T.get(i) or {}).get("spanish_spain") or (T.get(i) or {}).get("english"))
W = {w["id"]: w for w in L("WandConfig")}

# --- varitas de los conjuntos (no caen en cofres: dropStage 1xx)
V = json.load(open(os.path.join(REPO, "data/varitas.json")))
ya = {v["id"] for v in V}
ICO = os.path.join(EX, "res/textures/wandicons")
for s in L("SetConfig"):
    for wid in s["WandIDs"]:
        if wid in ya:
            continue
        w = W[wid]
        v = {k: w[k] for k in ["id", "icon", "dropStage", "shootInterval", "coolDown", "angle", "maxMP", "mpRecovery", "shootCount", "criticalChance",
                               "damageCorrection", "costCorrection", "priceCoin", "int1", "int2", "int3", "float1", "float2", "float3", "PostSlotTriggerChargeRatio"]}
        v["ranuras"] = [(x or {}).get("id", 0) for x in w["normalSlots"]]
        v["secundarias"] = [(x or {}).get("id", 0) for x in w["postSlots"]]
        v["bloqueadas"] = list(w["normalSlotIsLock"] or [])
        v["secundarias_bloqueadas"] = list(w["postSlotIsLock"] or [])
        v["gatillo"] = int(str(w["postSlotTriggerType"]) or 0)
        v["habilidad"] = int(str(w["specialAbility"]) or 0)
        v["nombre"] = es(5000000 + wid) or "Varita %d" % wid
        v["desc"] = es(5100000 + wid)
        v["conjunto"] = s["id"]
        V.append(v)
        ya.add(wid)
        ic = os.path.join(ICO, "%s.png" % w["icon"])
        if os.path.exists(ic):
            shutil.copy(ic, os.path.join(REPO, "assets/iconos/varitas/%s.png" % w["icon"]))
json.dump(V, open(os.path.join(REPO, "data/varitas.json"), "w"), ensure_ascii=False, indent=1)

# --- reliquias de personaje (solo las da su conjunto)
REL_PJ = {931: "pj_espejo", 932: "pj_espadachin", 933: "pj_bian", 934: "pj_segadora", 935: "pj_forma", 936: "pj_druida",
          937: "pj_boticario", 938: "pj_buzo", 939: "pj_runico", 41: "tunica"}
TXT_PJ = {
    931: "Límite de varitas +int1.",
    932: "Cada float1 segundos tu primera varita recupera todo su PM.",
    933: "Cada 5 segundos las espadas voladoras de Bi'an vuelven a ti y hieren a los enemigos cercanos.",
    934: "El daño de quemadura y veneno de tus hechizos ×float1.",
    935: "Cada float2 segundos golpeas el suelo: daño igual al int1% de los PS máximos de cada enemigo (int2% a jefes) en float1 m.",
    936: "Los enemigos a menos de float1 m se mueven al int1% de su velocidad. Recuperas 1 PS por segundo.",
    937: "Límite de pociones +int1. Ganas 1 poción cada int2 élites o jefes derrotados. Beber una poción cura int3 PS.",
    938: "Al abrir un cofre, también recibes una poción al azar.",
    939: "Empiezas la aventura con 2 reliquias comunes al azar.",
    41: "Radio de efecto de los hechizos int1%.",
}
v2 = lambda r, k: [r[k]["value"], r[k]["valueUpgrade"]] if isinstance(r.get(k), dict) else [0, 0]
R = json.load(open(os.path.join(REPO, "data/reliquias.json")))
yr = {r["id"] for r in R}
RC = {r["id"]: r for r in L("RelicConfig")}
for rid, ef in REL_PJ.items():
    if rid in yr:
        continue
    r = RC[rid]
    R.append({"id": rid, "efecto": ef, "max": 3, "rareza": 9, "personaje": True, "int1": v2(r, "int1"), "int2": v2(r, "int2"), "int3": v2(r, "int3"),
              "float1": v2(r, "float1"), "float2": v2(r, "float2"), "icono": str(rid), "nombre": es(4000000 + rid), "desc": TXT_PJ[rid], "precio": r["priceCoin"]})
json.dump(R, open(os.path.join(REPO, "data/reliquias.json"), "w"), ensure_ascii=False, indent=1)

# --- personajes: desbloqueo adaptado al survivor (el original usa capítulos, armas concretas o el DLC)
DESBLOQUEO = {
    1: {"tipo": "libre"}, 2: {"tipo": "libre"},
    3: {"tipo": "ganar_mapa", "n": 3, "texto": "Gana el piso 3 (Cripta de huesos)"},
    4: {"tipo": "jugar_mapa", "n": 7, "texto": "Juega el piso 7 (Templo de las runas)"},
    5: {"tipo": "varitas", "n": 3, "texto": "Ten 3 varitas equipadas a la vez"},
    6: {"tipo": "bajas_total", "n": 3000, "texto": "Derrota a 3000 enemigos en total"},
    7: {"tipo": "jefes_total", "n": 10, "texto": "Derrota a 10 jefes en total"},
    8: {"tipo": "bajas_partida", "n": 1500, "texto": "Derrota a 1500 enemigos en una sola partida"},
    9: {"tipo": "personajes", "n": 6, "texto": "Desbloquea 6 personajes"},
    10: {"tipo": "pociones_total", "n": 200, "texto": "Bebe 200 pociones en total"},
    11: {"tipo": "ganar_estrellas", "n": 3, "texto": "Gana cualquier mapa con ★★★ o más"},
    12: {"tipo": "reliquias_total", "n": 350, "texto": "Consigue 350 reliquias en total"},
}
PJ = []
dst = os.path.join(REPO, "assets/personajes")
for s in L("SetConfig"):
    nombre, _, extra1 = es(10000000 + s["id"]).partition(" / ")
    extra = [extra1] if extra1 else []
    PJ.append({"id": s["id"], "nombre": nombre, "crossover": " ".join(extra), "varitas": s["WandIDs"], "reliquia": s["relicID"],
               "costes": s["upgradeCosts"], "desbloqueo": DESBLOQUEO[s["id"]]})
    src = os.path.join(EX, "aspectos", str(s["id"]))
    if os.path.isdir(src):
        os.makedirs(os.path.join(dst, str(s["id"])), exist_ok=True)
        for f in os.listdir(src):
            shutil.copy(os.path.join(src, f), os.path.join(dst, str(s["id"]), f))
json.dump(PJ, open(os.path.join(REPO, "data/personajes.json"), "w"), ensure_ascii=False, indent=1)

# --- logros
LOG = []
def lg(i, nombre, desc, tipo, n, premio):
    LOG.append({"id": i, "nombre": nombre, "desc": desc, "tipo": tipo, "n": n, "premio": premio})
lg("primera", "Primer vuelo", "Termina tu primera partida", "partidas", 1, 10)
lg("p10", "Aprendiz", "Juega 10 partidas", "partidas", 10, 30)
lg("p50", "Veterano", "Juega 50 partidas", "partidas", 50, 100)
for n, p in [(1000, 15), (10000, 60), (50000, 200)]:
    lg("b%d" % n, "Cazador %d" % n, "Derrota a %d enemigos en total" % n, "bajas_total", n, p)
for n, p in [(1, 10), (10, 40), (50, 150)]:
    lg("j%d" % n, "Matajefes %d" % n, "Derrota a %d jefes en total" % n, "jefes_total", n, p)
for m in range(1, 11):
    lg("m%d" % m, "Piso %d superado" % m, "Gana el piso %d" % m, "ganar_mapa", m, 20 + 8 * m)
for e in range(3, 6):
    lg("e%d" % e, "%s" % ("★" * e), "Gana cualquier mapa con %s" % ("★" * e), "ganar_estrellas", e, 30 * e)
lg("todos5", "Maestro del mundo aéreo", "Gana los 10 pisos con ★★★★★", "todos_5", 5, 600)
lg("rel50", "Coleccionista", "Consigue 50 reliquias en total", "reliquias_total", 50, 20)
lg("rel350", "Gran coleccionista", "Consigue 350 reliquias en total", "reliquias_total", 350, 120)
lg("poc50", "Sediento", "Bebe 50 pociones en total", "pociones_total", 50, 20)
lg("poc200", "Alquimista", "Bebe 200 pociones en total", "pociones_total", 200, 80)
lg("nv50", "Archimago", "Llega al nivel 50 en una partida", "nivel_partida", 50, 30)
lg("nv100", "Leyenda", "Llega al nivel 100 en una partida", "nivel_partida", 100, 80)
lg("bp1500", "Masacre", "Derrota a 1500 enemigos en una partida", "bajas_partida", 1500, 40)
lg("oro300", "Avaricia", "Ten 300 monedas a la vez", "oro_partida", 300, 30)
lg("var3", "Tres varitas", "Ten 3 varitas equipadas a la vez", "varitas", 3, 15)
lg("seg", "Frente a la muerte", "Sobrevive 30 s con el Segador en el mapa", "segador", 1, 60)
lg("pj6", "Reclutador", "Desbloquea 6 personajes", "personajes", 6, 50)
lg("pj12", "Todos a bordo", "Desbloquea los 12 personajes", "personajes", 12, 200)
lg("grim50", "Erudito", "Descubre el 50 % del Grimorio", "grimorio", 50, 60)
lg("grim100", "Bibliotecario", "Descubre todo el Grimorio", "grimorio", 100, 300)
json.dump(LOG, open(os.path.join(REPO, "data/logros.json"), "w"), ensure_ascii=False, indent=1)
print("varitas", len(V), "reliquias", len(R), "personajes", len(PJ), "logros", len(LOG))
for p in PJ:
    print(p["id"], p["nombre"], "|", p["crossover"], "|", p["varitas"], p["reliquia"])

# --- nombres y descripciones originales de los enemigos (Grimorio)
TU = {x["id"]: x for x in L("TextConfig_Unit")}
E = json.load(open(os.path.join(REPO, "data/enemigos.json")))
for k, e in E.items():
    i = int(e["id"])
    n = limpio((TU.get(12000000 + i) or {}).get("spanish_spain"))
    d = limpio((TU.get(13000000 + i) or {}).get("spanish_spain"))
    if k == "segador":
        n = "El Segador"
    if n:
        e["nombre"] = n
    if d:
        e["desc"] = d
json.dump(E, open(os.path.join(REPO, "data/enemigos.json"), "w"), ensure_ascii=False, indent=1)
