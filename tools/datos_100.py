"""1.0: jefes del final del mundo.
- j_devorador_final: el Devorador eterno en su forma verdadera (jefe final del original), al acabar el piso 10 en Mundo completo.
- j_productor: Productor • Li Shujian (509901), jefe secreto del original; aparece tras el final en Pesadilla.
Uso: python3 -I tools/datos_100.py <extract> <repo>"""
import json, os, sys, shutil

EX, REPO = sys.argv[1], sys.argv[2]
L = lambda n: json.load(open(os.path.join(EX, "configs", n + ".txt"), encoding="utf-8-sig"))
T = {x["id"]: x for x in L("TextConfig_Unit")}
es = lambda i: str((T.get(i) or {}).get("spanish_spain") or "").replace("\\n", "\n").strip()
ruta = os.path.join(REPO, "data/enemigos.json")
E = json.load(open(ruta, encoding="utf-8"))
base = dict(E["j_devorador"])
fin = dict(base)
fin.update({"vida": 45000, "velocidad": 3.6, "tam": 6.2, "patrones": ["embestida", "invocar", "espiral", "lluvia", "anillo", "abanico", "teleporte"],
            "nombre": base["nombre"] + " (forma verdadera)", "desc": base["desc"], "final_mundo": True})
E["j_devorador_final"] = fin
E["j_productor"] = {"id": 509901, "vida": 30000, "velocidad": 4.2, "empuje": 0.0, "vuela": False, "ia": "jefe_fases", "tipo": 5, "restos": 24, "tipo_restos": 1,
                    "sonidos_muerte": ["SE_Dead_Flesh5"], "efecto_muerte": "EF_Dead_Blood", "tam": 4.0,
                    "patrones": ["teleporte", "abanico", "lluvia", "espiral", "invocar", "anillo"],
                    "nombre": es(12000000 + 509901) or "Productor • Li Shujian", "desc": es(13000000 + 509901), "secreto": True}
json.dump(E, open(ruta, "w"), ensure_ascii=False, indent=1)
for k, src in [("j_devorador_final", os.path.join(REPO, "assets/enemigos/j_devorador/0.png")),
               ("j_productor", os.path.join(EX, "res/textures/bossicons/509901.png"))]:
    os.makedirs(os.path.join(REPO, "assets/enemigos", k), exist_ok=True)
    shutil.copy(src, os.path.join(REPO, "assets/enemigos", k, "0.png"))
print("ok", E["j_productor"]["nombre"])

# --- balance 1.0: el primer jefe de cada piso (minuto 10) tenía demasiada vida para una build de 10 minutos
rp = os.path.join(REPO, "data/pisos.json")
P = json.load(open(rp, encoding="utf-8"))
n = 0
for p in P:
    j = p["jefes"][0]
    if not j.get("ajuste_10"):
        j["vida_mult"] = round(j["vida_mult"] * 0.75, 3)
        j["ajuste_10"] = True
        n += 1
json.dump(P, open(rp, "w"), ensure_ascii=False, indent=1)
print("primer jefe ajustado en", n, "pisos")
