extends RefCounted
## 2.1.16: objetos rompibles del original (cajas, vasijas, tablones, huesos, cristales, pilares y arbustos).
## Son el mismo decorado del mapa (sprites T*_D1..D4 del cliente), ahora con vida: los hechizos y las explosiones los rompen.
## Premios como en el original (OutputMgr.GetRewardD1_T0 / D1_T3 / D4_T3):
##   · cajas del bosque (D1_T3): 15 % de 1 moneda (5 monedas del piso 9 en adelante);
##   · cajas de la cripta (D1_T0): con la investigación Caja fuerte, un 3 % salen de hierro (brillan) y dan
##     5 monedas, una llave o salud (10 PS), a partes iguales; si no, 15 % de 1 moneda;
##   · arbustos del bosque (D4_T3): con Bayas silvestres, un 3 % llevan bayas (salud, 5 PS);
##   · el resto (vasijas, tablones, huesos, cristales, pilares) solo se rompen.
## Sin class_name (se carga con preload).

const VIDA := {"D1": 30.0, "D2": 20.0, "D3": 60.0, "D4": 15.0, "hierro": 90.0}
const SONIDO := {"D1": "SE_Dead_WoodenBox", "D2": "SE_Dead_Wooden", "D3": "SE_Dead_Rock", "D4": "SE_Dead_Bush", "hierro": "SE_Dead_Rock"}
const TAM_CHUNK := 1024.0

var partida: Node
var _por_chunk: Dictionary = {}   # Vector2i -> Array de objetos {s, pos, r, vida, clase, premio, clave}
var rotos: Dictionary = {}        # clave -> true (no vuelven a salir al volver a esa zona)
var rotos_total := 0

func _init(p: Node) -> void:
	partida = p

## ¿Este sprite de decorado se rompe? Devuelve su clase ("D1".."D4") o "" si es solo decorado.
static func clase_de(nombre: String) -> String:
	var n := nombre.to_upper()
	if "ORNAMENT" in n or "_SO" in n or n.begins_with("SO") or n == "THICK" or n.ends_with("_H") or "_H_" in n or "_H1" in n or "_H2" in n or n.begins_with("D2_H"):
		return ""   # adornos, lámparas y objetos especiales: no se rompen
	for c in ["D1", "D2", "D3", "D4"]:
		if n.begins_with(c + "_") or ("_" + c + "_") in n or n.ends_with("_" + c):
			return c
	return ""

## Tema del original al que pertenece el sprite (para sus premios)
static func tema_de(nombre: String, tema_mapa: String) -> String:
	if nombre.begins_with("T0_"): return "T0"
	if nombre.begins_with("T3_") or nombre.begins_with("d"): return "T3"
	return "T?" if tema_mapa != "" else "T?"

## Decide el premio al crear el objeto (igual que el original, que lo decide al aparecer)
func premio(clase: String, tema: String, rng: RandomNumberGenerator) -> Dictionary:
	var piso: int = int(partida.mapa.get("id", 1)) if partida.mapa is Dictionary else 1
	if clase == "D1" and tema == "T0":
		var caja: float = float(Datos.lab("caja_fuerte")) / 100.0
		var v := rng.randf()
		if caja > 0.0 and v <= caja:
			match rng.randi() % 3:
				0: return {"tipo": "salud", "valor": 10.0, "hierro": true}
				1: return {"tipo": "llave", "valor": 1.0, "hierro": true}
				_: return {"tipo": "oro", "valor": 5.0, "hierro": true}
		if v <= caja + 0.15:
			return {"tipo": "oro", "valor": 1.0}
		return {}
	if clase == "D1" and tema == "T3":
		if rng.randf() <= 0.15:
			return {"tipo": "oro", "valor": 5.0 if piso >= 9 else 1.0}
		return {}
	if clase == "D4" and tema == "T3":
		var bayas: float = float(Datos.lab("bayas")) / 100.0
		if bayas > 0.0 and rng.randf() <= bayas:
			return {"tipo": "salud", "valor": 5.0, "bayas": true}
	return {}

func registrar(k: Vector2i, i: int, s: Sprite2D, clase: String, prem: Dictionary) -> void:
	var clave := "%d,%d,%d" % [k.x, k.y, i]
	if rotos.has(clave):
		s.queue_free()
		return
	var hierro := bool(prem.get("hierro", false))
	if hierro:
		s.modulate = Color(0.75, 0.82, 0.95)   # caja de hierro: más gris y con brillo
		var g := Sprite2D.new()
		g.texture = Datos.tex("res://assets/fx/glow1.png")
		g.material = Datos.mat_suma
		g.modulate = Color(1.0, 0.85, 0.4, 0.45)
		g.scale = Vector2.ONE * 1.6
		g.position = s.offset
		s.add_child(g)
	var tex_h: float = s.texture.get_height() * s.scale.y if s.texture else 64.0
	var o := {"s": s, "pos": s.position + Vector2(0, -tex_h * 0.3), "r": maxf(22.0, tex_h * 0.35),
		"vida": float(VIDA.get("hierro" if hierro else clase, 30.0)), "clase": "hierro" if hierro else clase, "premio": prem, "clave": clave}
	if not _por_chunk.has(k):
		_por_chunk[k] = []
	_por_chunk[k].append(o)

func quitar_chunk(k: Vector2i) -> void:
	_por_chunk.erase(k)

func vaciar() -> void:
	_por_chunk.clear()

## Golpe en un punto (radio en píxeles). Devuelve true si dio a algún objeto.
func golpear(pos: Vector2, radio: float, dano: float, todos: bool = false, excluir = null) -> bool:
	if _por_chunk.is_empty():
		return false
	var dio := false
	var cx := floori(pos.x / TAM_CHUNK)
	var cy := floori(pos.y / TAM_CHUNK)
	var alcance := 1 if radio > 200.0 else 0
	for x in range(cx - 1 - alcance, cx + 2 + alcance):
		for y in range(cy - 1 - alcance, cy + 2 + alcance):
			var l: Array = _por_chunk.get(Vector2i(x, y), [])
			if l.is_empty():
				continue
			for j in range(l.size() - 1, -1, -1):
				var o: Dictionary = l[j]
				var rr: float = radio + float(o.r)
				if o.pos.distance_squared_to(pos) > rr * rr:
					continue
				if excluir is Dictionary:
					if excluir.has(o.clave):
						continue
					excluir[o.clave] = true
				dio = true
				o.vida = float(o.vida) - dano
				if float(o.vida) <= 0.0:
					l.remove_at(j)
					_romper(o)
				else:
					_feedback(o, dano)
				if not todos:
					return true
	return dio

## 2.1.17: golpe visible (antes un destello blanco casi invisible): tiembla, se pone rojo, saltan astillas y sale el daño
var _etiquetas := 0   # 2.1.18: números de daño de objetos en pantalla (con tope)

func _feedback(o: Dictionary, dano: float) -> void:
	if not is_instance_valid(o.s):
		return
	# 2.1.18 (hotfix): los rayos y chorros golpean cada fotograma; antes cada golpe creaba un texto, dos chispas y una
	# animación nuevos (cientos de nodos por segundo en partidas largas). Ahora el daño se acumula y se muestra
	# como mucho ~8 veces por segundo por objeto, y nunca más de 20 textos a la vez.
	o["acum"] = float(o.get("acum", 0.0)) + dano
	var ahora := Time.get_ticks_msec()
	if ahora - int(o.get("fb_t", 0)) < 120:
		return
	o["fb_t"] = ahora
	dano = float(o.acum)
	o["acum"] = 0.0
	var s: Sprite2D = o.s
	var base: Vector2 = o.get("base", s.position)
	o["base"] = base
	s.self_modulate = Color(1.8, 0.55, 0.5)
	var previo = o.get("tw")
	if previo is Tween and (previo as Tween).is_valid():
		(previo as Tween).kill()
	var tw := s.create_tween()
	o["tw"] = tw
	tw.tween_property(s, "position", base + Vector2(6, 0), 0.03)
	tw.tween_property(s, "position", base + Vector2(-5, 0), 0.04)
	tw.tween_property(s, "position", base, 0.04)
	tw.parallel().tween_property(s, "self_modulate", Color.WHITE, 0.15)
	for i in 2:
		partida.chispa(o.pos + Vector2(randf_range(-14, 14), randf_range(-14, 14)), Color(0.8, 0.65, 0.45), 0.6)
	if _etiquetas >= 20:
		return
	_etiquetas += 1
	var l := Label.new()
	l.text = str(int(ceilf(dano)))
	l.add_theme_font_size_override("font_size", 20)
	l.add_theme_color_override("font_color", Color(1.0, 0.85, 0.6))
	l.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.0))
	l.add_theme_constant_override("outline_size", 5)
	l.position = o.pos + Vector2(-10, -40)
	l.z_index = 20
	partida.add_child(l)
	var tl := l.create_tween()
	tl.tween_property(l, "position:y", l.position.y - 40.0, 0.5)
	tl.parallel().tween_property(l, "modulate:a", 0.0, 0.5)
	tl.tween_callback(func():
		_etiquetas -= 1
		l.queue_free())

## 2.1.17: golpe a lo largo de un segmento (rayos, láseres, chorros)
func golpear_segmento(a: Vector2, b: Vector2, ancho: float, dano: float) -> bool:
	var dio := false
	var largo := a.distance_to(b)
	var vistos := {}
	var cx := floori(((a + b) * 0.5).x / TAM_CHUNK)
	var cy := floori(((a + b) * 0.5).y / TAM_CHUNK)
	var alc := 1 + int(largo / TAM_CHUNK)
	for x in range(cx - alc, cx + alc + 1):
		for y in range(cy - alc, cy + alc + 1):
			var l: Array = _por_chunk.get(Vector2i(x, y), [])
			for j in range(l.size() - 1, -1, -1):
				var o: Dictionary = l[j]
				if vistos.has(o.clave):
					continue
				var q := Geometry2D.get_closest_point_to_segment(o.pos, a, b)
				if q.distance_to(o.pos) <= ancho + float(o.r):
					vistos[o.clave] = true
					dio = true
					o.vida = float(o.vida) - dano
					if float(o.vida) <= 0.0:
						l.remove_at(j)
						_romper(o)
					else:
						_feedback(o, dano)
	return dio

## 2.1.17: el objeto rompible más cercano (para que las varitas les disparen cuando no hay enemigos, como en el original)
func mas_cercano(pos: Vector2, alcance: float) -> Dictionary:
	var mejor: Dictionary = {}
	var md := alcance * alcance
	var cx := floori(pos.x / TAM_CHUNK)
	var cy := floori(pos.y / TAM_CHUNK)
	for x in range(cx - 1, cx + 2):
		for y in range(cy - 1, cy + 2):
			for o in _por_chunk.get(Vector2i(x, y), []):
				var d: float = (o.pos as Vector2).distance_squared_to(pos)
				if d < md:
					md = d
					mejor = o
	return mejor

func _romper(o: Dictionary) -> void:
	rotos[o.clave] = true
	rotos_total += 1
	Sonido.efecto(str(SONIDO.get(o.clase, "SE_Dead_Wooden")), -8, 0.04)
	var s: Sprite2D = o.s
	var previo = o.get("tw")
	if previo is Tween and (previo as Tween).is_valid():
		(previo as Tween).kill()
	if is_instance_valid(s):
		var base := s.scale
		var tw := s.create_tween()
		tw.tween_property(s, "scale", Vector2(base.x * 1.3, base.y * 0.3), 0.12)
		tw.parallel().tween_property(s, "modulate:a", 0.0, 0.16)
		tw.tween_callback(s.queue_free)
	for i in 5:
		partida.chispa(o.pos + Vector2(randf_range(-18, 18), randf_range(-18, 18)), Color(0.75, 0.62, 0.45), 0.8)
	var pr: Dictionary = o.premio
	if not pr.is_empty():
		partida._soltar(str(pr.tipo), o.pos, float(pr.valor))
