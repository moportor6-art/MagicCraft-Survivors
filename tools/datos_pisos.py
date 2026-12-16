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
ya = {v["id"]: k for k, v in enemigos.items()}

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
    # id, nombre, pisos del original, suelo, tinte, deco, música, vida de referencia
    {"id": 1, "nombre": "Bosque de setas", "pisos": [1, 2], "tema": "bosque", "vida_ref": 0, "musica": "BGM_Chapter1", "ambiente": "Ambient_T3"},
    {"id": 2, "nombre": "Cripta de huesos", "pisos": [3, 4], "tema": "cripta", "vida_ref": 55, "musica": "BGM_Chapter2", "ambiente": "Ambient_T5"},
    {"id": 3, "nombre": "Ruinas carmesí", "pisos": [5, 6], "tema": "ruinas", "vida_ref": 64, "musica": "BGM_Chapter3", "ambiente": "Ambient_T6"},
    {"id": 4, "nombre": "Templo de las runas", "pisos": [7, 8], "tema": "templo", "vida_ref": 74, "musica": "BGM_Chapter4", "ambiente": "Ambient_T8"},
    {"id": 5, "nombre": "Abismo de coral", "pisos": [6, 7, 8], "tema": "abismo", "vida_ref": 80, "musica": "BGM_Chapter5", "ambiente": "Ambient_T8"},
]
ELITES = {1: [300201, 300501], 2: [300302, 300301], 3: [300701, 300401], 4: [300801, 300901], 5: [301101, 300601]}
# jefes: "j_*" con sus fases; los de hoja salen del Spine original pre-renderizado
JEFES = {
    1: [("jefe1", 1.6), ("jefe1", 4.0), ("jefe1", 7.0)],
    2: [("j_ojo", 1.0), ("j_gusano", 1.0), ("j_mago", 1.0)],
    3: [("j_sombra", 1.0), ("j_mago", 1.25), ("j_gusano", 1.6)],
    4: [("j_gusano", 1.3), ("j_mago", 1.6), ("j_buzo", 1.0)],
    5: [("j_coral", 1.0), ("j_buzo", 1.4), ("j_abismo", 1.0)],
}
DEF_JEFES = {
    # clave: id original, vida base, velocidad, tam, hoja (Spine) o icono, patrones por fase
    "j_ojo": {"id": 300302, "vida": 2600, "velocidad": 2.4, "tam": 3.0, "patrones": ["anillo", "abanico", "espiral"]},
    "j_sombra": {"id": 300701, "vida": 4200, "velocidad": 2.8, "tam": 3.0, "patrones": ["embestida", "abanico", "invocar"]},
    "j_gusano": {"id": 500401, "vida": 6000, "velocidad": 1.6, "tam": 5.5, "hoja": "Boss9", "anims": {"idle": "Body_Idle", "ataque": "Body_Beat"}, "patrones": ["lluvia", "anillo", "invocar"]},
    "j_mago": {"id": 501501, "vida": 7000, "velocidad": 2.5, "tam": 3.4, "hoja": "Boss15", "anims": {"idle": "Idle", "mover": "Move", "ataque": "Attack_1"}, "patrones": ["abanico", "espiral", "teleporte"]},
    "j_buzo": {"id": 501301, "vida": 14000, "velocidad": 3.0, "tam": 3.6, "hoja": "Boss13_2", "anims": {"idle": "idle", "ataque": "bump_1"}, "patrones": ["embestida", "lluvia", "espiral"]},
    "j_coral": {"id": 301201, "vida": 12000, "velocidad": 3.2, "tam": 3.4, "sprite": "Boss6_Head", "patrones": ["abanico", "embestida", "anillo"]},
    "j_abismo": {"id": 301001, "vida": 26000, "velocidad": 2.6, "tam": 4.4, "sprite": "Boss5_Head", "patrones": ["espiral", "invocar", "lluvia", "teleporte"]},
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
    elif m["id"] == 5:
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
    for i, (jk, vm) in enumerate(JEFES[m["id"]] if m["id"] > 1 else []):
        # misma vida que el jefe del piso 1 en ese minuto (2720/6800/11900), +15 % por mapa
        objetivo = [2720, 6800, 11900][i] * (1 + 0.15 * (m["id"] - 1))
        vm = round(objetivo / DEF_JEFES[jk]["vida"], 2)
        jefes.append({"minuto": 10 * (i + 1), "tipo": jk, "vida_mult": vm, "escolta": [clave(ELITES[m["id"]][0])] * (i + 1), "final": i == 2})
    pisos.append({"id": m["id"], "nombre": m["nombre"], "pisos_originales": m["pisos"], "tema": m["tema"], "musica": m["musica"],
                  "ambiente": m["ambiente"], "vida_mult": 1.4 if m["id"] == 5 else 1.0, "roster": roster, "elites": [clave(e) for e in ELITES[m["id"]]],
                  "oleadas": None if m["id"] == 1 else oleadas, "jefes": None if m["id"] == 1 else jefes})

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
BIOMAS = {
    "cripta": ("T0_Tile0_Base", ["T0_D1_1", "T0_D1_2", "T0_D1_3", "T0_D2_1", "T0_D2_2", "T0_D2_3", "T0_D3_0", "T0_D3_1", "T0_D3_2", "T0_D3_3", "T0_D2_H1", "T0_D2_H2"]),
    "ruinas": ("T6_Tile0", ["T6_D1_1", "T6_D1_2", "T6_D1_3", "T6_D3_1_Full", "T6_D3_2_Full", "T6_D3_1_Null", "T22_D1_1", "T22_D1_2", "T22_D3_1_Full", "T22_D3_2_Full"]),
    "templo": ("T8_Tile0_Fill", ["T8_D1_1", "T8_D1_2", "T8_D2_1", "T8_D2_2", "T8_D3_0", "T8_D3_1", "T8_Ornament_1", "T8_Ornament_3", "T8_Ornament_4", "T9_D2_1", "T9_D3_1", "T9_Ornament_3"]),
    "abismo": ("T12_Tile0_Fill", ["T12_D2_1", "T12_D2_2", "T12_D2_3", "T12_Ornament_2", "T12_Ornament_3", "T12_Ornament_6", "T12_Ornament_8", "T12_Ornament_10", "T11_SO1_1", "T11_SO1_2", "T11_D1_1_H"]),
}
for t, (suelo, deco) in BIOMAS.items():
    dst = os.path.join(REPO, "assets/mapa", t)
    os.makedirs(os.path.join(dst, "deco"), exist_ok=True)
    shutil.copy(os.path.join(B, suelo + ".png"), os.path.join(dst, "suelo.png"))
    for n in deco:
        shutil.copy(os.path.join(B, n + ".png"), os.path.join(dst, "deco", n + ".png"))
print("enemigos nuevos", nuevos, "mapas", len(pisos))
for p in pisos:
    print(p["id"], p["nombre"], p["roster"])
