extends Control
## Aspectos y punteros (1.2): el mago con las piezas de las colaboraciones del original (Dave the Diver, Lost Castle 2, TV Man,
## Tomate, Rana, Calabaza, Gata, Caballo) y el puntero de objetivo. Los de temporada son gratis mientras dura su temporada.
## Sin class_name.

signal cerrado

var _rejilla: GridContainer
var _dia: Label
var _pestana := "aspectos"

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var fondo := ColorRect.new()
	fondo.color = Color(0.04, 0.02, 0.08, 0.96)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for k in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + k, 18)
	add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	m.add_child(v)
	var cab := HBoxContainer.new()
	v.add_child(cab)
	var t := _lbl("Aspectos y punteros", 34, Color(0.95, 0.8, 1.0))
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(t)
	_dia = _lbl("", 24, Color(0.55, 0.9, 1.0))
	_dia.autowrap_mode = TextServer.AUTOWRAP_OFF
	cab.add_child(_dia)
	var temp := Datos.temporada()
	var hay := Datos.aspectos.any(func(a): return str(a.get("temporada", "")) == temp)
	var tl := _lbl("Temporada: %s" % Datos.NOMBRE_TEMPORADA.get(temp, "Normal") + ("  ·  su aspecto es gratis mientras dure" if hay else "") + "  ·  los punteros son gratis", 18, Color(1.0, 0.85, 0.5))
	v.add_child(tl)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 10)
	v.add_child(tabs)
	for par in [["aspectos", "Aspectos del mago"], ["punteros", "Punteros de objetivo"]]:
		var b := Button.new()
		b.text = par[1]
		b.custom_minimum_size = Vector2(0, 56)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 22)
		var clave: String = par[0]
		b.pressed.connect(func():
			Sonido.efecto("SE_UIClick")
			_pestana = clave
			_refrescar())
		tabs.add_child(b)
	var sc := ScrollContainer.new()
	preload("res://scripts/ui/arrastre.gd").activar(sc)
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	_rejilla = GridContainer.new()
	var vp := get_viewport().get_visible_rect().size
	_rejilla.columns = 2 if vp.y > vp.x else 5
	_rejilla.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rejilla.add_theme_constant_override("h_separation", 10)
	_rejilla.add_theme_constant_override("v_separation", 10)
	sc.add_child(_rejilla)
	var nota := _lbl("El aspecto cambia cómo se ve tu personaje en todos los modos (no cambia sus estadísticas).", 16, Color(0.8, 0.8, 0.9))
	v.add_child(nota)
	var volver := Button.new()
	volver.text = "Listo"
	volver.custom_minimum_size = Vector2(0, 66)
	volver.add_theme_font_size_override("font_size", 26)
	volver.pressed.connect(func():
		Sonido.efecto("SE_UIClick")
		Datos.guardar_progreso()
		cerrado.emit()
		queue_free())
	v.add_child(volver)
	volver.call_deferred("grab_focus")
	_refrescar()

func _lbl(t: String, tam: int, c: Color = Color.WHITE) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", c)
	l.add_theme_constant_override("outline_size", 6)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _refrescar() -> void:
	_dia.text = "%d ◆" % int(Datos.progreso.get("diamantes", 0))
	for c in _rejilla.get_children():
		c.queue_free()
	if _pestana == "aspectos":
		for a in Datos.aspectos:
			_rejilla.add_child(_tarjeta_aspecto(a))
	else:
		for p in Datos.punteros:
			_rejilla.add_child(_tarjeta_puntero(p))

func _cuadro_idle(carpeta: String) -> Texture2D:
	var meta: Variant = Datos._leer(carpeta + "/meta.json")
	if not (meta is Dictionary) or not (meta as Dictionary).has("anims"):
		return null
	var an: Dictionary = meta.anims.get("GroundIdleDown", {})
	var at := AtlasTexture.new()
	at.atlas = Datos.tex(carpeta + "/GroundIdleDown.png")
	at.region = Rect2(0, 0, float(an.get("w", 100)), float(an.get("h", 100)))
	return at

func _tarjeta_aspecto(a: Dictionary) -> Control:
	var id := str(a.id)
	var b := Button.new()
	b.custom_minimum_size = Vector2(200, 260)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(vb)
	var img := TextureRect.new()
	img.texture = _cuadro_idle("res://assets/mago" if id == "" else "res://assets/aspectos/" + id)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	img.size_flags_vertical = Control.SIZE_EXPAND_FILL
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(img)
	vb.add_child(_lbl(str(a.nombre), 20))
	if str(a.get("colab", "")) != "":
		vb.add_child(_lbl(str(a.colab), 14, Color(0.75, 0.8, 1.0)))
	var estado := ""
	var abierto := Datos.aspecto_abierto(id)
	if Datos.aspecto_actual() == id:
		estado = "Equipado"
		b.modulate = Color(1.0, 0.95, 0.7)
	elif abierto:
		estado = "Gratis por temporada" if str(a.get("temporada", "")) == Datos.temporada() and not (Datos.progreso.get("aspectos", []) as Array).has(id) and int(a.coste) > 0 else "Elegir"
	else:
		estado = "Desbloquear: %d ◆" % int(a.coste)
	vb.add_child(_lbl(estado, 16, Color(1.0, 0.85, 0.45) if not abierto else Color(0.6, 1.0, 0.7)))
	b.pressed.connect(func():
		Sonido.efecto("SE_UIClick")
		if not Datos.aspecto_abierto(id):
			if int(Datos.progreso.diamantes) < int(a.coste):
				return
			Datos.progreso.diamantes = int(Datos.progreso.diamantes) - int(a.coste)
			Datos.progreso.aspectos.append(id)
			Sonido.efecto("SE_RewardShow")
		Datos.progreso["aspecto"] = id
		if str(a.get("puntero", "")) != "" and str(Datos.progreso.get("puntero", "")) == "":
			Datos.progreso["puntero"] = str(a.puntero)
		Datos.guardar_progreso()
		_refrescar())
	return b

func _tarjeta_puntero(p: Dictionary) -> Control:
	var id := str(p.id)
	var b := Button.new()
	b.custom_minimum_size = Vector2(150, 170)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(vb)
	var img := TextureRect.new()
	img.texture = Datos.tex("res://assets/colab/punteros/Pointer_%s.png" % id)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	img.size_flags_vertical = Control.SIZE_EXPAND_FILL
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(img)
	vb.add_child(_lbl(str(p.nombre), 17))
	var usado := Datos.puntero_actual() == id
	vb.add_child(_lbl("En uso" if usado else "Elegir", 15, Color(1.0, 0.85, 0.45) if usado else Color(0.6, 1.0, 0.7)))
	if usado:
		b.modulate = Color(1.0, 0.95, 0.7)
	b.pressed.connect(func():
		Sonido.efecto("SE_UIClick")
		Datos.progreso["puntero"] = id
		Datos.guardar_progreso()
		Opciones.poner_cursor()
		_refrescar())
	return b
