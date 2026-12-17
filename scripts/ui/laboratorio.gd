extends Control
## Laboratorio (0.17): investigaciones del original (ResearchConfig) pagadas con diamantes. Sin class_name.

signal cerrado

var _lista: VBoxContainer
var _dia: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var fondo := ColorRect.new()
	fondo.color = Color(0.03, 0.04, 0.07, 0.97)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for k in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + k, 16)
	add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	m.add_child(v)
	var cab := HBoxContainer.new()
	v.add_child(cab)
	var t := Label.new()
	t.text = "Laboratorio"
	t.add_theme_font_size_override("font_size", 34)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(t)
	_dia = Label.new()
	_dia.add_theme_font_size_override("font_size", 22)
	_dia.add_theme_color_override("font_color", Color(0.55, 0.9, 1.0))
	cab.add_child(_dia)
	var sc := ScrollContainer.new()
	preload("res://scripts/ui/arrastre.gd").activar(sc)
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	_lista = VBoxContainer.new()
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.add_theme_constant_override("separation", 6)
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
	volver.call_deferred("grab_focus")
	_refrescar()

func _lbl(s: String, tam: int, c: Color = Color.WHITE) -> Label:
	var l := Label.new()
	l.text = s
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", c)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

func _refrescar() -> void:
	_dia.text = "◆ %d · %d núcleos" % [int(Datos.progreso.diamantes), int(Datos.progreso.get("nucleos", 0))]
	for c in _lista.get_children():
		c.queue_free()
	if Datos.lab("intercambio") > 0:
		var bi := Button.new()
		bi.text = "Intercambiador: 60 ◆ → 1 núcleo del caos"
		bi.custom_minimum_size = Vector2(0, 56)
		bi.disabled = int(Datos.progreso.diamantes) < 60
		bi.pressed.connect(func():
			if int(Datos.progreso.diamantes) >= 60:
				Datos.progreso.diamantes = int(Datos.progreso.diamantes) - 60
				Datos.progreso.nucleos = int(Datos.progreso.get("nucleos", 0)) + 1
				Datos.guardar_progreso()
				_refrescar())
		_lista.add_child(bi)
	for x in Datos.laboratorio:
		var id := int(x.id)
		var p := PanelContainer.new()
		var hecho := Datos.investigado(id)
		p.add_theme_stylebox_override("panel", Datos.caja("UISpellRewardBG_Rare" if hecho else "UISpellRewardBG_Common", 30, 12))
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		p.add_child(h)
		var tv := VBoxContainer.new()
		tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(tv)
		tv.add_child(_lbl(str(x.nombre), 19, Color(0.7, 0.95, 1.0)))
		tv.add_child(_lbl(Datos.texto_con_valores(str(x.desc), {"int1": x.int1}), 14, Color(0.85, 0.85, 0.92)))
		if int(x.previo) > 0 and not Datos.investigado(int(x.previo)):
			tv.add_child(_lbl("Requiere: " + str(Datos.investigacion(int(x.previo)).get("nombre", "")), 13, Color(1.0, 0.6, 0.6)))
		var b := Button.new()
		b.custom_minimum_size = Vector2(170, 56)
		b.text = "Investigado" if hecho else "%d ◆" % int(x.coste)
		b.disabled = hecho or not Datos.puede_investigar(id)
		b.pressed.connect(func():
			if Datos.investigar(id):
				Sonido.efecto("SE_UIUnlockSystem")
				_refrescar())
		h.add_child(b)
		_lista.add_child(p)
