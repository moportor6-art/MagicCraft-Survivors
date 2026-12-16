class_name Invocacion
extends Node2D
## Criatura invocada por un hechizo: acompaña al mago y ataca sola.
## Cada invocación usa el daño del hechizo original; su aspecto es el icono del hechizo hasta que lleguen
## los modelos originales (0.10). Los modificadores de invocación (Suero de trol, Parásito, Indomabilidad,
## Explosión de cadáver, Enlace de alma, Invocación fusionada, Esencia del alma, Cordón umbilical) cambian sus estadísticas.

var partida: Node
var p: Dictionary
var comp := ""
var vida_t := 25.0
var _t := 0.0
var _ataque := 0.0
var _cada := 1.0
var _offset := Vector2.ZERO
var _spr: Sprite2D
var _glow: Sprite2D
var _cordon: Line2D
var _bichos: Array = []
var _explota_al_final := false
var vivo := true

func iniciar(par: Dictionary, pos: Vector2, padre: Node) -> void:
	p = par
	partida = padre
	comp = str(p.comp)
	position = pos
	_offset = Vector2.from_angle(randf() * TAU) * randf_range(60.0, 110.0)
	vida_t = maxf(18.0, float(p.duracion)) if float(p.duracion) > 0 else 25.0
	_cada = {"inv_pop": 0.9, "inv_craneo": maxf(0.2, float(p.intervalo_dps)), "inv_mano": 0.5, "inv_pilar": 1.0,
		"inv_grimorio": 1.2, "inv_genio": 2.0, "inv_nido": maxf(0.6, float(p.f2) * 2.0)}.get(comp, 1.0)
	var dano_mult := 1.0
	for m in p.get("inv_mods", []):
		match str(m.comportamiento):
			"suero": vida_t *= 1.0 + float(m.float2) / 100.0
			"parasito": _cada *= 1.0 / (1.0 + float(m.float2) / 100.0)
			"indomable": vida_t += float(m.float1) * 3.0
			"explosion_cadaver": _explota_al_final = true
			"enlace", "fusion", "esencia": dano_mult *= 1.25
			"cordon": p["cordon"] = float(m.float1)
	p.dano = float(p.dano) * dano_mult
	_glow = Sprite2D.new()
	_glow.texture = Datos.tex("res://assets/fx/glow1.png")
	_glow.material = Datos.mat_suma
	_glow.modulate = Color(0.75, 0.55, 1.0, 0.55)
	_glow.scale = Vector2.ONE * 0.9
	add_child(_glow)
	_spr = Sprite2D.new()
	_spr.texture = Datos.icono_hechizo(int(p.hechizo))
	var tam := 52.0 if comp != "inv_genio" else 80.0
	if _spr.texture:
		_spr.scale = Vector2.ONE * tam / maxf(1.0, _spr.texture.get_width())
	add_child(_spr)
	if p.has("cordon"):
		_cordon = Line2D.new()
		_cordon.width = 4.0
		_cordon.default_color = Color(1.0, 0.4, 0.6, 0.7)
		_cordon.top_level = true
		_cordon.material = Datos.mat_suma
		add_child(_cordon)
	if comp == "inv_pilar":
		position = pos + Vector2.from_angle(randf() * TAU) * randf_range(80, 220)

func actualizar(delta: float) -> void:
	if not vivo:
		return
	_t += delta
	vida_t -= delta
	var j: Vector2 = partida.jugador.position
	match comp:
		"inv_mano":
			# persigue al enemigo más cercano
			var e: Enemigo = partida.enemigo_mas_cercano(position, 9.0 * Datos.PX)
			var meta := e.position if e else j + _offset
			position = position.move_toward(meta, float(p.get("vel_inv", 6.0)) * Datos.PX * 1.5 * delta)
		"inv_pilar":
			pass  # fijo en el suelo
		_:
			var meta2 := j + _offset.rotated(_t * 0.6) + Vector2(0, -40)
			position = position.lerp(meta2, minf(1.0, delta * 4.0))
	_spr.position.y = sin(_t * 3.0) * 4.0
	if _cordon:
		_cordon.clear_points()
		_cordon.add_point(global_position)
		_cordon.add_point(j)
	_ataque -= delta
	if _ataque <= 0.0:
		_ataque = _cada
		_atacar()
	if p.has("cordon") and int(_t * 4) != int((_t - delta) * 4):
		for e: Enemigo in partida.enemigos_cerca((position + j) * 0.5, position.distance_to(j) * 0.6 + 20):
			var q := Geometry2D.get_closest_point_to_segment(e.position, position, j)
			if e.vivo and q.distance_to(e.position) < 30.0:
				e.recibir(float(p.cordon) * 0.25, Vector2.ZERO, false)
	_actualizar_bichos(delta)
	if vida_t <= 0.0:
		terminar()

func _atacar() -> void:
	var e: Enemigo = partida.enemigo_mas_cercano(position, 8.5 * Datos.PX)
	match comp:
		"inv_craneo":
			# aura de daño alrededor
			var r := maxf(1.5, float(p.radio)) * Datos.PX
			for o: Enemigo in partida.enemigos_cerca(position, r):
				if o.vivo and o.position.distance_to(position) < r:
					o.recibir(float(p.dano), Vector2.ZERO, false)
			partida.anillo(position, r / Datos.PX, Color(0.6, 1.0, 0.5))
		"inv_mano":
			if e and e.position.distance_to(position) < 60.0:
				e.recibir(float(p.dano), (e.position - position).normalized() * 80.0, false)
				partida.chispa(e.position, Color(0.7, 0.4, 1.0))
		"inv_pilar":
			if e:
				partida.rayo(position + Vector2(0, -120), e.position, Color(1.0, 0.95, 0.6), 6.0)
				e.recibir(maxf(8.0, float(p.dano) + 12.0), Vector2.ZERO, false)
		"inv_nido":
			if _bichos.size() < 6 and e:
				var b := Sprite2D.new()
				b.texture = Datos.tex("res://assets/fx/flare_fatdot.png")
				b.modulate = Color(1.0, 0.5, 0.3)
				b.scale = Vector2.ONE * 0.22
				b.position = position
				partida._capa_fx.add_child(b)
				_bichos.append({"n": b, "t": 6.0})
		_:
			if e:
				var q := p.duplicate()
				q.comp = "bala"
				q.velocidad = 14.0
				q.duracion = 1.2
				q.cargas = []
				q.erase("invocacion")
				if comp == "inv_genio":
					q.escala = 1.8
				partida.crear_proyectil(q, position, (e.position - position).normalized(), e.position)

func _actualizar_bichos(delta: float) -> void:
	# Nido explosivo: bichos que corren hacia el enemigo y explotan
	for b in _bichos:
		b.t -= delta
		var e: Enemigo = partida.enemigo_mas_cercano(b.n.position, 6.0 * Datos.PX)
		if e:
			b.n.position = b.n.position.move_toward(e.position, 260.0 * delta)
			if b.n.position.distance_to(e.position) < 26.0:
				b.t = 0.0
		if b.t <= 0.0:
			for o: Enemigo in partida.enemigos_cerca(b.n.position, 70.0):
				if o.vivo and o.position.distance_to(b.n.position) < 70.0:
					o.recibir(float(p.dano), Vector2.ZERO, false)
			partida.anillo(b.n.position, 1.0, Color(1.0, 0.6, 0.3))
			b.n.queue_free()
	_bichos = _bichos.filter(func(x): return x.t > 0.0)

func terminar() -> void:
	if not vivo:
		return
	vivo = false
	if _explota_al_final:
		for o: Enemigo in partida.enemigos_cerca(position, 2.5 * Datos.PX):
			if o.vivo:
				o.recibir(float(p.dano) * 4.0, Vector2.ZERO, false)
		partida.anillo(position, 2.5, Color(1.0, 0.4, 0.4))
	for b in _bichos:
		b.n.queue_free()
	queue_free()
