class_name Enemigo
extends Node2D
## Enemigo del primer piso con sus sprites originales. Las piezas que en el original se mueven
## por transformaciones (patas, saltos, rebotes) se animan aquí por código.

var clave := ""
var ia := "caminar"
var vida := 10.0
var vida_max := 10.0
var velocidad := 1.5
var radio := 0.45
var empuje_ratio := 1.0
var es_elite := false
var es_jefe := false
var es_final := false
var vuela := false
var dano_contacto := 5.0
var vivo := true
var congelado := 0.0
var lento := 0.0
var quemadura := 0.0
var quemadura_dps := 0.0
var quemadura_veneno := false   # 2.1.18.3: veneno (verde) o fuego (naranja): se ve en el enemigo
var _t_burbuja := 0.0
var empuje := Vector2.ZERO
var partida: Node = null

var _spr: Sprite2D
var _sombra: Sprite2D
var _frames: Array[Texture2D] = []
var _patas: Array[Line2D] = []
var _t := 0.0
var _estado := 0
var _estado_t := 0.0
var _dir := Vector2.ZERO
var _altura := 0.0
var _tam := 1.0
var _golpe := 0.0
var _fase_furia := false
var _escala_base := 1.0
var _estado_t_caida := -1.0
# 0.8: jefes con fases y hojas del Spine original
var fase := 0
var _patron := ""
var _patrones: Array = []
var _aux := 0.0
var _aux2 := 0
var _lluvia: Array = []          # [{pos, t}] golpes avisados
var _hoja: Dictionary = {}       # nombre -> {tex, cols, frames, w, h, pivot}
var _hoja_anim := ""
var _hoja_fps := 10.0
var _anims: Dictionary = {}
var es_segador := false
var _tope_dps := 0.0
var _reserva := 0.0
var _fuga := 0.0
var _barra_vida: Line2D

## 2.1.17: élites que sueltan crías en el original (el Incubador): cada cierto tiempo, 2 crías a su lado
var _cria_t := 4.0
# 2.1.19: enemigos de Enter the Gungeon (colaboración del original): cada uno con su arma
var arma: Dictionary = {}
var _rafaga := 0
var _rafaga_t := 0.0
var _rafaga_dir := Vector2.ZERO
var _apunta: Line2D
var _jug_prev := Vector2.ZERO
var _jug_vel := Vector2.ZERO
func _invocar_crias(delta: float) -> void:
	var d: Dictionary = Datos.enemigos.get(clave, {})
	if not d.has("crias") or partida == null:
		return
	_cria_t -= delta
	if _cria_t > 0.0:
		return
	_cria_t = float(d.get("invoca_cada", 7.0))
	var crias: Array = d.crias
	if crias.is_empty() or partida.enemigos.size() > int(Datos.b("combate", "tope_enemigos", 260)):
		return
	for i in 2:
		partida._crear_enemigo(str(crias[randi() % crias.size()]), position + Vector2.from_angle(randf() * TAU) * 1.5 * Datos.PX, 1.0, false)

func configurar(k: String, minuto: float, mult_vida: float, elite: bool) -> void:
	clave = k
	var d: Dictionary = Datos.enemigos.get(k, {})
	ia = str(d.get("ia", "caminar"))
	es_jefe = int(d.get("tipo", 3)) == 5
	es_elite = elite or int(d.get("tipo", 3)) == 4
	es_segador = ia == "segador"
	vuela = bool(d.get("vuela", false)) or ia == "volar"
	var esc_min := 1.0 + float(Datos.b("enemigos", "vida_por_minuto", 0.06)) * minuto
	# 2.1.4: los jefes también se endurecen con el tiempo, como el resto (antes un jefe del minuto 20 tenía la vida del minuto 0)
	vida_max = float(d.get("vida", 20)) * mult_vida * esc_min
	if not es_segador:
		# 2.1.21: cada mapa aguanta más; en Mundo completo la vida ya sube piso a piso más abajo, así que usa la de antes
		vida_max *= Datos.dif("vida") * float(Datos.mapa().get("vida_mult_mundo" if Datos.recorrido() else "vida_mult", 1.0))
		# 2.1.5: las élites aguantan más (eran poco más que un enemigo grande)
		if es_elite and not es_jefe:
			vida_max *= float(Datos.b("enemigos", "mult_elite", 1.5))
		# 1.0: en Mundo completo la build se conserva de piso en piso, así que cada piso pega más fuerte
		if Datos.recorrido():
			vida_max *= 1.0 + (0.22 if es_jefe else 0.15) * float(Datos.mapa_id - 1)
	_patrones = d.get("patrones", [])
	arma = d.get("arma", {})
	_estado_t = randf_range(0.8, 2.0) if not arma.is_empty() else _estado_t
	_anims = d.get("anims", {})
	vida = vida_max
	var vmin: Dictionary = Datos.b("enemigos", "velocidad_minima", {})
	velocidad = maxf(float(d.get("velocidad", 1.0)), float(vmin.get(k, 0.0)))
	if velocidad <= 0.0:
		velocidad = 1.2
	empuje_ratio = maxf(0.0, float(d.get("empuje", 1.0)))  # negativo en el original = no se deja empujar
	var tams: Dictionary = Datos.b("enemigos", "tam", {})
	_tam = float(tams.get(k, d.get("tam", 1.0)))
	radio = _tam * 0.38
	dano_contacto = float(Datos.b("enemigos", "dano_contacto_jefe" if es_jefe else ("dano_contacto_elite" if es_elite else "dano_contacto"), 5)) * Datos.dif("dano") * float(Datos.mapa().get("dano_mult", 1.0))   # 2.1.21: cada mapa pega más
	if es_segador:
		dano_contacto = 9999.0 if k != "caracol" else 12.0
	if es_elite or es_jefe:
		vida_max *= float(Datos.MODOS.get(Datos.modo, [0, 1.0])[1])
		vida = vida_max   # 2.1.4: antes la vida actual se quedaba sin multiplicar y los jefes empezaban a medias
	if not es_segador:   # 2.1.27: +50 % de dificultad general (todos los mapas, dificultades y modos)
		vida_max *= float(Datos.b("enemigos", "dureza_vida", 1.0))
		vida = vida_max
		dano_contacto *= float(Datos.b("enemigos", "dureza_dano", 1.0))
	# 2.1.4: aguante de jefe. Con una build fuerte los jefes caían en 5 segundos: ahora el daño que reciben por segundo
	# tiene un tope (vida / ~30 s en normal) con una reserva de 3 s para los golpes fuertes; lo que pasa del tope
	# casi no hace daño (3 %). Una build mejor sigue notándose, pero el jefe dura y deja ver sus ataques.
	fijar_tope()
	if partida and partida.rel.has("sangre_furiosa"):
		set_meta("regen", float(partida.rel.sangre_furiosa))
	if d.has("hoja"):
		_cargar_hoja(str(d.hoja))
	else:
		_cargar_aspecto()

## Jefe del Spine original pre-renderizado: cada animación es una hoja con celdas iguales.
func _cargar_hoja(nombre: String) -> void:
	var meta: Dictionary = Datos._leer("res://assets/jefes/%s/meta.json" % nombre)
	_hoja_fps = float(meta.get("fps", 10))
	for a in meta.get("anims", {}):
		var m: Dictionary = meta.anims[a]
		_hoja[a] = {"tex": Datos.tex("res://assets/jefes/%s/%s.png" % [nombre, a]), "cols": int(m.cols), "frames": int(m.frames),
			"w": float(m.w), "h": float(m.h), "pivot": Vector2(float(m.pivot[0]), float(m.pivot[1]))}
	_sombra = Sprite2D.new()
	_sombra.texture = Datos.tex("res://assets/fx/shadowcircle.png")
	_sombra.modulate = Color(0, 0, 0, 0.35)
	_sombra.scale = Vector2(_tam * Datos.PX / 128.0 * 0.9, _tam * Datos.PX / 128.0 * 0.3)
	add_child(_sombra)
	_spr = Sprite2D.new()
	add_child(_spr)
	var a0: String = str(_anims.get("idle", _hoja.keys()[0] if not _hoja.is_empty() else ""))
	_poner_anim(a0)
	if _hoja.has(a0):
		var h: Dictionary = _hoja[a0]
		_escala_base = _tam * Datos.PX / maxf(h.w, h.h)
		_spr.scale = Vector2.ONE * _escala_base

func _poner_anim(a: String) -> void:
	if not _hoja.has(a) or a == _hoja_anim:
		return
	_hoja_anim = a
	var h: Dictionary = _hoja[a]
	_spr.texture = h.tex
	_spr.hframes = int(h.cols)
	_spr.vframes = int(ceili(float(h.frames) / float(h.cols)))
	_spr.frame = 0
	# el pivote (pies) de la animación queda en el origen del nodo
	_spr.offset = Vector2(h.w / 2.0 - h.pivot.x, h.h / 2.0 - h.pivot.y)

func _animar_hoja() -> void:
	if _hoja_anim == "":
		return
	var h: Dictionary = _hoja[_hoja_anim]
	_spr.frame = int(_t * _hoja_fps) % int(h.frames)

func _cargar_aspecto() -> void:
	var carpeta := clave
	if clave == "arana_roja":
		carpeta = "arana"
	var i := 0
	while true:
		var t := Datos.tex("res://assets/enemigos/%s/%d.png" % [carpeta, i])
		if t == null:
			break
		_frames.append(t)
		i += 1
	_sombra = Sprite2D.new()
	_sombra.texture = Datos.tex("res://assets/fx/shadowcircle.png")
	_sombra.modulate = Color(0, 0, 0, 0.32)
	add_child(_sombra)
	_spr = Sprite2D.new()
	add_child(_spr)
	if _frames.is_empty():
		return
	_spr.texture = _frames[0]
	var lado := float(maxi(_frames[0].get_width(), _frames[0].get_height()))
	_escala_base = _tam * Datos.PX / lado
	_spr.scale = Vector2.ONE * _escala_base
	_spr.offset = Vector2(0, -_frames[0].get_height() * 0.42)
	_sombra.scale = Vector2(_tam * Datos.PX / 128.0 * 0.85, _tam * Datos.PX / 128.0 * 0.32)
	if clave.begins_with("arana"):
		_montar_arana()
	if clave == "arana_roja":
		_spr.modulate = Color(1.0, 0.55, 0.5)
	if es_elite and not es_jefe and clave != "gusano":
		_spr.modulate = Color(1.0, 0.85, 0.55)

func _montar_arana() -> void:
	# cuerpo original (Monster1_01) + 8 patas articuladas dibujadas con líneas (en el original son piezas animadas)
	_spr.texture = _frames[0]
	_spr.offset = Vector2(0, -_frames[0].get_height() * 0.5)
	for k in 8:
		var l := Line2D.new()
		l.width = maxf(2.5, _tam * 3.2)
		l.default_color = Color(0.08, 0.06, 0.1)
		l.joint_mode = Line2D.LINE_JOINT_ROUND
		l.begin_cap_mode = Line2D.LINE_CAP_ROUND
		l.end_cap_mode = Line2D.LINE_CAP_ROUND
		l.points = PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
		add_child(l)
		move_child(l, 1)
		_patas.append(l)

func fijar_tope() -> void:
	_tope_dps = 0.0
	if es_jefe and not es_segador:
		_tope_dps = vida_max / (float(Datos.b("enemigos", "jefe_segundos_min", 30.0)) * sqrt(Datos.dif("vida")))
		_reserva = _tope_dps * 3.0
		_fuga = _tope_dps * 1.5

func actualizar(delta: float, objetivo: Vector2) -> void:
	_t += delta
	if _tope_dps > 0.0:
		_reserva = minf(_tope_dps * 3.0, _reserva + _tope_dps * delta)
		_fuga = minf(_tope_dps * 1.5, _fuga + _tope_dps * 0.5 * delta)
	if es_segador:
		congelado = 0.0
		lento = 0.0
		empuje = Vector2.ZERO
	if quemadura > 0:
		quemadura -= delta
		recibir(quemadura_dps * delta * (float(partida.rel.get("quem_mult", 1.0)) if partida else 1.0), Vector2.ZERO, false, false)
		if not vivo:
			return
		_t_burbuja -= delta
		if _t_burbuja <= 0.0 and partida:
			_t_burbuja = 0.55
			partida.chispa(position + Vector2(randf_range(-12, 12), -_tam * Datos.PX * 0.6), Color(0.55, 1.0, 0.3) if quemadura_veneno else Color(1.0, 0.55, 0.2), 0.6)
	if _golpe > 0:
		_golpe -= delta
		_spr.self_modulate = Color(1, 0.45, 0.45) if _golpe > 0 else Color.WHITE
	elif quemadura > 0:
		_spr.self_modulate = Color(0.7, 1.15, 0.55) if quemadura_veneno else Color(1.2, 0.8, 0.55)
	elif quemadura > -0.2:
		quemadura = -1.0
		_spr.self_modulate = Color.WHITE
	if congelado > 0:
		congelado -= delta
		_spr.self_modulate = Color(0.55, 0.8, 1.3)
		position += empuje * delta
		empuje = empuje.move_toward(Vector2.ZERO, 12.0 * Datos.PX * delta)
		return
	var hacia := objetivo - position
	var dist := hacia.length()
	var dir := hacia / maxf(dist, 0.001)
	var v := velocidad * Datos.PX
	if partida and partida.rel.has("enemigo_vel"):
		v *= 1.0 + float(partida.rel.enemigo_vel) / 100.0
	if has_meta("regen") and vida < vida_max:
		vida = minf(vida_max, vida + float(get_meta("regen")) * delta)
	var mov := Vector2.ZERO
	match ia:
		"caminar", "rapido":
			mov = dir * v
			_animar_ciclo(6.0)
		"rodar":
			mov = dir * v
			_spr.rotation += dir.x * delta * 4.0
		"saltar", "saltar_disparo":
			mov = _ia_salto(delta, dir, v)
		"embestir":
			mov = _ia_embestida(delta, dir, v)
		"disparar":
			mov = _ia_tirador(delta, dir, dist, v)
		"pistolero":
			mov = _ia_pistolero(delta, dir, dist, v, objetivo)
		"kamikaze":
			mov = _ia_kamikaze(delta, dir, dist, v)
		"volar":
			mov = (dir + dir.orthogonal() * sin(_t * 2.0) * 0.6).normalized() * v
			_altura = 18.0 + sin(_t * 3.0) * 6.0
		"elite_carga":
			mov = _ia_elite(delta, dir, v)
			_invocar_crias(delta)
		"jefe_salto":
			mov = _ia_jefe(delta, dir, dist, v, objetivo)
		"jefe_fases":
			mov = _ia_fases(delta, dir, dist, v, objetivo)
		"segador":
			# acelera sin parar y atraviesa todo (el caracol de la maldición no)
			if clave != "caracol":
				velocidad += delta * 0.08
			mov = dir * v
			_spr.rotation = sin(_t * 3.0) * 0.15
			_altura = 10.0 + sin(_t * 2.5) * 6.0
	if not _hoja.is_empty():
		_animar_hoja()
	if (es_elite or es_jefe) and not es_segador and partida and partida.rel.has("observacion"):
		if _barra_vida == null:
			_barra_vida = Line2D.new()
			_barra_vida.width = 6.0
			_barra_vida.default_color = Color(1.0, 0.3, 0.35)
			add_child(_barra_vida)
		var ancho := 60.0 * clampf(vida / vida_max, 0.0, 1.0)
		var y := -_tam * Datos.PX * 1.1 - 20.0
		_barra_vida.points = PackedVector2Array([Vector2(-30, y), Vector2(-30 + ancho, y)])
	if lento > 0.0:
		lento -= delta
		mov *= 0.5
		_spr.self_modulate = Color(0.7, 1.0, 0.6)
	position += mov * delta + empuje * delta
	empuje = empuje.move_toward(Vector2.ZERO, 14.0 * Datos.PX * delta)
	if absf(mov.x) > 1.0 and ia != "rodar":
		_spr.flip_h = (mov.x < 0) if not _hoja.is_empty() else (mov.x > 0)
	_spr.position.y = -_altura
	var centro := Vector2(0, -_tam * Datos.PX * 0.42 - _altura)
	var largo := _tam * Datos.PX * 0.55
	for i in _patas.size():
		var lado := -1.0 if i < 4 else 1.0
		var k := i % 4
		var osc := sin(_t * 14.0 + i * 1.7) * 0.25 if mov.length() > 1.0 else sin(_t * 2.0 + i) * 0.04
		var ang := deg_to_rad(-45.0 + k * 32.0) + osc
		var d := Vector2(cos(ang) * lado, sin(ang))
		var rodilla := centro + d * largo * 0.6 + Vector2(0, -largo * 0.35)
		var pie := centro + d * largo * 1.15 + Vector2(0, largo * 0.25)
		_patas[i].points = PackedVector2Array([centro, rodilla, pie])

func _animar_ciclo(fps: float) -> void:
	if _frames.size() >= 3 and not clave.begins_with("arana"):
		var n := 3 if clave.begins_with("seta") else _frames.size()
		_spr.texture = _frames[int(_t * fps) % n]
	else:
		var s := 1.0 + sin(_t * fps) * 0.05
		_spr.scale = Vector2(_escala_base * (2.0 - s), _escala_base * s)

func _ia_salto(delta: float, dir: Vector2, v: float) -> Vector2:
	# limos: se agachan, saltan hacia el jugador y caen
	_estado_t -= delta
	match _estado:
		0:
			# recién caído: aplastado un instante; luego normal
			_spr.texture = _frames[2] if (_frames.size() > 2 and _t - _estado_t_caida < 0.16) else _frames[0]
			var sq := 1.0 + sin(_t * 6.0) * 0.05
			_spr.scale = Vector2(_escala_base * (2.0 - sq), _escala_base * sq)
			if _estado_t <= 0:
				_estado = 1
				_estado_t = 0.55
				_dir = dir
				if ia == "saltar_disparo" and randf() < 0.35:
					_estado = 2
					_estado_t = 0.7
			return Vector2.ZERO
		1:
			_spr.texture = _frames[1] if _frames.size() > 1 else _frames[0]
			_altura = sin((1.0 - _estado_t / 0.55) * PI) * 22.0
			if _estado_t <= 0:
				_estado = 0
				_estado_t = randf_range(0.35, 0.7)
				_estado_t_caida = _t
				_altura = 0
				_spr.scale = Vector2.ONE * _escala_base
			return _dir * v * 1.8
		2:
			_spr.texture = _frames[3] if _frames.size() > 3 else _frames[0]
			if _estado_t <= 0.2 and _estado_t + delta > 0.2:
				_spr.texture = _frames[4] if _frames.size() > 4 else _frames[0]
				if partida:
					partida.bala_enemiga(position, dir, 5.5)
			if _estado_t <= 0:
				_estado = 0
				_estado_t = 0.6
	return Vector2.ZERO

func _ia_embestida(delta: float, dir: Vector2, v: float) -> Vector2:
	_estado_t -= delta
	if _estado == 0:
		if _estado_t <= 0:
			_estado = 1
			_estado_t = 0.6
			_dir = dir
		return dir * v * 0.5
	if _estado == 1:
		_spr.position.x = randf_range(-2, 2)
		if _estado_t <= 0:
			_estado = 2
			_estado_t = 0.7
			Sonido.efecto("SE_Monster16_Charge", -10, 0.3)
		return Vector2.ZERO
	if _estado_t <= 0:
		_estado = 0
		_estado_t = randf_range(2.0, 3.5)
	return _dir * v * 5.0

func _ia_tirador(delta: float, dir: Vector2, dist: float, v: float) -> Vector2:
	_estado_t -= delta
	var sq := 1.0 + sin(_t * 5.0) * 0.06
	_spr.scale = Vector2(_escala_base * (2.0 - sq), _escala_base * sq)
	if _estado_t <= 0:
		_estado_t = randf_range(2.0, 3.0)
		if dist < 11.0 * Datos.PX and partida:
			partida.bala_enemiga(position + Vector2(0, -20), dir, 5.0)
	var ideal := 5.5 * Datos.PX
	if dist > ideal:
		return dir * v
	return -dir * v * 0.6

## 2.1.19: tiradores de Enter the Gungeon. "arma" (datos): patron (simple, rafaga, abanico, anillo, huevo, cadena),
## n, abanico (grados), cada (s), vel (m/s), dist (m, distancia que mantienen), prever (apuntan a donde vas),
## apuntar (s de mira láser antes del disparo, francotirador), teleporte, invisible.
func _ia_pistolero(delta: float, dir: Vector2, dist: float, v: float, objetivo: Vector2) -> Vector2:
	_estado_t -= delta
	if delta > 0.0:
		_jug_vel = _jug_vel.lerp((objetivo - _jug_prev) / delta, minf(1.0, delta * 6.0)) if _jug_prev != Vector2.ZERO else Vector2.ZERO
	_jug_prev = objetivo
	_animar_ciclo(8.0)
	if vuela:
		_altura = 18.0 + sin(_t * 3.0) * 6.0
	# ráfaga en curso
	if _rafaga > 0:
		_rafaga_t -= delta
		if _rafaga_t <= 0.0:
			_rafaga -= 1
			_rafaga_t = float(arma.get("rafaga_cada", 0.12))
			_tiro(_rafaga_dir.rotated(deg_to_rad(randf_range(-6, 6))))
	# invisible (Bala fantasmal): se desvanece entre disparos y reaparece para disparar
	if arma.get("invisible", false):
		_spr.modulate.a = lerpf(_spr.modulate.a, 0.12 if _estado_t > 0.9 else 1.0, minf(1.0, delta * 6.0))
	var desde := position + Vector2(0, -_tam * Datos.PX * 0.4 - _altura)
	var apuntar := float(arma.get("apuntar", 0.0))
	if apuntar > 0.0 and _estado_t <= apuntar and _estado_t > 0.0 and dist < 12.0 * Datos.PX:
		if _apunta == null:
			_apunta = Line2D.new()
			_apunta.width = 2.0
			_apunta.default_color = Color(1.0, 0.2, 0.2, 0.7)
			_apunta.top_level = true
			add_child(_apunta)
		_apunta.visible = true
		_apunta.points = PackedVector2Array([desde, objetivo])
		return Vector2.ZERO
	elif _apunta:
		_apunta.visible = false
	if _estado_t <= 0.0:
		_estado_t = float(arma.get("cada", 2.0)) * randf_range(0.85, 1.15)
		if dist < 12.0 * Datos.PX and partida:
			var meta := objetivo
			if arma.get("prever", false):
				meta += _jug_vel * clampf(dist / (float(arma.get("vel", 6.0)) * Datos.PX), 0.0, 1.2)
			var d2 := (meta - desde).normalized()
			_disparar_arma(desde, d2, dist)
			if arma.get("teleporte", false) and randf() < 0.45:
				partida.chispa(position, Color(1.0, 0.85, 0.3), 1.5)
				position = objetivo + Vector2.from_angle(randf() * TAU) * randf_range(4.0, 6.5) * Datos.PX
				partida.chispa(position, Color(1.0, 0.85, 0.3), 1.5)
	var ideal := float(arma.get("dist", 5.0)) * Datos.PX
	if dist > ideal:
		return dir * v
	if dist < ideal * 0.6:
		return -dir * v * 0.7
	return dir.orthogonal() * v * 0.5 * (1.0 if int(get_instance_id()) % 2 == 0 else -1.0)

func _tiro(d: Vector2) -> void:
	var desde := position + Vector2(0, -_tam * Datos.PX * 0.4 - _altura)
	partida.bala_enemiga(desde, d, float(arma.get("vel", 6.0)))

func _disparar_arma(desde: Vector2, d: Vector2, dist: float) -> void:
	var n := int(arma.get("n", 1))
	match str(arma.get("patron", "simple")):
		"rafaga":
			_rafaga = n
			_rafaga_t = 0.0
			_rafaga_dir = d
		"abanico":
			var ab := deg_to_rad(float(arma.get("abanico", 40.0)))
			for k in n:
				partida.bala_enemiga(desde, d.rotated(-ab * 0.5 + ab * k / maxf(1.0, n - 1.0)), float(arma.get("vel", 6.0)) * randf_range(0.9, 1.1))
		"anillo":
			var a0 := randf() * TAU
			for k in n:
				partida.bala_enemiga(desde, Vector2.from_angle(a0 + TAU * k / n), float(arma.get("vel", 5.0)))
		"huevo":
			# Kiki: un huevo lento que al romperse suelta un anillo de balas donde cae
			var vel := 4.0
			partida.bala_enemiga(desde, d, vel)
			var t := clampf(dist / (vel * Datos.PX), 0.4, 1.2)
			var donde := desde + d * vel * Datos.PX * t
			partida.get_tree().create_timer(t, false).timeout.connect(func():
				if partida and is_instance_valid(partida) and not partida.terminada:
					partida.chispa(donde, Color(1.0, 0.6, 0.3), 1.6)
					for k in n:
						partida.bala_enemiga(donde, Vector2.from_angle(TAU * k / n), 4.5))
		"cadena":
			# Artillero de cadena: barre a su alrededor con la cadena
			partida.anillo(position, 2.2, Color(0.8, 0.8, 0.85))
			if partida.jugador.position.distance_to(position) < 2.3 * Datos.PX:
				partida.jugador.recibir(dano_contacto)
			for k in n:
				partida.bala_enemiga(desde, d.rotated(deg_to_rad(-30.0 + 60.0 * k / maxf(1.0, n - 1.0))), 5.0)
		_:
			for k in n:
				partida.bala_enemiga(desde, d.rotated(deg_to_rad(randf_range(-4, 4))), float(arma.get("vel", 6.0)))

## 2.1.19: Monstruo granada y Banshee bomba: se lanzan contra ti y explotan al llegar (o al morir cerca).
func _ia_kamikaze(delta: float, dir: Vector2, dist: float, v: float) -> Vector2:
	_animar_ciclo(10.0)
	if vuela:
		_altura = 18.0 + sin(_t * 4.0) * 6.0
	_estado_t -= delta
	# la Banshee chilla: anillo de balas de vez en cuando
	if arma.get("chillido", false) and _estado_t <= 0.0:
		_estado_t = 3.5
		if dist < 9.0 * Datos.PX:
			for k in 8:
				partida.bala_enemiga(position, Vector2.from_angle(TAU * k / 8.0), 4.0)
	var r := float(arma.get("radio", 1.6)) * Datos.PX
	if dist < maxf(0.9 * Datos.PX, radio * Datos.PX + 20.0):
		partida.anillo(position, r / Datos.PX, Color(1.0, 0.5, 0.2))
		partida.chispa(position, Color(1.0, 0.6, 0.2), 2.5)
		Sonido.efecto("SE_Spell1012Explosion", -6, 0.1)
		if partida.jugador.position.distance_to(position) < r:
			partida.jugador.recibir(dano_contacto * float(arma.get("dano", 2.0)))
		for o in partida.enemigos_cerca(position, r):
			if o != self and o.vivo and o.position.distance_to(position) < r:
				o.recibir(o.vida_max * 0.3, (o.position - position).normalized() * 200.0, false, false)
		recibir(vida + 1.0, Vector2.ZERO, false, false)
		return Vector2.ZERO
	var acel := 1.0 + clampf(1.0 - dist / (6.0 * Datos.PX), 0.0, 1.0) * float(arma.get("acelera", 1.2))
	return dir * v * acel

func _ia_elite(delta: float, dir: Vector2, v: float) -> Vector2:
	_estado_t -= delta
	if _frames.size() > 0:
		_spr.texture = _frames[int(_t * (14.0 if _estado == 2 else 8.0)) % _frames.size()]
	match _estado:
		0:
			if _estado_t <= 0:
				_estado = 1
				_estado_t = 0.7
				_dir = dir
			return dir * v * 0.45
		1:
			if _estado_t <= 0:
				_estado = 2
				_estado_t = 1.0
			return Vector2.ZERO
		_:
			if _estado_t <= 0:
				_estado = 0
				_estado_t = randf_range(2.5, 4.0)
			return _dir * v * 1.6

func _ia_jefe(delta: float, dir: Vector2, dist: float, v: float, objetivo: Vector2) -> Vector2:
	# Jefe 1 (bola de carne): salta, cae sobre el jugador y suelta anillos de balas
	if not _fase_furia and vida < vida_max * 0.5:
		_fase_furia = true
		_spr.modulate = Color(1.15, 0.75, 0.7)
	var vel_salto := 1.4 if _fase_furia else 1.0
	_estado_t -= delta * vel_salto
	match _estado:
		0:
			_spr.scale = Vector2(_escala_base * (1.0 + sin(_t * 3) * 0.04), _escala_base * (1.0 - sin(_t * 3) * 0.04))
			_spr.texture = _frames[0]
			if _estado_t <= 0:
				_estado = 1
				_estado_t = 0.45
			return dir * v * 0.25
		1:
			_spr.scale = Vector2(_escala_base * 1.15, _escala_base * 0.85)
			if _estado_t <= 0:
				_estado = 2
				_estado_t = 1.1
				_dir = (objetivo - position) / 1.1
			return Vector2.ZERO
		2:
			var k := 1.0 - _estado_t / 1.1
			_altura = sin(k * PI) * 170.0
			_spr.scale = Vector2.ONE * _escala_base
			_spr.texture = _frames[1] if _frames.size() > 1 else _frames[0]
			_sombra.modulate.a = 0.32 * (1.0 - sin(k * PI) * 0.6)
			if _estado_t <= 0:
				_estado = 3
				_estado_t = 0.5
				_altura = 0
				Sonido.efecto("SE_Boss1_Land", 0, 0.2)
				if partida:
					partida.onda_jefe(position, 2.6 * _tam / 3.6, 16 if _fase_furia else 10, dano_contacto)
			return _dir * vel_salto
		_:
			_spr.scale = Vector2(_escala_base * 1.2, _escala_base * 0.8)
			if _estado_t <= 0:
				_estado = 0
				_estado_t = randf_range(1.0, 1.8)
			return Vector2.ZERO

# ---------------------------------------------------------------- jefes con fases (0.8)
## Cada jefe tiene patrones; a 66 % y 33 % de vida entra en otra fase: más patrones, más rápido.
func _ia_fases(delta: float, dir: Vector2, dist: float, v: float, objetivo: Vector2) -> Vector2:
	var nueva := 0
	if vida < vida_max * 0.33:
		nueva = 2
	elif vida < vida_max * 0.66:
		nueva = 1
	if nueva > fase:
		fase = nueva
		_spr.modulate = Color(1.0, 0.82 - fase * 0.12, 0.82 - fase * 0.15)
		if partida:
			partida.hud.aviso("¡Fase %d!" % (fase + 1))
			partida.cinematica("jefe_fase:%s:%d" % [clave, fase])
			Sonido.efecto("SE_Elite10_Roar1")
			partida.hud.sacudir(10.0)
			partida.pausa_impacto(0.08)
			Opciones.vibrar(80)
			partida.onda_jefe(position, 3.0, 12 + fase * 6, dano_contacto * 0.6)
	var rapidez := 1.0 + fase * 0.25
	_estado_t -= delta * rapidez
	_lluvia_tick(delta)
	if _estado == 0:
		if not _hoja.is_empty():
			_poner_anim(str(_anims.get("mover", _anims.get("idle", ""))))
		else:
			var sq := 1.0 + sin(_t * 4.0) * 0.05
			_spr.scale = Vector2(_escala_base * (2.0 - sq), _escala_base * sq)
		if _estado_t <= 0:
			var disp: Array = _patrones.slice(0, mini(_patrones.size(), fase + 2)) if fase < 2 else _patrones
			if disp.is_empty():
				disp = ["anillo"]
			_patron = str(disp[randi() % disp.size()])
			_estado = 1
			_estado_t = 0.55
			_aux = 0.0
			_aux2 = 0
			_dir = dir
			if not _hoja.is_empty():
				_poner_anim(str(_anims.get("ataque", _anims.get("idle", ""))))
		# si el jugador se aleja, el jefe acelera para no quedarse atrás
		var ritmo := 0.0
		if dist > 10.0 * Datos.PX:
			ritmo = 2.2
		elif dist > 6.0 * Datos.PX:
			ritmo = 1.2
		elif dist > 3.0 * Datos.PX:
			ritmo = 0.55
		return dir * maxf(v, 2.5 * Datos.PX if ritmo > 1.0 else 0.0) * ritmo
	if _estado == 1:
		# aviso antes de atacar
		_spr.scale = Vector2.ONE * _escala_base * (1.0 + sin(_t * 30.0) * 0.03)
		if _estado_t <= 0:
			_estado = 2
			_estado_t = {"anillo": 0.3, "abanico": 1.2, "espiral": 2.6, "embestida": 0.8, "lluvia": 0.4, "invocar": 0.4, "teleporte": 0.6}.get(_patron, 0.5)
			_empezar_patron(objetivo)
		return Vector2.ZERO
	# estado 2: patrón en curso
	var mov := _patron_tick(delta * rapidez, objetivo, v)
	if _estado_t <= 0:
		_estado = 0
		_estado_t = randf_range(1.4, 2.4) - fase * 0.3
	return mov

func _empezar_patron(objetivo: Vector2) -> void:
	if partida == null:
		return
	match _patron:
		"anillo":
			Sonido.efecto("SE_Boss1_Land", -4, 0.2)
			partida.onda_jefe(position, 2.0, 14 + fase * 6, dano_contacto * 0.5)
		"lluvia":
			Sonido.efecto("SE_Boss13_Stage3AttackWarning", -4)
			for i in 5 + fase * 3:
				var p := objetivo + Vector2.from_angle(randf() * TAU) * randf_range(0.0, 4.0) * Datos.PX
				if i == 0:
					p = objetivo
				partida.anillo(p, 1.3, Color(1.0, 0.3, 0.3))
				_lluvia.append({"pos": p, "t": 0.9 + i * 0.08})
		"invocar":
			Sonido.efecto("SE_Boss5_Portal", -4)
			# 2.1.17: cada jefe invoca sus crías del original; si no tiene, enemigos del mapa
			var ros: Array = Datos.enemigos.get(clave, {}).get("crias", [])
			if ros.is_empty():
				ros = Datos.mapa().get("roster", [])
			for i in 3 + fase:
				if ros.is_empty() or partida.enemigos.size() > int(Datos.b("combate", "tope_enemigos", 260)) + 40:
					break
				var k: String = str(ros[randi() % ros.size()])
				partida._crear_enemigo(k, position + Vector2.from_angle(randf() * TAU) * 2.0 * Datos.PX, 1.0 + partida.minuto() * 0.05, false)
			partida.anillo(position, 2.5, Color(0.7, 0.4, 1.0))
		"teleporte":
			Sonido.efecto("SE_Boss15Teleport", -2)
			var tw := create_tween()
			tw.tween_property(_spr, "modulate:a", 0.0, 0.25)
			tw.tween_callback(func():
				if not vivo or partida == null:
					return
				position = partida.pos_jugador() + Vector2.from_angle(randf() * TAU) * 5.0 * Datos.PX
				partida.onda_jefe(position, 1.6, 10 + fase * 4, dano_contacto * 0.4))
			tw.tween_property(_spr, "modulate:a", 1.0, 0.25)

func _patron_tick(delta: float, objetivo: Vector2, v: float) -> Vector2:
	if partida == null:
		return Vector2.ZERO
	var base := position + Vector2(0, -_tam * Datos.PX * 0.4)
	match _patron:
		"abanico":
			_aux -= delta
			if _aux <= 0:
				_aux = 0.4
				var a := (objetivo - position).angle()
				var n := 5 + fase * 2
				for i in n:
					partida.bala_enemiga(base, Vector2.from_angle(a + (i - (n - 1) / 2.0) * 0.17), 5.0 + fase)
		"espiral":
			_aux -= delta
			if _aux <= 0:
				_aux = 0.09
				_aux2 += 1
				for k in 2 + fase:
					partida.bala_enemiga(base, Vector2.from_angle(_aux2 * 0.42 + TAU * k / (2 + fase)), 4.0)
		"embestida":
			_spr.position.x = 0
			return _dir * v * 5.5
	return Vector2.ZERO

func _lluvia_tick(delta: float) -> void:
	if _lluvia.is_empty() or partida == null:
		return
	for l in _lluvia:
		l.t -= delta
		if l.t <= 0:
			partida.explosion(l.pos, 1.3, Color(1.0, 0.35, 0.2))
			Sonido.efecto("SE_Spell1012Explosion", -8, 0.08)
			if (l.pos as Vector2).distance_to(partida.pos_jugador()) < 1.3 * Datos.PX:
				partida.jugador.recibir(dano_contacto * 0.6)
	_lluvia = _lluvia.filter(func(x): return x.t > 0)

func en_el_aire() -> bool:
	return _altura > 40.0

func recibir(d: float, dir: Vector2, critico: bool, mostrar: bool = true) -> void:
	if not vivo or es_segador:
		return
	if _tope_dps > 0.0:
		if d > _reserva:
			# lo que pasa del tope cuenta poco (y como mucho medio tope más por segundo)
			var extra := minf((d - _reserva) * 0.25, _fuga)
			_fuga -= extra
			d = _reserva + extra
		_reserva = maxf(0.0, _reserva - d)
	if partida and not es_jefe and dir != Vector2.ZERO:
		var r: Dictionary = partida.rel
		# Máscara de segadora: muerte instantánea; Capa multicolor: efecto elemental al azar
		if r.has("complicado"):
			d *= maxf(0.1, 1.0 - float(r.complicado) / 100.0)
		if r.has("segadora") and randf() * 100.0 < float(r.segadora):
			d = maxf(d, vida)
		if r.has("multicolor") and randf() * 100.0 < float(r.multicolor):
			match randi() % 3:
				0:
					quemadura = 2.0
					quemadura_dps = maxf(quemadura_dps, d * 0.3)
				1: congelado = maxf(congelado, 0.8)
				_: lento = maxf(lento, 2.0)
	vida -= d
	_golpe = 0.08
	if dir != Vector2.ZERO and not es_jefe:
		empuje += dir * empuje_ratio
	if partida and mostrar:
		partida.numero(position + Vector2(0, -radio * Datos.PX * 2.0), d, critico)
	if vida <= 0:
		vivo = false
		if partida:
			partida.enemigo_muerto(self)

## Animación de muerte: se aplasta y desaparece; después se borra el nodo (antes se quedaba congelado).
func morir() -> void:
	_sombra.visible = false
	for l in _patas:
		l.visible = false
	var tw := create_tween()
	tw.tween_property(_spr, "scale", Vector2(_spr.scale.x * 1.35, _spr.scale.y * 0.35), 0.12)
	tw.parallel().tween_property(_spr, "self_modulate", Color(1.0, 0.35, 0.35, 0.0), 0.14)
	tw.tween_callback(queue_free)
