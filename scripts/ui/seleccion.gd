extends Control
## Elegir mapa (uno por bioma del original) y dificultad ★1..★5 (0.9). Sin class_name.

const DESC_DIF := [
	"★ Paseo: enemigos con menos vida y daño",
	"★★ Normal: la experiencia de referencia",
	"★★★ Difícil: más vida, más daño, más oleadas",
	"★★★★ Pesadilla: élites frecuentes, mejores premios",
	"★★★★★ Infierno: solo para varitas rotas",
]

var _tarjetas: Array[Button] = []
var _dif: Array[Button] = []
var _info: Label
var _desc: Label
var _fondo: TextureRect
var _pj: Label
var _misiones: Label
var _modos: Array[Button] = []

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fondo = TextureRect.new()
	_fondo.stretch_mode = TextureRect.STRETCH_TILE
	_fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fondo.modulate = Color(0.45, 0.42, 0.55)
	add_child(_fondo)
	var sc := ScrollContainer.new()
	preload("res://scripts/ui/arrastre.gd").activar(sc)
	sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(sc)
	var m := MarginContainer.new()
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for k in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + k, 24)
	sc.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m.add_child(v)
	var t := _lbl("Elige el mapa", 40)
	t.add_theme_color_override("font_color", Color(0.95, 0.8, 1.0))
	v.add_child(t)
	var g := GridContainer.new()
	g.columns = 2 if get_viewport_rect().size.x < get_viewport_rect().size.y else 5
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(g)
	for p in Datos.pisos:
		var b := Button.new()
		b.custom_minimum_size = Vector2(200, 130)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.toggle_mode = true
		b.clip_contents = true
		var tr := TextureRect.new()
		tr.texture = _suelo(str(p.tema))
		tr.stretch_mode = TextureRect.STRETCH_TILE
		# 2.1.6: sin esto el suelo de fondo (1024 px) obligaba a la tarjeta a medir 1024 y la pantalla se salía de lado
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tr.offset_left = 4; tr.offset_top = 4; tr.offset_right = -4; tr.offset_bottom = -4
		tr.modulate = Color(0.75, 0.75, 0.8)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(tr)
		var ros: Array = p.get("roster", [])
		if not ros.is_empty():
			var ic := TextureRect.new()
			ic.texture = Datos.tex("res://assets/enemigos/%s/0.png" % str(p.get("icono", ros[ros.size() - 1])))
			ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ic.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
			ic.offset_left = -90; ic.offset_right = -10; ic.offset_top = -30; ic.offset_bottom = 50
			ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(ic)
		var l := _lbl("%d. %s" % [int(p.id), str(p.nombre)], 24 if g.columns <= 3 else 17)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		l.position = Vector2(12, 10)
		b.add_child(l)
		var pis: Array = p.get("pisos_originales", [])
		var best := Datos.mejor_estrella(int(p.id))
		var origen := ("Pisos %s del original" % ", ".join(pis.map(func(x): return str(int(x))))) if not pis.is_empty() else ("Colaboración con %s" % str(p.colaboracion) if p.has("colaboracion") else "Piso extra")
		var l2 := _lbl("%s\n%s" % [origen, ("Ganado " + "★".repeat(best)) if best > 0 else "Sin ganar"], 16)
		l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		l2.position = Vector2(12, 46)
		l2.add_theme_color_override("font_color", Color(1, 0.88, 0.5) if best > 0 else Color(0.85, 0.85, 0.9))
		b.add_child(l2)
		var id := int(p.id)
		# 2.1.11: cada mapa se abre al ganar el anterior (el piso extra, al ganar el 10)
		if not Datos.mapa_abierto(id):
			b.disabled = true
			l2.text = ("Piso extra\n" if bool(p.get("extra", false)) else "Bloqueado\n") + "Gana el piso %d para abrirlo" % (mini(id - 1, 10))
			l2.add_theme_color_override("font_color", Color(1.0, 0.6, 0.6))
			tr.modulate = Color(0.35, 0.35, 0.4)
			l.modulate = Color(0.6, 0.6, 0.65)
		b.pressed.connect(func():
			Sonido.efecto("SE_UIClick")
			Datos.mapa_id = id
			# al cambiar de mapa: la dificultad más alta abierta en él, sin pasar de la que tenías
			Datos.estrellas = clampi(Datos.estrellas, 1, Datos.estrellas_abiertas(id))
			_refrescar())
		g.add_child(b)
		_tarjetas.append(b)
	var hp := HBoxContainer.new()
	hp.add_theme_constant_override("separation", 10)
	v.add_child(hp)
	_pj = _lbl("", 22)
	_pj.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pj.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # 2.1.6: nombres de personaje largos
	_pj.custom_minimum_size.x = 120
	hp.add_child(_pj)
	var bpj := Button.new()
	bpj.text = "Cambiar personaje"
	bpj.custom_minimum_size = Vector2(240, 58)
	bpj.add_theme_font_size_override("font_size", 20)
	bpj.pressed.connect(func():
		Sonido.efecto("SE_UIClick")
		var pant: Control = load("res://scripts/ui/personajes.gd").new()
		add_child(pant)
		pant.cerrado.connect(_refrescar))
	hp.add_child(bpj)
	v.add_child(_lbl("Dificultad", 30))
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 8)
	v.add_child(h)
	for i in 5:
		var bd := Button.new()
		bd.text = "★".repeat(i + 1)
		bd.toggle_mode = true
		bd.custom_minimum_size = Vector2(110, 60)
		bd.add_theme_font_size_override("font_size", 20)
		var e := i + 1
		bd.pressed.connect(func():
			if e > Datos.estrellas_abiertas(Datos.mapa_id):
				return
			Sonido.efecto("SE_UIClick")
			Datos.estrellas = e
			Datos.progreso["estrellas_elegidas"] = true
			_refrescar())
		h.add_child(bd)
		_dif.append(bd)
	_desc = _lbl("", 18)
	_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # 1.0: en vertical el texto largo ensanchaba la pantalla
	v.add_child(_desc)
	v.add_child(_lbl("Modo del original", 24))
	var hm := HBoxContainer.new()
	hm.alignment = BoxContainer.ALIGNMENT_CENTER
	hm.add_theme_constant_override("separation", 8)
	v.add_child(hm)
	for mk in ["normal", "dificil", "pesadilla"]:
		var bm := Button.new()
		bm.text = str(Datos.MODOS[mk][0])
		bm.toggle_mode = true
		bm.custom_minimum_size = Vector2(170, 56)
		bm.add_theme_font_size_override("font_size", 20)
		var clave: String = mk
		bm.pressed.connect(func():
			Sonido.efecto("SE_UIClick")
			Datos.modo = clave
			_refrescar())
		hm.add_child(bm)
		_modos.append(bm)
	v.add_child(_lbl("Desafíos (+25 % de diamantes cada uno)", 24))
	var fd := HFlowContainer.new()
	fd.add_theme_constant_override("h_separation", 8)
	fd.add_theme_constant_override("v_separation", 8)
	v.add_child(fd)
	for d in Datos.DESAFIOS:
		var bd := Button.new()
		bd.text = str(d[1])
		bd.toggle_mode = true
		bd.button_pressed = bool(Datos.desafios.get(d[0], false))
		bd.tooltip_text = str(d[2])
		bd.custom_minimum_size = Vector2(200, 52)
		bd.add_theme_font_size_override("font_size", 17)
		var clave: String = d[0]
		var desc: String = d[2]
		bd.toggled.connect(func(on: bool):
			Sonido.efecto("SE_UIClick")
			Datos.desafios[clave] = on
			_desc.text = desc)
		fd.add_child(bd)
	_misiones = _lbl("", 17)
	_misiones.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_misiones.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	v.add_child(_misiones)
	_info = _lbl("", 18)
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_info)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 12)
	v.add_child(hb)
	var volver := Button.new()
	volver.text = "Volver"
	volver.custom_minimum_size = Vector2(180, 76)
	volver.add_theme_font_size_override("font_size", 26)
	volver.pressed.connect(func():
		Sonido.efecto("SE_UIClick")
		queue_free())
	hb.add_child(volver)
	var ir := Button.new()
	ir.text = "Comenzar"
	ir.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ir.custom_minimum_size = Vector2(0, 76)
	ir.add_theme_font_size_override("font_size", 32)
	ir.pressed.connect(func():
		Sonido.efecto("SE_UIClick")
		Datos.ajustar_eleccion()
		Datos.sin_fin = false
		Datos.mundo = false
		Datos.clasico = false
		Datos.guardar_progreso()
		get_tree().change_scene_to_file("res://escenas/partida.tscn"))
	hb.add_child(ir)
	# 1.0: Mundo completo, los 10 pisos en orden con la misma build (fila propia para que quepa en vertical)
	var fila_modos := HFlowContainer.new()
	fila_modos.add_theme_constant_override("h_separation", 12)
	fila_modos.add_theme_constant_override("v_separation", 12)
	v.add_child(fila_modos)
	v.move_child(fila_modos, hb.get_index())
	var mub := Button.new()
	mub.text = "Mundo completo\n10 pisos seguidos"
	mub.custom_minimum_size = Vector2(230, 76)
	mub.add_theme_font_size_override("font_size", 20)
	mub.pressed.connect(func():
		Sonido.efecto("SE_UIClick")
		Datos.mundo = true
		Datos.sin_fin = false
		Datos.clasico = false
		Datos.guardar_progreso()
		get_tree().change_scene_to_file("res://escenas/partida.tscn"))
	mub.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila_modos.add_child(mub)
	# 1.1: modo clásico, el original por salas
	var clb := Button.new()
	clb.text = "Modo clásico\npor salas"
	clb.custom_minimum_size = Vector2(200, 76)
	clb.add_theme_font_size_override("font_size", 20)
	clb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clb.pressed.connect(func():
		Sonido.efecto("SE_UIClick")
		Datos.clasico = true
		Datos.mundo = false
		Datos.sin_fin = false
		Datos.guardar_progreso()
		get_tree().change_scene_to_file("res://escenas/partida.tscn"))
	fila_modos.add_child(clb)
	# 0.19: modo Sin Fin (se desbloquea al superar el piso 3)
	var sfb := Button.new()
	sfb.custom_minimum_size = Vector2(230, 76)
	sfb.add_theme_font_size_override("font_size", 22)
	var rec: Dictionary = Datos.progreso.get("sin_fin", {})
	if Datos.sin_fin_desbloqueado():
		sfb.text = "Sin Fin" + ("\nrécord: oleada %d" % int(rec.record) if int(rec.get("record", 0)) > 0 else "")
		sfb.pressed.connect(func():
			Sonido.efecto("SE_UIClick")
			Datos.sin_fin = true
			Datos.mundo = false
			Datos.clasico = false
			Datos.guardar_progreso()
			get_tree().change_scene_to_file("res://escenas/partida.tscn"))
	else:
		sfb.text = "Sin Fin\n(supera el piso 3)"
		sfb.disabled = true
	sfb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila_modos.add_child(sfb)
	var rkb := Button.new()
	rkb.text = "Ranking"
	rkb.custom_minimum_size = Vector2(150, 76)
	rkb.add_theme_font_size_override("font_size", 22)
	rkb.disabled = (rec.get("ranking", []) as Array).is_empty()
	rkb.pressed.connect(func():
		Sonido.efecto("SE_UIClick")
		var lineas: Array = ["Ranking local de Sin Fin"]
		var i := 1
		for x in rec.get("ranking", []):
			var pj: Dictionary = Datos.personaje(int(x.get("pj", 1)))
			lineas.append("%d. Oleada %d · %02d:%02d · %s · Nv.%d · %s" % [i, int(x.oleada), int(x.tiempo) / 60, int(x.tiempo) % 60, str(pj.get("nombre", "")), int(x.get("nivel", 1)), str(x.get("fecha", ""))])
			i += 1
		_info.text = "\n".join(lineas))
	rkb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila_modos.add_child(rkb)
	ir.call_deferred("grab_focus")
	_refrescar()

func _suelo(tema: String) -> Texture2D:
	if tema == "bosque":
		return Datos.tex("res://assets/mapa/suelo0.png")
	return Datos.tex("res://assets/mapa/%s/suelo.png" % tema)

func _lbl(t: String, tam: int) -> Label:
	var l := Label.new()
	l.text = t
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.1))
	l.add_theme_constant_override("outline_size", 7)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _refrescar() -> void:
	for i in _tarjetas.size():
		_tarjetas[i].button_pressed = int(Datos.pisos[i].id) == Datos.mapa_id
		_tarjetas[i].modulate = Color.WHITE if _tarjetas[i].button_pressed else Color(0.75, 0.75, 0.8)
	Datos.ajustar_eleccion()
	var abiertas := Datos.estrellas_abiertas(Datos.mapa_id)
	for i in _dif.size():
		_dif[i].button_pressed = i + 1 == Datos.estrellas
		_dif[i].disabled = i + 1 > abiertas
		_dif[i].modulate = Color.WHITE if i + 1 <= abiertas else Color(0.5, 0.5, 0.55)
	_desc.text = DESC_DIF[clampi(Datos.estrellas, 1, 5) - 1]
	if abiertas < 5:
		_desc.text += "\nGana %s en este mapa para abrir %s." % ["★".repeat(abiertas), "★".repeat(abiertas + 1)]
	var mks := ["normal", "dificil", "pesadilla"]
	for i in _modos.size():
		_modos[i].button_pressed = mks[i] == Datos.modo
		# 2.1.15: Normal → Difícil → Pesadilla, en cada mapa
		var abierto := Datos.modo_abierto(mks[i])
		_modos[i].disabled = not abierto
		_modos[i].modulate = Color.WHITE if abierto else Color(0.5, 0.5, 0.55)
	_desc.text += "\n" + {"normal": "Normal: enemigos del original.", "dificil": "Difícil: casi todos los enemigos son su versión reforzada; élites y jefes +25 % de vida; ×1,5 diamantes.", "pesadilla": "Pesadilla: versiones de pesadilla, élites y jefes +60 %, empiezas con una maldición; ×2 diamantes."}[Datos.modo]
	if not Datos.modo_abierto("dificil"):
		_desc.text += "\nGana este mapa en Normal para abrir Difícil."
	elif not Datos.modo_abierto("pesadilla"):
		_desc.text += "\nGana este mapa en Difícil para abrir Pesadilla."
	var lm: Array = []
	for mi in Datos.misiones(Datos.mapa_id):
		lm.append("%s %s (+%d ◆)" % ["✓" if Datos.mision_hecha(str(mi.id)) else "·", str(mi.texto), int(mi.premio)])
	_misiones.text = "Misiones de este mapa:\n" + "\n".join(lm)
	_pj.text = "Personaje: %s (Nv.%d)" % [str(Datos.personaje().get("nombre", "")), Datos.nivel_pj(Datos.personaje_id)]
	var p := Datos.mapa()
	_fondo.texture = _suelo(str(p.get("tema", "bosque")))
	var jefes: Array = []
	var lj: Variant = p.get("jefes")
	if lj is Array:
		for j in lj:
			jefes.append(str(Datos.enemigos.get(str(j.tipo), {}).get("nombre", NOMBRE_JEFE.get(str(j.tipo), str(j.tipo)))))
	else:
		jefes = ["Bola de carne ×3"]
	_info.text = "%s · %d tipos de enemigo · Jefes: %s · 30 min" % [str(p.get("nombre", "")), (p.get("roster", []) as Array).size(), ", ".join(jefes)]

const NOMBRE_JEFE := {"jefe1": "Bola de carne", "j_ojo": "Ojo vigía", "j_gusano": "Gusano ocular", "j_mago": "Archimago", "j_buzo": "El Buzo",
	"j_sombra": "Sombra sonriente", "j_coral": "Fauces de coral", "j_abismo": "Señor del abismo"}
