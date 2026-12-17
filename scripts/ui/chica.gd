extends Control
## Nimiao, la chica monstruo (0.16): con núcleos del caos activa paquetes de hechizos (sin activar no salen),
## el paquete de reliquias, más opciones al elegir, fijar cartas y vetar hechizos. Sin class_name.

signal cerrado

var _lista: VBoxContainer
var _nuc: Label
var _vetos: GridContainer
var _vista := "arbol"

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var fondo := ColorRect.new()
	fondo.color = Color(0.05, 0.02, 0.07, 0.97)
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
	cab.add_theme_constant_override("separation", 10)
	v.add_child(cab)
	var ret := TextureRect.new()
	ret.texture = Datos.tex("res://assets/npc/nimiao.png")
	ret.custom_minimum_size = Vector2(110, 110)
	ret.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ret.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cab.add_child(ret)
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(tv)
	tv.add_child(_lbl("Nimiao", 32, Color(1.0, 0.75, 0.9)))
	tv.add_child(_lbl("«Dame núcleos del caos y despertaré más magia para ti.» Los hechizos de un paquete no aparecen hasta activarlo. Ganas núcleos derrotando jefes.", 15, Color(0.85, 0.8, 0.92)))
	_nuc = _lbl("", 24, Color(1.0, 0.5, 0.7))
	_nuc.autowrap_mode = TextServer.AUTOWRAP_OFF
	cab.add_child(_nuc)
	var pest := HBoxContainer.new()
	v.add_child(pest)
	for par in [["arbol", "Activaciones"], ["vetar", "Vetar hechizos"]]:
		var b := Button.new()
		b.text = par[1]
		b.custom_minimum_size = Vector2(220, 50)
		var cl: String = par[0]
		b.pressed.connect(func():
			Sonido.efecto("SE_UIClick")
			_vista = cl
			_refrescar())
		pest.add_child(b)
	var sc := ScrollContainer.new()
	preload("res://scripts/ui/arrastre.gd").activar(sc)
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var cont := VBoxContainer.new()
	cont.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(cont)
	_lista = VBoxContainer.new()
	_lista.add_theme_constant_override("separation", 6)
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cont.add_child(_lista)
	_vetos = GridContainer.new()
	var vp := get_viewport().get_visible_rect().size
	_vetos.columns = 6 if vp.y > vp.x else 12
	cont.add_child(_vetos)
	var volver := Button.new()
	volver.text = "Volver"
	volver.custom_minimum_size = Vector2(0, 64)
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
	return l

func _refrescar() -> void:
	_nuc.text = "%d núcleos" % int(Datos.progreso.get("nucleos", 0))
	for c in _lista.get_children() + _vetos.get_children():
		c.queue_free()
	if _vista == "vetar":
		var lim := Datos.limite_veto()
		_lista.add_child(_lbl("Vetados: %d / %d. Un hechizo vetado no aparece en las mejoras. Sube el límite con «Sentido de chica monstruo»." % [(Datos.progreso.vetados as Array).size(), lim], 17))
		for f in Datos.familias:
			if Datos.familia_bloqueada(f):
				continue
			var id: int = Datos.familias[f][0]
			var b := Button.new()
			b.custom_minimum_size = Vector2(72, 72)
			b.expand_icon = true
			b.icon = Datos.icono_hechizo(id)
			b.tooltip_text = str(Datos.hechizos[id].nombre)
			var vet := Datos.vetada(f)
			b.modulate = Color(1.0, 0.35, 0.35, 0.8) if vet else Color.WHITE
			var fam := int(f)
			b.pressed.connect(func():
				var l: Array = Datos.progreso.vetados
				if Datos.vetada(fam):
					l.erase(fam)
					l.erase(float(fam))
				elif l.size() < lim:
					l.append(fam)
				Sonido.efecto("SE_UIClick")
				_refrescar())
			_vetos.add_child(b)
		return
	for capa in 4:
		var abierta := Datos.capa_abierta(capa)
		_lista.add_child(_lbl("Capa %d%s" % [capa + 1, "" if abierta else " · bloqueada (activa %d)" % (3 * capa)], 22, Color(1.0, 0.85, 0.5) if abierta else Color(0.6, 0.6, 0.65)))
		for n in Datos.chica:
			if int(n.capa) == capa:
				_lista.add_child(_nodo(n))

func _nodo(n: Dictionary) -> Control:
	var id := int(n.id)
	var p := PanelContainer.new()
	var act := Datos.chica_activo(id)
	p.add_theme_stylebox_override("panel", Datos.caja("UISpellRewardBG_Epic" if act else "UISpellRewardBG_Common", 30, 12))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	p.add_child(h)
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(tv)
	tv.add_child(_lbl(str(n.nombre), 19, Color(1.0, 0.8, 0.95)))
	var desc := str(n.desc)
	match str(n.tipo):
		"hechizos":
			var nombres: Array = []
			for f in n.familias:
				if Datos.familias.has(int(f)):
					nombres.append(str(Datos.hechizos[Datos.familias[int(f)][0]].nombre))
				elif Datos.familias.has(float(f)):
					nombres.append(str(Datos.hechizos[Datos.familias[float(f)][0]].nombre))
			desc = "Hechizos: " + ", ".join(nombres)
		"reliquias": desc = "Reliquias: Oreja de conejo y Dado de ocho caras."
		"opcion": desc = "+1 opción al elegir mejoras."
		"bloquear": desc = "Botón «Fijar» en las cartas: la carta fijada vuelve a salir en la siguiente elección."
		"vetar": desc = "Puedes vetar 2 hechizos más (pestaña Vetar hechizos)."
	var dl := _lbl(desc, 14, Color(0.85, 0.82, 0.9))
	tv.add_child(dl)
	var b := Button.new()
	b.custom_minimum_size = Vector2(170, 56)
	if act:
		b.text = "Activado"
		b.disabled = true
	else:
		b.text = "Activar · %d" % int(n.coste) if int(n.coste) > 0 else "Activar"
		b.disabled = not Datos.puede_activar(id)
		b.pressed.connect(func():
			if Datos.activar_chica(id):
				Sonido.efecto("SE_UIActivateGirl_Activate")
				_refrescar())
	h.add_child(b)
	return p
