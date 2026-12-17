#!/usr/bin/env python3
"""2.1.17: auditoría original vs port II. Añade a cada mapa los monstruos y élites del original que faltaban
(los que salen en las salas de sus pisos, con su icono original) y las crías que invocan jefes y élites.
Misma escala de vida que el resto del mapa (vida del port / vida del original de su roster).
Uso: python3 -I tools/datos_217.py <extract> <repo>"""
import collections, json, os, shutil, statistics, sys
from PIL import Image

EX, REPO = sys.argv[1], sys.argv[2]
L = lambda n: json.load(open(os.path.join(EX, "configs", n + ".txt"), encoding="utf-8-sig"))
U = {u["id"]: u for u in L("UnitConfig")}
ICON = os.path.join(EX, "res/textures/uniticons")
iconos = set(int(f[:-4]) for f in os.listdir(ICON) if f[:-4].isdigit())
TX = {x["id"]: (x.get("spanish_spain") or "") for x in L("TextConfig_Unit")}
ENEM = os.path.join(REPO, "data/enemigos.json")
PISOS = os.path.join(REPO, "data/pisos.json")
enemigos = json.load(open(ENEM, encoding="utf-8"))
pisos = json.load(open(PISOS, encoding="utf-8"))
ya_ids = {v["id"] for v in enemigos.values()}

# en qué pisos del original sale cada unidad (las 4 tablas de salas)
por_piso = collections.defaultdict(collections.Counter)
for rc in ("RoomConfig-0", "RoomConfig-1", "RoomConfig-2", "RoomConfig-3"):
    for r in L(rc):
        for lst in r["allObjList"]:
            for o in lst:
                if o["id"] in U:
                    por_piso[r["belongStage"]][o["id"]] += 1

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

def tam_de(uid, grande=False):
    im = Image.open(os.path.join(ICON, "%d.png" % uid))
    t = round(0.8 + (max(im.size) / 128.0) * 0.5, 2)
    return round(t * 1.25, 2) if grande else t

def nuevo(uid, vida, tipo=3, ia=None):
    u = U[uid]
    k = "u%d" % uid
    if k in enemigos:
        return k
    nombre = TX.get(12000000 + uid, "")
    grande = "grande" in nombre.lower()
    enemigos[k] = {"id": uid, "vida": max(8, round(vida)), "velocidad": min(5.5, max(1.0, u["moveSpeed"])) if tipo == 3 else min(4.0, max(2.0, u["moveSpeed"] * 0.6)),
                   "empuje": (max(0.0, u["knockbackRatio"]) or 0.3) if tipo == 3 else 0.0, "vuela": bool(u["isFly"]), "ia": ia or ia_de(u), "tipo": tipo,
                   "restos": u["corpseCount"] if tipo == 3 else 12, "tipo_restos": u["corpseType"], "sonidos_muerte": u.get("deadSEs") or ["SE_Dead_Flesh"],
                   "efecto_muerte": u["deadEF"], "tam": 2.2 if tipo == 4 else tam_de(uid, grande), "icono": True, "auditoria": "2.1.17"}
    if nombre:
        enemigos[k]["nombre"] = nombre
        d = TX.get(13000000 + uid, "")
        if d:
            enemigos[k]["desc"] = d
    dst = os.path.join(REPO, "assets/enemigos", k)
    os.makedirs(dst, exist_ok=True)
    shutil.copy(os.path.join(ICON, "%d.png" % uid), os.path.join(dst, "0.png"))
    ya_ids.add(uid)
    return k

def apto(uid, tipo):
    u = U.get(uid)
    return (u is not None and u["unitType"] == tipo and u.get("appearDiffi", 0) == 0 and uid in iconos
            and u["maxHP"] < 1e6 and uid not in ya_ids and not (110000 <= uid < 112000) and not (130000 <= uid < 140000))

informe = collections.OrderedDict()
for m in pisos:
    if m["id"] > 10:
        continue
    # escala de vida de este mapa
    ks = [enemigos[k]["vida"] / U[enemigos[k]["id"]]["maxHP"] for k in m["roster"] if k in enemigos and enemigos[k]["id"] in U and U[enemigos[k]["id"]]["maxHP"] > 0]
    esc = statistics.median(ks) if ks else 0.3
    cand = collections.Counter()
    elites = collections.Counter()
    for p in m["pisos_originales"]:
        for uid, c in por_piso[p].items():
            if apto(uid, 3):
                cand[uid] += c
            elif apto(uid, 4):
                elites[uid] += c
    añadidos = []
    for uid, _ in cand.most_common(16):
        k = nuevo(uid, U[uid]["maxHP"] * esc)
        m["roster"].append(k)
        añadidos.append(k)
    for uid, _ in elites.most_common(2):
        k = nuevo(uid, (m.get("vida_ref") or 40) * 14, 4, "elite_carga")
        if k not in m["elites"]:
            m["elites"].append(k)
            añadidos.append(k)
    # cada nuevo entra en las oleadas según su vida (los fuertes, más tarde y con menos peso).
    # El mapa 1 usaba las oleadas generales de balance.json: se copian a él para poder añadirle los suyos.
    if not m["oleadas"]:
        import copy
        m["oleadas"] = copy.deepcopy(json.load(open(os.path.join(REPO, "data/balance.json"), encoding="utf-8"))["enemigos"]["oleadas"])
    if m["oleadas"]:
        vidas = sorted(enemigos[k]["vida"] for k in m["roster"])
        for k in añadidos:
            if enemigos[k]["tipo"] != 3:
                continue
            pos = vidas.index(enemigos[k]["vida"]) / max(1, len(vidas) - 1)
            i = min(len(m["oleadas"]) - 1, int(round(pos * (len(m["oleadas"]) - 1))))
            fuerte = U[enemigos[k]["id"]]["maxHP"] >= 1000
            for j in range(i, min(len(m["oleadas"]), i + 3)):
                m["oleadas"][j]["tipos"][k] = 1 if fuerte else 2
    informe[m["nombre"]] = [enemigos[k].get("nombre", k) for k in añadidos]

# crías que invocan jefes y élites (en el original las sueltan ellos; aquí sustituyen a los enemigos del mapa al invocar)
CRIAS = {"j_devorador": [500653], "j_indescriptible": [500421, 500422, 500425], "j_legion": [301421, 301422, 301423, 301424],
         "j_apostol": [301521], "j_rafflesia": [301121], "u300401": [300421]}
for jk, lista in CRIAS.items():
    if jk not in enemigos:
        continue
    jefe = enemigos[jk]
    escala = jefe["vida"] / max(1, U[jefe["id"]]["maxHP"])
    crias = []
    for uid in lista:
        if uid not in iconos:
            continue
        # vida: la proporción del original respecto a su jefe, sin pasar de un 12 % de la del jefe ni bajar de 30
        v = min(jefe["vida"] * 0.12, max(30, U[uid]["maxHP"] * escala))
        k = nuevo(uid, v)
        enemigos[k]["cria"] = True
        crias.append(k)
    jefe["crias"] = crias
    if jefe.get("ia") == "elite_carga":
        jefe["invoca_cada"] = 7.0
    informe["Crías de " + jefe.get("nombre", jk)] = [enemigos[k].get("nombre", k) for k in crias]

json.dump(enemigos, open(ENEM, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
json.dump(pisos, open(PISOS, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
total = 0
for k, v in informe.items():
    total += len(v)
    print("%s (%d): %s" % (k, len(v), ", ".join(v)))
print("TOTAL", total)
