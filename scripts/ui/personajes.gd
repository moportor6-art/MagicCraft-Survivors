extends Control
## Personajes (conjuntos del original, 0.11): elegir, ver cómo se desbloquean y mejorarlos con diamantes.
## Sin class_name (se carga con preload).

signal cerrado

var _lista: GridContainer
var _dia: Label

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
	var t := _lbl("Personajes", 36, Color(0.95, 0.8, 1.0))
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(t)
	_dia = _lbl("", 26, Color(0.55, 0.9, 1.0))
	_dia.autowrap_mode = TextServer.AUTOWRAP_OFF
	cab.add_child(_dia)
	var sc := ScrollContainer.new()
	preload("res://scripts/ui/arrastre.gd").activar(sc)
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	_lista = GridContainer.new()
	var vp := get_viewport().get_visible_rect().size
	_lista.columns = 2 if vp.y > vp.x else 4
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.add_theme_constant_override("h_separation", 10)
	_lista.add_theme_constant_override("v_separation", 10)
	sc.add_child(_lista)
	var volver := Button.new()
	volver.text = "Listo"
	volver.custom_minimum_size = Vector2(0, 70)
	volver.add_theme_font_size_override("font_size", 28)
	volver.pressed.connect(func():
		Sonido.efecto("SE_UIClick")
		Datos.guardar_progreso()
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

func retrato(id: int) -> Texture2D:
	var c := "res://assets/personajes/%d" % id
	if not ResourceLoader.exists(c + "/GroundIdleDown.png"):
		c = "res://assets/mago"
	var meta: Dictionary = Datos._leer(c + "/meta.json")
	var a: Dictionary = meta.anims.GroundIdleDown
	var at := AtlasTexture.new()
	at.atlas = Datos.tex(c + "/GroundIdleDown.png")
	at.region = Rect2(0, 0, float(a.w), float(a.h))
	return at

func _refrescar() -> void:
	_dia.text = "◆ %d" % int(Datos.progreso.diamantes)
	for c in _lista.get_children():
		c.queue_free()
	for p in Datos.personajes:
		_lista.add_child(_tarjeta(p))

func _tarjeta(p: Dictionary) -> Control:
	var id := int(p.id)
	var abierto := Datos.pj_desbloqueado(id)
	var nv := Datos.nivel_pj(id)
	var costes: Array = p.costes
	var elegido := id == Datos.personaje_id
	var caja := PanelContainer.new()
	caja.add_theme_stylebox_override("panel", Datos.caja("UISpellRewardBG_Epic" if elegido else "UISpellRewardBG_Common", 30, 12))
	caja.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	caja.add_child(v)
	var img := TextureRect.new()
	img.texture = retrato(id)
	img.custom_minimum_size = Vector2(0, 150)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if not abierto:
		img.modulate = Color(0.05, 0.05, 0.08, 0.9)
	v.add_child(img)
	v.add_child(_lbl(str(p.nombre), 19, Color(1.0, 0.88, 0.55) if abierto else Color(0.7, 0.7, 0.75)))
	if str(p.get("crossover", "")) != "":
		v.add_child(_lbl(str(p.crossover), 13, Color(0.75, 0.7, 0.85)))
	if not abierto:
		v.add_child(_lbl("Bloqueado: " + str(p.desbloqueo.get("texto", "")), 15, Color(1.0, 0.6, 0.6)))
		return caja
	# varita y reliquia iniciales
	var vids: Array = p.varitas
	var vid := int(vids[mini(nv, vids.size()) - 1])
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	var iv := TextureRect.new()
	iv.texture = Datos.icono_varita(vid)
	iv.custom_minimum_size = Vector2(40, 40)
	iv.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	iv.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fila.add_child(iv)
	var rid := int(p.reliquia)
	if rid > 0 and Datos.reliquias.has(rid):
		var ir := TextureRect.new()
		ir.texture = Datos.icono_reliquia(rid)
		ir.custom_minimum_size = Vector2(40, 40)
		ir.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ir.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		fila.add_child(ir)
	v.add_child(fila)
	var desc := str(Datos.varitas.get(vid, {}).get("nombre", ""))
	if rid > 0 and Datos.reliquias.has(rid):
		desc += "\n" + str(Datos.reliquias[rid].nombre) + ": " + Datos.texto_con_valores(str(Datos.reliquias[rid].desc), Datos.reliquias[rid], mini(nv, int(Datos.reliquias[rid].max)))
	v.add_child(_lbl(desc, 13, Color(0.85, 0.82, 0.92)))
	v.add_child(_lbl("Nivel %d / %d" % [nv, costes.size() + 1], 16, Color(0.6, 1.0, 0.7)))
	# 2.1.14: qué da exactamente subir de nivel
	if nv <= costes.size():
		v.add_child(_lbl(_siguiente_nivel(p, nv), 13, Color(0.75, 0.9, 1.0)))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	v.add_child(h)
	var be := Button.new()
	be.text = "Elegido" if elegido else "Elegir"
	be.disabled = elegido
	be.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	be.custom_minimum_size = Vector2(0, 50)
	be.pressed.connect(func():
		Sonido.efecto("SE_UIClick")
		Datos.personaje_id = id
		Datos.guardar_progreso()
		_refrescar())
	h.add_child(be)
	if nv <= costes.size() and int(costes[nv - 1]) > 0:
		var coste := int(costes[nv - 1])
		var bm := Button.new()
		bm.text = "Mejorar %d ◆" % coste
		bm.disabled = int(Datos.progreso.diamantes) < coste
		bm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bm.custom_minimum_size = Vector2(0, 50)
		bm.pressed.connect(func():
			if int(Datos.progreso.diamantes) < coste:
				return
			Datos.progreso.diamantes = int(Datos.progreso.diamantes) - coste
			Datos.progreso.pj[str(id)] = nv + 1
			Sonido.efecto("SE_UILevelRewardPickSpell")
			Datos.guardar_progreso()
			_refrescar())
		h.add_child(bm)
	# 2.1.20: entrenamiento permanente (maná, recarga, coste, habilidad, vida)
	var car := Datos.carencias(id)
	var bt := Button.new()
	bt.text = ("Armería (entrenar)" if id == 13 else "Entrenar") + (" (carencias: %d)" % car.size() if not car.is_empty() else "")
	bt.custom_minimum_size = Vector2(0, 50)
	bt.pressed.connect(func():
		Sonido.efecto("SE_UIClick")
		_entrenar(p))
	v.add_child(bt)
	if id == 13:   # 2.1.28: Árbol de investigación del Gunmancer (crossover con Wizards and Guns)
		var A = load("res://scripts/core/arbol_gm.gd")
		var ba := Button.new()
		ba.text = "Árbol de investigación (%d/%d)" % [A.comprados().size(), A.nodos().size()]
		ba.custom_minimum_size = Vector2(0, 50)
		ba.pressed.connect(func():
			Sonido.efecto("SE_UIClick")
			_arbol(p))
		v.add_child(ba)
	return caja

## 2.1.28: Árbol de investigación del Gunmancer: nodos de una vez, con diamantes; cada fila pide algo de la anterior
func _arbol(p: Dictionary) -> void:
	var A = load("res://scripts/core/arbol_gm.gd")
	var capa := ColorRect.new()
	capa.color = Color(0.02, 0.01, 0.05, 0.97)
	capa.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	capa.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(capa)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for k in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + k, 18)
	capa.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	m.add_child(v)
	var cab := HBoxContainer.new()
	v.add_child(cab)
	var t := _lbl("Árbol de investigación: " + str(p.nombre), 30, Color(1.0, 0.85, 0.55))
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(t)
	var dia := _lbl("", 26, Color(0.55, 0.9, 1.0))
	dia.autowrap_mode = TextServer.AUTOWRAP_OFF
	cab.add_child(dia)
	v.add_child(_lbl("Como el árbol de la Torre de Wizard with a Gun: cada nodo se compra una vez y vale en todas las partidas del Gunmancer. Cada fila pide algún nodo de la anterior.", 15, Color(0.8, 0.78, 0.9)))
	var sc := ScrollContainer.new()
	preload("res://scripts/ui/arrastre.gd").activar(sc)
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var lista := VBoxContainer.new()
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista.add_theme_constant_override("separation", 8)
	sc.add_child(lista)
	var rellenar := func(f: Callable) -> void:
		dia.text = "◆ %d" % int(Datos.progreso.diamantes)
		for c in lista.get_children():
			c.queue_free()
		var fila_act := 0
		for n in A.nodos():
			if int(n.fila) != fila_act:
				fila_act = int(n.fila)
				var tf := _lbl("Fila %d" % fila_act, 20, Color(1.0, 0.75, 0.4))
				tf.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
				lista.add_child(tf)
			var nid := str(n.id)
			var tiene: bool = A.tiene(nid)
			var abierto: bool = A.abierto(nid)
			var fila := HBoxContainer.new()
			fila.add_theme_constant_override("separation", 8)
			var req: Array = (n.get("requiere", []) as Array).map(func(r): return str(A.nodo(str(r)).get("nombre", r)))
			var pide := "" if req.is_empty() else "\nPide: " + (" o " if bool(n.get("uno_de", false)) else " y ").join(req)
			var l := _lbl("%s%s\n%s%s" % ["✓ " if tiene else "", str(n.nombre), str(n.desc), pide], 16,
				Color(0.6, 1.0, 0.7) if tiene else (Color(0.95, 0.92, 1.0) if abierto else Color(0.55, 0.55, 0.6)))
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			fila.add_child(l)
			var b := Button.new()
			b.custom_minimum_size = Vector2(190, 56)
			b.add_theme_font_size_override("font_size", 19)
			if tiene:
				b.text = "Investigado"
				b.disabled = true
			else:
				b.text = "%d ◆" % int(n.coste)
				b.disabled = not abierto or int(Datos.progreso.diamantes) < int(n.coste)
				b.pressed.connect(func():
					if A.comprar(nid):
						Sonido.efecto("SE_UILevelRewardPickSpell")
						f.call(f))
			fila.add_child(b)
			lista.add_child(fila)
	rellenar.call(rellenar)
	var volver := Button.new()
	volver.text = "Volver"
	volver.custom_minimum_size = Vector2(0, 70)
	volver.add_theme_font_size_override("font_size", 28)
	volver.pressed.connect(func():
		Sonido.efecto("SE_UIClick")
		capa.queue_free()
		_refrescar())
	v.add_child(volver)

## 2.1.20: panel de entrenamiento de un personaje. Las carencias cuestan menos y tienen más niveles.
func _entrenar(p: Dictionary) -> void:
	var id := int(p.id)
	var capa := ColorRect.new()
	capa.color = Color(0.02, 0.01, 0.05, 0.97)
	capa.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	capa.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(capa)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for k in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + k, 18)
	capa.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	m.add_child(v)
	var cab := HBoxContainer.new()
	v.add_child(cab)
	var t := _lbl("Entrenar: " + str(p.nombre), 30, Color(0.95, 0.8, 1.0))
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(t)
	var dia := _lbl("", 26, Color(0.55, 0.9, 1.0))
	dia.autowrap_mode = TextServer.AUTOWRAP_OFF
	cab.add_child(dia)
	v.add_child(_lbl("Mejoras permanentes de este personaje. Las marcadas como carencia son más baratas y llegan a nivel 8. Los críticos cuestan el doble. Al tope, la esencia abisal ✦ (solo en ★★★★, ★★★★★ o mapas 9 a 12) sube 2 niveles más.", 15, Color(0.8, 0.78, 0.9)))
	var sc := ScrollContainer.new()
	preload("res://scripts/ui/arrastre.gd").activar(sc)
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var lista := VBoxContainer.new()
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista.add_theme_constant_override("separation", 8)
	sc.add_child(lista)
	var rellenar := func(f: Callable) -> void:
		dia.text = "◆ %d   ✦ %d" % [int(Datos.progreso.diamantes), Datos.esencia()]
		for c in lista.get_children():
			c.queue_free()
		var car := Datos.carencias(id)
		for e in Datos.ENTRENO:
			var cl := str(e.clave)
			var nv := Datos.entreno_nivel(id, cl)
			var tope := Datos.entreno_tope(id, cl)
			var fila := HBoxContainer.new()
			fila.add_theme_constant_override("separation", 8)
			var txt := "%s %s · Nv.%d/%d" % [str(e.nombre), str(e.fmt) % str(snappedf(float(e.cant) * maxi(nv, 1), 0.1)), nv, tope]
			if nv > tope:
				txt += " ✦+%d" % (nv - tope)
			if nv == 0:
				txt = "%s (%s por nivel) · Nv.0/%d" % [str(e.nombre), str(e.fmt) % str(e.cant), tope]
			var l := _lbl(txt + ("\nCARENCIA" if cl in car else ""), 17, Color(1.0, 0.7, 0.45) if cl in car else Color(0.9, 0.9, 1.0))
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			fila.add_child(l)
			var b := Button.new()
			b.custom_minimum_size = Vector2(190, 56)
			b.add_theme_font_size_override("font_size", 19)
			if nv >= tope + Datos.niveles_abisales(cl):
				b.text = "Máximo"
				b.disabled = true
			elif nv >= tope:   # 2.1.22: niveles abisales con esencia
				var ca := Datos.abisal_coste(id, cl)
				b.text = "Abisal %d ✦" % ca
				b.disabled = Datos.esencia() < ca
				b.pressed.connect(func():
					if Datos.entrenar_abisal(id, cl):
						Sonido.efecto("SE_UILevelRewardPickSpell")
						f.call(f))
			else:
				var coste := Datos.entreno_coste(id, cl)
				b.text = "Mejorar %d ◆" % coste
				b.disabled = int(Datos.progreso.diamantes) < coste
				b.pressed.connect(func():
					if Datos.entrenar(id, cl):
						Sonido.efecto("SE_UILevelRewardPickSpell")
						f.call(f))
			fila.add_child(b)
			lista.add_child(fila)
		# 2.1.23: pasivas exclusivas abisales (una vez por personaje, con esencia)
		var tit := _lbl("Pasivas abisales ✦" + ("  ·  ¡aura abisal desbloqueada!" if Datos.abisal_completo(id) else "  ·  con las tres: aura abisal"), 20, Color(0.8, 0.6, 1.0))
		tit.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		lista.add_child(tit)
		for k in Datos.PASIVAS_ABISALES:
			var pa: Dictionary = Datos.PASIVAS_ABISALES[k]
			var fila2 := HBoxContainer.new()
			fila2.add_theme_constant_override("separation", 8)
			var l2 := _lbl("%s\n%s" % [str(pa.nombre), str(pa.desc)], 16, Color(0.85, 0.75, 1.0))
			l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			l2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			fila2.add_child(l2)
			var b2 := Button.new()
			b2.custom_minimum_size = Vector2(190, 56)
			b2.add_theme_font_size_override("font_size", 19)
			var kk: String = k
			if Datos.tiene_abisal(id, k):
				b2.text = "Tienes"
				b2.disabled = true
			else:
				b2.text = "Comprar %d ✦" % int(pa.coste)
				b2.disabled = Datos.esencia() < int(pa.coste)
				b2.pressed.connect(func():
					if Datos.comprar_pasiva_abisal(id, kk):
						Sonido.efecto("SE_UILevelRewardPickSpell")
						f.call(f))
			fila2.add_child(b2)
			lista.add_child(fila2)
	rellenar.call(rellenar)
	var volver := Button.new()
	volver.text = "Volver"
	volver.custom_minimum_size = Vector2(0, 70)
	volver.add_theme_font_size_override("font_size", 28)
	volver.pressed.connect(func():
		Sonido.efecto("SE_UIClick")
		capa.queue_free()
		_refrescar())
	v.add_child(volver)

## 2.1.14: lo que cambia al pasar del nivel nv al nv+1: la varita inicial (con sus estadísticas) y los valores de la reliquia
func _siguiente_nivel(p: Dictionary, nv: int) -> String:
	var D := preload("res://scripts/ui/detalle.gd")
	var partes: Array = []
	var vids: Array = p.varitas
	if not vids.is_empty():
		var va := int(vids[mini(nv, vids.size()) - 1])
		var vb := int(vids[mini(nv + 1, vids.size()) - 1])
		if va != vb and Datos.varitas.has(va) and Datos.varitas.has(vb):
			var wa: Dictionary = Datos.varitas[va]
			var wb: Dictionary = Datos.varitas[vb]
			var lineas: Array = []
			if str(wa.nombre) != str(wb.nombre):
				lineas.append("Varita: %s → %s" % [str(wa.nombre), str(wb.nombre)])
			var cmp: String = D.comparar_varitas(wa, wb)
			if cmp != "Mismas estadísticas":
				lineas.append(cmp)
			var ca := _contar(D.hechizos_de_inicio(wa, Datos.hechizos))
			var cb := _contar(D.hechizos_de_inicio(wb, Datos.hechizos))
			if ca != cb:
				var l: Array = []
				for k in cb:
					var x := int(cb[k])
					var y := int(ca.get(k, 0))
					l.append("%s ×%d" % [k, x] + (" (antes ×%d)" % y if y != x else ""))
				lineas.append("Empieza con: " + ", ".join(l))
			var t := "\n".join(lineas)
			if t != "":
				partes.append(t)
	var rid := int(p.reliquia)
	if rid > 0 and Datos.reliquias.has(rid):
		var r: Dictionary = Datos.reliquias[rid]
		var la := mini(nv, int(r.max))
		var lb := mini(nv + 1, int(r.max))
		if la != lb and D.reliquia_cambia(r, la, lb):
			partes.append("%s: %s" % [str(r.nombre), D.reliquia_subida(r, la, lb)])
	if partes.is_empty():
		return "Al subir a nivel %d: sin cambios en varita ni reliquia." % (nv + 1)
	return "Al subir a nivel %d:\n%s" % [nv + 1, "\n".join(partes)]

static func _contar(l: Array) -> Dictionary:
	var r := {}
	for x in l:
		r[x] = int(r.get(x, 0)) + 1
	return r
