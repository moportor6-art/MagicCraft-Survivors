"""0.19: modo Sin Fin del original.
- data/sin_fin.json: las 32 oleadas (EndlessWaveConfig), las unidades por grupo (EndlessUnitConfig, unidad 13xxyy -> enemigo 10xxyy/30xxyy),
  los jefes por etapa y los multiplicadores de daño por etapa (GameConstManaged).
- reliquias.json: valores "(modificada)" de EndlessReplaceID (100xx), reliquias vetadas en Sin Fin (-1) y las 2 reliquias propias
  del modo (Modificación corporal 1001/1002).
- maldiciones.json: marca las que no salen en Sin Fin (InEndlessMode = false).
Uso: python3 -I tools/datos_19.py <extract> <repo>"""
import json, os, sys, re

EX, REPO = sys.argv[1], sys.argv[2]
L = lambda n: json.load(open(os.path.join(EX, "configs", n + ".txt"), encoding="utf-8-sig"))
def limpio(t): return re.sub(r"<[^>]+>", "", str(t) if t else "").replace("\\n", "\n").replace("\\", "\n").strip()
T = {x["id"]: x for x in L("TextConfig_Relic")}
es = lambda i: limpio((T.get(i) or {}).get("spanish_spain"))
v2 = lambda r, k: [r[k]["value"], r[k]["valueUpgrade"]] if isinstance(r.get(k), dict) else [0, 0]
D = lambda n: json.load(open(os.path.join(REPO, "data", n + ".json"), encoding="utf-8"))
G = lambda n, x: json.dump(x, open(os.path.join(REPO, "data", n + ".json"), "w"), ensure_ascii=False, indent=1)

# --- oleadas y unidades
E = D("enemigos")
por_id = {}
for k, v in E.items():
    if k.startswith("j_") or k.endswith("_dificil") or k.endswith("_pesadilla") or k in ("segador", "caracol", "jefe1"):
        continue
    por_id.setdefault(int(v.get("id", 0)), k)
unidades = []
for u in L("EndlessUnitConfig"):
    if u["groupType"] <= 0 or u["chance"] <= 0:
        continue
    resto = u["id"] % 10000
    k = por_id.get(100000 + resto) or por_id.get(300000 + resto) or por_id.get(200000 + resto)
    if not k:
        continue
    # las unidades que solo existen como élite del port (30xxyy) salen con menos vida: en Sin Fin vienen en grupo
    escala = 0.3 if int(E[k].get("id", 0)) >= 300000 else 1.0
    unidades.append({"id": u["id"], "enemigo": k, "grupo": u["groupType"], "prob": u["chance"], "etapa": u["stage"], "cantidad": max(1, u["dropCount"]), "vida": escala})
oleadas = [{"oleada": w["wave"], "enemigos": w["dropCount"], "duracion": w["duration"], "grupos": w["UnitTypes"][:6]} for w in L("EndlessWaveConfig")]
SF = {
    "oleadas": oleadas, "unidades": unidades,
    "grupos": ["", "Básicos", "Cuerpo a cuerpo", "Élites cuerpo a cuerpo", "Tiradores", "Élites tiradores", "Apoyo"],
    # jefes por etapa (Stage12 / Stage34 / Stage56 del original, con los jefes que tiene el port)
    "jefes": [["j_gusano_jardin", "j_huevo", "jefe1", "j_gusano", "j_rafflesia", "j_baddy"],
              ["j_jaula", "j_trueno", "j_mago", "j_legion", "j_apostol", "j_baddy"],
              ["j_indescriptible", "j_cangrejo", "j_abismo", "j_alas", "j_buzo", "j_devorador"]],
    "dano_etapa": [1.0, 1.5, 2.0, 2.5, 3.0, 4.0],
    # GetEndlessHpRatio: x1.2 la oleada 2, +0.01 cada oleada hasta x1.3
    "vida_oleada": [1.2 + 0.01 * i for i in range(11)] + [1.3],
    "temas": ["bosque", "cripta", "ruinas", "templo", "abismo", "bosque_rojo", "cripta_honda", "ruinas_cristal", "templo_azul", "abismo_hondo"],
}
G("sin_fin", SF)
print("oleadas", len(oleadas), "unidades", len(unidades), sorted({u["enemigo"] for u in unidades}))

# --- reliquias modificadas / vetadas / propias
R = D("reliquias")
RC = {r["id"]: r for r in L("RelicConfig")}
por = {r["id"]: r for r in R}
mod = ved = 0
for r in R:
    rc = RC.get(r["id"])
    if not rc:
        continue
    rep = rc.get("EndlessReplaceID", 0)
    r.pop("sin_fin", None); r.pop("excluida_sin_fin", None)
    if rep == -1:
        r["excluida_sin_fin"] = True; ved += 1
    elif rep and rep != r["id"] and rep in RC:
        m = RC[rep]
        r["sin_fin"] = {"int1": v2(m, "int1"), "int2": v2(m, "int2"), "int3": v2(m, "int3"), "float1": v2(m, "float1"), "float2": v2(m, "float2"),
                        "max": min(m["maxCount"], 20), "desc": es(m["descID"]) or r.get("desc", "")}
        mod += 1
for rid, ef in [(1001, "dano"), (1002, "vida")]:
    rc = RC[rid]
    nuevo = {"id": rid, "efecto": ef, "max": 50, "rareza": 4, "int1": v2(rc, "int1"), "int2": [0, 0], "int3": [0, 0], "float1": [0, 0], "float2": [0, 0],
             "icono": "1001" if rid == 1001 else "1002", "nombre": es(rc["nameID"]) or "Modificación corporal", "desc": es(rc["descID"]), "precio": 0, "solo_sin_fin": True}
    if rid in por:
        por[rid].update(nuevo)
    else:
        R.append(nuevo)
    ico = os.path.join(EX, "res/textures/relicicons/%d.png" % rid)
    dst = os.path.join(REPO, "assets/iconos/reliquias/%d.png" % rid)
    if os.path.exists(ico):
        import shutil; shutil.copy(ico, dst)
    elif not os.path.exists(dst):
        import shutil; shutil.copy(os.path.join(REPO, "assets/iconos/reliquias/%d.png" % (28 if rid == 1001 else 1)), dst)
G("reliquias", R)
print("reliquias modificadas", mod, "vetadas", ved)

# --- maldiciones que no salen en Sin Fin
M = D("maldiciones")
CC = {c["id"]: c for c in L("CurseConfig")}
fuera = 0
for m in M:
    c = CC.get(m["id"])
    m["sin_fin"] = bool(c["InEndlessMode"]) if c else True
    fuera += 0 if m["sin_fin"] else 1
G("maldiciones", M)
print("maldiciones fuera de Sin Fin", fuera)
