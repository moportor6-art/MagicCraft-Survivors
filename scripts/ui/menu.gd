extends Control
## Menú de inicio.

func _ready() -> void:
	# 2.1.14: icono de la ventana en PC (en Android el del lanzador viene en la APK)
	if OS.get_name() != "Android" and DisplayServer.get_name() != "headless":
		var im := Datos.tex("res://assets/ui/icono.png")
		if im:
			DisplayServer.set_icon(im.get_image())
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fondo := TextureRect.new()
	fondo.texture = Datos.tex("res://assets/mapa/suelo0.png")
	fondo.stretch_mode = TextureRect.STRETCH_TILE
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.modulate = Color(0.45, 0.4, 0.55)
	add_child(fondo)
	var c := VBoxContainer.new()
	c.set_anchors_preset(Control.PRESET_CENTER)
	c.offset_left = -300; c.offset_right = 300; c.offset_top = -260; c.offset_bottom = 260
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	c.add_theme_constant_override("separation", 18)
	add_child(c)
	var ic := TextureRect.new()
	# 2.1.14: el icono del juego
	ic.texture = Datos.tex("res://assets/ui/icono.png")
	ic.custom_minimum_size = Vector2(150, 150)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	c.add_child(ic)
	var t := Label.new()
	t.text = "MagicCraft Survivors"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 52)
	t.add_theme_color_override("font_color", Color(0.95, 0.8, 1.0))
	t.add_theme_color_override("font_outline_color", Color(0.15, 0.03, 0.25))
	t.add_theme_constant_override("outline_size", 12)
	c.add_child(t)
	# 1.2: cabecera de temporada del original (Halloween, Navidad, primavera, verano)
	var tm := Datos.arte_temporada("menu")
	if tm:
		var bt := TextureRect.new()
		bt.texture = tm
		bt.custom_minimum_size = Vector2(0, 70)
		bt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		c.add_child(bt)
	var s := Label.new()
	s.text = "Tus varitas lanzan solas. Tú armas la cadena."
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s.add_theme_font_size_override("font_size", 20)
	c.add_child(s)
	var b := Button.new()
	b.text = "Jugar"
	b.custom_minimum_size = Vector2(0, 84)
	b.call_deferred("grab_focus")
	b.add_theme_font_size_override("font_size", 32)
	b.pressed.connect(func():
		Sonido.efecto("SE_UIClick")
		add_child(preload("res://scripts/ui/seleccion.gd").new()))
	c.add_child(b)
	if FileAccess.file_exists(Datos.ruta_partida()):
		var bc := Button.new()
		var dd: Variant = JSON.parse_string(FileAccess.open(Datos.ruta_partida(), FileAccess.READ).get_as_text())
		if dd is Dictionary:
			var tt := int(dd.get("tiempo", 0))
			bc.text = "Continuar partida (mapa %d · %02d:%02d · Nv.%d)" % [int(dd.get("mapa", 1)), tt / 60, tt % 60, int(dd.get("nivel", 1))]
			if dd.get("sin_fin") is Dictionary and not (dd.sin_fin as Dictionary).is_empty():
				bc.text = "Continuar Sin Fin (oleada %d · %02d:%02d · Nv.%d)" % [int(dd.sin_fin.get("oleada", 1)), tt / 60, tt % 60, int(dd.get("nivel", 1))]
			if dd.get("clasico") is Dictionary and not (dd.clasico as Dictionary).is_empty():
				bc.text = "Continuar modo clásico (piso %d/10 · %02d:%02d · Nv.%d)" % [int(dd.get("mapa", 1)), tt / 60, tt % 60, int(dd.get("nivel", 1))]
			if dd.get("mundo") is Dictionary and not (dd.mundo as Dictionary).is_empty():
				bc.text = "Continuar Mundo completo (piso %d/10 · %02d:%02d · Nv.%d)" % [int(dd.get("mapa", 1)), tt / 60, tt % 60, int(dd.get("nivel", 1))]
			bc.custom_minimum_size = Vector2(0, 70)
			bc.add_theme_font_size_override("font_size", 22)
			bc.pressed.connect(func():
				Sonido.efecto("SE_UIClick")
				Datos.mapa_id = int(dd.mapa)
				Datos.estrellas = int(dd.estrellas)
				Datos.personaje_id = int(dd.personaje)
				Datos.desafios = dd.get("desafios", {})
				Datos.modo = str(dd.get("modo", "normal"))
				Datos.sin_fin = dd.get("sin_fin") is Dictionary and not (dd.sin_fin as Dictionary).is_empty()
				Datos.mundo = dd.get("mundo") is Dictionary and not (dd.mundo as Dictionary).is_empty()
				Datos.clasico = dd.get("clasico") is Dictionary and not (dd.clasico as Dictionary).is_empty()
				Datos.partida_a_cargar = dd
				DirAccess.remove_absolute(Datos.ruta_partida())
				get_tree().change_scene_to_file("res://escenas/partida.tscn"))
			c.add_child(bc)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 8)
	c.add_child(fila)
	var fila2 := HBoxContainer.new()
	fila2.add_theme_constant_override("separation", 8)
	for par in [["Personajes", "res://scripts/ui/personajes.gd", fila], ["Aspectos", "res://scripts/ui/aspectos.gd", fila], ["Grimorio y logros", "res://scripts/ui/grimorio.gd", fila], ["Historia", "res://scripts/ui/historia.gd", fila2], ["Nimiao", "res://scripts/ui/chica.gd", fila2], ["Laboratorio", "res://scripts/ui/laboratorio.gd", fila2]]:
		var bx := Button.new()
		bx.text = par[0]
		bx.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bx.custom_minimum_size = Vector2(0, 64)
		bx.add_theme_font_size_override("font_size", 22)
		var ruta: String = par[1]
		bx.pressed.connect(func():
			Sonido.efecto("SE_UIClick")
			var pant: Control = load(ruta).new()
			add_child(pant)
			pant.cerrado.connect(_refrescar_dia))
		(par[2] as HBoxContainer).add_child(bx)
	c.add_child(fila2)
	_dia = Label.new()
	_dia.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dia.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # 2.1.6: con un personaje de nombre largo estiraba el menú
	_dia.add_theme_font_size_override("font_size", 20)
	_dia.add_theme_color_override("font_color", Color(0.55, 0.9, 1.0))
	c.add_child(_dia)
	_refrescar_dia()
	# 1.1: al volver de la primera partida, la cinemática del campamento
	if int(float((Datos.progreso.get("stats", {}) as Dictionary).get("partidas", 0))) >= 1 and not Datos.cine_visto("campamento") \
			and str(Opciones.v.get("cinematicas", "primera")) != "nunca" and DisplayServer.get_name() != "headless":
		var cc: Dictionary = Datos.cinematica("campamento")
		if not cc.is_empty():
			var cv: Control = load("res://scripts/ui/cinematica.gd").new()
			cv.datos = cc
			add_child.call_deferred(cv)
	# 2.1.18.2: Opciones y, al lado, el actualizador de un solo botón (busca, descarga y pide reiniciar)
	var fila3 := HBoxContainer.new()
	fila3.add_theme_constant_override("separation", 8)
	c.add_child(fila3)
	var bo := Button.new()
	bo.text = "Opciones"
	bo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bo.custom_minimum_size = Vector2(0, 64)
	bo.add_theme_font_size_override("font_size", 26)
	bo.pressed.connect(func():
		Sonido.efecto("SE_UIClick")
		abrir_opciones(false))
	fila3.add_child(bo)
	bt_actualizar = Button.new()
	bt_actualizar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bt_actualizar.custom_minimum_size = Vector2(0, 64)
	bt_actualizar.add_theme_font_size_override("font_size", 22)
	bt_actualizar.pressed.connect(_pulsar_actualizar)
	fila3.add_child(bt_actualizar)
	var C = Datos.capas
	C.estado.connect(_act_estado)
	C.resultado.connect(_act_resultado)
	C.progreso.connect(_act_progreso)
	_act_resultado(C.evaluar(C.manifiesto) if not C.manifiesto.is_empty() else "")
	_aviso = Button.new()
	_aviso.visible = false
	_aviso.custom_minimum_size = Vector2(0, 58)
	_aviso.add_theme_font_size_override("font_size", 20)
	_aviso.add_theme_color_override("font_color", Color(1, 0.9, 0.45))
	_aviso.pressed.connect(func(): abrir_opciones(true))
	c.add_child(_aviso)
	var v := Label.new()
	v.text = "v%s · fangame sin fines de lucro de Magicraft (Wave Game / bilibili)" % Actualizador.version_actual
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_theme_font_size_override("font_size", 14)
	v.modulate = Color(1, 1, 1, 0.7)
	c.add_child(v)
	Sonido.musica("BGM_MainMenu")
	Sonido.ambiente("")
	Actualizador.confirmar_arranque()
	Datos.capas.confirmar_arranque()
	if Actualizador.aviso_arranque != "":
		_mostrar_aviso(Actualizador.aviso_arranque)
	if bool(Opciones.v.buscar_al_iniciar) and C.manifiesto.is_empty() and not C.ocupado():
		C.buscar()

var _aviso: Button
var bt_actualizar: Button
var act_estado := ""        # "" | buscando | al_dia | disponible | descargando | apk | listo_reinicio | error
var _act_auto := false      # al pulsar "Actualizar" se descarga sola si hay versión nueva
var _dia: Label

func _refrescar_dia() -> void:
	Datos.revisar_desbloqueos()
	_dia.text = "◆ %d diamantes · %d núcleos · %s (Nv.%d)" % [int(Datos.progreso.diamantes), int(Datos.progreso.get("nucleos", 0)), str(Datos.personaje().get("nombre", "")), Datos.nivel_pj(Datos.personaje_id)]

func _mostrar_aviso(t: String) -> void:
	_aviso.text = t
	_aviso.visible = true

## 2.1.18.2: actualizador de un solo botón en el menú. Un toque busca; si hay versión nueva la descarga sola;
## si hace falta reiniciar, el mismo botón reinicia. Lo de Opciones → Actualizador sigue igual.
func _pulsar_actualizar() -> void:
	var C = Datos.capas
	if C.ocupado():
		return
	Sonido.efecto("SE_UIClick")
	match act_estado:
		"disponible":
			_act_poner("descargando", "Descargando...")
			C.descargar()
		"apk":
			Actualizador.abrir_descarga_completa()
		"listo_reinicio":
			C.reiniciar()
		_:
			_act_auto = true
			_act_poner("buscando", "Buscando...")
			C.buscar()

func _act_poner(estado: String, texto: String) -> void:
	act_estado = estado
	bt_actualizar.text = texto
	var destacar := estado in ["disponible", "apk", "listo_reinicio"]
	bt_actualizar.add_theme_color_override("font_color", Color(1, 0.88, 0.4) if destacar else Color(1, 1, 1))
	bt_actualizar.add_theme_color_override("font_hover_color", Color(1, 0.95, 0.6) if destacar else Color(1, 1, 1))

func _act_estado(t: String) -> void:
	if t.begins_with("Buscando") and act_estado != "buscando":
		_act_poner("buscando", "Buscando...")

func _act_resultado(tipo: String) -> void:
	var C = Datos.capas
	match tipo:
		"disponible":
			if _act_auto:
				_act_auto = false
				_act_poner("descargando", "Descargando...")
				C.descargar()
			else:
				_act_poner("disponible", "Actualizar a %s (%s)" % [C.manifiesto.get("version", "?"), Actualizador.tam_texto(C.tam_plan)])
		"apk":
			_act_poner("apk", "Descargar APK %s" % C.manifiesto.get("version", "?"))
		"al_dia":
			_act_poner("al_dia", "Al día (v%s)" % Actualizador.version_actual)
		"listo_reinicio":
			_act_poner("listo_reinicio", "Cerrar para aplicar" if Actualizador.es_android() else "Reiniciar para aplicar")
		"listo_caliente":
			_act_poner("al_dia", "Aplicando...")
		"error":
			_act_poner("error", "Sin conexión: reintentar")
		_:
			_act_poner("", "Actualizar")
	_act_auto = _act_auto and tipo == ""

func _act_progreso(rec: int, total: int) -> void:
	if total > 0 and act_estado == "descargando":
		bt_actualizar.text = "Descargando %d %%" % int(100.0 * rec / total)

func _exit_tree() -> void:
	var C = Datos.capas
	for par in [[C.estado, _act_estado], [C.resultado, _act_resultado], [C.progreso, _act_progreso]]:
		if par[0].is_connected(par[1]):
			par[0].disconnect(par[1])

func abrir_opciones(actualizador: bool) -> void:
	var o := preload("res://scripts/ui/opciones_ui.gd").new()
	o.set_meta("abrir_actualizador", actualizador)
	add_child(o)
