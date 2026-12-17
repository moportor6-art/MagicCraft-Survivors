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
	"absorcion": Color(0.4, 0.7, 1.0), "rayo_continuo": Color(1.0, 0.45, 0.9), "mina": Color(1.0, 0.4, 0.3),
	"nova": Color(0.85, 0.55, 1.0), "impulso": Color(0.6, 0.9, 1.0), "adava": Color(0.4, 1.0, 0.45),
	"chorro": Color(0.4, 0.75, 1.0), "moneda": Color(1.0, 0.85, 0.3), "rompemagia": Color(0.9, 0.9, 1.0),
	"burbuja": Color(0.5, 0.85, 1.0), "aliento": Color(1.0, 0.5, 0.2), "flecha_estelar": Color(1.0, 0.95, 0.6),
	"supernova": Color(1.0, 0.7, 0.95), "errante": Color(0.7, 0.5, 1.0), "arpon": Color(0.85, 0.85, 0.9),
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
const C_CONTINUO := 7
const C_MINA := 8
const C_NOVA := 9
const C_ESTATICO := 10
const C_SATELITE := 11
var _linea: Line2D
var _padre: Proyectil = null   # Enredo: orbita alrededor de este proyectil
var _disparos_nova := 0
var _t_cadena := 0.0
var enlace: Proyectil = null   # hechizo anterior (Cadena de rayos)
var _ecos := 0
var _teleportado := false
var _radio_zona := 0.0
var _rastro_fx: Node2D = null   # 2.1.8: rastro con las partículas originales

func iniciar(par: Dictionary, desde: Vector2, direccion: Vector2, obj: Vector2, padre: Node) -> void:
	# el nodo puede venir del pool: se deja todo como nuevo
	p = par.duplicate()
	vivo = true
	_finalizado = false
	visible = true
	rotation = 0.0
	golpeados.clear()
	_t = 0.0
	_tick = 0.0
	_vuelta = false
	_padre = par.get("_padre", null)
	_disparos_nova = 0
	_t_cadena = 0.0
	_ecos = 0
	_teleportado = false
	if _linea:
		_linea.visible = false
	partida = padre
	position = desde
	origen = desde
	objetivo = obj
	dir = direccion.normalized()
	vel = float(p.velocidad) * Datos.PX
	vida = maxf(0.05, float(p.duracion))
	penetracion = int(p.penetracion) + int(partida.rel.get("perforador", 0)) if partida else int(p.penetracion)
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
		"supernova": _radio_golpe = 0.7 * esc
		"impulso": _radio_golpe = maxf(1.0, float(p.radio)) * esc
		"errante", "flecha_estelar": _radio_golpe = 0.35 * esc
	if p.comp == "supernova":
		p.dano = float(p.dano) * (1.0 + float(p.f1) / 100.0 * float(p.f2))
	if p.comp == "flecha_estelar":
		p.critico = float(p.critico) + float(p.f1)
		penetracion = maxi(penetracion, 3)
	if p.comp == "errante":
		var v: Varita = p.get("varita", null)
		if v != null and float(p.f1) > 0:
			var gastado := v.mp
			v.mp = 0.0
			p.dano = float(p.dano) + gastado / float(p.f1) * float(p.f2)
			vida += gastado * float(p.f3)
		penetracion = 999
	if p.comp == "moneda":
		var monedas := int(partida.oro * float(p.f1) / 100.0)
		partida.oro -= monedas
		p["monedas"] = monedas
		p.dano = float(p.dano) + monedas * float(p.f2)
	if p.has("caida") and not p.comp in ["meteorito", "frasco"]:
		p.comp = "meteorito"
		p.radio = maxf(float(p.radio), float(p.caida))
	if float(p.orbita) > 0:
		vida = float(p.orbita)
		_angulo_orbita = dir.angle()
	_cachear()
	_crear_visual(esc)
	_poner_rastro(esc)
	match p.comp:
		"explosion":
			_explotar(position, float(p.radio))
			_acabar_en(position, false)
		"laser":
			_rayo()
			_acabar_en(objetivo, false)
		"tormenta":
			_tormenta()
			_acabar_en(objetivo, false)
		"meteorito", "frasco":
			vida = 0.55
			position = objetivo + Vector2(0, -260 if p.comp == "meteorito" else 0)
		"adava":
			# golpe instantáneo sobre el objetivo; mejora con las muertes de la partida
			p.dano = float(p.dano) * (1.0 + partida.bajas / 2000.0)
			partida.rayo(objetivo + Vector2(0, -300), objetivo, _color, 9.0)
			_explotar(objetivo, maxf(0.8, float(p.radio)))
			_acabar_en(objetivo, false)
		"rompemagia":
			_tajo()
			_acabar_en(position, false)
		"impulso":
			partida.jugador.invencible = maxf(partida.jugador.invencible, float(p.duracion) + 0.2)
		"burbuja":
			position = objetivo
			_radio_zona = maxf(1.0, float(p.radio) * 0.5)
		"rayo_continuo", "chorro", "aliento":
			if _linea == null:
				_linea = Line2D.new()
				_linea.material = Datos.mat_suma
				_linea.top_level = true
				add_child(_linea)
			_linea.visible = true
			_linea.default_color = Color(_color, 0.8)
			_linea.width = 18.0 if p.comp != "aliento" else 40.0
			_glow.visible = false
	for c in p.get("cargas", []):
		if c.trig == "enredo":
			# el hechizo de la derecha orbita alrededor de este
			for k in maxi(1, int(c.i2)):
				var q: Dictionary = c.p.duplicate()
				q["_padre"] = self
				q.duracion = maxf(float(q.duracion), float(p.duracion))
				q.orbita = 0.0
				partida.crear_proyectil(q, position, Vector2.from_angle(TAU * k / maxf(1.0, float(c.i2))), objetivo)

func _cachear() -> void:
	_c = {"meteorito": C_CAER, "frasco": C_CAER, "agujero_negro": C_AGUJERO, "serpiente": C_SERPIENTE,
		"bumeran": C_BUMERAN, "mariposa": C_MARIPOSA, "fuego_fatuo": C_FATUO, "rayo_continuo": C_CONTINUO,
		"chorro": C_CONTINUO, "aliento": C_CONTINUO, "mina": C_MINA, "nova": C_NOVA, "burbuja": C_ESTATICO}.get(p.comp, C_NORMAL)
	if _padre != null:
		_c = C_SATELITE
	_orbita = float(p.orbita)
	_orbita_r = float(p.orbita_radio) * Datos.PX
	_giro_seg = float(p.f2) if _c == C_FATUO else float(p.giro) * float(p.velocidad)
	_dps = bool(p.dps) or _c in [C_CONTINUO, C_ESTATICO]
	_gira_sprite = p.comp in ["espada", "flecha"]
	_r_golpe_px = _radio_golpe * Datos.PX

## 2.1.8: en el estilo "Original" la bala lleva el rastro de partículas del juego original (en lugar de la estela
## dibujada del estilo "Remaster"); el cuerpo brillante se queda, un poco más discreto.
## Elemento del hechizo según los cristales de la varita (como en el original: fuego, rayo, hielo, veneno, limo)
func elemento() -> String:
	if bool(p.get("veneno", false)):
		return "Venom"
	if float(p.get("quemar", 0.0)) > 0.0:
		return "Fire"
	if p.has("trueno") or p.has("cadena_dano"):
		return "Thunder"
	if float(p.get("congelar", 0.0)) > 0.0:
		return "Frozen"
	if p.has("lento"):
		return "Mucus"
	return "Player"

func _poner_rastro(esc: float) -> void:
	if partida == null or partida.fx_orig == null or not partida.fx_orig.activo():
		return
	if _c in [C_CONTINUO, C_ESTATICO, C_MINA] or p.comp in ["explosion", "laser", "tormenta", "nova", "supernova"]:
		return
	if _estela:
		_estela.visible = false
	if _glow:
		_glow.modulate.a = 0.55
	var elem := elemento()
	_rastro_fx = partida.fx_orig.rastro(self, int(p.get("familia", 0)), elem, clampf(esc, 0.6, 2.0))

func _crear_visual(esc: float) -> void:
	esc *= Opciones.escala_hechizos()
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
			if not _orbitar(delta):
				position += dir * vel * delta
			_nucleo.rotation += delta * 5.0
			_zona_dps(delta, float(p.radio), true)
		C_SERPIENTE:
			if _orbitar(delta):
				position += Vector2.from_angle(_angulo_orbita).rotated(PI * 0.5) * sin(_t * 8.0) * 6.0
			else:
				_buscar(delta, 90.0)
				position += dir.rotated(sin(_t * 8.0) * 0.6) * vel * delta
			_zona_dps(delta, _radio_golpe, false)
		C_BUMERAN:
			if _orbitar(delta):
				# en órbita no vuelve a la mano: gira alrededor del mago y vuelve a cortar cada medio segundo
				if int(_t * 2.0) != int((_t - delta) * 2.0):
					golpeados.clear()
			else:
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
		C_CONTINUO:
			_continuo(delta)
		C_MINA:
			if not _orbitar(delta) and _t < 0.4:
				position += dir * vel * delta
			if partida.choque_en(position, 1.0 * Datos.PX, {}) != null or vida <= 0.0:
				_explotar(position, maxf(1.5, float(p.radio)))
				_acabar_en(position, true)
				return
		C_NOVA:
			if not _orbitar(delta):
				position += dir * vel * delta
			_nucleo.rotation += delta * 4.0
			if _t >= (_disparos_nova + 1) * maxf(0.15, float(p.f2)) and _disparos_nova < maxi(1, int(p.i1)):
				_disparos_nova += 1
				var e: Enemigo = partida.enemigo_mas_cercano(position, 8.0 * Datos.PX)
				if e:
					var q := p.duplicate()
					q.comp = "bala"; q.dano = float(p.dano) * float(p.i2) / 100.0
					q.velocidad = 16.0; q.duracion = 1.0; q.cargas = []
					partida.crear_proyectil(q, position, (e.position - position).normalized(), e.position)
		C_ESTATICO:
			# Burbuja de agua condensada: crece y daña más cada segundo (con Órbita, gira alrededor del mago)
			_orbitar(delta)
			_radio_zona *= 1.0 + float(p.f2) / 100.0 * delta
			p.dano = float(p.dano) * (1.0 + float(p.f3) / 100.0 * delta)
			_nucleo.scale = Vector2.ONE * _radio_zona * Datos.PX / 128.0 * 2.2
			_glow.scale = _nucleo.scale * 1.3
			_zona_dps(delta, _radio_zona, false)
		C_SATELITE:
			if is_instance_valid(_padre) and _padre.vivo:
				_angulo_orbita += 6.0 * delta
				position = _padre.position + Vector2.from_angle(_angulo_orbita) * 0.9 * Datos.PX
			else:
				_padre = null
				_c = C_NORMAL
		C_MARIPOSA:
			if not _orbitar(delta):
				_buscar(delta, 70.0)
				position += dir.rotated(sin(_t * 10.0 + float(get_instance_id() % 7)) * 0.5) * vel * delta
		_:
			if not _orbitar(delta):
				if _giro_seg > 0.0:
					_buscar(delta, _giro_seg)
				position += dir * vel * delta
	if _gira_sprite:
		rotation = dir.angle()
	if p.has("cadena_dano"):
		_t_cadena -= delta
		if _t_cadena <= 0.0:
			_t_cadena = maxf(0.1, float(p.get("cadena_cada", 0.2)))
			# 2.1.18.4: como en el original, un rayo une este hechizo con el anterior (o con el mago si ya no
			# está) y daña todo lo que hay en medio. Antes solo dañaba lo que tocaba el hechizo y casi nunca se veía.
			var otro: Vector2 = enlace.position if is_instance_valid(enlace) and enlace.vivo and enlace != self else partida.jugador.position + Vector2(0, -0.6 * Datos.PX)
			if otro.distance_to(position) < 9.0 * Datos.PX:
				partida.rayo(position, otro, Color(0.6, 0.85, 1.0), 4.0)
				var medio := (position + otro) * 0.5
				for e: Enemigo in partida.enemigos_cerca(medio, position.distance_to(otro) * 0.5 + 1.6 * Datos.PX):
					if not e.vivo:
						continue
					var q := Geometry2D.get_closest_point_to_segment(e.position, position, otro)
					if q.distance_to(e.position) < 0.8 * Datos.PX + e.radio * Datos.PX:
						e.recibir(float(p.cadena_dano), Vector2.ZERO, false)
	if p.get("teleporte_medio", false) and not _teleportado and vida < float(p.duracion) * 0.5:
		_teleportado = true
		var e2: Enemigo = partida.enemigo_mas_cercano(position + Vector2.from_angle(randf() * TAU) * 200.0, 8.0 * Datos.PX)
		if e2:
			position = e2.position + Vector2.from_angle(randf() * TAU) * 60.0
			partida.chispa(position, _color, 2.0)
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

## Órbita (y Autorrastreo / Órbita libre): el hechizo gira alrededor del mago en lugar de seguir su trayectoria.
## 2.1.18.3: antes solo lo hacían los proyectiles normales; la serpiente, el bumerán, la mariposa, el agujero negro,
## la nova y la mina ignoraban el modificador y salían volando.
func _orbitar(delta: float) -> bool:
	if _orbita <= 0.0:
		return false
	_angulo_orbita += maxf(vel, 4.0 * Datos.PX) / maxf(1.0, _orbita_r) * delta
	position = partida.jugador.position + Vector2.from_angle(_angulo_orbita) * _orbita_r
	dir = Vector2.from_angle(_angulo_orbita + PI * 0.5)
	return true

func _buscar(delta: float, grados_seg: float) -> void:
	var e: Enemigo = partida.enemigo_mas_cercano(position, 8.0 * Datos.PX, golpeados)
	if e == null:
		return
	var quiere := (e.position - position).normalized()
	var ang := dir.angle_to(quiere)
	var maxg := deg_to_rad(grados_seg) * delta
	dir = dir.rotated(clampf(ang, -maxg, maxg))

var _rotos_golpeados := {}
func _chocar() -> void:
	# 2.1.16: los objetos rompibles del mapa paran el hechizo como en el original (salvo que atraviese o rebote)
	if partida.rompibles and not en_el_aire_proyectil() and partida.rompibles.golpear(position, _r_golpe_px, float(p.dano), false, _rotos_golpeados):
		if p.comp == "bomba":
			_explotar(position, maxf(1.4, float(p.radio)))
			_acabar_en(position, true)
			return
		if penetracion > 0:
			penetracion -= 1
		elif rebotes > 0:
			rebotes -= 1
			dir = dir.rotated(randf_range(2.0, 4.2))
		else:
			_fin()
			return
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
			_acabar_en(position, true)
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
	if v != null and v.pasivos.has("ashir") and randf() < 0.2:
		e.recibir(float(v.pasivos.ashir) * 4.0, Vector2.ZERO, false)
		partida.rayo(e.position + Vector2(-30, -30), e.position + Vector2(30, 30), Color(1, 0.9, 0.5), 5.0)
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
		e.lento = maxf(e.lento, float(p.lento))
	if p.comp == "absorcion" and v != null and not golpeados.has(-1):
		golpeados[-1] = true
		v.mp = minf(v.mp_max, v.mp + float(Datos.hechizos.get(int(p.hechizo), {}).get("mpCost", 0)))
	if p.comp == "arpon":
		e.quemadura = 3.0
		e.quemadura_dps = maxf(e.quemadura_dps, float(p.f2))
		# puntas de arpón (0.18)
		var rr: Dictionary = partida.rel
		if rr.has("arpon_pct"):
			e.recibir(dano * float(rr.arpon_pct) / 100.0, Vector2.ZERO, false, false)
		if rr.has("arpon_veneno"):
			e.quemadura = maxf(e.quemadura, float(rr.arpon_veneno))
			e.quemadura_dps = maxf(e.quemadura_dps, dano * 0.2)
			e.quemadura_veneno = true
		if rr.has("arpon_hielo") and not e.es_jefe:
			e.congelado = maxf(e.congelado, float(rr.arpon_hielo))
		if rr.has("arpon_fuego"):
			e.quemadura = maxf(e.quemadura, 3.0)
			e.quemadura_dps = maxf(e.quemadura_dps, e.vida_max * float(rr.arpon_fuego[1 if e.es_jefe else 0]) / 100.0)
		if rr.has("arpon_rayo"):
			var ya_r := {e.get_instance_id(): true}
			var desde := e.position
			var d2 := dano
			for k in 4:
				var sig: Enemigo = partida.enemigo_mas_cercano(desde, 4.0 * Datos.PX, ya_r)
				if sig == null:
					break
				d2 *= float(rr.arpon_rayo) / 100.0
				ya_r[sig.get_instance_id()] = true
				partida.impacto(sig.position, Color(0.6, 0.8, 1.0))
				sig.recibir(d2, Vector2.ZERO, false)
				desde = sig.position
	if crit and p.has("atraccion"):
		var n := 0
		for o: Enemigo in partida.enemigos_cerca(e.position, float(p.atraccion[0]) * Datos.PX):
			if o != e and o.vivo and n < int(p.atraccion[1]):
				n += 1
				o.position = o.position.move_toward(e.position, 80.0)
				o.recibir(dano, Vector2.ZERO, true)
	if not e.vivo and p.has("colapso"):
		var reparto := e.vida_max * float(p.colapso) / 100.0
		var cerca: Array = partida.enemigos_cerca(e.position, 2.5 * Datos.PX)
		for o: Enemigo in cerca:
			if o.vivo:
				o.recibir(reparto / maxf(1.0, cerca.size()), Vector2.ZERO, false)
	for c in p.get("cargas", []):
		if c.trig == "eco" and _ecos < maxi(1, int(c.i2)):
			_ecos += 1
			var sig: Enemigo = partida.enemigo_mas_cercano(e.position, 7.0 * Datos.PX, {e.get_instance_id(): true})
			var hacia: Vector2 = (sig.position - e.position).normalized() if sig else dir
			partida.crear_proyectil(c.p, e.position, hacia, sig.position if sig else e.position + hacia * 200.0)
	if float(p.congelar) > 0 and not e.es_jefe:
		e.congelado = maxf(e.congelado, float(p.congelar))
	if float(p.quemar) > 0:
		e.quemadura = float(p.quemar_seg)
		e.quemadura_dps = float(p.dano) * float(p.quemar) / 100.0
		e.quemadura_veneno = bool(p.get("veneno", false))
	Sonido.efecto(str(p.sonido_impacto), -10, 0.06)
	partida.impacto(e.position + Vector2(0, -e.radio * Datos.PX), _color, 1.0, int(p.get("familia", 0)), elemento())

func _zona_dps(delta: float, radio_m: float, atrae: bool) -> void:
	_tick -= delta
	if _tick <= 0 and partida.rompibles:
		partida.rompibles.golpear(position, radio_m * Datos.PX, float(p.dano), true)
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
	partida.explosion(en, radio_m, _color, int(p.get("familia", 0)), elemento())
	Sonido.efecto(str(p.sonido_impacto), -6, 0.05)
	for e: Enemigo in partida.enemigos_cerca(en, radio_m * Datos.PX + 40.0):
		if e.vivo and e.position.distance_to(en) <= radio_m * Datos.PX + e.radio * Datos.PX:
			_danar(e, (e.position - en).normalized())

func _rayo() -> void:
	var largo := 8.5 * Datos.PX * float(p.get("escala", 1.0))
	var fin := position + dir * largo
	partida.rayo(position, fin, _color, 10.0)
	if partida.rompibles:   # 2.1.17: los rayos también rompen objetos
		partida.rompibles.golpear_segmento(position, fin, 12.0, float(p.dano))
	for e: Enemigo in partida.enemigos_cerca(position + dir * largo * 0.5, largo * 0.55):
		if not e.vivo:
			continue
		var q := Geometry2D.get_closest_point_to_segment(e.position, position, fin)
		if q.distance_to(e.position) < e.radio * Datos.PX + 12.0:
			_danar(e, dir)

## Lanzamiento continuo (Rayo desintegrador, Chorro de alta presión, Aliento de dragón): sale del mago hacia el objetivo.
func _continuo(delta: float) -> void:
	position = partida.jugador.position + Vector2(0, -0.6 * Datos.PX)
	var e: Enemigo = partida.enemigo_mas_cercano(position, 9.0 * Datos.PX)
	if e == null and partida.objetivo_puntero is Enemigo and is_instance_valid(partida.objetivo_puntero):
		e = partida.objetivo_puntero   # 2.1.17: sin enemigos, el chorro va a la caja marcada
	if e:
		dir = dir.slerp((e.position - position).normalized(), minf(1.0, delta * 10.0))
	var largo := (5.0 if p.comp == "aliento" else 8.0) * Datos.PX * float(p.get("escala", 1.0))
	var fin := position + dir * largo
	_linea.clear_points()
	_linea.add_point(position)
	_linea.add_point(fin)
	_linea.width = (18.0 if p.comp != "aliento" else 46.0) * (0.85 + sin(_t * 30.0) * 0.15)
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = maxf(0.08, float(p.intervalo_dps))
	var ancho := (0.5 if p.comp != "aliento" else 1.6) * Datos.PX
	if partida.rompibles:
		partida.rompibles.golpear_segmento(position, fin, ancho, float(p.dano))
	for o: Enemigo in partida.enemigos_cerca(position + dir * largo * 0.5, largo * 0.6):
		if not o.vivo:
			continue
		var q := Geometry2D.get_closest_point_to_segment(o.position, position, fin)
		var tolerancia := ancho * (q.distance_to(position) / largo if p.comp == "aliento" else 1.0) + o.radio * Datos.PX
		if q.distance_to(o.position) < tolerancia:
			_danar(o, dir)

## Espada Rompemagia: tajo en arco alrededor del mago que también borra balas enemigas.
func _tajo() -> void:
	var r := maxf(2.3, float(p.radio)) * Datos.PX
	var c: Vector2 = partida.jugador.position
	partida.anillo(c + dir * r * 0.4, r / Datos.PX * 0.6, _color)
	if partida.rompibles:
		partida.rompibles.golpear(c + dir * r * 0.5, r * 0.6, float(p.dano), true)
	for e: Enemigo in partida.enemigos_cerca(c, r + 40.0):
		var d: Vector2 = e.position - c
		if e.vivo and d.length() < r + e.radio * Datos.PX and absf(dir.angle_to(d)) < deg_to_rad(maxf(60.0, float(p.abanico)) * 0.5):
			_danar(e, d.normalized())
	partida.borrar_balas(c, r)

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
			_acabar_en(objetivo, true)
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
	if float(p.get("suspender", 0.0)) > 0.0:
		vida = float(p.suspender)
		p.suspender = 0.0
		vel = 0.0
		return
	if p.comp == "supernova" or p.comp == "nova":
		_explotar(position, 3.0 if p.comp == "supernova" else 1.2)
	_efectos_finales()
	if p.comp == "bomba":
		_explotar(position, maxf(1.4, float(p.radio)))
	_morir(true)

## Lo que pasa al terminar un hechizo (Cristal de trueno, Teletransportación final, Dueto, Fuegos artificiales,
## Separación, monedas). 2.1.18.4: también los que terminan de golpe (Láser, Explosión arcana, Tormenta, Adava,
## Rompemagia, Meteorito, Frasco, Mina, Bomba); antes esos modificadores no hacían nada con ellos.
var _finalizado := false
func _efectos_finales() -> void:
	if _finalizado:
		return
	_finalizado = true
	if p.has("trueno") and randf() * 100.0 < float(p.trueno[2]):
		var d := float(p.dano)
		p.dano = d * float(p.trueno[1]) / 100.0
		_explotar(position, float(p.trueno[0]))
		p.dano = d
		partida.rayo(position + Vector2(0, -320), position, Color(0.7, 0.85, 1.0), 8.0)
	if p.get("teleporte", false) and position.distance_to(partida.jugador.position) < 8.0 * Datos.PX:
		partida.jugador.position = position
	if int(p.get("monedas", 0)) > 0:
		for k in mini(int(p.monedas), 12):
			partida._soltar("oro", position + Vector2.from_angle(randf() * TAU) * randf_range(10, 50), 1)
		if int(p.monedas) > 12:
			partida.oro += int(p.monedas) - 12
	for c in p.get("cargas", []):
		match c.trig:
			"dueto":
				var q: Dictionary = c.p.duplicate()
				q.dano = float(q.dano) + float(p.dano) * float(c.i2) / 100.0
				var e: Enemigo = partida.enemigo_mas_cercano(position, 8.0 * Datos.PX)
				var hacia: Vector2 = (e.position - position).normalized() if e else dir
				partida.crear_proyectil(q, position, hacia, e.position if e else position + hacia * 200.0)
			"fuegos":
				for k in maxi(1, int(c.i2)):
					var q: Dictionary = c.p.duplicate()
					q.dano = float(q.dano) * float(c.i3) / 100.0
					var hacia := Vector2.from_angle(TAU * k / maxf(1.0, float(c.i2)))
					partida.crear_proyectil(q, position, hacia, position + hacia * 200.0)
	if int(p.separar) > 0:
		for i in int(p.separar):
			var q := p.duplicate()
			q.separar = 0
			q.dano = float(p.dano) * float(p.separar_pct) / 100.0
			q.duracion = maxf(0.4, float(p.duracion) * 0.5)
			q.escala = float(p.escala) * 0.7
			q.orbita = 0.0
			partida.crear_proyectil(q, position, dir.rotated(TAU * i / float(p.separar)), position)

## Termina un hechizo instantáneo o que explota, con sus efectos finales en "en" (donde acaba).
func _acabar_en(en: Vector2, destello: bool) -> void:
	position = en
	_efectos_finales()
	_morir(destello)

func _morir(destello: bool) -> void:
	if not vivo:
		return
	vivo = false
	visible = false
	if _estela:
		_estela.clear_points()
	if _rastro_fx and partida and partida.fx_orig:
		partida.fx_orig.soltar_rastro(_rastro_fx)
	_rastro_fx = null
	if destello and partida and not (partida.fx_orig and partida.fx_orig.activo()):
		partida.chispa(position, _color)

## 2.1.16: los que caen del cielo (meteoros, etc.) no chocan con las cajas por el camino
func en_el_aire_proyectil() -> bool:
	return str(p.get("comp", "")) in ["meteorito", "frasco", "tormenta", "caer"]
