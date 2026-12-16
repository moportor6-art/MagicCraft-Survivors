"""0.17: laboratorio (ResearchConfig) y bonos de grupo de reliquias (RelicGroupConfig).
Uso: python3 -I tools/datos_17.py <extract> <repo>"""
import json, os, sys, re

EX, REPO = sys.argv[1], sys.argv[2]
L = lambda n: json.load(open(os.path.join(EX, "configs", n + ".txt"), encoding="utf-8-sig"))
def limpio(t): return re.sub(r"<[^>]+>", "", str(t) if t else "").replace("\\n", "\n").replace("\\", "\n").strip()
TR = {x["id"]: x for x in L("TextConfig_Research")}
TG = {x["id"]: x for x in L("TextConfig_RelicGroup")}
es = lambda T, i: limpio((T.get(i) or {}).get("spanish_spain"))

# investigación -> efecto en el survivor (texto adaptado donde el original habla de salas, llaves o atajos)
EF = {
    11: ("manantial", "Durante la partida pueden aparecer manantiales que restauran el int1% de la vida."),
    12: ("manantial", "Los manantiales restauran el int1% de la vida."),
    21: ("enciclopedia", "El Grimorio muestra la vida, velocidad y descripción completas de todo lo que descubres."),
    31: ("pociones", None), 32: ("pociones", None), 33: ("pociones", None),
    41: ("tienda", "El mercader renueva su surtido gratis int1 veces por visita."), 42: ("tienda", None), 43: ("tienda", None), 44: ("tienda", None),
    51: ("reforja", "Reciclar hechizos en el mercader es gratis las primeras int1 veces de cada partida."),
    52: ("reforja", "Reciclar hechizos en el mercader es gratis las primeras int1 veces de cada partida."),
    61: ("llavero", "Empiezas cada partida con int1 cofre(s) (en el original: llaves)."),
    62: ("llavero", "Empiezas cada partida con int1 cofre(s) (en el original: llaves)."),
    63: ("llavero", "Empiezas cada partida con int1 cofre(s) (en el original: llaves)."),
    64: ("monitor", "El menú de pausa muestra el daño que ha hecho cada hechizo en la partida."),
    65: ("disipar", "Botón en el menú de pausa para devolver todas tus invocaciones."),
    111: ("bayas", "En los pisos 1 y 2 pueden aparecer arbustos de bayas que curan int1 PS al tocarlos."),
    121: ("caja_fuerte", "En los pisos 3 y 4 pueden aparecer cajas fuertes con monedas."),
    131: ("lenguas", "En los pisos 5 y 6 pueden aparecer racimos de lenguas carroñeras que dan una poción."),
    141: ("reciclador", "Desde el piso 7 puede aparecer el Reciclador, que compra y recicla tus hechizos."),
    221: ("atajo", "Empiezas las partidas de los pisos 1 a 3 con 2 mejoras (en el original: atajo de piso)."),
    321: ("atajo", "Empiezas las partidas de los pisos 4 a 6 con 2 mejoras (en el original: atajo de piso)."),
    411: ("atajo", "Empiezas las partidas de los pisos 7 a 10 con 2 mejoras (en el original: atajo de piso)."),
    311: ("intercambio", "Permite cambiar 60 diamantes por 1 núcleo del caos en el laboratorio."),
}
ATAJO = {221: [1, 2, 3], 321: [4, 5, 6], 411: [7, 8, 9, 10]}
inv = []
for r in L("ResearchConfig"):
    if r["id"] not in EF:
        continue
    ef, txt = EF[r["id"]]
    nombre = ""
    desc = ""
    for k, x in TR.items():
        if k % 100000 == r["id"] and str(k).startswith("90"):
            nombre = limpio(x.get("spanish_spain"))
        if k % 100000 == r["id"] and str(k).startswith("91"):
            desc = limpio(x.get("spanish_spain"))
    inv.append({"id": r["id"], "previo": r["preResearchID"], "efecto": ef, "int1": r["int1"], "coste": r["cost"] * 8,
                "nombre": nombre or "Investigación %d" % r["id"], "desc": txt or desc, "pisos": ATAJO.get(r["id"], [])})
json.dump(inv, open(os.path.join(REPO, "data/laboratorio.json"), "w"), ensure_ascii=False, indent=1)

GR = {1: "escudo_extra", 2: "vida", 3: "pm", 4: "invencible", 5: "oro_toque"}
TXT_G = {1: "Ganas un int1% más de escudo.", 4: "Al aparecer cada jefe eres invencible durante int1 segundos.",
         5: "Los enemigos normales que te tocan se convierten en int1 moneda(s) (no élites ni jefes)."}
grupos = []
for g in L("RelicGroupConfig"):
    nm = ""; ds = ""
    for k, x in TG.items():
        if k % 1000 == g["id"]:
            t = limpio(x.get("spanish_spain"))
            if not nm:
                nm = t
            elif not ds:
                ds = t
    grupos.append({"id": g["id"], "efecto": GR[g["abilityType"]], "items": g["items"], "int1": g["int1"]["value"],
                   "nombre": nm, "desc": TXT_G.get(g["id"]) or ds})
json.dump(grupos, open(os.path.join(REPO, "data/grupos_reliquias.json"), "w"), ensure_ascii=False, indent=1)
print("investigaciones", len(inv), "coste total", sum(x["coste"] for x in inv), "grupos", [(g["nombre"], g["items"]) for g in grupos])

# reliquia 11 (Botas de caballero), necesaria para el Conjunto de caballero: inmunidad a las maldiciones de movimiento
R = json.load(open(os.path.join(REPO, "data/reliquias.json")))
if not any(r["id"] == 11 for r in R):
    RC = {r["id"]: r for r in L("RelicConfig")}
    R.append({"id": 11, "efecto": "botas", "max": 1, "rareza": RC[11]["dropType"], "int1": [0, 0], "int2": [0, 0], "int3": [0, 0], "float1": [0, 0], "float2": [0, 0],
              "icono": "11", "nombre": "Botas de caballero", "desc": "Inmunidad a las maldiciones que frenan o desvían tu movimiento (Atrofia muscular, Fricción nula, Espacio-tiempo inestable y Reloj antiguo).", "precio": RC[11]["priceCoin"]})
    json.dump(R, open(os.path.join(REPO, "data/reliquias.json"), "w"), ensure_ascii=False, indent=1)
