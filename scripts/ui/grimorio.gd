extends Control
## Grimorio (0.11): enciclopedia de hechizos, varitas, reliquias, pociones y enemigos vistos, y la lista de logros.
## Sin class_name (se carga con preload).

signal cerrado

var _cat := "hechizos"
var _lista: GridContainer
var _detalle: Label
var _titulo: Label
var _botones: Dictionary = {}
const CATS := [["hechizos", "Hechizos"], ["varitas", "Varitas"], ["reliquias", "Reliquias"], ["pociones", "Pociones"], ["enemigos", "Enemigos"], ["logros", "Logros"]]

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
		m.add_theme_constant_override("margin_" + k, 16)
	add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	m.add_child(v)
	_titulo = _lbl("", 30, Color(0.95, 0.8, 1.0))
	v.add_child(_titulo)
	var pest := HFlowContainer.new()
	pest.add_theme_constant_override("h_separation", 6)
	pest.add_theme_constant_override("v_separation", 6)
	v.add_child(pest)
	for c in CATS:
		var b := Button.new()
		b.text = c[1]
		b.toggle_mode = true
		b.custom_minimum_size = Vector2(130, 48)
		b.add_theme_font_size_override("font_size", 18)
		var clave: String = c[0]
		b.pressed.connect(func():
			Sonido.efecto("SE_UIClick")
			_cat = clave
			_refrescar())
		pest.add_child(b)
		_botones[clave] = b
	var sc := ScrollContainer.new()
	preload("res://scripts/ui/arrastre.gd").activar(sc)
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	_lista = GridContainer.new()
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.add_theme_constant_override("h_separation", 6)
	_lista.add_theme_constant_override("v_separation", 6)
	sc.add_child(_lista)
	var pd := PanelContainer.new()
	pd.custom_minimum_size = Vector2(0, 130)
	v.add_child(pd)
	_detalle = _lbl("Toca un elemento para ver su descripción.", 16, Color(0.9, 0.88, 0.95))
	_detalle.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	pd.add_child(_detalle)
	var volver := Button.new()
	volver.text = "Volver"
	volver.custom_minimum_size = Vector2(0, 64)
	volver.add_theme_font_size_override("font_size", 26)
	volver.pressed.connect(func():
		Sonido.efecto("SE_UIClick")
		cerrado.emit()
		queue_free())
	v.add_child(volver)
	_refrescar()

func _lbl(t: String, tam: int, c: Color = Color.WHITE) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", c)
	l.add_theme_constant_override("outline_size", 6)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

func _refrescar() -> void:
	for k in _botones:
		_botones[k].button_pressed = k == _cat
	for c in _lista.get_children():
		c.queue_free()
	var vp := get_viewport().get_visible_rect().size
	_titulo.text = "Grimorio · %d %% descubierto" % int(Datos.grimorio_pct())
	if _cat == "logros":
		_lista.columns = 1
		var hechos: Array = Datos.progreso.logros
		_titulo.text = "Logros · %d / %d" % [hechos.size(), Datos.logros.size()]
		for l in Datos.logros:
			var ok := hechos.has(str(l.id))
			var t := _lbl("%s %s — %s  (+%d ◆)" % ["✓" if ok else "·", str(l.nombre), str(l.desc), int(l.premio)], 17, Color(1.0, 0.88, 0.5) if ok else Color(0.65, 0.65, 0.72))
			t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			_lista.add_child(t)
		return
	_lista.columns = 6 if vp.y > vp.x else 12
	for e in _elementos():
		var b := Button.new()
		b.custom_minimum_size = Vector2(76, 76)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var visto: bool = e.visto
		b.icon = e.icono
		if not visto:
			b.modulate = Color(0.08, 0.08, 0.12, 0.85)
		var nombre: String = e.nombre
		var desc: String = e.desc
		b.pressed.connect(func():
			_detalle.text = (nombre + "\n" + desc) if visto else "???\nTodavía no lo has descubierto.")
		_lista.add_child(b)

func _elementos() -> Array:
	var r: Array = []
	match _cat:
		"hechizos":
			for f in Datos.familias:
				var id: int = Datos.familias[f][0]
				var h: Dictionary = Datos.hechizos[id]
				r.append({"icono": Datos.icono_hechizo(id), "nombre": str(h.nombre), "desc": Datos.texto_con_valores(str(h.desc), h), "visto": Datos.visto("hechizos", f)})
		"varitas":
			for id in Datos.varitas:
				var w: Dictionary = Datos.varitas[id]
				r.append({"icono": Datos.icono_varita(id), "nombre": str(w.nombre), "desc": "%s\nPM %d · intervalo %.2f s · recarga %.2f s · %d ranuras" % [str(w.get("desc", "")), int(w.maxMP), float(w.shootInterval), float(w.coolDown), (w.ranuras as Array).size()], "visto": Datos.visto("varitas", id)})
		"reliquias":
			for id in Datos.reliquias:
				var d: Dictionary = Datos.reliquias[id]
				if bool(d.get("personaje", false)):
					continue
				r.append({"icono": Datos.icono_reliquia(id), "nombre": str(d.nombre), "desc": (preload("res://scripts/ui/detalle.gd").texto_cambio(str(d.desc), d, 1, int(d.max)) + "  (Nv.1 → Nv.%d)" % int(d.max)) if int(d.get("max", 1)) > 1 and preload("res://scripts/ui/detalle.gd").reliquia_cambia(d, 1, int(d.max)) else Datos.texto_con_valores(str(d.desc), d, 1), "visto": Datos.visto("reliquias", id)})
		"pociones":
			for id in Datos.pociones:
				var p: Dictionary = Datos.pociones[id]
				r.append({"icono": Datos.icono_pocion(id), "nombre": str(p.nombre), "desc": Datos.texto_con_valores(str(p.desc), p), "visto": Datos.visto("pociones", id)})
		"enemigos":
			for k in Datos.enemigos:
				var e: Dictionary = Datos.enemigos[k]
				var ruta := "res://assets/enemigos/%s/0.png" % k
				if not ResourceLoader.exists(ruta):
					continue
				r.append({"icono": Datos.tex(ruta), "nombre": str(e.get("nombre", k)), "desc": str(e.get("desc", "")) + "\nVida %d · velocidad %.1f%s" % [int(e.vida), float(e.velocidad), " · jefe" if int(e.get("tipo", 3)) == 5 else (" · élite" if int(e.get("tipo", 3)) == 4 else "")], "visto": Datos.visto("enemigos", k)})
	return r
