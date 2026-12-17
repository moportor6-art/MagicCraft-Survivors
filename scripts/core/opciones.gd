extends Node
## Opciones guardadas en el teléfono (user://opciones.json).

signal cambiado

var v := {
	"fps_max": 0,            # 0 = sin tope
	"musica": 0.8,
	"efectos": 0.9,
	"numeros": true,
	"estelas": true,
	"sangre": true,
	"vibracion": true,
	"buscar_al_iniciar": true,
	"mostrar_fps": false,
	"tope_proyectiles": 1000,
	"auto_armar": true,
	"modo_libre": false,
	"apuntado_manual": false, # segundo joystick (derecha) para apuntar
	"trampas": true,          # trampas del mapa (0.18)
	"cinematicas": "primera", # 1.1: primera (solo la primera vez) / siempre / nunca
	"temporada": "auto",      # 1.2: auto (según la fecha) / normal / halloween / navidad / primavera / verano
	"zona_muerta_mando": 0.2,     # todo desbloqueado (personajes y mapas) para probar
	# 2.1: PC (Windows)
	"pantalla": "ventana",        # ventana / completa / sin_bordes
	"resolucion": "1600x900",
	"vsync": true,
	"escala_ui": 1.0,
	"apuntado_raton": true,       # apuntar con el ratón (las varitas siguen lanzando solas)
	"toque_raton": false,         # usar el ratón como dedo (para pantallas táctiles)
	"ayuda_teclas": true,
	# 2.1.1
	"marca_objetivo": "auto",     # auto (mira en el móvil, cara en PC) / mira / cara / nada
	"tam_hechizos": 0.0,          # 0 = automático (1.5 en el móvil, 1.0 en PC)
	"reliquias_visibles": true,
	"estilo_hechizos": "original",   # 2.1.8: original (partículas del juego original) / remaster (efectos hechos para el port)
	"calidad_particulas": "auto",    # 2.1.8: auto (media en el móvil, alta en PC) / alta / media / baja
	"pociones_auto": "inteligente",
	"atacar_objetos": true,          # 2.1.17: sin enemigos cerca, las varitas disparan a cajas, vasijas y barriles
	"sacudida": 70,                  # 2.1.14: fuerza de la sacudida de cámara (0 = nada, 100 = máxima)
	"pausa_impacto": true,           # 2.1.14: el juego se frena un instante al matar jefes y élites
	"auto_mejoras": false,
	"auto_mejoras_modo": "pausa",
	"tienda_auto": "no",             # 2.1.15: no (abres tú la tienda) / sin_pausa (compra sola según tu personaje)
	"sobrante_auto": "preguntar",    # 2.1.15: qué hacer con lo que sobra al terminar: preguntar / guardar / vender
	"eventos_auto": "inteligente",   # 2.1.15: inteligente (no acepta lo peligroso si vas mal) / siempre (como el original)    # 2.1.15: pausa (se ve la elección un momento) / sin_pausa (aviso pequeño y sigues jugando)           # 2.1.12: elegir solas las mejoras de nivel y cofres según el personaje
	"auto_mejoras_espera": 0.8,      # segundos que se ve la elección antes de aplicarse
	"boton_auto": true,              # botón flotante AUTO en la partida  # 2.1.7: inteligente / emergencia (solo curar y salvarte) / no
	"pociones_umbral": 40.0,         # % de vida por debajo del cual se bebe una poción de curación   # las reliquias se ven puestas en el mago, como en el original
}
const RESOLUCIONES := ["1280x720", "1366x768", "1600x900", "1920x1080", "2560x1440", "3840x2160"]
const ARCHIVO := "user://opciones.json"

## 2.1: ¿estamos en PC? (el EXE de Windows lleva la característica "pc")
func es_pc() -> bool:
	return OS.has_feature("pc") or OS.get_name() in ["Windows", "macOS", "Linux", "FreeBSD"]

func _ready() -> void:
	if es_pc():
		_teclas_pc()
	if FileAccess.file_exists(ARCHIVO):
		var d = JSON.parse_string(FileAccess.open(ARCHIVO, FileAccess.READ).get_as_text())
		if d is Dictionary:
			for k in d:
				v[k] = d[k]
	aplicar()

func poner(k: String, valor: Variant) -> void:
	v[k] = valor
	aplicar()
	var f := FileAccess.open(ARCHIVO, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(v, " "))
	cambiado.emit()

func aplicar() -> void:
	Engine.max_fps = int(v.fps_max)
	if es_pc():
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if bool(v.get("vsync", true)) else DisplayServer.VSYNC_DISABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED if int(v.fps_max) == 0 else DisplayServer.VSYNC_ENABLED)
	if es_pc() and DisplayServer.get_name() != "headless":
		_aplicar_ventana()
	Sonido.volumen_musica = linear_to_db(maxf(0.001, float(v.musica))) + float(Datos.b("audio", "musica_db", -8))
	Sonido.volumen_efectos = linear_to_db(maxf(0.001, float(v.efectos))) + float(Datos.b("audio", "efectos_db", -4))
	Sonido.ajustar_musica()

# ---------------------------------------------------------------- 2.1: PC
## Ventana, pantalla completa, resolución, escala de la interfaz, ratón y cursor.
func _aplicar_ventana() -> void:
	var w := get_window()
	if w == null:
		return
	match str(v.get("pantalla", "ventana")):
		"completa":
			w.borderless = false
			w.mode = Window.MODE_EXCLUSIVE_FULLSCREEN
		"sin_bordes":
			w.mode = Window.MODE_WINDOWED
			w.borderless = true
			var pant := DisplayServer.screen_get_size(w.current_screen)
			w.size = pant
			w.position = DisplayServer.screen_get_position(w.current_screen)
		_:
			var era_completa := w.mode != Window.MODE_WINDOWED or w.borderless
			w.borderless = false
			w.mode = Window.MODE_WINDOWED
			var r := str(v.get("resolucion", "1600x900")).split("x")
			var tam := Vector2i(int(r[0]), int(r[1]))
			var pant2 := DisplayServer.screen_get_usable_rect(w.current_screen).size
			tam = Vector2i(mini(tam.x, pant2.x), mini(tam.y, pant2.y))
			if w.size != tam or era_completa:
				w.size = tam
				w.move_to_center()
	w.content_scale_factor = clampf(float(v.get("escala_ui", 1.0)), 0.6, 2.0)
	Input.emulate_touch_from_mouse = bool(v.get("toque_raton", false))
	poner_cursor()

## El cursor del ratón es el puntero del original (el que elijas en Aspectos), como en el juego de PC.
func poner_cursor() -> void:
	if not es_pc() or DisplayServer.get_name() == "headless":
		return
	var t: Texture2D = Datos.textura_puntero()
	if t == null:
		Input.set_custom_mouse_cursor(null)
		return
	var img := t.get_image()
	if img == null:
		return
	if img.is_compressed():
		img.decompress()
	img.resize(48, 48, Image.INTERPOLATE_LANCZOS)
	Input.set_custom_mouse_cursor(ImageTexture.create_from_image(img), Input.CURSOR_ARROW, Vector2(24, 24))

## Teclas de PC (se añaden al arrancar, sin tocar project.godot): WASD además de las flechas, y atajos del juego.
func _teclas_pc() -> void:
	var teclas := {
		"ui_left": [KEY_A], "ui_right": [KEY_D], "ui_up": [KEY_W], "ui_down": [KEY_S],
		"mc_pausa": [KEY_ESCAPE, KEY_P], "mc_varitas": [KEY_TAB, KEY_E], "mc_cambiar": [KEY_Q],
		"mc_pocion1": [KEY_1], "mc_pocion2": [KEY_2], "mc_pocion3": [KEY_3], "mc_pantalla": [KEY_F11],
	}
	for accion in teclas:
		if not InputMap.has_action(accion):
			InputMap.add_action(accion)
		for k in teclas[accion]:
			var ev := InputEventKey.new()
			ev.physical_keycode = k
			if not InputMap.action_has_event(accion, ev):
				InputMap.action_add_event(accion, ev)

func _unhandled_input(ev: InputEvent) -> void:
	if es_pc() and ev.is_action_pressed("mc_pantalla"):
		poner("pantalla", "ventana" if str(v.get("pantalla", "ventana")) != "ventana" else "completa")
		get_viewport().set_input_as_handled()

## 2.1.1: tamaño de dibujo de los proyectiles (más grandes en el móvil para que se vean)
func escala_hechizos() -> float:
	var t := float(v.get("tam_hechizos", 0.0))
	if t <= 0.0:
		return 1.0 if es_pc() else 1.5
	return t

## 2.1.1: cómo se marca el enemigo al que apuntan las varitas
func marca_objetivo() -> String:
	var m := str(v.get("marca_objetivo", "auto"))
	if m == "auto":
		return "nada" if es_pc() else "mira"
	return m

func vibrar(ms: int) -> void:
	if bool(v.vibracion) and OS.get_name() == "Android":
		Input.vibrate_handheld(ms)
