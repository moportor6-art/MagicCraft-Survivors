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

func configurar(k: String, minuto: float, mult_vida: float, elite: bool) -> void:
	clave = k
	var d: Dictionary = Datos.enemigos.get(k, {})
	ia = str(d.get("ia", "caminar"))
	es_jefe = int(d.get("tipo", 3)) == 5
	es_elite = elite or int(d.get("tipo", 3)) == 4
	vuela = bool(d.get("vuela", false)) or ia == "volar"
	var esc_min := 1.0 + float(Datos.b("enemigos", "vida_por_minuto", 0.06)) * minuto
	vida_max = float(d.get("vida", 20)) * mult_vida * (1.0 if es_jefe else esc_min)
	vida = vida_max
	var vmin: Dictionary = Datos.b("enemigos", "velocidad_minima", {})
	velocidad = maxf(float(d.get("velocidad", 1.0)), float(vmin.get(k, 0.0)))
	if velocidad <= 0.0:
		velocidad = 1.2
	empuje_ratio = maxf(0.0, float(d.get("empuje", 1.0)))  # negativo en el original = no se deja empujar
	var tams: Dictionary = Datos.b("enemigos", "tam", {})
	_tam = float(tams.get(k, 1.0))
	radio = _tam * 0.38
	dano_contacto = float(Datos.b("enemigos", "dano_contacto_jefe" if es_jefe else ("dano_contacto_elite" if es_elite else "dano_contacto"), 5))
	_cargar_aspecto()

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

func actualizar(delta: float, objetivo: Vector2) -> void:
	_t += delta
	if quemadura > 0:
		quemadura -= delta
		recibir(quemadura_dps * delta, Vector2.ZERO, false, false)
		if not vivo:
			return
	if _golpe > 0:
		_golpe -= delta
		_spr.self_modulate = Color(1, 0.45, 0.45) if _golpe > 0 else Color.WHITE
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
		"volar":
			mov = (dir + dir.orthogonal() * sin(_t * 2.0) * 0.6).normalized() * v
			_altura = 18.0 + sin(_t * 3.0) * 6.0
		"elite_carga":
			mov = _ia_elite(delta, dir, v)
		"jefe_salto":
			mov = _ia_jefe(delta, dir, dist, v, objetivo)
	if lento > 0.0:
		lento -= delta
		mov *= 0.5
		_spr.self_modulate = Color(0.7, 1.0, 0.6)
	position += mov * delta + empuje * delta
	empuje = empuje.move_toward(Vector2.ZERO, 14.0 * Datos.PX * delta)
	if absf(mov.x) > 1.0 and ia != "rodar":
		_spr.flip_h = mov.x > 0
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

func en_el_aire() -> bool:
	return _altura > 40.0

func recibir(d: float, dir: Vector2, critico: bool, mostrar: bool = true) -> void:
	if not vivo:
		return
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
