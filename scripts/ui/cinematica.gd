extends Control
## Cinemáticas (1.1). Como en el original, no son vídeos: escenas montadas en el motor con el bioma de fondo,
## barras de cine, fundidos, cámara lenta sobre el escenario, el mago animado, retratos que entran por los lados
## y el diálogo con texto que se escribe solo. Botón "Saltar" (o B / Escape) para saltarla entera.
## Uso: var c = load("res://scripts/ui/cinematica.gd").new(); c.datos = Datos.cinematica("intro"); add_child(c)
## Sin class_name.

signal terminado

var datos: Dictionary = {}
var _i := -1
var _escribiendo := false
var _tw_texto: Tween
var _musica_antes: AudioStream = null

var _fondo: TextureRect
var _escenario: Node2D
var _mago: AnimatedSprite2D
var _barra_sup: ColorRect
var _barra_inf: ColorRect
var _negro: ColorRect
var _ret_izq: TextureRect
var _ret_der: TextureRect
var _caja: PanelContainer
var _nombre: Label
var _texto: Label
var _pista: Label
var _titulo: Label
var _saltar: Button
var _listo := false
var _cerrando := false

const TINTE := {"bosque_rojo": Color(0.85, 0.8, 0.8), "cripta_honda": Color(0.75, 0.72, 0.8), "ruinas_cristal": Color(0.8, 0.85, 0.88),
	"templo_azul": Color(0.8, 0.86, 0.95), "abismo_hondo": Color(0.85, 0.82, 0.95), "cripta": Color(0.78, 0.76, 0.8), "ruinas": Color(0.85, 0.75, 0.78),
	"templo": Color(0.8, 0.82, 0.92), "abismo": Color(0.82, 0.78, 0.92)}

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	var tam := get_viewport_rect().size
	# 2.1.19: escenas con varias ramas (en el original eliges una pregunta): se añade una al azar
	var ramas: Array = datos.get("ramas", [])
	if not ramas.is_empty():
		datos = datos.duplicate()
		datos.lineas = (datos.get("lineas", []) as Array) + (ramas[randi() % ramas.size()] as Array)
	var tema := str(datos.get("tema", ""))
	if tema == "" and get_tree().current_scene and get_tree().current_scene.get("mapa") is Dictionary:
		tema = str(get_tree().current_scene.mapa.get("tema", "bosque"))
	if tema == "":
		tema = "bosque"
	# escenario: suelo del bioma con un paneo lento de cámara
	var base := ColorRect.new()
	base.color = Color(0.02, 0.02, 0.04)
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base)
	_fondo = TextureRect.new()
	_fondo.texture = Datos.tex("res://assets/mapa/suelo0.png" if tema == "bosque" else "res://assets/mapa/%s/suelo.png" % tema)
	_fondo.stretch_mode = TextureRect.STRETCH_TILE
	_fondo.size = tam * 1.3
	_fondo.position = -tam * 0.15
	_fondo.pivot_offset = tam * 0.65
	_fondo.modulate = TINTE.get(tema, Color(0.82, 0.86, 0.8)) * Color(0.75, 0.75, 0.8)
	_fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fondo)
	_escenario = Node2D.new()
	_escenario.position = Vector2(tam.x * 0.5, tam.y * 0.62)
	add_child(_escenario)
	_decorar(tema, tam)
	var luz := Sprite2D.new()
	luz.texture = Datos.tex("res://assets/fx/glow1.png")
	luz.material = Datos.mat_suma
	luz.modulate = Color(0.6, 0.7, 1.0, 0.35)
	luz.scale = Vector2.ONE * tam.y / 256.0 * 0.9
	_escenario.add_child(luz)
	# en las de jefe, el jefe aparece en escena frente al mago
	var cuando := str(datos.get("cuando", ""))
	if cuando.begins_with("jefe"):
		var clave := cuando.get_slice(":", 1)
		var tj := Datos.tex("res://assets/enemigos/%s/0.png" % clave)
		if tj:
			var sj := Sprite2D.new()
			sj.texture = tj
			sj.position = Vector2(tam.x * 0.22, -tam.y * 0.08)
			sj.scale = Vector2.ONE * (tam.y * 0.42 / maxf(tj.get_width(), tj.get_height()))
			sj.flip_h = true
			_escenario.add_child(sj)
			var b := create_tween().set_loops()
			b.tween_property(sj, "position:y", sj.position.y - 8.0, 0.9).set_trans(Tween.TRANS_SINE)
			b.tween_property(sj, "position:y", sj.position.y, 0.9).set_trans(Tween.TRANS_SINE)
	_mago = AnimatedSprite2D.new()
	_mago.sprite_frames = _frames_mago()
	if _mago.sprite_frames and _mago.sprite_frames.has_animation("GroundIdleDown"):
		var esc := tam.y * 0.30 / 233.0
		_mago.scale = Vector2(esc, esc)
		_mago.play("GroundIdleDown")
		var piv: Vector2 = _mago.sprite_frames.get_meta("GroundIdleDown", Vector2(75, 227))
		_mago.offset = -piv + Vector2(75, 117)
	_escenario.add_child(_mago)
	# retratos a los lados (el héroe a la izquierda)
	_ret_izq = _retrato(true, tam)
	_ret_der = _retrato(false, tam)
	# barras de cine
	_barra_sup = _barra(tam, true)
	_barra_inf = _barra(tam, false)
	# caja de diálogo
	_caja = PanelContainer.new()
	_caja.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_caja.offset_left = 24; _caja.offset_right = -24
	_caja.offset_top = -tam.y * 0.11 - 150; _caja.offset_bottom = -tam.y * 0.11 - 12
	# 2.1.4: viñeta de cómic que crece hacia arriba con el texto (antes tenía alto fijo y en el móvil el texto se salía)
	_caja.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_caja.add_theme_stylebox_override("panel", load("res://scripts/ui/bocadillo.gd").estilo())
	_caja.draw.connect(_dibujar_cola)
	_caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caja.modulate.a = 0.0
	add_child(_caja)
	var vb := VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caja.add_child(vb)
	_nombre = Label.new()
	_nombre.add_theme_font_size_override("font_size", 26)
	_nombre.add_theme_color_override("font_color", Color(0.45, 0.18, 0.55))
	vb.add_child(_nombre)
	_texto = Label.new()
	_texto.add_theme_font_size_override("font_size", 23)
	_texto.add_theme_color_override("font_color", Color(0.1, 0.07, 0.12))
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(_texto)
	_pista = Label.new()
	_pista.text = "Toca para seguir"
	_pista.add_theme_font_size_override("font_size", 15)
	_pista.add_theme_color_override("font_color", Color(0.3, 0.25, 0.35))
	_pista.modulate = Color(1, 1, 1, 0.7)
	_pista.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	vb.add_child(_pista)
	_titulo = Label.new()
	_titulo.text = str(datos.get("titulo", ""))
	_titulo.add_theme_font_size_override("font_size", 46)
	_titulo.add_theme_color_override("font_color", Color(0.95, 0.85, 1.0))
	_titulo.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.1))
	_titulo.add_theme_constant_override("outline_size", 12)
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titulo.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_titulo.offset_left = -tam.x * 0.45; _titulo.offset_right = tam.x * 0.45
	_titulo.offset_top = -tam.y * 0.3; _titulo.offset_bottom = -tam.y * 0.3 + 70
	_titulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_titulo.modulate.a = 0.0
	add_child(_titulo)
	_saltar = Button.new()
	_saltar.text = "Saltar »"
	_saltar.add_theme_font_size_override("font_size", 24)
	_saltar.custom_minimum_size = Vector2(170, 64)
	_saltar.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_saltar.offset_left = -194; _saltar.offset_right = -20; _saltar.offset_top = 14; _saltar.offset_bottom = 78
	_saltar.process_mode = Node.PROCESS_MODE_ALWAYS
	_saltar.pressed.connect(func():
		Sonido.efecto("SE_UIClick")
		_terminar())
	add_child(_saltar)
	_negro = ColorRect.new()
	_negro.color = Color.BLACK
	_negro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_negro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_negro)
	move_child(_saltar, get_child_count() - 1)
	# música de la escena
	if Sonido._musica:
		_musica_antes = Sonido._musica.stream
	if str(datos.get("musica", "")) != "":
		Sonido.musica(str(datos.musica))
	_entrada(tam)

var _cola_izq := true

## Colita de la viñeta: sale de arriba hacia el retrato del que habla
func _dibujar_cola() -> void:
	var w := _caja.size.x
	var x := w * (0.2 if _cola_izq else 0.8)
	var borde := Color(0.06, 0.04, 0.08)
	var punta := Vector2(x + (-26.0 if _cola_izq else 26.0), -34.0)
	_caja.draw_colored_polygon(PackedVector2Array([Vector2(x - 20, 3), Vector2(x + 20, 3), punta + Vector2(0, -6)]), borde)
	_caja.draw_colored_polygon(PackedVector2Array([Vector2(x - 14, 6), Vector2(x + 14, 6), punta]), Color(0.99, 0.97, 0.92))

func _retrato(izq: bool, tam: Vector2) -> TextureRect:
	var r := TextureRect.new()
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var w := minf(tam.x * 0.42, tam.y * 0.62)
	r.size = Vector2(w, tam.y * 0.62)
	r.position = Vector2(tam.x * 0.02 if izq else tam.x * 0.98 - w, tam.y * 0.11 + 10)
	r.set_meta("x", r.position.x)
	r.flip_h = not izq
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.modulate.a = 0.0
	add_child(r)
	return r

func _barra(tam: Vector2, arriba: bool) -> ColorRect:
	var b := ColorRect.new()
	b.color = Color.BLACK
	b.size = Vector2(tam.x, tam.y * 0.11)
	b.position = Vector2(0, -b.size.y if arriba else tam.y)
	b.set_meta("fin", 0.0 if arriba else tam.y - b.size.y)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(b)
	return b

func _decorar(tema: String, tam: Vector2) -> void:
	var lista: Variant = Datos._leer("res://assets/mapa/%s/deco.json" % tema) if tema != "bosque" else ["d4_1", "d4_2", "d2_21", "d2_22", "d1_1", "d2_1"]
	if not (lista is Array) or (lista as Array).is_empty():
		return
	var ruta := "res://assets/mapa/deco/%s.png" if tema == "bosque" else "res://assets/mapa/" + tema + "/deco/%s.png"
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(datos.get("id", "")))
	for i in 7:
		var t := Datos.tex(ruta % str(lista[rng.randi() % lista.size()]))
		if t == null:
			continue
		var s := Sprite2D.new()
		s.texture = t
		var lado := -1.0 if i % 2 == 0 else 1.0
		s.position = Vector2(lado * rng.randf_range(tam.x * 0.18, tam.x * 0.5), rng.randf_range(-tam.y * 0.35, tam.y * 0.2))
		s.scale = Vector2.ONE * (tam.y * 0.22 / maxf(t.get_width(), t.get_height())) * rng.randf_range(0.8, 1.3)
		s.modulate = Color(0.8, 0.8, 0.85)
		_escenario.add_child(s)

func _frames_mago() -> SpriteFrames:
	var carpeta := Datos.carpeta_personaje()
	var meta: Variant = Datos._leer(carpeta + "/meta.json")
	if not (meta is Dictionary) or not (meta as Dictionary).has("anims"):
		return null
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	for nombre in ["GroundIdleDown"]:
		if not meta.anims.has(nombre):
			continue
		var a: Dictionary = meta.anims[nombre]
		var t := Datos.tex(carpeta + "/%s.png" % nombre)
		sf.add_animation(nombre)
		sf.set_animation_speed(nombre, float(meta.get("fps", 12)))
		var cols := int(a.get("cols", a.frames))
		for f in int(a.frames):
			var at := AtlasTexture.new()
			at.atlas = t
			at.region = Rect2((f % cols) * float(a.w), (f / cols) * float(a.h), float(a.w), float(a.h))
			sf.add_frame(nombre, at)
		sf.set_meta(nombre, Vector2(a.pivot[0], a.pivot[1]))
	return sf

## Fundido desde negro, barras, título y cámara; luego la primera línea.
func _entrada(tam: Vector2) -> void:
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_negro, "color:a", 0.0, 0.7)
	tw.tween_property(_barra_sup, "position:y", float(_barra_sup.get_meta("fin")), 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(_barra_inf, "position:y", float(_barra_inf.get_meta("fin")), 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var lineas := (datos.get("lineas", []) as Array).size()
	var dur := clampf(lineas * 4.0, 8.0, 90.0)
	var cam := create_tween().set_parallel(true)
	cam.tween_property(_fondo, "scale", Vector2.ONE * 1.12, dur).set_trans(Tween.TRANS_SINE)
	cam.tween_property(_fondo, "position", _fondo.position + Vector2(-tam.x * 0.05, -tam.y * 0.03), dur).set_trans(Tween.TRANS_SINE)
	cam.tween_property(_escenario, "scale", Vector2.ONE * 1.08, dur).set_trans(Tween.TRANS_SINE)
	var tt := create_tween()
	if _titulo.text != "":
		tt.tween_interval(0.3)
		tt.tween_property(_titulo, "modulate:a", 1.0, 0.5)
		tt.tween_interval(1.0)
		tt.tween_property(_titulo, "modulate:a", 0.0, 0.5)
	tt.tween_property(_caja, "modulate:a", 1.0, 0.25)
	tt.tween_callback(func():
		_listo = true
		_siguiente())

func _siguiente() -> void:
	var ls: Array = datos.get("lineas", [])
	_i += 1
	if _i >= ls.size():
		_terminar()
		return
	var l: Dictionary = ls[_i]
	var izq := str(l.get("lado", "der")) == "izq"
	var activo := _ret_izq if izq else _ret_der
	var otro := _ret_der if izq else _ret_izq
	var tex := Datos.tex("res://assets/npc/retratos/%d.png" % int(l.r))
	if activo.texture != tex or activo.modulate.a < 0.5:
		activo.texture = tex
		var x0: float = float(activo.get_meta("x"))
		activo.position.x = x0 + (-60.0 if izq else 60.0)
		var tw := create_tween().set_parallel(true)
		tw.tween_property(activo, "position:x", x0, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(activo, "modulate", Color(1, 1, 1, 1), 0.25)
	else:
		create_tween().tween_property(activo, "modulate", Color(1, 1, 1, 1), 0.15)
	if otro.modulate.a > 0.0:
		create_tween().tween_property(otro, "modulate", Color(0.45, 0.45, 0.5, otro.modulate.a), 0.15)
	activo.scale = Vector2.ONE
	_nombre.text = str(l.n)
	_texto.text = str(l.t)
	_texto.add_theme_font_size_override("font_size", 23 if str(l.t).length() < 110 else 20)
	_cola_izq = izq
	_caja.queue_redraw()
	_texto.visible_ratio = 0.0
	_escribiendo = true
	_pista.visible = false
	if _tw_texto:
		_tw_texto.kill()
	_tw_texto = create_tween()
	_tw_texto.tween_property(_texto, "visible_ratio", 1.0, maxf(0.3, str(l.t).length() / 45.0))
	_tw_texto.tween_callback(func():
		_escribiendo = false
		_pista.visible = true)
	# el mago "habla" con un pequeño salto cuando es su línea
	if izq and _mago:
		var s := create_tween()
		s.tween_property(_mago, "position:y", -10.0, 0.08)
		s.tween_property(_mago, "position:y", 0.0, 0.12)
	Sonido.efecto("SE_UIClick", -16)

func _avanzar() -> void:
	if not _listo or _cerrando:
		return
	if _escribiendo:
		if _tw_texto:
			_tw_texto.kill()
		_texto.visible_ratio = 1.0
		_escribiendo = false
		_pista.visible = true
		return
	_siguiente()

func _gui_input(ev: InputEvent) -> void:
	if (ev is InputEventScreenTouch and ev.pressed) or (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT):
		accept_event()
		_avanzar()

func _unhandled_input(ev: InputEvent) -> void:
	if ev.is_action_pressed("ui_cancel") or (ev is InputEventJoypadButton and ev.pressed and ev.button_index in [JOY_BUTTON_B, JOY_BUTTON_START]):
		get_viewport().set_input_as_handled()
		_terminar()
	elif ev.is_action_pressed("ui_accept") or (ev is InputEventJoypadButton and ev.pressed and ev.button_index == JOY_BUTTON_A):
		get_viewport().set_input_as_handled()
		_avanzar()

## Fin (o "Saltar"): queda como vista, fundido a negro y vuelve la música de antes.
func _terminar() -> void:
	if _cerrando:
		return
	_cerrando = true
	Datos.marcar_cine(str(datos.get("id", "")))
	if _tw_texto:
		_tw_texto.kill()
	_saltar.disabled = true
	var tw := create_tween()
	tw.tween_property(_negro, "color:a", 1.0, 0.35)
	tw.tween_callback(func():
		if _musica_antes and Sonido._musica and Sonido._musica.stream != _musica_antes:
			Sonido._musica.stream = _musica_antes
			Sonido._musica.play()
		terminado.emit())
	tw.tween_property(self, "modulate:a", 0.0, 0.3)
	tw.tween_callback(queue_free)
