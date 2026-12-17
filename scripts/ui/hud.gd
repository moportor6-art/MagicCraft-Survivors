extends CanvasLayer
## HUD táctil: vida, experiencia, tiempo, varitas con sus ranuras y maná, joystick flotante, pausa y jefe.

var partida: Node
var numeros_activos: bool:
	get: return bool(Opciones.v.numeros)
var _vida: ProgressBar
var _vida_txt: Label
var _exp: ProgressBar
var _nivel: Label
var _tiempo: Label
var _bajas: Label
var _monedas: Label
var _llaves: Label
## 2.1.3: cada varita va en su propio bloque del editor de HUD (la 5.ª y siguientes comparten el último).
const BLOQUES_VARITA := ["varitas", "varita2", "varita3", "varita4", "varita5"]
var _cajas_varita: Array[VBoxContainer] = []
var _jefe_box: Control
var _jefe_bar: ProgressBar
var _jefe: Enemigo = null
var _aviso: Label
var _joy_base: Control
var _joy_punta: Control
var _joy_dedo := -1
var _joy_origen := Vector2.ZERO
# 0.13: joystick de apuntado (derecha) y botón de cambio rápido de varita
var _apu_base: Control
var _apu_punta: Control
var _apu_dedo := -1
var _apu_origen := Vector2.ZERO
var _btn_cambiar: Button
var _btn_auto: Button

var _oculto := false

## Maldición "Desconcierto": oculta la vida y los recursos.
func ocultar_estado(si: bool) -> void:
	if si == _oculto:
		return
	_oculto = si
	for k in ["estado", "datos", "monedas", "llaves"]:
		if bloques.has(k):
			bloques[k].visible = not si

func apuntando() -> bool:
	return _apu_dedo != -1
var _sacudida := 0.0
var _dps_lbl: Label = null
var _pausa: Control
var _reliq_box: HFlowContainer
var _fps: Label
const RADIO_JOY := 90.0

# ---------------------------------------------------------------- bloques editables (editor de HUD)
const ARCHIVO_HUD := "user://hud.json"
## 2.1.2: "estado" y "datos" se separan en piezas sueltas (nivel, vida, reliquias, FPS, bajas, monedas, llaves).
const NOMBRES := {"nivel": "Nivel", "estado": "Vida", "reliquias": "Reliquias", "fps": "FPS", "tiempo": "Tiempo", "datos": "Bajas", "monedas": "Monedas", "llaves": "Llaves", "pausa": "Pausa", "varitas": "Varita 1", "varita2": "Varita 2", "varita3": "Varita 3", "varita4": "Varita 4", "varita5": "Varita 5", "jefe": "Barra de jefe", "minimapa": "Minimapa", "pociones": "Pociones", "cambiar": "Cambiar varita", "auto": "Botón AUTO"}
const POR_DEFECTO := {
	"horizontal": {"nivel": [0.052, 0.04, 1.0], "estado": [0.116, 0.079, 1.0], "reliquias": [0.155, 0.129, 1.0], "fps": [0.5, 0.215, 1.0], "tiempo": [0.5, 0.06, 1.0], "datos": [0.7, 0.045, 1.0], "monedas": [0.78, 0.045, 1.0], "llaves": [0.86, 0.045, 1.0], "pausa": [0.965, 0.06, 1.0], "varitas": [0.99, 0.917, 1.0], "varita2": [0.99, 0.753, 1.0], "varita3": [0.99, 0.589, 1.0], "varita4": [0.99, 0.425, 1.0], "varita5": [0.99, 0.261, 1.0], "jefe": [0.5, 0.14, 1.0], "minimapa": [0.07, 0.37, 1.0], "pociones": [0.5, 0.92, 1.0], "cambiar": [0.33, 0.92, 1.0], "auto": [0.965, 0.165, 1.0], "joystick": "libre"},
	"vertical": {"nivel": [0.099, 0.022, 1.0], "estado": [0.213, 0.053, 1.0], "reliquias": [0.232, 0.076, 1.0], "fps": [0.65, 0.125, 1.0], "tiempo": [0.5, 0.03, 1.0], "datos": [0.55, 0.058, 1.0], "monedas": [0.69, 0.058, 1.0], "llaves": [0.83, 0.058, 1.0], "pausa": [0.935, 0.03, 1.0], "varitas": [0.99, 0.965, 1.0], "varita2": [0.99, 0.897, 1.0], "varita3": [0.99, 0.829, 1.0], "varita4": [0.99, 0.761, 1.0], "varita5": [0.99, 0.693, 1.0], "jefe": [0.5, 0.29, 1.0], "minimapa": [0.12, 0.215, 1.0], "pociones": [0.2, 0.93, 1.0], "cambiar": [0.2, 0.855, 1.0], "auto": [0.92, 0.1, 1.0], "joystick": "libre"},
}
var bloques: Dictionary = {}
var perfiles: Dictionary = {}
var editor: Control = null

func orientacion() -> String:
	var s := get_viewport().get_visible_rect().size
	return "vertical" if s.y > s.x else "horizontal"

func perfil() -> Dictionary:
	var o := orientacion()
	# 2.1: en PC (pantalla horizontal) hay un perfil propio que se edita igual con el editor de HUD
	var clave := "pc" if Opciones.es_pc() and o == "horizontal" else o
	if not perfiles.has(clave):
		perfiles[clave] = POR_DEFECTO[o].duplicate(true)
	return perfiles[clave]

func _cargar_perfiles() -> void:
	perfiles = {}
	if FileAccess.file_exists(ARCHIVO_HUD):
		var d = JSON.parse_string(FileAccess.open(ARCHIVO_HUD, FileAccess.READ).get_as_text())
		if d is Dictionary:
			perfiles = d
	# 0.4: el joystick pasa a funcionar en toda la pantalla también en perfiles ya guardados
	if not perfiles.has("v04"):
		for o in POR_DEFECTO:
			if perfiles.has(o):
				perfiles[o]["joystick"] = "libre"
		perfiles["v04"] = true
	# 2.1.2: "estado" y "datos" ya no son bloques agrupados; sus posiciones viejas no valen para las piezas sueltas
	if not perfiles.has("v212"):
		for clave in ["horizontal", "vertical", "pc"]:
			if perfiles.has(clave) and perfiles[clave] is Dictionary:
				var o2 := "vertical" if clave == "vertical" else "horizontal"
				for k in ["estado", "datos"]:
					perfiles[clave][k] = POR_DEFECTO[o2][k].duplicate()
				# minimapa y barra de jefe se apartan de las reliquias si seguían en su sitio de antes
				var viejos := {"horizontal": {"minimapa": [0.07, 0.32]}, "vertical": {"minimapa": [0.12, 0.17], "jefe": [0.5, 0.085]}}
				for k in viejos[o2]:
					var d = perfiles[clave].get(k)
					if d is Array and is_equal_approx(float(d[0]), viejos[o2][k][0]) and is_equal_approx(float(d[1]), viejos[o2][k][1]):
						d[0] = POR_DEFECTO[o2][k][0]; d[1] = POR_DEFECTO[o2][k][1]
		perfiles["v212"] = true
	# 2.1.3: "varitas" pasa a ser solo la primera varita; el botón de cambiar varita deja sitio a la pila
	if not perfiles.has("v213"):
		var cambiar_viejo := {"horizontal": [0.7, 0.86], "vertical": [0.82, 0.8]}
		for clave in ["horizontal", "vertical", "pc"]:
			if perfiles.has(clave) and perfiles[clave] is Dictionary:
				var o3 := "vertical" if clave == "vertical" else "horizontal"
				var esc := 1.0
				if perfiles[clave].get("varitas") is Array:
					esc = float(perfiles[clave]["varitas"][2])
				for k in BLOQUES_VARITA:
					perfiles[clave][k] = POR_DEFECTO[o3][k].duplicate()
					perfiles[clave][k][2] = esc
				var d = perfiles[clave].get("cambiar")
				if d is Array and is_equal_approx(float(d[0]), cambiar_viejo[o3][0]) and is_equal_approx(float(d[1]), cambiar_viejo[o3][1]):
					d[0] = POR_DEFECTO[o3]["cambiar"][0]; d[1] = POR_DEFECTO[o3]["cambiar"][1]
		perfiles["v213"] = true
	for clave in ["horizontal", "vertical", "pc"]:
		var o := "vertical" if clave == "vertical" else "horizontal"
		if not perfiles.has(clave):
			if clave == "pc":
				continue
			perfiles[clave] = POR_DEFECTO[o].duplicate(true)
		for k in POR_DEFECTO[o]:
			if not perfiles[clave].has(k):
				perfiles[clave][k] = POR_DEFECTO[o][k] if not (POR_DEFECTO[o][k] is Array) else POR_DEFECTO[o][k].duplicate()

func guardar_perfiles() -> void:
	var f := FileAccess.open(ARCHIVO_HUD, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(perfiles, " "))

func tam_bloque(k: String) -> Vector2:
	var b: Control = bloques[k]
	var t := b.get_combined_minimum_size()
	for c in b.get_children():
		if c is Control:
			t = t.max((c as Control).position + (c as Control).get_combined_minimum_size().max((c as Control).size))
	return t

## Coloca cada bloque según el perfil (centro en fracción de pantalla + escala), sin salirse de la pantalla.
func aplicar_perfil() -> void:
	if not is_inside_tree():
		return
	var vp := get_viewport().get_visible_rect().size
	var pf := perfil()
	_varitas_visibles()
	# reliquias: 10 por fila en horizontal y 8 en vertical
	if bloques.has("reliquias"):
		var ancho := (8 if orientacion() == "vertical" else 10) * FILA_RELIQ
		bloques["reliquias"].custom_minimum_size.x = ancho
		_reliq_box.size = Vector2(ancho, _reliq_box.size.y)
	for k in bloques:
		var d: Array = pf.get(k, POR_DEFECTO[orientacion()][k])
		var b: Control = bloques[k]
		var esc := clampf(float(d[2]), 0.5, 2.0)
		b.scale = Vector2(esc, esc)
		var t := tam_bloque(k) * esc
		var pos := Vector2(float(d[0]) * vp.x, float(d[1]) * vp.y) - t / 2.0
		if k == "reliquias":
			# crece hacia abajo al llenarse de filas: se ancla por la primera fila
			pos.y = float(d[1]) * vp.y - FILA_RELIQ * esc / 2.0
		pos.x = clampf(pos.x, 4.0, maxf(4.0, vp.x - t.x - 4.0))
		pos.y = clampf(pos.y, 14.0, maxf(14.0, vp.y - t.y - 4.0))
		b.position = pos
	_alinear_varitas()

## Un bloque de varita se ve si tiene varita, o en el editor si cabe una varita más ahí.
func _varitas_visibles() -> void:
	if _cajas_varita.is_empty():
		return
	var maximo: int = partida.varitas_max() if partida else 3
	for i in BLOQUES_VARITA.size():
		var caja := _cajas_varita[i]
		var con := caja.get_child_count() > 0
		bloques[BLOQUES_VARITA[i]].visible = con or (editor != null and i < maxi(maximo, 3))
		# vacío en el editor: un recuadro del tamaño de una varita para poder colocarlo
		var tam := _tam_icono()
		caja.custom_minimum_size.y = 0.0 if con else tam * 2 + 30

## Las ranuras se pegan al borde de la pantalla más cercano (derecha o izquierda).
func _alinear_varitas() -> void:
	var mitad := get_viewport().get_visible_rect().size.x / 2.0
	for i in _cajas_varita.size():
		var b: Control = bloques[BLOQUES_VARITA[i]]
		var al := BoxContainer.ALIGNMENT_END if b.position.x + tam_bloque(BLOQUES_VARITA[i]).x * b.scale.x / 2.0 > mitad else BoxContainer.ALIGNMENT_BEGIN
		for fila in _cajas_varita[i].get_children():
			for c in fila.get_children():
				if c is HBoxContainer:
					(c as HBoxContainer).alignment = al

func _tam_icono() -> float:
	var vp := get_viewport().get_visible_rect().size
	return 44.0 if vp.x > vp.y else 38.0

func toca_varitas(p: Vector2) -> bool:
	for k in BLOQUES_VARITA:
		if bloques.has(k) and bloques[k].visible and _rect_bloque(k).has_point(p):
			return true
	return false

const FILA_RELIQ := 36.0
const RELIQ_POR_FILA := 10

func _bloque(k: String, raiz: Control) -> Control:
	var b := Control.new()
	b.name = k
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(b)
	bloques[k] = b
	return b

func _ready() -> void:
	layer = 10
	_cargar_perfiles()
	var raiz := Control.new()
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(raiz)
	# barra de experiencia arriba, a todo lo ancho (fija)
	_exp = _barra(Color(0.45, 0.8, 1.0), Color(0.08, 0.1, 0.18, 0.85))
	_exp.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_exp.offset_bottom = 12
	raiz.add_child(_exp)
	# nivel
	var bn := _bloque("nivel", raiz)
	bn.custom_minimum_size = Vector2(96, 30)
	_nivel = _texto(22)
	bn.add_child(_nivel)
	# vida
	var be := _bloque("estado", raiz)
	be.custom_minimum_size = Vector2(260, 22)
	_vida = _barra(Color(0.9, 0.22, 0.3), Color(0.15, 0.05, 0.08, 0.85))
	_vida.size = Vector2(260, 22)
	be.add_child(_vida)
	_vida_txt = _texto(16)
	_vida_txt.position = Vector2(8, 1)
	be.add_child(_vida_txt)
	# reliquias: filas de 10 que bajan al llenarse (ya no se montan sobre bajas y monedas)
	var br := _bloque("reliquias", raiz)
	br.custom_minimum_size = Vector2(RELIQ_POR_FILA * FILA_RELIQ, FILA_RELIQ)
	_reliq_box = HFlowContainer.new()
	_reliq_box.size = Vector2(RELIQ_POR_FILA * FILA_RELIQ, FILA_RELIQ)
	_reliq_box.add_theme_constant_override("h_separation", 2)
	_reliq_box.add_theme_constant_override("v_separation", 2)
	_reliq_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	br.add_child(_reliq_box)
	# FPS y contadores
	var bf := _bloque("fps", raiz)
	bf.custom_minimum_size = Vector2(300, 22)
	_fps = _texto(14)
	bf.add_child(_fps)
	# tiempo
	var bt := _bloque("tiempo", raiz)
	bt.custom_minimum_size = Vector2(200, 46)
	_tiempo = _texto(34)
	_tiempo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tiempo.size = Vector2(200, 46)
	bt.add_child(_tiempo)
	# bajas, monedas y llaves (cada una por separado)
	_bajas = _dato("datos", raiz)
	_monedas = _dato("monedas", raiz)
	_llaves = _dato("llaves", raiz)
	# botón de pausa
	var bpz := _bloque("pausa", raiz)
	bpz.custom_minimum_size = Vector2(58, 54)
	var bp := Button.new()
	bp.text = "II"
	bp.add_theme_font_size_override("font_size", 28)
	bp.size = Vector2(58, 54)
	bp.pressed.connect(_abrir_pausa)
	bpz.add_child(bp)
	bpz.mouse_filter = Control.MOUSE_FILTER_PASS
	# varitas
	for k in BLOQUES_VARITA:
		var bv := _bloque(k, raiz)
		var caja := VBoxContainer.new()
		caja.add_theme_constant_override("separation", 8)
		caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bv.add_child(caja)
		_cajas_varita.append(caja)
	# jefe
	var bj := _bloque("jefe", raiz)
	bj.custom_minimum_size = Vector2(520, 44)
	_jefe_box = VBoxContainer.new()
	_jefe_box.visible = false
	_jefe_box.size = Vector2(520, 44)
	_jefe_nombre = _texto(18); _jefe_nombre.text = "JEFE"; _jefe_nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_jefe_box.add_child(_jefe_nombre)
	_jefe_bar = _barra(Color(0.85, 0.3, 0.9), Color(0.1, 0.05, 0.12, 0.85))
	_jefe_bar.custom_minimum_size = Vector2(520, 16)
	_jefe_box.add_child(_jefe_bar)
	var marco_jefe := TextureRect.new()
	marco_jefe.texture = Datos.tex("res://assets/ui/UIBossHPFrame_Boss_Mobile.png")
	marco_jefe.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	marco_jefe.stretch_mode = TextureRect.STRETCH_SCALE
	marco_jefe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	marco_jefe.offset_left = -8; marco_jefe.offset_right = 8; marco_jefe.offset_top = -5; marco_jefe.offset_bottom = 5
	marco_jefe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_jefe_bar.add_child(marco_jefe)
	bj.add_child(_jefe_box)
	# cambio rápido de varita (0.13)
	var bcv := _bloque("cambiar", raiz)
	bcv.custom_minimum_size = Vector2(150, 56)
	bcv.mouse_filter = Control.MOUSE_FILTER_PASS
	_btn_cambiar = Button.new()
	_btn_cambiar.text = "Cambiar varita"
	_btn_cambiar.custom_minimum_size = Vector2(150, 56)
	_btn_cambiar.add_theme_font_size_override("font_size", 16)
	_btn_cambiar.focus_mode = Control.FOCUS_NONE
	_btn_cambiar.pressed.connect(func(): partida.rotar_varitas())
	bcv.add_child(_btn_cambiar)
	# 2.1.12: botón flotante AUTO (mejoras y pociones automáticas), movible con el editor de HUD
	var bau := _bloque("auto", raiz)
	bau.custom_minimum_size = Vector2(104, 52)
	bau.mouse_filter = Control.MOUSE_FILTER_PASS
	_btn_auto = Button.new()
	_btn_auto.custom_minimum_size = Vector2(104, 52)
	_btn_auto.add_theme_font_size_override("font_size", 18)
	_btn_auto.focus_mode = Control.FOCUS_NONE
	_btn_auto.pressed.connect(abrir_auto)
	bau.add_child(_btn_auto)
	_pintar_auto()
	# pociones (0.6): toca para beber
	var bpo := _bloque("pociones", raiz)
	bpo.custom_minimum_size = Vector2(4 * 70, 66)
	bpo.mouse_filter = Control.MOUSE_FILTER_PASS
	# 2.1.15: rejilla de 3 por fila (con muchas ranuras de poción del laboratorio ya no se sale ni pisa otras piezas)
	_pociones_box = GridContainer.new()
	_pociones_box.columns = 3
	_pociones_box.add_theme_constant_override("h_separation", 6)
	_pociones_box.add_theme_constant_override("v_separation", 6)
	bpo.add_child(_pociones_box)
	# escudo encima de la barra de vida
	_escudo_bar = _barra(Color(0.55, 0.75, 1.0, 0.85), Color(0, 0, 0, 0))
	_escudo_bar.position = Vector2(0, 0)
	_escudo_bar.size = Vector2(260, 8)
	be.add_child(_escudo_bar)
	# minimapa (0.9): enemigos, élites, jefe y eventos alrededor del mago
	var bm := _bloque("minimapa", raiz)
	bm.custom_minimum_size = Vector2(150, 150)
	_minimapa = Minimapa.new()
	_minimapa.hud = self
	_minimapa.size = Vector2(150, 150)
	_minimapa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bm.add_child(_minimapa)
	# flecha al jefe (y a los eventos) en el borde de la pantalla
	_flechas = Flechas.new()
	_flechas.hud = self
	_flechas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flechas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(_flechas)
	_aviso = _texto(36)
	_aviso.set_anchors_preset(Control.PRESET_CENTER)
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# 2.1.4: el aviso baja de línea y nunca es más ancho que la pantalla
	_aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var media := minf(400.0, get_viewport().get_visible_rect().size.x / 2.0 - 20.0)
	_aviso.offset_left = -media; _aviso.offset_right = media; _aviso.offset_top = -160
	_aviso.modulate.a = 0
	raiz.add_child(_aviso)
	# joystick
	_joy_base = _circulo(RADIO_JOY * 2, Color(1, 1, 1, 0.12))
	_joy_punta = _circulo(64, Color(0.85, 0.7, 1.0, 0.55))
	_joy_base.visible = false
	_joy_punta.visible = false
	raiz.add_child(_joy_base)
	raiz.add_child(_joy_punta)
	_apu_base = _circulo(RADIO_JOY * 2, Color(1.0, 0.6, 0.5, 0.12))
	_apu_punta = _circulo(64, Color(1.0, 0.55, 0.45, 0.55))
	_apu_base.visible = false
	_apu_punta.visible = false
	raiz.add_child(_apu_base)
	raiz.add_child(_apu_punta)
	get_viewport().size_changed.connect(func(): call_deferred("aplicar_perfil"))
	call_deferred("aplicar_perfil")

var _pociones_box: GridContainer
var _escudo_bar: ProgressBar
var _firma_pociones := ""
var _minimapa: Control
var _flechas: Control

class Minimapa extends Control:
	var hud: Node
	const ALCANCE := 28.0   # metros del centro al borde
	func _process(_d: float) -> void:
		queue_redraw()
	func _draw() -> void:
		var p: Node = hud.partida
		if p == null:
			return
		var c := size / 2.0
		var r := size.x / 2.0
		draw_circle(c, r, Color(0.05, 0.03, 0.1, 0.6))
		draw_arc(c, r, 0, TAU, 48, Color(0.8, 0.7, 1.0, 0.6), 2.0, true)
		var jp: Vector2 = p.jugador.position
		var k := r / (ALCANCE * 64.0)
		var n := 0
		for e in p.enemigos:
			if not is_instance_valid(e) or not e.vivo:
				continue
			var d: Vector2 = (e.position - jp) * k
			if e.es_jefe:
				d = d.limit_length(r - 6.0)
				draw_circle(c + d, 6.0, Color(1.0, 0.25, 0.9))
			elif e.es_elite:
				if d.length() < r - 3.0:
					draw_circle(c + d, 3.5, Color(1.0, 0.7, 0.2))
			else:
				n += 1
				if n < 180 and d.length() < r - 2.0:
					draw_rect(Rect2(c + d - Vector2.ONE, Vector2(2, 2)), Color(1.0, 0.3, 0.3, 0.8))
		for ev in p.eventos:
			if not is_instance_valid(ev):
				continue
			var d2: Vector2 = ((ev.position - jp) * k).limit_length(r - 5.0)
			draw_circle(c + d2, 4.5, ev.COLOR.get(ev.tipo, Color.WHITE))
		draw_circle(c, 3.5, Color.WHITE)

class Flechas extends Control:
	var hud: Node
	func _process(_d: float) -> void:
		queue_redraw()
	func _draw() -> void:
		var p: Node = hud.partida
		if p == null:
			return
		var xf: Transform2D = p.get_viewport().get_canvas_transform()
		var vis := Rect2(Vector2.ZERO, size).grow(-34.0)
		for e in p.enemigos:
			if is_instance_valid(e) and e.vivo and e.es_jefe:
				_flecha(xf * e.position, vis, Color(1.0, 0.25, 0.9), 22.0)
		for ev in p.eventos:
			if is_instance_valid(ev):
				_flecha(xf * ev.position, vis, Color(ev.COLOR.get(ev.tipo, Color.WHITE), 0.75), 13.0)
	func _flecha(sp: Vector2, vis: Rect2, col: Color, t: float) -> void:
		if vis.has_point(sp):
			return
		var c := vis.get_center()
		var d := sp - c
		var esc := minf(absf(vis.size.x / 2.0 / maxf(absf(d.x), 0.001)), absf(vis.size.y / 2.0 / maxf(absf(d.y), 0.001)))
		var pos := c + d * minf(esc, 1.0)
		var dir := d.normalized()
		var lado := dir.orthogonal()
		draw_colored_polygon(PackedVector2Array([pos + dir * t, pos - dir * t * 0.6 + lado * t * 0.7, pos - dir * t * 0.6 - lado * t * 0.7]), col)

func _barra(fg: Color, bg: Color) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	var est: Array = Datos.barra_estilos(fg, bg)
	var f: StyleBox = est[0]
	var g: StyleBoxFlat = est[2]
	g.border_color = Color(0.17, 0.13, 0.08, 0.95); g.set_border_width_all(2 if bg.a > 0.0 else 0)
	b.add_theme_stylebox_override("fill", f)
	b.add_theme_stylebox_override("background", g)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b

func _dato(k: String, raiz: Control) -> Label:
	var b := _bloque(k, raiz)
	b.custom_minimum_size = Vector2(100, 30)
	var l := _texto(18)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size = Vector2(100, 30)
	b.add_child(l)
	return l

func _texto(t: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", t)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.1))
	l.add_theme_constant_override("outline_size", 7)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _circulo(d: float, c: Color) -> Control:
	var p := Panel.new()
	var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(int(d / 2))
	s.border_color = Color(1, 1, 1, 0.3); s.set_border_width_all(3)
	p.add_theme_stylebox_override("panel", s)
	p.size = Vector2(d, d)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p

# ---------------------------------------------------------------- joystick flotante (mitad izquierda)
func _input(ev: InputEvent) -> void:
	if partida == null or partida.en_pausa or editor != null:
		return
	var ancho := get_viewport().get_visible_rect().size.x
	if ev is InputEventScreenTouch:
		# tocar el panel de varitas abre el editor de varitas; el botón de pausa no mueve al mago
		if ev.pressed and toca_varitas(ev.position) and _joy_dedo == -1:
			abrir_editor_varitas()
			return
		if _rect_bloque("pausa").grow(10).has_point(ev.position):
			return
		if not partida.pociones.is_empty() and _rect_bloque("pociones").grow(6).has_point(ev.position):
			return
		if _btn_cambiar.visible and _rect_bloque("cambiar").grow(6).has_point(ev.position):
			return
		if _btn_auto and _btn_auto.is_visible_in_tree() and _rect_bloque("auto").grow(6).has_point(ev.position):
			return
		var manual := bool(Opciones.v.get("apuntado_manual", false)) or Datos.clasico
		if manual and ev.position.x > ancho * 0.5 and (_apu_dedo == -1 or ev.index == _apu_dedo):
			if ev.pressed and _apu_dedo == -1:
				_apu_dedo = ev.index
				_apu_origen = ev.position
				_apu_base.visible = true
				_apu_punta.visible = true
				_apu_base.position = _apu_origen - _apu_base.size / 2
				_mover_apu(ev.position)
				return
			elif not ev.pressed and ev.index == _apu_dedo:
				_soltar_apu()
				return
		if not ev.pressed and ev.index == _apu_dedo:
			_soltar_apu()
			return
		var lado := str(perfil().get("joystick", "libre"))
		if manual:
			lado = "izquierda"
		var en_zona := true
		if lado == "izquierda":
			en_zona = ev.position.x < ancho * (0.5 if manual else 0.6)
		elif lado == "derecha":
			en_zona = ev.position.x > ancho * 0.4
		if ev.pressed and _joy_dedo == -1 and en_zona:
			_joy_dedo = ev.index
			_joy_origen = ev.position
			_joy_base.visible = true
			_joy_punta.visible = true
			_joy_base.position = _joy_origen - _joy_base.size / 2
			_mover_joy(ev.position)
		elif not ev.pressed and ev.index == _joy_dedo:
			_soltar_joy()
	elif ev is InputEventScreenDrag and ev.index == _joy_dedo:
		_mover_joy(ev.position)
	elif ev is InputEventScreenDrag and ev.index == _apu_dedo:
		_mover_apu(ev.position)

func _mover_apu(p: Vector2) -> void:
	var d := p - _apu_origen
	if d.length() > RADIO_JOY:
		_apu_origen += d - d.normalized() * RADIO_JOY
		_apu_base.position = _apu_origen - _apu_base.size / 2
		d = p - _apu_origen
	_apu_punta.position = _apu_origen + d - _apu_punta.size / 2
	partida.apuntado_manual = d.normalized() if d.length() > RADIO_JOY * 0.2 else Vector2.ZERO

func _soltar_apu() -> void:
	_apu_dedo = -1
	_apu_base.visible = false
	_apu_punta.visible = false
	partida.apuntado_manual = Vector2.ZERO

## Mando Bluetooth: botones (los sticks se leen en la partida).
func _unhandled_input(ev: InputEvent) -> void:
	if partida == null:
		return
	# 2.1: teclado de PC
	if ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.is_action_pressed("mc_pausa") and not partida.en_pausa and editor == null:
			_abrir_pausa()
			get_viewport().set_input_as_handled()
		elif ev.is_action_pressed("mc_varitas") and not partida.en_pausa and editor == null:
			abrir_editor_varitas()
			get_viewport().set_input_as_handled()
		elif ev.is_action_pressed("mc_cambiar") and not partida.en_pausa:
			partida.rotar_varitas()
		elif ev.is_action_pressed("mc_pocion1"):
			partida.usar_pocion(0)
		elif ev.is_action_pressed("mc_pocion2"):
			partida.usar_pocion(1)
		elif ev.is_action_pressed("mc_pocion3"):
			partida.usar_pocion(2)
		return
	# rueda del ratón: cambiar de varita; clic en el panel de varitas: editor
	if ev is InputEventMouseButton and ev.pressed and not partida.en_pausa and editor == null:
		if ev.button_index == MOUSE_BUTTON_WHEEL_UP or ev.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			partida.rotar_varitas()
		elif ev.button_index == MOUSE_BUTTON_LEFT and toca_varitas(ev.position):
			abrir_editor_varitas()
		elif ev.button_index == MOUSE_BUTTON_LEFT and _rect_bloque("pociones").has_point(ev.position):
			pass
		return
	if not (ev is InputEventJoypadButton) or not ev.pressed:
		return
	match ev.button_index:
		JOY_BUTTON_START:
			if not partida.en_pausa:
				_abrir_pausa()
		JOY_BUTTON_Y:
			if not partida.en_pausa and editor == null:
				abrir_editor_varitas()
		JOY_BUTTON_X:
			if not partida.en_pausa:
				partida.rotar_varitas()
		JOY_BUTTON_LEFT_SHOULDER:
			partida.usar_pocion(0)
		JOY_BUTTON_RIGHT_SHOULDER:
			partida.usar_pocion(1)

func _rect_bloque(k: String) -> Rect2:
	var b: Control = bloques[k]
	return Rect2(b.position, tam_bloque(k) * b.scale)

func _mover_joy(p: Vector2) -> void:
	var d := p - _joy_origen
	if d.length() > RADIO_JOY:
		# el joystick sigue al dedo si se pasa del borde
		_joy_origen += d - d.normalized() * RADIO_JOY
		_joy_base.position = _joy_origen - _joy_base.size / 2
		d = p - _joy_origen
	_joy_punta.position = _joy_origen + d - _joy_punta.size / 2
	var v := d / RADIO_JOY
	partida.entrada_tactil = v if v.length() > 0.15 else Vector2.ZERO

func _soltar_joy() -> void:
	if _apu_dedo != -1:
		_soltar_apu()
	_joy_dedo = -1
	_joy_base.visible = false
	_joy_punta.visible = false
	partida.entrada_tactil = Vector2.ZERO

# ---------------------------------------------------------------- refresco
func _process(delta: float) -> void:
	if partida == null:
		return
	var j: Jugador = partida.jugador
	_vida.max_value = j.vida_max
	_vida.value = j.vida
	_vida_txt.text = ("%d / %d" % [ceili(j.vida), int(j.vida_max)]) + (("  +%d" % ceili(j.escudo)) if j.escudo > 0.5 else "")
	_escudo_bar.visible = j.escudo > 0.5
	_escudo_bar.max_value = j.vida_max
	_escudo_bar.value = minf(j.escudo, j.vida_max)
	_refrescar_pociones()
	_btn_cambiar.visible = partida.varitas.size() > 1
	_exp.max_value = partida.exp_siguiente
	_exp.value = partida.exp
	_nivel.text = "Nv. %d" % partida.nivel
	var t := int(partida.tiempo)
	_tiempo.text = ("Oleada %d · %02d:%02d" % [partida.sf.oleada, t / 60, t % 60]) if partida.sf else "%02d:%02d" % [t / 60, t % 60]
	if Datos.mundo:
		_tiempo.text = ("Final · %02d:%02d" % [t / 60, t % 60]) if partida.en_final else "Piso %d/10 · %02d:%02d" % [Datos.mapa_id, t / 60, t % 60]
	elif partida.cl:
		_tiempo.text = ("Final · %02d:%02d" % [t / 60, t % 60]) if partida.en_final else "Clásico · Piso %d/10 · %02d:%02d" % [Datos.mapa_id, t / 60, t % 60]
	if _minimapa and partida.cl == null:
		_minimapa.visible = not partida.rel.has("m_niebla")   # 2.0: Puerta de niebla
	_bajas.text = "☠ %d" % partida.bajas
	_monedas.text = "● %d" % partida.oro
	_llaves.text = "Llaves %d" % partida.llaves
	# sin llaves no se ve, salvo en el editor de HUD para poder colocarlo
	_llaves.visible = partida.llaves > 0 or editor != null
	_refrescar_varitas()
	# 2.1.16: medidor de daño del espantapájaros
	var td: String = partida.texto_dps()
	if td != "" and _dps_lbl == null:
		_dps_lbl = _texto(16)
		_dps_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.6))
		_dps_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_dps_lbl)
	if _dps_lbl:
		_dps_lbl.visible = td != ""
		_dps_lbl.text = td
		_dps_lbl.position = Vector2(14, get_viewport().get_visible_rect().size.y * 0.34)
	_fps.visible = bool(Opciones.v.get("mostrar_fps", false)) or editor != null
	if _fps.visible:
		_fps.text = "FPS %d · enemigos %d · hechizos %d" % [Engine.get_frames_per_second(), partida.enemigos.size(), partida.proyectiles.size()]
	if _jefe and is_instance_valid(_jefe) and _jefe.vivo:
		_jefe_bar.max_value = _jefe.vida_max
		_jefe_bar.value = _jefe.vida
	_mover_sacudida()

func _refrescar_pociones() -> void:
	var f := str(partida.pociones) + str(partida.pociones_max)
	if f == _firma_pociones:
		return
	_firma_pociones = f
	for c in _pociones_box.get_children():
		c.queue_free()
	for i in partida.pociones_max:
		var b := Button.new()
		b.custom_minimum_size = Vector2(64, 64)
		var sp := Datos.caja("UISlotPotionUnhover", 14, 6)
		for k in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(k, sp)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if i < partida.pociones.size():
			b.icon = Datos.icono_pocion(partida.pociones[i])
			var k: int = i
			b.pressed.connect(func(): partida.usar_pocion(k))
		else:
			b.disabled = true
			b.modulate = Color(1, 1, 1, 0.35)
		_pociones_box.add_child(b)

var _firma_varitas := ""
func _refrescar_varitas() -> void:
	var firma := ""
	for v: Varita in partida.varitas:
		firma += str(v.id) + str(v.ranuras) + str(v.secundarias)
	for r in partida.reliquias:
		firma += "r%d:%d" % [r, partida.reliquias[r]]
	if firma != _firma_varitas:
		_firma_varitas = firma
		_rehacer_varitas()
	for i in partida.varitas.size():
		var v: Varita = partida.varitas[i]
		var n := mini(i, _cajas_varita.size() - 1)
		var caja := _cajas_varita[n]
		if i - n >= caja.get_child_count():
			break
		var fila := caja.get_child(i - n)
		var mp: ProgressBar = fila.get_node("mp")
		mp.max_value = v.mp_max
		mp.value = v.mp
		var slots: HBoxContainer = fila.get_node("ranuras")
		for k in slots.get_child_count():
			var c: Control = slots.get_child(k)
			c.modulate = Color(1, 1, 1, 1) if (k == v.indice and not v.recargando) else Color(0.75, 0.75, 0.8, 0.85)
		var rec: ProgressBar = fila.get_node("recarga")
		rec.value = v.progreso_recarga if v.recargando else 1.0
		var cg: ProgressBar = fila.get_node_or_null("carga")
		if cg:
			cg.max_value = v.carga_max
			cg.value = minf(v.carga, v.carga_max)

func _rehacer_varitas() -> void:
	for caja in _cajas_varita:
		for c in caja.get_children():
			caja.remove_child(c)
			c.queue_free()
	for c in _reliq_box.get_children():
		c.queue_free()
	for r in partida.reliquias:
		var tr := TextureRect.new()
		tr.texture = Datos.icono_reliquia(int(r))
		tr.custom_minimum_size = Vector2(34, 34)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_reliq_box.add_child(tr)
	var tam := _tam_icono()
	for iv in partida.varitas.size():
		var v: Varita = partida.varitas[iv]
		var fila := VBoxContainer.new()
		fila.add_theme_constant_override("separation", 3)
		fila.alignment = BoxContainer.ALIGNMENT_END
		var top := HBoxContainer.new()
		top.alignment = BoxContainer.ALIGNMENT_END
		var ic := TextureRect.new()
		ic.texture = Datos.icono_varita(v.id)
		ic.custom_minimum_size = Vector2(tam, tam)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var nom := _texto(15)
		nom.text = v.nombre()
		top.add_child(nom)
		top.add_child(ic)
		fila.add_child(top)
		var slots := HBoxContainer.new()
		slots.name = "ranuras"
		slots.add_theme_constant_override("separation", 3)
		slots.alignment = BoxContainer.ALIGNMENT_END
		for s in v.ranuras:
			var marco := Panel.new()
			var h: Dictionary = Datos.hechizos.get(s, {})
			var tipo := str(h.get("tipo", ""))
			var tinte: Color = {"proyectil": Color(1.0, 0.75, 1.2), "modificador": Color(0.7, 1.0, 1.3), "pasivo": Color(1.3, 1.15, 0.7), "invocacion": Color(0.75, 1.3, 0.8)}.get(tipo, Color(0.8, 0.8, 0.85, 0.8))
			var st := Datos.caja("UISlot_Normal_Unhover", 20, 0, tinte)
			marco.add_theme_stylebox_override("panel", st)
			marco.custom_minimum_size = Vector2(tam, tam)
			marco.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if s != 0:
				var t := TextureRect.new()
				t.texture = Datos.icono_hechizo(s)
				t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				t.offset_left = 3; t.offset_top = 3; t.offset_right = -3; t.offset_bottom = -3
				marco.add_child(t)
				if int(h.get("level", 1)) > 1:
					var lv := _texto(12)
					lv.text = "★".repeat(int(h.level))
					lv.position = Vector2(2, tam - 18)
					marco.add_child(lv)
			slots.add_child(marco)
		fila.add_child(slots)
		var mp := _barra(Color(0.35, 0.55, 1.0), Color(0.05, 0.07, 0.15, 0.85))
		mp.name = "mp"
		mp.custom_minimum_size = Vector2(0, 10)
		fila.add_child(mp)
		var rec := _barra(Color(0.95, 0.85, 0.5), Color(0.1, 0.1, 0.1, 0.6))
		rec.name = "recarga"
		rec.max_value = 1.0
		rec.custom_minimum_size = Vector2(0, 5)
		fila.add_child(rec)
		if v.carga_max > 0.0:
			var cg := _barra(Color(0.4, 1.0, 0.6), Color(0.05, 0.12, 0.08, 0.8))
			cg.name = "carga"
			cg.custom_minimum_size = Vector2(0, 6)
			fila.add_child(cg)
		_cajas_varita[mini(iv, _cajas_varita.size() - 1)].add_child(fila)
	# todas las varitas con el mismo ancho, para que el editor las muestre parejas
	var ancho := 0.0
	for caja in _cajas_varita:
		for f in caja.get_children():
			ancho = maxf(ancho, (f as Control).get_combined_minimum_size().x)
	for caja in _cajas_varita:
		caja.custom_minimum_size.x = maxf(ancho, tam * 6)
		caja.size.x = caja.custom_minimum_size.x
	call_deferred("aplicar_perfil")

# ---------------------------------------------------------------- avisos
## 1.1: fundido rápido a negro (al cruzar una puerta en el modo clásico).
func fundido() -> void:
	var r := ColorRect.new()
	r.color = Color(0, 0, 0, 1)
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(r)
	var tw := r.create_tween()
	tw.tween_property(r, "color:a", 0.0, 0.35)
	tw.tween_callback(r.queue_free)

## 2.1: chuleta de controles de PC que se desvanece sola.
func ayuda_teclas() -> void:
	if not Opciones.es_pc() or not bool(Opciones.v.get("ayuda_teclas", true)):
		return
	var l := Label.new()
	l.text = "WASD / flechas: moverte  ·  Ratón: apuntar  ·  Rueda o Q: cambiar varita\nTab o E: varitas  ·  1-3: pociones  ·  Esc: pausa  ·  F11: pantalla completa"
	l.add_theme_font_size_override("font_size", 17)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	l.add_theme_constant_override("outline_size", 6)
	l.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	l.offset_top = -230; l.offset_bottom = -170
	var mitad := minf(420.0, get_viewport().get_visible_rect().size.x / 2.0 - 16.0)   # 2.1.6: ventana estrecha
	l.offset_left = -mitad; l.offset_right = mitad
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	var tw := l.create_tween()
	tw.tween_interval(14.0)
	tw.tween_property(l, "modulate:a", 0.0, 1.5)
	tw.tween_callback(l.queue_free)

## 2.1.15: aviso pequeño que no tapa nada ni para la partida (lo elegido en automático sin pausa)
var _notas: VBoxContainer = null
func nota(t: String, icono: Texture2D = null, color: Color = Color.WHITE) -> void:
	if _notas == null or not is_instance_valid(_notas):
		_notas = VBoxContainer.new()
		_notas.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_notas.add_theme_constant_override("separation", 4)
		_notas.set_anchors_preset(Control.PRESET_CENTER_TOP)
		add_child(_notas)
	var vp := get_viewport().get_visible_rect().size
	_notas.position = Vector2(vp.x * 0.5 - 190.0, vp.y * (0.16 if vp.y > vp.x else 0.2))
	_notas.size = Vector2(380, 0)
	while _notas.get_child_count() >= 4:
		var vieja := _notas.get_child(0)
		_notas.remove_child(vieja)
		vieja.queue_free()
	var fila := HBoxContainer.new()
	fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 6)
	if icono:
		var ic := TextureRect.new()
		ic.texture = icono
		ic.custom_minimum_size = Vector2(30, 30)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fila.add_child(ic)
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", 18)
	l.add_theme_color_override("font_color", color.lightened(0.3))
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.1))
	l.add_theme_constant_override("outline_size", 6)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.add_child(l)
	_notas.add_child(fila)
	var tw := fila.create_tween()
	tw.tween_interval(2.2)
	tw.tween_property(fila, "modulate:a", 0.0, 0.6)
	tw.tween_callback(fila.queue_free)

func aviso(t: String) -> void:
	var ancho := minf(get_viewport().get_visible_rect().size.x - 40.0, 800.0)
	_aviso.offset_left = -ancho / 2.0; _aviso.offset_right = ancho / 2.0
	_aviso.add_theme_font_size_override("font_size", 36 if t.length() < 40 else 28)
	_aviso.text = t
	var tw := create_tween()
	_aviso.modulate.a = 1.0
	tw.tween_property(_aviso, "modulate:a", 0.0, 1.2).set_delay(1.5)

var _jefe_nombre: Label
var _bocadillo: Control = null

## 2.1.4: lo que dice un NPC sale en un bocadillo de cómic sobre él (antes era un aviso que se salía de la pantalla)
func bocadillo(nombre: String, texto: String, pos_mundo: Vector2, seg: float = -1.0, sigue: Node2D = null) -> void:
	if _bocadillo and is_instance_valid(_bocadillo):
		_bocadillo.queue_free()
	_bocadillo = load("res://scripts/ui/bocadillo.gd").new()
	_bocadillo.configurar(nombre, texto, pos_mundo, seg if seg > 0.0 else 2.5 + texto.length() / 18.0, sigue)
	_aviso.get_parent().add_child(_bocadillo)

func jefe(e: Enemigo) -> void:
	_jefe = e
	_jefe_box.visible = e != null
	if e != null:
		_jefe_nombre.text = str(Datos.enemigos.get(e.clave, {}).get("nombre", "Jefe"))
		if partida:
			partida.cinematica("jefe:%s" % e.clave)
			partida.al_aparecer_jefe()

## 2.1.14: sacudida por "trauma" (skill game-feel): se suma, baja con el tiempo real (también durante la pausa
## de impacto) y mueve la cámara con senos suaves en vez de saltos aleatorios cada fotograma, que vibraban como estática.
## f es la fuerza de antes (5 = golpe normal, 10 = fase de jefe); la opción "sacudida" la escala de 0 a 100 %.
var _trauma := 0.0
var _trauma_us := 0
var _trauma_fase := 0.0

func sacudir(f: float = 5.0) -> void:
	if _trauma <= 0.0:
		_trauma_us = Time.get_ticks_usec()
	_trauma = minf(1.0, _trauma + f / 14.0)
	_sacudida = _trauma

func _mover_sacudida() -> void:
	if partida == null or partida.camara == null:
		return
	if _trauma <= 0.0:
		partida.camara.offset = Vector2.ZERO
		return
	var ahora := Time.get_ticks_usec()
	var dt := (ahora - _trauma_us) / 1000000.0
	_trauma_us = ahora
	_trauma = maxf(0.0, _trauma - 1.6 * dt)
	_sacudida = _trauma
	var fuerza := _trauma * _trauma * float(Opciones.v.get("sacudida", 70)) / 100.0
	_trauma_fase += dt * 30.0
	partida.camara.offset = Vector2(sin(_trauma_fase * 1.7), sin(_trauma_fase * 2.3)) * Vector2(22, 15) * fuerza

# ---------------------------------------------------------------- pausa y final
func _panel_centrado(ancho: float, alto: float) -> PanelContainer:
	var fondo := ColorRect.new()
	fondo.color = Color(0.03, 0.02, 0.06, 0.7)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	var p := PanelContainer.new()
	var st := Datos.caja("UIMenueConfirmBG", 40, 26)
	p.add_theme_stylebox_override("panel", st)
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.custom_minimum_size = Vector2(ancho, alto)
	p.offset_left = -ancho / 2; p.offset_right = ancho / 2; p.offset_top = -alto / 2; p.offset_bottom = alto / 2
	fondo.add_child(p)
	return p

func _boton(t: String, f: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(0, 62)
	b.add_theme_font_size_override("font_size", 24)
	b.pressed.connect(func():
		Sonido.efecto("SE_UIClick")
		f.call())
	return b

## 2.1.12: el botón AUTO muestra si las mejoras automáticas están activas
func _pintar_auto() -> void:
	if _btn_auto == null:
		return
	var on := bool(Opciones.v.get("auto_mejoras", false))
	_btn_auto.text = "AUTO ✓" if on else "AUTO"
	_btn_auto.add_theme_color_override("font_color", Color(0.55, 1.0, 0.6) if on else Color(0.85, 0.85, 0.9))
	_btn_auto.visible = bool(Opciones.v.get("boton_auto", true)) or editor != null

## Panel del botón AUTO: lo que el juego hace solo por ti en esta partida
func abrir_auto() -> void:
	if partida.en_pausa or partida.terminada:
		return
	partida.en_pausa = true
	_soltar_joy()
	Sonido.efecto("SE_UIOpen")
	var p := _panel_centrado(minf(560.0, get_viewport().get_visible_rect().size.x - 30.0), 520)
	var fondo := p.get_parent()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	var t := _texto(30); t.text = "Automático"; t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var AM = preload("res://scripts/juego/auto_mejoras.gd")
	var cm := CheckButton.new()
	cm.text = "Elegir las mejoras solo\n(perfil: %s)" % str(AM.perfil().nombre)
	cm.add_theme_font_size_override("font_size", 20)
	cm.button_pressed = bool(Opciones.v.get("auto_mejoras", false))
	cm.toggled.connect(func(x):
		Opciones.poner("auto_mejoras", x)
		_pintar_auto())
	v.add_child(cm)
	var ex := _texto(15)
	ex.text = "Sube de nivel lo que ya llevas, busca los hechizos que van con tu personaje, pide ranuras cuando no hay hueco y te cura si vas mal."
	ex.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ex.modulate = Color(1, 1, 1, 0.75)
	v.add_child(ex)
	# 2.1.15: con pausa (ves la elección y puedes tocar otra) o sin pausa (aviso pequeño)
	var om := OptionButton.new()
	om.add_theme_font_size_override("font_size", 19)
	om.clip_text = true
	om.fit_to_longest_item = false
	var amodos := ["pausa", "sin_pausa"]
	for x in ["Con pausa (ves la elección)", "Sin pausa (aviso pequeño)"]:
		om.add_item(x)
	om.selected = maxi(0, amodos.find(str(Opciones.v.get("auto_mejoras_modo", "pausa"))))
	om.item_selected.connect(func(i): Opciones.poner("auto_mejoras_modo", amodos[i]))
	v.add_child(om)
	var lp := _texto(20); lp.text = "Pociones automáticas"
	v.add_child(lp)
	var op := OptionButton.new()
	op.add_theme_font_size_override("font_size", 19)
	op.clip_text = true
	op.fit_to_longest_item = false
	var modos := ["inteligente", "emergencia", "no"]
	for x in ["Inteligente", "Solo emergencias", "No"]:
		op.add_item(x)
	op.selected = maxi(0, modos.find(str(Opciones.v.get("pociones_auto", "inteligente"))))
	op.item_selected.connect(func(i): Opciones.poner("pociones_auto", modos[i]))
	v.add_child(op)
	var ca := CheckButton.new()
	ca.text = "Armar las varitas solo"
	ca.add_theme_font_size_override("font_size", 20)
	ca.button_pressed = bool(Opciones.v.get("auto_armar", true))
	ca.toggled.connect(func(x): Opciones.poner("auto_armar", x))
	v.add_child(ca)
	var nota := _texto(14)
	nota.text = "Puedes mover o agrandar este botón en Pausa > Editar HUD, y ocultarlo en Opciones > Mod Plus."
	nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nota.modulate = Color(1, 1, 1, 0.6)
	v.add_child(nota)
	v.add_child(_boton("Listo", func():
		fondo.queue_free()
		partida.en_pausa = false))

func _abrir_pausa() -> void:
	if partida.en_pausa or partida.terminada:
		return
	partida.en_pausa = true
	_soltar_joy()
	Sonido.efecto("SE_UIOpen")
	var p := _panel_centrado(440, 580)
	_pausa = p.get_parent()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	p.add_child(v)
	var t := _texto(34); t.text = "Pausa"; t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	v.add_child(_boton("Continuar", func():
		_pausa.queue_free()
		partida.en_pausa = false))
	v.add_child(_boton("Opciones", func():
		var o := preload("res://scripts/ui/opciones_ui.gd").new()
		add_child(o)))
	v.add_child(_boton("Varitas y hechizos", func():
		_pausa.queue_free()
		partida.en_pausa = false
		abrir_editor_varitas()))
	v.add_child(_boton("Editar HUD", func():
		_pausa.queue_free()
		abrir_editor()))
	v.add_child(_boton("Guardar y salir", func():
		if partida.guardar_estado():
			get_tree().change_scene_to_file("res://escenas/menu.tscn")))
	v.add_child(_boton("Abandonar partida", func():
		partida.cerrar_partida(false)
		get_tree().change_scene_to_file("res://escenas/menu.tscn")))
	v.get_child(1).call_deferred("grab_focus")
	if Datos.lab("disipar") > 0 and not partida.invocaciones.is_empty():
		v.add_child(_boton("Devolver invocaciones", func():
			for x in partida.invocaciones:
				if is_instance_valid(x):
					x.terminar()
			aviso("Invocaciones devueltas")))
	if not partida.registro_auto.is_empty():
		var ta := _texto(15)
		var ult: Array = partida.registro_auto.slice(maxi(0, partida.registro_auto.size() - 8))
		ta.text = "Elegido solo en esta partida (%d): %s" % [partida.registro_auto.size(), ", ".join(ult)] + (" …" if partida.registro_auto.size() > 8 else "")
		ta.add_theme_color_override("font_color", Color(0.7, 0.85, 1.0))
		ta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(ta)
	if not partida.grupos_activos.is_empty():
		var tg := _texto(16)
		tg.text = "Conjuntos: " + ", ".join(partida.grupos_activos.map(func(g): return str(g.nombre)))
		tg.add_theme_color_override("font_color", Color(0.6, 1.0, 0.7))
		tg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(tg)
	if Datos.lab("monitor") > 0 and not partida.dano_por_familia.is_empty():
		var ks: Array = partida.dano_por_familia.keys()
		ks.sort_custom(func(a, b): return float(partida.dano_por_familia[a]) > float(partida.dano_por_familia[b]))
		var lineas: Array = []
		for k in ks.slice(0, 6):
			var nom := "Quemadura y otros"
			if int(k) == -2:
				nom = "Duendecillos guardianes"
			if int(k) >= 0 and Datos.familias.has(int(k)):
				nom = str(Datos.hechizos[Datos.familias[int(k)][0]].nombre)
			elif int(k) >= 0 and Datos.familias.has(float(k)):
				nom = str(Datos.hechizos[Datos.familias[float(k)][0]].nombre)
			lineas.append("%s: %d" % [nom, int(partida.dano_por_familia[k])])
		var tdm := _texto(15)
		tdm.text = "Daño por hechizo:\n" + "\n".join(lineas)
		tdm.add_theme_color_override("font_color", Color(1.0, 0.85, 0.6))
		v.add_child(tdm)
	if not partida.maldiciones.is_empty():
		var lm: Array = []
		for mid in partida.maldiciones:
			lm.append("%s%s" % [str(Datos.maldiciones[mid].nombre), (" ×%d" % int(partida.maldiciones[mid])) if int(partida.maldiciones[mid]) > 1 else ""])
		var tm := _texto(16)
		tm.text = "Maldiciones: " + ", ".join(lm)
		tm.add_theme_color_override("font_color", Color(1.0, 0.5, 0.6))
		tm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(tm)

func final(victoria: bool) -> void:
	_soltar_joy()
	var p := _panel_centrado(560, 620)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)
	var t := _texto(40)
	t.text = ("¡Has completado el mundo!" if Datos.recorrido() else "¡%s superado!" % str(partida.mapa.get("nombre", "Piso"))) if victoria else ("Sin Fin: llegaste a la oleada %d" % partida.sf.oleada if partida.sf else "Has caído")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", Color(1, 0.85, 0.4) if victoria else Color(1, 0.5, 0.55))
	v.add_child(t)
	if not victoria:
		# 1.2: la ilustración de "vuelta al campamento" del original (con la de la temporada)
		var td := Datos.arte_temporada("derrota")
		if td:
			var im := TextureRect.new()
			im.texture = td
			im.custom_minimum_size = Vector2(0, 96)
			im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			v.add_child(im)
	var s := _texto(22)
	var tt := int(partida.tiempo)
	s.text = "%s  %s\n" % [str(partida.mapa.get("nombre", "")), "★".repeat(Datos.estrellas)] + "Tiempo: %02d:%02d\nNivel: %d\nEnemigos derrotados: %d\nDaño total: %d\nMonedas: %d" % [tt / 60, tt % 60, partida.nivel, partida.bajas, int(partida.dano_total), partida.oro]
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(s)
	var rm: Dictionary = partida.resumen_meta
	if not rm.is_empty():
		var dm := _texto(24)
		dm.text = "+%d ◆ diamantes" % int(rm.diamantes)
		dm.add_theme_color_override("font_color", Color(0.55, 0.9, 1.0))
		dm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(dm)
		for n in (rm.nuevos as Array).slice(0, 5):
			var ln := _texto(17)
			ln.text = str(n)
			ln.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45))
			ln.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			v.add_child(ln)
	_bloque_sobrante(v)
	v.add_child(_boton("Jugar otra vez", func(): get_tree().change_scene_to_file("res://escenas/partida.tscn")))
	v.add_child(_boton("Menú", func(): get_tree().change_scene_to_file("res://escenas/menu.tscn")))
	v.get_child(v.get_child_count() - 2).call_deferred("grab_focus")

## 2.1.7: lo que te sobró: guardarlo en el baúl para la próxima partida o venderlo barato por diamantes
func _bloque_sobrante(v: VBoxContainer) -> void:
	var so: Dictionary = partida.sobrante()
	var n_p: int = (so.pociones as Array).size()
	if n_p == 0 and int(so.llaves) == 0 and int(so.oro) < partida.ORO_POR_DIAMANTE and int(so.hechizos) < partida.HECHIZOS_POR_DIAMANTE:
		partida.sobrante_resuelto = true
		return
	var partes: Array = []
	if n_p > 0: partes.append("%d poción%s" % [n_p, "" if n_p == 1 else "es"])
	if int(so.llaves) > 0: partes.append("%d llave%s" % [int(so.llaves), "" if int(so.llaves) == 1 else "s"])
	if int(so.oro) > 0: partes.append("%d monedas" % int(so.oro))
	if int(so.hechizos) > 0: partes.append("%d hechizos en la bolsa" % int(so.hechizos))
	var t := _texto(18)
	t.text = "Te sobró: " + ", ".join(partes)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var nota := _texto(14)
	nota.text = "El baúl guarda hasta %d pociones y %d llaves para tu próxima partida. Las monedas y los hechizos solo se venden." % [partida.BAUL_POCIONES, partida.BAUL_LLAVES]
	nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nota.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nota.modulate = Color(1, 1, 1, 0.7)
	v.add_child(nota)
	# 2.1.15: si elegiste "recordar", se hace solo
	var auto := str(Opciones.v.get("sobrante_auto", "preguntar"))
	if auto in ["guardar", "vender"]:
		t.text = partida.resolver_sobrante(auto) + "\n(automático: cámbialo en Opciones → Mod Plus)"
		t.add_theme_color_override("font_color", Color(0.55, 0.9, 1.0))
		nota.visible = false
		return
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 8)
	v.add_child(fila)
	var rec := CheckBox.new()
	rec.text = "Recordar mi elección para las próximas partidas"
	rec.add_theme_font_size_override("font_size", 16)
	v.add_child(rec)
	var bg := _boton("Guardar en el baúl" + (" (+%d ◆)" % partida.precio_sobrante("guardar") if partida.precio_sobrante("guardar") > 0 else ""), func(): pass)
	var bv := _boton("Vender todo (+%d ◆)" % partida.precio_sobrante("vender"), func(): pass)
	for b in [bg, bv]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 19)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		fila.add_child(b)
	var hecho := func(como: String):
		if rec.button_pressed:
			Opciones.poner("sobrante_auto", como)
		rec.visible = false
		t.text = partida.resolver_sobrante(como)
		t.add_theme_color_override("font_color", Color(0.55, 0.9, 1.0))
		nota.visible = false
		fila.visible = false
	bg.pressed.connect(hecho.bind("guardar"))
	bv.pressed.connect(hecho.bind("vender"))

func abrir_editor() -> void:
	partida.en_pausa = true
	editor = preload("res://scripts/ui/editor_hud.gd").new()
	editor.hud = self
	add_child(editor)
	editor.tree_exited.connect(func():
		editor = null
		partida.en_pausa = false
		aplicar_perfil())

func abrir_editor_varitas() -> void:
	if partida.en_pausa or partida.terminada:
		return
	_soltar_joy()
	partida.en_pausa = true
	var ed := preload("res://scripts/ui/editor_varitas.gd").new()
	ed.partida = partida
	add_child(ed)
	ed.tree_exited.connect(func():
		_firma_varitas = ""
		partida.en_pausa = false)
