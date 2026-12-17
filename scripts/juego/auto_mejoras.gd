extends RefCounted
## 2.1.12: elegir las mejoras solo (subida de nivel y cofres) según el personaje que llevas.
## Cada personaje tiene un perfil con los hechizos, tipos y recompensas que mejor le van (su varita y su reliquia
## del original lo dicen: el invocador quiere invocaciones, la Segadora quemadura y veneno, Bing flechas...).
## Puntúa cada opción con:
##  - subir de nivel un hechizo que ya llevas (lo más fuerte en un survivor),
##  - hechizos de la lista del perfil y del tipo que le va,
##  - si hay hueco libre en las varitas (si no, el hechizo iría a la bolsa) o una ranura nueva cuando no lo hay,
##  - reliquias según rareza, varitas y pociones según el perfil, y curarte si vas mal de vida.
## Sin class_name (se carga con preload).

## perfil: nombre, tipos (peso por tipo de hechizo), familias preferidas y extras
const PERFILES := {
	1: {"nombre": "Equilibrado", "tipos": {"proyectil": 1.2, "modificador": 1.0, "invocacion": 0.6, "pasivo": 0.8},
		"familias": [1001, 1002, 1003, 3001, 3002, 3102, 3106, 3010]},
	2: {"nombre": "Área (túnica de mago)", "tipos": {"proyectil": 1.2, "modificador": 1.0, "invocacion": 0.5, "pasivo": 0.8},
		"familias": [1008, 1015, 1013, 1018, 1007, 1027, 1012, 4010, 3107, 3102]},
	3: {"nombre": "Invocador", "tipos": {"proyectil": 0.6, "modificador": 0.9, "invocacion": 2.2, "pasivo": 0.9},
		"familias": [2001, 2002, 2003, 2004, 2005, 2006, 2007, 3115, 3120, 3103, 3127]},
	4: {"nombre": "Lanzador rápido", "tipos": {"proyectil": 1.2, "modificador": 1.2, "invocacion": 0.5, "pasivo": 0.8},
		"familias": [1016, 1011, 1001, 3106, 3101, 3001, 3104, 3002]},
	5: {"nombre": "Alma (más varitas)", "tipos": {"proyectil": 1.2, "modificador": 0.9, "invocacion": 0.8, "pasivo": 0.9},
		"familias": [4005, 1003, 1006, 3010, 3011], "varita": 2.5},
	6: {"nombre": "Combate cuerpo a cuerpo", "tipos": {"proyectil": 1.2, "modificador": 1.0, "invocacion": 0.5, "pasivo": 0.8},
		"familias": [1021, 1023, 1022, 4025, 4010, 3102, 3108]},
	7: {"nombre": "Espadas voladoras (Bi'an)", "tipos": {"proyectil": 1.2, "modificador": 1.0, "invocacion": 0.6, "pasivo": 0.9},
		"familias": [4019, 1023, 1022, 3009, 3117, 3102]},
	8: {"nombre": "Quemadura y veneno (Segadora)", "tipos": {"proyectil": 1.0, "modificador": 1.3, "invocacion": 0.6, "pasivo": 0.8},
		"familias": [3111, 3005, 1025, 1033, 2002, 1006, 3103]},
	9: {"nombre": "Flechas (Bing)", "tipos": {"proyectil": 1.3, "modificador": 1.1, "invocacion": 0.4, "pasivo": 0.8},
		"familias": [1028, 1026, 3006, 3002, 3010, 3114]},
	10: {"nombre": "Alquimia y pociones", "tipos": {"proyectil": 1.0, "modificador": 1.0, "invocacion": 0.7, "pasivo": 0.9},
		"familias": [1033, 1024, 3005, 3004, 3103], "pocion": 2.5},
	11: {"nombre": "Disparo triple (Dave)", "tipos": {"proyectil": 1.3, "modificador": 1.1, "invocacion": 0.4, "pasivo": 0.8},
		"familias": [1031, 4024, 3002, 3012, 3003]},
	12: {"nombre": "Runas y reliquias", "tipos": {"proyectil": 1.1, "modificador": 1.0, "invocacion": 0.6, "pasivo": 1.0},
		"familias": [4013, 4025, 4026, 4027, 4008, 3102], "reliquia": 1.6},
}

static func perfil(pj: int = -1) -> Dictionary:
	return PERFILES.get(pj if pj > 0 else Datos.personaje_id, PERFILES[1])

static func activo() -> bool:
	return bool(Opciones.v.get("auto_mejoras", false))

## La mejor opción de la lista (y su puntuación, para las pruebas)
static func elegir(partida: Node, opciones: Array) -> Dictionary:
	var mejor: Dictionary = {}
	var pm := -INF
	for o in opciones:
		var p := puntuar(partida, o)
		if p > pm:
			pm = p
			mejor = o
	return mejor

## 2.1.18: lo bueno que es un hechizo para el personaje (para montar los de la bolsa al tener huecos nuevos)
static func valor_hechizo(id: int) -> float:
	var h: Dictionary = Datos.hechizos.get(id, {})
	if h.is_empty():
		return 0.0
	var pf := perfil()
	var s := float(pf.tipos.get(str(h.get("tipo", "proyectil")), 0.8)) + 0.4 * float(h.get("level", 1))
	if int(h.familia) in pf.familias:
		s += 2.0
	return s

static func puntuar(partida: Node, o: Dictionary) -> float:
	var pf := perfil()
	var j = partida.jugador
	var vida: float = j.vida / maxf(1.0, j.vida_max)
	var hueco := false
	for v in partida.varitas:
		if v.huecos() > 0:
			hueco = true
	match str(o.get("tipo", "")):
		"hechizo":
			var h: Dictionary = Datos.hechizos.get(int(o.id), {})
			if h.is_empty():
				return 0.0
			var fam := int(h.familia)
			var tipo := str(h.get("tipo", "proyectil"))
			var s := 1.0 * float(pf.tipos.get(tipo, 0.8))
			var tengo := 0
			for v in partida.varitas:
				tengo = maxi(tengo, v.tiene_familia(fam))
			if tengo > 0:
				s += 2.8 + 0.4 * float(h.get("level", 1))   # subir de nivel lo que ya llevas (lo primero)
			elif not hueco:
				# 2.1.18: con las varitas llenas un hechizo nuevo se quedaría suelto en la bolsa sin usarse:
				# solo se coge si no hay nada mejor (subir lo montado, ranura, varita, reliquia...)
				s -= 6.0
			if fam in pf.familias:
				s += 1.6 if tengo > 0 or not hueco else 2.2   # con hueco libre, la magia ideal del personaje
			if str(h.get("comportamiento", "")) == "material":
				s -= 2.0
			# 2.1.18.3: un modificador de invocaciones sin ninguna invocación montada no hace nada
			if tengo == 0 and Varita.solo_invocacion(h) and not partida.varitas.any(func(v): return v.tiene_invocacion()):
				s -= 4.0
			return s
		"ranura":
			return 2.4 if not hueco else 0.7
		"reliquia":
			var r: Dictionary = Datos.reliquias.get(int(o.id), {})
			return (1.0 + 0.45 * float(r.get("rareza", 1))) * float(pf.get("reliquia", 1.0))
		"varita":
			return 1.4 * float(pf.get("varita", 1.0))
		"pocion":
			return 0.7 * float(pf.get("pocion", 1.0)) + (0.8 if vida < 0.5 else 0.0)
		"curar":
			return 3.5 if vida < 0.4 else 0.2
	return 0.5
