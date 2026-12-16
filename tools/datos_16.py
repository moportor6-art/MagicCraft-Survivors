"""0.16: historia (HardDialogueConfig + TextConfig_Story), NPC y el árbol de la chica monstruo (ActivateGirlConfig).
Uso: python3 -I tools/datos_16.py <extract> <repo>"""
import json, os, sys, re, shutil

EX, REPO = sys.argv[1], sys.argv[2]
L = lambda n: json.load(open(os.path.join(EX, "configs", n + ".txt"), encoding="utf-8-sig"))
def limpio(t): return re.sub(r"<[^>]+>", "", str(t) if t else "").replace("\\n", "\n").strip()
TS = {x["id"]: x for x in L("TextConfig_Story")}
TG = {x["id"]: x for x in L("TextConfig")}
TA = {x["id"]: x for x in L("TextConfig_ActivateGirl")}
es = lambda T, i: limpio((T.get(i) or {}).get("spanish_spain") or (T.get(i) or {}).get("english"))

NOMBRE = {100: 1005010, 101: 1005011, 200: 1005020, 201: 1005021, 301: 1005031, 401: 1005041, 501: 1005051, 601: 1005061,
          701: 1005071, 801: 1005081, 901: 1005091, 9901: 1005002, 9902: 1005002, 9903: 1005002, 9991: 1005911, 9992: 1005902,
          9993: 1005903, 9999: 1005003}
def nombre(p):
    return es(TG, NOMBRE.get(p, 1005901))

POR = os.path.join(EX, "res/textures/portraits")
dst = os.path.join(REPO, "assets/npc/retratos")
os.makedirs(dst, exist_ok=True)
usados = set()
escenas = []
for h in L("HardDialogueConfig"):
    lineas = []
    for p, t in zip(h["portraits"] or [], h["textIDs"] or []):
        tx = es(TS, t)
        if not tx:
            continue
        p = int(p)
        ret = p if os.path.exists(os.path.join(POR, "%d.png" % p)) else 10001
        usados.add(ret)
        lineas.append({"r": ret, "n": nombre(p), "t": tx})
    if lineas:
        escenas.append({"id": h["id"], "lineas": lineas})
for r in usados:
    shutil.copy(os.path.join(POR, "%d.png" % r), os.path.join(dst, "%d.png" % r))
# 10 capítulos, uno por piso: se desbloquean al jugar ese piso
cap = []
n = len(escenas)
for i in range(10):
    a, b = n * i // 10, n * (i + 1) // 10
    cap.append({"piso": i + 1, "escenas": escenas[a:b]})
json.dump(cap, open(os.path.join(REPO, "data/historia.json"), "w"), ensure_ascii=False)

# NPC que visitan las partidas: frases suyas sacadas de la historia y su regalo
NPC = {101: "cura", 201: "nucleo", 301: "pocion", 401: "reliquia", 501: "oro", 601: "nivel", 701: "escudo", 801: "cofre", 901: "dano"}
REGALO = {"cura": "Te cura toda la vida.", "nucleo": "Te da un núcleo del caos.", "pocion": "Te da una poción.", "reliquia": "Te da una reliquia al azar.",
          "oro": "Te da 30 monedas.", "nivel": "Te da una mejora.", "escudo": "Te da 30 de escudo.", "cofre": "Te da un cofre.", "dano": "+10 % de daño para la partida."}
npcs = []
for p, reg in NPC.items():
    frases = [l["t"] for e in escenas for l in e["lineas"] if l["r"] == p and 8 < len(l["t"]) < 140][:40]
    npcs.append({"id": p, "nombre": nombre(p), "regalo": reg, "desc_regalo": REGALO[reg], "frases": frases})
    shutil.copy(os.path.join(POR, "%d.png" % p), os.path.join(dst, "%d.png" % p))
json.dump(npcs, open(os.path.join(REPO, "data/npc.json"), "w"), ensure_ascii=False, indent=1)

# árbol de la chica monstruo
H = {h["id"]: h for h in json.load(open(os.path.join(REPO, "data/hechizos.json")))}
ESPECIAL = {1: "opcion", 2: "reliquias", 3: "bloquear", 4: "opcion", 5: "vetar"}
nodos = []
for a in L("ActivateGirlConfig"):
    sp = a["spellIDs"] if isinstance(a["spellIDs"], list) else []
    fam = sorted({H[s]["familia"] for s in sp if s in H})
    nodos.append({"id": a["id"], "previo": a["preactivateID"], "capa": a["belongLayer"], "coste": a["cost"],
                  "tipo": "hechizos" if a["specialType"] == 0 else ESPECIAL[a["specialType"]],
                  "familias": fam, "reliquias": sp if a["specialType"] == 2 else [],
                  "nombre": es(TA, 11000000 + a["id"]), "desc": es(TA, 11100000 + a["id"])})
json.dump(nodos, open(os.path.join(REPO, "data/chica.json"), "w"), ensure_ascii=False, indent=1)
shutil.copy(os.path.join(POR, "201.png"), os.path.join(REPO, "assets/npc/nimiao.png"))
print("escenas", len(escenas), "npc", len(npcs), "nodos", len(nodos), "familias bloqueables", sum(len(x["familias"]) for x in nodos))
