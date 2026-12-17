extends Node2D
## Modo clásico (1.1): el Magicraft original por salas dentro del port.
## Cada piso es un mapa de 8 a 12 salas en cuadrícula (inicio, combate, desafío, tesoro, tienda, evento y jefe).
## Al entrar en una sala de combate se cierran las puertas y salen oleadas del piso; al limpiarla se abren y eliges recompensa.
## Al derrotar al jefe del piso se abre un portal al siguiente; tras el piso 10, el jefe final.
## Va dibujado sobre el mundo (paredes, puertas, oscuridad fuera de la sala). Sin class_name.

const PX := 64.0
const ANCHO := 22.0          # metros
const ALTO := 13.0
const ESPACIO := 34.0        # distancia entre centros de salas vecinas
const DIRS := {"n": Vector2i(0, -1), "s": Vector2i(0, 1), "e": Vector2i(1, 0), "o": Vector2i(-1, 0)}
const OPUESTA := {"n": "s", "s": "n", "e": "o", "o": "e"}
const ICONO := {"inicio": "", "normal": "", "desafio": "!", "tesoro": "$", "tienda": "T", "evento": "?", "jefe": "J"}
const COLOR := {"inicio": Color(0.6, 0.6, 0.7), "normal": Color(0.55, 0.55, 0.65), "desafio": Color(1.0, 0.45, 0.35), "tesoro": Color(1.0, 0.85, 0.3),
	"tienda": Color(0.45, 0.9, 0.55), "evento": Color(0.6, 0.75, 1.0), "jefe": Color(0.9, 0.3, 0.9)}

var partida: Node = null
var salas: Array = []        # {g: Vector2i, tipo, limpia, visitada, puertas: {dir: idx}}
var actual := 0
var limpias_piso := 0
var combate := false
var _oleadas := 0
var _oleada_t := 0.0
var _por_salir := 0
var _jefe: Node = null
var portal := false
var _portal_spr: Sprite2D
var _transicion := 0.0
var _ev_tienda: Dictionary = {}   # idx de sala -> nodo con el surtido guardado
var _mapa_ui: Control
var _final := false

func _ready() -> void:
	z_index = 5
	_portal_spr = Sprite2D.new()
	_portal_spr.texture = Datos.tex("res://assets/mapa/trampas/SO206Portal.png")
	_portal_spr.modulate = Color(0.5, 0.8, 1.0, 0.95)
	_portal_spr.visible = false
	add_child(_portal_spr)

# ---------------------------------------------------------------- generación
func nuevo_piso() -> void:
	salas.clear()
	_ev_tienda.clear()
	limpias_piso = 0
	portal = false
	_portal_spr.visible = false
	combate = false
	_jefe = null
	var piso: int = Datos.mapa_id
	var n := 10 + mini(4, piso / 2) + (1 if partida.rel.has("sombrero") else 0)
	var usadas := {Vector2i.ZERO: 0}
	salas.append({"g": Vector2i.ZERO, "tipo": "inicio", "limpia": true, "visitada": true, "puertas": {}})
	var intentos := 0
	while salas.size() < n and intentos < 500:
		intentos += 1
		var bi := randi() % salas.size()
		var base: Dictionary = salas[bi]
		var d: String = DIRS.keys()[randi() % 4]
		var g: Vector2i = base.g + DIRS[d]
		if usadas.has(g):
			continue
		# evita bloques compactos: como mucho 2 vecinos al crearla
		var vecinos := 0
		for dd in DIRS:
			if usadas.has(g + DIRS[dd]):
				vecinos += 1
		if vecinos > 2:
			continue
		var ni := salas.size()
		usadas[g] = ni
		salas.append({"g": g, "tipo": "normal", "limpia": false, "visitada": false, "puertas": {OPUESTA[d]: bi}})
		base.puertas[d] = ni
	# alguna puerta extra entre salas vecinas para que no todo sea un pasillo
	for i in salas.size():
		for d in DIRS:
			var j2: int = usadas.get(salas[i].g + DIRS[d], -1)
			if j2 >= 0 and not salas[i].puertas.has(d) and randf() < 0.25:
				salas[i].puertas[d] = j2
				salas[j2].puertas[OPUESTA[d]] = i
	# la más lejana (en pasos) es la del jefe; las especiales en salas sin salida si las hay
	var dist := _distancias()
	var jefe := 0
	for i in salas.size():
		if int(dist[i]) > int(dist[jefe]):
			jefe = i
	salas[jefe].tipo = "jefe"
	var libres: Array = []
	for i in range(1, salas.size()):
		if i != jefe:
			libres.append(i)
	libres.sort_custom(func(a, b): return (salas[a].puertas as Dictionary).size() < (salas[b].puertas as Dictionary).size())
	var especiales := ["tesoro", "tienda", "evento"] + (["desafio"] if piso >= 2 else []) + (["tienda" if randf() < 0.5 else "evento"] if partida.rel.has("orbe_mercader") else [])
	for t in especiales:
		if libres.is_empty():
			break
		var k: int = libres.pop_front()
		salas[k].tipo = t
		if t in ["tesoro", "tienda", "evento"]:
			salas[k].limpia = true
	actual = 0
	partida.jugador.position = centro(0)
	_limites()
	queue_redraw()
	_refrescar_mapa()

func _distancias() -> Array:
	var dist: Array = []
	dist.resize(salas.size())
	dist.fill(-1)
	dist[0] = 0
	var cola := [0]
	while not cola.is_empty():
		var i: int = cola.pop_front()
		for d in salas[i].puertas:
			var j: int = salas[i].puertas[d]
			if int(dist[j]) < 0:
				dist[j] = int(dist[i]) + 1
				cola.append(j)
	return dist

func centro(i: int) -> Vector2:
	return Vector2(salas[i].g) * ESPACIO * PX

func rect(i: int) -> Rect2:
	var c := centro(i)
	return Rect2(c - Vector2(ANCHO, ALTO) * PX / 2.0, Vector2(ANCHO, ALTO) * PX)

func minuto() -> float:
	return minf(30.0, 3.0 + 2.6 * limpias_piso)

# ---------------------------------------------------------------- juego
func actualizar(delta: float) -> void:
	if _transicion > 0.0:
		_transicion -= delta
	var s: Dictionary = salas[actual]
	var r := rect(actual).grow(-0.6 * PX)
	var j: Node = partida.jugador
	# ¿sale por una puerta abierta?
	if not combate and _transicion <= 0.0:
		for d in s.puertas:
			var dv: Vector2 = Vector2(DIRS[d])
			var puerta := centro(actual) + dv * Vector2(ANCHO, ALTO) * PX / 2.0
			if j.position.distance_to(puerta) < 1.6 * PX:
				_cruzar(int(s.puertas[d]), d)
				return
	# paredes: el jugador y los enemigos no salen de la sala
	j.position = j.position.clamp(r.position, r.end)
	for e in partida.enemigos:
		if is_instance_valid(e) and e.vivo:
			e.position = e.position.clamp(r.position, r.end)
	if combate:
		_combatir(delta)
	if portal and j.position.distance_to(centro(actual)) < 1.2 * PX:
		portal = false
		_portal_spr.visible = false
		_pasar_piso()

func _cruzar(destino: int, d: String) -> void:
	actual = destino
	var s: Dictionary = salas[actual]
	var dv: Vector2 = Vector2(DIRS[OPUESTA[d]])
	partida.jugador.position = centro(actual) + dv * (Vector2(ANCHO, ALTO) * PX / 2.0 - Vector2(2.6, 2.6) * PX)
	_limites()
	_transicion = 0.6
	partida.hud.fundido()
	for b in partida.balas:
		b.n.queue_free()
	partida.balas.clear()
	var nueva := not bool(s.visitada)
	s.visitada = true
	partida._al_cruzar_puerta(true)
	if nueva and partida.rel.has("brujula") and str(s.tipo) in ["normal", "desafio"]:
		if randf() < 0.5:
			partida.cofres_pendientes += 1
		else:
			partida.crear_evento("estatua", centro(actual) + Vector2(3.0, -2.0) * PX)
	_portal_spr.visible = portal and salas[actual].tipo == "jefe"
	queue_redraw()
	_refrescar_mapa()
	if not bool(s.limpia) and str(s.tipo) in ["normal", "desafio", "jefe"]:
		_empezar_combate()
	elif nueva or bool(s.get("cerrada", false)):
		_sala_especial()
	elif s.tipo == "tienda":
		volver_a_tienda()

func _empezar_combate() -> void:
	combate = true
	var s: Dictionary = salas[actual]
	_oleadas = 3 if s.tipo == "normal" else (4 if s.tipo == "desafio" else 1)
	_oleada_t = 0.8
	_por_salir = 0
	queue_redraw()
	Sonido.efecto("SE_Boss10_Angry" if s.tipo == "jefe" else "SE_UIClick", -6)
	partida.hud.aviso({"normal": "¡Las puertas se cierran!", "desafio": "Sala de desafío: oleadas reforzadas", "jefe": "Sala del jefe"}[s.tipo])
	if s.tipo == "jefe":
		_oleadas = 0
		_sacar_jefe()

func _sacar_jefe() -> void:
	var piso: int = Datos.mapa_id
	var lista: Array = Datos.mapa().get("jefes", [])
	var jd: Dictionary = lista[lista.size() - 1] if not lista.is_empty() else {"tipo": "jefe1", "vida_mult": 1.0}
	var pos: Vector2 = centro(actual) + Vector2(0, -ALTO * 0.25 * PX)
	_jefe = partida._crear_enemigo(str(jd.tipo), pos, float(jd.vida_mult), false)
	_jefe.set_meta("jefe_m", -10.0 - piso)
	partida._ajustar_a_dps(_jefe, 50.0)
	partida.hud.jefe(_jefe)
	Sonido.musica("BGM_BossChapter5" if piso >= 7 else "BGM_Boss")
	for esc in jd.get("escolta", []):
		partida._crear_enemigo(str(esc), _punto_sala(), 1.0 + minuto() * 0.08, true)

func _punto_sala() -> Vector2:
	var r := rect(actual).grow(-1.2 * PX)
	for k in 12:
		var p := Vector2(randf_range(r.position.x, r.end.x), randf_range(r.position.y, r.end.y))
		if p.distance_to(partida.jugador.position) > 5.0 * PX:
			return p
	return r.position

func _combatir(delta: float) -> void:
	var vivos := 0
	for e in partida.enemigos:
		if is_instance_valid(e) and e.vivo and not e.es_segador:
			vivos += 1
	if _por_salir > 0:
		_oleada_t -= delta
		if _oleada_t <= 0.0:
			_oleada_t = 0.35
			var tipos := _tipos()
			var total := 0.0
			for v in tipos.values():
				total += float(v)
			for k in mini(3, _por_salir):
				var r := randf() * total
				var el := ""
				for t in tipos:
					r -= float(tipos[t])
					if r <= 0.0:
						el = t
						break
				if el == "":
					el = tipos.keys()[0]
				partida._crear_enemigo(partida.variante(el), _punto_sala(), 1.0, false)
				_por_salir -= 1
		return
	if vivos <= 2 and _oleadas > 0:
		_oleadas -= 1
		var piso: int = Datos.mapa_id
		_por_salir = 10 + 2 * piso + limpias_piso
		_oleada_t = 0.5
		if salas[actual].tipo == "desafio":
			for k in 2:
				partida._crear_enemigo(partida.tipo_elite(), _punto_sala(), float(Datos.b("enemigos", "elite_vida_mult", 1.0)) * (1.0 + minuto() * 0.08), true)
		return
	var jefe_vivo: bool = _jefe != null and is_instance_valid(_jefe) and _jefe.vivo
	if vivos == 0 and _oleadas <= 0 and not jefe_vivo:
		_limpiar_sala()

func _tipos() -> Dictionary:
	var ol: Dictionary = {}
	var lista: Variant = Datos.mapa().get("oleadas")
	if lista is Array:
		for o in lista:
			if minuto() >= float(o.desde):
				ol = o
	var t: Dictionary = ol.get("tipos", {})
	return t if not t.is_empty() else {"arana": 1.0}

func _limpiar_sala() -> void:
	combate = false
	var s: Dictionary = salas[actual]
	s.limpia = true
	limpias_piso += 1
	for b in partida.botin:
		if b.tipo == "exp" or b.tipo == "oro":
			b.atraido = true
	Sonido.efecto("SE_RewardShow", -4)
	if randf() < 0.15:
		partida.cambiar_llaves(1)
	partida._apuesta()
	match str(s.tipo):
		"normal":
			partida.mejoras_pendientes += 1
			partida.oro += 4 + Datos.mapa_id
			partida.hud.aviso("Sala despejada: elige recompensa")
		"desafio":
			partida.cofres_pendientes += 2
			partida.oro += 10 + 2 * Datos.mapa_id
			partida.hud.aviso("¡Desafío superado! 2 cofres")
		"jefe":
			partida.cofres_pendientes += 1
			Sonido.musica(partida.musica_mapa())
			if Datos.mapa_id >= 10:
				_final = true
				partida._empezar_final()
			else:
				portal = true
				_portal_spr.position = centro(actual)
				_portal_spr.scale = Vector2.ONE * (2.4 * PX / maxf(1.0, _portal_spr.texture.get_width()))
				_portal_spr.visible = true
				partida.hud.aviso("Se abre un portal al piso siguiente")
	queue_redraw()
	_refrescar_mapa()

func _sala_especial() -> void:
	var s: Dictionary = salas[actual]
	match str(s.tipo):
		"tesoro":
			# como en el original, el tesoro está cerrado con llave
			if not partida.usar_llave():
				s["cerrada"] = true
				partida.hud.aviso("Sala del tesoro cerrada: necesitas una llave")
				return
			s["cerrada"] = false
			partida.cofres_pendientes += 2
			partida.dar_pocion(partida._pocion_al_azar())
			partida.hud.aviso("Sala del tesoro: 2 cofres y una poción")
			Sonido.efecto("SE_RewardShow")
		"tienda":
			if not _ev_tienda.has(actual):
				var ev := Node.new()
				add_child(ev)
				_ev_tienda[actual] = ev
			partida.abrir_tienda(_ev_tienda[actual])
		"evento":
			var tipos := ["altar", "estatua", "cofre_maldito", "altar_maldito", "visitante", "sintetizador", "refundidor", "bendicion_sangre", "tienda_pociones", "manantial", "convertidora", "todo_en_uno", "cofre_pinchos"]
			var ev: Node2D = partida.crear_evento(tipos[randi() % tipos.size()], centro(actual) + Vector2(0, -1.5 * PX))
			partida.hud.aviso("Algo te espera en esta sala")

## Poción de renovación: cambia el tipo de las salas especiales sin visitar y renueva el surtido de las tiendas.
func renovar() -> void:
	for i in salas.size():
		var s: Dictionary = salas[i]
		if not bool(s.visitada) and str(s.tipo) in ["tesoro", "tienda", "evento"]:
			s.tipo = ["tesoro", "tienda", "evento"][randi() % 3]
	for k in _ev_tienda:
		if is_instance_valid(_ev_tienda[k]):
			_ev_tienda[k].remove_meta("surtido")
	queue_redraw()
	_refrescar_mapa()

## Poción cerrajera: abre la sala del tesoro cerrada en la que estás.
func abrir_cerrada() -> void:
	var s: Dictionary = salas[actual]
	if bool(s.get("cerrada", false)):
		partida.cambiar_llaves(2 if partida.rel.has("m_cerraduras") else 1)
		_sala_especial()

func volver_a_tienda() -> void:
	if salas[actual].tipo == "tienda" and _ev_tienda.has(actual):
		partida.abrir_tienda(_ev_tienda[actual])

func _pasar_piso() -> void:
	partida._siguiente_piso()
	nuevo_piso()

# ---------------------------------------------------------------- guardado
func estado() -> Dictionary:
	var ls: Array = []
	for s in salas:
		var pu := {}
		for d in s.puertas:
			pu[d] = int(s.puertas[d])
		ls.append({"x": s.g.x, "y": s.g.y, "tipo": s.tipo, "limpia": s.limpia, "visitada": s.visitada, "puertas": pu})
	return {"salas": ls, "actual": actual, "limpias": limpias_piso, "portal": portal}

func cargar(d: Dictionary) -> void:
	salas.clear()
	for x in d.get("salas", []):
		var pu := {}
		for k in x.puertas:
			pu[k] = int(x.puertas[k])
		salas.append({"g": Vector2i(int(x.x), int(x.y)), "tipo": str(x.tipo), "limpia": bool(x.limpia), "visitada": bool(x.visitada), "puertas": pu})
	if salas.is_empty():
		nuevo_piso()
		return
	actual = int(d.get("actual", 0))
	limpias_piso = int(d.get("limpias", 0))
	# una sala a medio combate se da por empezar de nuevo: vuelves a la entrada de la última sala limpia
	if not bool(salas[actual].limpia):
		actual = 0
	partida.jugador.position = centro(actual)
	_limites()
	portal = bool(d.get("portal", false))
	_portal_spr.position = centro(actual)
	_portal_spr.scale = Vector2.ONE * (2.4 * PX / maxf(1.0, _portal_spr.texture.get_width()))
	_portal_spr.visible = portal and salas[actual].tipo == "jefe"
	queue_redraw()
	_refrescar_mapa()

# ---------------------------------------------------------------- dibujo
func _draw() -> void:
	if salas.is_empty():
		return
	var r := rect(actual)
	var lejos := 6000.0
	var sombra := Color(0.0, 0.0, 0.02, 0.88)
	# oscuridad alrededor de la sala
	draw_rect(Rect2(r.position.x - lejos, r.position.y - lejos, r.size.x + lejos * 2.0, lejos), sombra)
	draw_rect(Rect2(r.position.x - lejos, r.end.y, r.size.x + lejos * 2.0, lejos), sombra)
	draw_rect(Rect2(r.position.x - lejos, r.position.y, lejos, r.size.y), sombra)
	draw_rect(Rect2(r.end.x, r.position.y, lejos, r.size.y), sombra)
	var pared := Color(0.12, 0.1, 0.16)
	var borde := Color(0.55, 0.45, 0.7)
	draw_rect(r.grow(10), pared, false, 20.0)
	draw_rect(r.grow(1), borde, false, 3.0)
	for d in salas[actual].puertas:
		var dv: Vector2 = Vector2(DIRS[d])
		var p := centro(actual) + dv * Vector2(ANCHO, ALTO) * PX / 2.0
		var lado := Vector2(dv.y, dv.x).abs() * 1.4 * PX
		var col := Color(0.95, 0.3, 0.25) if combate else Color(1.0, 0.85, 0.4)
		draw_line(p - lado, p + lado, col, 16.0 if combate else 8.0)
		if not combate:
			var dest: Dictionary = salas[int(salas[actual].puertas[d])]
			var ic := str(ICONO.get(dest.tipo, "")) if (bool(dest.visitada) or dest.tipo in ["jefe", "tienda", "tesoro"]) and not partida.rel.has("m_niebla") else ""
			if ic != "":
				draw_string(ThemeDB.fallback_font, p - dv * 1.2 * PX + Vector2(-10, 12), ic, HORIZONTAL_ALIGNMENT_CENTER, -1, 34, COLOR.get(dest.tipo, Color.WHITE))

func _process(_d: float) -> void:
	if _portal_spr.visible:
		_portal_spr.rotation += 0.03

# ---------------------------------------------------------------- mapa de salas en el HUD
func crear_mapa_ui(hud: CanvasLayer) -> void:
	# el mapa de salas ocupa el sitio del minimapa (se mueve con el editor de HUD como él)
	var bm: Control = hud.bloques.get("minimapa")
	_mapa_ui = Control.new()
	_mapa_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mapa_ui.size = Vector2(170, 150)
	_mapa_ui.draw.connect(_dibujar_mapa)
	if bm:
		for c in bm.get_children():
			c.visible = false
		bm.add_child(_mapa_ui)
	else:
		hud.add_child(_mapa_ui)
	_refrescar_mapa()

## La cámara no sale de la sala (si la sala cabe en pantalla, queda fija).
func _limites() -> void:
	var r := rect(actual).grow(1.5 * PX)
	var c: Camera2D = partida.camara
	c.limit_left = int(r.position.x)
	c.limit_top = int(r.position.y)
	c.limit_right = int(r.end.x)
	c.limit_bottom = int(r.end.y)
	c.reset_smoothing()

func _refrescar_mapa() -> void:
	if _mapa_ui:
		_mapa_ui.queue_redraw()

func _dibujar_mapa() -> void:
	if salas.is_empty():
		return
	var conocidas := {}
	for i in salas.size():
		if bool(salas[i].visitada):
			conocidas[i] = true
			for d in salas[i].puertas:
				conocidas[int(salas[i].puertas[d])] = true
	var c0: Vector2 = Vector2(salas[actual].g)
	var t := 22.0
	var centro_ui := _mapa_ui.size / 2.0
	_mapa_ui.draw_rect(Rect2(Vector2.ZERO, _mapa_ui.size), Color(0, 0, 0, 0.35))
	for i in conocidas:
		var s: Dictionary = salas[i]
		var p := centro_ui + (Vector2(s.g) - c0) * (t + 6.0)
		if not Rect2(Vector2.ZERO, _mapa_ui.size).grow(-4).has_point(p):
			continue
		for d in s.puertas:
			var q := centro_ui + (Vector2(salas[int(s.puertas[d])].g) - c0) * (t + 6.0)
			_mapa_ui.draw_line(p, (p + q) / 2.0, Color(0.7, 0.7, 0.8, 0.6), 3.0)
		var col: Color = COLOR.get(s.tipo, Color.WHITE)
		if not bool(s.visitada):
			col = col.darkened(0.55)
		_mapa_ui.draw_rect(Rect2(p - Vector2(t, t) / 2.0, Vector2(t, t)), col)
		if i == actual:
			_mapa_ui.draw_rect(Rect2(p - Vector2(t, t) / 2.0, Vector2(t, t)).grow(3), Color.WHITE, false, 2.0)
		var ic := str(ICONO.get(s.tipo, "")) if not partida.rel.has("m_niebla") or bool(s.visitada) else ""
		if ic != "":
			_mapa_ui.draw_string(ThemeDB.fallback_font, p + Vector2(-6, 7), ic, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.05, 0.05, 0.1))
