extends Node
## Carga los datos originales convertidos (data/*.json) y el balance del survivor.

var balance: Dictionary = {}
var hechizos: Dictionary = {}        # id -> datos (cada nivel tiene su id: 10011, 10012, 10013)
var familias: Dictionary = {}        # familia -> [ids por nivel]
var varitas: Dictionary = {}         # id -> datos
var reliquias: Dictionary = {}       # id -> datos
var enemigos: Dictionary = {}        # clave -> datos
var pisos: Array = []
var pociones: Dictionary = {}        # id -> datos (0.6)
var personajes: Array = []           # conjuntos del original (0.11)
var logros: Array = []
var personaje_id := 1
var maldiciones: Dictionary = {}     # id -> datos (0.14)
var chica: Array = []                # árbol de Nimiao, la chica monstruo (0.16)
var historia: Array = []             # 10 capítulos de escenas
var cinematicas: Array = []          # 1.1: cinemáticas (diálogos del original con puesta en escena)
var clasico := false                 # 1.1: modo clásico por salas
var aspectos: Array = []             # 1.2: aspectos de colaboración del mago
var punteros: Array = []             # 1.2: punteros de objetivo
const NOMBRE_TEMPORADA := {"normal": "Normal", "halloween": "Halloween", "navidad": "Navidad", "primavera": "Año Nuevo lunar / primavera", "verano": "Verano"}
var npcs: Array = []
var laboratorio: Array = []          # investigaciones (0.17)
var grupos_reliquias: Array = []
var sin_fin := false                 # 0.19: modo Sin Fin
var mundo := false                   # 1.0: Mundo completo (pisos 1-10 seguidos)
var sin_fin_datos: Dictionary = {}
var modo := "normal"                 # normal / dificil / pesadilla (0.14)
const MODOS := {"normal": ["Normal", 1.0, 1.0], "dificil": ["Difícil", 1.25, 1.5], "pesadilla": ["Pesadilla", 1.6, 2.0]}                # mapas jugables (0.8): uno por bioma del original
## Partida elegida en el menú de mapas
var mapa_id := 1
var estrellas := 2   # 2.1.5: por defecto ★★ Normal (antes ★ Paseo)
var progreso: Dictionary = {"mapas": {}}
var ARCHIVO_PROGRESO := "user://progreso.json"
## 0.12: ranuras de guardado, partida a medias, desafíos
var ranura := 1
var partida_a_cargar: Dictionary = {}
var desafios: Dictionary = {}       # una_varita, sin_reliquias, solo_invocaciones, contrarreloj, horda
const DESAFIOS := [
	["una_varita", "Una sola varita", "Solo puedes llevar una varita."],
	["sin_reliquias", "Sin reliquias", "No aparecen reliquias en mejoras, cofres ni tienda."],
	["solo_invocaciones", "Solo invocaciones", "Los hechizos nuevos solo son invocaciones, modificadores y pasivos."],
	["contrarreloj", "Contrarreloj", "15 minutos; los jefes llegan en los minutos 5, 10 y 15."],
	["horda", "Horda infinita", "El doble de enemigos."],
]
## Dificultad ★1..★5: vida, daño, intervalo de aparición, recompensas
const DIFICULTAD := [
	# 2.1.5: más vida en todas las dificultades (Normal +30 %)
	# 2.1.21: todo más difícil (vida, daño, aparición y élites) en las cinco; ★2 Normal ≈ el ★3 de antes
	{"vida": 1.15, "dano": 0.9, "intervalo": 1.05, "premio": 0.9, "elites": 1.1},
	{"vida": 1.75, "dano": 1.35, "intervalo": 0.86, "premio": 1.0, "elites": 0.85},
	{"vida": 2.55, "dano": 1.75, "intervalo": 0.76, "premio": 1.25, "elites": 0.72},
	{"vida": 3.5, "dano": 2.2, "intervalo": 0.67, "premio": 1.5, "elites": 0.62},
	{"vida": 4.7, "dano": 2.8, "intervalo": 0.58, "premio": 1.85, "elites": 0.52},
]
var _texturas: Dictionary = {}
const PX := 64.0
## Material aditivo compartido: un solo material para todos los brillos permite dibujarlos en lote.
var mat_suma: CanvasItemMaterial

var capas: Node = null   # 2.1.13: actualizaciones por capas (scripts/core/capas.gd)

## 2.1.13: antes de cargar nada del juego, se cargan las capas de actualización instaladas
var _capas_inicio: Dictionary = {}
func _init() -> void:
	_capas_inicio = load("res://scripts/core/capas.gd").cargar_al_arrancar()

func _enter_tree() -> void:
	load("res://scripts/core/capas.gd").informar(get_node_or_null("/root/Actualizador"), _capas_inicio)

## Vuelve a leer todos los datos (lo usa la actualización en caliente)
func recargar_datos() -> void:
	for d in [hechizos, familias, varitas, reliquias, pociones, maldiciones]:
		(d as Dictionary).clear()
	_ready()

func _ready() -> void:
	if capas == null:
		capas = load("res://scripts/core/capas.gd").new()
		capas.name = "Capas"
		add_child(capas)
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
	var sfd: Variant = _leer("res://data/sin_fin.json")
	sin_fin_datos = sfd if sfd is Dictionary else {}
	enemigos = _leer("res://data/enemigos.json")
	var pc: Variant = _leer("res://data/pociones.json")
	if pc is Array:
		for x in pc:
			pociones[int(x.id)] = x
	var md: Variant = _leer("res://data/maldiciones.json")
	if md is Array:
		for x in md:
			maldiciones[int(x.id)] = x
	for par in [["laboratorio", "res://data/laboratorio.json"], ["grupos_reliquias", "res://data/grupos_reliquias.json"], ["chica", "res://data/chica.json"], ["historia", "res://data/historia.json"], ["cinematicas", "res://data/cinematicas.json"], ["aspectos", "res://data/aspectos.json"], ["punteros", "res://data/punteros.json"], ["npcs", "res://data/npc.json"]]:
		var dd: Variant = _leer(par[1])
		set(par[0], dd if dd is Array else [])
	var pj: Variant = _leer("res://data/personajes.json")
	personajes = pj if pj is Array else []
	var lg: Variant = _leer("res://data/logros.json")
	logros = lg if lg is Array else []
	var ps: Variant = _leer("res://data/pisos.json")
	pisos = ps if ps is Array else []
	_cargar_progreso()
	aplicar_tema()
	if not get_tree().root.size_changed.is_connected(_orientacion):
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

func icono_maldicion(id: int) -> Texture2D:
	return tex("res://assets/iconos/maldiciones/%d.png" % id)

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

func ruta_ranura(n: int) -> String:
	return "user://progreso.json" if n == 1 else "user://progreso_%d.json" % n

func ruta_partida() -> String:
	return "user://partida_guardada_%d.json" % ranura

func cambiar_ranura(n: int) -> void:
	guardar_progreso()
	ranura = clampi(n, 1, 3)
	var f := FileAccess.open("user://ranura.txt", FileAccess.WRITE)
	if f:
		f.store_string(str(ranura))
	progreso = {"mapas": {}}
	_cargar_progreso()

## Resumen de una ranura para el menú de guardado.
func resumen_ranura(n: int) -> String:
	var ruta := ruta_ranura(n)
	if not FileAccess.file_exists(ruta):
		return "Vacía"
	var d: Variant = JSON.parse_string(FileAccess.open(ruta, FileAccess.READ).get_as_text())
	if not (d is Dictionary):
		return "Dañada"
	var st: Dictionary = d.get("stats", {})
	return "%d partidas · ◆ %d · %d mapas ganados" % [int(st.get("partidas", 0)), int(d.get("diamantes", 0)), (d.get("mapas", {}) as Dictionary).size()]

func exportar_progreso() -> String:
	guardar_progreso()
	return "MCS1:" + Marshalls.utf8_to_base64(JSON.stringify(progreso))

func importar_progreso(t: String) -> bool:
	t = t.strip_edges()
	if not t.begins_with("MCS1:"):
		return false
	var d: Variant = JSON.parse_string(Marshalls.base64_to_utf8(t.substr(5)))
	if not (d is Dictionary) or not d.has("mapas"):
		return false
	progreso = d
	_cargar_progreso_desde_memoria()
	guardar_progreso()
	return true

func _cargar_progreso() -> void:
	if FileAccess.file_exists("user://ranura.txt"):
		ranura = clampi(int(FileAccess.open("user://ranura.txt", FileAccess.READ).get_as_text()), 1, 3)
	ARCHIVO_PROGRESO = ruta_ranura(ranura)
	if not FileAccess.file_exists(ARCHIVO_PROGRESO) and FileAccess.file_exists(ARCHIVO_PROGRESO + ".bak"):
		DirAccess.copy_absolute(ARCHIVO_PROGRESO + ".bak", ARCHIVO_PROGRESO)
	if FileAccess.file_exists(ARCHIVO_PROGRESO):
		var d: Variant = JSON.parse_string(FileAccess.open(ARCHIVO_PROGRESO, FileAccess.READ).get_as_text())
		if d is Dictionary:
			progreso = d
		elif FileAccess.file_exists(ARCHIVO_PROGRESO + ".bak"):
			# archivo dañado: se recupera el respaldo automático
			var b: Variant = JSON.parse_string(FileAccess.open(ARCHIVO_PROGRESO + ".bak", FileAccess.READ).get_as_text())
			if b is Dictionary:
				progreso = b
	_cargar_progreso_desde_memoria()

func _cargar_progreso_desde_memoria() -> void:
	# 0.15: de 5 mapas a 10 pisos (el mapa k pasa a ser el piso 2k-1)
	if int(progreso.get("mapas_v", 1)) < 2:
		var nuevo := {}
		for k in progreso.get("mapas", {}):
			nuevo[str(2 * int(k) - 1)] = progreso.mapas[k]
		progreso["mapas"] = nuevo
		if progreso.get("jugados") is Array:
			progreso["jugados"] = (progreso.jugados as Array).map(func(x): return 2 * int(x) - 1)
		if progreso.get("misiones") is Array:
			progreso["misiones"] = (progreso.misiones as Array).map(func(x): return "m%d_%s" % [2 * int(str(x).get_slice("_", 0).substr(1)) - 1, str(x).get_slice("_", 1)])
		if progreso.has("ultimo_mapa"):
			progreso["ultimo_mapa"] = 2 * int(progreso.ultimo_mapa) - 1
		progreso["mapas_v"] = 2
	if not progreso.has("mapas"):
		progreso["mapas"] = {}
	for k in ["pj", "stats", "vistos", "entreno"]:
		if not (progreso.get(k) is Dictionary):
			progreso[k] = {}
	# 0.16: núcleos del caos para Nimiao; quien ya jugaba recibe núcleos por los jefes que derrotó
	if not progreso.has("nucleos"):
		progreso["nucleos"] = int(float((progreso.get("stats", {}) as Dictionary).get("jefes_total", 0))) + (10 if (progreso.get("stats", {}) as Dictionary).has("partidas") else 0)
	for k in ["logros", "jugados", "misiones", "chica", "vetados", "escenas_vistas", "lab", "cines", "aspectos"]:
		if not (progreso.get(k) is Array):
			progreso[k] = []
	if not progreso.has("diamantes"):
		progreso["diamantes"] = 0
	personaje_id = int(progreso.get("ultimo_personaje", 1))
	modo = str(progreso.get("ultimo_modo", "normal"))
	if not pj_desbloqueado(personaje_id):
		personaje_id = 1
	mapa_id = int(progreso.get("ultimo_mapa", 1))
	estrellas = int(progreso.get("ultimas_estrellas", 2))
	call_deferred("ajustar_eleccion")
	# 2.1.5: antes la dificultad empezaba en ★ Paseo aunque el modo dijera "Normal". Si nunca la elegiste a mano, pasa a ★★ Normal.
	if not progreso.has("estrellas_elegidas") and estrellas == 1:
		estrellas = 2

func guardar_progreso() -> void:
	progreso["ultimo_mapa"] = mapa_id
	progreso["ultimas_estrellas"] = estrellas
	progreso["ultimo_personaje"] = personaje_id
	progreso["ultimo_modo"] = modo
	# respaldo automático del guardado anterior
	if FileAccess.file_exists(ARCHIVO_PROGRESO):
		DirAccess.copy_absolute(ARCHIVO_PROGRESO, ARCHIVO_PROGRESO + ".bak")
	var f := FileAccess.open(ARCHIVO_PROGRESO, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(progreso, " "))

## Estrellas máximas con las que se ganó un mapa (0 = nunca)
func mejor_estrella(id: int) -> int:
	return int(progreso.mapas.get(str(id), 0))

## 2.1.11: progreso por mapas y dificultades. El mapa N se abre al ganar el N-1 (con cualquier dificultad) y,
## dentro de un mapa, cada dificultad se abre al ganar la anterior en ese mapa (★ abre ★★, ★★ abre ★★★...).
## El modo libre (Mod Plus > Pruebas) lo abre todo.
func mapa_abierto(id: int) -> bool:
	if opciones_libre() or id <= 1:
		return true
	# 2.1.19: los pisos extra (Legión mecánica, la Armería) se abren al ganar el piso 10
	if id > 10:
		return mejor_estrella(10) > 0
	return mejor_estrella(id - 1) > 0

func estrellas_abiertas(id: int) -> int:
	if opciones_libre():
		return 5
	return clampi(mejor_estrella(id) + 1, 1, 5)

## Deja el mapa y las estrellas elegidas dentro de lo que está abierto
func ajustar_eleccion() -> void:
	if not mapa_abierto(mapa_id):
		var ultimo := 1
		for p in pisos:
			if mapa_abierto(int(p.id)):
				ultimo = int(p.id)
		mapa_id = ultimo
	estrellas = clampi(estrellas, 1, estrellas_abiertas(mapa_id))
	for m in ["pesadilla", "dificil"]:
		if modo == m and not modo_abierto(m):
			modo = "dificil" if m == "pesadilla" and modo_abierto("dificil") else "normal"

# ---------------------------------------------------------------- modo Sin Fin (0.19)
## Reliquias "(modificada)": en Sin Fin varias reliquias usan los valores de EndlessReplaceID del original.
func preparar_sin_fin(activo: bool) -> void:
	for id in reliquias:
		var r: Dictionary = reliquias[id]
		if not r.has("sin_fin"):
			continue
		if activo and not r.has("_normal"):
			r["_normal"] = {"int1": r.int1, "int2": r.int2, "int3": r.get("int3", [0, 0]), "float1": r.float1, "float2": r.float2, "max": r.max, "desc": r.desc, "nombre": r.nombre}
			for k in ["int1", "int2", "int3", "float1", "float2", "max", "desc"]:
				r[k] = r.sin_fin[k]
			r.nombre = str(r.nombre) + " (modificada)"
		elif not activo and r.has("_normal"):
			for k in r._normal:
				r[k] = r._normal[k]
			r.erase("_normal")

func sin_fin_desbloqueado() -> bool:
	if opciones_libre():
		return true
	for k in progreso.mapas:
		if int(k) >= 3:
			return true
	return false

## Guarda la partida en el ranking local (10 mejores) y devuelve los avisos para la pantalla final.
func registrar_sin_fin(oleada: int, segundos: float, bajas: int, nivel: int) -> Array:
	var sfp: Dictionary = progreso.get("sin_fin", {})
	var avisos: Array = []
	if oleada > int(sfp.get("record", 0)):
		if int(sfp.get("record", 0)) > 0:
			avisos.append("¡Nuevo récord: oleada %d!" % oleada)
		sfp["record"] = oleada
	var rk: Array = sfp.get("ranking", [])
	rk.append({"oleada": oleada, "tiempo": int(segundos), "bajas": bajas, "nivel": nivel, "pj": personaje_id, "modo": modo,
		"fecha": Time.get_date_string_from_system()})
	rk.sort_custom(func(a, b): return int(a.oleada) > int(b.oleada) or (int(a.oleada) == int(b.oleada) and int(a.tiempo) < int(b.tiempo)))
	sfp["ranking"] = rk.slice(0, 10)
	progreso["sin_fin"] = sfp
	guardar_progreso()
	return avisos

# ---------------------------------------------------------------- cinemáticas (1.1)
func cinematica(id: String) -> Dictionary:
	for c in cinematicas:
		if str(c.id) == id:
			return c
	return {}

func cinematica_de(cuando: String) -> Dictionary:
	for c in cinematicas:
		if str(c.cuando) == cuando:
			return c
	return {}

func cine_visto(id: String) -> bool:
	return (progreso.get("cines", []) as Array).has(id)

## Opciones → Cinemáticas: "primera" (solo la primera vez, por defecto), "siempre" o "nunca".
func cine_toca(id: String) -> bool:
	match str(Opciones.v.get("cinematicas", "primera")):
		"nunca": return false
		"siempre": return true
	return not cine_visto(id)

func marcar_cine(id: String) -> void:
	if id != "" and not cine_visto(id):
		progreso.cines.append(id)
		guardar_progreso()

# ---------------------------------------------------------------- 1.2: temporadas, aspectos y punteros
## Temporada: la de Opciones, o según la fecha (Halloween, Navidad, Año Nuevo lunar, verano).
func temporada() -> String:
	var t := str(Opciones.v.get("temporada", "auto"))
	if t != "auto":
		return t
	var f := Time.get_date_dict_from_system()
	var m := int(f.month)
	var d := int(f.day)
	if (m == 10 and d >= 15) or (m == 11 and d <= 5):
		return "halloween"
	if m == 12 or (m == 1 and d <= 6):
		return "navidad"
	if (m == 1 and d >= 20) or m == 2:
		return "primavera"
	if m == 7 or m == 8:
		return "verano"
	return "normal"

func aspecto_actual() -> String:
	var a := str(progreso.get("aspecto", ""))
	return a if a == "" or aspecto_abierto(a) else ""

func aspecto_abierto(id: String) -> bool:
	if id == "" or opciones_libre() or (progreso.get("aspectos", []) as Array).has(id):
		return true
	for a in aspectos:
		if str(a.id) == id:
			return int(a.get("coste", 0)) <= 0 or str(a.get("temporada", "")) == temporada()
	return false

func puntero_actual() -> String:
	var p := str(progreso.get("puntero", ""))
	return p if p != "" else "Origin"

## Textura del puntero según el modo (Normal / Difícil / Pesadilla), como en el original.
func textura_puntero() -> Texture2D:
	var p := puntero_actual()
	var suf: String = {"dificil": "_Hard", "pesadilla": "_Nightmare"}.get(modo, "_Normal")
	var t := tex("res://assets/colab/punteros/Pointer_%s%s.png" % [p, suf])
	return t if t else tex("res://assets/colab/punteros/Pointer_%s.png" % p)

## Arte de temporada: cofres, pantalla de derrota y cabecera del menú.
func arte_temporada(cual: String) -> Texture2D:
	var t := temporada()
	var suf: String = {"halloween": "Halloween", "navidad": "Christmas", "primavera": "Spring", "verano": "Summer"}.get(t, "")
	match cual:
		"cofre":
			if suf != "" and suf != "Spring":
				return tex("res://assets/colab/temporada/SO4_1_Close_%s.png" % suf)
		"derrota":
			if suf == "Halloween":
				suf = "Holloween"
			return tex("res://assets/colab/temporada/PlayerDeadBackCamp%s.png" % ("_" + suf if suf != "" else ""))
		"menu":
			if suf != "":
				return tex("res://assets/colab/temporada/UICampSkin_%s.png" % suf)
	return null

## Recorrido por pisos (Mundo completo o modo clásico): la build se conserva de piso en piso.
func recorrido() -> bool:
	return mundo or clasico

func registrar_victoria() -> void:
	var k := str(mapa_id)
	progreso.mapas[k] = maxi(int(progreso.mapas.get(k, 0)), estrellas)
	# 2.1.15: modo del original encadenado: ganar en Normal abre Difícil en ese mapa, y Difícil abre Pesadilla
	_migrar_modos()
	progreso.modos[k] = maxi(int(progreso.modos.get(k, 0)), RANGO_MODO.get(modo, 1))
	guardar_progreso()

const RANGO_MODO := {"normal": 1, "dificil": 2, "pesadilla": 3}

## Partidas guardadas de antes de la 2.1.15: cada mapa ya ganado cuenta como ganado en Normal
func _migrar_modos() -> void:
	if progreso.has("modos") and progreso.modos is Dictionary:
		return
	progreso["modos"] = {}
	for k in progreso.mapas:
		if int(progreso.mapas[k]) > 0:
			progreso.modos[str(k)] = 1

func modo_abierto(m: String, id: int = -1) -> bool:
	if opciones_libre() or m == "normal":
		return true
	_migrar_modos()
	var ganado := int(progreso.modos.get(str(mapa_id if id < 0 else id), 0))
	return ganado >= int(RANGO_MODO.get(m, 1)) - 1

# ---------------------------------------------------------------- personajes y meta-progresión (0.11)
func personaje(id: int = -1) -> Dictionary:
	var b := personaje_id if id < 0 else id
	for p in personajes:
		if int(p.id) == b:
			return p
	return personajes[0] if not personajes.is_empty() else {}

func carpeta_personaje() -> String:
	var asp := aspecto_actual()
	if asp != "" and ResourceLoader.exists("res://assets/aspectos/%s/GroundIdleDown.png" % asp):
		return "res://assets/aspectos/" + asp
	var c := "res://assets/personajes/%d" % personaje_id
	return c if ResourceLoader.exists(c + "/GroundIdleDown.png") else "res://assets/mago"

## Nivel del personaje (1 = recién desbloqueado). Sube con diamantes: mejor varita inicial y reliquia de más nivel.
func nivel_pj(id: int) -> int:
	return maxi(1, int(progreso.pj.get(str(id), 1)))

## 2.1.20: entrenamiento permanente de cada personaje (menú Personajes), pagado con diamantes.
## Las claves son las mismas que las bendiciones de la partida (ver tienda.gd PASIVAS).
const ENTRENO := [
	{"clave": "pm_regen", "cant": 1.5, "nombre": "Regeneración de PM", "fmt": "+%s/s"},
	{"clave": "pm_regen_pct", "cant": 6.0, "nombre": "Regeneración de PM", "fmt": "+%s %%"},
	{"clave": "pm", "cant": 8.0, "nombre": "PM máximos", "fmt": "+%s"},
	{"clave": "recarga_pct", "cant": 4.0, "nombre": "Recarga de varitas", "fmt": "−%s %%"},
	{"clave": "coste_pm_pct", "cant": 4.0, "nombre": "Coste de maná", "fmt": "−%s %%"},
	{"clave": "enfriamiento", "cant": 5.0, "nombre": "Recarga de la habilidad", "fmt": "−%s %%"},
	{"clave": "vida", "cant": 6.0, "nombre": "PS máximos", "fmt": "+%s"},
	{"clave": "regen_vida", "cant": 0.3, "nombre": "Regeneración de vida", "fmt": "+%s PS/s"},   # 2.1.24
	# 2.1.22: daño, área, velocidad y críticos (los críticos cuestan el doble)
	{"clave": "dano", "cant": 4.0, "nombre": "Daño", "fmt": "+%s %%"},
	{"clave": "area", "cant": 5.0, "nombre": "Área de hechizo", "fmt": "+%s %%"},
	{"clave": "velocidad", "cant": 4.0, "nombre": "Velocidad de movimiento", "fmt": "+%s %%"},
	{"clave": "critico", "cant": 2.0, "nombre": "Probabilidad de crítico", "fmt": "+%s %%", "caro": true},
	{"clave": "dano_critico", "cant": 10.0, "nombre": "Daño crítico", "fmt": "+%s %%", "caro": true},
	# 2.1.25: duraciones y cantidad de proyectiles (muy fuerte: tope 2, sin niveles abisales y 6 veces más cara)
	{"clave": "duracion_proy", "cant": 6.0, "nombre": "Duración de proyectiles", "fmt": "+%s %%"},
	{"clave": "duracion_inv", "cant": 8.0, "nombre": "Duración de invocaciones", "fmt": "+%s %%"},
	{"clave": "cantidad_extra", "cant": 1.0, "nombre": "Proyectiles extra", "fmt": "+%s", "mult": 6, "tope": 2, "sin_abisal": true},
	# 2.1.26: defensa, control, recogida y economía
	{"clave": "armadura", "cant": 3.0, "nombre": "Armadura", "fmt": "−%s %% de daño recibido"},
	{"clave": "esquiva", "cant": 2.0, "nombre": "Esquiva", "fmt": "+%s %%", "caro": true},
	{"clave": "vampiro", "cant": 3.0, "nombre": "Robo de vida", "fmt": "+%s %% de curarte 2 PS al matar", "caro": true},
	{"clave": "vel_proy", "cant": 6.0, "nombre": "Velocidad de proyectil", "fmt": "+%s %%"},
	{"clave": "empuje", "cant": 10.0, "nombre": "Empuje", "fmt": "+%s %%"},
	{"clave": "pm_muerte", "cant": 0.5, "nombre": "Maná por baja", "fmt": "+%s PM"},
	{"clave": "iman", "cant": 12.0, "nombre": "Imán", "fmt": "+%s %% de radio de recogida"},
	{"clave": "exp_pct", "cant": 5.0, "nombre": "Experiencia", "fmt": "+%s %%"},
	{"clave": "monedas", "cant": 10.0, "nombre": "Probabilidad de oro", "fmt": "+%s %%"},
]
## 2.1.22: niveles abisales: con esencia abisal (solo en ★★★★, ★★★★★ o mapas 9 a 12) cada estadística sube 2 niveles más que su tope
const NIVELES_ABISALES := 2

## Carencias según la varita inicial: poca regeneración, pocos PM o recarga lenta.
func carencias(id: int) -> Array:
	var l: Array = personaje(id).get("varitas", [])
	var w: Dictionary = varitas.get(int(l[0]) if not l.is_empty() else 0, {})
	if w.is_empty():
		return []
	var r: Array = []
	var poca_regen := float(w.get("mpRecovery", 10)) <= 9.0
	var pocos_pm := float(w.get("maxMP", 50)) <= 50.0
	if poca_regen:
		r.append_array(["pm_regen", "pm_regen_pct"])
	if pocos_pm:
		r.append("pm")
	if float(w.get("coolDown", 0.5)) >= 0.8 or float(w.get("shootInterval", 0.2)) >= 0.5:
		r.append("recarga_pct")
	if poca_regen or pocos_pm:
		r.append("coste_pm_pct")
	if float(w.get("damageCorrection", 100)) < 100.0:   # 2.1.26: varita de poco daño
		r.append("dano")
	return r

func entreno_nivel(id: int, clave: String) -> int:
	return int((progreso.entreno.get(str(id), {}) as Dictionary).get(clave, 0))

func _entreno_def(clave: String) -> Dictionary:
	for e in ENTRENO:
		if str(e.clave) == clave:
			return e
	return {}

func entreno_tope(id: int, clave: String) -> int:
	var d := _entreno_def(clave)
	if d.has("tope"):
		return int(d.tope)
	return 8 if clave in carencias(id) else 5

func _entreno_caro(clave: String) -> bool:
	return bool(_entreno_def(clave).get("caro", false))

## Multiplicador de precio: críticos x2, proyectiles extra x6
func _entreno_mult(clave: String) -> int:
	var d := _entreno_def(clave)
	return int(d.get("mult", 2 if bool(d.get("caro", false)) else 1))

func entreno_coste(id: int, clave: String) -> int:
	var c := (15 + 15 * entreno_nivel(id, clave)) * _entreno_mult(clave)
	return int(round(c * 0.6)) if clave in carencias(id) else c

func niveles_abisales(clave: String) -> int:
	return 0 if bool(_entreno_def(clave).get("sin_abisal", false)) else NIVELES_ABISALES

## 2.1.22: esencia abisal y niveles abisales (por encima del tope)
func extremo() -> bool:
	return estrellas >= 4 or mapa_id >= 9

func esencia() -> int:
	return int(progreso.get("esencia", 0))

func abisal_coste(id: int, clave: String) -> int:
	var extra := entreno_nivel(id, clave) - entreno_tope(id, clave)
	return (6 + 6 * extra) * _entreno_mult(clave)

## 2.1.23: pasivas exclusivas abisales, una compra por personaje con esencia
const PASIVAS_ABISALES := {
	"sobrecarga": {"nombre": "Sobrecarga arcana", "desc": "Con la varita llena de maná, sus hechizos hacen +15 % de daño.", "coste": 30},
	"aliento": {"nombre": "Segundo aliento", "desc": "Una vez por partida, al caer revives con el 30 % de la vida.", "coste": 40},
	"eco": {"nombre": "Eco del abismo", "desc": "Cada 10 bajas, el siguiente hechizo no gasta maná.", "coste": 35},
}

func tiene_abisal(id: int, k: String) -> bool:
	return k in (progreso.get("abisal", {}) as Dictionary).get(str(id), [])

## Las tres pasivas abisales: aura abisal en la partida
func abisal_completo(id: int) -> bool:
	return PASIVAS_ABISALES.keys().all(func(k): return tiene_abisal(id, k))

func comprar_pasiva_abisal(id: int, k: String) -> bool:
	var c := int(PASIVAS_ABISALES[k].coste)
	if tiene_abisal(id, k) or esencia() < c:
		return false
	progreso.esencia = esencia() - c
	if not (progreso.get("abisal") is Dictionary):
		progreso["abisal"] = {}
	if not (progreso.abisal.get(str(id)) is Array):
		progreso.abisal[str(id)] = []
	progreso.abisal[str(id)].append(k)
	guardar_progreso()
	return true

func entrenar_abisal(id: int, clave: String) -> bool:
	var tope := entreno_tope(id, clave)
	var n := entreno_nivel(id, clave)
	var c := abisal_coste(id, clave)
	if n < tope or n >= tope + niveles_abisales(clave) or esencia() < c:
		return false
	progreso.esencia = esencia() - c
	progreso.entreno[str(id)][clave] = n + 1
	guardar_progreso()
	return true

## Suma total por clave para la partida.
func entreno_total(id: int) -> Dictionary:
	var r := {}
	for e in ENTRENO:
		var n := entreno_nivel(id, str(e.clave))
		if n > 0:
			r[e.clave] = float(e.cant) * n
	return r

## Compra un nivel. Devuelve false si no alcanza o está al tope.
func entrenar(id: int, clave: String) -> bool:
	var c := entreno_coste(id, clave)
	if entreno_nivel(id, clave) >= entreno_tope(id, clave) or int(progreso.diamantes) < c:
		return false
	progreso.diamantes = int(progreso.diamantes) - c
	if not (progreso.entreno.get(str(id)) is Dictionary):
		progreso.entreno[str(id)] = {}
	progreso.entreno[str(id)][clave] = entreno_nivel(id, clave) + 1
	guardar_progreso()
	return true

func stat(k: String) -> float:
	return float(progreso.stats.get(k, 0.0))

func sumar_stat(k: String, v: float) -> void:
	progreso.stats[k] = stat(k) + v

func max_stat(k: String, v: float) -> void:
	progreso.stats[k] = maxf(stat(k), v)

func _cumple(tipo: String, n: float) -> bool:
	match tipo:
		"libre": return true
		"ganar_mapa": return mejor_estrella(int(n)) > 0
		"jugar_mapa": return progreso.jugados.has(int(n)) or progreso.jugados.has(float(n))
		"ganar_estrellas":
			for k in progreso.mapas:
				if int(progreso.mapas[k]) >= int(n):
					return true
			return false
		"todos_5":
			for i in range(1, mini(10, pisos.size()) + 1):   # los 10 pisos del mundo aéreo (no el extra)
				if mejor_estrella(i) < 5:
					return false
			return true
		"personajes": return pj_desbloqueados() >= int(n)
		"grimorio": return grimorio_pct() >= n
		"cines": return (progreso.get("cines", []) as Array).size() >= int(n)
		"aspectos": return (1 if str(progreso.get("aspecto", "")) != "" else 0) >= int(n)
	return stat(tipo) >= n

func pj_desbloqueado(id: int) -> bool:
	if opciones_libre():
		return true
	var p := personaje(id)
	if p.is_empty():
		return false
	var d: Dictionary = p.desbloqueo
	return str(d.tipo) == "libre" or (progreso.get("pj_abiertos", []) as Array).has(id) or (progreso.get("pj_abiertos", []) as Array).has(float(id))

func pj_desbloqueados() -> int:
	var n := 0
	for p in personajes:
		if pj_desbloqueado(int(p.id)):
			n += 1
	return n

func opciones_libre() -> bool:
	return bool(get_node("/root/Opciones").v.get("modo_libre", false)) if has_node("/root/Opciones") else false

## Revisa personajes y logros nuevos; devuelve los textos para avisar al jugador.
func revisar_desbloqueos() -> Array:
	var nuevos: Array = []
	if not progreso.has("pj_abiertos"):
		progreso["pj_abiertos"] = []
	for _vuelta in 2:
		for p in personajes:
			var id := int(p.id)
			var d: Dictionary = p.desbloqueo
			if str(d.tipo) != "libre" and not (progreso.pj_abiertos as Array).has(id) and _cumple(str(d.tipo), float(d.get("n", 0))):
				progreso.pj_abiertos.append(id)
				nuevos.append("Personaje desbloqueado: " + str(p.nombre))
	for l in logros:
		if not (progreso.logros as Array).has(str(l.id)) and _cumple(str(l.tipo), float(l.n)):
			progreso.logros.append(str(l.id))
			progreso.diamantes = int(progreso.diamantes) + int(l.premio)
			nuevos.append("Logro: %s (+%d ◆)" % [str(l.nombre), int(l.premio)])
	guardar_progreso()
	return nuevos

# ---------------------------------------------------------------- Nimiao, la chica monstruo (0.16)
func nodo_chica(id: int) -> Dictionary:
	for n in chica:
		if int(n.id) == id:
			return n
	return {}

func chica_activo(id: int) -> bool:
	return opciones_libre() or (progreso.chica as Array).has(id) or (progreso.chica as Array).has(float(id))

## Capas: la 1 pide 3 activaciones, la 2 seis y la 3 nueve.
func capa_abierta(capa: int) -> bool:
	return (progreso.chica as Array).size() >= 3 * capa or opciones_libre()

func puede_activar(id: int) -> bool:
	var n := nodo_chica(id)
	if n.is_empty() or chica_activo(id) or not capa_abierta(int(n.capa)):
		return false
	if int(n.previo) > 0 and not chica_activo(int(n.previo)):
		return false
	return int(progreso.nucleos) >= int(n.coste)

func activar_chica(id: int) -> bool:
	if not puede_activar(id):
		return false
	progreso.nucleos = int(progreso.nucleos) - int(nodo_chica(id).coste)
	progreso.chica.append(id)
	guardar_progreso()
	return true

var _bloqueadas_cache: Dictionary = {}
var _firma_chica := ""

## Familias de hechizos que no salen hasta activar su paquete con Nimiao.
func familia_bloqueada(f: Variant) -> bool:
	var firma := str(progreso.chica) + str(opciones_libre())
	if firma != _firma_chica:
		_firma_chica = firma
		_bloqueadas_cache.clear()
		for n in chica:
			if str(n.tipo) == "hechizos" and not chica_activo(int(n.id)):
				for fam in n.familias:
					_bloqueadas_cache[int(fam)] = true
	return _bloqueadas_cache.has(int(f))

func reliquia_bloqueada(id: int) -> bool:
	var rd: Dictionary = reliquias.get(id, {})
	if sin_fin and bool(rd.get("excluida_sin_fin", false)):
		return true
	if not sin_fin and bool(rd.get("solo_sin_fin", false)):
		return true
	for n in chica:
		if str(n.tipo) == "reliquias" and (n.reliquias as Array).has(id) and not chica_activo(int(n.id)):
			return true
	return false

func opciones_chica() -> int:
	var x := 0
	for n in chica:
		if str(n.tipo) == "opcion" and chica_activo(int(n.id)):
			x += 1
	return x

func puede_fijar() -> bool:
	for n in chica:
		if str(n.tipo) == "bloquear" and chica_activo(int(n.id)):
			return true
	return false

func limite_veto() -> int:
	var x := 0
	for n in chica:
		if str(n.tipo) == "vetar" and chica_activo(int(n.id)):
			x += 2
	return x

func vetada(f: Variant) -> bool:
	return (progreso.vetados as Array).has(int(f)) or (progreso.vetados as Array).has(float(f))

# ---------------------------------------------------------------- laboratorio (0.17)
func investigado(id: int) -> bool:
	return (progreso.lab as Array).has(id) or (progreso.lab as Array).has(float(id))

func investigacion(id: int) -> Dictionary:
	for x in laboratorio:
		if int(x.id) == id:
			return x
	return {}

func puede_investigar(id: int) -> bool:
	var x := investigacion(id)
	if x.is_empty() or investigado(id):
		return false
	if int(x.previo) > 0 and not investigado(int(x.previo)):
		return false
	return int(progreso.diamantes) >= int(x.coste)

func investigar(id: int) -> bool:
	if not puede_investigar(id):
		return false
	progreso.diamantes = int(progreso.diamantes) - int(investigacion(id).coste)
	progreso.lab.append(id)
	guardar_progreso()
	return true

## El mayor valor investigado de un efecto (0 si no hay ninguno).
func lab(efecto: String) -> int:
	var v := 0
	for x in laboratorio:
		if str(x.efecto) == efecto and investigado(int(x.id)):
			v = maxi(v, maxi(1, int(x.int1)))
	return v

func lab_atajo(piso: int) -> bool:
	for x in laboratorio:
		if str(x.efecto) == "atajo" and investigado(int(x.id)) and ((x.pisos as Array).has(piso) or (x.pisos as Array).has(float(piso))):
			return true
	return false

# ---------------------------------------------------------------- misiones por mapa (0.12)
func misiones(mapa_n: int) -> Array:
	var p := 20 + 10 * mapa_n
	return [
		{"id": "m%d_ganar" % mapa_n, "texto": "Gana el mapa", "premio": p},
		{"id": "m%d_sinpoc" % mapa_n, "texto": "Gana sin beber pociones", "premio": p + 20},
		{"id": "m%d_bajas" % mapa_n, "texto": "Derrota a %d enemigos en una partida aquí" % (1500 + 500 * mapa_n), "premio": p + 10, "n": 1500 + 500 * mapa_n},
		{"id": "m%d_desafio" % mapa_n, "texto": "Gana con al menos un desafío activo", "premio": p + 30},
		{"id": "m%d_estrellas" % mapa_n, "texto": "Gana con ★★★★", "premio": p + 40},
	]

func mision_hecha(id: String) -> bool:
	return (progreso.misiones as Array).has(id)

## Revisa las misiones del mapa al terminar; devuelve los textos de las cumplidas ahora.
func revisar_misiones(mapa_n: int, victoria: bool, bajas_n: int, pociones_n: int) -> Array:
	var r: Array = []
	for m in misiones(mapa_n):
		if mision_hecha(str(m.id)):
			continue
		var ok := false
		match str(m.id).get_slice("_", 1):
			"ganar": ok = victoria
			"sinpoc": ok = victoria and pociones_n == 0
			"bajas": ok = bajas_n >= int(m.n)
			"desafio": ok = victoria and desafios.values().has(true)
			"estrellas": ok = victoria and estrellas >= 4
		if ok:
			progreso.misiones.append(str(m.id))
			progreso.diamantes = int(progreso.diamantes) + int(m.premio)
			r.append("Misión: %s (+%d ◆)" % [str(m.texto), int(m.premio)])
	return r

# ---------------------------------------------------------------- Grimorio
func ver(cat: String, id: Variant) -> void:
	if not progreso.vistos.has(cat):
		progreso.vistos[cat] = []
	var k := str(id)
	if not (progreso.vistos[cat] as Array).has(k):
		progreso.vistos[cat].append(k)

func visto(cat: String, id: Variant) -> bool:
	return progreso.vistos.has(cat) and (progreso.vistos[cat] as Array).has(str(id))

func total_grimorio() -> Dictionary:
	var pers: int = 0
	for r in reliquias:
		if not bool(reliquias[r].get("personaje", false)):
			pers += 1
	return {"hechizos": familias.size(), "varitas": varitas.size(), "reliquias": pers, "pociones": pociones.size(), "enemigos": enemigos.size()}

func grimorio_pct() -> float:
	var tot := 0
	var vis := 0
	var t := total_grimorio()
	for c in t:
		tot += int(t[c])
		vis += mini(int(t[c]), (progreso.vistos.get(c, []) as Array).size())
	return 100.0 * vis / maxf(1.0, tot)
