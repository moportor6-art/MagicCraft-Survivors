extends Node
## Carga los datos originales convertidos (data/*.json) y el balance del survivor.

var balance: Dictionary = {}
var hechizos: Dictionary = {}        # id -> datos (cada nivel tiene su id: 10011, 10012, 10013)
var familias: Dictionary = {}        # familia -> [ids por nivel]
var varitas: Dictionary = {}         # id -> datos
var reliquias: Dictionary = {}       # id -> datos
var enemigos: Dictionary = {}        # clave -> datos
var pisos: Array = []
var pociones: Dictionary = {}        # id -> datos (0.6)                # mapas jugables (0.8): uno por bioma del original
## Partida elegida en el menú de mapas
var mapa_id := 1
var estrellas := 1
var progreso: Dictionary = {"mapas": {}}
const ARCHIVO_PROGRESO := "user://progreso.json"
## Dificultad ★1..★5: vida, daño, intervalo de aparición, recompensas
const DIFICULTAD := [
	{"vida": 0.75, "dano": 0.7, "intervalo": 1.15, "premio": 0.9, "elites": 1.2},
	{"vida": 1.0, "dano": 1.0, "intervalo": 1.0, "premio": 1.0, "elites": 1.0},
	{"vida": 1.45, "dano": 1.3, "intervalo": 0.88, "premio": 1.2, "elites": 0.85},
	{"vida": 2.0, "dano": 1.6, "intervalo": 0.78, "premio": 1.4, "elites": 0.72},
	{"vida": 2.8, "dano": 2.0, "intervalo": 0.68, "premio": 1.7, "elites": 0.6},
]
var _texturas: Dictionary = {}
const PX := 64.0
## Material aditivo compartido: un solo material para todos los brillos permite dibujarlos en lote.
var mat_suma: CanvasItemMaterial

func _ready() -> void:
	mat_suma = CanvasItemMaterial.new()
	mat_suma.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	balance = _leer("res://data/balance.json")
	for h in _leer("res://data/hechizos.json"):
		hechizos[int(h.id)] = h
		var f := int(h.familia)
		if not familias.has(f):
			familias[f] = []
		familias[f].append(int(h.id))
	for f in familias:
		familias[f].sort()
	for v in _leer("res://data/varitas.json"):
		# en la 0.1 se dejan vacías las ranuras con hechizos que aún no existen en el survivor
		var r: Array = []
		for s in v.ranuras:
			r.append(int(s) if hechizos.has(int(s)) else 0)
		v.ranuras = r
		varitas[int(v.id)] = v
	for r in _leer("res://data/reliquias.json"):
		reliquias[int(r.id)] = r
	enemigos = _leer("res://data/enemigos.json")
	var pc: Variant = _leer("res://data/pociones.json")
	if pc is Array:
		for x in pc:
			pociones[int(x.id)] = x
	var ps: Variant = _leer("res://data/pisos.json")
	pisos = ps if ps is Array else []
	_cargar_progreso()
	aplicar_tema()
	get_tree().root.size_changed.connect(_orientacion)
	_orientacion()

## Horizontal (teléfono acostado) o vertical: la resolución base se gira con la pantalla.
func _orientacion() -> void:
	var w := get_tree().root
	var s := Vector2(w.size)
	w.content_scale_size = Vector2i(720, 1280) if s.y > s.x else Vector2i(1280, 720)

func _leer(ruta: String) -> Variant:
	var f := FileAccess.open(ruta, FileAccess.READ)
	if f == null:
		push_error("No se pudo abrir " + ruta)
		return {}
	return JSON.parse_string(f.get_as_text())

func b(seccion: String, clave: String, defecto: Variant = 0) -> Variant:
	return balance.get(seccion, {}).get(clave, defecto)

func tex(ruta: String) -> Texture2D:
	if _texturas.has(ruta):
		return _texturas[ruta]
	var t: Texture2D = null
	if ResourceLoader.exists(ruta):
		t = load(ruta)
	_texturas[ruta] = t
	return t

func icono_hechizo(id: int) -> Texture2D:
	var h: Dictionary = hechizos.get(id, {})
	return tex("res://assets/iconos/hechizos/%s.png" % str(h.get("icon", "")))

func icono_varita(id: int) -> Texture2D:
	var v: Dictionary = varitas.get(id, {})
	return tex("res://assets/iconos/varitas/%s.png" % str(int(v.get("icon", id))))

func icono_pocion(id: int) -> Texture2D:
	return tex("res://assets/iconos/pociones/%d.png" % id)

func icono_reliquia(id: int) -> Texture2D:
	return tex("res://assets/iconos/reliquias/%d.png" % id)

## Texto original con sus variables (int1, float1...) sustituidas por los valores reales.
func texto_con_valores(texto: String, d: Dictionary, nivel_reliquia: int = 1) -> String:
	var t := texto
	for k in ["float1", "float2", "float3", "int1", "int2", "int3"]:
		if not d.has(k):
			continue
		var v: Variant = d[k]
		if v is Array:
			v = float(v[0]) + float(v[1]) * (nivel_reliquia - 1)
		var s := str(snappedf(float(v), 0.01))
		if s.ends_with(".0"):
			s = s.left(-2)
		t = t.replace("PowFloat2&DMG", s).replace("PowInt2&DMG", s).replace(k + "&range", s).replace(k, s)
	return t

# ---------------------------------------------------------------- tema original (0.7)
## Caja de interfaz con un sprite original de Magicraft cortado en 9 partes.
func caja(nombre: String, borde: float = 24.0, contenido: float = 14.0, color: Color = Color.WHITE) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = tex("res://assets/ui/%s.png" % nombre)
	s.texture_margin_left = borde; s.texture_margin_right = borde
	s.texture_margin_top = borde; s.texture_margin_bottom = borde
	s.content_margin_left = contenido; s.content_margin_right = contenido
	s.content_margin_top = contenido * 0.7; s.content_margin_bottom = contenido * 0.7
	s.modulate_color = color
	return s

## Fuente MiSans del juego original y marcos originales para botones, paneles y barras de toda la interfaz.
func aplicar_tema() -> void:
	var t := ThemeDB.get_default_theme()
	var f: Font = load("res://assets/ui/MiSans.ttf") if ResourceLoader.exists("res://assets/ui/MiSans.ttf") else null
	if f:
		t.default_font = f
		ThemeDB.fallback_font = f
	t.set_stylebox("normal", "Button", caja("UISpellRewardBG_Common", 30, 14))
	t.set_stylebox("hover", "Button", caja("UISpellRewardBG_Rare", 30, 14))
	t.set_stylebox("pressed", "Button", caja("UISpellRewardBG_Epic", 30, 14))
	t.set_stylebox("disabled", "Button", caja("UISpellRewardBG_Common", 30, 14, Color(0.6, 0.6, 0.65, 0.8)))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_stylebox("panel", "PanelContainer", caja("UIMenueConfirmBG", 40, 22))
	t.set_stylebox("panel", "Panel", caja("UIMenueConfirmBG", 40, 22))
	t.set_color("font_color", "Button", Color(0.95, 0.92, 1.0))
	t.set_color("font_hover_color", "Button", Color(1.0, 0.9, 0.6))
	t.set_color("font_pressed_color", "Button", Color(1.0, 0.8, 0.45))
	t.set_color("font_outline_color", "Button", Color(0.04, 0.02, 0.08))
	t.set_constant("outline_size", "Button", 5)
	t.set_color("font_outline_color", "Label", Color(0.04, 0.02, 0.08))

## Barra (vida, maná, jefe) con el relleno y el marco originales.
func barra_estilos(fg: Color, bg: Color) -> Array:
	var f := caja("UI_HPBarWhite", 6, 0, fg)
	f.draw_center = true
	var g := caja("UI_HPFrame", 9, 0, Color(1, 1, 1, 1))
	var fondo := StyleBoxFlat.new()
	fondo.bg_color = bg
	fondo.set_corner_radius_all(4)
	return [f, g, fondo]

# ---------------------------------------------------------------- mapas y dificultad (0.8/0.9)
func mapa() -> Dictionary:
	for p in pisos:
		if int(p.id) == mapa_id:
			return p
	return pisos[0] if not pisos.is_empty() else {}

func dif(clave: String) -> float:
	return float(DIFICULTAD[clampi(estrellas, 1, 5) - 1].get(clave, 1.0))

func _cargar_progreso() -> void:
	if FileAccess.file_exists(ARCHIVO_PROGRESO):
		var d: Variant = JSON.parse_string(FileAccess.open(ARCHIVO_PROGRESO, FileAccess.READ).get_as_text())
		if d is Dictionary:
			progreso = d
	if not progreso.has("mapas"):
		progreso["mapas"] = {}
	mapa_id = int(progreso.get("ultimo_mapa", 1))
	estrellas = int(progreso.get("ultimas_estrellas", 1))

func guardar_progreso() -> void:
	progreso["ultimo_mapa"] = mapa_id
	progreso["ultimas_estrellas"] = estrellas
	var f := FileAccess.open(ARCHIVO_PROGRESO, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(progreso, " "))

## Estrellas máximas con las que se ganó un mapa (0 = nunca)
func mejor_estrella(id: int) -> int:
	return int(progreso.mapas.get(str(id), 0))

func registrar_victoria() -> void:
	var k := str(mapa_id)
	progreso.mapas[k] = maxi(int(progreso.mapas.get(k, 0)), estrellas)
	guardar_progreso()
