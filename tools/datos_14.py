"""0.14: maldiciones (CurseConfig) y variantes Difícil / Pesadilla de los enemigos (MultiDifficultyConfig).
Ejecutar DESPUÉS de datos_11. Uso: python3 -I tools/datos_14.py <extract> <repo>"""
import json, os, sys, re, shutil

EX, REPO = sys.argv[1], sys.argv[2]
L = lambda n: json.load(open(os.path.join(EX, "configs", n + ".txt"), encoding="utf-8-sig"))
def limpio(t): return re.sub(r"<[^>]+>", "", str(t) if t else "").replace("\\n", "\n").replace("\\", "\n").strip()
TC = {x["id"]: x for x in L("TextConfig_Curse")}
es = lambda i: limpio((TC.get(i) or {}).get("spanish_spain"))

# maldiciones con sentido en un survivor (las de puertas, llaves, salas y textos se dejan fuera)
EFECTO = {1: "caducar", 4: "enemigo_vel", 5: "espiritus", 6: "desliz", 7: "inestable", 8: "perpetuo", 9: "rigidez", 11: "atrofia",
          13: "reflujo", 14: "fragilidad", 15: "letargo", 19: "proliferacion", 20: "corroida", 21: "empuje_inv", 22: "ceguera",
          23: "impaciencia", 24: "supresion", 25: "ineficiente", 27: "profanamiento", 28: "sangre_furiosa", 29: "desconcierto",
          35: "mochila", 36: "alergia", 37: "bombas", 38: "desvanecimiento", 39: "flaqueza", 41: "reloj", 43: "debilidad",
          44: "tienda_letargica", 45: "miopia", 46: "desalino", 47: "caracol", 48: "vieja_herida", 49: "empuje_inv", 50: "vulnerabilidad",
          51: "compresion", 52: "rencor", 53: "rebelion", 54: "complicado", 56: "friccion", 57: "diagonal", 59: "mimico", 60: "engano",
          62: "plaga", 63: "no_contenerme"}
TXT = {22: "Tu campo de visión se oscurece.", 29: "No ves tu vida ni tus recursos en el HUD.",
       41: "Cada 10 segundos vuelves a donde estabas hace float1 seg.", 37: "Cada 15 segundos cae una bomba cerca de ti.",
       47: "Un lentísimo caracol te perseguirá eternamente y no puede ser asesinado.", 46: "Límite de invocaciones ÷int1.",
       35: "Huecos de pociones: -int1.", 5: "Cuando un enemigo muere, hay un int1% de probabilidad de que salga un espíritu que te persigue durante float1 seg."}
v2 = lambda c, k: [c[k]["value"], c[k]["valueUpgrade"]] if isinstance(c.get(k), dict) else [0, 0]
M = []
dst = os.path.join(REPO, "assets/iconos/maldiciones")
os.makedirs(dst, exist_ok=True)
for c in L("CurseConfig"):
    if c["id"] not in EFECTO:
        continue
    M.append({"id": c["id"], "efecto": EFECTO[c["id"]], "max": max(1, min(int(c["count"]), 10)), "rareza": c["dropType"],
              "int1": v2(c, "int1"), "int2": v2(c, "int2"), "float1": v2(c, "float1"),
              "nombre": es(2000000 + c["id"]), "desc": TXT.get(c["id"]) or es(2100000 + c["id"])})
    ic = os.path.join(EX, "res/textures/curseicons/%d.png" % c["id"])
    if os.path.exists(ic):
        shutil.copy(ic, os.path.join(dst, "%d.png" % c["id"]))
json.dump(M, open(os.path.join(REPO, "data/maldiciones.json"), "w"), ensure_ascii=False, indent=1)

# variantes de dificultad
U = {u["id"]: u for u in L("UnitConfig")}
ICON = os.path.join(EX, "res/textures/uniticons")
E = json.load(open(os.path.join(REPO, "data/enemigos.json")))
MD = {m["normalUnitID"]: m for m in L("MultiDifficultyConfig")}
n = 0
for k, e in list(E.items()):
    if "_" in k and (k.endswith("_dificil") or k.endswith("_pesadilla")):
        continue
    m = MD.get(int(e["id"]))
    if not m or int(e.get("tipo", 3)) == 5:
        continue
    for modo, campo, prob, mult in [("dificil", "hardUnitID", "hardChance", 1.3), ("pesadilla", "nightmareUnitID", "nightmareChance", 1.7)]:
        uid = m[campo]
        if not os.path.exists(os.path.join(ICON, "%d.png" % uid)):
            continue
        nk = "%s_%s" % (k, modo)
        base = U.get(int(e["id"]), {}); var = U.get(uid, base)
        ratio = min(3.0, max(1.0, float(var.get("maxHP", 1) or 1) / max(1.0, float(base.get("maxHP", 1) or 1))))
        x = dict(e)
        x["id"] = uid
        x["vida"] = round(float(e["vida"]) * ratio * mult)
        x["velocidad"] = round(max(float(e["velocidad"]), min(6.0, float(var.get("moveSpeed", 0) or 0) * 0.9)), 2)
        x["icono"] = True
        x["prob"] = m[prob]
        x["tam"] = float(e.get("tam", 1.0)) * (1.1 if modo == "pesadilla" else 1.05)
        x.pop("anims", None)
        E[nk] = x
        os.makedirs(os.path.join(REPO, "assets/enemigos", nk), exist_ok=True)
        shutil.copy(os.path.join(ICON, "%d.png" % uid), os.path.join(REPO, "assets/enemigos", nk, "0.png"))
        n += 1
# el caracol de la maldición
E["caracol"] = {"id": 100401, "vida": 99999999, "velocidad": 1.1, "empuje": 0.0, "vuela": False, "ia": "segador", "tipo": 3, "restos": 0,
                "tipo_restos": 1, "sonidos_muerte": [], "efecto_muerte": "", "tam": 1.3, "icono": True, "nombre": "Caracol incansable"}
os.makedirs(os.path.join(REPO, "assets/enemigos/caracol"), exist_ok=True)
shutil.copy(os.path.join(ICON, "100401.png"), os.path.join(REPO, "assets/enemigos/caracol/0.png"))
json.dump(E, open(os.path.join(REPO, "data/enemigos.json"), "w"), ensure_ascii=False, indent=1)
print("maldiciones", len(M), "variantes", n)
