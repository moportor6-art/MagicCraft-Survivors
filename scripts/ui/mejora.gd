extends Control
## Pantalla de mejora al subir de nivel (o al abrir un cofre): 3 opciones en tarjetas táctiles.

signal elegido(opcion: Dictionary)

var partida: Node
var opciones: Array = []
var es_cofre := false
var _fila: BoxContainer
var _vertical := false
var _renovaciones := 0
var _btn_renovar: Button

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fondo := ColorRect.new()
	fondo.color = Color(0.03, 0.01, 0.07, 0.72)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	var vp := get_viewport().get_visible_rect().size
	var vertical := vp.y > vp.x
	var caja := VBoxContainer.new()
	caja.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	caja.offset_left = 20; caja.offset_right = -20; caja.offset_top = 30; caja.offset_bottom = -20
	caja.alignment = BoxContainer.ALIGNMENT_CENTER
	caja.add_theme_constant_override("separation", 16)
	add_child(caja)
	var t := Label.new()
	t.text = "¡Cofre!" if es_cofre else "¡Nivel %d!" % partida.nivel
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 40)
	t.add_theme_color_override("font_color", Color(1, 0.85, 0.4))
	t.add_theme_color_override("font_outline_color", Color(0.1, 0.02, 0.15))
	t.add_theme_constant_override("outline_size", 8)
	caja.add_child(t)
	var fila: BoxContainer = VBoxContainer.new() if vertical else HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 16 if opciones.size() <= 3 else 10)
	caja.add_child(fila)
	_fila = fila
	_vertical = vertical
	_poner_tarjetas()
	# Dado de seis/ocho caras: renovar las opciones
	_renovaciones = int(partida.rel.get("renovar", 0.0))
	if _renovaciones > 0:
		_btn_renovar = Button.new()
		_btn_renovar.custom_minimum_size = Vector2(260, 60)
		_btn_renovar.add_theme_font_size_override("font_size", 22)
		_btn_renovar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_btn_renovar.pressed.connect(_renovar)
		caja.add_child(_btn_renovar)
		_btn_renovar.text = "Renovar opciones (%d)" % _renovaciones
	Sonido.efecto("SE_RewardShow", -4)
	_auto(caja)

## 2.1.12: con "Mejoras automáticas" activo se marca la mejor opción para tu personaje y se elige sola en un momento
## (puedes tocar otra antes si prefieres).
func _auto(caja: VBoxContainer) -> void:
	var AM = preload("res://scripts/juego/auto_mejoras.gd")
	if not AM.activo() or opciones.is_empty():
		return
	var o: Dictionary = AM.elegir(partida, opciones)
	var i := opciones.find(o)
	if i < 0:
		return
	var aviso := Label.new()
	aviso.text = "Auto · %s: eligiendo la mejor para tu personaje…" % str(AM.perfil().nombre)
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aviso.add_theme_font_size_override("font_size", 20)
	aviso.add_theme_color_override("font_color", Color(0.6, 1.0, 0.7))
	caja.add_child(aviso)
	caja.move_child(aviso, 1)
	var tarjeta: Control = _fila.get_child(_fila.get_child_count() - opciones.size() + i)
	tarjeta.modulate = Color(1.25, 1.2, 0.8)
	tarjeta.call_deferred("grab_focus")
	await get_tree().create_timer(float(Opciones.v.get("auto_mejoras_espera", 0.8)), true).timeout
	if is_inside_tree() and not is_queued_for_deletion() and opciones.has(o):
		elegido.emit(o)

func _poner_tarjetas() -> void:
	for c in _fila.get_children():
		c.queue_free()
	for o in opciones:
		_fila.add_child(_tarjeta(o, _vertical))
	if _fila.get_child_count() > 0:
		_fila.get_child(_fila.get_child_count() - opciones.size()).call_deferred("grab_focus")

func _renovar() -> void:
	if _renovaciones <= 0:
		return
	_renovaciones -= 1
	Sonido.efecto("SE_Relic_Reroll")
	opciones = partida.generar_opciones(es_cofre)
	_poner_tarjetas()
	_btn_renovar.text = "Renovar opciones (%d)" % _renovaciones
	_btn_renovar.disabled = _renovaciones <= 0

func _tarjeta(o: Dictionary, vertical: bool) -> Control:
	var b := Button.new()
	var ancho := 330.0 if opciones.size() <= 3 else (250.0 if opciones.size() == 4 else 200.0)
	b.custom_minimum_size = Vector2(620, 150 if opciones.size() <= 3 else 120) if vertical else Vector2(ancho, 360)
	var info := _info(o)
	# tarjetas de recompensa originales: común / rara / épica
	var grado := 0
	if o.tipo == "hechizo":
		grado = clampi(int(Datos.hechizos[int(o.id)].level) - 1, 0, 2)
	elif o.tipo == "reliquia":
		grado = clampi(int(Datos.reliquias[o.id].rareza) - 1, 0, 2)
	elif o.tipo == "varita":
		grado = 1
	var base := "UIRewardRelicBG_" if o.tipo == "reliquia" else "UIRewardSpellBG_"
	var nom_g: String = ["Common", "Rare", "Epic"][grado]
	var st := Datos.caja(base + nom_g, 44, 30) if not vertical else Datos.caja("UISpellRewardBG_" + nom_g, 30, 18)
	b.add_theme_stylebox_override("normal", st)
	var sh := st.duplicate(); sh.modulate_color = Color(1.2, 1.15, 1.3)
	b.add_theme_stylebox_override("hover", sh)
	b.add_theme_stylebox_override("pressed", sh)
	var c: BoxContainer = HBoxContainer.new() if vertical else VBoxContainer.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.offset_left = 14; c.offset_right = -14; c.offset_top = 12; c.offset_bottom = -12
	c.add_theme_constant_override("separation", 10)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(c)
	var ic := TextureRect.new()
	ic.texture = info.icono
	ic.custom_minimum_size = Vector2(96, 96)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(ic)
	var tx := VBoxContainer.new()
	tx.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(tx)
	var n := Label.new()
	n.text = info.nombre
	n.add_theme_font_size_override("font_size", 24)
	n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tx.add_child(n)
	var tipo := Label.new()
	tipo.text = info.tipo
	tipo.add_theme_font_size_override("font_size", 16)
	tipo.add_theme_color_override("font_color", info.color)
	tipo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tx.add_child(tipo)
	var d := Label.new()
	d.text = "??? (Afasia: no puedes leer)" if partida and partida.rel.has("m_afasia") else info.desc
	d.add_theme_font_size_override("font_size", 16)
	d.add_theme_color_override("font_color", Color(0.85, 0.82, 0.9))
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.size_flags_vertical = Control.SIZE_EXPAND_FILL
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tx.add_child(d)
	# 2.1.14: la tarjeta crece si el detalle (antes → después, estadísticas) no cabe
	var alto_base := b.custom_minimum_size.y
	var ajustar := func():
		if is_instance_valid(b) and is_instance_valid(c):
			b.custom_minimum_size.y = maxf(alto_base, c.get_combined_minimum_size().y + 24.0)
	c.minimum_size_changed.connect(ajustar)
	ajustar.call_deferred()
	b.pressed.connect(func(): elegido.emit(o))
	# Bloqueo de hechizos (Nimiao): fijar una carta para que vuelva a salir en la próxima elección
	if Datos.puede_fijar() and str(o.tipo) in ["hechizo", "reliquia", "varita"]:
		var fj := Button.new()
		fj.toggle_mode = true
		fj.button_pressed = partida.fijadas.has(o)
		fj.text = "Fijada" if fj.button_pressed else "Fijar"
		fj.custom_minimum_size = Vector2(96, 40)
		fj.add_theme_font_size_override("font_size", 15)
		fj.focus_mode = Control.FOCUS_NONE
		fj.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		fj.offset_left = -104; fj.offset_right = -8; fj.offset_top = 8; fj.offset_bottom = 48
		fj.toggled.connect(func(on: bool):
			partida.fijadas.erase(o)
			if on:
				partida.fijadas.clear()
				partida.fijadas.append(o)
			fj.text = "Fijada" if on else "Fijar")
		b.add_child(fj)
	return b

const Detalle := preload("res://scripts/ui/detalle.gd")

## El hechizo de esa familia y nivel (para comparar al subir de ★)
static func _hechizo_de(familia: int, nivel: int) -> Dictionary:
	for k in Datos.hechizos:
		var h: Dictionary = Datos.hechizos[k]
		if int(h.familia) == familia and int(h.level) == nivel:
			return h
	return {}

func _info(o: Dictionary) -> Dictionary:
	match o.tipo:
		"hechizo":
			var h: Dictionary = Datos.hechizos[int(o.id)]
			var nom := "%s %s" % [h.nombre, "★".repeat(int(h.level))]
			var tipo: String = {"proyectil": "Hechizo", "modificador": "Modificador", "pasivo": "Pasivo", "invocacion": "Invocación"}.get(str(h.tipo), "")
			var mejora := false
			var hueco := false
			var nivel_tengo := 0
			for v in partida.varitas:
				if v.tiene_familia(int(h.familia)) > 0:
					mejora = true
					nivel_tengo = maxi(nivel_tengo, v.tiene_familia(int(h.familia)))
				if v.huecos() > 0:
					hueco = true
			for b in partida.bolsa:
				if int(Datos.hechizos[b].familia) == int(h.familia):
					mejora = true
			if mejora:
				tipo += " · mejora de nivel"
			elif not hueco or not bool(Opciones.v.get("auto_armar", true)):
				tipo += " · irá a la bolsa"
			var desc := Datos.texto_con_valores(str(h.desc), h)
			if str(h.tipo) in ["proyectil", "invocacion"]:
				desc = ("Daño %d · Maná %d" % [int(h.damage), int(h.mpCost)]) + ("\n" + desc if desc != "" else "")
			# 2.1.14: si ya lo tienes, qué cambia exactamente
			if nivel_tengo > 0:
				var antes := _hechizo_de(int(h.familia), nivel_tengo)
				var dif := Detalle.comparar_hechizos(antes, h) if not antes.is_empty() and nivel_tengo != int(h.level) else ""
				if dif != "":
					desc = "Tu %s %s → %s: %s\n%s" % [str(antes.nombre), "★".repeat(nivel_tengo), "★".repeat(int(h.level)), dif, desc]
			var col: Color = {"proyectil": Color(0.75, 0.5, 1.0), "modificador": Color(0.4, 0.8, 1.0), "pasivo": Color(1.0, 0.8, 0.4), "invocacion": Color(0.5, 1.0, 0.55)}.get(str(h.tipo), Color.WHITE)
			return {"nombre": nom, "tipo": tipo, "desc": desc, "icono": Datos.icono_hechizo(int(o.id)), "color": col}
		"reliquia":
			var r: Dictionary = Datos.reliquias[o.id]
			var lv := int(partida.reliquias.get(o.id, 0)) + 1
			# 2.1.14: al subirla, los números que cambian salen como "antes → después"
			var dr := Detalle.reliquia_subida(r, lv - 1, lv) if lv > 1 else Datos.texto_con_valores(str(r.desc), r, lv)
			return {"nombre": str(r.nombre) + (" Nv.%d → Nv.%d" % [lv - 1, lv] if lv > 1 else ""), "tipo": "Reliquia" + (" · nivel máximo %d" % int(r.max) if int(r.max) > 1 else ""), "desc": dr, "icono": Datos.icono_reliquia(int(o.id)), "color": Color(1.0, 0.55, 0.45)}
		"varita":
			var w: Dictionary = Datos.varitas[o.id]
			var desc := Detalle.texto_varita(w)
			if not partida.varitas.is_empty():
				desc += "\nFrente a tu %s:\n%s" % [partida.varitas[0].nombre(), Detalle.comparar_varitas(partida.varitas[0].datos, w)]
			if str(w.get("desc", "")) != "":
				desc += "\n" + Datos.texto_con_valores(str(w.desc), w)
			var accion := "Varita nueva" if partida.varitas.size() < partida.varitas_max() else "Se guarda (cámbiala en el editor)"
			return {"nombre": str(w.nombre), "tipo": accion, "desc": desc, "icono": Datos.icono_varita(int(o.id)), "color": Color(0.5, 1.0, 0.6)}
		"pocion":
			var pc: Dictionary = Datos.pociones.get(int(o.id), {})
			return {"nombre": str(pc.get("nombre", "Poción")), "tipo": "Poción · úsala desde el HUD", "desc": Datos.texto_con_valores(str(pc.get("desc", "")), pc), "icono": Datos.icono_pocion(int(o.id)), "color": Color(1.0, 0.45, 0.75)}
		"ranura":
			return {"nombre": "Ranura extra", "tipo": "Varita", "desc": "Todas tus varitas ganan +1 ranura para hechizos.", "icono": Datos.tex("res://assets/iconos/varitas/1.png"), "color": Color(0.9, 0.9, 0.9)}
	return {"nombre": "Curación", "tipo": "", "desc": "Recupera el 30 % de la vida.", "icono": Datos.tex("res://assets/iconos/recursos/31.png"), "color": Color(1, 0.4, 0.4)}
