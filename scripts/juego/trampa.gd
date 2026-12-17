extends Node2D
## Trampas del mapa (0.18), sacadas de los objetos especiales del original (SpecialObjConfig):
## telaraña (frena), pinchos que salen del suelo, pozo del abismo, lanzallamas giratorio y cinta transportadora.
## 2.1.16: reloj de pinchos (SpecialObj29), columnas que suben y bajan (SpecialObj9) y pozo inverso (SpecialObj15).
## Afectan al jugador; los pinchos, el lanzallamas y la cinta también a los enemigos. Sin class_name.

const PX := 64.0
var partida: Node = null
var tipo := "pinchos"
var _t := 0.0
var _golpe_t := 0.0
var _dir := Vector2.RIGHT
var _spr: Sprite2D
var _llamas: Array[Sprite2D] = []
var _aguja: Sprite2D = null

func _ready() -> void:
	# 2.1.1: antes z_index -1 los dejaba debajo del suelo (invisibles). En la capa de decorado ya quedan bajo los enemigos.
	z_index = 0
	_t = randf() * 3.0
	_dir = Vector2.from_angle(randi() % 4 * PI / 2.0)
	match tipo:
		"pinchos":
			_spr = _sprite("Monster35_Spike_Dirt", 1.8)
		"pozo":
			_spr = _sprite("SO206Portal", 2.2)
			_spr.modulate = Color(0.25, 0.1, 0.35, 0.95)
		"cinta":
			_spr = _sprite("SO13", 2.4)
			_spr.rotation = _dir.angle() + PI / 2.0
		"reloj":
			_spr = _sprite_obj("SO29_1", 1.6)   # la aguja del original es un efecto: aquí se dibuja (ver _draw)
		"columnas":
			_spr = _sprite_obj("SO9_6", 1.2)
		"pozo_inverso":
			_spr = _sprite("SO15", 2.4)
			_spr.modulate = Color(0.55, 0.75, 1.0, 0.9)
		"lanzallamas":
			_spr = _sprite("SO15", 1.2)
			for i in 6:
				var f := Sprite2D.new()
				f.texture = Datos.tex("res://assets/mapa/trampas/Flame_004.png")
				f.material = Datos.mat_suma
				f.modulate = Color(1.0, 0.5, 0.15, 0.85)
				f.scale = Vector2.ONE * (0.25 + i * 0.03)
				add_child(f)
				_llamas.append(f)

func _sprite(n: String, tam_m: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = Datos.tex("res://assets/mapa/trampas/%s.png" % n)
	if s.texture:
		s.scale = Vector2.ONE * (tam_m * PX / maxf(s.texture.get_width(), s.texture.get_height()))
	add_child(s)
	return s

func _sprite_obj(n: String, tam_m: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = Datos.tex("res://assets/mapa/objetos/%s.png" % n)
	if s.texture:
		s.scale = Vector2.ONE * (tam_m * PX / maxf(s.texture.get_width(), s.texture.get_height()))
	add_child(s)
	return s

func dano() -> float:
	var m := 1.0 + (float(partida.rel.m_trampas_fuertes[0]) / 100.0 if partida.rel.has("m_trampas_fuertes") else 0.0)
	return (5.0 + float(partida.mapa.get("id", 1)) * 1.2) * m

func actualizar(delta: float) -> void:
	_t += delta
	_golpe_t -= delta
	var j: Node = partida.jugador
	var dj: Vector2 = j.position - position
	# 2.0: con Alas de duendecillo o levitando, las trampas no te tocan (a los enemigos sí)
	if partida.rel.has("alas") or partida._levita_t > 0.0:
		dj = Vector2(99999, 99999)
	match tipo:
		"telarana":
			if dj.length() < 1.4 * PX:
				partida.en_telarana = true
		"pinchos":
			# ciclo de 3 s: aviso, pinchos arriba 0.6 s
			var fase := fmod(_t, 3.0)
			var arriba := fase > 2.2 and fase < 2.8
			_spr.texture = Datos.tex("res://assets/mapa/trampas/%s.png" % ("Monster35_Spike2" if arriba else "Monster35_Spike_Dirt"))
			_spr.modulate = Color(1, 1, 1) if arriba else Color(1, 1, 1, 0.5 + 0.5 * float(fase > 1.6))
			if arriba and _golpe_t <= 0.0:
				_golpe_t = 0.7
				if dj.length() < 1.0 * PX:
					j.recibir(dano())
				for e in partida.enemigos_cerca(position, 1.0 * PX):
					if e.vivo and not e.es_jefe:
						e.recibir(dano() * 3.0, Vector2.ZERO, false)
		"pozo":
			_spr.rotation += delta * 0.8
			if dj.length() < 0.9 * PX and _golpe_t <= 0.0:
				_golpe_t = 1.0
				j.recibir(dano())
				j.position = position + (dj.normalized() if dj.length() > 1.0 else Vector2.RIGHT) * 2.2 * PX
				partida.efecto_anim("Hit_Void", j.position, 100.0)
		"cinta":
			var local := dj.rotated(-_dir.angle())
			if absf(local.x) < 1.2 * PX and absf(local.y) < 1.2 * PX:
				j.position += _dir * 3.0 * PX * delta
			for e in partida.enemigos_cerca(position, 1.6 * PX):
				if e.vivo and not e.es_jefe:
					e.position += _dir * 3.0 * PX * delta
		"reloj":
			# la aguja gira y hace daño a lo que barre (como el reloj de pinchos del original)
			var ang := _t * 1.3
			if _golpe_t <= 0.0:
				var b := position + Vector2.from_angle(ang - PI / 2.0) * 2.0 * PX
				if Geometry2D.get_closest_point_to_segment(j.position, position, b).distance_to(j.position) < 0.45 * PX:
					_golpe_t = 0.6
					j.recibir(dano())
				for e in partida.enemigos_cerca(position, 2.2 * PX):
					if e.vivo and not e.es_jefe and Geometry2D.get_closest_point_to_segment(e.position, position, b).distance_to(e.position) < 0.5 * PX:
						e.recibir(dano() * 2.0, Vector2.ZERO, false)
		"columnas":
			# sube 2,5 s y baja 2,5 s; arriba es un muro que empuja fuera a quien esté encima
			var arriba := fmod(_t, 5.0) < 2.5
			_spr.texture = Datos.tex("res://assets/mapa/objetos/%s.png" % ("SO9_1" if arriba else "SO9_6"))
			_spr.offset = Vector2(0, -_spr.texture.get_height() * 0.35) if _spr.texture else Vector2.ZERO
			if arriba:
				var r := 0.7 * PX
				if dj.length() < r:
					j.position = position + (dj.normalized() if dj.length() > 1.0 else Vector2.RIGHT) * r
				for e in partida.enemigos_cerca(position, r):
					if e.vivo and not e.es_jefe:
						var de: Vector2 = e.position - position
						e.position = position + (de.normalized() if de.length() > 1.0 else Vector2.LEFT) * r
		"pozo_inverso":
			# dentro, el movimiento va al revés (medio segundo cada vez, como el original)
			_spr.rotation -= delta * 0.6
			if dj.length() < 1.1 * PX:
				partida.mov_invertido = 0.5
			for e in partida.enemigos_cerca(position, 1.1 * PX):
				if e.vivo and not e.es_jefe:
					e.position -= (partida.jugador.position - e.position).normalized() * 2.0 * PX * delta
		"lanzallamas":
			var ang := _t * 1.1
			var dir := Vector2.from_angle(ang)
			for i in _llamas.size():
				_llamas[i].position = dir * (0.6 + i * 0.55) * PX
				_llamas[i].rotation = ang
			if _golpe_t <= 0.0:
				_golpe_t = 0.4
				var a := position
				var b := position + dir * 3.6 * PX
				if Geometry2D.get_closest_point_to_segment(j.position, a, b).distance_to(j.position) < 0.5 * PX:
					j.recibir(dano() * 0.7)
				for e in partida.enemigos_cerca(position + dir * 1.8 * PX, 2.0 * PX):
					if e.vivo and Geometry2D.get_closest_point_to_segment(e.position, a, b).distance_to(e.position) < 0.6 * PX:
						e.quemadura = 2.0
						e.quemadura_dps = maxf(e.quemadura_dps, dano() * 2.0)
	queue_redraw()

func _draw() -> void:
	if tipo == "reloj":
		# aguja de pinchos que gira (2 m)
		var d := Vector2.from_angle(_t * 1.3 - PI / 2.0)
		var n := d.orthogonal()
		draw_line(Vector2.ZERO, d * 2.0 * PX, Color(0.25, 0.22, 0.3), 10.0, true)
		draw_line(Vector2.ZERO, d * 2.0 * PX, Color(0.85, 0.7, 0.3), 3.0, true)
		for i in 6:
			var c := d * (0.45 + i * 0.27) * PX
			draw_colored_polygon(PackedVector2Array([c + n * 5.0, c - n * 5.0, c + d * 3.0 + n * 16.0]), Color(0.75, 0.75, 0.8))
			draw_colored_polygon(PackedVector2Array([c + n * 5.0, c - n * 5.0, c + d * 3.0 - n * 16.0]), Color(0.75, 0.75, 0.8))
		return
	if tipo == "telarana":
		# telaraña dibujada: radios y anillos
		var c := Color(0.9, 0.9, 0.95, 0.5)
		for i in 8:
			draw_line(Vector2.ZERO, Vector2.from_angle(TAU * i / 8.0) * 1.4 * PX, c, 2.0, true)
		for r in [0.4, 0.8, 1.2]:
			var pts := PackedVector2Array()
			for i in 9:
				pts.append(Vector2.from_angle(TAU * i / 8.0) * r * PX)
			draw_polyline(pts, c, 1.5, true)
