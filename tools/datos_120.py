"""1.2: contenido extra del cliente.
- Aspectos de colaboración del mago (piezas *_tv, *_dave, *_LC2, *_lfq, *_qw, *_Nangua, *_maoniang, *_ma del esqueleto Player),
  pre-renderizados con tools/spine/render.mjs en <extract>/aspectos_colab/<id>.
- Punteros de objetivo (Pointer_*), arte de temporada (UICampSkin_*, SO4_*_Close_*, PlayerDeadBackCamp_*, T10_D1_Spring_*).
- El Productor con sus sprites de verdad (Boss99_*).
- Los 5 jefes mecánicos (505001-505601) y el piso extra 11 "Legión mecánica".
- Dave, Raven (Lost Castle 2) y Bancho como visitantes, con sus cinemáticas (HardDialogue 301, 302, 401) y las fases de John Watson (308-310).
Uso: python3 -I tools/datos_120.py <extract> <repo>"""
import json, os, sys, re, shutil

EX, REPO = sys.argv[1], sys.argv[2]
L = lambda n: json.load(open(os.path.join(EX, "configs", n + ".txt"), encoding="utf-8-sig"))
D = lambda n: json.load(open(os.path.join(REPO, "data", n + ".json"), encoding="utf-8"))
G = lambda n, x: json.dump(x, open(os.path.join(REPO, "data", n + ".json"), "w"), ensure_ascii=False, indent=1)
def limpio(t): return re.sub(r"<[^>]+>", "", str(t) if t else "").replace("\\n", "\n").strip()
TU = {x["id"]: x for x in L("TextConfig_Unit")}
TS = {x["id"]: x for x in L("TextConfig_Story")}
TG = {x["id"]: x for x in L("TextConfig")}
es = lambda T, i: limpio((T.get(i) or {}).get("spanish_spain") or (T.get(i) or {}).get("english"))
COL = os.path.join(EX, "colab")
def cp(src, dst):
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    shutil.copy(src, dst)

# --- aspectos de colaboración
ASP = [
    ("dave", "Dave the Diver", "Dave the Diver", "Dave", 400),
    ("lc2", "Raven", "Lost Castle 2", "LC2", 400),
    ("tv", "Cabeza de TV", "TV Man", "TVMan", 300),
    ("tomate", "Tomate", "Tomate", "Tomato", 300),
    ("rana", "Rana", "Rana", "Frog", 300),
    ("calabaza", "Calabaza", "Halloween", "Nangua", 300),
    ("gata", "Gata", "Maoniang", "Maoniang", 300),
    ("caballo", "Caballo", "Año Nuevo lunar", "Origin", 300),
]
aspectos = [{"id": "", "nombre": "Original", "colab": "", "puntero": "Origin", "coste": 0}]
for aid, nombre, colab, puntero, coste in ASP:
    src = os.path.join(EX, "aspectos_colab", aid)
    if not os.path.isdir(src):
        continue
    for f in os.listdir(src):
        cp(os.path.join(src, f), os.path.join(REPO, "assets/aspectos", aid, f))
    aspectos.append({"id": aid, "nombre": nombre, "colab": colab, "puntero": puntero, "coste": coste,
                     "temporada": {"calabaza": "halloween", "caballo": "primavera"}.get(aid, "")})
G("aspectos", aspectos)

# --- punteros de objetivo (y su versión por modo: Normal / Hard / Nightmare)
punteros = []
for f in sorted(os.listdir(COL)):
    m = re.match(r"Pointer_([A-Za-z_]+?)(_Normal|_Hard|_Nightmare)?\.png$", f)
    if not m:
        continue
    cp(os.path.join(COL, f), os.path.join(REPO, "assets/colab/punteros", f))
    if not m.group(2):
        punteros.append(m.group(1))
NOMBRE_P = {"Origin": "Original", "Dave": "Dave the Diver", "LC2": "Lost Castle 2", "TVMan": "TV Man", "Tomato": "Tomate", "Frog": "Rana",
            "Nangua": "Calabaza", "Maoniang": "Gata", "Girl": "Chica", "Reaper": "Segador", "Xueren": "Muñeco de nieve", "WormSnow": "Gusano de nieve",
            "Taptap": "TapTap", "Jojo": "Jojo", "Huang": "Huang", "Haoyou": "Amigo", "NvLiu": "NvLiu", "Xia_nan": "Verano (él)", "Xia_nv": "Verano (ella)", "Xiahe": "Verano"}
G("punteros", [{"id": p, "nombre": NOMBRE_P.get(p, p), "temporada": {"Xueren": "navidad", "WormSnow": "navidad", "Nangua": "halloween",
                "Xia_nan": "verano", "Xia_nv": "verano", "Xiahe": "verano"}.get(p, "")} for p in punteros])

# --- temporada: menú, cofres, pantalla de derrota y decorado de primavera
for f in os.listdir(COL):
    if re.match(r"(UICampSkin_|SO4_[1-4]_Close_|PlayerDeadBackCamp|T10_D1_Spring_|T3_D4_Fruit_Dave)", f):
        cp(os.path.join(COL, f), os.path.join(REPO, "assets/colab/temporada", f))

# --- el Productor con sus sprites (corre con Run1/Run2; Stand, Laugh y Lose para las escenas)
pd = os.path.join(REPO, "assets/enemigos/j_productor")
for i, n in enumerate(["Boss99_Run1", "Boss99_Run2"]):
    cp(os.path.join(COL, n + ".png"), os.path.join(pd, "%d.png" % i))
for n in ["Boss99_Stand", "Boss99_Laugh", "Boss99_Lose", "Boss99_Sit", "Boss99_Ready"]:
    cp(os.path.join(COL, n + ".png"), os.path.join(REPO, "assets/colab/productor", n + ".png"))
cp(os.path.join(COL, "Boss99_Laugh.png"), os.path.join(REPO, "assets/npc/retratos/9999.png"))

# --- los 5 jefes mecánicos (arte: modelo de la galería del original)
E = D("enemigos")
MECA = [("j_tanque", 505001, 9000, 2.4, ["lluvia", "abanico", "anillo"]),
        ("j_horno", 505101, 8000, 3.4, ["embestida", "lluvia", "espiral"]),
        ("j_pionero", 505201, 9500, 3.0, ["anillo", "embestida", "abanico", "espiral"]),
        ("j_matriz", 505401, 11000, 1.6, ["invocar", "espiral", "anillo", "lluvia"]),
        ("j_comandante", 505601, 16000, 2.8, ["invocar", "embestida", "abanico", "lluvia", "espiral", "teleporte"])]
for k, uid, vida, vel, pat in MECA:
    E[k] = {"id": uid, "vida": vida, "velocidad": vel, "empuje": 0.0, "vuela": False, "ia": "jefe_fases", "tipo": 5, "restos": 24, "tipo_restos": 2,
            "sonidos_muerte": ["SE_Dead_Flesh5"], "efecto_muerte": "EF_Dead_Blood", "tam": 3.6 if k != "j_comandante" else 4.4, "patrones": pat,
            "nombre": es(TU, 12000000 + uid), "desc": es(TU, 13000000 + uid), "mecanico": True}
    cp(os.path.join(EX, "res/textures/unitmodels/%d.png" % uid), os.path.join(REPO, "assets/enemigos", k, "0.png"))
json.dump(E, open(os.path.join(REPO, "data/enemigos.json"), "w"), ensure_ascii=False, indent=1)

# --- piso extra 11: Legión mecánica (se desbloquea al ganar el piso 10; no entra en Mundo completo ni en el clásico)
P = D("pisos")
P = [p for p in P if int(p["id"]) <= 10]
p11 = json.loads(json.dumps(P[9]))
p11.update({"id": 11, "nombre": "Legión mecánica", "pisos_originales": [], "tema": "ruinas_cristal", "musica": "BGM_Chapter5", "vida_mult": 1.35, "extra": True,
            "jefes": [{"minuto": 6, "tipo": "j_horno", "vida_mult": 0.3, "escolta": [], "final": False, "ajuste_10": True},
                      {"minuto": 12, "tipo": "j_tanque", "vida_mult": 0.5, "escolta": ["u300601"], "final": False},
                      {"minuto": 18, "tipo": "j_pionero", "vida_mult": 1.0, "escolta": ["u300601"], "final": False},
                      {"minuto": 24, "tipo": "j_matriz", "vida_mult": 1.3, "escolta": ["u300601", "u300601"], "final": False},
                      {"minuto": 30, "tipo": "j_comandante", "vida_mult": 2.4, "escolta": ["u300601", "u300601", "u300601"], "final": True}]})
P.append(p11)
G("pisos", P)

# --- visitantes de las colaboraciones
N = [n for n in D("npc") if int(n["id"]) not in (9992, 9993)]
for n in N:
    if int(n["id"]) == 801:
        n.update({"regalo": "sushi", "desc_regalo": "Su sushi te cura la mitad de la vida y da +10 % de daño."})
def frases(p):
    return [limpio((TS.get(t) or {}).get("spanish_spain")) for h in L("HardDialogueConfig") for pp, t in zip(h["portraits"] or [], h["textIDs"] or []) if pp == p][:20]
N.append({"id": 9992, "nombre": es(TG, 1005902) or "Dave", "regalo": "pesca", "desc_regalo": "Comparte su pesca: 40 monedas y una poción.", "frases": frases(9992), "colab": "Dave the Diver"})
N.append({"id": 9993, "nombre": es(TG, 1005903) or "Raven", "regalo": "hechizos", "desc_regalo": "Te enseña 2 hechizos para tu bolsa.", "frases": frases(9993), "colab": "Lost Castle 2"})
G("npc", N)

# --- cinemáticas nuevas (se añaden a las de la 1.1)
JUG = {10001, 10002}
HD = {h["id"]: h for h in L("HardDialogueConfig")}
NOMBRE = {801: 1005081, 9901: 1005002, 9902: 1005002, 9903: 1005002, 9992: 1005902, 9993: 1005903, 9999: 1005003}
def lineas(ids):
    out = []
    for i in ids:
        h = HD[i]
        for p, t in zip(h["portraits"] or [], h["textIDs"] or []):
            tx = limpio((TS.get(t) or {}).get("spanish_spain"))
            if tx:
                r = p if os.path.exists(os.path.join(REPO, "assets/npc/retratos/%d.png" % p)) else 10001
                out.append({"r": r, "n": es(TG, NOMBRE.get(p, 1005901)) if p not in JUG else "Tú", "t": tx, "lado": "izq" if p in JUG else "der"})
    return out
C = [c for c in D("cinematicas") if c["id"] not in ("dave", "bancho", "raven", "watson_2", "watson_3", "watson_4")]
C += [{"id": "dave", "titulo": "Dave, el buceador", "cuando": "npc:9992", "tema": "", "musica": "", "lineas": lineas([301])},
      {"id": "bancho", "titulo": "El restaurante de sushi", "cuando": "npc:801", "tema": "", "musica": "", "lineas": lineas([302])},
      {"id": "raven", "titulo": "Raven, de Riyado", "cuando": "npc:9993", "tema": "", "musica": "", "lineas": lineas([401])},
      {"id": "watson_2", "titulo": "Armadura Sea Blue", "cuando": "jefe_fase:j_buzo:1", "tema": "", "musica": "", "lineas": lineas([308])},
      {"id": "watson_3", "titulo": "Submarino Dekken-9", "cuando": "jefe_fase:j_buzo:2", "tema": "", "musica": "", "lineas": lineas([309, 310])}]
G("cinematicas", C)
print("aspectos", len(aspectos), "punteros", len(punteros), "npc", len(N), "cinematicas", len(C))

# --- los jefes mecánicos también salen en Sin Fin (etapas 5 y 6)
SF = D("sin_fin")
for k in ["j_tanque", "j_horno", "j_pionero", "j_matriz", "j_comandante"]:
    if k not in SF["jefes"][2]:
        SF["jefes"][2].append(k)
G("sin_fin", SF)
