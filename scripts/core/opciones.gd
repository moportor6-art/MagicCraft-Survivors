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
}
const ARCHIVO := "user://opciones.json"

func _ready() -> void:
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
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED if int(v.fps_max) == 0 else DisplayServer.VSYNC_ENABLED)
	Sonido.volumen_musica = linear_to_db(maxf(0.001, float(v.musica))) + float(Datos.b("audio", "musica_db", -8))
	Sonido.volumen_efectos = linear_to_db(maxf(0.001, float(v.efectos))) + float(Datos.b("audio", "efectos_db", -4))
	Sonido.ajustar_musica()

func vibrar(ms: int) -> void:
	if bool(v.vibracion) and OS.get_name() == "Android":
		Input.vibrate_handheld(ms)
