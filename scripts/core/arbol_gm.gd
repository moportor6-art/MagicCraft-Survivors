extends RefCounted
## 2.1.28: Árbol de investigación del Gunmancer (crossover con Wizards and Guns Survivor, data/arbol_gunmancer.json).
## Como el árbol de la Torre de Wizard with a Gun: nodos que se compran una vez con diamantes y valen en todas las
## partidas del Gunmancer (personaje 13). Cada fila pide algún nodo de la anterior.

const PID := 13
static var _d: Dictionary = {}

static func D() -> Dictionary:
	if _d.is_empty():
		var f := FileAccess.open("res://data/arbol_gunmancer.json", FileAccess.READ)
		_d = JSON.parse_string(f.get_as_text()) if f else {}
	return _d

static func nodos() -> Array:
	return D().get("nodos", [])

static func nodo(id: String) -> Dictionary:
	for n in nodos():
		if str(n.id) == id:
			return n
	return {}

static func comprados() -> Dictionary:
	if not (Datos.progreso.get("arbol_gm") is Dictionary):
		Datos.progreso["arbol_gm"] = {}
	return Datos.progreso.arbol_gm

static func tiene(id: String) -> bool:
	return bool(comprados().get(id, false))

## ¿Se puede comprar? (requisitos: todos, o uno de ellos si el nodo dice "uno_de")
static func abierto(id: String) -> bool:
	var n := nodo(id)
	var req: Array = n.get("requiere", [])
	if req.is_empty():
		return true
	var hechos := req.filter(func(r): return tiene(str(r))).size()
	return hechos > 0 if bool(n.get("uno_de", false)) else hechos == req.size()

static func comprar(id: String) -> bool:
	var n := nodo(id)
	if n.is_empty() or tiene(id) or not abierto(id) or int(Datos.progreso.diamantes) < int(n.coste):
		return false
	Datos.progreso.diamantes = int(Datos.progreso.diamantes) - int(n.coste)
	comprados()[id] = true
	Datos.guardar_progreso()
	return true

## Al empezar la partida con el Gunmancer: ranuras y cristales en el arma inicial, armas extra y recarga
static func aplicar(p) -> void:
	if p.varitas.is_empty():
		return
	var v = p.varitas[0]
	var hz: Dictionary = D().get("hechizos", {})
	for k in ["recamara", "fuego", "hielo", "rayo", "veneno", "rastreo"]:
		if tiene(k) and Datos.hechizos.has(int(hz.get(k, 0))):
			v.ranuras.append(int(hz[k]))
			v.bloqueadas.append(false)
	if tiene("segunda") and Datos.varitas.has(142):
		p.varitas.append(Varita.new(142))
	if tiene("tercera") and Datos.varitas.has(143):
		p.varitas.append(Varita.new(143))
	if tiene("recarga"):
		for w in p.varitas:
			w.datos = w.datos.duplicate()
			w.datos["coolDown"] = float(w.datos.get("coolDown", 0.5)) * 0.85
