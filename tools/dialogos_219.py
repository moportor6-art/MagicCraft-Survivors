#!/usr/bin/env python3
"""2.1.19: comparación de los diálogos del original (TextConfig_Story, 907 líneas) con los del port.
Añade lo que faltaba en las cinemáticas: líneas sueltas de las escenas de Dave, Bancho y John Watson (en su sitio, con
quien las dice según HardDialogueConfig), el final de la pelea contra Watson (el espejo del pueblo del mar), las tres
preguntas al productor (sale una al azar), el prólogo del original (la partida de rol y el baño) y su remate en el final,
y las frases de los monstruos mecánicos (data/frases_enemigos.json).
No se añaden los textos de la demo («has llegado a lo más profundo de esta versión…») porque el port es el juego completo.
Uso: python3 -I tools/dialogos_219.py <extract> <repo>"""
import json, os, re, sys
EX, REPO = sys.argv[1], sys.argv[2]
L = lambda n: json.load(open(os.path.join(EX, "configs", n + ".txt"), encoding="utf-8-sig"))
T = {x["id"]: (x.get("spanish_spain") or "") for x in L("TextConfig_Story")}
H = {d["id"]: d for d in L("HardDialogueConfig")}
CIN = os.path.join(REPO, "data/cinematicas.json")
cin = json.load(open(CIN, encoding="utf-8"))
norm = lambda s: re.sub(r"\s+", " ", re.sub(r"<[^>]+>", "", s or "")).strip()
esc = {c["id"]: c for c in cin}
TU = lambda t, r=10001: {"r": r, "n": "Tú", "t": norm(t), "lado": "izq"}

def quien(c, r):
    for l in c["lineas"]:
        if int(l["r"]) == r:
            return l["n"], l.get("lado", "der")
    return ("Tú", "izq") if r in (10001, 10002) else ("", "der")

# 1) líneas sueltas dentro de diálogos que ya están (Dave 301, Bancho 302, Watson 306)
for did, cid in ((301, "dave"), (302, "bancho"), (306, "jefe_watson")):
    d, c = H[did], esc[cid]
    for k, tid in enumerate(d["textIDs"]):
        t = norm(T.get(tid))
        if not t or any(norm(l["t"]) == t for l in c["lineas"]):
            continue
        # va justo después de la línea anterior del diálogo original
        pos = 0
        if k > 0:
            prev = norm(T.get(d["textIDs"][k - 1]))
            for i, l in enumerate(c["lineas"]):
                if norm(l["t"]) == prev:
                    pos = i + 1
        n, lado = quien(c, d["portraits"][k])
        c["lineas"].insert(pos, {"r": d["portraits"][k], "n": n, "t": t, "lado": lado})

# 2) tras vencer a Watson: el espejo del pueblo del mar (Dave lo reconoce)
DAVE = {"r": 9992, "n": "Dave", "lado": "der"}
c = esc["jefe_watson_fin"]
if not any("espejo" in l["t"] for l in c["lineas"]):
    c["lineas"] += [TU(T[31103]), dict(DAVE, t=norm(T[31104])), dict(DAVE, t=norm(T[31105])), TU(T[31106]), dict(DAVE, t=norm(T[31107]))]

# 3) el productor: una de sus tres charlas al azar (en el original eliges la pregunta)
P = {"r": 9999, "n": "Productor • Li Shujian", "lado": "der"}
def charla(a, b, c2, d):
    return [TU(T[a]), dict(P, t=norm(T[b])), TU(T[c2]), dict(P, t=norm(T[d]))]
esc["productor"]["ramas"] = [charla(340101, 340102, 340103, 340104), charla(340201, 340202, 340203, 340204), charla(340301, 340302, 340303, 340304)]

# 4) prólogo del original: la partida de rol con el grupo, el baño… y el otro mundo
GR = lambda n, t: {"r": 0, "n": n, "t": norm(t), "lado": "der"}
prologo = [GR("Líder del grupo", T[900001]), GR("Líder del grupo", T[900002]), GR("Líder del grupo", T[900003]), TU(T[900004]),
           GR("El grupo", T[900005]), TU(T[900006]), GR("Compañero", T[900007]), TU(T[900008]),
           TU(T[900101]), TU(T[900102]), TU(T[900103]), TU(T[900104], 10002), TU(T[900201], 10002), TU(T[900202], 10002),
           TU(T[900203], 10002), TU(T[900301], 10002)]
c = esc["intro"]
if norm(c["lineas"][0]["t"]) != norm(T[900001]):
    c["lineas"] = prologo + c["lineas"]
# …y en el final, el grupo sigue esperando
c = esc["final"]
if not any(norm(l["t"]) == norm(T[900801]) for l in c["lineas"]):
    c["lineas"] += [GR("Líder del grupo", T[900801]), GR("Compañero", T[900802]), GR("El grupo", T[900803])]

json.dump(cin, open(CIN, "w", encoding="utf-8"), ensure_ascii=False, indent=1)

# 5) frases de los monstruos mecánicos en combate
frases = {"mecanico": [norm(T[i]) for i in range(912001, 912030) if T.get(i)]}
json.dump(frases, open(os.path.join(REPO, "data/frases_enemigos.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("hecho:", len(frases["mecanico"]), "frases mecánicas")
