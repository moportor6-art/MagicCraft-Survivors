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
# 2.1.18.1: enjambre. Cada invocación elige su propio enemigo dentro del rango, vuela a por él sin amontonarse
# sobre el mismo que las demás, lo rodea a su distancia de combate y vuelve contigo cuando no queda nadie.
const RANGO_CAZA := 7.5    # metros alrededor del mago en los que salen a cazar
const CORREA := 10.5       # si el objetivo se aleja más que esto del mago, lo sueltan y vuelven
# distancia de combate (metros) y velocidad (px/s) de cada tipo: les da su papel en el enjambre
const ROL := {
	"inv_pop": [1.6, 430.0], "inv_craneo": [0.3, 300.0], "inv_mano": [0.0, 380.0],
	"inv_grimorio": [2.6, 340.0], "inv_genio": [3.6, 250.0], "inv_nido": [2.2, 320.0],
}
var objetivo: Enemigo = null
var _buscar_t := 0.0
var _vel := Vector2.ZERO
var _giro := 0.0           # ángulo propio alrededor del objetivo: así se reparten en círculo
var _giro_dir := 1.0
var _cazando := false
var _estela: Line2D
var _puntos_estela: Array[Vector2] = []

func iniciar(par: Dictionary, pos: Vector2, padre: Node) -> void:
	p = par
	partida = padre
	comp = str(p.comp)
	position = pos
	_offset = Vector2.from_angle(randf() * TAU) * randf_range(60.0, 110.0)
	vida_t = maxf(18.0, float(p.duracion)) if float(p.duracion) > 0 else 25.0
	vida_t *= 1.0 + float(partida.rel.get("duracion_inv", 0.0)) / 100.0   # 2.1.25: entrenamiento y mercader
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
	_giro = randf() * TAU
	_giro_dir = 1.0 if randf() < 0.5 else -1.0
	if comp != "inv_pilar":
		_estela = Line2D.new()
		_estela.top_level = true
		_estela.width = 10.0 if comp != "inv_genio" else 16.0
		_estela.material = Datos.mat_suma
		var gr := Gradient.new()
		gr.set_color(0, Color(0.75, 0.55, 1.0, 0.0))
		gr.set_color(1, Color(0.85, 0.7, 1.0, 0.45))
		_estela.gradient = gr
		_estela.z_index = -1
		add_child(_estela)

func actualizar(delta: float) -> void:
	if not vivo:
		return
	_t += delta
	vida_t -= delta
	var j: Vector2 = partida.jugador.position
	if comp != "inv_pilar":  # el pilar sigue fijo en el suelo
		_mover_enjambre(delta, j)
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

## Busca presa: el enemigo cercano al mago que menos invocaciones tenga ya encima (y mejor si está cerca).
func _elegir_objetivo(j: Vector2) -> void:
	var r := RANGO_CAZA * Datos.PX
	var mejor: Enemigo = null
	var mejor_v := INF
	var tomados := {}
	for o in partida.invocaciones:
		if o != self and is_instance_valid(o) and o.objetivo != null and is_instance_valid(o.objetivo):
			var k: int = o.objetivo.get_instance_id()
			tomados[k] = int(tomados.get(k, 0)) + 1
	for e: Enemigo in partida.enemigos_cerca(j, r):
		if not e.vivo or e.position.distance_squared_to(j) > r * r:
			continue
		var v := position.distance_to(e.position) + 260.0 * int(tomados.get(e.get_instance_id(), 0))
		if e == objetivo:
			v -= 120.0  # no cambian de presa a cada rato
		if e.es_jefe:
			v -= 60.0
		if v < mejor_v:
			mejor_v = v
			mejor = e
	if mejor != null and mejor != objetivo:
		partida.chispa(position, Color(0.85, 0.6, 1.0), 0.8)
	objetivo = mejor

func _mover_enjambre(delta: float, j: Vector2) -> void:
	var rol: Array = ROL.get(comp, [2.0, 330.0])
	var vel_max: float = rol[1]
	if comp == "inv_mano":
		vel_max = maxf(vel_max, float(p.get("vel_inv", 6.0)) * Datos.PX * 1.5)
	if objetivo != null and (not is_instance_valid(objetivo) or not objetivo.vivo \
			or objetivo.position.distance_to(j) > CORREA * Datos.PX):
		objetivo = null
		_buscar_t = 0.0
	_buscar_t -= delta
	if _buscar_t <= 0.0:
		_buscar_t = randf_range(0.45, 0.7)
		_elegir_objetivo(j)
	var meta: Vector2
	_cazando = objetivo != null
	if _cazando:
		# rodean a su presa a su distancia de combate, cada una por su lado
		_giro += delta * _giro_dir * (1.4 if comp != "inv_genio" else 0.6)
		var dist: float = float(rol[0]) * Datos.PX + objetivo.radio * Datos.PX * 0.5
		meta = objetivo.position + Vector2.from_angle(_giro) * dist + Vector2(0, -objetivo.radio * Datos.PX * 0.5)
	else:
		# sin enemigos: vuelven con el mago y lo escoltan en corro
		meta = j + _offset.rotated(_t * 0.6) + Vector2(0, -40)
		vel_max *= 1.3
	var falta := meta - position
	var deseada := falta.normalized() * vel_max * clampf(falta.length() / 90.0, 0.0, 1.0)
	_vel = _vel.lerp(deseada, minf(1.0, delta * (7.0 if _cazando else 5.0)))
	position += _vel * delta
	# personalidad: se inclinan al volar, miran hacia donde van y dejan estela al ir rápido
	if absf(_vel.x) > 20.0:
		_spr.flip_h = _vel.x < 0.0
	_spr.rotation = lerpf(_spr.rotation, clampf(_vel.x / vel_max, -1.0, 1.0) * 0.3, minf(1.0, delta * 8.0))
	_glow.modulate = _glow.modulate.lerp(Color(1.0, 0.5, 0.75, 0.7) if _cazando else Color(0.75, 0.55, 1.0, 0.55), minf(1.0, delta * 4.0))
	if _estela:
		_puntos_estela.push_front(global_position)
		if _puntos_estela.size() > 9:
			_puntos_estela.pop_back()
		_estela.clear_points()
		if _vel.length() > vel_max * 0.45:
			for k in range(_puntos_estela.size() - 1, -1, -1):
				_estela.add_point(_puntos_estela[k])

func _atacar() -> void:
	var e: Enemigo = partida.enemigo_mas_cercano(position, 8.5 * Datos.PX)
	if objetivo != null and is_instance_valid(objetivo) and objetivo.vivo \
			and objetivo.position.distance_to(position) < 8.5 * Datos.PX:
		e = objetivo
	match comp:
		"inv_craneo":
			# aura de daño alrededor
			var r := maxf(1.5, float(p.radio)) * Datos.PX
			for o: Enemigo in partida.enemigos_cerca(position, r):
				if o.vivo and o.position.distance_to(position) < r:
					_golpear(o, float(p.dano), Vector2.ZERO)
			partida.anillo(position, r / Datos.PX, Color(0.6, 1.0, 0.5))
		"inv_mano":
			if e and e.position.distance_to(position) < 60.0 + e.radio * Datos.PX:
				_golpear(e, float(p.dano), (e.position - position).normalized() * 80.0)
				partida.chispa(e.position, Color(0.7, 0.4, 1.0))
				_vel -= (e.position - position).normalized() * 220.0  # rebote del zarpazo
		"inv_pilar":
			if e:
				partida.rayo(position + Vector2(0, -120), e.position, Color(1.0, 0.95, 0.6), 6.0)
				_golpear(e, maxf(8.0, float(p.dano) + 12.0), Vector2.ZERO)
		"inv_nido":
			if _bichos.size() < 6 and e:
				var b := Sprite2D.new()
				b.texture = Datos.tex("res://assets/fx/flare_fatdot.png")
				b.modulate = Color(1.0, 0.5, 0.3)
				b.scale = Vector2.ONE * 0.22
				b.position = position
				partida._capa_fx.add_child(b)
				_bichos.append({"n": b, "t": 6.0})
		"inv_grimorio":
			# 2.1.18.4: lanza el hechizo que registró (el primero de ataque a su derecha en la varita); sin él, una
			# Bala mágica. Antes disparaba una copia de sí mismo con 0 de daño: el Grimorio no hacía nada.
			if e:
				var reg: Dictionary = p.get("registro", {})
				var q: Dictionary
				if reg.is_empty():
					q = partida.varitas[0]._parametros(Datos.hechizos[10011], [], partida.rel)
				else:
					q = reg.duplicate()
				q.cargas = []
				q.orbita = 0.0
				partida.crear_proyectil(q, position, (e.position - position).normalized(), e.position)
				partida.chispa(position, Color(0.85, 0.7, 1.0), 0.7)
		_:
			if e:
				var q := p.duplicate()
				q.comp = "bala"
				# 2.1.18.4: el Acelerador (y lo que sume velocidad) también acelera las balas de la invocación
				q.velocidad = 14.0 + maxf(0.0, float(p.get("velocidad", 0.0)))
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
					_golpear(o, float(p.dano), Vector2.ZERO)
			partida.anillo(b.n.position, 1.0, Color(1.0, 0.6, 0.3))
			b.n.queue_free()
	_bichos = _bichos.filter(func(x): return x.t > 0.0)

## 2.1.18.4: golpe directo de una invocación (aura del Cráneo, zarpazo de la Mano, rayo del Pilar, bichos del Nido):
## usa el crítico del hechizo y aplica los cristales de la varita (veneno, llama, hielo, limo), como sus proyectiles.
func _golpear(e: Enemigo, d: float, empuje: Vector2) -> void:
	var crit := randf() * 100.0 < float(p.get("critico", 0.0))
	if crit:
		d *= float(partida.dano_critico) / 100.0
	e.recibir(d, empuje, crit)
	if p.has("lento") and not e.es_jefe:
		e.lento = maxf(e.lento, float(p.lento))
	if float(p.get("congelar", 0.0)) > 0.0 and not e.es_jefe:
		e.congelado = maxf(e.congelado, float(p.congelar))
	if float(p.get("quemar", 0.0)) > 0.0:
		e.quemadura = float(p.quemar_seg)
		e.quemadura_dps = float(p.dano) * float(p.quemar) / 100.0
		e.quemadura_veneno = bool(p.get("veneno", false))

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
