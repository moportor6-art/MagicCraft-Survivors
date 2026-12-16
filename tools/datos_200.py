"""2.0: lo que faltaba del original tras la auditoría.
- 13 reliquias (salas, puertas, llaves y habilidades activas) adaptadas al survivor y al modo clásico.
- 4 pociones de puertas y llaves, y 15 maldiciones.
- Llaves (recurso del original) y logros nuevos de los modos y del contenido extra.
- Limpieza del Grimorio (variantes que no salen nunca).
Uso: python3 -I tools/datos_200.py <extract> <repo>   (después de datos_120.py)"""
import json, os, sys, re, shutil

EX, REPO = sys.argv[1], sys.argv[2]
L = lambda n: json.load(open(os.path.join(EX, "configs", n + ".txt"), encoding="utf-8-sig"))
D = lambda n: json.load(open(os.path.join(REPO, "data", n + ".json"), encoding="utf-8"))
G = lambda n, x: json.dump(x, open(os.path.join(REPO, "data", n + ".json"), "w"), ensure_ascii=False, indent=1)
def limpio(t): return re.sub(r"<[^>]+>", "", str(t) if t else "").replace("\\n", "\n").replace("\\", "\n").strip()
TR = {x["id"]: x for x in L("TextConfig_Relic")}
TP = {x["id"]: x for x in L("TextConfig_Potion")}
TC = {x["id"]: x for x in L("TextConfig_Curse")}
es = lambda T, i: limpio((T.get(i) or {}).get("spanish_spain"))
v2 = lambda r, k: [r[k]["value"], r[k]["valueUpgrade"]] if isinstance(r.get(k), dict) else [0, 0]
def cp(src, dst):
    if os.path.exists(src):
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.copy(src, dst)

# --- reliquias (texto propio donde el original habla de salas o puertas que el survivor no tiene)
REL = {
    13: ("alas", "Vuelas: las trampas (telarañas, pinchos, pozos, lanzallamas y cintas) no te afectan y vas un 5 % más rápido."),
    28: ("orbe_mercader", "Modo clásico: cada piso tiene una sala especial más (tienda o evento). Resto de modos: el mercader viene 2 veces más por partida."),
    32: ("pipa", "Las habilidades de tu personaje se recargan un 12 % más rápido por nivel."),
    39: ("orejas", "Lanzar hechizos ya no te frena: +10 % de velocidad de movimiento."),
    52: ("perforador", "Tus hechizos atraviesan a 1 enemigo más."),
    59: ("llave_plata", "Abres cofres y salas cerradas sin gastar llaves."),
    62: ("llave_sangre", "Al derrotar a un jefe eliges una reliquia escarlata (de la rareza más alta)."),
    64: ("sombrero", "Modo clásico: cada piso tiene una sala más. Resto de modos: aparecen más eventos y más a menudo."),
    67: ("brujula", "Modo clásico: en cada sala nueva que pisas aparece un cofre o una estatua. Resto de modos: un evento cada 40 s."),
    69: ("llave_reinicio", "Reforja todas tus varitas, hechizos, reliquias, pociones y maldiciones. Después la reliquia desaparece."),
    70: ("pandora", "Modo clásico: al cruzar una puerta se reforjan los int1 primeros hechizos de tu bolsa. Resto de modos: cada 60 s."),
    76: ("refrigerante", "Las habilidades de tu personaje se recargan un int1% más rápido."),
    83: ("ojo_cerradura", None),
}
R = [r for r in D("reliquias") if int(r["id"]) not in REL]
RC = {r["id"]: r for r in L("RelicConfig")}
for rid, (ef, txt) in REL.items():
    r = RC[rid]
    R.append({"id": rid, "efecto": ef, "max": max(1, min(r["maxCount"], 10)), "rareza": r["dropType"], "int1": v2(r, "int1"), "int2": v2(r, "int2"),
              "int3": v2(r, "int3"), "float1": v2(r, "float1"), "float2": v2(r, "float2"), "icono": str(rid), "nombre": es(TR, 4000000 + rid),
              "desc": txt or es(TR, 4100000 + rid), "precio": r["priceCoin"]})
    cp(os.path.join(EX, "res/textures/relicicons/%d.png" % rid), os.path.join(REPO, "assets/iconos/reliquias/%d.png" % rid))
G("reliquias", R)

# --- pociones de puertas y llaves
POC = {7: ("renovacion", "Modo clásico: cambia lo que hay en las salas que aún no visitaste y renueva la tienda. Resto de modos: cambia los eventos cercanos por otros."),
       8: ("cerrajera", "Te da 2 llaves (y en el modo clásico abre la sala cerrada en la que estés)."),
       11: ("levitacion", "¡Levitas! Durante 30 s (o hasta cruzar la siguiente puerta) las trampas no te afectan y vas un 20 % más rápido."),
       26: ("maestro_llaves", None)}
P = [p for p in D("pociones") if int(p["id"]) not in POC]
PC = {p["id"]: p for p in L("PotionConfig")}
for pid, (ef, txt) in POC.items():
    p = PC[pid]
    P.append({"id": pid, "efecto": ef, "precio": p["priceCoin"], "int1": p["int1"], "int2": p["int2"], "float1": p["float1"], "float2": p["float2"],
              "nombre": es(TP, 3000000 + pid), "desc": txt or es(TP, 3100000 + pid)})
    cp(os.path.join(EX, "res/textures/potionicons/%d.png" % pid), os.path.join(REPO, "assets/iconos/pociones/%d.png" % pid))
G("pociones", P)

# --- maldiciones
MAL = {2: ("niebla", "No ves qué hay detrás de las puertas (modo clásico) ni el minimapa."),
       3: ("trampas_fuertes", None),
       10: ("baja_pureza", "Las monedas que recoges valen un 50 % más, pero al acabar ganas un 40 % menos de diamantes."),
       12: ("timidez", "No puedes lanzar hechizos durante float1 s al entrar en una sala (modo clásico) o cuando aparece un jefe."),
       16: ("espinas", "Recibes int1 de daño cada vez que cruzas una puerta (modo clásico) o cada minuto."),
       17: ("cerraduras", None),
       18: ("bolsa_gastada", "Pierdes int1 moneda cada vez que cruzas una puerta (modo clásico) o cada minuto."),
       26: ("equilibrio", "Retroceso: cada hechizo que lanzas te empuja un poco hacia atrás."),
       32: ("afasia", "No puedes leer: las descripciones de las mejoras salen ocultas."),
       34: ("grilletes", "Encadenado a una bola pesada: -25 % de velocidad de movimiento."),
       40: ("apuesta", "Al limpiar una sala (modo clásico) o vencer a un jefe: si recibiste daño, -int1 de vida máxima; si no, +int2."),
       42: ("disipacion", "Al entrar en una sala (modo clásico) o al aparecer un jefe, el maná de todas tus varitas se pone a 0."),
       55: ("degeneracion", "Lanzar hechizos te frena: -20 % de velocidad mientras disparas."),
       58: ("escurridizo", "Cuando caen objetos al suelo, a veces aparece un monstruo escurridizo y se lleva uno."),
       61: ("olvido_llave", "Pierdes todas las llaves y después desaparece esta maldición.")}
M = [m for m in D("maldiciones") if int(m["id"]) not in MAL]
CC = {c["id"]: c for c in L("CurseConfig")}
for cid, (ef, txt) in MAL.items():
    c = CC[cid]
    M.append({"id": cid, "efecto": ef, "max": max(1, min(int(c["count"]), 10)), "rareza": c["dropType"], "int1": v2(c, "int1"), "int2": v2(c, "int2"),
              "float1": v2(c, "float1"), "nombre": es(TC, 2000000 + cid), "desc": txt or es(TC, 2100000 + cid), "sin_fin": bool(c["InEndlessMode"])})
    cp(os.path.join(EX, "res/textures/curseicons/%d.png" % cid), os.path.join(REPO, "assets/iconos/maldiciones/%d.png" % cid))
G("maldiciones", M)

# --- logros nuevos (modos y contenido extra)
LG = [l for l in D("logros") if not str(l["id"]).startswith("x_")]
for i, nombre, desc, tipo, n, premio in [
        ("x_mundo", "El mundo, salvado", "Completa el Mundo completo o el modo clásico", "mundos", 1, 200),
        ("x_productor", "Debería comprar el juego", "Derrota al Productor en Pesadilla", "productor", 1, 300),
        ("x_sf10", "Sin Fin: oleada 10", "Llega a la oleada 10 de Sin Fin", "sin_fin", 10, 60),
        ("x_sf25", "Sin Fin: oleada 25", "Llega a la oleada 25 de Sin Fin", "sin_fin", 25, 150),
        ("x_legion", "Contra la legión", "Gana el piso extra Legión mecánica", "ganar_mapa", 11, 200),
        ("x_cines", "Espectador", "Ve 20 cinemáticas", "cines", 20, 40),
        ("x_aspecto", "Cambio de look", "Equipa un aspecto de colaboración", "aspectos", 1, 20),
        ("x_llaves", "Llavero", "Usa 10 llaves", "llaves_usadas", 10, 40)]:
    LG.append({"id": i, "nombre": nombre, "desc": desc, "tipo": tipo, "n": n, "premio": premio})
G("logros", LG)

# --- Grimorio: las variantes de dificultad del caracol no salen nunca
E = D("enemigos")
for k in ["caracol_dificil", "caracol_pesadilla"]:
    E.pop(k, None)
json.dump(E, open(os.path.join(REPO, "data/enemigos.json"), "w"), ensure_ascii=False, indent=1)
print("reliquias", len(R), "pociones", len(P), "maldiciones", len(M), "logros", len(LG))
