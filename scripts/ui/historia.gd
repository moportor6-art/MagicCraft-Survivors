extends Control
## Historia (0.16): las escenas originales con retrato y nombre, en 10 capítulos (uno por piso jugado). Sin class_name.

signal cerrado

var _lista: VBoxContainer
var _escenas: Array = []
var _i_esc := 0
var _i_lin := 0
var _visor: Control
var _ret: TextureRect
var _nom: Label
var _txt: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var fondo := ColorRect.new()
	fondo.color = Color(0.03, 0.02, 0.06, 0.97)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for k in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + k, 18)
	add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	m.add_child(v)
	var t := Label.new()
	t.text = "Historia"
	t.add_theme_font_size_override("font_size", 34)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var sc := ScrollContainer.new()
	preload("res://scripts/ui/arrastre.gd").activar(sc)
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	_lista = VBoxContainer.new()
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.add_theme_constant_override("separation", 8)
	sc.add_child(_lista)
	var volver := Button.new()
	volver.text = "Volver"
	volver.custom_minimum_size = Vector2(0, 64)
	volver.add_theme_font_size_override("font_size", 26)
	volver.pressed.connect(func():
		Sonido.efecto("SE_UIClick")
		cerrado.emit()
		queue_free())
	v.add_child(volver)
	# 1.1: las cinemáticas que ya viste se pueden volver a ver
	var tc := Label.new()
	tc.text = "Cinemáticas"
	tc.add_theme_font_size_override("font_size", 26)
	tc.add_theme_color_override("font_color", Color(0.95, 0.8, 1.0))
	_lista.add_child(tc)
	for cd in Datos.cinematicas:
		var vista := Datos.cine_visto(str(cd.id)) or Datos.opciones_libre()
		var bc := Button.new()
		bc.custom_minimum_size = Vector2(0, 58)
		bc.add_theme_font_size_override("font_size", 20)
		bc.text = ("» " + str(cd.titulo)) if vista else "??? (aún no la has visto)"
		bc.disabled = not vista
		var datos_c: Dictionary = cd
		bc.pressed.connect(func():
			Sonido.efecto("SE_UIClick")
			var cv: Control = load("res://scripts/ui/cinematica.gd").new()
			cv.datos = datos_c
			add_child(cv))
		_lista.add_child(bc)
	var td := Label.new()
	td.text = "Diálogos por capítulo"
	td.add_theme_font_size_override("font_size", 26)
	td.add_theme_color_override("font_color", Color(0.95, 0.8, 1.0))
	_lista.add_child(td)
	for c in Datos.historia:
		var piso := int(c.piso)
		var abierto := Datos.opciones_libre() or (Datos.progreso.jugados as Array).has(piso) or (Datos.progreso.jugados as Array).has(float(piso)) or piso == 1
		var vistas := 0
		for e in c.escenas:
			if (Datos.progreso.escenas_vistas as Array).has(int(e.id)) or (Datos.progreso.escenas_vistas as Array).has(float(e.id)):
				vistas += 1
		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 64)
		b.add_theme_font_size_override("font_size", 20)
		b.text = ("Capítulo %d · %s  (%d/%d escenas)" % [piso, str(Datos.pisos[piso - 1].nombre) if piso <= Datos.pisos.size() else "", vistas, (c.escenas as Array).size()]) if abierto else "Capítulo %d · juega el piso %d para desbloquearlo" % [piso, piso]
		b.disabled = not abierto
		var lista: Array = c.escenas
		b.pressed.connect(func():
			Sonido.efecto("SE_UIClick")
			_abrir(lista))
		_lista.add_child(b)
	if _lista.get_child_count() > 0:
		_lista.get_child(0).call_deferred("grab_focus")

func _abrir(esc: Array) -> void:
	_escenas = esc
	_i_esc = 0
	_i_lin = 0
	_visor = Control.new()
	_visor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_visor.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_visor)
	var f := ColorRect.new()
	f.color = Color(0.02, 0.01, 0.04, 0.96)
	f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_visor.add_child(f)
	_ret = TextureRect.new()
	_ret.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_ret.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_ret.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ret.offset_bottom = -260
	_ret.offset_top = 40
	_ret.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_visor.add_child(_ret)
	var caja := PanelContainer.new()
	caja.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	caja.offset_top = -250
	caja.offset_left = 20; caja.offset_right = -20; caja.offset_bottom = -20
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_visor.add_child(caja)
	var vb := VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caja.add_child(vb)
	_nom = Label.new()
	_nom.add_theme_font_size_override("font_size", 24)
	_nom.add_theme_color_override("font_color", Color(1.0, 0.85, 0.5))
	vb.add_child(_nom)
	_txt = Label.new()
	_txt.add_theme_font_size_override("font_size", 21)
	_txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(_txt)
	var pista := Label.new()
	pista.text = "Toca para seguir"
	pista.add_theme_font_size_override("font_size", 14)
	pista.modulate = Color(1, 1, 1, 0.6)
	pista.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	vb.add_child(pista)
	_mostrar()

func _gui_input(ev: InputEvent) -> void:
	pass

func _input(ev: InputEvent) -> void:
	if _visor == null:
		return
	var toque: bool = (ev is InputEventScreenTouch and ev.pressed) or (ev is InputEventMouseButton and ev.pressed) or ev.is_action_pressed("ui_accept")
	if ev.is_action_pressed("ui_cancel"):
		_cerrar_visor()
		get_viewport().set_input_as_handled()
		return
	if toque:
		get_viewport().set_input_as_handled()
		_i_lin += 1
		_mostrar()

func _mostrar() -> void:
	while _i_esc < _escenas.size() and _i_lin >= (_escenas[_i_esc].lineas as Array).size():
		if not (Datos.progreso.escenas_vistas as Array).has(int(_escenas[_i_esc].id)):
			Datos.progreso.escenas_vistas.append(int(_escenas[_i_esc].id))
		_i_esc += 1
		_i_lin = 0
	if _i_esc >= _escenas.size():
		_cerrar_visor()
		return
	var l: Dictionary = _escenas[_i_esc].lineas[_i_lin]
	_ret.texture = Datos.tex("res://assets/npc/retratos/%d.png" % int(l.r))
	_nom.text = str(l.n)
	_txt.text = str(l.t)
	Sonido.efecto("SE_UIClick", -14)

func _cerrar_visor() -> void:
	Datos.guardar_progreso()
	if _visor:
		_visor.queue_free()
		_visor = null
	# refresca la lista de capítulos
	var padre := get_parent()
	var nuevo: Control = load("res://scripts/ui/historia.gd").new()
	padre.add_child(nuevo)
	nuevo.cerrado.connect(func(): cerrado.emit())
	queue_free()
