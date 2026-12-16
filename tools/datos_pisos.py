"""0.8/0.9: mapas por piso del original (RoomConfig + UnitConfig).
Genera data/pisos.json, añade enemigos "u<id>" a data/enemigos.json y copia el arte.
Ejecutar DESPUÉS de tools/datos_01.py (que reescribe enemigos.json).
Uso: python3 -I tools/datos_pisos.py <extract> <repo>"""
import json, os, sys, collections, shutil, statistics
from PIL import Image

EX, REPO = sys.argv[1], sys.argv[2]
L = lambda n: json.load(open(os.path.join(EX, "configs", n + ".txt"), encoding="utf-8-sig"))
U = {u["id"]: u for u in L("UnitConfig")}
ICON = os.path.join(EX, "res/textures/uniticons")
iconos = set(int(f[:-4]) for f in os.listdir(ICON) if f[:-4].isdigit())

# unidades normales (tipo 3) por piso, contadas en las salas del original
por_piso = collections.defaultdict(collections.Counter)
for r in L("RoomConfig-0"):
    for lst in r["allObjList"]:
        for o in lst:
            u = U.get(o["id"])
            if u and u["unitType"] == 3 and o["id"] in iconos and u["maxHP"] < 1e6:
                por_piso[r["belongStage"]][o["id"]] += 1

enemigos = json.load(open(os.path.join(REPO, "data/enemigos.json")))
ya = {v["id"]: k for k, v in enemigos.items() if not k.endswith(("_dificil", "_pesadilla")) and k not in ("caracol", "segador") and not k.startswith("j_")}

def clave(uid):
    return ya.get(uid, "u%d" % uid)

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

def tam_de(uid):
    im = Image.open(os.path.join(ICON, "%d.png" % uid))
    return round(0.8 + (max(im.size) / 128.0) * 0.5, 2)

MAPAS = [
    # id, nombre, pisos del original, tema (suelo + decoración), vida de referencia, música, ambiente
    {"id": 1, "nombre": "Bosque de setas", "pisos": [1], "tema": "bosque", "vida_ref": 0, "musica": "BGM_Chapter1", "ambiente": "Ambient_T3"},
    {"id": 2, "nombre": "Bosque profundo", "pisos": [2], "tema": "bosque_rojo", "vida_ref": 46, "musica": "BGM_Chapter1", "ambiente": "Ambient_T3"},
    {"id": 3, "nombre": "Cripta de huesos", "pisos": [3], "tema": "cripta", "vida_ref": 52, "musica": "BGM_Chapter2", "ambiente": "Ambient_T5"},
    {"id": 4, "nombre": "Cripta del mago", "pisos": [4], "tema": "cripta_honda", "vida_ref": 57, "musica": "BGM_Chapter2", "ambiente": "Ambient_T5"},
    {"id": 5, "nombre": "Ruinas carmesí", "pisos": [5], "tema": "ruinas", "vida_ref": 62, "musica": "BGM_Chapter3", "ambiente": "Ambient_T6"},
    {"id": 6, "nombre": "Ruinas de cristal", "pisos": [6], "tema": "ruinas_cristal", "vida_ref": 66, "musica": "BGM_Chapter3", "ambiente": "Ambient_T6"},
    {"id": 7, "nombre": "Templo de las runas", "pisos": [7], "tema": "templo", "vida_ref": 71, "musica": "BGM_Chapter4", "ambiente": "Ambient_T8"},
    {"id": 8, "nombre": "Templo sumergido", "pisos": [8], "tema": "templo_azul", "vida_ref": 75, "musica": "BGM_Chapter4", "ambiente": "Ambient_T8"},
    {"id": 9, "nombre": "Abismo de coral", "pisos": [7, 8], "tema": "abismo", "vida_ref": 79, "musica": "BGM_Chapter5", "ambiente": "Ambient_T8"},
    {"id": 10, "nombre": "Corazón del abismo", "pisos": [6, 7, 8], "tema": "abismo_hondo", "vida_ref": 84, "musica": "BGM_Chapter5", "ambiente": "Ambient_T8"},
]
ELITES = {1: [300201, 300501], 2: [300501, 300201], 3: [300302, 300301], 4: [300301, 300302], 5: [300701, 300401], 6: [300401, 300701],
          7: [300801, 300901], 8: [300901, 300801], 9: [300601, 300901], 10: [300601, 300801]}
# jefes de los minutos 10, 20 y 30 (el último es el jefe del piso del original)
JEFES = {
    1: ["j_gusano_jardin", "j_huevo", "jefe1"],
    2: ["j_huevo", "j_gusano_jardin", "j_gusano"],
    3: ["j_rafflesia", "j_baddy", "j_jaula"],
    4: ["j_jaula", "j_trueno", "j_mago"],
    5: ["j_legion", "j_apostol", "j_indescriptible"],
    6: ["j_baddy", "j_jaula", "j_indescriptible"],
    7: ["j_trueno", "j_legion", "j_cangrejo"],
    8: ["j_cangrejo", "j_mago", "j_abismo"],
    9: ["j_abismo", "j_alas", "j_buzo"],
    10: ["j_buzo", "j_abismo", "j_devorador"],
}
DEF_JEFES = {
    # clave: id original, vida base, velocidad, tamaño, arte (hoja Spine, sprite o retrato de bossicons) y patrones por fase
    "j_gusano_jardin": {"id": 501401, "vida": 3000, "velocidad": 3.4, "tam": 3.0, "retrato": True, "patrones": ["embestida", "abanico", "invocar"]},
    "j_huevo": {"id": 500201, "vida": 3500, "velocidad": 1.2, "tam": 3.0, "retrato": True, "patrones": ["invocar", "lluvia", "anillo"]},
    "j_gusano": {"id": 500901, "vida": 6000, "velocidad": 1.6, "tam": 5.5, "hoja": "Boss9", "anims": {"idle": "Body_Idle", "ataque": "Body_Beat"}, "patrones": ["lluvia", "anillo", "invocar"]},
    "j_rafflesia": {"id": 301101, "vida": 4000, "velocidad": 0.6, "tam": 3.4, "retrato": True, "patrones": ["espiral", "lluvia", "invocar"]},
    "j_baddy": {"id": 301201, "vida": 5000, "velocidad": 3.2, "tam": 3.2, "retrato": True, "patrones": ["embestida", "abanico", "anillo"]},
    "j_jaula": {"id": 500301, "vida": 7000, "velocidad": 0.8, "tam": 3.2, "retrato": True, "patrones": ["anillo", "espiral", "lluvia", "invocar"]},
    "j_trueno": {"id": 301301, "vida": 6000, "velocidad": 2.6, "tam": 3.2, "retrato": True, "patrones": ["lluvia", "teleporte", "abanico"]},
    "j_mago": {"id": 501501, "vida": 7000, "velocidad": 2.5, "tam": 3.4, "hoja": "Boss15", "anims": {"idle": "Idle", "mover": "Move", "ataque": "Attack_1"}, "patrones": ["abanico", "espiral", "teleporte"]},
    "j_legion": {"id": 301401, "vida": 8000, "velocidad": 1.4, "tam": 3.6, "retrato": True, "patrones": ["invocar", "anillo", "lluvia"]},
    "j_apostol": {"id": 301501, "vida": 8000, "velocidad": 1.5, "tam": 3.8, "retrato": True, "patrones": ["teleporte", "espiral", "abanico"]},
    "j_indescriptible": {"id": 500401, "vida": 12000, "velocidad": 2.2, "tam": 3.8, "retrato": True, "patrones": ["espiral", "lluvia", "anillo", "invocar"]},
    "j_cangrejo": {"id": 501001, "vida": 13000, "velocidad": 2.4, "tam": 4.0, "retrato": True, "patrones": ["embestida", "abanico", "lluvia"]},
    "j_abismo": {"id": 500501, "vida": 14000, "velocidad": 2.6, "tam": 4.4, "sprite": "Boss5_Head", "patrones": ["espiral", "invocar", "lluvia", "teleporte"]},
    "j_alas": {"id": 301001, "vida": 12000, "velocidad": 3.6, "tam": 3.6, "retrato": True, "patrones": ["embestida", "abanico", "espiral"]},
    "j_buzo": {"id": 501301, "vida": 14000, "velocidad": 3.0, "tam": 3.6, "hoja": "Boss13_2", "anims": {"idle": "idle", "ataque": "bump_1"}, "patrones": ["embestida", "lluvia", "espiral"]},
    "j_devorador": {"id": 500601, "vida": 20000, "velocidad": 3.2, "tam": 5.0, "retrato": True, "patrones": ["embestida", "invocar", "espiral", "lluvia", "anillo"]},
}

def copiar_icono(uid, k):
    dst = os.path.join(REPO, "assets/enemigos", k)
    os.makedirs(dst, exist_ok=True)
    shutil.copy(os.path.join(ICON, "%d.png" % uid), os.path.join(dst, "0.png"))

nuevos = 0
pisos = []
for m in MAPAS:
    cnt = collections.Counter()
    for p in m["pisos"]:
        cnt.update(por_piso[p])
    lista = [uid for uid, c in cnt.most_common(30) if c >= 2]
    if m["id"] == 1:
        lista = [uid for uid in lista if uid in ya]
    elif len(m["pisos"]) > 1:
        lista = sorted(lista, key=lambda u: -U[u]["maxHP"])[:12]
    else:
        lista = lista[:12]
    vidas = [U[u]["maxHP"] for u in lista]
    k = (m["vida_ref"] / statistics.median(vidas)) if m["vida_ref"] else 0
    roster = []
    for uid in lista:
        u = U[uid]
        kk = clave(uid)
        if kk not in enemigos:
            enemigos[kk] = {"id": uid, "vida": max(8, round(u["maxHP"] * k)), "velocidad": min(5.5, max(1.0, u["moveSpeed"])),
                            "empuje": max(0.0, u["knockbackRatio"]) or 0.3, "vuela": bool(u["isFly"]), "ia": ia_de(u), "tipo": 3,
                            "restos": u["corpseCount"], "tipo_restos": u["corpseType"], "sonidos_muerte": u.get("deadSEs") or ["SE_Dead_Flesh"],
                            "efecto_muerte": u["deadEF"], "tam": tam_de(uid), "icono": True}
            copiar_icono(uid, kk)
            nuevos += 1
        roster.append(kk)
    roster.sort(key=lambda x: enemigos[x]["vida"])
    for e in ELITES[m["id"]]:
        kk = clave(e)
        if kk not in enemigos:
            u = U[e]
            enemigos[kk] = {"id": e, "vida": round(m["vida_ref"] * 14) if m["vida_ref"] else 600, "velocidad": min(4.0, max(2.0, u["moveSpeed"] * 0.6)),
                            "empuje": 0.0, "vuela": bool(u["isFly"]), "ia": "elite_carga", "tipo": 4, "restos": 12, "tipo_restos": 1,
                            "sonidos_muerte": u.get("deadSEs") or ["SE_Dead_Flesh3"], "efecto_muerte": u["deadEF"], "tam": 2.2, "icono": True}
            copiar_icono(e, kk)
    # oleadas: ventana deslizante sobre el roster ordenado por vida
    n = len(roster)
    oleadas = []
    tiempos = [(0, 2.8, 2), (2, 2.4, 3), (5, 2.2, 3), (9, 1.9, 4), (14, 1.5, 4), (20, 1.25, 5), (25, 1.05, 5)]
    for i, (desde, cada, grupo) in enumerate(tiempos):
        a = int(i / 7 * (n - 3)); b = min(n, a + 4 + i // 2)
        oleadas.append({"desde": desde, "cada_seg": cada, "grupo": grupo, "tipos": {roster[j]: 3 + (j - a) % 3 for j in range(a, b)}})
    jefes = []
    for i, jk in enumerate(JEFES[m["id"]]):
        # misma vida que el jefe del piso 1 en ese minuto (2720/6800/11900), +8 % por piso
        objetivo = [2720, 6800, 11900][i] * (1 + 0.08 * (m["id"] - 1))
        base_v = DEF_JEFES[jk]["vida"] if jk in DEF_JEFES else enemigos[jk]["vida"]
        vm = round(objetivo / base_v, 2)
        jefes.append({"minuto": 10 * (i + 1), "tipo": jk, "vida_mult": vm, "escolta": [clave(ELITES[m["id"]][0])] * (i + 1), "final": i == 2})
    pisos.append({"id": m["id"], "nombre": m["nombre"], "pisos_originales": m["pisos"], "tema": m["tema"], "musica": m["musica"],
                  "ambiente": m["ambiente"], "vida_mult": 1.0 + 0.1 * max(0, m["id"] - 8), "roster": roster, "elites": [clave(e) for e in ELITES[m["id"]]],
                  "oleadas": None if m["id"] == 1 else oleadas, "jefes": jefes})

for jk, d in DEF_JEFES.items():
    e = {"id": d["id"], "vida": d["vida"], "velocidad": d["velocidad"], "empuje": 0.0, "vuela": False, "ia": "jefe_fases", "tipo": 5,
         "restos": 24, "tipo_restos": 1, "sonidos_muerte": ["SE_Dead_Flesh5"], "efecto_muerte": "EF_Dead_Blood", "tam": d["tam"],
         "patrones": d["patrones"]}
    if "hoja" in d:
        e["hoja"] = d["hoja"]; e["anims"] = d["anims"]
        src = os.path.join(EX, "jefes", d["hoja"]); dst = os.path.join(REPO, "assets/jefes", d["hoja"])
        os.makedirs(dst, exist_ok=True)
        meta = json.load(open(os.path.join(src, "meta.json")))
        meta["anims"] = {a: v for a, v in meta["anims"].items() if a in d["anims"].values()}
        json.dump(meta, open(os.path.join(dst, "meta.json"), "w"), indent=1)
        for a in meta["anims"]:
            shutil.copy(os.path.join(src, a + ".png"), os.path.join(dst, a + ".png"))
    elif d.get("retrato"):
        # retrato completo del jefe original (textures/bossicons)
        dst = os.path.join(REPO, "assets/enemigos", jk); os.makedirs(dst, exist_ok=True)
        shutil.copy(os.path.join(EX, "res/textures/bossicons/%d.png" % d["id"]), os.path.join(dst, "0.png"))
    elif "sprite" in d:
        # sprite completo del jefe original (texturas BossN_*)
        dst = os.path.join(REPO, "assets/enemigos", jk); os.makedirs(dst, exist_ok=True)
        shutil.copy(os.path.join(EX, "jefes_tex", d["sprite"] + ".png"), os.path.join(dst, "0.png"))
    else:
        e["icono"] = True
        copiar_icono(d["id"], jk)
    enemigos[jk] = e
# el Segador: aparece si el jefe final sigue vivo pasado el tiempo; no se le puede matar
enemigos["segador"] = {"id": 509901, "vida": 99999999, "velocidad": 3.2, "empuje": 0.0, "vuela": True, "ia": "segador", "tipo": 5,
                       "restos": 0, "tipo_restos": 1, "sonidos_muerte": ["SE_Dead_Flesh"], "efecto_muerte": "", "tam": 2.4, "icono": True}
copiar_icono(509901, "segador")

json.dump(enemigos, open(os.path.join(REPO, "data/enemigos.json"), "w"), ensure_ascii=False, indent=1)
json.dump(pisos, open(os.path.join(REPO, "data/pisos.json"), "w"), ensure_ascii=False, indent=1)

# biomas: suelo + decoración
B = os.path.join(EX, "biomas")
T2 = os.path.join(EX, "jefes_tex2")
BIOMAS = {
    "bosque_rojo": (os.path.join(T2, "T16_Tile0"), [os.path.join(T2, "T16_D3_%d_0" % i) for i in (1, 2, 3)] + [os.path.join(T2, n) for n in ["T3_D1_1", "T3_D1_2", "T3_D1_3", "T3_D2_1", "T3_D2_2", "T3_D2_11"]]),
    "cripta": ("T0_Tile0_Base", ["T0_D1_1", "T0_D1_2", "T0_D1_3", "T0_D2_1", "T0_D2_2", "T0_D2_3", "T0_D3_0", "T0_D3_1", "T0_D3_2", "T0_D3_3", "T0_D2_H1", "T0_D2_H2"]),
    "cripta_honda": ("T18_Tile0_Base", ["T0_D1_1", "T0_D1_2", "T0_D2_1", "T0_D2_2", "T0_D3_1", "T0_D3_2", "T0_D2_H1", "T0_D2_H2", "T18_D3_1", "T18_D3_2"]),
    "ruinas": ("T6_Tile0", ["T6_D1_1", "T6_D1_2", "T6_D1_3", "T6_D3_1_Full", "T6_D3_2_Full", "T6_D3_1_Null", "T22_D1_1", "T22_D1_2", "T22_D3_1_Full", "T22_D3_2_Full"]),
    "ruinas_cristal": ("T22_Tile0", ["T22_D1_1", "T22_D1_2", "T22_D3_1_Full", "T22_D3_2_Full", "T6_D3_1_Full", "T6_D3_2_Full", "T6_D1_2"]),
    "templo": ("T8_Tile0_Fill", ["T8_D1_1", "T8_D1_2", "T8_D2_1", "T8_D2_2", "T8_D3_0", "T8_D3_1", "T8_Ornament_1", "T8_Ornament_3", "T8_Ornament_4", "T9_D2_1", "T9_D3_1", "T9_Ornament_3"]),
    "templo_azul": ("T9_Tile0_Fill", ["T9_D2_1", "T9_D3_1", "T9_Ornament_3", "T8_D1_1", "T8_D2_1", "T8_Ornament_1", "T8_Ornament_4"]),
    "abismo": ("T12_Tile0_Fill", ["T12_D2_1", "T12_D2_2", "T12_D2_3", "T12_Ornament_2", "T12_Ornament_3", "T12_Ornament_6", "T12_Ornament_8", "T12_Ornament_10", "T11_SO1_1", "T11_SO1_2", "T11_D1_1_H"]),
    "abismo_hondo": ("T11_Tile0_H", ["T11_SO1_1", "T11_SO1_2", "T11_D1_1_H", "T12_D2_1", "T12_D2_2", "T12_Ornament_3", "T12_Ornament_8"]),
}
for t, (suelo, deco) in BIOMAS.items():
    dst = os.path.join(REPO, "assets/mapa", t)
    os.makedirs(os.path.join(dst, "deco"), exist_ok=True)
    shutil.copy(os.path.join(B, suelo + ".png"), os.path.join(dst, "suelo.png"))
    for n in deco:
        if os.path.exists(os.path.join(B, n + ".png")):
            shutil.copy(os.path.join(B, n + ".png"), os.path.join(dst, "deco", os.path.basename(n) + ".png"))
    json.dump(sorted(f[:-4] for f in os.listdir(os.path.join(dst, "deco")) if f.endswith(".png")), open(os.path.join(dst, "deco.json"), "w"))
print("enemigos nuevos", nuevos, "mapas", len(pisos))
for p in pisos:
    print(p["id"], p["nombre"], p["roster"])
