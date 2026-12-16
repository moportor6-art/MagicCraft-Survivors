class_name Proyectil
extends Node2D
## Un hechizo lanzado. Usa los datos originales (daño, velocidad, duración, radio, empuje, crítico)
## y aplica los modificadores de la varita. Los efectos visuales originales (partículas) llegan en la 0.10;
## mientras tanto se usan los destellos y brillos del propio juego, teñidos por hechizo.

const COLORES := {
	"bala": Color(0.78, 0.45, 1.0), "mecha": Color(1.0, 0.7, 0.3), "bola": Color(0.85, 0.65, 0.45),
	"mariposa": Color(0.6, 0.85, 1.0), "laser": Color(0.5, 0.9, 1.0), "fuego_fatuo": Color(1.0, 0.45, 0.85),
	"agujero_negro": Color(0.45, 0.2, 0.75), "explosion": Color(0.95, 0.5, 1.0), "serpiente": Color(0.55, 1.0, 0.8),
	"meteorito": Color(1.0, 0.55, 0.25), "arcoiris": Color(1, 1, 1), "tormenta": Color(0.6, 0.85, 1.0),
	"bumeran": Color(0.75, 1.0, 0.5), "espada": Color(1.0, 0.95, 0.6), "flecha": Color(0.7, 0.95, 1.0),
	"triple": Color(0.9, 0.75, 1.0), "bomba": Color(1.0, 0.85, 0.4), "frasco": Color(0.6, 1.0, 0.5),
}

var p: Dictionary
var partida: Node
var dir := Vector2.RIGHT
var vida := 1.0
var vel := 10.0
var vivo := true
var origen := Vector2.ZERO
var objetivo := Vector2.ZERO
var golpeados: Dictionary = {}
var penetracion := 0
var rebotes := 0
var _t := 0.0
var _tick := 0.0
var _angulo_orbita := 0.0
var _vuelta := false
var _glow: Sprite2D
var _nucleo: Sprite2D
var _estela: Line2D
var _color := Color.WHITE
var _radio_golpe := 0.3
var _cuadro_estela := false
var _c := 0            # comportamiento como número (más rápido que comparar textos cada cuadro)
var _orbita := 0.0
var _orbita_r := 0.0
var _giro_seg := 0.0
var _dps := false
var _gira_sprite := false
var _r_golpe_px := 0.0
const C_NORMAL := 0
const C_CAER := 1
const C_AGUJERO := 2
const C_SERPIENTE := 3
const C_BUMERAN := 4
const C_MARIPOSA := 5
const C_FATUO := 6

func iniciar(par: Dictionary, desde: Vector2, direccion: Vector2, obj: Vector2, padre: Node) -> void:
	# el nodo puede venir del pool: se deja todo como nuevo
	p = par.duplicate()
	vivo = true
	visible = true
	rotation = 0.0
	golpeados.clear()
	_t = 0.0
	_tick = 0.0
	_vuelta = false
	partida = padre
	position = desde
	origen = desde
	objetivo = obj
	dir = direccion.normalized()
	vel = float(p.velocidad) * Datos.PX
	vida = maxf(0.05, float(p.duracion))
	penetracion = int(p.penetracion)
	rebotes = int(p.rebotes)
	_color = COLORES.get(p.comp, Color.WHITE)
	if p.comp == "arcoiris":
		_color = Color.from_hsv(randf(), 0.6, 1.0)
	var esc := float(p.get("escala", 1.0))
	_radio_golpe = 0.28 * esc
	match p.comp:
		"bola": _radio_golpe = 0.55 * esc
		"fuego_fatuo": _radio_golpe = 0.4 * esc
		"agujero_negro": _radio_golpe = float(p.radio)
		"serpiente": _radio_golpe = 0.5 * esc
		"bumeran", "espada": _radio_golpe = 0.4 * esc
	if float(p.orbita) > 0:
		vida = float(p.orbita)
		_angulo_orbita = dir.angle()
	_cachear()
	_crear_visual(esc)
	match p.comp:
		"explosion":
			_explotar(position, float(p.radio))
			_morir(false)
		"laser":
			_rayo()
			_morir(false)
		"tormenta":
			_tormenta()
			_morir(false)
		"meteorito", "frasco":
			vida = 0.55
			position = objetivo + Vector2(0, -260 if p.comp == "meteorito" else 0)

func _cachear() -> void:
	_c = {"meteorito": C_CAER, "frasco": C_CAER, "agujero_negro": C_AGUJERO, "serpiente": C_SERPIENTE,
		"bumeran": C_BUMERAN, "mariposa": C_MARIPOSA, "fuego_fatuo": C_FATUO}.get(p.comp, C_NORMAL)
	_orbita = float(p.orbita)
	_orbita_r = float(p.orbita_radio) * Datos.PX
	_giro_seg = float(p.f2) if _c == C_FATUO else float(p.giro) * float(p.velocidad)
	_dps = bool(p.dps)
	_gira_sprite = p.comp in ["espada", "flecha"]
	_r_golpe_px = _radio_golpe * Datos.PX

func _crear_visual(esc: float) -> void:
	var mat := Datos.mat_suma
	if _glow == null:
		_glow = Sprite2D.new()
		add_child(_glow)
		_nucleo = Sprite2D.new()
		add_child(_nucleo)
	_glow.texture = Datos.tex("res://assets/fx/glow1.png")
	_glow.material = mat
	_glow.modulate = Color(_color, 0.85)
	var g: float = {"bola": 1.0, "agujero_negro": float(p.radio) * 1.1, "fuego_fatuo": 0.9, "mariposa": 0.55}.get(p.comp, 0.75)
	_glow.scale = Vector2.ONE * g * esc * Datos.PX / 128.0 * 1.6
	_nucleo.texture = Datos.tex("res://assets/fx/flare_fatdot.png")
	_nucleo.material = mat
	_nucleo.rotation = 0.0
	_nucleo.modulate = Color(1, 1, 1, 0.95)
	_nucleo.scale = Vector2.ONE * (0.32 if p.comp != "bola" else 0.6) * esc * Datos.PX / 128.0 * 1.4
	if p.comp in ["espada", "flecha", "bumeran"]:
		_nucleo.scale = Vector2(0.9, 0.22) * esc * Datos.PX / 128.0 * 1.6
	if p.comp == "agujero_negro":
		_nucleo.material = null
		_nucleo.texture = Datos.tex("res://assets/fx/circle93.png")
		_nucleo.modulate = Color(0.15, 0.0, 0.25, 0.9)
		_nucleo.scale = Vector2.ONE * float(p.radio) * Datos.PX / 128.0 * 1.2
	var con_estela: bool = p.comp in ["bala", "mariposa", "fuego_fatuo", "serpiente", "espada", "flecha", "triple", "arcoiris", "bumeran", "mecha"] and partida.calidad_estelas
	if con_estela and _estela == null:
		_estela = Line2D.new()
		_estela.material = mat
		_estela.top_level = true
		_estela.gradient = Gradient.new()
		add_child(_estela)
	if _estela:
		_estela.clear_points()
		_estela.visible = con_estela
		_estela.width = 7.0 * esc if p.comp != "serpiente" else 14.0 * esc
		_estela.gradient.set_color(0, Color(_color, 0.0))
		_estela.gradient.set_color(1, Color(_color, 0.7))

func actualizar(delta: float) -> void:
	if not vivo:
		return
	_t += delta
	vida -= delta
	match _c:
		C_CAER:
			_caer(delta)
			return
		C_AGUJERO:
			position += dir * vel * delta
			_nucleo.rotation += delta * 5.0
			_zona_dps(delta, float(p.radio), true)
		C_SERPIENTE:
			_buscar(delta, 90.0)
			position += dir.rotated(sin(_t * 8.0) * 0.6) * vel * delta
			_zona_dps(delta, _radio_golpe, false)
		C_BUMERAN:
			if not _vuelta and _t > float(p.duracion) * 0.4:
				_vuelta = true
				golpeados.clear()
			if _vuelta:
				var j: Vector2 = partida.jugador.position
				dir = dir.lerp((j - position).normalized(), minf(1.0, delta * 8.0)).normalized()
				if position.distance_squared_to(j) < 576.0:
					_morir(false)
					return
			position += dir * vel * delta
			_nucleo.rotation += delta * 18.0
		C_MARIPOSA:
			_buscar(delta, 70.0)
			position += dir.rotated(sin(_t * 10.0 + float(get_instance_id() % 7)) * 0.5) * vel * delta
		_:
			if _orbita > 0.0:
				_angulo_orbita += vel / maxf(1.0, _orbita_r) * delta
				position = partida.jugador.position + Vector2.from_angle(_angulo_orbita) * _orbita_r
			else:
				if _giro_seg > 0.0:
					_buscar(delta, _giro_seg)
				position += dir * vel * delta
	if _gira_sprite:
		rotation = dir.angle()
	if not _dps:
		_chocar()
	if _estela != null and _estela.visible:
		_cuadro_estela = not _cuadro_estela
		if _cuadro_estela:
			_estela.add_point(global_position)
			if _estela.get_point_count() > 5:
				_estela.remove_point(0)
	if vida <= 0.0 and vivo:
		_fin()

func _buscar(delta: float, grados_seg: float) -> void:
	var e: Enemigo = partida.enemigo_mas_cercano(position, 8.0 * Datos.PX, golpeados)
	if e == null:
		return
	var quiere := (e.position - position).normalized()
	var ang := dir.angle_to(quiere)
	var maxg := deg_to_rad(grados_seg) * delta
	dir = dir.rotated(clampf(ang, -maxg, maxg))

func _chocar() -> void:
	var lista: Array = partida.enemigos_cerca(position, _r_golpe_px + 20.0)
	if lista.is_empty():
		return
	for e: Enemigo in lista:
		if not e.vivo or golpeados.has(e.get_instance_id()):
			continue
		var r := _radio_golpe * Datos.PX + e.radio * Datos.PX
		if e.en_el_aire() or e.position.distance_squared_to(position) > r * r:
			continue
		golpeados[e.get_instance_id()] = true
		_danar(e, dir)
		if p.comp == "bomba":
			_explotar(position, maxf(1.4, float(p.radio)))
			_morir(true)
			return
		if penetracion > 0:
			penetracion -= 1
			continue
		if rebotes > 0:
			rebotes -= 1
			vida += float(p.get("dur_rebote", 0.0))
			var sig: Enemigo = partida.enemigo_mas_cercano(position, 7.0 * Datos.PX, golpeados)
			if sig:
				dir = (sig.position - position).normalized()
			else:
				dir = dir.rotated(randf_range(2.0, 4.2))
			return
		_fin()
		return

func _danar(e: Enemigo, d: Vector2, mult: float = 1.0) -> void:
	var dano := float(p.dano) * mult
	var crit := randf() * 100.0 < float(p.critico)
	if crit:
		dano *= float(partida.dano_critico) / 100.0
	e.recibir(dano, d * float(p.empuje) * Datos.PX * float(Datos.b("combate", "empuje_metros", 0.08)) * 10.0, crit)
	var v: Varita = p.get("varita", null)
	if v != null:
		v.evento(3)
		if crit:
			v.evento(7)
		if dano >= 45.0:
			v.evento(6)
		if not e.vivo:
			v.evento(1)
			if randf() * 100.0 < float(p.get("prob_cristal", 0.0)):
				partida._soltar("exp", e.position + Vector2(10, 0), float(Datos.b("experiencia", "gema_grande", 5)))
			if randf() * 100.0 < float(p.get("prob_moneda", 0.0)):
				partida._soltar("oro", e.position + Vector2(-10, 0), 1)
	if p.has("lento") and not e.es_jefe:
		e.congelado = maxf(e.congelado, 0.25)
	if float(p.congelar) > 0 and not e.es_jefe:
		e.congelado = maxf(e.congelado, float(p.congelar))
	if float(p.quemar) > 0:
		e.quemadura = float(p.quemar_seg)
		e.quemadura_dps = float(p.dano) * float(p.quemar) / 100.0
	Sonido.efecto(str(p.sonido_impacto), -10, 0.06)
	partida.chispa(e.position + Vector2(0, -e.radio * Datos.PX), _color)

func _zona_dps(delta: float, radio_m: float, atrae: bool) -> void:
	_tick -= delta
	var lista: Array = partida.enemigos_cerca(position, radio_m * Datos.PX + 30.0)
	for e: Enemigo in lista:
		if not e.vivo or e.en_el_aire():
			continue
		var dist := e.position.distance_to(position)
		if dist > radio_m * Datos.PX + e.radio * Datos.PX:
			continue
		if atrae and not e.es_jefe:
			e.position = e.position.move_toward(position, float(p.f2) * 0.12 * Datos.PX * delta)
		if _tick <= 0:
			_danar(e, Vector2.ZERO)
	if _tick <= 0:
		_tick = maxf(0.1, float(p.intervalo_dps))

func _explotar(en: Vector2, radio_m: float) -> void:
	partida.anillo(en, radio_m, _color)
	Sonido.efecto(str(p.sonido_impacto), -6, 0.05)
	for e: Enemigo in partida.enemigos_cerca(en, radio_m * Datos.PX + 40.0):
		if e.vivo and e.position.distance_to(en) <= radio_m * Datos.PX + e.radio * Datos.PX:
			_danar(e, (e.position - en).normalized())

func _rayo() -> void:
	var largo := 8.5 * Datos.PX * float(p.get("escala", 1.0))
	var fin := position + dir * largo
	partida.rayo(position, fin, _color, 10.0)
	for e: Enemigo in partida.enemigos_cerca(position + dir * largo * 0.5, largo * 0.55):
		if not e.vivo:
			continue
		var q := Geometry2D.get_closest_point_to_segment(e.position, position, fin)
		if q.distance_to(e.position) < e.radio * Datos.PX + 12.0:
			_danar(e, dir)

func _tormenta() -> void:
	var objetivos: Array = partida.enemigos_cerca(objetivo, 4.0 * Datos.PX)
	objetivos.shuffle()
	var n := 0
	for e: Enemigo in objetivos:
		if not e.vivo:
			continue
		partida.rayo(e.position + Vector2(randf_range(-30, 30), -340), e.position, _color, 6.0)
		_explotar(e.position, 1.0 * float(p.get("escala", 1.0)))
		n += 1
		if n >= 3:
			break

func _caer(delta: float) -> void:
	# meteorito y frasco: caen sobre el punto apuntado
	var k := 1.0 - vida / 0.55
	if p.comp == "meteorito":
		position = objetivo + Vector2(-120.0 * (1.0 - k), -260.0 * (1.0 - k))
	else:
		position = origen.lerp(objetivo, k) + Vector2(0, -sin(k * PI) * 120.0)
	if vida <= 0:
		position = objetivo
		if p.comp == "meteorito":
			_explotar(objetivo, maxf(1.2, float(p.radio)))
			_morir(true)
		else:
			_explotar(objetivo, 1.2)
			# charco: zona que sigue dañando
			p.comp = "agujero_negro"
			_c = C_AGUJERO
			_dps = true
			p.f2 = 0.0
			p.radio = 1.5
			p.dps = true
			p.intervalo_dps = 0.5
			p.dano = float(p.dano) * 0.35
			vel = 0.0
			vida = 3.0
			_nucleo.texture = Datos.tex("res://assets/fx/glow_001.png")
			_nucleo.modulate = Color(0.4, 1.0, 0.4, 0.45)
			_nucleo.scale = Vector2.ONE * 1.5 * Datos.PX / 128.0 * 2.0

func _fin() -> void:
	if int(p.separar) > 0:
		for i in int(p.separar):
			var q := p.duplicate()
			q.separar = 0
			q.dano = float(p.dano) * float(p.separar_pct) / 100.0
			q.duracion = maxf(0.4, float(p.duracion) * 0.5)
			q.escala = float(p.escala) * 0.7
			q.orbita = 0.0
			partida.crear_proyectil(q, position, dir.rotated(TAU * i / float(p.separar)), position)
	if p.comp == "bomba":
		_explotar(position, maxf(1.4, float(p.radio)))
	_morir(true)

func _morir(destello: bool) -> void:
	if not vivo:
		return
	vivo = false
	visible = false
	if _estela:
		_estela.clear_points()
	if destello and partida:
		partida.chispa(position, _color)
