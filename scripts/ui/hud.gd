extends CanvasLayer
## HUD táctil: vida, experiencia, tiempo, varitas con sus ranuras y maná, joystick flotante, pausa y jefe.

var partida: Node
var numeros_activos := true
var _vida: ProgressBar
var _vida_txt: Label
var _exp: ProgressBar
var _nivel: Label
var _tiempo: Label
var _datos: Label
var _varitas_box: VBoxContainer
var _jefe_box: Control
var _jefe_bar: ProgressBar
var _jefe: Enemigo = null
var _aviso: Label
var _joy_base: Control
var _joy_punta: Control
var _joy_dedo := -1
var _joy_origen := Vector2.ZERO
var _sacudida := 0.0
var _pausa: Control
var _reliq_box: HBoxContainer
const RADIO_JOY := 90.0

func _ready() -> void:
	layer = 10
	var raiz := Control.new()
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(raiz)
	# barra de experiencia arriba, a todo lo ancho
	_exp = _barra(Color(0.45, 0.8, 1.0), Color(0.08, 0.1, 0.18, 0.85))
	_exp.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_exp.offset_bottom = 12
	raiz.add_child(_exp)
	_nivel = _texto(22)
	_nivel.position = Vector2(14, 16)
	raiz.add_child(_nivel)
	# vida
	_vida = _barra(Color(0.9, 0.22, 0.3), Color(0.15, 0.05, 0.08, 0.85))
	_vida.position = Vector2(14, 48)
	_vida.size = Vector2(260, 22)
	raiz.add_child(_vida)
	_vida_txt = _texto(16)
	_vida_txt.position = Vector2(22, 49)
	raiz.add_child(_vida_txt)
	_reliq_box = HBoxContainer.new()
	_reliq_box.position = Vector2(14, 78)
	_reliq_box.add_theme_constant_override("separation", 2)
	raiz.add_child(_reliq_box)
	# tiempo arriba al centro
	_tiempo = _texto(34)
	_tiempo.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_tiempo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tiempo.offset_left = -100; _tiempo.offset_right = 100; _tiempo.offset_top = 14
	raiz.add_child(_tiempo)
	_datos = _texto(18)
	_datos.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_datos.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_datos.offset_left = -330; _datos.offset_right = -84; _datos.offset_top = 18
	raiz.add_child(_datos)
	# botón de pausa
	var bp := Button.new()
	bp.text = "II"
	bp.add_theme_font_size_override("font_size", 28)
	bp.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	bp.offset_left = -72; bp.offset_right = -14; bp.offset_top = 16; bp.offset_bottom = 70
	bp.pressed.connect(_abrir_pausa)
	raiz.add_child(bp)
	# varitas abajo a la derecha
	_varitas_box = VBoxContainer.new()
	_varitas_box.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_varitas_box.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_varitas_box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_varitas_box.offset_right = -14; _varitas_box.offset_bottom = -14
	_varitas_box.alignment = BoxContainer.ALIGNMENT_END
	_varitas_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(_varitas_box)
	# jefe
	_jefe_box = VBoxContainer.new()
	_jefe_box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_jefe_box.offset_left = -260; _jefe_box.offset_right = 260; _jefe_box.offset_top = 60
	_jefe_box.visible = false
	var jl := _texto(18); jl.text = "JEFE"; jl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_jefe_box.add_child(jl)
	_jefe_bar = _barra(Color(0.85, 0.3, 0.9), Color(0.1, 0.05, 0.12, 0.85))
	_jefe_bar.custom_minimum_size = Vector2(520, 16)
	_jefe_box.add_child(_jefe_bar)
	raiz.add_child(_jefe_box)
	_aviso = _texto(36)
	_aviso.set_anchors_preset(Control.PRESET_CENTER)
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso.offset_left = -400; _aviso.offset_right = 400; _aviso.offset_top = -160
	_aviso.modulate.a = 0
	raiz.add_child(_aviso)
	# joystick
	_joy_base = _circulo(RADIO_JOY * 2, Color(1, 1, 1, 0.12))
	_joy_punta = _circulo(64, Color(0.85, 0.7, 1.0, 0.55))
	_joy_base.visible = false
	_joy_punta.visible = false
	raiz.add_child(_joy_base)
	raiz.add_child(_joy_punta)

func _barra(fg: Color, bg: Color) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	var f := StyleBoxFlat.new(); f.bg_color = fg; f.set_corner_radius_all(6)
	var g := StyleBoxFlat.new(); g.bg_color = bg; g.set_corner_radius_all(6)
	g.border_color = Color(0, 0, 0, 0.8); g.set_border_width_all(2)
	b.add_theme_stylebox_override("fill", f)
	b.add_theme_stylebox_override("background", g)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b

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
	if partida == null or partida.en_pausa:
		return
	var ancho := get_viewport().get_visible_rect().size.x
	if ev is InputEventScreenTouch:
		if ev.pressed and _joy_dedo == -1 and ev.position.x < ancho * 0.6:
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
	_vida_txt.text = "%d / %d" % [ceili(j.vida), int(j.vida_max)]
	_exp.max_value = partida.exp_siguiente
	_exp.value = partida.exp
	_nivel.text = "Nv. %d" % partida.nivel
	var t := int(partida.tiempo)
	_tiempo.text = "%02d:%02d" % [t / 60, t % 60]
	_datos.text = "☠ %d    ● %d" % [partida.bajas, partida.oro]
	_refrescar_varitas()
	if _jefe and is_instance_valid(_jefe) and _jefe.vivo:
		_jefe_bar.max_value = _jefe.vida_max
		_jefe_bar.value = _jefe.vida
	if _sacudida > 0:
		_sacudida = maxf(0.0, _sacudida - delta * 30.0)
		partida.camara.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _sacudida
	else:
		partida.camara.offset = Vector2.ZERO

var _firma_varitas := ""
func _refrescar_varitas() -> void:
	var firma := ""
	for v: Varita in partida.varitas:
		firma += str(v.id) + str(v.ranuras)
	for r in partida.reliquias:
		firma += "r%d:%d" % [r, partida.reliquias[r]]
	if firma != _firma_varitas:
		_firma_varitas = firma
		_rehacer_varitas()
	for i in partida.varitas.size():
		var v: Varita = partida.varitas[i]
		var fila := _varitas_box.get_child(i)
		var mp: ProgressBar = fila.get_node("mp")
		mp.max_value = v.mp_max
		mp.value = v.mp
		var slots: HBoxContainer = fila.get_node("ranuras")
		for k in slots.get_child_count():
			var c: Control = slots.get_child(k)
			c.modulate = Color(1, 1, 1, 1) if (k == v.indice and not v.recargando) else Color(0.75, 0.75, 0.8, 0.85)
		var rec: ProgressBar = fila.get_node("recarga")
		rec.value = v.progreso_recarga if v.recargando else 1.0

func _rehacer_varitas() -> void:
	for c in _varitas_box.get_children():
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
	var tam := 44.0 if get_viewport().get_visible_rect().size.x > get_viewport().get_visible_rect().size.y else 38.0
	for v: Varita in partida.varitas:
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
			var st := StyleBoxFlat.new()
			var h: Dictionary = Datos.hechizos.get(s, {})
			var tipo := str(h.get("tipo", ""))
			st.bg_color = {"proyectil": Color(0.2, 0.12, 0.3, 0.9), "modificador": Color(0.1, 0.22, 0.3, 0.9), "pasivo": Color(0.25, 0.22, 0.1, 0.9)}.get(tipo, Color(0.08, 0.08, 0.1, 0.75))
			st.border_color = Color(0.6, 0.5, 0.8, 0.8) if s != 0 else Color(0.3, 0.3, 0.35, 0.7)
			st.set_border_width_all(2); st.set_corner_radius_all(6)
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
		_varitas_box.add_child(fila)

# ---------------------------------------------------------------- avisos
func aviso(t: String) -> void:
	_aviso.text = t
	var tw := create_tween()
	_aviso.modulate.a = 1.0
	tw.tween_property(_aviso, "modulate:a", 0.0, 1.2).set_delay(1.5)

func jefe(e: Enemigo) -> void:
	_jefe = e
	_jefe_box.visible = e != null

func sacudir(f: float = 5.0) -> void:
	_sacudida = maxf(_sacudida, f)

# ---------------------------------------------------------------- pausa y final
func _panel_centrado(ancho: float, alto: float) -> PanelContainer:
	var fondo := ColorRect.new()
	fondo.color = Color(0.03, 0.02, 0.06, 0.7)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	var p := PanelContainer.new()
	var st := StyleBoxFlat.new(); st.bg_color = Color(0.12, 0.08, 0.18, 0.97)
	st.border_color = Color(0.6, 0.45, 0.85); st.set_border_width_all(3); st.set_corner_radius_all(14)
	st.content_margin_left = 24; st.content_margin_right = 24; st.content_margin_top = 18; st.content_margin_bottom = 18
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

func _abrir_pausa() -> void:
	if partida.en_pausa or partida.terminada:
		return
	partida.en_pausa = true
	_soltar_joy()
	Sonido.efecto("SE_UIOpen")
	var p := _panel_centrado(440, 420)
	_pausa = p.get_parent()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	p.add_child(v)
	var t := _texto(34); t.text = "Pausa"; t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	v.add_child(_boton("Continuar", func():
		_pausa.queue_free()
		partida.en_pausa = false))
	var cn := CheckButton.new(); cn.text = "Números de daño"; cn.button_pressed = numeros_activos
	cn.add_theme_font_size_override("font_size", 22)
	cn.toggled.connect(func(x): numeros_activos = x)
	v.add_child(cn)
	var ce := CheckButton.new(); ce.text = "Estelas de hechizos"; ce.button_pressed = partida.calidad_estelas
	ce.add_theme_font_size_override("font_size", 22)
	ce.toggled.connect(func(x): partida.calidad_estelas = x)
	v.add_child(ce)
	v.add_child(_boton("Abandonar partida", func(): get_tree().change_scene_to_file("res://escenas/menu.tscn")))

func final(victoria: bool) -> void:
	_soltar_joy()
	var p := _panel_centrado(520, 470)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	var t := _texto(40)
	t.text = "¡Piso superado!" if victoria else "Has caído"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", Color(1, 0.85, 0.4) if victoria else Color(1, 0.5, 0.55))
	v.add_child(t)
	var s := _texto(22)
	var tt := int(partida.tiempo)
	s.text = "Tiempo: %02d:%02d\nNivel: %d\nEnemigos derrotados: %d\nDaño total: %d\nMonedas: %d" % [tt / 60, tt % 60, partida.nivel, partida.bajas, int(partida.dano_total), partida.oro]
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(s)
	v.add_child(_boton("Jugar otra vez", func(): get_tree().change_scene_to_file("res://escenas/partida.tscn")))
	v.add_child(_boton("Menú", func(): get_tree().change_scene_to_file("res://escenas/menu.tscn")))
