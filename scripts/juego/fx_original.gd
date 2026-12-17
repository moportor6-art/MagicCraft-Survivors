extends Node2D
## 2.1.8: partículas originales de los hechizos (estilo "Original" en Opciones > Gráficos).
## Los datos salen del cliente de Magicraft (tools/fx/magicraft_fx.py -> data/hechizos_fx.json): cada efecto es una
## lista de emisores que aquí se rehacen como CPUParticles2D. Hay tres usos:
##  - rastro(): partículas que va soltando la bala mientras vuela (en el original la bala suelta su prefab de rastro
##    una y otra vez; aquí es una emisión continua con la misma densidad, en coordenadas del mundo).
##  - impacto(): al golpear a un enemigo.
##  - explosion(): explosiones, caídas y estallidos.
## Cada efecto busca su versión de familia + elemento (1001_Trail_Fire...); si el hechizo no tiene esa variante usa
## la de otro hechizo parecido del original con el mismo elemento. Topes por calidad para que el móvil no se trabe.
## Sin class_name (se carga con preload).

const PX := 64.0
const VISTA := 1.25              # un poco más grandes que en el original: la pantalla del móvil es pequeña
const TAM_MAX := 2.5             # tope de tamaño de una partícula (unidades): algunos destellos del original son enormes
const REPETIR := 0.03            # cada cuánto suelta la bala su rastro (s)
const TOPES := {"alta": [90, 70, 1.0], "media": [45, 30, 0.6], "baja": [18, 0, 0.35]}   # efectos sueltos, rastros, densidad
# respaldo: efectos del original que existen en todos los elementos
const RESPALDO := {"rastro": ["1006_Trail", "1002_Trail"], "impacto": ["1006_Hit", "1020_Hit", "1002_Hit"], "explosion": ["1013_Explosion", "1012_Explosion", "1018_FallExplosion"]}
const TIPOS := {
	"rastro": ["Trail", "TrailParticle", "GlobalTrail", "TrailGlobal", "LocalTrail", "TrailEmber", "FallTrail", "ExplosionTrail"],
	"impacto": ["Hit", "Hit_1", "Hit_2", "ChainHit", "HitWall"],
	"explosion": ["Explosion", "FallExplosion", "Explode", "ExplosionC3", "Spell", "End", "FallSpell", "Fall", "HeavyCrashEffect", "EndRainGround", "FallGround"],
}

var datos: Dictionary = {}
var _mats: Dictionary = {}
var _curvas: Dictionary = {}
var _pool: Dictionary = {}       # nombre -> [contenedores libres]
var _activos: Array = []         # [contenedor, hasta, nombre]
var rastros := 0
var _tiempo := 0.0

func _ready() -> void:
	var f := FileAccess.open("res://data/hechizos_fx.json", FileAccess.READ)
	if f:
		var d = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			datos = d
	z_index = 40

static func activo() -> bool:
	return str(Opciones.v.get("estilo_hechizos", "original")) == "original"

static func calidad() -> String:
	var c := str(Opciones.v.get("calidad_particulas", "auto"))
	if c == "auto" or not TOPES.has(c):
		return "alta" if Opciones.es_pc() else "media"
	return c

## Nombre del prefab original para una familia, un uso y un elemento
func buscar(familia: int, uso: String, elem: String) -> String:
	var ix: Dictionary = datos.get("indice", {}).get(str(familia), {})
	for el in [elem, "Player"]:
		for t in TIPOS[uso]:
			if ix.has(t) and ix[t].has(el):
				return str(ix[t][el])
		if el == "Player" and uso != "rastro":
			break
	for base in RESPALDO[uso]:
		var n: String = "%s_%s" % [base, elem]
		if datos.get("efectos", {}).has(n):
			return n
	return ""

# ---------------------------------------------------------------- construcción
func _mat(e: Dictionary) -> CanvasItemMaterial:
	var k := "%s|%s|%d|%d" % [e.tex, e.add, int(e.uv[0]), int(e.uv[1])]
	if not _mats.has(k):
		var m := CanvasItemMaterial.new()
		if bool(e.add):
			m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		if int(e.uv[0]) * int(e.uv[1]) > 1:
			m.particles_animation = true
			m.particles_anim_h_frames = int(e.uv[0])
			m.particles_anim_v_frames = int(e.uv[1])
			m.particles_anim_loop = false
		_mats[k] = m
	return _mats[k]

func _curva(c: Dictionary) -> Curve:
	var k := str(c.get("curva", []))
	if not _curvas.has(k):
		var cv := Curve.new()
		var mx := 0.001
		for p in c.curva:
			mx = maxf(mx, float(p[1]))
		cv.max_value = maxf(1.0, mx)
		for p in c.curva:
			cv.add_point(Vector2(clampf(float(p[0]), 0.0, 1.0), float(p[1])))
		_curvas[k] = cv
	return _curvas[k]

func _degradado(g: Dictionary) -> Gradient:
	var tiempos: Array = []
	for c in g.c: tiempos.append(float(c[0]))
	for a in g.a: tiempos.append(float(a[0]))
	tiempos.sort()
	var gr := Gradient.new()
	var puntos: Array = []
	var vistos := {}
	for t in tiempos:
		var tt := snappedf(t, 0.001)
		if vistos.has(tt): continue
		vistos[tt] = true
		puntos.append(tt)
	var cols: PackedColorArray = []
	var offs: PackedFloat32Array = []
	for t in puntos:
		var rgb := _interp(g.c, t)
		var al := _interp_a(g.a, t)
		cols.append(Color(rgb[0], rgb[1], rgb[2], al))
		offs.append(t)
	gr.offsets = offs
	gr.colors = cols
	return gr

func _interp(ks: Array, t: float) -> Array:
	if t <= float(ks[0][0]): return ks[0][1]
	for i in range(1, ks.size()):
		if t <= float(ks[i][0]):
			var f := (t - float(ks[i - 1][0])) / maxf(0.0001, float(ks[i][0]) - float(ks[i - 1][0]))
			var a: Array = ks[i - 1][1]; var b: Array = ks[i][1]
			return [lerpf(a[0], b[0], f), lerpf(a[1], b[1], f), lerpf(a[2], b[2], f)]
	return ks[ks.size() - 1][1]

func _interp_a(ks: Array, t: float) -> float:
	if t <= float(ks[0][0]): return float(ks[0][1])
	for i in range(1, ks.size()):
		if t <= float(ks[i][0]):
			var f := (t - float(ks[i - 1][0])) / maxf(0.0001, float(ks[i][0]) - float(ks[i - 1][0]))
			return lerpf(float(ks[i - 1][1]), float(ks[i][1]), f)
	return float(ks[ks.size() - 1][1])

## Un emisor del original como CPUParticles2D. rastro=true: emisión continua (la bala lo va soltando).
func _emisor(e: Dictionary, esc: float, rastro: bool, densidad: float) -> CPUParticles2D:
	var cp := CPUParticles2D.new()
	var tex: Texture2D = Datos.tex(str(e.tex))
	if tex == null:
		return null
	cp.texture = tex
	cp.material = _mat(e)
	var vida_max := maxf(0.05, float(e.vida.max))
	cp.lifetime = vida_max
	cp.lifetime_randomness = clampf(1.0 - float(e.vida.min) / vida_max, 0.0, 0.9)
	var n_rafaga := 0.0
	for r in e.rafagas:
		n_rafaga += float(r[1]) * maxi(1, int(r[2]))
	if rastro:
		var tasa := float(e.tasa) + n_rafaga / REPETIR
		cp.amount = clampi(int(ceil(tasa * vida_max * densidad)), 1, 60)
		cp.local_coords = false
	else:
		var total := n_rafaga + float(e.tasa) * maxf(0.1, float(e.dur))
		cp.amount = clampi(int(ceil(total * densidad)), 1, 50)
		cp.one_shot = true
		cp.explosiveness = 1.0 if n_rafaga >= float(e.tasa) * float(e.dur) else 0.3
	var fo: Dictionary = e.forma
	var r := float(fo.radio) * PX * esc
	if bool(fo.on) and r > 2.0:
		cp.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		cp.emission_sphere_radius = r
	cp.direction = Vector2.UP
	cp.spread = clampf(float(fo.angulo), 1.0, 180.0) if bool(fo.on) and int(fo.tipo) in [4, 5] else 180.0
	cp.initial_velocity_min = float(e.vel.min) * PX * esc
	cp.initial_velocity_max = float(e.vel.max) * PX * esc
	cp.gravity = Vector2(0, float(e.grav) * 9.81 * PX * esc * 0.3)
	var fw := float(tex.get_width()) / maxf(1.0, float(e.uv[0]))
	var esc_tam := PX * esc * VISTA / maxf(1.0, fw)
	cp.scale_amount_min = minf(float(e.tam.min) * float(e.esc), TAM_MAX) * esc_tam
	cp.scale_amount_max = minf(float(e.tam.max) * float(e.esc), TAM_MAX) * esc_tam
	if e.tam_vida is Dictionary and (e.tam_vida as Dictionary).has("curva"):
		cp.scale_amount_curve = _curva(e.tam_vida)
	var rmin := rad_to_deg(float(e.rot.min)); var rmax := rad_to_deg(float(e.rot.max))
	cp.angle_min = minf(rmin, rmax); cp.angle_max = maxf(rmin, rmax)
	var c0: Array = e.color[0]
	if (e.color as Array).size() > 1:
		var c1: Array = e.color[1]
		var gi := Gradient.new()
		gi.set_color(0, Color(c0[0], c0[1], c0[2], c0[3]))
		gi.set_color(1, Color(c1[0], c1[1], c1[2], c1[3]))
		cp.color_initial_ramp = gi
	else:
		cp.color = Color(c0[0], c0[1], c0[2], c0[3])
	if e.col_vida is Dictionary:
		cp.color_ramp = _degradado(e.col_vida)
	if int(e.uv[0]) * int(e.uv[1]) > 1:
		cp.anim_speed_min = 1.0
		cp.anim_speed_max = 1.0
	if bool(e.estirada):
		cp.particle_flag_align_y = true
	cp.position = Vector2(float(e.pos[0]), -float(e.pos[1])) * PX * esc
	cp.emitting = false
	return cp

func _contenedor(nombre: String, esc: float, rastro: bool) -> Node2D:
	var lista: Array = datos.get("efectos", {}).get(nombre, [])
	if lista.is_empty():
		return null
	var dens: float = TOPES.get(calidad(), TOPES.media)[2]
	var c := Node2D.new()
	var vida := 0.0
	# los emisores más importantes primero (más partículas y más grandes), como mucho 6
	var orden := lista.duplicate()
	orden.sort_custom(func(a, b): return float(a.tam.max) * (1.0 + a.rafagas.size()) > float(b.tam.max) * (1.0 + b.rafagas.size()))
	for e in orden.slice(0, 6 if calidad() != "baja" else 3):
		var cp := _emisor(e, esc, rastro, dens)
		if cp:
			c.add_child(cp)
			vida = maxf(vida, float(e.vida.max) + float(e.get("retardo", 0.0)))
	c.set_meta("vida", vida)
	c.set_meta("nombre", nombre)
	return c if c.get_child_count() > 0 else null

func _encender(c: Node2D) -> void:
	for cp in c.get_children():
		(cp as CPUParticles2D).restart()
		(cp as CPUParticles2D).emitting = true

# ---------------------------------------------------------------- uso
func _process(delta: float) -> void:
	_tiempo += delta
	var i := 0
	while i < _activos.size():
		var a: Array = _activos[i]
		if _tiempo >= float(a[1]):
			var c: Node2D = a[0]
			_activos.remove_at(i)
			if not is_instance_valid(c):
				continue
			if bool(c.get_meta("rastro", false)):
				c.queue_free()
			else:
				c.visible = false
				if not _pool.has(a[2]):
					_pool[a[2]] = []
				(_pool[a[2]] as Array).append(c)
		else:
			i += 1

func _suelto(nombre: String, pos: Vector2, esc: float, rot: float = 0.0) -> bool:
	if nombre == "" or _activos.size() >= int(TOPES.get(calidad(), TOPES.media)[0]):
		return false
	var clave := "%s@%.2f" % [nombre, esc]
	var c: Node2D = null
	if _pool.has(clave) and not (_pool[clave] as Array).is_empty():
		c = (_pool[clave] as Array).pop_back()
	if c == null or not is_instance_valid(c):
		c = _contenedor(nombre, esc, false)
		if c == null:
			return false
		add_child(c)
	c.visible = true
	c.position = pos
	c.rotation = rot
	_encender(c)
	_activos.append([c, _tiempo + float(c.get_meta("vida")) + 0.1, clave])
	return true

func impacto(pos: Vector2, familia: int, elem: String, esc: float = 1.0) -> bool:
	return _suelto(buscar(familia, "impacto", elem), pos, esc * Opciones.escala_hechizos(), randf() * TAU)

func explosion(pos: Vector2, familia: int, elem: String, radio_m: float) -> bool:
	var n := buscar(familia, "explosion", elem)
	return _suelto(n, pos, clampf(radio_m / 1.5, 0.6, 2.5) * Opciones.escala_hechizos())

## Rastro de una bala: se pega a la bala y suelta partículas en el mundo. Devuelve el nodo (o null si no toca).
func rastro(bala: Node2D, familia: int, elem: String, esc: float = 1.0) -> Node2D:
	var tope := int(TOPES.get(calidad(), TOPES.media)[1])
	if rastros >= tope:
		return null
	var n := buscar(familia, "rastro", elem)
	if n == "":
		return null
	var c := _contenedor(n, esc * Opciones.escala_hechizos(), true)
	if c == null:
		return null
	c.set_meta("rastro", true)
	bala.add_child(c)
	_encender(c)
	rastros += 1
	return c

## La bala desaparece: el rastro deja de emitir y sus partículas terminan su vida en el mundo.
func soltar_rastro(c: Node2D) -> void:
	if c == null or not is_instance_valid(c):
		return
	rastros = maxi(0, rastros - 1)
	var pos := c.global_position
	c.get_parent().remove_child(c)
	add_child(c)
	c.global_position = pos
	for cp in c.get_children():
		(cp as CPUParticles2D).emitting = false
	_activos.append([c, _tiempo + float(c.get_meta("vida")) + 0.1, ""])
