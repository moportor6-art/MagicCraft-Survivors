class_name Jugador
extends Node2D
## El mago. Animaciones pre-renderizadas desde el esqueleto Spine original (Player, aspecto por defecto).

signal murio
signal danado(cantidad: float)

var vida := 60.0
var vida_max := 60.0
var velocidad := 5.5
var radio := 0.35
var invencible := 0.0
var direccion := Vector2.ZERO
var mirando_arriba := false
var muerto := false
var revivir := 0          # cargas del Reloj de arena temporal
var revivir_pct := 50.0
var regen_hasta := 0.0    # Colgante del espíritu del árbol
var regen_ritmo := 0.0
var regen_vida := 0.0     # 2.1.24: regeneración de vida (PS/s) del entrenamiento y del mercader, hasta el máximo
var armadura_pct := 0.0
var absorber: Callable
var esquiva_pct := 0.0
# 0.6: escudo y efectos de reliquias/pociones
var escudo := 0.0
var dano_recibido_mult := 1.0
var tope_dano := 0.0          # Yelmo de caballero (0 = sin tope)
var semilla := 0.0            # Semilla de la avaricia: curación que falta absorber
var semilla_premio := 0.0
var espejo := false           # Espejo guardacorazón: curar con la vida llena da escudo
var petrificado := 0.0
signal curado(c: float)
signal revivido
var _anim: AnimatedSprite2D
var _cuerpo: Node2D
var _sombra: Sprite2D
var _parpadeo := 0.0
var _paso := 0.0
# 2.1.28: personaje de otro juego (crossover): escala y lado del sprite según su meta; esquiva del Gunmancer
var _meta_pj: Dictionary = {}
var _mira_izq := false
var gm_cargas := 0.0          # cargas de esquiva (reliquia Gunmancer)
var gm_max := 0
var gm_recarga := 2.2

func _ready() -> void:
	vida_max = float(Datos.b("jugador", "vida", 60))
	vida = vida_max
	velocidad = float(Datos.b("jugador", "velocidad", 5.5))
	radio = float(Datos.b("jugador", "radio_cuerpo", 0.35))
	_sombra = Sprite2D.new()
	_sombra.texture = Datos.tex("res://assets/fx/shadowcircle.png")
	_sombra.modulate = Color(0, 0, 0, 0.35)
	_sombra.scale = Vector2(0.55, 0.22)
	add_child(_sombra)
	# 2.1.23: aura abisal (personaje con las 3 pasivas abisales)
	if Datos.abisal_completo(Datos.personaje_id):
		_aura = Node2D.new()
		_aura.draw.connect(_dibujar_aura)
		add_child(_aura)
	_cuerpo = Node2D.new()
	add_child(_cuerpo)
	_anim = AnimatedSprite2D.new()
	_anim.sprite_frames = _crear_frames()
	_anim.centered = false
	var esc := float(Datos.b("jugador", "escala_sprite", 0.45)) * float(_meta_pj.get("escala", 1.0))
	_mira_izq = bool(_meta_pj.get("mira_izquierda", false))
	_anim.scale = Vector2(esc, esc)
	_cuerpo.add_child(_anim)
	_poner("GroundIdleDown")

func _crear_frames() -> SpriteFrames:
	var carpeta := Datos.carpeta_personaje()
	var meta: Dictionary = Datos._leer(carpeta + "/meta.json")
	_meta_pj = meta
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	for nombre in meta.anims:
		var a: Dictionary = meta.anims[nombre]
		var t := Datos.tex(carpeta + "/%s.png" % nombre)
		sf.add_animation(nombre)
		sf.set_animation_speed(nombre, float(meta.fps))
		sf.set_animation_loop(nombre, nombre != "Dead")
		var cols := int(a.get("cols", a.frames))
		for f in int(a.frames):
			var at := AtlasTexture.new()
			at.atlas = t
			at.region = Rect2((f % cols) * float(a.w), (f / cols) * float(a.h), float(a.w), float(a.h))
			sf.add_frame(nombre, at)
		sf.set_meta(nombre, Vector2(a.pivot[0], a.pivot[1]))
	return sf

# ---------------------------------------------------------------- 2.1.1: reliquias puestas en el mago
## Piezas del esqueleto original (sombreros, coronas, hombreras, capas, botas...) pre-renderizadas como capas
## detrás y delante del cuerpo, que siguen la animación del mago.
var _capas: Array = []           # [{"atras": AnimatedSprite2D|null, "delante": ...}]
var _firma_reliquias := ""
static var _cache_capas: Dictionary = {}
static var _aspecto_reliquia: Dictionary = {}

func poner_reliquias(reliquias: Dictionary) -> void:
	if bool(_meta_pj.get("sin_capas", false)):   # 2.1.28: las piezas del mago no encajan en el Gunmancer
		return
	if _aspecto_reliquia.is_empty():
		var f := FileAccess.open("res://data/reliquias_aspecto.json", FileAccess.READ)
		if f:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_aspecto_reliquia = d
	var carpetas: Array = []
	for r in reliquias:
		var c := str(_aspecto_reliquia.get(str(r), ""))
		if c != "" and not carpetas.has(c):
			carpetas.append(c)
	carpetas.sort()
	var firma := ",".join(carpetas)
	if firma == _firma_reliquias:
		return
	_firma_reliquias = firma
	for par in _capas:
		for k in par:
			if par[k]:
				par[k].queue_free()
	_capas.clear()
	for c in carpetas:
		var marcos: Dictionary = _frames_capa(c)
		var par := {}
		for capa in ["atras", "delante"]:
			if marcos.has(capa):
				var a := AnimatedSprite2D.new()
				a.sprite_frames = marcos[capa]
				a.centered = false
				a.scale = _anim.scale
				_cuerpo.add_child(a)
				if capa == "atras":
					_cuerpo.move_child(a, 0)
				par[capa] = a
		_capas.append(par)
	_sincronizar_capas()

func _frames_capa(carpeta: String) -> Dictionary:
	if _cache_capas.has(carpeta):
		return _cache_capas[carpeta]
	var base := "res://assets/reliquias_mago/" + carpeta
	var meta: Dictionary = Datos._leer(base + "/meta.json")
	var res := {}
	for capa in ["atras", "delante"]:
		var sf := SpriteFrames.new()
		sf.remove_animation("default")
		var alguna := false
		for nombre in meta.get("anims", {}):
			var m: Dictionary = meta.anims[nombre].get(capa, {})
			if m.is_empty():
				continue
			var t := Datos.tex(base + "/%s_%s.png" % [nombre, capa])
			if t == null:
				continue
			alguna = true
			sf.add_animation(nombre)
			sf.set_animation_speed(nombre, float(meta.get("fps", 12)))
			var cols := int(m.cols)
			for f in int(m.frames):
				var at := AtlasTexture.new()
				at.atlas = t
				at.region = Rect2((f % cols) * float(m.w), (f / cols) * float(m.h), float(m.w), float(m.h))
				sf.add_frame(nombre, at)
			sf.set_meta(nombre, Vector2(m.pivot[0], m.pivot[1]))
		if alguna:
			res[capa] = sf
	_cache_capas[carpeta] = res
	return res

func _sincronizar_capas() -> void:
	for par in _capas:
		for capa in par:
			var a: AnimatedSprite2D = par[capa]
			var an := _anim.animation
			if not a.sprite_frames.has_animation(an):
				a.visible = false
				continue
			a.visible = _anim.visible
			if a.animation != an:
				a.animation = an
			a.frame = mini(_anim.frame, a.sprite_frames.get_frame_count(an) - 1)
			a.modulate = _anim.modulate
			a.self_modulate = _anim.self_modulate
			var piv: Vector2 = a.sprite_frames.get_meta(an)
			a.position = -piv * a.scale.x

func _process(_d: float) -> void:
	if not _capas.is_empty():
		_sincronizar_capas()
	if _aura:
		_aura.queue_redraw()

var _aura: Node2D = null
## Anillo morado que late a los pies y chispas que suben
func _dibujar_aura() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var pul := 0.5 + 0.5 * sin(t * 3.0)
	var morado := Color(0.62, 0.3, 1.0)
	_aura.draw_set_transform(Vector2(0, 2), 0.0, Vector2(1.0, 0.38))
	_aura.draw_circle(Vector2.ZERO, 34.0 + 4.0 * pul, Color(morado, 0.16 + 0.08 * pul))
	_aura.draw_arc(Vector2.ZERO, 34.0 + 4.0 * pul, 0, TAU, 32, Color(0.85, 0.6, 1.0, 0.75), 2.5)
	_aura.draw_arc(Vector2.ZERO, 24.0, t * 2.0, t * 2.0 + PI * 1.2, 20, Color(morado, 0.6), 2.0)
	_aura.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for k in 5:
		var f := fmod(t * 0.6 + k * 0.2, 1.0)
		var x := sin(k * 2.3 + t) * 22.0
		_aura.draw_circle(Vector2(x, -f * 70.0), 2.5 * (1.0 - f), Color(0.85, 0.6, 1.0, 0.8 * (1.0 - f)))

func _poner(nombre: String) -> void:
	if _anim.animation == nombre and _anim.is_playing():
		return
	_anim.play(nombre)
	var piv: Vector2 = _anim.sprite_frames.get_meta(nombre)
	_anim.position = -piv * _anim.scale.x

func mover(delta: float, entrada: Vector2, mult_vel: float) -> void:
	if muerto:
		return
	direccion = entrada.limit_length(1.0)
	if petrificado > 0.0:
		# Poción petrificadora: inmune mientras no te muevas
		petrificado -= delta
		_anim.self_modulate = Color(0.6, 0.6, 0.65)
		if direccion.length() > 0.1 or petrificado <= 0.0:
			petrificado = 0.0
			_anim.self_modulate = Color.WHITE
		else:
			return
	position += direccion * velocidad * mult_vel * Datos.PX * delta
	if direccion.length() > 0.1:
		if absf(direccion.y) > 0.25:
			mirando_arriba = direccion.y < 0
		if absf(direccion.x) > 0.1:
			# el sprite original mira a la derecha: se voltea al ir a la izquierda
			_cuerpo.scale.x = (-1.0 if direccion.x < 0 else 1.0) * (-1.0 if _mira_izq else 1.0)   # 2.1.28: el Gunmancer mira a la izquierda
		_poner("GroundWalkUp" if mirando_arriba else "GroundWalkDown")
		_anim.speed_scale = clampf(direccion.length() * mult_vel, 0.6, 1.6)
		_paso -= delta
		if _paso <= 0:
			_paso = 0.33
			Sonido.efecto("SE_PlayerFootStep", -14)
	else:
		_poner("GroundIdleUp" if mirando_arriba else "GroundIdleDown")
		_anim.speed_scale = 1.0
	if invencible > 0:
		invencible -= delta
		_parpadeo += delta * 20.0
		_anim.modulate.a = 0.45 if int(_parpadeo) % 2 == 0 else 1.0
	else:
		_anim.modulate.a = 1.0
	if gm_max > 0 and gm_cargas < gm_max:
		gm_cargas = minf(float(gm_max), gm_cargas + delta / maxf(0.3, gm_recarga))
	if regen_ritmo > 0 and vida < regen_hasta:
		vida = minf(regen_hasta, vida + regen_ritmo * delta)
	if regen_vida > 0.0 and vida > 0.0 and vida < vida_max and not muerto:
		vida = minf(vida_max, vida + regen_vida * delta)

func recibir(dano: float) -> void:
	if muerto or invencible > 0 or petrificado > 0.0:
		return
	if esquiva_pct > 0 and randf() * 100.0 < esquiva_pct:
		invencible = 0.25
		return
	if gm_max > 0 and gm_cargas >= 1.0:   # 2.1.28: esquiva del Gunmancer: gasta una carga, evita el golpe y salta
		gm_cargas -= 1.0
		invencible = 0.45
		var dir := direccion.normalized() if direccion.length() > 0.1 else Vector2.from_angle(randf() * TAU)
		position += dir * 1.6 * Datos.PX
		_anim.modulate = Color(0.7, 0.9, 1.4)
		create_tween().tween_property(_anim, "modulate", Color.WHITE, 0.25)
		Sonido.efecto("SE_PlayerFootStep", -4)
		return
	dano *= (1.0 - armadura_pct / 100.0) * dano_recibido_mult
	if tope_dano > 0.0:
		dano = minf(dano, tope_dano)
	if escudo > 0.0:
		var b := minf(escudo, dano)
		escudo -= b
		dano -= b
		if dano <= 0.0:
			invencible = 0.3
			_anim.modulate = Color(0.6, 0.8, 1.3)
			create_tween().tween_property(_anim, "modulate", Color.WHITE, 0.2)
			return
	if absorber.is_valid():
		dano = absorber.call(dano)
		if dano <= 0.0:
			invencible = 0.3
			return
	vida -= dano
	invencible = float(Datos.b("jugador", "invencible_seg", 0.6))
	danado.emit(dano)
	Sonido.efecto("SE_Dead_Flesh", -6, 0.12)
	_anim.modulate = Color(1, 0.5, 0.5)
	var tw := create_tween()
	tw.tween_property(_anim, "modulate", Color.WHITE, 0.25)
	if vida <= 0:
		if revivir > 0:
			revivir -= 1
			revivido.emit()
			vida = vida_max * revivir_pct / 100.0
			invencible = 2.0
			return
		vida = 0
		muerto = true
		_anim.speed_scale = 1.0
		_poner("Dead")
		Sonido.efecto("SE_PlayerDead")
		murio.emit()

func curar(c: float) -> void:
	if c <= 0.0:
		return
	if semilla > 0.0:
		var a := minf(semilla, c)
		semilla -= a
		c -= a
		if semilla <= 0.0:
			vida_max += semilla_premio
			vida += semilla_premio
	if espejo and vida >= vida_max:
		escudo += c
		return
	var antes := vida
	vida = minf(vida_max, vida + c)
	if vida > antes:
		curado.emit(vida - antes)
