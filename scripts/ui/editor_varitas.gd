extends Control
## Editor de varitas: toca un hechizo y luego otra ranura (o la bolsa) para moverlo o intercambiarlo.
## Ranuras normales y secundarias, bolsa de hechizos, varitas guardadas, apuntado, auto-armar y vista previa.

var partida: Node
var _sel: Dictionary = {}          # {"t": "r"|"s"|"b", "v": idx_varita, "i": idx}
var _caja: VBoxContainer
var _info: Label
var _tam := 60.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var vp := get_viewport().get_visible_rect().size
	_tam = 58.0 if vp.x > vp.y else 54.0
	var fondo := ColorRect.new()
	fondo.color = Color(0.04, 0.02, 0.08, 0.92)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	var raiz := VBoxContainer.new()
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.offset_left = 14; raiz.offset_right = -14; raiz.offset_top = 14; raiz.offset_bottom = -10
	raiz.add_theme_constant_override("separation", 8)
	add_child(raiz)
	var cab := HBoxContainer.new()
	cab.add_theme_constant_override("separation", 10)
	raiz.add_child(cab)
	var t := _texto("Varitas", 30)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(t)
	var auto := CheckButton.new()
	auto.text = "Auto-armar"
	auto.add_theme_font_size_override("font_size", 20)
	auto.button_pressed = bool(Opciones.v.get("auto_armar", true))
	auto.toggled.connect(func(x): Opciones.poner("auto_armar", x))
	cab.add_child(auto)
	cab.add_child(_boton("Cerrar", _cerrar, 130))
	var sc := ScrollContainer.new()
	preload("res://scripts/ui/arrastre.gd").activar(sc)
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	raiz.add_child(sc)
	_caja = VBoxContainer.new()
	_caja.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_caja.add_theme_constant_override("separation", 12)
	sc.add_child(_caja)
	var pi := PanelContainer.new()
	var st := Datos.caja("UISpellRewardBG_Common", 30, 12)
	pi.add_theme_stylebox_override("panel", st)
	pi.custom_minimum_size = Vector2(0, 96)
	raiz.add_child(pi)
	_info = _texto("Toca un hechizo y después la ranura o la bolsa a donde quieres moverlo.", 17)
	pi.add_child(_info)
	_rehacer()

func _texto(s: String, t: int = 18) -> Label:
	var l := Label.new()
	l.text = s
	l.add_theme_font_size_override("font_size", t)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _boton(s: String, f: Callable, ancho: float = 0.0) -> Button:
	var b := Button.new()
	b.text = s
	b.custom_minimum_size = Vector2(ancho, 50)
	b.add_theme_font_size_override("font_size", 19)
	b.pressed.connect(func():
		Sonido.efecto("SE_UIClick")
		f.call())
	return b

# ---------------------------------------------------------------- construcción
func _rehacer() -> void:
	for c in _caja.get_children():
		c.queue_free()
	for vi in partida.varitas.size():
		_caja.add_child(_tarjeta_varita(vi))
	# bolsa
	var tb := _texto("Bolsa de hechizos (%d)" % partida.bolsa.size(), 22)
	_caja.add_child(tb)
	var fb := HFlowContainer.new()
	fb.add_theme_constant_override("h_separation", 5)
	fb.add_theme_constant_override("v_separation", 5)
	for i in partida.bolsa.size():
		fb.add_child(_ranura(partida.bolsa[i], {"t": "b", "v": -1, "i": i}, false))
	fb.add_child(_ranura(0, {"t": "b", "v": -1, "i": partida.bolsa.size()}, false, "+"))
	_caja.add_child(fb)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 8)
	fila.add_child(_boton("Colocar la bolsa automáticamente", _auto_colocar))
	_caja.add_child(fila)
	# varitas guardadas
	if not partida.varitas_guardadas.is_empty():
		_caja.add_child(_texto("Varitas guardadas: toca una para equiparla", 22))
		var fg := HFlowContainer.new()
		for gi in partida.varitas_guardadas.size():
			var w: Varita = partida.varitas_guardadas[gi]
			var b := _boton(w.nombre(), func(): _equipar_guardada(gi))
			b.icon = Datos.icono_varita(w.id)
			b.expand_icon = true
			b.custom_minimum_size = Vector2(240, 64)
			fg.add_child(b)
		_caja.add_child(fg)

func _tarjeta_varita(vi: int) -> Control:
	var v: Varita = partida.varitas[vi]
	var p := PanelContainer.new()
	var st := Datos.caja("UISpellRewardBG_Rare", 30, 14)
	p.add_theme_stylebox_override("panel", st)
	var c := VBoxContainer.new()
	c.add_theme_constant_override("separation", 6)
	p.add_child(c)
	var cab := HBoxContainer.new()
	cab.add_theme_constant_override("separation", 8)
	c.add_child(cab)
	var ic := TextureRect.new()
	ic.texture = Datos.icono_varita(v.id)
	ic.custom_minimum_size = Vector2(52, 52)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cab.add_child(ic)
	var nv := VBoxContainer.new()
	nv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(nv)
	nv.add_child(_texto(v.nombre(), 22))
	var extra := ""
	if float(v.datos.get("criticalChance", 0)) > 0:
		extra += " · crítico %d %%" % int(v.datos.criticalChance)
	if int(v.datos.get("damageCorrection", 100)) != 100:
		extra += " · daño %d %%" % int(v.datos.damageCorrection)
	if int(v.datos.get("costCorrection", 100)) != 100:
		extra += " · coste de maná %d %%" % int(v.datos.costCorrection)
	if float(v.datos.get("angle", 0)) > 0:
		extra += " · dispersión %d°" % int(v.datos.angle)
	nv.add_child(_texto("PM %d · +%.1f/s · intervalo %.2f s · recarga %.2f s · lanza %d" % [int(v.mp_max), v.mp_regen, float(v.datos.get("shootInterval", 0)), v._tiempo_recarga(), int(v.datos.get("shootCount", 1))] + extra, 15))
	var ap := _boton("Apuntar: " + Varita.NOMBRE_APUNTADO.get(v.apuntado, v.apuntado), func():
		v.apuntado = Varita.APUNTADOS[(Varita.APUNTADOS.find(v.apuntado) + 1) % Varita.APUNTADOS.size()]
		_rehacer())
	ap.custom_minimum_size = Vector2(230, 50)
	cab.add_child(ap)
	if partida.varitas.size() > 1:
		cab.add_child(_boton("Guardar", func(): _guardar_varita(vi), 110))
	var desc := str(v.datos.get("desc", ""))
	if desc != "":
		var t := Datos.texto_con_valores(desc, v.datos)
		if v.habilidad in Varita.HABILIDADES_SIN_EFECTO:
			t += " (sin efecto en el survivor)"
		var ld := _texto(t, 15)
		ld.add_theme_color_override("font_color", Color(1, 0.85, 0.5))
		c.add_child(ld)
	var fr := HFlowContainer.new()
	fr.add_theme_constant_override("h_separation", 5)
	fr.add_theme_constant_override("v_separation", 5)
	for i in v.ranuras.size():
		fr.add_child(_ranura(v.ranuras[i], {"t": "r", "v": vi, "i": i}, v.bloqueada(i)))
	c.add_child(fr)
	if not v.secundarias.is_empty():
		var g: Array = Varita.GATILLOS.get(v.gatillo, ["Secundarias", "mixcharge"])
		var fs := HBoxContainer.new()
		fs.add_theme_constant_override("separation", 6)
		var gi := TextureRect.new()
		gi.texture = Datos.tex("res://assets/iconos/gatillos/%s.png" % g[1])
		gi.custom_minimum_size = Vector2(30, 30)
		gi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		gi.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		fs.add_child(gi)
		var lg := _texto("Ranuras secundarias · se cargan: %s (×%s) · carga %d/%d" % [g[0], str(v.ratio_gatillo), int(v.carga), int(v.carga_max)], 15)
		lg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fs.add_child(lg)
		c.add_child(fs)
		var fsec := HFlowContainer.new()
		fsec.add_theme_constant_override("h_separation", 5)
		for i in v.secundarias.size():
			fsec.add_child(_ranura(v.secundarias[i], {"t": "s", "v": vi, "i": i}, v.bloqueada(i, true)))
		c.add_child(fsec)
	var pv := _texto(v.vista_previa(partida.rel), 15)
	pv.add_theme_color_override("font_color", Color(0.75, 0.85, 1.0))
	c.add_child(pv)
	return p

func _ranura(s: int, ref: Dictionary, bloq: bool, texto: String = "") -> Control:
	var b := Button.new()
	b.custom_minimum_size = Vector2(_tam, _tam)
	var h: Dictionary = Datos.hechizos.get(s, {})
	var elegido: bool = _sel.get("t", "") == ref.t and int(_sel.get("v", -9)) == int(ref.v) and int(_sel.get("i", -9)) == int(ref.i)
	var tinte: Color = {"proyectil": Color(1.0, 0.75, 1.2), "modificador": Color(0.7, 1.0, 1.3), "pasivo": Color(1.3, 1.15, 0.7), "invocacion": Color(0.75, 1.3, 0.8)}.get(str(h.get("tipo", "")), Color(0.85, 0.85, 0.9))
	var st := Datos.caja("UISpellRewardBG_Epic" if elegido else ("UISlot_Post_Unhover" if bloq else "UISpellRewardBG_Common"), 26, 4, Color.WHITE if elegido else tinte)
	b.add_theme_stylebox_override("normal", st)
	b.add_theme_stylebox_override("hover", st)
	b.add_theme_stylebox_override("pressed", st)
	if s != 0:
		b.icon = Datos.icono_hechizo(s)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if int(h.get("level", 1)) > 1:
			b.text = "★".repeat(int(h.level))
			b.add_theme_font_size_override("font_size", 11)
			b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	elif texto != "":
		b.text = texto
		b.add_theme_font_size_override("font_size", 26)
	if bloq:
		b.modulate = Color(0.6, 0.6, 0.65)
		b.text = "×" if s == 0 else b.text
		b.add_theme_font_size_override("font_size", 26 if s == 0 else 11)
	b.pressed.connect(func(): _tocar(ref, s, bloq))
	return b

# ---------------------------------------------------------------- mover hechizos
func _valor(ref: Dictionary) -> int:
	match ref.t:
		"r": return partida.varitas[ref.v].ranuras[ref.i]
		"s": return partida.varitas[ref.v].secundarias[ref.i]
		"b": return partida.bolsa[ref.i] if ref.i < partida.bolsa.size() else 0
	return 0

func _poner(ref: Dictionary, s: int) -> void:
	match ref.t:
		"r": partida.varitas[ref.v].ranuras[ref.i] = s
		"s": partida.varitas[ref.v].secundarias[ref.i] = s
		"b":
			if ref.i < partida.bolsa.size():
				partida.bolsa[ref.i] = s
			elif s != 0:
				partida.bolsa.append(s)

func _tocar(ref: Dictionary, s: int, bloq: bool) -> void:
	Sonido.efecto("SE_UIClick", -6)
	if bloq:
		_info.text = "Ranura bloqueada: el hechizo de esta ranura viene fijo con la varita."
		return
	if _sel.is_empty():
		if s == 0:
			return
		_sel = ref
		var h: Dictionary = Datos.hechizos[s]
		_info.text = "%s %s — %s" % [h.nombre, "★".repeat(int(h.level)), Datos.texto_con_valores(str(h.desc), h)]
		_rehacer()
		return
	if _sel.t == ref.t and int(_sel.v) == int(ref.v) and int(_sel.i) == int(ref.i):
		_sel = {}
		_rehacer()
		return
	# intercambio entre origen y destino
	var a := _valor(_sel)
	var b := _valor(ref)
	_poner(_sel, b)
	_poner(ref, a)
	partida.bolsa.assign(partida.bolsa.filter(func(x): return x != 0))
	_sel = {}
	_actualizar_varitas()
	_info.text = "Hecho. La varita empieza la cadena desde el principio."
	_rehacer()

func _auto_colocar() -> void:
	var restantes: Array[int] = []
	for s in partida.bolsa:
		var puesto := false
		for v in partida.varitas:
			if v.colocar(s):
				puesto = true
				break
		if not puesto:
			restantes.append(s)
	partida.bolsa = restantes
	_actualizar_varitas()
	_rehacer()

func _guardar_varita(vi: int) -> void:
	var v: Varita = partida.varitas[vi]
	partida.varitas.remove_at(vi)
	partida.varitas_guardadas.append(v)
	_sel = {}
	_actualizar_varitas()
	_rehacer()

func _equipar_guardada(gi: int) -> void:
	var w: Varita = partida.varitas_guardadas[gi]
	partida.varitas_guardadas.remove_at(gi)
	if partida.varitas.size() >= partida.varitas_max():
		var sale: Varita = partida.varitas.pop_back()
		partida.varitas_guardadas.append(sale)
	partida.varitas.append(w)
	_sel = {}
	_actualizar_varitas()
	_rehacer()

func _actualizar_varitas() -> void:
	for v in partida.varitas:
		v.indice = 0
		v.recalcular(partida.rel)
	partida._recalcular_reliquias()

func _cerrar() -> void:
	_actualizar_varitas()
	queue_free()
