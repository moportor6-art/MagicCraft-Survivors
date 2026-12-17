extends Control
## Ventana de Opciones con pestañas: Gráficos, Sonido y Actualizador.

signal cerrada

var _lb_estado: Label
var _lb_version: Label
var _bt_descargar: Button
var _bt_completo: Button
var _bt_reiniciar: Button
var _barra: ProgressBar
var _panel: PanelContainer

## 2.1.2: la ventana cabe siempre en la pantalla (antes los textos largos la estiraban hacia la derecha en vertical).
## En vertical usa casi toda la altura.
func _ajustar() -> void:
	if not is_instance_valid(_panel):
		return
	var vp := get_viewport().get_visible_rect().size
	var ancho := minf(760.0, vp.x - 24.0)
	var alto := minf(maxf(600.0, vp.y * 0.85), vp.y - 40.0)
	_panel.offset_left = -ancho / 2; _panel.offset_right = ancho / 2
	_panel.offset_top = -alto / 2; _panel.offset_bottom = alto / 2

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	var fondo := ColorRect.new()
	fondo.color = Color(0.03, 0.02, 0.06, 0.78)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	var panel := PanelContainer.new()
	var st := Datos.caja("UIMenueConfirmBG", 40, 24)
	panel.add_theme_stylebox_override("panel", st)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.clip_contents = true
	add_child(panel)
	_panel = panel
	_ajustar()
	get_viewport().size_changed.connect(_ajustar)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)
	var cab := HBoxContainer.new()
	v.add_child(cab)
	var t := _texto("Opciones", 32)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(t)
	var cerrar := _boton("Cerrar", _cerrar)
	cerrar.custom_minimum_size = Vector2(140, 56)
	cab.add_child(cerrar)
	var tabs := TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tabs.add_theme_font_size_override("font_size", 22)
	tabs.clip_tabs = true
	v.add_child(tabs)
	tabs.add_child(_pestana_graficos())
	tabs.add_child(_pestana_mod_plus())
	tabs.add_child(_pestana_sonido())
	tabs.add_child(_pestana_guardado())
	tabs.add_child(_pestana_actualizador())
	if Opciones.es_pc():
		tabs.add_child(_pestana_pc())
	if Actualizador.aviso_arranque != "" or get_meta("abrir_actualizador", false):
		tabs.current_tab = tabs.get_node("Actualizador").get_index() if tabs.has_node("Actualizador") else 0

func _texto(s: String, t: int = 20) -> Label:
	var l := Label.new()
	l.text = s
	l.add_theme_font_size_override("font_size", t)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

func _boton(s: String, f: Callable) -> Button:
	var b := Button.new()
	b.text = s
	b.custom_minimum_size = Vector2(0, 58)
	b.add_theme_font_size_override("font_size", 22)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.pressed.connect(func():
		Sonido.efecto("SE_UIClick")
		f.call())
	return b

## Texto que baja de línea a la izquierda e interruptor a la derecha (un CheckButton con texto no se parte
## y estiraba la ventana fuera de la pantalla). Tocar el texto también cambia el interruptor.
func _check(s: String, clave: String) -> Control:
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 10)
	var l := _texto(s, 22)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.custom_minimum_size = Vector2(120, 0)
	l.mouse_filter = Control.MOUSE_FILTER_STOP
	fila.add_child(l)
	var c := CheckButton.new()
	c.button_pressed = bool(Opciones.v.get(clave, false))
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.toggled.connect(func(x): Opciones.poner(clave, x))
	fila.add_child(c)
	l.gui_input.connect(func(ev: InputEvent):
		if (ev is InputEventMouseButton or ev is InputEventScreenTouch) and not ev.pressed:
			c.button_pressed = not c.button_pressed)
	return fila

## Desplegable que no se estira con la opción más larga.
func _lista() -> OptionButton:
	var o := OptionButton.new()
	o.add_theme_font_size_override("font_size", 22)
	o.custom_minimum_size = Vector2(0, 54)
	o.fit_to_longest_item = false
	o.clip_text = true
	return o

func _caja(nombre: String) -> VBoxContainer:
	var sc := ScrollContainer.new()
	preload("res://scripts/ui/arrastre.gd").activar(sc)
	sc.name = nombre
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var c := VBoxContainer.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.add_theme_constant_override("separation", 12)
	sc.add_child(c)
	return c

func _pestana_graficos() -> Control:
	var c := _caja("Gráficos")
	c.add_child(_texto("Límite de FPS"))
	var fps := _lista()
	var valores := [0, 144, 120, 90, 60, 30]
	for x in valores:
		fps.add_item("Sin tope" if x == 0 else "%d FPS" % x)
	fps.selected = maxi(0, valores.find(int(Opciones.v.fps_max)))
	fps.item_selected.connect(func(i): Opciones.poner("fps_max", valores[i]))
	c.add_child(fps)
	c.add_child(_check("Números de daño", "numeros"))
	c.add_child(_check("Sangre y restos", "sangre"))
	c.add_child(_check("Apuntado manual: joystick derecho para apuntar (el izquierdo mueve)", "apuntado_manual"))
	c.add_child(_check("Vibración", "vibracion"))
	c.add_child(_check("Trampas en el mapa (telarañas, pinchos, pozos, lanzallamas, cintas)", "trampas"))
	c.add_child(_texto("Mando Bluetooth: stick izquierdo mueve, stick derecho apunta, Start pausa, Y abre las varitas, X cambia de varita, LB/RB beben las pociones 1 y 2, A acepta en los menús."))
	c.add_child(_texto("Cinemáticas de la historia (se pueden saltar con el botón Saltar o con B)"))
	var cine := _lista()
	var modos_cine := ["primera", "siempre", "nunca"]
	for x in ["Solo la primera vez", "Siempre", "Nunca"]:
		cine.add_item(x)
	cine.selected = maxi(0, modos_cine.find(str(Opciones.v.get("cinematicas", "primera"))))
	cine.item_selected.connect(func(i): Opciones.poner("cinematicas", modos_cine[i]))
	c.add_child(cine)
	c.add_child(_texto("Temporada (cofres, menú, pantalla de derrota y aspectos gratis de temporada)"))
	var temp := _lista()
	var temps := ["auto", "normal", "halloween", "navidad", "primavera", "verano"]
	for x in ["Según la fecha", "Normal", "Halloween", "Navidad", "Año Nuevo lunar / primavera", "Verano"]:
		temp.add_item(x)
	temp.selected = maxi(0, temps.find(str(Opciones.v.get("temporada", "auto"))))
	temp.item_selected.connect(func(i): Opciones.poner("temporada", temps[i]))
	c.add_child(temp)
	c.add_child(_check("Mostrar FPS y contadores", "mostrar_fps"))
	c.add_child(_texto("Máximo de proyectiles en pantalla"))
	var tope := _lista()
	var topes := [300, 600, 1000, 2000] + ([4000] if Opciones.es_pc() else [])
	for x in topes:
		tope.add_item("%d" % x)
	tope.selected = maxi(0, topes.find(int(Opciones.v.get("tope_proyectiles", 1000))))
	tope.item_selected.connect(func(i): Opciones.poner("tope_proyectiles", topes[i]))
	c.add_child(tope)
	return c.get_parent()

## 2.1: opciones de PC: pantalla, resolución, sincronía vertical, escala de la interfaz y ratón.
func _pestana_pc() -> Control:
	var c := _caja("PC")
	c.add_child(_texto("Pantalla"))
	var pm := _lista()
	var modos := ["ventana", "completa", "sin_bordes"]
	for x in ["En ventana", "Pantalla completa", "Ventana sin bordes"]:
		pm.add_item(x)
	pm.selected = maxi(0, modos.find(str(Opciones.v.get("pantalla", "ventana"))))
	pm.item_selected.connect(func(i): Opciones.poner("pantalla", modos[i]))
	c.add_child(pm)
	c.add_child(_texto("Resolución de la ventana"))
	var rs := _lista()
	for x in Opciones.RESOLUCIONES:
		rs.add_item(x)
	rs.selected = maxi(0, Opciones.RESOLUCIONES.find(str(Opciones.v.get("resolucion", "1600x900"))))
	rs.item_selected.connect(func(i): Opciones.poner("resolucion", Opciones.RESOLUCIONES[i]))
	c.add_child(rs)
	c.add_child(_check("Sincronía vertical (VSync)", "vsync"))
	c.add_child(_texto("Escala de la interfaz"))
	var es := HSlider.new()
	es.min_value = 0.6; es.max_value = 2.0; es.step = 0.05
	es.value = float(Opciones.v.get("escala_ui", 1.0))
	es.custom_minimum_size = Vector2(0, 44)
	es.value_changed.connect(func(x): Opciones.poner("escala_ui", x))
	c.add_child(es)
	c.add_child(_check("Apuntar con el ratón (las varitas siguen lanzando solas)", "apuntado_raton"))
	c.add_child(_check("Usar el ratón como dedo (joystick táctil, para portátiles con pantalla táctil)", "toque_raton"))
	c.add_child(_check("Mostrar los controles al empezar la partida", "ayuda_teclas"))
	c.add_child(_texto("Teclado: WASD o flechas para moverte, ratón para apuntar, rueda o Q para cambiar de varita, Tab o E para el editor de varitas, 1-3 para las pociones, Esc para pausar y F11 para la pantalla completa. El mando funciona igual que en el móvil."))
	return c.get_parent()


## 2.1.9: "Mod Plus": todo lo que se añadió al port (no está en el juego original) en un solo sitio.
func _pestana_mod_plus() -> Control:
	var c := _caja("Mod Plus")
	var intro := _texto("Mejoras añadidas al port que no están en el Magicraft original. Puedes cambiarlas o apagarlas aquí.", 18)
	intro.modulate = Color(0.75, 0.9, 1.0)
	c.add_child(intro)
	c.add_child(_titulo("Hechizos"))
	c.add_child(_texto("Estilo de los hechizos (proyectiles, impactos y explosiones)"))
	var est := _lista()
	var estilos := ["original", "remaster"]
	for x in ["Original: partículas del juego original", "Remaster: efectos hechos para el port"]:
		est.add_item(x)
	est.selected = maxi(0, estilos.find(str(Opciones.v.get("estilo_hechizos", "original"))))
	est.item_selected.connect(func(i): Opciones.poner("estilo_hechizos", estilos[i]))
	c.add_child(est)
	c.add_child(_texto("Calidad de las partículas"))
	var cal := _lista()
	var calidades := ["auto", "alta", "media", "baja"]
	for x in ["Automática (media en el móvil, alta en PC)", "Alta", "Media", "Baja (para móviles modestos)"]:
		cal.add_item(x)
	cal.selected = maxi(0, calidades.find(str(Opciones.v.get("calidad_particulas", "auto"))))
	cal.item_selected.connect(func(i): Opciones.poner("calidad_particulas", calidades[i]))
	c.add_child(cal)
	c.add_child(_texto("Tamaño de los hechizos en pantalla"))
	var tam := _lista()
	var tams := [0.0, 1.0, 1.25, 1.5, 1.8, 2.2]
	for x in ["Automático (más grandes en el móvil)", "Original (x1)", "x1,25", "x1,5", "x1,8", "x2,2"]:
		tam.add_item(x)
	tam.selected = maxi(0, tams.find(float(Opciones.v.get("tam_hechizos", 0.0))))
	tam.item_selected.connect(func(i): Opciones.poner("tam_hechizos", tams[i]))
	c.add_child(tam)
	c.add_child(_texto("Marca del enemigo al que apuntan las varitas"))
	var marca := _lista()
	var marcas := ["auto", "mira", "cara", "nada"]
	for x in ["Automática (mira en el móvil, nada en PC)", "Mira", "Carita del puntero (Aspectos)", "Ninguna"]:
		marca.add_item(x)
	marca.selected = maxi(0, marcas.find(str(Opciones.v.get("marca_objetivo", "auto"))))
	marca.item_selected.connect(func(i): Opciones.poner("marca_objetivo", marcas[i]))
	c.add_child(marca)
	c.add_child(_check("Estelas de hechizos (estilo Remaster)", "estelas"))
	c.add_child(_titulo("Sensación de golpe"))
	c.add_child(_texto("Sacudida de la cámara"))
	var sac := _lista()
	var fuerzas := [0, 35, 70, 100]
	for x in ["Nada", "Suave", "Normal", "Fuerte"]:
		sac.add_item(x)
	sac.selected = maxi(0, fuerzas.find(int(Opciones.v.get("sacudida", 70))))
	sac.item_selected.connect(func(i): Opciones.poner("sacudida", fuerzas[i]))
	c.add_child(sac)
	c.add_child(_check("Pausa de impacto: el juego se frena un instante al matar jefes y élites y en sus cambios de fase", "pausa_impacto"))
	c.add_child(_check("Sin enemigos cerca, disparar a las cajas, vasijas y barriles", "atacar_objetos"))
	c.add_child(_titulo("Personaje"))
	c.add_child(_check("Reliquias visibles en el mago (sombreros, coronas, hombreras, capas...)", "reliquias_visibles"))
	c.add_child(_titulo("Automático"))
	c.add_child(_check("Elegir las mejoras solo (nivel y cofres), según tu personaje", "auto_mejoras"))
	var am := _lista()
	var amodos := ["pausa", "sin_pausa"]
	for x in ["Con pausa: ves la elección un momento", "Sin pausa: aviso pequeño y sigues jugando"]:
		am.add_item(x)
	am.selected = maxi(0, amodos.find(str(Opciones.v.get("auto_mejoras_modo", "pausa"))))
	am.item_selected.connect(func(i): Opciones.poner("auto_mejoras_modo", amodos[i]))
	c.add_child(am)
	c.add_child(_check("Botón flotante AUTO en la partida (se mueve con Editar HUD)", "boton_auto"))
	c.add_child(_texto("Pociones automáticas"))
	var modo := _lista()
	var modos := ["inteligente", "emergencia", "no"]
	for x in ["Inteligente: cada una cuando conviene", "Solo emergencias: curarte y salvarte", "No: las bebo yo"]:
		modo.add_item(x)
	modo.selected = maxi(0, modos.find(str(Opciones.v.get("pociones_auto", "inteligente"))))
	modo.item_selected.connect(func(i): Opciones.poner("pociones_auto", modos[i]))
	c.add_child(modo)
	c.add_child(_texto("Curarte cuando la vida baje del"))
	var um := _lista()
	var umbrales := [25.0, 40.0, 55.0, 70.0]
	for x in umbrales:
		um.add_item("%d %% de la vida" % int(x))
	um.selected = maxi(0, umbrales.find(float(Opciones.v.get("pociones_umbral", 40.0))))
	um.item_selected.connect(func(i): Opciones.poner("pociones_umbral", umbrales[i]))
	c.add_child(um)
	var ayuda := _texto("• Curación (hidra, protectora, emergencia): al bajar del umbral, la que mejor cubre lo que te falta.\n" +
		"• Salvavidas (invencibilidad, invisibilidad, petrificadora): si estás muy mal y rodeado.\n" +
		"• Mejoras permanentes (agilidad, poder, crítica, reliquia, cristal...): al momento.\n" +
		"• De situación: despertar y levitación con un jefe cerca; Midas con muchos enemigos; duplicadora con mucho botín; " +
		"maestro de llaves con 2 o más llaves; agua sagrada y lágrima para quitar maldiciones; descuento, riqueza y sacrificio al abrir la tienda.\n" +
		"• Nunca solas: reforja, renovación, definitiva, purificadora, transformación y caos (se quedan para que decidas tú).\n" +
		"Siempre puedes tocar una poción para beberla tú.", 17)
	ayuda.modulate = Color(1, 1, 1, 0.8)
	c.add_child(ayuda)
	c.add_child(_check("Armar las varitas solo: los hechizos nuevos van a la mejor ranura libre", "auto_armar"))
	_lista_opcion(c, "Tienda del mercader", "tienda_auto", ["no", "sin_pausa"],
		["La abro yo", "Compra sola sin pausa (según tu personaje)"])
	_lista_opcion(c, "Lo que sobra al terminar la partida", "sobrante_auto", ["preguntar", "guardar", "vender"],
		["Preguntar cada vez", "Guardar siempre en el baúl", "Vender siempre"])
	_lista_opcion(c, "Eventos y altares peligrosos", "eventos_auto", ["inteligente", "siempre"],
		["Inteligente: no los acepta si vas mal", "Siempre: como el original"])
	var ayuda2 := _texto("• Tienda sola: primero quita maldiciones; luego compra lo que más le va a tu personaje (lo mismo que elegiría al subir de nivel) mientras te alcance; pociones solo si te queda hueco y dinero de sobra.\n" +
		"• Eventos inteligentes: el altar maldito y el cofre maldito solo con vida alta y menos de 3 maldiciones; el altar de sangre solo con vida alta; la estatua solo si te sobra oro; el círculo de desafío solo con la mitad de la vida o más. Si no conviene, se avisa y no pasa nada; sal y vuelve a entrar para intentarlo otra vez.", 17)
	ayuda2.modulate = Color(1, 1, 1, 0.8)
	c.add_child(ayuda2)
	c.add_child(_titulo("Pruebas"))
	c.add_child(_check("Modo libre: todos los personajes desbloqueados", "modo_libre"))
	return c.get_parent()

func _titulo(t: String) -> Label:
	var l := _texto(t, 24)
	l.add_theme_color_override("font_color", Color(1.0, 0.85, 0.5))
	return l

func _pestana_sonido() -> Control:
	var c := _caja("Sonido")
	for par in [["Música", "musica"], ["Efectos", "efectos"]]:
		c.add_child(_texto(par[0]))
		var s := HSlider.new()
		s.min_value = 0.0; s.max_value = 1.0; s.step = 0.05
		s.value = float(Opciones.v[par[1]])
		s.custom_minimum_size = Vector2(0, 44)
		var clave: String = par[1]
		s.value_changed.connect(func(x): Opciones.poner(clave, x))
		c.add_child(s)
	return c.get_parent()

## 0.12: tres ranuras de progreso, respaldo automático y exportar/importar con el portapapeles.
func _pestana_guardado() -> Control:
	var c := _caja("Guardado")
	if Opciones.es_pc():
		var ruta := OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS).path_join("MagicCraftSurvivors_progreso.txt")
		var inf := _texto("Pasar el progreso entre el móvil y el PC: exporta en uno (portapapeles o archivo) e importa en el otro.\nArchivo: " + ruta)
		inf.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		c.add_child(inf)
		c.add_child(_boton("Exportar a archivo", func():
			var f := FileAccess.open(ruta, FileAccess.WRITE)
			if f:
				f.store_string(Datos.exportar_progreso())
				f.close()
				inf.text = "Progreso guardado en " + ruta
			else:
				inf.text = "No se pudo escribir en " + ruta))
		c.add_child(_boton("Importar desde archivo", func():
			if not FileAccess.file_exists(ruta):
				inf.text = "No existe " + ruta
				return
			var txt := FileAccess.open(ruta, FileAccess.READ).get_as_text()
			inf.text = "Progreso importado." if Datos.importar_progreso(txt.strip_edges()) else "El archivo no tiene un progreso válido."))
	var info := _texto("")
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var botones: Array[Button] = []
	var refrescar := func():
		for i in 3:
			botones[i].text = "%sRanura %d · %s" % ["» " if Datos.ranura == i + 1 else "", i + 1, Datos.resumen_ranura(i + 1)]
	c.add_child(_texto("Ranura activa (cada una es un progreso distinto: personajes, diamantes, logros, mapas):"))
	for i in 3:
		var n := i + 1
		var b := _boton("", func():
			Datos.cambiar_ranura(n)
			info.text = "Ranura %d cargada." % n
			refrescar.call())
		botones.append(b)
		c.add_child(b)
	refrescar.call()
	c.add_child(_texto("El juego guarda un respaldo automático (.bak) antes de cada guardado y lo recupera si el archivo se daña."))
	c.add_child(_boton("Exportar progreso (copiar al portapapeles)", func():
		DisplayServer.clipboard_set(Datos.exportar_progreso())
		info.text = "Copiado. Pégalo en una nota o mensaje para guardarlo."))
	c.add_child(_boton("Importar progreso (pegar del portapapeles)", func():
		if Datos.importar_progreso(DisplayServer.clipboard_get()):
			info.text = "Progreso importado en la ranura %d." % Datos.ranura
			refrescar.call()
		else:
			info.text = "El portapapeles no tiene un progreso válido (empieza por MCS1:)."))
	c.add_child(info)
	return c.get_parent()

func _pestana_actualizador() -> Control:
	var c := _caja("Actualizador")
	_lb_version = _texto("")
	c.add_child(_lb_version)
	c.add_child(_check("Buscar actualización al abrir el juego", "buscar_al_iniciar"))
	_lb_estado = _texto(Actualizador.aviso_arranque)
	_lb_estado.add_theme_color_override("font_color", Color(1, 0.85, 0.5))
	c.add_child(_lb_estado)
	_barra = ProgressBar.new()
	_barra.custom_minimum_size = Vector2(0, 20)
	_barra.visible = false
	c.add_child(_barra)
	c.add_child(_boton("Buscar actualización", _buscar))
	var C = Datos.capas
	_bt_descargar = _boton("Descargar e instalar", C.descargar)
	_bt_completo = _boton("Descargar el juego completo (APK)", Actualizador.abrir_descarga_completa)
	_bt_reiniciar = _boton("Cerrar el juego para aplicar (vuelve a abrirlo)" if Actualizador.es_android() else "Reiniciar ahora (se vuelve a abrir solo)", C.reiniciar)
	for b in [_bt_descargar, _bt_completo, _bt_reiniciar]:
		b.visible = false
		c.add_child(b)
	c.add_child(_boton("Volver a la versión de la APK", func():
		Actualizador.volver_a_apk()
		_refrescar_version()))
	var nota := _texto("Las actualizaciones descargan solo lo que cambió. Si solo cambian datos, texturas o sonidos se aplican al momento; si cambia el código, el juego se reinicia (en PC se vuelve a abrir solo).", 15)
	nota.modulate = Color(1, 1, 1, 0.7)
	c.add_child(nota)
	C.estado.connect(_al_estado)
	C.resultado.connect(_al_resultado)
	C.progreso.connect(_al_progreso)
	_refrescar_version()
	if not C.manifiesto.is_empty():
		_al_resultado(C.evaluar(C.manifiesto))
	return c.get_parent()

## Si la búsqueda automática del arranque sigue en curso, se cancela antes de buscar otra vez
## (antes salía "No se pudo conectar (44)": ERR_BUSY).
func _buscar() -> void:
	Datos.capas.buscar()

func _refrescar_version() -> void:
	var t := "Versión instalada: %s   ·   APK base: %s" % [Actualizador.version_actual, Actualizador.VERSION_APK]
	if Actualizador.parche_cargado != "":
		t += "\nParche activo: " + Actualizador.parche_cargado
	_lb_version.text = t

func _al_estado(t: String) -> void:
	_lb_estado.text = t

func _al_resultado(tipo: String) -> void:
	_bt_descargar.visible = tipo == "disponible"
	_bt_completo.visible = tipo == "apk"
	_bt_reiniciar.visible = tipo == "listo_reinicio"
	_barra.visible = false
	if tipo.begins_with("listo"):
		_refrescar_version()

func _al_progreso(rec: int, total: int) -> void:
	if total > 0:
		_barra.visible = true
		_barra.max_value = total
		_barra.value = rec
		_lb_estado.text = "Descargando... %s de %s" % [Actualizador.tam_texto(rec), Actualizador.tam_texto(total)]

func _cerrar() -> void:
	for s in [[Datos.capas.estado, _al_estado], [Datos.capas.resultado, _al_resultado], [Datos.capas.progreso, _al_progreso]]:
		if s[0].is_connected(s[1]):
			s[0].disconnect(s[1])
	cerrada.emit()
	queue_free()

## 2.1.15: un título y una lista desplegable para una opción de texto
func _lista_opcion(c: Control, titulo: String, clave: String, valores: Array, textos: Array) -> void:
	c.add_child(_texto(titulo))
	var l := _lista()
	for x in textos:
		l.add_item(x)
	l.selected = maxi(0, valores.find(str(Opciones.v.get(clave, valores[0]))))
	l.item_selected.connect(func(i): Opciones.poner(clave, valores[i]))
	c.add_child(l)
