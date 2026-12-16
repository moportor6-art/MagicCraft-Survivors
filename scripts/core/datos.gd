extends Node
## Carga los datos originales convertidos (data/*.json) y el balance del survivor.

var balance: Dictionary = {}
var hechizos: Dictionary = {}        # id -> datos (cada nivel tiene su id: 10011, 10012, 10013)
var familias: Dictionary = {}        # familia -> [ids por nivel]
var varitas: Dictionary = {}         # id -> datos
var reliquias: Dictionary = {}       # id -> datos
var enemigos: Dictionary = {}        # clave -> datos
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
