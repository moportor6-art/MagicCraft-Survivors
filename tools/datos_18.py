"""0.18: el contenido restante del original que encaja en un survivor.
Reliquias (maldiciones, arpón, segundo cerebro, gafas…), pociones, Estandartes, Prototipo de hechizo y arte de trampas y máquinas.
Uso: python3 -I tools/datos_18.py <extract> <repo>"""
import json, os, sys, re, shutil

EX, REPO = sys.argv[1], sys.argv[2]
L = lambda n: json.load(open(os.path.join(EX, "configs", n + ".txt"), encoding="utf-8-sig"))
def limpio(t): return re.sub(r"<[^>]+>", "", str(t) if t else "").replace("\\n", "\n").replace("\\", "\n").strip()
T = {}
for n in ["TextConfig_Relic", "TextConfig_Potion", "TextConfig_Wand", "TextConfig_Spell"]:
    for x in L(n):
        T[x["id"]] = x
es = lambda i: limpio((T.get(i) or {}).get("spanish_spain"))
v2 = lambda r, k: [r[k]["value"], r[k]["valueUpgrade"]] if isinstance(r.get(k), dict) else [0, 0]

# --- reliquias
REL = {37: ("maleficio", None), 45: ("merodeador", "Si no recibes daño en float1 segundos, te vuelves invisible: los enemigos pierden tu rastro hasta que te golpean."),
       61: ("observacion", "Muestra la barra de vida de élites y jefes sobre ellos."), 73: ("amuleto", "Cada minuto hay un int1% de probabilidad de eliminar una maldición al azar."),
       77: ("pagare", "Puedes comprar en el mercader aunque no tengas monedas suficientes, pero recibes una maldición al azar."),
       80: ("segundo_cerebro", "Cuando eliges una reliquia, puedes elegir int1 reliquia adicional de las mismas opciones."),
       903: ("gafas", "Cuando eliges un hechizo, puedes elegir int1 hechizo adicional de las mismas opciones."),
       961: ("arpon_dano", None), 962: ("arpon_veneno", "Golpear a un enemigo con un arpón le aplica veneno (quemadura) durante int1 segundos."),
       963: ("arpon_rayo", None), 964: ("arpon_hielo", None), 965: ("arpon_fuego", None),
       966: ("arpon_capacidad", "El arpón hace un 10 % más de daño por cada punta de capacidad (en el original: capacidad de arpón +int1).")}
R = json.load(open(os.path.join(REPO, "data/reliquias.json")))
ya = {r["id"] for r in R}
RC = {r["id"]: r for r in L("RelicConfig")}
for rid, (ef, txt) in REL.items():
    if rid in ya:
        continue
    r = RC[rid]
    R.append({"id": rid, "efecto": ef, "max": min(r["maxCount"], 20), "rareza": r["dropType"], "int1": v2(r, "int1"), "int2": v2(r, "int2"), "int3": v2(r, "int3"),
              "float1": v2(r, "float1"), "float2": v2(r, "float2"), "icono": str(rid), "nombre": es(4000000 + rid), "desc": txt or es(4100000 + rid),
              "precio": r["priceCoin"], "arpon": rid >= 961})
json.dump(R, open(os.path.join(REPO, "data/reliquias.json"), "w"), ensure_ascii=False, indent=1)

# --- pociones
POC = {3: "agua_sagrada", 16: "tamano", 20: "purificadora", 22: "lagrima", 24: "transformacion", 37: "caos"}
TXT = {16: "Tu cuerpo se encoge un 17 % (eres más difícil de golpear).", 24: "Cambia una de tus reliquias al azar por otra de la misma rareza."}
P = json.load(open(os.path.join(REPO, "data/pociones.json")))
yp = {p["id"] for p in P}
for p in L("PotionConfig"):
    if p["id"] in POC and p["id"] not in yp:
        P.append({"id": p["id"], "efecto": POC[p["id"]], "precio": p["priceCoin"], "int1": p["int1"], "int2": p["int2"], "float1": p["float1"], "float2": p["float2"],
                  "nombre": es(3000000 + p["id"]), "desc": TXT.get(p["id"]) or es(3100000 + p["id"])})
        shutil.copy(os.path.join(EX, "res/textures/potionicons/%d.png" % p["id"]), os.path.join(REPO, "assets/iconos/pociones/%d.png" % p["id"]))
json.dump(P, open(os.path.join(REPO, "data/pociones.json"), "w"), ensure_ascii=False, indent=1)

# --- Estandartes (varitas 201-210)
V = json.load(open(os.path.join(REPO, "data/varitas.json")))
yv = {v["id"] for v in V}
for w in L("WandConfig"):
    if w["dropStage"] != 200 or w["id"] in yv:
        continue
    v = {k: w[k] for k in ["id", "icon", "dropStage", "shootInterval", "coolDown", "angle", "maxMP", "mpRecovery", "shootCount", "criticalChance",
                           "damageCorrection", "costCorrection", "priceCoin", "int1", "int2", "int3", "float1", "float2", "float3", "PostSlotTriggerChargeRatio"]}
    v["ranuras"] = [(x or {}).get("id", 0) for x in w["normalSlots"]]
    v["secundarias"] = [(x or {}).get("id", 0) for x in w["postSlots"]]
    v["bloqueadas"] = list(w["normalSlotIsLock"] or [])
    v["secundarias_bloqueadas"] = list(w["postSlotIsLock"] or [])
    v["gatillo"] = int(str(w["postSlotTriggerType"]) or 0)
    v["habilidad"] = int(str(w["specialAbility"]) or 0)
    v["nombre"] = es(5000000 + w["id"]) or "Estandarte"
    v["desc"] = es(5100000 + w["id"]) or "Varita de estandarte con hechizos ya colocados."
    V.append(v)
    shutil.copy(os.path.join(EX, "res/textures/wandicons/%s.png" % w["icon"]), os.path.join(REPO, "assets/iconos/varitas/%s.png" % w["icon"]))
json.dump(V, open(os.path.join(REPO, "data/varitas.json"), "w"), ensure_ascii=False, indent=1)

# --- Prototipo de hechizo (material de fusión para el Sintetizador)
H = json.load(open(os.path.join(REPO, "data/hechizos.json")))
yh = {h["id"] for h in H}
base = dict(H[0])
for sid, lv in [(40201, 1), (40202, 2)]:
    if sid in yh:
        continue
    h = {k: base[k] for k in base}
    h.update({"id": sid, "familia": 4020, "level": lv, "tipo": "pasivo", "comportamiento": "material", "mpCost": 0, "damage": 0,
              "icon": "4020", "nombre": es(7000000 + sid) or "Prototipo de hechizo",
              "desc": "Material de fusión: en el Sintetizador se combina con un hechizo del mismo nivel para subirlo de nivel.", "sonido": "", "sonido_impacto": ""})
    H.append(h)
shutil.copy(os.path.join(EX, "res/textures/spellicons/4020.png"), os.path.join(REPO, "assets/iconos/hechizos/4020.png"))
json.dump(H, open(os.path.join(REPO, "data/hechizos.json"), "w"), ensure_ascii=False, indent=1)

# --- arte de trampas, fuentes y máquinas
dst = os.path.join(REPO, "assets/mapa/trampas")
os.makedirs(dst, exist_ok=True)
SO = os.path.join(EX, "so")
for f in ["SO13", "SO15", "SO15_Highlight", "SO206Portal", "Monster35_Spike_Dirt", "Monster35_Spike2", "Flame_004", "SO17_1Base_T0", "SO17_1Base_T3",
          "SO17_1Base_T6", "SO17_1Base_T9", "SO17_1Base_T11", "SO202Book_Close"]:
    if os.path.exists(os.path.join(SO, f + ".png")):
        shutil.copy(os.path.join(SO, f + ".png"), os.path.join(dst, f + ".png"))
print("reliquias", len(R), "pociones", len(P), "varitas", len(V), "hechizos", len(H))
