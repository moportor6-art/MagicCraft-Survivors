extends Control
## Tienda del mercader (0.6): comprar hechizos, reliquias, pociones y ranuras con el oro de la partida;
## vender y reciclar hechizos de la bolsa y varitas guardadas. Sin class_name (se carga con preload).

signal cerrado

var partida: Node
var evento: Node
var _items: Array = []         # {tipo, id, precio, vendido}
var _pestana := "comprar"
var _lista: GridContainer
var _oro: Label
var _renovar: Button
var _renovaciones := 0
var _vertical := false
var solo_vender := false
var solo_pociones := false

## 2.1.20: pasivas del mercader. Cubren las carencias de maná y recarga; se compran con oro, suben de precio
## con cada compra y se guardan como bendiciones de la partida (contador en bendiciones["tienda_<clave>"]).
const PASIVAS := [
	{"clave": "pm_regen", "cant": 3.0, "tope": 8, "precio": 18, "nombre": "Flujo arcano", "desc": "Regeneración de PM +3/s en todas tus varitas.", "rel": 23},
	{"clave": "pm_regen_pct", "cant": 15.0, "tope": 6, "precio": 22, "nombre": "Fuente de maná", "desc": "Regeneración de PM +15 %.", "pocion": 17},
	{"clave": "pm", "cant": 15.0, "tope": 8, "precio": 15, "nombre": "Reserva arcana", "desc": "PM máximos +15 en todas tus varitas.", "rel": 22},
	{"clave": "recarga_pct", "cant": 8.0, "tope": 5, "precio": 25, "nombre": "Reloj de arena", "desc": "Recarga de las varitas −8 % (máx. −40 %).", "rel": 4},
	{"clave": "coste_pm_pct", "cant": 8.0, "tope": 5, "precio": 25, "nombre": "Canalización eficiente", "desc": "Coste de maná de los hechizos −8 % (máx. −40 %).", "pocion": 19},
	{"clave": "enfriamiento", "cant": 10.0, "tope": 5, "precio": 20, "nombre": "Mente serena", "desc": "Las habilidades del personaje se recargan un 10 % más rápido.", "rel": 76},
	{"clave": "vida", "cant": 10.0, "tope": 6, "precio": 15, "nombre": "Vigor", "desc": "PS máximos +10.", "rel": 1},
	{"clave": "regen_vida", "cant": 0.5, "tope": 6, "precio": 20, "nombre": "Savia", "desc": "Regeneras 0,5 PS por segundo.", "rel": 3},   # 2.1.24
	# 2.1.25
	{"clave": "duracion_proy", "cant": 10.0, "tope": 5, "precio": 18, "nombre": "Persistencia", "desc": "Los proyectiles duran un 10 % más.", "pocion": 17},
	{"clave": "duracion_inv", "cant": 12.0, "tope": 5, "precio": 18, "nombre": "Vínculo duradero", "desc": "Las invocaciones duran un 12 % más.", "rel": 22},
	{"clave": "cantidad_extra", "cant": 1.0, "tope": 2, "precio": 90, "nombre": "Multicanalización", "desc": "+1 proyectil en cada hechizo (no en invocaciones). Cara: solo 2 compras.", "rel": 4},
	# 2.1.26
	{"clave": "armadura", "cant": 4.0, "tope": 5, "precio": 20, "nombre": "Piel de roble", "desc": "Recibes un 4 % menos de daño.", "rel": 1},
	{"clave": "esquiva", "cant": 3.0, "tope": 4, "precio": 35, "nombre": "Paso etéreo", "desc": "+3 % de esquivar un golpe.", "rel": 76},
	{"clave": "vampiro", "cant": 4.0, "tope": 4, "precio": 35, "nombre": "Sed de sangre", "desc": "+4 % de curarte 2 PS al matar.", "rel": 3},
	{"clave": "vel_proy", "cant": 10.0, "tope": 4, "precio": 15, "nombre": "Viento de cola", "desc": "Los proyectiles van un 10 % más rápido.", "pocion": 17},
	{"clave": "empuje", "cant": 15.0, "tope": 4, "precio": 15, "nombre": "Golpe firme", "desc": "Empujas un 15 % más a los enemigos.", "rel": 4},
	{"clave": "pm_muerte", "cant": 1.0, "tope": 5, "precio": 18, "nombre": "Cosecha arcana", "desc": "+1 PM en todas tus varitas por cada baja.", "rel": 22},
	{"clave": "iman", "cant": 20.0, "tope": 5, "precio": 12, "nombre": "Imán", "desc": "Recoges gemas y monedas desde un 20 % más lejos.", "rel": 23},
	{"clave": "exp_pct", "cant": 8.0, "tope": 5, "precio": 18, "nombre": "Sabiduría", "desc": "+8 % de experiencia por gema.", "pocion": 19},
	{"clave": "monedas", "cant": 20.0, "tope": 5, "precio": 15, "nombre": "Bolsa de la suerte", "desc": "+20 % de probabilidad de que caiga oro.", "rel": 22},
]

static func pasiva_compras(partida: Node, i: int) -> int:
	return int(partida.bendiciones.get("tienda_" + str(PASIVAS[i].clave), 0.0))

static func pasiva_precio(partida: Node, i: int) -> int:
	return int(round(float(PASIVAS[i].precio) * (1.0 + 0.5 * pasiva_compras(partida, i))))

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var vp := get_viewport().get_visible_rect().size
	_vertical = vp.y > vp.x
	var fondo := ColorRect.new()
	fondo.color = Color(0.03, 0.01, 0.07, 0.82)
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
	cab.add_theme_constant_override("separation", 12)
	v.add_child(cab)
	var retrato := TextureRect.new()
	retrato.texture = Datos.tex("res://assets/npc/mercader.png")
	retrato.custom_minimum_size = Vector2(90, 90)
	retrato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	retrato.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cab.add_child(retrato)
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(tv)
	tv.add_child(_lbl("Mercader", 34, Color(1.0, 0.85, 0.45)))
	tv.add_child(_lbl("«Todo tiene un precio, joven mago.»", 16, Color(0.8, 0.78, 0.9)))
	_oro = _lbl("", 26, Color(1.0, 0.9, 0.4))
	_oro.autowrap_mode = TextServer.AUTOWRAP_OFF
	cab.add_child(_oro)
	var pest := HBoxContainer.new()
	pest.add_theme_constant_override("separation", 8)
	v.add_child(pest)
	for p in [["comprar", "Comprar"], ["vender", "Vender y reciclar"]]:
		var b := Button.new()
		b.text = p[1]
		b.custom_minimum_size = Vector2(220, 52)
		b.add_theme_font_size_override("font_size", 20)
		var clave: String = p[0]
		b.pressed.connect(func():
			Sonido.efecto("SE_UIClick")
			_pestana = clave
			_refrescar())
		pest.add_child(b)
	var sc := ScrollContainer.new()
	preload("res://scripts/ui/arrastre.gd").activar(sc)
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	_lista = GridContainer.new()
	_lista.columns = 2 if _vertical else 4
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.add_theme_constant_override("h_separation", 10)
	_lista.add_theme_constant_override("v_separation", 10)
	sc.add_child(_lista)
	var pie := HBoxContainer.new()
	pie.add_theme_constant_override("separation", 10)
	v.add_child(pie)
	_renovar = Button.new()
	_renovar.custom_minimum_size = Vector2(260, 64)
	_renovar.add_theme_font_size_override("font_size", 20)
	_renovar.pressed.connect(_renovar_tienda)
	pie.add_child(_renovar)
	var salir := Button.new()
	salir.text = "Salir"
	salir.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	salir.custom_minimum_size = Vector2(0, 64)
	salir.add_theme_font_size_override("font_size", 26)
	salir.pressed.connect(func():
		Sonido.efecto("SE_UIClick")
		cerrado.emit()
		queue_free())
	pie.add_child(salir)
	salir.call_deferred("grab_focus")
	# el surtido se guarda en el mercader: al volver a entrar sigue igual
	if is_instance_valid(evento) and evento.has_meta("surtido"):
		_items = evento.get_meta("surtido")
		_renovaciones = int(evento.get_meta("renovaciones", 0))
	else:
		_generar()
	Sonido.efecto("SE_RewardShow", -8)
	if solo_vender:
		_pestana = "vender"
	_refrescar()

func _lbl(t: String, tam: int, c: Color = Color.WHITE) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", c)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.1))
	l.add_theme_constant_override("outline_size", 6)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

func _generar() -> void:
	_items.clear()
	if solo_pociones:
		for i in 5:
			var pp: int = partida._pocion_al_azar()
			_items.append({"tipo": "pocion", "id": pp, "precio": int(Datos.pociones[pp].precio), "vendido": false})
		_guardar()
		return
	var nivel_max := 1 if partida.minuto() < 7.0 else (2 if partida.minuto() < 17.0 else 3)
	var usados := {}
	for i in 3:
		var id: int = partida.hechizo_al_azar(randi_range(1, nivel_max))
		if usados.has(id):
			id = partida.hechizo_al_azar(randi_range(1, nivel_max))
		usados[id] = true
		var h: Dictionary = Datos.hechizos[id]
		var pr := int(h.get("priceCoin", 0))
		if pr <= 0:
			pr = 6 * int(h.level)
		_items.append({"tipo": "hechizo", "id": id, "precio": pr})
	var rels: Array = []
	for r in Datos.reliquias:
		if int(partida.reliquias.get(r, 0)) < int(Datos.reliquias[r].max) and not bool(Datos.reliquias[r].get("personaje", false)) and not Datos.desafios.get("sin_reliquias", false) and not Datos.reliquia_bloqueada(int(r)) and not bool(Datos.reliquias[r].get("arpon", false)):
			rels.append(r)
	rels.shuffle()
	for r in rels.slice(0, 2):
		_items.append({"tipo": "reliquia", "id": r, "precio": int(Datos.reliquias[r].get("precio", 15))})
	for i in 2:
		var pid: int = partida._pocion_al_azar()
		_items.append({"tipo": "pocion", "id": pid, "precio": int(Datos.pociones[pid].precio)})
	_items.append({"tipo": "ranura", "id": 0, "precio": 30 + 15 * int(partida.get_meta("ranuras_tienda", 0))})
	var pas: Array = []
	for i in PASIVAS.size():
		if pasiva_compras(partida, i) < int(PASIVAS[i].tope):
			pas.append(i)
	pas.shuffle()
	for i in pas.slice(0, 3):
		_items.append({"tipo": "pasiva", "id": i, "precio": pasiva_precio(partida, i)})
	for i in int(partida.rel.get("tienda_menos", 0.0)):
		if _items.size() > 2:
			_items.remove_at(randi() % _items.size())
	if not partida.maldiciones.is_empty():
		_items.append({"tipo": "purificar", "id": 0, "precio": 25})
	var mult := 0.7 if partida.descuento else 1.0
	partida.descuento = false
	for it in _items:
		it.precio = maxi(1, int(round(float(it.precio) * mult)))
		it["vendido"] = false
	if partida.rel.has("marca"):
		_items[randi() % _items.size()].precio = 0
	_guardar()

func _guardar() -> void:
	if is_instance_valid(evento):   # 2.1.4: el mercader puede haberse ido (cambio de piso) con la tienda abierta
		evento.set_meta("surtido", _items)
		evento.set_meta("renovaciones", _renovaciones)

func _coste_renovar() -> int:
	if _renovaciones < Datos.lab("tienda"):
		return 0
	return 3 + 2 * (_renovaciones - Datos.lab("tienda"))

func _renovar_tienda() -> void:
	if partida.oro < _coste_renovar():
		return
	partida.oro -= _coste_renovar()
	_renovaciones += 1
	Sonido.efecto("SE_StoreRefresh")
	_generar()
	_refrescar()

func _refrescar() -> void:
	_oro.text = "● %d" % partida.oro
	_renovar.text = "Renovar surtido (%d ●)" % _coste_renovar()
	_renovar.visible = _pestana == "comprar" and not solo_vender
	_renovar.disabled = partida.oro < _coste_renovar()
	for c in _lista.get_children():
		c.queue_free()
	if _pestana == "comprar":
		for it in _items:
			_lista.add_child(_tarjeta_compra(it))
	else:
		if partida.bolsa.is_empty() and partida.varitas_guardadas.is_empty():
			_lista.add_child(_lbl("La bolsa está vacía. Aquí puedes vender o reciclar los hechizos de la bolsa y las varitas guardadas.", 18))
		for i in partida.bolsa.size():
			_lista.add_child(_tarjeta_venta_hechizo(i))
		for i in partida.varitas_guardadas.size():
			_lista.add_child(_tarjeta_venta_varita(i))

const Detalle := preload("res://scripts/ui/detalle.gd")

func _info(it: Dictionary) -> Dictionary:
	match str(it.tipo):
		"hechizo":
			var h: Dictionary = Datos.hechizos[int(it.id)]
			var dh := Datos.texto_con_valores(str(h.desc), h)
			if str(h.tipo) in ["proyectil", "invocacion"]:
				dh = ("Daño %d · Maná %d" % [int(h.damage), int(h.mpCost)]) + ("\n" + dh if dh != "" else "")
			return {"nombre": "%s %s" % [h.nombre, "★".repeat(int(h.level))], "desc": dh, "icono": Datos.icono_hechizo(int(it.id)), "color": Color(0.75, 0.5, 1.0)}
		"reliquia":
			var r: Dictionary = Datos.reliquias[int(it.id)]
			var lv := int(partida.reliquias.get(int(it.id), 0)) + 1
			var dr := Detalle.reliquia_subida(r, lv - 1, lv) if lv > 1 else Datos.texto_con_valores(str(r.desc), r, lv)
			return {"nombre": str(r.nombre) + (" Nv.%d → Nv.%d" % [lv - 1, lv] if lv > 1 else ""), "desc": dr, "icono": Datos.icono_reliquia(int(it.id)), "color": Color(1.0, 0.55, 0.45)}
		"pocion":
			var p: Dictionary = Datos.pociones[int(it.id)]
			return {"nombre": str(p.nombre), "desc": Datos.texto_con_valores(str(p.desc), p), "icono": Datos.icono_pocion(int(it.id)), "color": Color(1.0, 0.45, 0.75)}
	if str(it.tipo) == "pasiva":
		var ps: Dictionary = PASIVAS[int(it.id)]
		var nv := pasiva_compras(partida, int(it.id))
		var ico: Texture2D = Datos.icono_reliquia(int(ps.rel)) if ps.has("rel") else Datos.icono_pocion(int(ps.pocion))
		return {"nombre": "%s Nv.%d/%d" % [ps.nombre, nv + (0 if bool(it.get("vendido", false)) else 1), int(ps.tope)], "desc": "Pasiva de la partida.\n" + str(ps.desc), "icono": ico, "color": Color(0.45, 0.75, 1.0)}
	if str(it.tipo) == "purificar":
		var ultima: int = partida.maldiciones.keys()[partida.maldiciones.size() - 1] if not partida.maldiciones.is_empty() else 0
		return {"nombre": "Purificar maldición", "desc": ("Quita: " + str(Datos.maldiciones[ultima].nombre)) if ultima else "No tienes maldiciones.", "icono": Datos.icono_maldicion(ultima) if ultima else Datos.tex("res://assets/fx/glow1.png"), "color": Color(0.6, 1.0, 0.85)}
	return {"nombre": "Ranura extra", "desc": "Todas tus varitas ganan +1 ranura.", "icono": Datos.tex("res://assets/iconos/varitas/1.png"), "color": Color(0.9, 0.9, 0.9)}

func _caja(info: Dictionary) -> Array:
	var p := PanelContainer.new()
	var st := Datos.caja("UISpellRewardBG_Common", 30, 14, Color(1, 1, 1).lerp(info.color, 0.35))
	p.add_theme_stylebox_override("panel", st)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.custom_minimum_size = Vector2(0, 210)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	p.add_child(v)
	var h := HBoxContainer.new()
	v.add_child(h)
	var ic := TextureRect.new()
	ic.texture = info.icono
	ic.custom_minimum_size = Vector2(56, 56)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	h.add_child(ic)
	var n := _lbl(str(info.nombre), 18, info.color)
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(n)
	var d := _lbl(str(info.desc), 14, Color(0.85, 0.82, 0.9))
	d.size_flags_vertical = Control.SIZE_EXPAND_FILL
	d.custom_minimum_size = Vector2(160, 0)
	v.add_child(d)
	return [p, v]

func _tarjeta_compra(it: Dictionary) -> Control:
	var c := _caja(_info(it))
	var b := Button.new()
	b.custom_minimum_size = Vector2(0, 48)
	b.add_theme_font_size_override("font_size", 20)
	if bool(it.vendido):
		b.text = "Vendido"
		b.disabled = true
	else:
		b.text = "Gratis" if int(it.precio) == 0 else "Comprar  %d ●" % int(it.precio)
		b.disabled = partida.oro < int(it.precio) and not partida.rel.has("pagare")
		if partida.oro < int(it.precio) and partida.rel.has("pagare"):
			b.text += " (Pagaré)"
		b.pressed.connect(func(): _comprar(it))
	c[1].add_child(b)
	return c[0]

func _comprar(it: Dictionary) -> void:
	if bool(it.vendido) or (partida.oro < int(it.precio) and not partida.rel.has("pagare")):
		return
	if partida.oro < int(it.precio):
		# Pagaré: pagas lo que tienes y recibes una maldición
		partida.oro = 0
		partida.ganar_maldicion()
	else:
		partida.oro -= int(it.precio)
	it.vendido = true
	Sonido.efecto("SE_UILevelRewardPickSpell")
	match str(it.tipo):
		"hechizo": partida.guardar_hechizo(int(it.id))
		"reliquia": partida.ganar_reliquia(int(it.id))
		"pocion": partida.dar_pocion(int(it.id))
		"purificar": partida.purificar()
		"pasiva":
			var ps: Dictionary = PASIVAS[int(it.id)]
			partida.bendiciones["tienda_" + str(ps.clave)] = float(pasiva_compras(partida, int(it.id)) + 1)
			partida.bendecir(str(ps.clave), float(ps.cant))
		"ranura":
			partida.set_meta("ranuras_tienda", int(partida.get_meta("ranuras_tienda", 0)) + 1)
			for v in partida.varitas:
				v.ranuras.append(0)
				v.bloqueadas.append(false)
			partida._recalcular_reliquias()
	_guardar()
	if _oro != null:   # 2.1.15: la tienda automática compra sin abrir la pantalla
		_refrescar()

## 2.1.15: carga el surtido del mercader (o lo genera) sin crear la pantalla
func preparar_surtido() -> Array:
	if is_instance_valid(evento) and evento.has_meta("surtido"):
		_items = evento.get_meta("surtido")
		_renovaciones = int(evento.get_meta("renovaciones", 0))
	else:
		_generar()
	return _items

func precio_venta(id: int) -> int:
	var h: Dictionary = Datos.hechizos[id]
	var pr := int(h.get("priceCoin", 0))
	if pr <= 0:
		pr = 6 * int(h.level)
	return maxi(1, pr / 2)

func _tarjeta_venta_hechizo(i: int) -> Control:
	var id: int = partida.bolsa[i]
	var c := _caja(_info({"tipo": "hechizo", "id": id}))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	c[1].add_child(h)
	var bv := Button.new()
	bv.text = "Vender +%d ●" % precio_venta(id)
	bv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bv.custom_minimum_size = Vector2(0, 46)
	bv.add_theme_font_size_override("font_size", 16)
	bv.pressed.connect(func():
		if i < partida.bolsa.size() and partida.bolsa[i] == id:
			partida.bolsa.remove_at(i)
			partida.oro += precio_venta(id)
			Sonido.efecto("SE_PickItem", -4)
			_refrescar())
	h.add_child(bv)
	var br := Button.new()
	var gratis: bool = partida.reciclajes < Datos.lab("reforja")
	br.text = "Reciclar gratis" if gratis else "Reciclar 2 ●"
	br.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	br.custom_minimum_size = Vector2(0, 46)
	br.add_theme_font_size_override("font_size", 16)
	br.disabled = partida.oro < 2 and not gratis
	br.pressed.connect(func():
		var g2: bool = partida.reciclajes < Datos.lab("reforja")
		if (partida.oro >= 2 or g2) and i < partida.bolsa.size() and partida.bolsa[i] == id:
			if g2:
				partida.reciclajes += 1
			else:
				partida.oro -= 2
			partida.bolsa[i] = partida.hechizo_al_azar(int(Datos.hechizos[id].level), id)
			Sonido.efecto("SE_UIClick")
			_refrescar())
	h.add_child(br)
	return c[0]

func _tarjeta_venta_varita(i: int) -> Control:
	var w = partida.varitas_guardadas[i]
	var c := _caja({"nombre": str(w.datos.get("nombre", "Varita")), "desc": "Varita guardada. Sus hechizos vuelven a la bolsa.", "icono": Datos.icono_varita(int(w.id)), "color": Color(0.5, 1.0, 0.6)})
	var b := Button.new()
	b.text = "Vender +10 ●"
	b.custom_minimum_size = Vector2(0, 46)
	b.add_theme_font_size_override("font_size", 18)
	b.pressed.connect(func():
		if i < partida.varitas_guardadas.size() and partida.varitas_guardadas[i] == w:
			for s in w.ranuras + w.secundarias:
				if int(s) != 0:
					partida.bolsa.append(int(s))
			partida.varitas_guardadas.remove_at(i)
			partida.oro += 10
			Sonido.efecto("SE_PickItem", -4)
			_refrescar())
	c[1].add_child(b)
	return c[0]
