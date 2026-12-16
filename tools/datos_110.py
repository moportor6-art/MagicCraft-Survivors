"""1.1: cinemáticas. Cada cinemática junta diálogos del original (HardDialogueConfig + TextConfig_Story) con su puesta en escena
(bioma de fondo, música, quién sale a cada lado) y el momento en que salta. Los momentos salen de los scripts del original
(Story1-4, GuideMgr, Boss9/10/13, Boss99, Story_*FinishBackCamp, Story_EndlessCamp...); el orden por piso es una reconstrucción.
Uso: python3 -I tools/datos_110.py <extract> <repo>"""
import json, os, sys, re, shutil

EX, REPO = sys.argv[1], sys.argv[2]
L = lambda n: json.load(open(os.path.join(EX, "configs", n + ".txt"), encoding="utf-8-sig"))
def limpio(t): return re.sub(r"<[^>]+>", "", str(t) if t else "").replace("\\n", "\n").strip()
TS = {x["id"]: x for x in L("TextConfig_Story")}
TG = {x["id"]: x for x in L("TextConfig")}
es = lambda T, i: limpio((T.get(i) or {}).get("spanish_spain") or (T.get(i) or {}).get("english"))
NOMBRE = {100: 1005010, 101: 1005011, 200: 1005020, 201: 1005021, 301: 1005031, 401: 1005041, 501: 1005051, 601: 1005061,
          701: 1005071, 801: 1005081, 901: 1005091, 9901: 1005002, 9902: 1005002, 9903: 1005002, 9991: 1005911, 9992: 1005902,
          9993: 1005903, 9999: 1005003}
HD = {h["id"]: h for h in L("HardDialogueConfig")}
RET = os.path.join(REPO, "assets/npc/retratos")
# el productor no tiene retrato de diálogo: su icono de jefe
if not os.path.exists(os.path.join(RET, "9999.png")):
    shutil.copy(os.path.join(EX, "res/textures/bossicons/509901.png"), os.path.join(RET, "9999.png"))
JUGADOR = {10001, 10002}


def lineas(ids):
    out = []
    for i in ids:
        h = HD.get(i)
        if not h:
            continue
        for p, t in zip(h["portraits"] or [], h["textIDs"] or []):
            tx = es(TS, t)
            if not tx:
                continue
            p = int(p)
            r = p if os.path.exists(os.path.join(RET, "%d.png" % p)) else 10001
            out.append({"r": r, "n": es(TG, NOMBRE.get(p, 1005901)) or "Tú", "t": tx, "lado": "izq" if p in JUGADOR else "der"})
    return out


# id, título, cuándo salta, diálogos, bioma de fondo, música
C = [
    ("intro", "El héroe elegido", "inicio_primera", [1, 3], "bosque", "BGM_MainMenu"),
    ("campamento", "El campamento", "primera_partida_fin", [5, 6, 7, 8, 9, 10], "bosque", "BGM_MainMenu"),
    ("piso_1", "El bosque de setas", "piso_inicio:1", [103], "bosque", ""),
    ("piso_2", "Más hondo en el bosque", "piso_inicio:2", [104], "bosque_rojo", ""),
    ("piso_3", "La cripta", "piso_inicio:3", [107], "cripta", ""),
    ("piso_4", "La cripta del mago", "piso_inicio:4", [108], "cripta_honda", ""),
    ("piso_5", "Ruinas", "piso_inicio:5", [109], "ruinas", ""),
    ("piso_6", "Ruinas de cristal", "piso_inicio:6", [105, 106], "ruinas_cristal", ""),
    ("piso_7", "El templo", "piso_inicio:7", [102], "templo", ""),
    ("piso_8", "El templo sumergido", "piso_inicio:8", [101], "templo_azul", ""),
    ("piso_9", "El abismo", "piso_inicio:9", [54], "abismo", ""),
    ("piso_10", "El corazón del abismo", "piso_inicio:10", [55], "abismo_hondo", ""),
    ("fin_1", "Lyon", "piso_fin:1", [11, 12, 14], "bosque", "BGM_MainMenu"),
    ("fin_2", "Bella", "piso_fin:2", [15, 16, 20], "bosque_rojo", "BGM_MainMenu"),
    ("fin_3", "Grey escapa del pasaje", "piso_fin:3", [21, 24], "cripta", "BGM_MainMenu"),
    ("fin_4", "Un campamento con vida", "piso_fin:4", [22, 23, 27], "cripta_honda", "BGM_MainMenu"),
    ("fin_5", "Lilian", "piso_fin:5", [36, 37, 38, 39, 40], "ruinas", "BGM_MainMenu"),
    ("fin_6", "La masa de carne", "piso_fin:6", [41, 42, 43], "ruinas_cristal", "BGM_MainMenu"),
    ("fin_7", "Otra esfera", "piso_fin:7", [51, 52, 53], "templo", "BGM_MainMenu"),
    ("fin_8", "Una amenaza", "piso_fin:8", [56, 58], "templo_azul", "BGM_MainMenu"),
    ("fin_9", "Gina", "piso_fin:9", [59, 60, 61, 62, 63, 64, 65, 66], "abismo", "BGM_MainMenu"),
    ("jefe_calamar", "El calamar gigante", "jefe:j_gusano", [304], "", ""),
    ("jefe_cangrejo", "El cangrejo del camión", "jefe:j_cangrejo", [305], "", ""),
    ("jefe_watson", "John Watson", "jefe:j_buzo", [306, 307], "", ""),
    ("jefe_watson_fin", "Volveré a por ti", "jefe_fin:j_buzo", [311], "", ""),
    ("rey_demonio", "El Rey demonio", "jefe:j_devorador_final", [55], "", ""),
    ("final", "El Rey demonio ha caído", "final", [67, 68, 69, 70, 71, 72, 73, 74], "abismo_hondo", "BGM_MainMenu"),
    ("productor", "El productor", "jefe:j_productor", [3400], "", ""),
    ("productor_fin", "Debería comprar el juego", "jefe_fin:j_productor", [3501], "", ""),
    ("sin_fin", "Más allá del abismo", "sin_fin", [9100], "abismo_hondo", ""),
]
out = []
for cid, titulo, cuando, ids, tema, musica in C:
    ls = lineas(ids)
    if ls:
        out.append({"id": cid, "titulo": titulo, "cuando": cuando, "tema": tema, "musica": musica, "lineas": ls})
json.dump(out, open(os.path.join(REPO, "data/cinematicas.json"), "w"), ensure_ascii=False, indent=1)
print(len(out), "cinemáticas,", sum(len(c["lineas"]) for c in out), "líneas")
