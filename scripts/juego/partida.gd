extends Node2D
## Partida de 30 minutos en el primer piso (tema 3 del original: bosque de setas y velas).

const PX := 64.0
## Las clases nuevas desde la 0.2 se cargan con preload: la APK 0.2 no conoce sus class_name.
const INVOCACION := preload("res://scripts/juego/invocacion.gd")
const EVENTO := preload("res://scripts/juego/evento.gd")
const CELDA := 128.0

var jugador: Jugador
var camara: Camera2D
var hud: Node
var varitas: Array[Varita] = []
var varitas_guardadas: Array[Varita] = []
var invocaciones: Array = []
var bolsa: Array[int] = []          # hechizos sin colocar
var _pos_antes := Vector2.ZERO
var enemigos: Array[Enemigo] = []
var proyectiles: Array[Proyectil] = []
var _pool_proy: Array[Proyectil] = []
var _pool_chispas: Array[Sprite2D] = []
var _pool_numeros: Array[Label] = []
var balas: Array = []          # balas enemigas: {nodo, vel, vida}
var botin: Array = []          # {nodo, tipo, valor}
var reliquias: Dictionary = {} # id -> nivel
var rel: Dictionary = {}       # estadísticas sumadas de reliquias
var dano_critico := 200.0
var calidad_estelas: bool:
	get: return bool(Opciones.v.estelas)
var ajustes_sangre: bool:
	get: return bool(Opciones.v.sangre)

var tiempo := 0.0
var nivel := 1
var exp := 0.0
var exp_siguiente := 6.0
var oro := 0
var _oro_resto := 0.0   # 2.1.5: medias monedas acumuladas
var bajas := 0
var dano_total := 0.0
var en_pausa := false
var terminada := false
var mejoras_pendientes := 0
var cofres_pendientes := 0
var _grid: Dictionary = {}
var _spawn_t := 0.0
var _elite_t := 0.0
var _jefes_hechos: Dictionary = {}
var _jefe_final: Enemigo = null
var _capa_suelo: Node2D
var _capa_manchas: Node2D
var _manchas: Array = []
var _restos: Array = []
var _capa_deco: Node2D
var rompibles = null   # 2.1.16: objetos rompibles del original (ver rompibles.gd)
var _capa_mundo: Node2D
var _capa_fx: Node2D
var _deco_chunks: Dictionary = {}
var _suelo: Sprite2D
var _numeros := 0
var _cuadro := 0
var _brasas_t := 0.0
var entrada_tactil := Vector2.ZERO
var apuntado_manual := Vector2.ZERO   # 0.13: joystick derecho o stick derecho del mando
var duracion := 1800.0
# 0.8/0.9: mapa elegido, eventos, bendiciones y el Segador
var mapa: Dictionary = {}
var eventos: Array = []
var _evento_t := 40.0
var bendiciones: Dictionary = {}   # dano, vida, velocidad, critico (estatuas, pociones...)
var maldicion_t := 0.0
var segador: Enemigo = null
var _deco_lista: Array = []
var _deco_ruta := ""
# 0.6: pociones, tienda y efectos de reliquias en vivo
var pociones: Array[int] = []
var pociones_max := 3
var vida_permanente := 0.0
var revivir_usados := 0
var invisible_t := 0.0
var despertar_t := 0.0
var descuento := false
var _firma_dinamica := ""
var _min_t := 60.0
var _snap_t := 60.0
var _sin_dano_t := 0.0
var _rapidez_t := 0.0
var _rapidez_pct := 0.0
var _quieto_t := 0.0
var _cuenta_muertes := 0
var ultimo_proyectil: Proyectil = null   # 2.1.18.4: la Cadena de rayos se enlaza con el hechizo anterior
var _duendes: Array = []   # 2.1.18.1: {n, linea, estado, obj, t, cd, pos}
var _mercader_minutos := [3.0, 8.0, 13.0, 18.0, 23.0, 28.0]
var tienda_abierta := false
# 0.11: personaje, estadísticas y Grimorio
var personaje: Dictionary = {}
var jefes_muertos := 0
var _eco := {"listo": false, "bajas": 0}   # 2.1.23: Eco del abismo
var esencia_partida := 0   # 2.1.22: esencia abisal ganada (solo ★★★★, ★★★★★ o mapas 9 a 12)
var pociones_bebidas := 0
var reliquias_ganadas := 0
var _vistos: Dictionary = {"hechizos": {}, "varitas": {}, "reliquias": {}, "pociones": {}, "enemigos": {}}
var _pj_t := 0.0
var _pj_t2 := 0.0
var _boti_cuenta := 0
var _segador_t := 0.0
var resumen_meta: Dictionary = {}
var fijadas: Array = []
# 0.17: monitor de daño, grupos de reliquias
var dano_por_familia: Dictionary = {}
var _fuente := -1
var grupos_activos: Array = []
var _escudo_prev := 0.0
var reciclajes := 0
# 0.18
var _reabrir: Array = []      # Gafas de erudito / Segundo cerebro: elegir otra de las mismas opciones
var trampas: Array = []
var _trampa_t := 12.0
var en_telarana := false
var sf: Node = null   # 0.19: modo Sin Fin
# 1.0: Mundo completo (los 10 pisos seguidos con el mismo personaje y la misma build)
const MUNDO_RITMO := 2.0      # cada piso dura 15 min reales = los 30 min de contenido del piso

## El piso 1 va más despacio (20 min): es el único en el que empiezas sin build.
func ritmo_mundo() -> float:
	return 1.5 if Datos.mapa_id == 1 else MUNDO_RITMO
var tiempo_piso := 0.0
var en_final := false
var _final_jefe: Enemigo = null
var _secreto: Enemigo = null
var _mundo_hecho := false
var _dano_hist: Array = []     # 1.0: [tiempo, daño total] cada 10 s, para medir tu daño por segundo
var _dano_hist_t := 0.0
var _jefes_t: Dictionary = {}
# 1.1: cinemáticas en cola (se pausan la partida mientras duran)
var _cola_cine: Array = []
var _en_cine := false
var _pausa_antes_cine := false
var cl: Node = null   # 1.1: modo clásico por salas
var _cargada := false
var _blanco: Enemigo = null   # 2.1.17: blanco de las varitas cuando apuntan a un objeto rompible (no es un enemigo de verdad)
var objetivo_puntero: Node2D = null   # 1.2: enemigo al que apuntan tus varitas (lleva el puntero)
var _puntero: Sprite2D
var _mira: Sprite2D
var _reliq_vis_t := 0.0
# 2.0: llaves (recurso del original) y efectos de las reliquias, pociones y maldiciones añadidas
var llaves := 0
var _levita_t := 0.0
var _timidez_t := 0.0
var _disparo_t := 0.0
var _apuesta_herido := false
var _pandora_t := 60.0
var _raton_t := 0.0        # 2.1: el ratón se movió hace poco (apuntado con el ratón en PC)   # 1.0: tiempo de pelea de cada jefe (se debilita si se alarga)   # 0.16: cartas fijadas (Bloqueo de hechizos de Nimiao)
# 0.14: maldiciones (id -> acumulaciones)
var maldiciones: Dictionary = {}
var _rigidez_t := -3.0
var _bomba_t := 15.0
var _reloj_t := 10.0
var _hist_pos: Array = []
var _ultima_dir := Vector2.RIGHT
var _ceguera: ColorRect
var _cerrada := false

var auto_pociones: Node = null
var fx_orig: Node2D = null   # 2.1.8: partículas originales de los hechizos (estilo "Original")   # 2.1.7: pociones automáticas

func _ready() -> void:
	auto_pociones = preload("res://scripts/juego/auto_pociones.gd").new()
	auto_pociones.partida = self
	add_child(auto_pociones)
	randomize()
	duracion = float(Datos.b("partida", "duracion_seg", 1800))
	dano_critico = float(Datos.b("combate", "dano_critico", 200))
	_capa_suelo = Node2D.new(); add_child(_capa_suelo)
	_capa_manchas = Node2D.new(); add_child(_capa_manchas)
	_capa_deco = Node2D.new(); _capa_deco.y_sort_enabled = true; add_child(_capa_deco)
	rompibles = preload("res://scripts/juego/rompibles.gd").new(self)   # 2.1.16
	_capa_mundo = Node2D.new(); _capa_mundo.y_sort_enabled = true; add_child(_capa_mundo)
	_capa_fx = Node2D.new(); add_child(_capa_fx)
	fx_orig = preload("res://scripts/juego/fx_original.gd").new()   # 2.1.8: partículas originales
	_capa_fx.add_child(fx_orig)
	Datos.preparar_sin_fin(Datos.sin_fin)
	if (Datos.sin_fin or Datos.recorrido()) and Datos.partida_a_cargar.is_empty():
		Datos.mapa_id = 1
	mapa = _mapa_actual()
	var tema := str(mapa.get("tema", "bosque"))
	_suelo = Sprite2D.new()
	_poner_tema(tema)
	_capa_suelo.add_child(_suelo)
	if Datos.sin_fin:
		sf = preload("res://scripts/juego/sin_fin.gd").new()
		sf.partida = self
		add_child(sf)
	elif Datos.clasico:
		cl = load("res://scripts/juego/clasico.gd").new()
		cl.partida = self
		_capa_fx.add_child(cl)
	_ready_resto()

func _mapa_actual() -> Dictionary:
	var m: Dictionary = Datos.mapa().duplicate()
	if Datos.sin_fin:
		m["nombre"] = "Sin Fin"
		m["jefes"] = []
	elif Datos.mundo:
		m["nombre"] = "Mundo · Piso %d: %s" % [int(m.get("id", 1)), str(m.get("nombre", ""))]
	elif Datos.clasico:
		m["nombre"] = "Clásico · Piso %d: %s" % [int(m.get("id", 1)), str(m.get("nombre", ""))]
		m["jefes"] = []
	return m

## 0.19: en Sin Fin el bioma cambia cada 5 oleadas.
func cambiar_tema() -> void:
	mapa = _mapa_actual()
	_poner_tema(str(mapa.get("tema", "bosque")))
	for k in _deco_chunks.keys():
		(_deco_chunks[k] as Node2D).queue_free()
	_deco_chunks.clear()
	if rompibles:
		rompibles.vaciar()
		rompibles.rotos.clear()
	for t in trampas:
		if is_instance_valid(t):
			t.queue_free()
	trampas.clear()
	Sonido.musica(musica_mapa())
	Sonido.ambiente(str(mapa.get("ambiente", "")))
	hud.aviso(str(Datos.mapa().get("nombre", "")))

func _poner_tema(tema: String) -> void:
	if tema == "bosque":
		_suelo.texture = Datos.tex("res://assets/mapa/suelo0.png")
		_deco_lista = DECO
		_deco_ruta = "res://assets/mapa/deco/%s.png"
	else:
		_suelo.texture = Datos.tex("res://assets/mapa/%s/suelo.png" % tema)
		var dj: Variant = Datos._leer("res://assets/mapa/%s/deco.json" % tema)
		_deco_lista = dj if dj is Array else DECO_TEMAS.get(tema, [])
		_deco_ruta = "res://assets/mapa/" + tema + "/deco/%s.png"
	_suelo.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_suelo.region_enabled = true
	_suelo.region_rect = Rect2(0, 0, 4096, 4096)
	_suelo.modulate = TINTE_TEMA.get(tema, Color(0.82, 0.86, 0.8))

func _ready_resto() -> void:
	jugador = Jugador.new()
	_capa_mundo.add_child(jugador)
	jugador.murio.connect(_derrota)
	jugador.absorber = _barrera
	jugador.revivido.connect(func():
		revivir_usados += 1
		Sonido.efecto("SE_Relic_Resurgence"))
	jugador.danado.connect(func(_d):
		_al_recibir_dano()
		for v in varitas:
			v.evento(8)
		Opciones.vibrar(40)
		if hud: hud.sacudir())
	camara = Camera2D.new()
	camara.position_smoothing_enabled = true
	camara.position_smoothing_speed = 9.0
	jugador.add_child(camara)
	# personaje (conjunto del original): su varita según el nivel y su reliquia
	personaje = Datos.personaje()
	var nv := Datos.nivel_pj(int(personaje.get("id", 1)))
	var lista_v: Array = personaje.get("varitas", [])
	var vid := int(lista_v[mini(nv, lista_v.size()) - 1]) if not lista_v.is_empty() else int(Datos.b("varita", "varita_inicial", 1))
	if not Datos.varitas.has(vid):
		vid = int(Datos.b("varita", "varita_inicial", 1))
	varitas.append(Varita.new(vid))
	if int(personaje.get("id", 0)) == 13 and Datos.partida_a_cargar.is_empty():   # 2.1.28: Árbol del Gunmancer
		load("res://scripts/core/arbol_gm.gd").aplicar(self)
	if not Datos.sin_fin and not Datos.progreso.jugados.has(int(mapa.get("id", 1))):
		Datos.progreso.jugados.append(int(mapa.get("id", 1)))
	Datos.sumar_stat("partidas_empezadas", 1)
	exp_siguiente = float(Datos.b("experiencia", "base", 6))
	var rid := int(personaje.get("reliquia", 0))
	if rid > 0 and Datos.reliquias.has(rid):
		reliquias[rid] = mini(nv, int(Datos.reliquias[rid].max))
		if str(Datos.reliquias[rid].efecto) == "pj_runico":
			for i in 2:
				mejorar_reliquia_al_azar()
	_recalcular_reliquias()
	hud = preload("res://scripts/ui/hud.gd").new()
	hud.partida = self
	add_child(hud)
	if cl:
		cl.crear_mapa_ui(hud)
		if Datos.partida_a_cargar.is_empty():
			cl.nuevo_piso()
	if Datos.desafios.get("contrarreloj", false):
		duracion = 900.0
	if Datos.modo == "pesadilla" and Datos.partida_a_cargar.is_empty():
		ganar_maldicion()
	if Datos.partida_a_cargar.is_empty():
		cofres_pendientes += Datos.lab("llavero")
		if not Datos.sin_fin and Datos.lab_atajo(int(mapa.get("id", 1))):
			mejoras_pendientes += 2
		_sacar_del_baul()
	if not Datos.partida_a_cargar.is_empty():
		_cargada = true
		cargar_estado(Datos.partida_a_cargar)
		Datos.partida_a_cargar = {}
		if sf or Datos.recorrido():
			cambiar_tema()
	if Datos.partida_a_cargar.is_empty() and not _cargada:
		call_deferred("_cines_inicio")
	hud.ayuda_teclas()
	_puntero = Sprite2D.new()
	_puntero.texture = Datos.textura_puntero()
	_puntero.z_index = 50
	_puntero.visible = false
	if _puntero.texture:
		_puntero.scale = Vector2.ONE * (0.75 * PX / maxf(_puntero.texture.get_width(), _puntero.texture.get_height()))
	_puntero.modulate = Color(1, 1, 1, 0.9)
	_capa_fx.add_child(_puntero)
	# 2.1.1: en el móvil el objetivo se marca con una mira discreta (la carita del puntero es el cursor del ratón en PC)
	_mira = Sprite2D.new()
	_mira.texture = Datos.tex("res://assets/fx/circle_chunkyborder.png")
	_mira.z_index = 50
	_mira.visible = false
	_mira.modulate = Color(1.0, 0.35, 0.3, 0.75)
	_capa_fx.add_child(_mira)
	get_viewport().size_changed.connect(_ajustar_zoom)
	_ajustar_zoom()
	Sonido.musica(musica_mapa())
	Sonido.ambiente(str(mapa.get("ambiente", "")))

# ---------------------------------------------------------------- 2.1.7: lo que sobra al terminar (baúl o venta)
## Al acabar la partida, lo que te sobra se guarda en el baúl para la siguiente (pociones y llaves, con tope)
## o se vende barato por diamantes. El oro y los hechizos de la bolsa no se pueden guardar: solo venderse.
## Precios a propósito bajos: un puñado de diamantes por partida como mucho.
const BAUL_POCIONES := 3
const BAUL_LLAVES := 2
const PRECIO_POCION := 1         # ◆ por poción
const PRECIO_LLAVE := 1          # ◆ por llave
const ORO_POR_DIAMANTE := 50     # monedas por ◆ (como mucho 4 ◆)
const HECHIZOS_POR_DIAMANTE := 3 # hechizos de la bolsa por ◆ (como mucho 2 ◆)
var sobrante_resuelto := false
var sobrante_texto := ""

func sobrante() -> Dictionary:
	return {"pociones": Array(pociones), "llaves": int(llaves), "oro": int(oro), "hechizos": bolsa.size()}

func _venta(n_pociones: int, n_llaves: int, oro_v: int, hechizos: int) -> int:
	return n_pociones * PRECIO_POCION + n_llaves * PRECIO_LLAVE + mini(4, oro_v / ORO_POR_DIAMANTE) + mini(2, hechizos / HECHIZOS_POR_DIAMANTE)

## Cuánto dan: "vender" todo, o "guardar" (pociones y llaves al baúl hasta el tope, el resto se vende)
func precio_sobrante(como: String) -> int:
	var s := sobrante()
	if como == "vender":
		return _venta((s.pociones as Array).size(), s.llaves, s.oro, s.hechizos)
	var hueco_p := maxi(0, BAUL_POCIONES - (Datos.progreso.get("baul", {}).get("pociones", []) as Array).size())
	var hueco_l := maxi(0, BAUL_LLAVES - int(Datos.progreso.get("baul", {}).get("llaves", 0)))
	return _venta(maxi(0, (s.pociones as Array).size() - hueco_p), maxi(0, int(s.llaves) - hueco_l), s.oro, s.hechizos)

func resolver_sobrante(como: String) -> String:
	if sobrante_resuelto:
		return sobrante_texto
	sobrante_resuelto = true
	var s := sobrante()
	var dia := precio_sobrante(como)
	var guardadas := 0
	var llaves_g := 0
	if como == "guardar":
		if not Datos.progreso.has("baul") or not Datos.progreso.baul is Dictionary:
			Datos.progreso["baul"] = {"pociones": [], "llaves": 0}
		var b: Dictionary = Datos.progreso.baul
		var lp: Array = b.get("pociones", [])
		for id in s.pociones:
			if lp.size() < BAUL_POCIONES:
				lp.append(int(id))
				guardadas += 1
		b["pociones"] = lp
		llaves_g = mini(int(s.llaves), maxi(0, BAUL_LLAVES - int(b.get("llaves", 0))))
		b["llaves"] = int(b.get("llaves", 0)) + llaves_g
	Datos.progreso.diamantes = int(Datos.progreso.diamantes) + dia
	Datos.guardar_progreso()
	pociones.clear()
	llaves = 0
	var partes: Array = []
	if guardadas > 0 or llaves_g > 0:
		partes.append("Al baúl: " + _cuantas(guardadas, llaves_g))
	if dia > 0:
		partes.append("Vendido: +%d ◆" % dia)
	sobrante_texto = " · ".join(partes) if not partes.is_empty() else "No te sobró nada que guardar o vender"
	return sobrante_texto

## Al empezar: lo del baúl entra en la partida (las pociones que no quepan se quedan en el baúl)
func _sacar_del_baul() -> void:
	var b: Dictionary = Datos.progreso.get("baul", {})
	if b.is_empty():
		return
	var lp: Array = b.get("pociones", [])
	var n := 0
	while not lp.is_empty() and pociones.size() < pociones_max:
		var id := int(lp.pop_front())
		if Datos.pociones.has(id):
			pociones.append(id)
			n += 1
	var ll := int(b.get("llaves", 0))
	if ll > 0:
		cambiar_llaves(ll)
	b["pociones"] = lp
	b["llaves"] = 0
	Datos.guardar_progreso()
	if n > 0 or ll > 0:
		hud.aviso("Del baúl: " + _cuantas(n, ll))

func _cuantas(n_p: int, n_l: int) -> String:
	var l: Array = []
	if n_p > 0: l.append("%d poción%s" % [n_p, "" if n_p == 1 else "es"])
	if n_l > 0: l.append("%d llave%s" % [n_l, "" if n_l == 1 else "s"])
	return " y ".join(l)

func _exit_tree() -> void:
	_fin_parada()
	if _blanco and is_instance_valid(_blanco):
		_blanco.free()   # 2.1.14: nunca dejar el juego frenado
	# si se sale de la partida terminada sin elegir, se guarda en el baúl lo que quepa y se vende el resto
	if _cerrada and not sobrante_resuelto:
		resolver_sobrante("guardar")

func musica_mapa() -> String:
	return str(mapa.get("musica", "BGM_Chapter1"))

func _ajustar_zoom() -> void:
	var s := get_viewport_rect().size
	var z := float(Datos.b("mundo", "zoom_vertical" if s.y > s.x else "zoom_horizontal", 1.0))
	z /= 1.0 + 0.12 * float(rel.get("vision", 0))
	camara.zoom = Vector2(z, z)

func pos_jugador() -> Vector2:
	return jugador.position

# ---------------------------------------------------------------- bucle
func _process(delta: float) -> void:
	if _parada_hasta > 0 and Time.get_ticks_usec() >= _parada_hasta:
		_fin_parada()
	if en_pausa or terminada:
		return
	delta = minf(delta, 0.05)
	tiempo += delta
	tiempo_piso += delta
	if auto_pociones:
		auto_pociones.paso(delta)
	enemigos = enemigos.filter(func(x): return is_instance_valid(x) and x.vivo)
	_cuadro += 1
	_rehacer_grid()
	var entrada := entrada_tactil
	# mando: stick izquierdo mueve, stick derecho apunta
	var zm := float(Opciones.v.get("zona_muerta_mando", 0.2))
	var mi := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
	if mi.length() > zm:
		entrada = mi.limit_length(1.0)
	var md := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if md.length() > zm:
		apuntado_manual = md.normalized()
	elif not Input.get_connected_joypads().is_empty() and hud and not hud.apuntando():
		apuntado_manual = Vector2.ZERO
	# 2.1: en PC apuntas con el ratón (al moverlo o con el clic izquierdo pulsado)
	if Opciones.es_pc() and bool(Opciones.v.get("apuntado_raton", true)) and DisplayServer.get_name() != "headless":
		_raton_t = maxf(0.0, _raton_t - delta)
		if _raton_t > 0.0 or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			var dm := get_global_mouse_position() - jugador.position
			if dm.length() > 8.0:
				apuntado_manual = dm.normalized()
	var kb := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if rel.has("m_friccion") and entrada == Vector2.ZERO and kb == Vector2.ZERO:
		entrada = _ultima_dir * 0.35
	if kb.length() > 0.1:
		entrada = kb
	if mov_invertido > 0.0:
		mov_invertido -= delta
		entrada = -entrada
	jugador.mover(delta, entrada, mult_velocidad())
	_medir_dps()
	_actualizar_suelo()
	_spawns(delta)
	_varitas(delta)
	_mover_enemigos(delta)
	for pr in proyectiles:
		_fuente = int(pr.p.get("familia", -1)) if pr.p is Dictionary else -1
		pr.actualizar(delta)
	_fuente = -1
	for inv in invocaciones:
		if not is_instance_valid(inv):
			continue
		_fuente = int(inv.p.get("familia", -1))
		inv.actualizar(delta)
	_fuente = -1
	invocaciones = invocaciones.filter(func(x): return is_instance_valid(x) and x.vivo)
	_limpiar_proyectiles()
	if _puntero:
		var ok: bool = objetivo_puntero != null and is_instance_valid(objetivo_puntero) and objetivo_puntero.vivo
		var marca := Opciones.marca_objetivo()
		_puntero.visible = ok and marca == "cara"
		_mira.visible = ok and marca == "mira"
		if ok and marca == "cara":
			# el puntero del original es una carita: flota sobre el objetivo
			_puntero.position = objetivo_puntero.position + Vector2(0, -0.9 * PX + sin(tiempo * 5.0) * 4.0)
		elif ok and marca == "mira":
			var r: float = maxf(0.5, float(objetivo_puntero.get("radio"))) * PX * 2.4
			_mira.position = objetivo_puntero.position + Vector2(0, -r * 0.35)
			_mira.scale = Vector2.ONE * (r / maxf(1.0, _mira.texture.get_width())) * (1.0 + sin(tiempo * 6.0) * 0.06)
			_mira.rotation = tiempo * 1.5
	# 2.1.1: las reliquias se ven puestas en el mago (como en el original)
	_reliq_vis_t -= delta
	if _reliq_vis_t <= 0.0:
		_reliq_vis_t = 0.5
		jugador.poner_reliquias(reliquias if bool(Opciones.v.get("reliquias_visibles", true)) else {})
	_balas(delta)
	_botin(delta)
	_reliquias_activas(delta)
	_eventos(delta)
	_mercader(delta)
	_reliquias_vivas(delta)
	_frases_enemigos(delta)
	if maldicion_t > 0.0:
		maldicion_t -= delta
	_levita_t = maxf(0.0, _levita_t - delta)
	_timidez_t = maxf(0.0, _timidez_t - delta)
	_disparo_t = maxf(0.0, _disparo_t - delta)
	if sf == null and cl == null and not en_final and minuto() * 60.0 >= duracion and _jefe_final == null and _jefes_hechos.size() >= 3:
		_victoria()
	if en_final:
		_mundo_final()
	if sf == null:
		_debilitar_jefes(delta)
	_dano_hist_t -= delta
	if _dano_hist_t <= 0.0:
		_dano_hist_t = 10.0
		_dano_hist.append([tiempo, dano_total])
		if _dano_hist.size() > 13:
			_dano_hist.pop_front()
	if (mejoras_pendientes > 0 or cofres_pendientes > 0) and not _en_cine:
		_abrir_mejora()

func _input(ev: InputEvent) -> void:
	if ev is InputEventMouseMotion:
		_raton_t = 2.5

func _rehacer_grid() -> void:
	_grid.clear()
	for e in enemigos:
		var c := Vector2i(floori(e.position.x / CELDA), floori(e.position.y / CELDA))
		if not _grid.has(c):
			_grid[c] = []
		_grid[c].append(e)

func enemigos_cerca(pos: Vector2, r: float) -> Array:
	var res: Array = []
	var a := Vector2i(floori((pos.x - r) / CELDA), floori((pos.y - r) / CELDA))
	var b := Vector2i(floori((pos.x + r) / CELDA), floori((pos.y + r) / CELDA))
	for x in range(a.x, b.x + 1):
		for y in range(a.y, b.y + 1):
			var l: Variant = _grid.get(Vector2i(x, y))
			if l:
				# la rejilla se rehace al inicio de cada cuadro con enemigos válidos
				res.append_array(l)
	return res

## Primer enemigo que toca un círculo (radio en píxeles), sin crear listas: lo usan los proyectiles cada cuadro.
func choque_en(pos: Vector2, r: float, golpeados: Dictionary) -> Enemigo:
	var m := r + 60.0
	var x0 := floori((pos.x - m) / CELDA)
	var x1 := floori((pos.x + m) / CELDA)
	var y0 := floori((pos.y - m) / CELDA)
	var y1 := floori((pos.y + m) / CELDA)
	for x in range(x0, x1 + 1):
		for y in range(y0, y1 + 1):
			var l: Variant = _grid.get(Vector2i(x, y))
			if l == null:
				continue
			for e in l:
				var rr: float = r + e.radio * PX
				if e.position.distance_squared_to(pos) > rr * rr or not e.vivo or e._altura > 40.0:
					continue
				if golpeados.has(e.get_instance_id()):
					continue
				return e
	return null

func enemigo_mas_cercano(pos: Vector2, r: float, excluir: Dictionary = {}) -> Enemigo:
	var mejor: Enemigo = null
	var md := r * r
	for e: Enemigo in enemigos_cerca(pos, r):
		if not e.vivo or excluir.has(e.get_instance_id()):
			continue
		var d := e.position.distance_squared_to(pos)
		if d < md:
			md = d
			mejor = e
	return mejor

# ---------------------------------------------------------------- suelo y decorado
func _actualizar_suelo() -> void:
	var p := jugador.position
	# 2.1.10: el suelo se recoloca a saltos del tamaño de SU textura. Antes era siempre 512 px y los suelos de
	# 1024 px (mapa 2 en adelante) se desplazaban media baldosa al cruzar cada línea: parecía que el terreno
	# (y el personaje) daba saltos.
	var tw := float(_suelo.texture.get_width()) if _suelo.texture else 512.0
	var t := tw * ceilf(512.0 / maxf(1.0, tw))
	_suelo.position = Vector2(floorf(p.x / t) * t, floorf(p.y / t) * t)
	var ch := Vector2i(floori(p.x / 1024.0), floori(p.y / 1024.0))
	for x in range(ch.x - 2, ch.x + 3):
		for y in range(ch.y - 2, ch.y + 3):
			var k := Vector2i(x, y)
			if not _deco_chunks.has(k):
				_deco_chunks[k] = _crear_chunk(k)
	for k in _deco_chunks.keys():
		if absi(k.x - ch.x) > 3 or absi(k.y - ch.y) > 3:
			(_deco_chunks[k] as Node2D).queue_free()
			_deco_chunks.erase(k)
			if rompibles:
				rompibles.quitar_chunk(k)

const TINTE_TEMA := {"bosque_rojo": Color(0.85, 0.8, 0.8), "cripta_honda": Color(0.75, 0.72, 0.8), "ruinas_cristal": Color(0.8, 0.85, 0.88), "templo_azul": Color(0.8, 0.86, 0.95), "abismo_hondo": Color(0.85, 0.82, 0.95), "cripta": Color(0.78, 0.76, 0.8), "ruinas": Color(0.85, 0.75, 0.78), "templo": Color(0.8, 0.82, 0.92), "abismo": Color(0.82, 0.78, 0.92)}
const DECO_TEMAS := {
	"cripta": ["T0_D1_1", "T0_D1_2", "T0_D1_3", "T0_D2_1", "T0_D2_2", "T0_D2_3", "T0_D3_0", "T0_D3_1", "T0_D3_2", "T0_D3_3", "T0_D2_H1", "T0_D2_H2"],
	"ruinas": ["T6_D1_1", "T6_D1_2", "T6_D1_3", "T6_D3_1_Full", "T6_D3_2_Full", "T6_D3_1_Null", "T22_D1_1", "T22_D1_2", "T22_D3_1_Full", "T22_D3_2_Full"],
	"templo": ["T8_D1_1", "T8_D1_2", "T8_D2_1", "T8_D2_2", "T8_D3_0", "T8_D3_1", "T8_Ornament_1", "T8_Ornament_3", "T8_Ornament_4", "T9_D2_1", "T9_D3_1", "T9_Ornament_3"],
	"abismo": ["T12_D2_1", "T12_D2_2", "T12_D2_3", "T12_Ornament_2", "T12_Ornament_3", "T12_Ornament_6", "T12_Ornament_8", "T12_Ornament_10", "T11_SO1_1", "T11_SO1_2", "T11_D1_1_H"],
}
const DECO := ["d4_1", "d4_2", "d4_3", "d4_fruit", "d2_21", "d2_22", "d2_23", "d2_11", "d2_12", "d1_1", "d1_2", "d2_1", "d2_2", "thick", "d2_h11", "d2_h14", "d2_h21", "d2_h22"]
func _crear_chunk(k: Vector2i) -> Node2D:
	var n := Node2D.new()
	_capa_deco.add_child(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(k)
	for i in rng.randi_range(2, 5):
		if _deco_lista.is_empty():
			break
		var nombre: String = _deco_lista[rng.randi() % _deco_lista.size()]
		# 2.1.16: los que se rompen en el original tienen vida y premio (decidido al aparecer, como allí)
		var R = preload("res://scripts/juego/rompibles.gd")
		var clase: String = R.clase_de(nombre)
		var prem: Dictionary = rompibles.premio(clase, R.tema_de(nombre, str(mapa.get("tema", ""))), rng) if clase != "" and rompibles else {}
		if nombre == "d4_fruit" and not prem.has("bayas"):
			nombre = "d4_1"           # el arbusto con fruta solo sale si de verdad lleva bayas
		elif prem.has("bayas") and _deco_lista.has("d4_fruit"):
			nombre = "d4_fruit"
		var t := Datos.tex(_deco_ruta % nombre)
		if t == null:
			continue
		var s := Sprite2D.new()
		s.texture = t
		s.offset = Vector2(0, -t.get_height() * 0.45)
		var esc := 1.3 * PX / maxf(t.get_width(), t.get_height())
		if nombre.begins_with("d4") or nombre.contains("Ornament_3") or nombre.contains("Ornament_4"):
			esc *= 1.4
		s.scale = Vector2.ONE * esc
		s.position = Vector2(k.x * 1024.0 + rng.randf() * 1024.0, k.y * 1024.0 + rng.randf() * 1024.0)
		if s.position.length() < 200:
			continue
		n.add_child(s)
		if clase != "" and rompibles:
			rompibles.registrar(k, i, s, clase, prem)
		if nombre.begins_with("d2_h") or nombre.contains("_H") or nombre.contains("Full"):
			var g := Sprite2D.new()
			g.texture = Datos.tex("res://assets/fx/glow1.png")
			var m := Datos.mat_suma
			g.material = m
			g.modulate = Color(1, 0.6, 0.3, 0.35)
			g.scale = Vector2.ONE * 2.2
			g.position = s.position + Vector2(0, -40)
			n.add_child(g)
	return n

# ---------------------------------------------------------------- oleadas
func minuto() -> float:
	if cl:
		return cl.minuto()
	if Datos.mundo:
		return tiempo_piso / 60.0 * ritmo_mundo()
	return tiempo / 60.0

func _spawns(delta: float) -> void:
	if sf:
		sf.actualizar(delta)
		return
	if cl:
		cl.actualizar(delta)
		return
	var tope := int(Datos.b("combate", "tope_enemigos", 260))
	var ol: Dictionary = {}
	var lista_ol: Variant = mapa.get("oleadas")
	if not (lista_ol is Array):
		lista_ol = Datos.b("enemigos", "oleadas", [])
	for o in lista_ol:
		if minuto() >= float(o.desde):
			ol = o
	_spawn_t -= delta
	if _spawn_t <= 0 and enemigos.size() < tope and _jefe_final == null:
		_spawn_t = float(ol.get("cada_seg", 1.0)) * Datos.dif("intervalo") * (0.6 if maldicion_t > 0.0 else 1.0) * (0.5 if Datos.desafios.get("horda", false) else 1.0) 
		var tipos: Dictionary = ol.get("tipos", {})
		var total := 0.0
		for v in tipos.values():
			total += float(v)
		var ang := randf() * TAU
		for i in int(ol.get("grupo", 3)):
			var r := randf() * total
			var elegido := ""
			for k in tipos:
				r -= float(tipos[k])
				if r <= 0:
					elegido = k
					break
			if elegido == "":
				elegido = tipos.keys()[0]
			_crear_enemigo(variante(elegido), _punto_borde(ang + randf_range(-0.4, 0.4)), 1.0, false)
			if rel.has("m_proliferacion") and randf() * 100.0 < float(rel.m_proliferacion[0]):
				_crear_enemigo(variante(elegido), _punto_borde(ang + randf_range(-0.4, 0.4)), 1.0, false)
	var desde := float(Datos.b("partida", "minuto_elites_desde", 5))
	if minuto() >= desde:
		_elite_t -= delta
		if _elite_t <= 0:
			_elite_t = float(Datos.b("partida", "elite_cada_seg", 110)) * Datos.dif("elites")
			_crear_enemigo(tipo_elite(), _punto_borde(randf() * TAU), float(Datos.b("enemigos", "elite_vida_mult", 1.0)) * (1.0 + minuto() * 0.08), true)
			hud.aviso("¡Aparece un élite!")
	var lista_j: Variant = mapa.get("jefes")
	if not (lista_j is Array):
		lista_j = Datos.b("enemigos", "jefes", [])
	for j in lista_j:
		var m := float(j.minuto) * (duracion / 1800.0)
		if minuto() >= m and not _jefes_hechos.has(m):
			_jefes_hechos[m] = true
			var e := _crear_enemigo(str(j.tipo), _punto_borde(randf() * TAU), float(j.vida_mult), false)
			e.es_final = bool(j.get("final", false))
			if Datos.mundo:
				_ajustar_a_dps(e, 45.0 if e.es_final else 30.0)
			e.set_meta("jefe_m", m)
			hud.jefe(e)
			Opciones.vibrar(120)
			if rel.has("inv_jefe"):
				jugador.invencible = maxf(jugador.invencible, float(rel.inv_jefe))
			Sonido.musica("BGM_BossChapter5" if (int(mapa.get("id", 1)) >= 7 and bool(j.get("final", false))) else "BGM_Boss")
			for esc in j.get("escolta", []):
				_crear_enemigo(str(esc), _punto_borde(randf() * TAU), 1.0 + minuto() * 0.08, true)
			if e.es_final:
				_jefe_final = e
				hud.aviso("¡Jefe final del piso!")
			else:
				hud.aviso("¡Jefe!")

	# el Segador llega si el jefe final sigue vivo 2 minutos después del tiempo
	if segador == null and _jefe_final != null and minuto() * 60.0 >= duracion + 120.0 * (ritmo_mundo() if Datos.mundo else 1.0):
		segador = _crear_enemigo("segador", _punto_borde(randf() * TAU), 1.0, false)
		hud.aviso("¡Llega el Segador! Mata al jefe ya")
		Sonido.efecto("SE_Boss10_Angry")
		Sonido.musica("BGM_BossHide")

func tipo_elite() -> String:
	var l: Array = mapa.get("elites", [])
	if l.is_empty():
		return str(Datos.b("enemigos", "elite_tipo", "gusano"))
	return str(l[randi() % l.size()])

## Modo Difícil / Pesadilla: los enemigos normales se cambian por su versión reforzada del original.
func variante(k: String) -> String:
	if Datos.modo == "normal":
		return k
	var nk := k + "_" + Datos.modo
	if Datos.enemigos.has(nk) and randf() < float(Datos.enemigos[nk].get("prob", 0.8)):
		return nk
	return k

func _punto_borde(ang: float) -> Vector2:
	var s := get_viewport_rect().size / camara.zoom
	var r := s.length() * 0.55 + 60.0
	return jugador.position + Vector2.from_angle(ang) * r

func _crear_enemigo(k: String, pos: Vector2, mult: float, elite: bool) -> Enemigo:
	var e := Enemigo.new()
	e.partida = self
	e.position = pos
	_capa_mundo.add_child(e)
	# en Mundo completo la vida de los enemigos crece más despacio que el resto del piso (dura 15 min, no 30)
	e.configurar(k, minuto() * (0.6 if Datos.recorrido() else 1.0), mult, elite)
	enemigos.append(e)
	return e

func _mover_enemigos(delta: float) -> void:
	var jp := jugador.position
	for e in enemigos:
		if not is_instance_valid(e) or not e.vivo:
			continue
		e.actualizar(delta, jp if invisible_t <= 0.0 else jp + Vector2.from_angle(float(e.get_instance_id() % 628) / 100.0) * 9.0 * PX)
		# separación entre enemigos (los voladores no empujan); cada enemigo se separa en cuadros alternos
		if not e.vuela and (e.get_instance_id() + _cuadro) % 2 == 0:
			var celda: Variant = _grid.get(Vector2i(floori(e.position.x / CELDA), floori(e.position.y / CELDA)))
			if celda:
				var r0 := e.radio * PX
				for o in celda:
					if o == e or o.vuela:
						continue
					var d: Vector2 = e.position - o.position
					var r: float = (r0 + o.radio * PX) * 0.9
					var l2 := d.length_squared()
					if l2 < r * r and l2 > 0.0001:
						var l := sqrt(l2)
						e.position += d / l * (r - l)
		# contacto con el jugador
		if not e.en_el_aire():
			var r2 := (e.radio + jugador.radio) * PX
			if e.position.distance_squared_to(jp) < r2 * r2:
				if rel.has("oro_toque") and not e.es_jefe and not e.es_elite and not e.es_segador:
					for k in int(rel.oro_toque):
						_soltar("oro", e.position, 1)
					e.recibir(e.vida + 1.0, Vector2.ZERO, false, false)
				else:
					jugador.recibir(e.dano_contacto)
	enemigos = enemigos.filter(func(x): return is_instance_valid(x) and x.vivo)

## 2.1.14: pausa de impacto (skill game-feel): el juego se frena un instante en los golpes grandes.
## Un solo dueño de la velocidad del juego, plazo en tiempo real y se respeta si ya había otra más lenta.
var _parada_hasta := 0
var _parada_antes := 1.0

func pausa_impacto(seg: float) -> void:
	if seg <= 0.0 or not bool(Opciones.v.get("pausa_impacto", true)) or not is_inside_tree():
		return
	if _parada_hasta == 0:
		_parada_antes = Engine.time_scale
	_parada_hasta = maxi(_parada_hasta, Time.get_ticks_usec() + ceili(minf(seg, 0.15) * 1000000.0))
	Engine.time_scale = minf(Engine.time_scale, 0.05)

func _fin_parada() -> void:
	if _parada_hasta > 0:
		Engine.time_scale = _parada_antes
		_parada_hasta = 0

func enemigo_muerto(e: Enemigo) -> void:
	bajas += 1
	if e.es_jefe and not e.es_segador:
		cinematica("jefe_fin:%s" % e.clave)
		cambiar_llaves(1)
		_apuesta()
		if rel.has("llave_sangre"):
			var esc: Array = Datos.reliquias.keys().filter(func(r): return int(Datos.reliquias[r].rareza) == 3 and int(reliquias.get(r, 0)) < int(Datos.reliquias[r].max) and not Datos.reliquia_bloqueada(int(r)) and not bool(Datos.reliquias[r].get("arpon", false)))
			esc.shuffle()
			if not esc.is_empty():
				_reabrir = esc.slice(0, 3).map(func(r): return {"tipo": "reliquia", "id": r, "peso": 1.0, "_extra": true})
				mejoras_pendientes += 1
	elif e.es_elite and randf() < 0.2:
		cambiar_llaves(1)
	if rel.has("eco") and not _eco.listo:   # 2.1.23: Eco del abismo
		_eco.bajas += 1
		if _eco.bajas >= 10:
			_eco.bajas = 0
			_eco.listo = true
	if Datos.extremo() and (e.es_elite or e.es_jefe) and not e.es_segador:   # 2.1.22: esencia abisal
		esencia_partida += 5 if e.es_jefe else 1
	var d: Dictionary = Datos.enemigos.get(e.clave, {})
	var sons: Array = d.get("sonidos_muerte", ["SE_Dead_Flesh"])
	Sonido.efecto(str(sons[randi() % sons.size()]) if not sons.is_empty() else "SE_Dead_Flesh", -8, 0.05)
	_sangre(e.position, e.radio, int(d.get("restos", 5)), e.es_jefe or e.es_elite)
	e.morir()
	var gema := "gema_chica"
	if e.es_elite:
		gema = "gema_elite"
	elif e.vida_max > 60:
		gema = "gema_grande"
	_soltar("exp", e.position, float(Datos.b("experiencia", gema, 1)) * Datos.dif("premio") * (1.0 + float(rel.get("exp_pct", 0.0)) / 100.0))
	var prob := float(Datos.b("oro", "probabilidad_moneda", 0.08)) * (1.0 + float(rel.get("monedas", 0)) / 100.0) * Datos.dif("premio")
	if randf() < prob:
		_soltar("oro", e.position + Vector2(randf_range(-10, 10), 6), 1)
	if randf() < float(Datos.b("oro", "probabilidad_corazon", 0.012)):
		_soltar("corazon", e.position + Vector2(8, -6), 1)
	# 2.1.5: las élites sueltan cofre la mitad de las veces (los jefes siempre)
	if e.es_jefe or (e.es_elite and randf() < float(Datos.b("oro", "prob_cofre_elite", 0.5))):
		_soltar("cofre", e.position, 1)
		for i in 6:
			_soltar("oro", e.position + Vector2.from_angle(i) * 30, 1)
	if e.es_jefe or e.es_elite:
		explosion(e.position, 2.5 if e.es_jefe else 1.4, Color(1.0, 0.4, 0.2))
		# 2.1.14: golpe grande (jefe) y mediano (élite)
		pausa_impacto(0.12 if e.es_jefe else 0.05)
		if hud:
			hud.sacudir(12.0 if e.es_jefe else 5.0)
		Sonido.efecto("SE_Boss13Explosion_Big_01" if e.es_jefe else "SE_Boss13Explosion_Small_01", -4)
	if e.es_jefe:
		hud.jefe(null)
		Sonido.musica(musica_mapa())
		if e == _jefe_final:
			_jefe_final = null
			_victoria()
	_reliquias_al_matar(e)
	if e.es_jefe or (e.es_elite and randf() < float(Datos.b("oro", "prob_pocion_elite", 0.15))):
		_soltar("pocion", e.position + Vector2(-12, 4), float(_pocion_al_azar()))
	if e.es_elite and randf() < 0.15 and Datos.hechizos.has(40201):
		bolsa.append(40202 if minuto() >= 15.0 and Datos.hechizos.has(40202) else 40201)
		hud.aviso("Prototipo de hechizo a la bolsa")
	# reliquias que actúan al matar
	if rel.get("vampiro", 0) > 0 and jugador.vida < jugador.vida_max and randf() * 100.0 < float(rel.vampiro):
		jugador.curar(float(rel.get("vampiro_ps", 1)))
	if rel.get("pm_muerte", 0) > 0:
		for v in varitas:
			v.mp = minf(v.mp_max, v.mp + float(rel.pm_muerte))
	if rel.get("almas", 0) > 0 and randf() * 100.0 < float(rel.almas):
		var q: Dictionary = Datos.hechizos[10011].duplicate()
		var pr := varitas[0]._parametros(q, [], rel)
		pr.giro = 360.0
		pr.duracion = 3.0
		pr.dano = float(pr.dano) * float(rel.get("almas_dano", 100)) / 100.0
		crear_proyectil(pr, e.position, Vector2.from_angle(randf() * TAU), e.position)

# ---------------------------------------------------------------- varitas y hechizos
func _varitas(delta: float) -> void:
	var alcance := float(Datos.b("varita", "alcance_apuntado", 9.5)) * PX
	var movido := jugador.position.distance_to(_pos_antes) / PX
	_pos_antes = jugador.position
	var quieto := movido < 0.01
	_quieto_t = (_quieto_t + delta) if quieto else 0.0
	var cercano := enemigo_mas_cercano(jugador.position, alcance)
	# 2.1.17: sin enemigos a tiro, las varitas disparan a los objetos rompibles (cajas, vasijas, barriles...)
	if cercano == null and rompibles and bool(Opciones.v.get("atacar_objetos", true)):
		var o: Dictionary = rompibles.mas_cercano(jugador.position, alcance)
		if not o.is_empty():
			if _blanco == null:
				_blanco = Enemigo.new()
				_blanco.radio = 0.3
			_blanco.position = (o.pos as Vector2) + Vector2(0, _blanco.radio * PX)
			cercano = _blanco
	for v in varitas:
		v.quieto = quieto
		if movido > 0.0:
			v.evento(2, movido)
		var obj := cercano
		if cercano != null and v.apuntado != "cercano" and cercano != _blanco:
			obj = _objetivo(v.apuntado, alcance, cercano)
		# 1.1: el joystick de apuntar manda siempre (antes solo con varitas que no apuntaban al más cercano)
		if cercano != null and apuntado_manual != Vector2.ZERO:
			var cono := _objetivo_cono(apuntado_manual, alcance)
			if cono != null:
				obj = cono
		var dv := delta / (1.0 + float(rel.get("letargo", 0.0)) / 100.0)
		if _rigidez_t > 0.0 or _timidez_t > 0.0:
			dv = 0.0
		if rel.has("quieto"):
			dv *= 1.0 + float(rel.quieto) / 100.0 * clampf(_quieto_t / 1.5, 0.0, 1.0)
		if despertar_t > 0.0:
			v.mp = minf(v.mp_max, v.mp + v.mp_regen * 2.0 * delta)
		if v == varitas[0]:
			objetivo_puntero = obj
		var disparos := v.actualizar(dv, obj != null and not jugador.muerto, rel)
		if not disparos.is_empty():
			_disparo_t = 0.5
			# Equilibrio inestable: el retroceso te empuja hacia atrás
			if rel.has("m_equilibrio") and obj != null:
				jugador.position -= (obj.position - jugador.position).normalized() * 5.0
		# Modo carga: sin objetivo acumula lanzamientos; al aparecer uno los suelta todos de golpe
		if v.pasivos.has("modo_carga"):
			var cmax := maxf(1.0, float(v.pasivos.modo_carga))
			if obj == null:
				v.set_meta("carga_mc", minf(cmax, float(v.get_meta("carga_mc", 0.0)) + dv / maxf(0.2, float(v.datos.get("coolDown", 0.5)))))
			elif not disparos.is_empty() and float(v.get_meta("carga_mc", 0.0)) >= 1.0:
				var extra := int(v.get_meta("carga_mc", 0.0))
				v.set_meta("carga_mc", 0.0)
				for k in extra:
					for d2 in disparos.duplicate():
						_lanzar(d2, obj)
		for d in disparos:
			_lanzar(d, obj)
		if not disparos.is_empty() and obj != null and obj != _blanco:
			_pasivos_al_lanzar(v, obj)
		_pasivos_tiempo(v, delta)

## Pasivos que se disparan cuando la varita lanza (Espada voladora de Bi'an, Arpón, Runa de resonancia, Nairu).
func _pasivos_al_lanzar(v: Varita, obj: Enemigo) -> void:
	var desde := jugador.position + Vector2(0, -0.6 * PX)
	if v.pasivos.has("espadas_bian"):
		var n := clampi(int(v.mp_max / maxf(1.0, float(v.pasivos.espadas_bian[0]))), 1, 6)
		for k in n:
			var q := {"hechizo": 40191, "familia": 4019, "comp": "espada", "velocidad": 30.0, "duracion": 0.45, "radio": 0.0,
				"empuje": 3.0, "cantidad": 1, "abanico": 0.0, "critico": 20.0, "penetracion": 2, "rebotes": 0, "giro": 0.0,
				"orbita": 0.0, "orbita_radio": 0.0, "separar": 0, "separar_pct": 0.0, "congelar": 0.0, "quemar": 0.0, "quemar_seg": 0.0,
				"dps": false, "intervalo_dps": 0.25, "escala": 0.8, "f1": 0.0, "f2": 0.0, "f3": 0.0, "i1": 0, "i2": 0, "i3": 0,
				"sonido": "", "sonido_impacto": "", "dano": float(v.pasivos.espadas_bian[1]) * float(rel.get("dano_mult", 1.0)), "varita": v}
			var a := (obj.position - desde).angle() + deg_to_rad(-20.0 + 40.0 * k / maxf(1.0, n - 1.0))
			crear_proyectil(q, desde, Vector2.from_angle(a), obj.position)
	if v.pasivos.has("arpon_pasivo"):
		var q2 := varitas[0]._parametros(Datos.hechizos[10301] if Datos.hechizos.has(10301) else Datos.hechizos[10011], [], rel)
		q2.dano = float(v.pasivos.arpon_pasivo) * float(rel.get("dano_mult", 1.0))
		q2["varita"] = v
		crear_proyectil(q2, desde, (obj.position - desde).normalized(), obj.position)
	for o in varitas:
		if o != v and o.pasivos.has("resonancia") and randf() * 100.0 < float(o.pasivos.resonancia) * 0.3:
			o.espera = 0.0

## Pasivos que actúan con el tiempo (Piedra rúnica de Parati y de Nairu).
func _pasivos_tiempo(v: Varita, delta: float) -> void:
	if v.pasivos.has("parati"):
		var pr: Array = v.pasivos.parati
		v.parati_t += delta
		if v.parati_t >= float(pr[0]):
			v.parati_t = 0.0
			v.parati_cargas = mini(int(pr[1]), v.parati_cargas + 1)
		if v.parati_cargas > 0:
			var e := enemigo_mas_cercano(jugador.position, 2.5 * PX)
			if e:
				for o: Enemigo in enemigos_cerca(jugador.position, 2.5 * PX):
					if o.vivo and o.position.distance_to(jugador.position) < 2.5 * PX:
						o.recibir(float(pr[2]) * v.parati_cargas * float(rel.get("dano_mult", 1.0)), (o.position - jugador.position).normalized() * 200.0, false)
				anillo(jugador.position, 2.5, Color(1.0, 0.85, 0.4))
				v.parati_cargas = 0
	if v.pasivos.has("nairu"):
		var nr: Array = v.pasivos.nairu
		while v.gastado >= float(nr[0]):
			v.gastado -= float(nr[0])
			for k in int(nr[1]):
				var q := varitas[0]._parametros(Datos.hechizos[10011], [], rel)
				q.dano = float(nr[2]) * float(rel.get("dano_mult", 1.0))
				q.giro = 360.0
				q.duracion = 2.0
				q["varita"] = v
				crear_proyectil(q, jugador.position, Vector2.from_angle(randf() * TAU), jugador.position)
	else:
		v.gastado = 0.0

## Apuntado manual: el enemigo más cercano dentro de un cono hacia donde apunta el joystick.
func _objetivo_cono(dir: Vector2, alcance: float) -> Enemigo:
	var mejor: Enemigo = null
	var mejor_d := INF
	for e: Enemigo in enemigos_cerca(jugador.position, alcance):
		if not e.vivo:
			continue
		var r := e.position - jugador.position
		var dist := r.length()
		if dist > alcance or dist < 1.0:
			continue
		var alin := dir.dot(r / dist)
		if alin < 0.8:
			continue
		var puntaje := dist * (2.0 - alin)
		if puntaje < mejor_d:
			mejor_d = puntaje
			mejor = e
	return mejor

## Cambio rápido: la siguiente varita pasa a ser la primera.
func rotar_varitas() -> void:
	if varitas.size() < 2:
		return
	varitas.push_back(varitas.pop_front())
	Sonido.efecto("SE_UISwitch", -6)
	hud.aviso(str(varitas[0].datos.get("nombre", "Varita")))
	_recalcular_reliquias()

## Objetivo según el modo de apuntado de la varita.
func _objetivo(modo: String, alcance: float, cercano: Enemigo) -> Enemigo:
	match modo:
		"fuerte":
			var mejor: Enemigo = cercano
			for e: Enemigo in enemigos_cerca(jugador.position, alcance):
				if e.vivo and e.position.distance_to(jugador.position) < alcance and e.vida > mejor.vida:
					mejor = e
			return mejor
		"denso":
			var mejor: Enemigo = cercano
			var n_mejor := 0
			var lista := enemigos_cerca(jugador.position, alcance)
			for k in mini(lista.size(), 24):
				var e: Enemigo = lista[randi() % lista.size()]
				if not e.vivo or e.position.distance_to(jugador.position) > alcance:
					continue
				var n := 0
				for o: Enemigo in enemigos_cerca(e.position, 1.6 * PX):
					if o.position.distance_squared_to(e.position) < 10500.0:
						n += 1
				if n > n_mejor:
					n_mejor = n
					mejor = e
			return mejor
		"marcha":
			if jugador.direccion.length() > 0.2:
				var mejor: Enemigo = null
				var mejor_cos := 0.5
				for e: Enemigo in enemigos_cerca(jugador.position, alcance):
					if not e.vivo:
						continue
					var dv := e.position - jugador.position
					if dv.length() > alcance:
						continue
					var c := dv.normalized().dot(jugador.direccion.normalized())
					if c > mejor_cos:
						mejor_cos = c
						mejor = e
				return mejor if mejor != null else cercano
	return cercano

## Efectos de varita que afectan a todas (Microcosmos, Reliquia sagrada, Testigo, Fuente, Orbe energizante...).
func _recalcular_glob() -> Dictionary:
	var g := {"coste_pm": 1.0, "pm_max": 1.0, "radio": 0.0, "regen_suma": 0.0, "velocidad": 0.0, "carga_sec": 0.0}
	for v in varitas:
		var f1 := v.f("float1")
		match v.habilidad:
			12: g.coste_pm *= f1 / 100.0
			13: g.pm_max *= f1 / 100.0
			14: g.radio += f1
			15: g.regen_suma += f1
			16: g.velocidad += f1
			18: g["bateria"] = v
			30: g.carga_sec += f1
		if v.pasivos.has("martillo"):
			g.velocidad += float(v.pasivos.martillo)
		if v.pasivos.get("aumento_area") is Dictionary:
			g["mods_area"] = g.get("mods_area", []) + [[v.pasivos.aumento_area, v]]
	g.carga_sec += float(rel.get("infusion", 0.0))
	for v in varitas:
		v.glob = g
	return g

func _lanzar(d: Dictionary, obj: Enemigo) -> void:
	if obj == null:
		return
	if d.get("invocacion", false):
		_invocar(d)
		return
	var desde := jugador.position + Vector2(0, -0.6 * PX)
	if d.get("a_distancia", false) or rel.has("a_distancia"):
		desde = obj.position - (obj.position - desde).normalized() * 0.9 * PX
	var apunta := obj.position + Vector2(0, -obj.radio * PX)
	var base := (apunta - desde).angle()
	if d.get("invertir", false) or rel.has("rebelion"):
		base += PI
	if rel.has("diagonal"):
		base = (floorf(base / (PI / 2.0)) + 0.5) * (PI / 2.0)
	if rel.has("dispersion"):
		base += deg_to_rad(randf_range(-0.5, 0.5) * float(rel.dispersion))
	var n := int(d.cantidad)
	var abanico := float(d.abanico)
	var disp := float(d.angulo_extra) + float(Datos.b("varita", "dispersion_base", 4.0))
	if d.get("preciso", false):
		disp = maxf(0.0, disp - 30.0)
	Sonido.efecto(str(d.sonido), -9, 0.05)
	var lanzar := func():
		for i in n:
			var a := base
			if n > 1:
				a += deg_to_rad(-abanico * 0.5 + abanico * i / float(n - 1))
			if not d.get("uniforme", false):
				a += deg_to_rad(randf_range(-disp, disp) * 0.5)
			crear_proyectil(d, desde, Vector2.from_angle(a), apunta)
			if d.get("cuatro_direcciones", false):
				for k in [1, 2, 3]:
					crear_proyectil(d, desde, Vector2.from_angle(a + PI * 0.5 * k), desde + Vector2.from_angle(a + PI * 0.5 * k) * 300.0)
		if rel.get("replica", 0) > 0 and randf() * 100.0 < float(rel.replica):
			crear_proyectil(d, desde, Vector2.from_angle(randf() * TAU), apunta)
	if float(d.get("retraso", 0.0)) > 0:
		get_tree().create_timer(float(d.retraso), false).timeout.connect(lanzar)
	else:
		lanzar.call()

func _invocar(d: Dictionary) -> void:
	Sonido.efecto(str(d.sonido), -6, 0.1)
	# máximo 3 por tipo de invocación (se va la más antigua) y 12 en total
	var mult_inv := maxi(1, int(rel.get("inv_mult", 1)))
	var div_inv := float(rel.get("inv_div", 1.0))
	var mismas := invocaciones.filter(func(x): return x.p.familia == d.familia)
	if mismas.size() >= ceili(3.0 * mult_inv / div_inv):
		mismas[0].terminar()
	if invocaciones.size() >= ceili(12.0 * mult_inv / div_inv):
		invocaciones[0].terminar()
	for k in maxi(1, int(d.cantidad)) if d.comp == "inv_pilar" else 1:
		var inv: Node2D = INVOCACION.new()
		_capa_mundo.add_child(inv)
		inv.iniciar(d.duplicate(), jugador.position + Vector2.from_angle(randf() * TAU) * 60.0, self)
		invocaciones.append(inv)

func crear_proyectil(d: Dictionary, desde: Vector2, dir: Vector2, obj: Vector2) -> void:
	if proyectiles.size() >= int(Opciones.v.get("tope_proyectiles", Datos.b("combate", "tope_proyectiles", 1000))):
		return
	# pool: se reutilizan los proyectiles terminados en vez de crear y borrar nodos
	var pr: Proyectil = _pool_proy.pop_back() if not _pool_proy.is_empty() else null
	if pr == null:
		pr = Proyectil.new()
		_capa_fx.add_child(pr)
	proyectiles.append(pr)
	pr.enlace = ultimo_proyectil if is_instance_valid(ultimo_proyectil) and ultimo_proyectil.vivo else null
	pr.iniciar(d, desde, dir, obj, self)
	ultimo_proyectil = pr

func _limpiar_proyectiles() -> void:
	var vivos: Array[Proyectil] = []
	var lejos := 1600.0
	for pr in proyectiles:
		if pr.vivo and pr.position.distance_squared_to(jugador.position) < lejos * lejos:
			vivos.append(pr)
		else:
			pr.vivo = false
			pr.visible = false
			if _pool_proy.size() < 1200:
				_pool_proy.append(pr)
			else:
				pr.queue_free()
	proyectiles = vivos

# ---------------------------------------------------------------- balas enemigas
func bala_enemiga(desde: Vector2, dir: Vector2, vel_m: float) -> void:
	var s := Sprite2D.new()
	s.texture = Datos.tex("res://assets/fx/glow1.png")
	var m := Datos.mat_suma
	s.material = m
	s.modulate = Color(1.0, 0.35, 0.3, 0.95)
	s.scale = Vector2.ONE * 0.28
	var c := Sprite2D.new()
	c.texture = Datos.tex("res://assets/fx/flare_fatdot.png")
	c.scale = Vector2.ONE * 0.16
	c.modulate = Color(1, 0.8, 0.75)
	s.add_child(c)
	s.position = desde
	_capa_fx.add_child(s)
	balas.append({"n": s, "v": dir.normalized() * vel_m * PX, "t": 5.0})

## Barrera arcana: la varita gasta maná para bloquear daño y luego devuelve el golpe.
func _barrera(dano: float) -> float:
	if sf:
		dano *= sf.dano_etapa()
	for v in varitas:
		if v.pasivos.has("barrera") and v.mp > 1.0:
			var coste := float(v.pasivos.barrera) / 10.0
			var bloquea := minf(dano, v.mp / maxf(0.1, coste))
			v.mp -= bloquea * coste
			for o: Enemigo in enemigos_cerca(jugador.position, 2.0 * PX):
				if o.vivo:
					o.recibir(bloquea * 3.0, (o.position - jugador.position).normalized() * 150.0, false)
			anillo(jugador.position, 1.6, Color(0.5, 0.7, 1.0))
			dano -= bloquea
			if dano <= 0.0:
				return 0.0
	return dano

func borrar_balas(centro: Vector2, r: float) -> void:
	for b in balas:
		if b.n.position.distance_to(centro) < r:
			b.t = 0.0

func onda_jefe(pos: Vector2, radio_m: float, n: int, dano: float) -> void:
	anillo(pos, radio_m, Color(1.0, 0.6, 0.4))
	if pos.distance_to(jugador.position) < radio_m * PX:
		jugador.recibir(dano)
	for i in n:
		bala_enemiga(pos, Vector2.from_angle(TAU * i / n + randf() * 0.2), 4.5)
	if hud:
		hud.sacudir(8.0)

func _balas(delta: float) -> void:
	# 2.1.21: las balas enemigas también suben con la dificultad y el mapa (antes pegaban igual en ★1 que en ★5)
	var dano := float(Datos.b("enemigos", "dano_bala", 4)) * Datos.dif("dano") * float(Datos.mapa().get("dano_mult", 1.0)) * float(Datos.b("enemigos", "dureza_dano", 1.0))   # 2.1.27
	var r := (jugador.radio + 0.15) * PX
	var gota := float(rel.get("gota", 0.0)) * PX
	for b in balas:
		b.t -= delta
		var paso: Vector2 = b.v * delta
		if gota > 0.0 and b.n.position.distance_squared_to(jugador.position) < gota * gota:
			paso *= 0.35
		b.n.position += paso
		if b.n.position.distance_squared_to(jugador.position + Vector2(0, -20)) < r * r:
			jugador.recibir(dano)
			b.t = 0
	for b in balas.filter(func(x): return x.t <= 0):
		b.n.queue_free()
	balas = balas.filter(func(x): return x.t > 0)

# ---------------------------------------------------------------- botín
func _soltar(tipo: String, pos: Vector2, valor: float) -> void:
	# Monstruo escurridizo: a veces un ladrón se lleva lo que cae
	if rel.has("m_escurridizo") and tipo != "exp" and randf() * 100.0 < maxf(5.0, float(rel.m_escurridizo[0])):
		_crear_enemigo("bolita", pos + Vector2(randf_range(-40, 40), randf_range(-40, 40)), 0.6, false)
		return
	if tipo == "exp" and botin.size() > 220:
		# demasiadas gemas: se suman a la más cercana (rendimiento en móvil)
		var cerca: Dictionary = {}
		var md := 1e12
		for b in botin:
			if b.tipo == "exp":
				var d: float = b.n.position.distance_squared_to(pos)
				if d < md:
					md = d
					cerca = b
		if not cerca.is_empty():
			cerca.valor = float(cerca.valor) + valor
			cerca.n.modulate = Color(1.0, 0.6, 1.0)
			return
	if botin.size() > 400 and tipo != "exp" and tipo != "cofre" and tipo != "pocion":
		# 0.19: tope de botín suelto (monedas y corazones) para que el móvil no se arrastre
		for x in botin:
			if x.tipo == tipo:
				x.valor = float(x.valor) + valor
				return
	var s := Sprite2D.new()
	match tipo:
		"exp":
			s.texture = Datos.tex("res://assets/iconos/recursos/12.png")
			s.scale = Vector2.ONE * (0.32 if valor < 5 else (0.45 if valor < 20 else 0.6))
			if valor >= 20:
				s.modulate = Color(1.0, 0.6, 1.0)
			elif valor >= 5:
				s.modulate = Color(0.6, 1.0, 0.7)
		"oro":
			s.texture = Datos.tex("res://assets/iconos/recursos/11.png")
			s.scale = Vector2.ONE * 0.35
		"cofre":
			var tc := Datos.arte_temporada("cofre")
			s.texture = tc if tc else Datos.tex("res://assets/iconos/recompensa/0.png")
			s.scale = Vector2.ONE * (0.42 if tc else 0.55)
		"corazon":
			s.texture = Datos.tex("res://assets/iconos/recursos/31.png")
			s.scale = Vector2.ONE * 0.5
		"salud":   # 2.1.16: salud de cajas y bayas (recursos 31 y 32 del original)
			s.texture = Datos.tex("res://assets/iconos/recursos/%d.png" % (32 if valor >= 10.0 else 31))
			s.scale = Vector2.ONE * 0.45
		"llave":
			s.texture = Datos.tex("res://assets/iconos/recursos/21.png")
			s.scale = Vector2.ONE * 0.45
		"pocion":
			s.texture = Datos.tex("res://assets/iconos/pociones/%d.png" % int(valor))
			s.scale = Vector2.ONE * 0.4
	s.position = pos
	_capa_deco.add_child(s)
	botin.append({"n": s, "tipo": tipo, "valor": valor, "atraido": tipo == "cofre" and false, "t": tiempo})

func _botin(delta: float) -> void:
	# Recursos caducados: lo que no recoges en float1 s desaparece
	if rel.has("m_caducar") and _cuadro % 15 == 0:
		var limite := float(rel.m_caducar[2]) if float(rel.m_caducar[2]) > 0.0 else 10.0
		var vivos: Array = []
		for b in botin:
			if b.tipo in ["exp", "oro", "corazon"] and not b.atraido and tiempo - float(b.get("t", tiempo)) > limite:
				b.n.queue_free()
			else:
				vivos.append(b)
		botin = vivos
	var jp := jugador.position + Vector2(0, -16)
	var iman := float(Datos.b("jugador", "radio_recogida", 1.6)) * PX * (1.0 + float(rel.get("area", 0)) / 200.0) * (1.0 + float(rel.get("iman", 0.0)) / 100.0)
	var quedan: Array = []
	for b in botin:
		var n: Sprite2D = b.n
		var d := n.position.distance_to(jp)
		if b.atraido or d < iman:
			b.atraido = true
			n.position = n.position.move_toward(jp, (420.0 + (iman - d) * 4.0) * delta)
		if d < 22.0:
			_recoger(b)
			n.queue_free()
		else:
			quedan.append(b)
	botin = quedan

func _recoger(b: Dictionary) -> void:
	match b.tipo:
		"exp":
			# en Mundo completo cada piso dura 15 min: la experiencia sube algo más rápido
			exp += float(b.valor) * (1.3 if Datos.recorrido() else 1.0)
			Sonido.efecto("SE_PickItem", -16, 0.03)
			while exp >= exp_siguiente:
				exp -= exp_siguiente
				nivel += 1
				exp_siguiente = float(Datos.b("experiencia", "base", 6)) + float(Datos.b("experiencia", "por_nivel", 5)) * pow(nivel - 1, float(Datos.b("experiencia", "curva", 1.12)))
				mejoras_pendientes += 1
				Sonido.efecto("SE_LevelProgressBar", -2)
		"oro":
			# 2.1.5: cada moneda vale la mitad (se acumulan los medios para no perder nada)
			_oro_resto += float(b.valor) * float(Datos.b("oro", "mult_monedas", 0.5)) * (2 if rel.has("m_baja_pureza") and randf() < 0.5 else 1)
			oro += int(_oro_resto)
			_oro_resto -= int(_oro_resto)
			if rel.has("m_corroida") and randf() * 100.0 < float(rel.m_corroida[0]):
				jugador.recibir(float(rel.m_corroida[1]))
			Sonido.efecto("SE_ItemPick_Coin", -10, 0.05)
			if rel.has("atuendo") and jugador.vida < jugador.vida_max:
				jugador.curar(float(b.valor))
		"pocion":
			dar_pocion(int(b.valor))
		"cofre":
			cofres_pendientes += 1
			Sonido.efecto("SE_ChestOpen")
		"corazon":
			jugador.curar(15)
		"salud":
			jugador.curar(float(b.valor))
			Sonido.efecto("SE_ItemPick_Coin", -12)
		"llave":
			cambiar_llaves(1)

# ---------------------------------------------------------------- mejoras al subir de nivel
func _abrir_mejora() -> void:
	en_pausa = true
	var cofre := cofres_pendientes > 0
	if cofre:
		cofres_pendientes -= 1
		if rel.has("pj_buzo"):
			# Traje de buceo: una punta de arpón al azar (si llevas arpón) o una poción
			var puntas: Array = [961, 962, 963, 964, 965, 966].filter(func(x): return Datos.reliquias.has(x))
			if tiene_arpon() and not puntas.is_empty():
				ganar_reliquia(puntas[randi() % puntas.size()])
			else:
				dar_pocion(_pocion_al_azar())
		if rel.has("m_mimico") and randf() < float(rel.m_mimico[2]):
			_crear_enemigo(tipo_elite(), jugador.position + Vector2.from_angle(randf() * TAU) * 3.0 * PX, 1.0 + minuto() * 0.1, true)
			hud.aviso("¡El cofre era un mímico!")
		if rel.has("cofre_inf") and randf() * 100.0 < float(rel.cofre_inf):
			cofres_pendientes += 1
			hud.aviso("¡Cofre infinito!")
	else:
		mejoras_pendientes -= 1
	var ops: Array = generar_opciones(cofre) if _reabrir.is_empty() else _reabrir
	_reabrir = []
	# 2.1.15: automático sin pausa: se elige y se aplica al momento, con un aviso pequeño, sin parar la partida
	if _auto_sin_pausa(ops, cofre):
		return
	var ui := preload("res://scripts/ui/mejora.gd").new()
	ui.partida = self
	ui.opciones = ops
	ui.es_cofre = cofre
	hud.add_child(ui)
	ui.elegido.connect(func(o):
		aplicar_opcion(o)
		_quizas_reabrir(ui.opciones, o)
		ui.queue_free()
		en_pausa = false)

## 2.1.16: medidor de daño del espantapájaros (últimos 5 s; con la investigación, también por hechizo)
func _medir_dps() -> void:
	if not medidor_dps:
		return
	if _dps_muestras.is_empty() or tiempo - float(_dps_muestras[-1][0]) >= 0.5:
		_dps_muestras.append([tiempo, dano_total, dano_por_familia.duplicate()])
		while _dps_muestras.size() > 11:
			_dps_muestras.pop_front()

func texto_dps() -> String:
	if not medidor_dps or _dps_muestras.size() < 2:
		return ""
	var a: Array = _dps_muestras[0]
	var b: Array = _dps_muestras[-1]
	var dt := maxf(0.5, float(b[0]) - float(a[0]))
	var t := "Daño por segundo: %d" % int((float(b[1]) - float(a[1])) / dt)
	if Datos.lab("espantapajaros") > 0:
		var por: Array = []
		for k in b[2]:
			var d := (float(b[2][k]) - float((a[2] as Dictionary).get(k, 0.0))) / dt
			if d > 0.5:
				por.append([d, k])
		por.sort_custom(func(x, y): return x[0] > y[0])
		for x in por.slice(0, 3):
			var nom := "Otros"
			for f in [x[1], int(x[1]), float(x[1])]:
				if Datos.familias.has(f):
					nom = str(Datos.hechizos[Datos.familias[f][0]].nombre)
					break
			t += "\n  %s: %d" % [nom, int(x[0])]
	return t

var registro_auto: Array = []
var mov_invertido := 0.0       # 2.1.16: pozo inverso
var medidor_dps := false        # 2.1.16: lo enciende el espantapájaros de entrenamiento
var _dps_muestras: Array = []    # [tiempo, daño total, daño por familia]   # 2.1.15: lo elegido solo en esta partida (se ve en la pausa)

func _auto_sin_pausa(ops: Array, cofre: bool) -> bool:
	var AM = preload("res://scripts/juego/auto_mejoras.gd")
	if ops.is_empty() or not AM.activo() or str(Opciones.v.get("auto_mejoras_modo", "pausa")) != "sin_pausa":
		return false
	var o: Dictionary = AM.elegir(self, ops)
	if o.is_empty():
		return false
	var tmp = preload("res://scripts/ui/mejora.gd").new()
	tmp.partida = self
	var info: Dictionary = tmp._info(o)
	tmp.free()
	aplicar_opcion(o)
	_quizas_reabrir(ops, o)
	registro_auto.append(str(info.nombre))
	en_pausa = false
	Sonido.efecto("SE_UILevelRewardPickSpell", -10)
	if hud:
		hud.nota(("Cofre: " if cofre else "Aprendido: ") + str(info.nombre), info.icono, info.color)
	return true

func generar_opciones(cofre: bool) -> Array:
	var m: Dictionary = Datos.balance.mejoras
	var pool: Array = []
	var nivel_max := 1
	if minuto() >= float(m.nivel2_desde_min):
		nivel_max = 2
	if minuto() >= float(m.nivel3_desde_min):
		nivel_max = 3
	var hay_hueco := false
	for v in varitas:
		if v.huecos() > 0:
			hay_hueco = true
	for f in Datos.familias:
		if Datos.familia_bloqueada(f) or Datos.vetada(f) or str(Datos.hechizos[Datos.familias[f][0]].get("comportamiento", "")) == "material":
			continue
		var ids: Array = Datos.familias[f]
		var actual := 0
		for v in varitas:
			actual = maxi(actual, v.tiene_familia(f))
		for b in bolsa:
			if int(Datos.hechizos[b].familia) == int(f):
				actual = maxi(actual, int(Datos.hechizos[b].level))
		var lvl := randi_range(1, nivel_max)
		if actual > 0:
			if actual >= 3:
				continue
			lvl = actual + 1
		var id := 0
		for i in ids:
			if int(Datos.hechizos[i].level) == lvl:
				id = i
		if id == 0:
			continue
		var tipo := str(Datos.hechizos[id].tipo)
		if tipo == "proyectil" and Datos.desafios.get("solo_invocaciones", false):
			continue
		var peso := float(m.get("peso_" + tipo, 1))
		if actual > 0:
			peso *= 0.8
		elif not hay_hueco:
			peso *= 0.3  # iría a la bolsa: sale menos para no llenar de opciones inútiles
		pool.append({"tipo": "hechizo", "id": id, "peso": peso})
	var ranmax := int(Datos.b("varita", "ranuras_max", 12))
	if varitas[0].ranuras.size() < ranmax:
		pool.append({"tipo": "ranura", "peso": float(m.peso_ranura) * (5.0 if not hay_hueco else 1.0)})
	for r in Datos.reliquias:
		var d: Dictionary = Datos.reliquias[r]
		var lv := int(reliquias.get(r, 0))
		if lv >= int(d.max) or bool(d.get("personaje", false)) or Datos.desafios.get("sin_reliquias", false) or Datos.reliquia_bloqueada(int(r)):
			continue
		if bool(d.get("arpon", false)) and not tiene_arpon():
			continue
		var pr: Array = m.probabilidad_reliquia_rareza
		var rz := clampi(int(d.rareza), 0, pr.size() - 1)
		pool.append({"tipo": "reliquia", "id": r, "peso": float(m.peso_reliquia) * float(pr[rz]) / 40.0 * (2.5 if cofre else 1.0)})
	if cofre:
		var vs: Array = []
		var piso := 1 if minuto() < 8 else (2 if minuto() < 16 else (4 if minuto() < 24 else 6))
		for w in Datos.varitas:
			var ds := int(Datos.varitas[w].dropStage)
			if ds == piso or (piso == 6 and ds == 8):
				vs.append(w)
		vs.shuffle()
		for w in vs.slice(0, 2):
			pool.append({"tipo": "varita", "id": w, "peso": 6.0})
		if minuto() >= 20.0:
			var est: Array = Datos.varitas.keys().filter(func(w): return int(Datos.varitas[w].dropStage) == 200)
			if not est.is_empty():
				pool.append({"tipo": "varita", "id": est[randi() % est.size()], "peso": 3.0})
	if cofre:
		for i in 2:
			pool.append({"tipo": "pocion", "id": _pocion_al_azar(), "peso": 2.0})
	var res: Array = []
	# cartas fijadas en la elección anterior (Bloqueo de hechizos de Nimiao)
	for o in fijadas:
		res.append(o)
	fijadas.clear()
	var n := maxi(2, int(m.opciones) + int(rel.get("opciones", 0.0)) + Datos.opciones_chica())
	while res.size() < n and not pool.is_empty():
		var total := 0.0
		for o in pool:
			total += float(o.peso)
		var r := randf() * total
		for o in pool:
			r -= float(o.peso)
			if r <= 0:
				res.append(o)
				pool.erase(o)
				break
	if res.is_empty():
		res.append({"tipo": "curar"})
	return res

func aplicar_opcion(o: Dictionary) -> void:
	fijadas.erase(o)
	_ultima_eleccion = o
	Sonido.efecto("SE_UILevelRewardPickSpell")
	match o.tipo:
		"hechizo":
			guardar_hechizo(int(o.id))
		"ranura":
			for v in varitas:
				v.ranuras.append(0)
				v.bloqueadas.append(false)
			_armar_desde_bolsa()
		"reliquia":
			ganar_reliquia(int(o.id))
		"pocion":
			dar_pocion(int(o.id))
		"varita":
			var nueva := Varita.new(int(o.id))
			if varitas.size() < varitas_max():
				varitas.append(nueva)
				_armar_desde_bolsa()
			else:
				varitas_guardadas.append(nueva)
				hud.aviso("Varita guardada: cámbiala en el editor de varitas")
		"curar":
			jugador.curar(jugador.vida_max * 0.3)
	_recalcular_reliquias()

## 2.1.18: con el modo automático, al tener huecos nuevos (varita o ranura nueva) se montan los mejores hechizos de la
## bolsa para tu personaje, de mejor a peor, en lugar de dejarlos sueltos
func _armar_desde_bolsa() -> void:
	var AM = preload("res://scripts/juego/auto_mejoras.gd")
	if not AM.activo() or not bool(Opciones.v.get("auto_armar", true)) or bolsa.is_empty():
		return
	var orden: Array = bolsa.duplicate()
	orden.sort_custom(func(a, b): return AM.valor_hechizo(int(a)) > AM.valor_hechizo(int(b)))
	for sid in orden:
		if str(Datos.hechizos[sid].get("comportamiento", "")) == "material":
			continue
		for v in varitas:
			if v.huecos() > 0 and v.tiene_familia(int(Datos.hechizos[sid].familia)) == 0 and v.colocar(int(sid)):
				bolsa.erase(sid)
				break

## Hechizo nuevo: mejora de nivel donde esté (varita o bolsa); si no, se coloca solo (auto-armar) o va a la bolsa.
func guardar_hechizo(s: int) -> void:
	var h: Dictionary = Datos.hechizos[s]
	# 2.1.18: primero la mejora de lo que va montado en las varitas (antes iba a la copia de la bolsa)
	for v in varitas:
		if v.tiene_familia(int(h.familia)) > 0 and v.colocar(s):
			return
	for i in bolsa.size():
		var o: Dictionary = Datos.hechizos[bolsa[i]]
		if int(o.familia) == int(h.familia) and int(o.level) < int(h.level):
			bolsa[i] = s
			return
	var auto := bool(Opciones.v.get("auto_armar", true))
	if auto:
		for v in varitas:
			if v.colocar(s):
				return
	bolsa.append(s)
	hud.aviso("A la bolsa: toca tus varitas para colocarlo" if not auto else "Varitas llenas: el hechizo va a la bolsa")

func _recalcular_reliquias() -> void:
	rel = {"dano_mult": 1.0, "empuje_mult": 1.0}
	var vida_extra := 0.0
	var dano_pct := 0.0
	var ranuras_extra := 0
	dano_critico = float(Datos.b("combate", "dano_critico", 200))
	jugador.revivir = 0
	jugador.armadura_pct = 0.0
	jugador.esquiva_pct = 0.0
	jugador.dano_recibido_mult = 1.0
	jugador.tope_dano = 0.0
	jugador.espejo = false
	pociones_max = 3
	for r in reliquias:
		var d: Dictionary = Datos.reliquias[r]
		var lv := int(reliquias[r])
		var i1: float = float(d.int1[0]) + float(d.int1[1]) * (lv - 1)
		var i2: float = float(d.int2[0]) + float(d.int2[1]) * (lv - 1)
		var i3: float = float(d.int3[0]) + float(d.int3[1]) * (lv - 1)
		var f1: float = float(d.float1[0]) + float(d.float1[1]) * (lv - 1)
		var f2: float = float(d.float2[0]) + float(d.float2[1]) * (lv - 1)
		match str(d.efecto):
			"vida": vida_extra += i1
			"regen":
				jugador.regen_hasta = i1
				jugador.regen_ritmo = maxf(0.5, f1 * 2.0)
			"replica": _sumar("replica", i1)
			"vampiro":
				_sumar("vampiro", i1)
				rel.vampiro_ps = i2
			"almas":
				_sumar("almas", i1)
				rel.almas_dano = i2
			"monedas": _sumar("monedas", i1 * 10.0)
			"pm": _sumar("pm", i1)
			"pm_regen": _sumar("pm_regen", i1)
			"pm_muerte": _sumar("pm_muerte", i1)
			"armadura": jugador.armadura_pct += i1
			"esquiva": jugador.esquiva_pct += i1
			"ranura": ranuras_extra += int(i1)
			"revivir":
				jugador.revivir = maxi(0, lv - revivir_usados)
				jugador.revivir_pct = i1
				rel._revivir_reliquia = lv
			"brasas":
				rel.brasas = f1
				rel.brasas_dano = 6.0 * lv
			"critico": _sumar("critico", i1)
			"dano": dano_pct += i1
			"empuje": rel.empuje_mult = float(rel.empuje_mult) + i1 / 100.0
			"dano_critico": dano_critico = maxf(dano_critico, i1)
			"area": _sumar("area", i1)
			"velocidad": _sumar("velocidad", i1)
			"berserker":
				rel.berserker_umbral = i1
				rel.berserker = i2
			# ---- 0.6
			"quieto": rel.quieto = i1
			"escudo_muerte": _sumar("escudo_muerte", i1)
			"corona": rel.corona = [i1, f1, f2]
			"cola": rel.cola = i1
			"duendes": rel.duendes = int(i1)
			"atuendo": rel.atuendo = true
			"hombreras_oseas": rel.escudo_cada = [i2, i3]
			"minuto_escudo": _sumar("min_escudo", i1)
			"minuto_oro": rel.min_oro = [i1, i2]
			"minuto_cura": _sumar("min_cura", i1)
			"segadora": rel.segadora = f1
			"tobillera": rel.tobillera = [i1, i2, f1]
			"opciones_rel": _sumar("opciones", i1)
			"opciones_hech": _sumar("opciones", i1)
			"barba": rel.inv_mult = i1
			"cinturon_cura":
				rel.pocion_vida = i1
				rel.pocion_pm = i2
			"elixir": rel.elixir = i1
			"grilletes":
				_sumar("varitas_mod", i1)
				ranuras_extra += int(i2)
			"corazon_demoniaco": rel.corazon = i1
			"gota": rel.gota = f1
			"corona_osea": rel.corona_osea = [i1, i2]
			"renovar": _sumar("renovar", i1)
			"pico": rel.pico = [i1, i2]
			"cazador": rel.vision = lv
			"yelmo": jugador.tope_dano = maxf(1.0, f1)
			"fisico":
				dano_pct += i1
				jugador.dano_recibido_mult *= 1.0 + i2 / 100.0
			"ira": rel.ira = [maxf(1.0, i1), f1]
			"snap": rel.snap = true
			"infusion": _sumar("infusion", i1)
			"marca": rel.marca = true
			"cofre_inf": rel.cofre_inf = i1
			"oido": rel.oido = [i1, f1]
			"multicolor": rel.multicolor = 12.0
			"alas": rel.alas = i1
			"espejo": jugador.espejo = true
			"bolsa_valor": pociones_max += int(i1)
			"tonico": _sumar("tonico", i1)
			"campana": _sumar("campana", i1)
			"cinturon_pociones": pociones_max += int(i1)
			# ---- 2.0
			"alas":
				rel.alas = true
				_sumar("velocidad", 5.0)
			"orbe_mercader": rel.orbe_mercader = true
			"pipa": _sumar("enfriamiento", 12.0 * lv)
			"orejas": _sumar("velocidad", 10.0)
			"perforador": rel.perforador = 1
			"llave_plata": rel.llave_plata = true
			"llave_sangre": rel.llave_sangre = true
			"sombrero": rel.sombrero = true
			"brujula": rel.brujula = true
			"pandora": rel.pandora = maxi(1, int(i1))
			"refrigerante": _sumar("enfriamiento", i1)
			"ojo_cerradura": dano_pct += floorf(float(llaves) / maxf(1.0, i1)) * i2
			# ---- 0.18
			"maleficio": dano_pct += i1 * maldiciones.size()
			"merodeador": rel.merodeador = maxf(1.0, f1)
			"observacion": rel.observacion = true
			"amuleto": rel.amuleto = i1
			"pagare": rel.pagare = true
			"segundo_cerebro": rel.extra_rel = true
			"gafas": rel.extra_hech = true
			"arpon_dano": _sumar("arpon_pct", i1)
			"arpon_veneno": rel.arpon_veneno = maxf(1.0, i1)
			"arpon_rayo": rel.arpon_rayo = maxf(10.0, f1)
			"arpon_hielo": rel.arpon_hielo = maxf(0.5, f1)
			"arpon_fuego":
				_sumar("arpon_pct", i1)
				rel.arpon_fuego = [f1, f2]
			"arpon_capacidad": _sumar("arpon_pct", 10.0 * lv)
			# ---- 0.11: reliquias de personaje
			"pj_espejo": _sumar("varitas_mod", i1)
			"pj_espadachin": rel.pj_espadachin = maxf(0.5, f1)
			"pj_bian": rel.pj_bian = lv
			"pj_segadora": rel.quem_mult = maxf(1.0, f1)
			"pj_gunmancer":   # 2.1.28: crossover con Wizards and Guns: esquiva con cargas y críticos
				rel.pj_gm = [int(i1) + (1 if load("res://scripts/core/arbol_gm.gd").tiene("esquiva") else 0), f1]
				_sumar("critico", i2)
			"pj_forma": rel.pj_forma = [i1, i2, f1, maxf(1.0, f2)]
			"pj_druida": rel.pj_druida = [i1, f1]
			"pj_boticario":
				pociones_max += int(i1)
				rel.pj_boti = [maxf(1.0, i2), i3]
			"pj_buzo": rel.pj_buzo = true
			"tunica":
				_sumar("area", i1)
				rel.a_distancia = true
	for mid in maldiciones:
		var md: Dictionary = Datos.maldiciones[mid]
		var lvm := int(maldiciones[mid])
		var m1: float = float(md.int1[0]) + float(md.int1[1]) * (lvm - 1)
		var m2: float = float(md.int2[0]) + float(md.int2[1]) * (lvm - 1)
		var mf: float = float(md.float1[0]) + float(md.float1[1]) * (lvm - 1)
		match str(md.efecto):
			"enemigo_vel": _sumar("enemigo_vel", m1)
			"atrofia":
				if not reliquias.has(11):
					_sumar("velocidad", -m1)
			"reflujo": rel.vel_proy = float(rel.get("vel_proy", 1.0)) * maxf(0.2, 1.0 - m1 / 100.0)
			"fragilidad": dano_pct -= m1
			"letargo": _sumar("letargo", m1)
			"impaciencia": _sumar("pm_regen_pct", -m1)
			"supresion": _sumar("pm_pct", -m1)
			"ineficiente": rel.coste_pm = float(rel.get("coste_pm", 1.0)) * m1 / 100.0
			"empuje_inv": rel.empuje_mult = -absf(float(rel.empuje_mult))
			"profanamiento", "no_contenerme": _sumar("opciones", -m1)
			"sangre_furiosa": rel.sangre_furiosa = m1
			"mochila": pociones_max -= int(m1)
			"flaqueza": vida_extra -= m1
			"debilidad": _sumar("critico", m1)
			"tienda_letargica": _sumar("tienda_menos", m1)
			"miopia": _sumar("dispersion", m1)
			"desalino": rel.inv_div = maxf(1.0, m1)
			"vulnerabilidad": jugador.dano_recibido_mult *= 1.0 + m1 / 100.0
			"compresion": _sumar("area", -m1)
			"rencor": jugador.dano_recibido_mult *= 1.0 + minf(mf, floorf(oro / maxf(1.0, m1)) * m2) / 100.0
			"rebelion": rel.rebelion = true
			"complicado": _sumar("complicado", m1)
			"diagonal": rel.diagonal = true
			"engano": dano_pct += m1 if jugador.vida >= jugador.vida_max else m2
			"plaga": rel.plaga = true
			_:
				if not (reliquias.has(11) and str(md.efecto) in ["friccion", "inestable", "reloj"]):
					rel["m_" + str(md.efecto)] = [m1, m2, mf]
	# 2.1.20: bendiciones de la partida + entrenamiento permanente del personaje (menú Personajes)
	var bx := bendiciones.duplicate()
	var ent: Dictionary = Datos.entreno_total(int(personaje.get("id", Datos.personaje_id)))
	for k in ent:
		bx[k] = float(bx.get(k, 0.0)) + float(ent[k])
	dano_pct += float(bx.get("dano", 0.0))
	vida_extra += float(bx.get("vida", 0.0))
	_sumar("velocidad", float(bx.get("velocidad", 0.0)))
	_sumar("critico", float(bx.get("critico", 0.0)))
	_sumar("pm_regen", float(bx.get("pm_regen", 0.0)))
	_sumar("pm", float(bx.get("pm", 0.0)))
	# 2.1.20: pasivas del mercader y entrenamiento (recarga y coste con tope del 40 %)
	_sumar("pm_regen_pct", float(bx.get("pm_regen_pct", 0.0)))
	_sumar("enfriamiento", float(bx.get("enfriamiento", 0.0)))
	_sumar("area", float(bx.get("area", 0.0)))   # 2.1.22
	jugador.regen_vida = float(bx.get("regen_vida", 0.0))   # 2.1.24
	_sumar("duracion_proy", float(bx.get("duracion_proy", 0.0)))   # 2.1.25
	_sumar("duracion_inv", float(bx.get("duracion_inv", 0.0)))
	_sumar("cantidad_extra", float(bx.get("cantidad_extra", 0.0)))
	# 2.1.26: defensa, control, recogida y economía
	jugador.armadura_pct += float(bx.get("armadura", 0.0))
	jugador.esquiva_pct += float(bx.get("esquiva", 0.0))
	var gmr: Array = rel.get("pj_gm", [0, 2.2])   # 2.1.28: esquiva del Gunmancer
	var gm_antes: int = jugador.gm_max
	jugador.gm_max = int(gmr[0])
	jugador.gm_recarga = maxf(0.6, float(gmr[1]))
	if jugador.gm_max > gm_antes:
		jugador.gm_cargas = float(jugador.gm_max)
	if float(bx.get("vampiro", 0.0)) > 0.0:
		_sumar("vampiro", float(bx.vampiro))
		rel.vampiro_ps = maxf(float(rel.get("vampiro_ps", 0.0)), 2.0)
	if float(bx.get("vel_proy", 0.0)) > 0.0:
		rel.vel_proy = float(rel.get("vel_proy", 1.0)) * (1.0 + float(bx.vel_proy) / 100.0)
	rel.empuje_mult = float(rel.empuje_mult) * (1.0 + float(bx.get("empuje", 0.0)) / 100.0)
	_sumar("pm_muerte", float(bx.get("pm_muerte", 0.0)))
	_sumar("iman", float(bx.get("iman", 0.0)))
	_sumar("exp_pct", float(bx.get("exp_pct", 0.0)))
	_sumar("monedas", float(bx.get("monedas", 0.0)))
	# 2.1.23: pasivas abisales del personaje
	var pid := int(personaje.get("id", Datos.personaje_id))
	if Datos.tiene_abisal(pid, "sobrecarga"):
		rel.ab_sobrecarga = true
	if Datos.tiene_abisal(pid, "eco"):
		rel.eco = _eco
	if Datos.tiene_abisal(pid, "aliento"):   # una carga más, sumada a las del Reloj de arena si lo llevas
		var lv_r := int(rel.get("_revivir_reliquia", 0))
		jugador.revivir = maxi(0, lv_r + 1 - revivir_usados)
		if lv_r == 0:
			jugador.revivir_pct = 30.0
	dano_critico += float(bx.get("dano_critico", 0.0))
	rel.recarga = float(rel.get("recarga", 1.0)) * (1.0 - minf(40.0, float(bx.get("recarga_pct", 0.0))) / 100.0)
	rel.coste_pm = float(rel.get("coste_pm", 1.0)) * (1.0 - minf(40.0, float(bx.get("coste_pm_pct", 0.0))) / 100.0)
	if rel.has("pico"):
		dano_pct += floorf(oro / maxf(1.0, float(rel.pico[0]))) * float(rel.pico[1])
	if rel.has("ira"):
		dano_pct += floorf(maxf(0.0, jugador.vida_max - jugador.vida) / float(rel.ira[0])) * float(rel.ira[1])
	if rel.has("berserker") and jugador.vida < jugador.vida_max * float(rel.berserker_umbral) / 100.0:
		dano_pct += float(rel.berserker)
	rel.dano_mult = 1.0 + dano_pct / 100.0
	if rel.has("corazon"):
		rel.dano_mult = float(rel.dano_mult) * float(rel.corazon) / 100.0
	pociones_max += Datos.lab("pociones")
	grupos_activos.clear()
	for g in Datos.grupos_reliquias:
		var completo := true
		for it in g.items:
			if not reliquias.has(int(it)):
				completo = false
				break
		if completo:
			grupos_activos.append(g)
			match str(g.efecto):
				"vida": vida_extra += float(g.int1)
				"pm": _sumar("pm", float(g.int1))
				"escudo_extra": rel.escudo_extra = float(g.int1)
				"invencible": rel.inv_jefe = float(g.int1)
				"oro_toque": rel.oro_toque = int(g.int1)
	pociones_max = maxi(1, pociones_max)
	var vm := float(Datos.b("jugador", "vida", 60)) + vida_extra
	if rel.has("corazon"):
		vm = 1.0
	vm += vida_permanente
	if vm > jugador.vida_max:
		jugador.vida += vm - jugador.vida_max
	jugador.vida_max = maxf(1.0, vm)
	jugador.vida = minf(jugador.vida, jugador.vida_max)
	_recalcular_glob()
	for v in varitas + varitas_guardadas:
		var base := (v.datos.get("ranuras", []) as Array).size()
		var objetivo := base + ranuras_extra + int(v.get_meta("ranuras_compradas", 0))
		while v.ranuras.size() < objetivo:
			v.ranuras.append(0)
			v.bloqueadas.append(false)
		v.set_meta("ranuras_compradas", v.ranuras.size() - base - ranuras_extra)
		v.recalcular(rel)
	_firma_dinamica = _calc_firma_dinamica()

func _sumar(k: String, v: float) -> void:
	rel[k] = float(rel.get(k, 0.0)) + v

## Reliquias que dependen del oro o de la vida perdida: se recalculan solo cuando cambia el tramo.
func _calc_firma_dinamica() -> String:
	var f := ""
	for mid in maldiciones:
		var ef := str(Datos.maldiciones[mid].efecto)
		if ef == "rencor":
			f += "r" + str(floori(oro / 10.0))
		elif ef == "engano":
			f += "e" + str(jugador.vida >= jugador.vida_max)
	if rel.has("pico"):
		f += str(floori(oro / maxf(1.0, float(rel.pico[0]))))
	if rel.has("ira"):
		f += "|" + str(floori(maxf(0.0, jugador.vida_max - jugador.vida) / float(rel.ira[0])))
	return f

func _reliquias_activas(delta: float) -> void:
	if rel.has("berserker"):
		var activo := jugador.vida < jugador.vida_max * float(rel.berserker_umbral) / 100.0
		if activo != bool(rel.get("_berserk_on", false)):
			rel._berserk_on = activo
			_recalcular_reliquias()
			rel._berserk_on = activo
	if rel.has("brasas"):
		_brasas_t -= delta
		if _brasas_t <= 0:
			_brasas_t = 1.0
			for e: Enemigo in enemigos_cerca(jugador.position, float(rel.brasas) * PX):
				if e.vivo and e.position.distance_to(jugador.position) < float(rel.brasas) * PX:
					e.recibir(float(rel.brasas_dano) * float(rel.dano_mult), Vector2.ZERO, false)

# ---------------------------------------------------------------- muerte: sangre y restos (EF_Dead_Blood + Corpse_Meat del original)
const COLOR_SANGRE := Color(0.62, 0.04, 0.12, 0.9)

func _sangre(pos: Vector2, radio_m: float, restos: int, grande: bool) -> void:
	if not ajustes_sangre:
		return
	var m := Sprite2D.new()
	m.texture = Datos.tex("res://assets/fx/sangre/mancha%d.png" % randi_range(1, 4))
	m.modulate = COLOR_SANGRE
	m.rotation = randf() * TAU
	var esc := radio_m * PX * 3.0 / 230.0 * (1.6 if grande else 1.0)
	m.scale = Vector2(esc, esc * 0.75) * 0.4
	m.position = pos
	_capa_manchas.add_child(m)
	var tw := m.create_tween()
	tw.tween_property(m, "scale", Vector2(esc, esc * 0.75), 0.12).set_ease(Tween.EASE_OUT)
	tw.tween_interval(9.0)
	tw.tween_property(m, "modulate:a", 0.0, 3.0)
	tw.tween_callback(m.queue_free)
	_manchas.append(m)
	while _manchas.size() > int(Datos.b("combate", "tope_manchas", 90)):
		var v = _manchas.pop_front()
		if is_instance_valid(v):
			v.queue_free()
	# chorro en el momento de morir
	var c := Sprite2D.new()
	c.texture = Datos.tex("res://assets/fx/sangre/chorro%d.png" % randi_range(1, 4))
	c.modulate = COLOR_SANGRE
	c.offset = Vector2(0, -c.texture.get_height() * 0.5)
	c.rotation = randf_range(-0.5, 0.5)
	c.scale = Vector2.ONE * radio_m * PX * 2.0 / 300.0
	c.position = pos
	_capa_fx.add_child(c)
	var tc := c.create_tween()
	tc.tween_property(c, "modulate:a", 0.0, 0.35)
	tc.tween_callback(c.queue_free)
	# trozos de carne que saltan y se quedan un rato en el suelo
	for i in mini(restos, 3 if not grande else 7):
		if _restos.size() > int(Datos.b("combate", "tope_restos", 160)):
			var v = _restos.pop_front()
			if is_instance_valid(v):
				v.queue_free()
		var r := Sprite2D.new()
		r.texture = Datos.tex("res://assets/fx/restos/carne%d.png" % randi_range(1, 3))
		r.position = pos + Vector2(0, -radio_m * PX)
		r.rotation = randf() * TAU
		r.scale = Vector2.ONE * randf_range(0.38, 0.55) * (1.4 if grande else 1.0)
		_capa_manchas.add_child(r)
		_restos.append(r)
		var destino := pos + Vector2.from_angle(randf() * TAU) * randf_range(14, 52) * (1.5 if grande else 1.0)
		var tr := r.create_tween()
		tr.tween_property(r, "position", destino, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tr.parallel().tween_property(r, "rotation", r.rotation + randf_range(-6, 6), 0.35)
		tr.tween_interval(3.5)
		tr.tween_property(r, "modulate:a", 0.0, 1.5)
		tr.tween_callback(r.queue_free)

# ---------------------------------------------------------------- efectos
# ---------------------------------------------------------------- efectos originales (0.10)
var _fx_meta: Dictionary = {}
var _pool_anim: Array[Sprite2D] = []
var _anim_activas := 0

## Elemento según el color del hechizo: elige el impacto original (fuego, hielo, rayo, veneno, limo, vacío o arcano).
func _elemento(c: Color) -> String:
	if c.s < 0.25:
		return "Void" if c.v < 0.45 else "Player"
	var h := c.h * 360.0
	if h < 40.0 or h >= 330.0:
		return "Fire"
	if h < 70.0:
		return "Thunder"
	if h < 160.0:
		return "Venom"
	if h < 250.0:
		return "Frozen"
	return "Player"

const COLOR_EXPLOSION := {"Fire": "Orange", "Thunder": "Yellow", "Venom": "Green", "Frozen": "Cyan", "Player": "Purple", "Void": "Void"}

## Reproduce una animación original (hoja de assets/fx/anim) en el mundo.
func efecto_anim(nombre: String, pos: Vector2, tam_px: float, rot: float = 0.0) -> bool:
	if _fx_meta.is_empty():
		_fx_meta = Datos._leer("res://assets/fx/anim/meta.json")
	var m: Dictionary = _fx_meta.get(nombre, {})
	if m.is_empty() or _anim_activas > int(Datos.b("combate", "tope_efectos", 70)):
		return false
	var s: Sprite2D = _pool_anim.pop_back() if not _pool_anim.is_empty() else null
	if s == null:
		s = Sprite2D.new()
		s.material = Datos.mat_suma
		_capa_fx.add_child(s)
	_anim_activas += 1
	s.texture = Datos.tex("res://assets/fx/anim/%s.png" % nombre)
	s.hframes = int(m.cols)
	s.vframes = int(ceili(float(m.frames) / float(m.cols)))
	s.frame = 0
	s.visible = true
	s.modulate = Color.WHITE
	s.position = pos
	s.rotation = rot
	s.scale = Vector2.ONE * tam_px / maxf(float(m.w), float(m.h))
	var n := int(m.frames)
	var tw := s.create_tween()
	tw.tween_property(s, "frame", n - 1, n / 30.0).from(0)
	tw.tween_callback(func():
		_anim_activas -= 1
		s.visible = false
		_pool_anim.append(s))
	return true

func impacto(pos: Vector2, color: Color, tam: float = 1.0, familia: int = 0, elem: String = "") -> void:
	if familia > 0 and fx_orig and fx_orig.activo() and fx_orig.impacto(pos, familia, elem if elem != "" else _elemento(color), tam):
		return
	if not efecto_anim("Hit_" + _elemento(color), pos, 70.0 * tam, randf() * TAU):
		chispa(pos, color, tam)

func explosion(pos: Vector2, radio_m: float, color: Color, familia: int = 0, elem: String = "") -> void:
	if rompibles:
		rompibles.golpear(pos, radio_m * PX, 60.0, true)   # 2.1.16: las explosiones rompen lo que pillan
	if familia > 0 and fx_orig and fx_orig.activo() and fx_orig.explosion(pos, familia, elem if elem != "" else _elemento(color), radio_m):
		return
	efecto_anim("FallExplosion_" + str(COLOR_EXPLOSION.get(_elemento(color), "Purple")), pos, radio_m * PX * 2.4)

func chispa(pos: Vector2, color: Color, tam: float = 1.0) -> void:
	var s: Sprite2D = _pool_chispas.pop_back() if not _pool_chispas.is_empty() else null
	if s == null:
		if _capa_fx.get_child_count() > 2500:
			return
		s = Sprite2D.new()
		s.texture = Datos.tex("res://assets/fx/flare04.png")
		s.material = Datos.mat_suma
		_capa_fx.add_child(s)
	s.visible = true
	s.modulate = color
	s.position = pos
	s.scale = Vector2.ONE * 0.35 * tam
	s.rotation = randf() * TAU
	var tw := s.create_tween()
	tw.tween_property(s, "scale", Vector2.ONE * 0.05, 0.22)
	tw.parallel().tween_property(s, "modulate:a", 0.0, 0.22)
	tw.tween_callback(func():
		s.visible = false
		_pool_chispas.append(s))

func anillo(pos: Vector2, radio_m: float, color: Color) -> void:
	var s := Sprite2D.new()
	s.texture = Datos.tex("res://assets/fx/circle_chunkyborder.png")
	var m := Datos.mat_suma
	s.material = m
	s.modulate = Color(color, 0.9)
	s.position = pos
	var final := radio_m * PX * 2.0 / 128.0
	s.scale = Vector2.ONE * final * 0.3
	_capa_fx.add_child(s)
	var g := Sprite2D.new()
	g.texture = Datos.tex("res://assets/fx/glow_001.png")
	g.material = m
	g.modulate = Color(color, 0.55)
	g.scale = Vector2.ONE * final
	s.add_child(g)
	var tw := s.create_tween()
	tw.tween_property(s, "scale", Vector2.ONE * final, 0.18).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(s, "modulate:a", 0.0, 0.32)
	tw.tween_callback(s.queue_free)

func rayo(a: Vector2, b: Vector2, color: Color, ancho: float) -> void:
	var l := Line2D.new()
	var m := Datos.mat_suma
	l.material = m
	l.width = ancho
	l.default_color = color
	var n := 8
	for i in n + 1:
		var k := i / float(n)
		var q := a.lerp(b, k)
		if i > 0 and i < n:
			q += (b - a).orthogonal().normalized() * randf_range(-10, 10)
		l.add_point(q)
	_capa_fx.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "modulate:a", 0.0, 0.18)
	tw.tween_callback(l.queue_free)

func numero(pos: Vector2, d: float, crit: bool) -> void:
	dano_total += d
	dano_por_familia[_fuente] = float(dano_por_familia.get(_fuente, 0.0)) + d
	if _numeros > 60 or not hud.numeros_activos:
		return
	_numeros += 1
	var lb: Label = _pool_numeros.pop_back() if not _pool_numeros.is_empty() else null
	if lb == null:
		lb = Label.new()
		lb.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.15))
		lb.add_theme_constant_override("outline_size", 6)
		lb.z_index = 50
		_capa_fx.add_child(lb)
	lb.visible = true
	lb.modulate = Color.WHITE
	lb.text = str(int(round(d)))
	lb.add_theme_font_size_override("font_size", 26 if crit else 18)
	lb.add_theme_color_override("font_color", Color(1, 0.85, 0.3) if crit else Color.WHITE)
	lb.position = pos + Vector2(randf_range(-14, 6), -10)
	var tw := lb.create_tween()
	tw.tween_property(lb, "position:y", lb.position.y - 34, 0.5)
	tw.parallel().tween_property(lb, "modulate:a", 0.0, 0.5).set_delay(0.2)
	tw.tween_callback(func():
		_numeros -= 1
		lb.visible = false
		_pool_numeros.append(lb))

# ---------------------------------------------------------------- final
func _victoria() -> void:
	if terminada:
		return
	if Datos.mundo and not _mundo_hecho:
		if Datos.mapa_id < 10:
			_siguiente_piso()
		elif not en_final:
			_empezar_final()
		return
	terminada = true
	Datos.registrar_victoria()
	cerrar_partida(true)
	Sonido.efecto("SE_RewardShow")
	cinematica("final" if _mundo_hecho else "piso_fin:%d" % Datos.mapa_id, func(): hud.final(true))

## 1.0 (balance): como el "BossFightWeaken" del Sin Fin original, un jefe que dura más de 75 s pierde
## un 10 % de su vida cada 12 s. Así una pelea no se eterniza aunque la build vaya floja o haya muchas invocaciones.
func _debilitar_jefes(delta: float) -> void:
	for e in enemigos:
		if not is_instance_valid(e) or not e.vivo or not e.es_jefe or e.es_segador:
			continue
		var id := e.get_instance_id()
		var t: float = float(_jefes_t.get(id, 0.0)) + delta
		_jefes_t[id] = t
		if t > 75.0 and fmod(t - 75.0, 12.0) < delta:
			e.recibir(e.vida_max * 0.10, Vector2.ZERO, false)
			hud.aviso("%s se debilita" % str(Datos.enemigos.get(e.clave, {}).get("nombre", "El jefe")))

# ---------------------------------------------------------------- Mundo completo (1.0)
## Piso superado en Mundo completo: cuenta como victoria del piso y se pasa al siguiente con la misma build.
func _siguiente_piso() -> void:
	cinematica("piso_fin:%d" % Datos.mapa_id)
	Datos.registrar_victoria()
	Datos.mapa_id += 1
	if not Datos.progreso.jugados.has(Datos.mapa_id):
		Datos.progreso.jugados.append(Datos.mapa_id)
	tiempo_piso = 0.0
	_jefes_hechos.clear()
	_jefe_final = null
	if segador != null and is_instance_valid(segador):
		segador.queue_free()
	segador = null
	for e in enemigos:
		if is_instance_valid(e):
			e.queue_free()
	enemigos.clear()
	for b in balas:
		b.n.queue_free()
	balas.clear()
	# lo que quedó en el suelo del piso anterior se recoge al pasar
	for b in botin:
		if b.tipo == "exp" or b.tipo == "oro":
			_recoger(b)
		b.n.queue_free()
	botin.clear()
	_mercader_minutos = [3.0, 8.0, 13.0, 18.0, 23.0, 28.0]
	_spawn_t = 2.0
	_elite_t = 0.0
	cambiar_tema()
	cofres_pendientes += 1
	jugador.curar(jugador.vida_max * 0.3)
	hud.aviso("¡Piso superado! Piso %d" % Datos.mapa_id)
	cinematica("piso_inicio:%d" % Datos.mapa_id)
	Sonido.efecto("SE_RewardShow")
	Datos.guardar_progreso()

## Tras el piso 10: el Devorador eterno en su forma verdadera. En Pesadilla, después llega el jefe secreto.
func _empezar_final() -> void:
	Datos.registrar_victoria()
	en_final = true
	for e in enemigos:
		if is_instance_valid(e) and not e.es_jefe:
			e.queue_free()
	enemigos = enemigos.filter(func(e): return is_instance_valid(e) and not e.is_queued_for_deletion())
	_final_jefe = _crear_enemigo("j_devorador_final", _punto_borde(randf() * TAU), 0.85, false)
	_final_jefe.set_meta("jefe_m", -1.0)
	_ajustar_a_dps(_final_jefe, 90.0)
	hud.jefe(_final_jefe)
	hud.aviso("¡El Devorador eterno muestra su forma verdadera!")
	Sonido.musica("BGM_BossChapter5")
	Sonido.efecto("SE_Boss10_Angry")
	Opciones.vibrar(200)
	for i in 3:
		_crear_enemigo(tipo_elite(), _punto_borde(randf() * TAU), 2.0, true)

## Tu daño por segundo de los últimos 2 minutos.
func dps_reciente() -> float:
	if _dano_hist.size() < 2:
		return 0.0
	var a: Array = _dano_hist[0]
	var b: Array = _dano_hist[_dano_hist.size() - 1]
	return (float(b[1]) - float(a[1])) / maxf(1.0, float(b[0]) - float(a[0]))

## En Mundo completo la build crece mucho de piso en piso: los jefes aguantan al menos unos segundos a tu ritmo de daño
## (el Devorador eterno absorbe la magia del mundo).
func _ajustar_a_dps(e: Enemigo, segundos: float) -> void:
	var minimo := dps_reciente() * segundos
	if minimo > e.vida_max:
		e.vida_max = minimo
		e.vida = minimo
		e.fijar_tope()

# ---------------------------------------------------------------- cinemáticas (1.1)
## Pone en cola la cinemática de ese momento (si la hay y toca según Opciones) y pausa la partida mientras dura.
## "despues" se llama al acabar (o enseguida si no hay cinemática).
func cinematica(cuando: String, despues: Callable = Callable()) -> void:
	var c: Dictionary = Datos.cinematica_de(cuando)
	if c.is_empty() or not Datos.cine_toca(str(c.id)) or DisplayServer.get_name() == "headless":
		if despues.is_valid():
			despues.call()
		return
	_cola_cine.append([c, despues])
	if not _en_cine:
		_pausa_antes_cine = en_pausa
		_en_cine = true
		_siguiente_cine()

func _siguiente_cine() -> void:
	if _cola_cine.is_empty():
		_en_cine = false
		en_pausa = _pausa_antes_cine
		return
	en_pausa = true
	if hud:
		hud._soltar_joy()
	var par: Array = _cola_cine.pop_front()
	var v: Control = load("res://scripts/ui/cinematica.gd").new()
	v.datos = par[0]
	hud.add_child(v)
	v.terminado.connect(func():
		var cb: Callable = par[1]
		if cb.is_valid():
			cb.call()
		_siguiente_cine())

func _cines_inicio() -> void:
	if sf:
		cinematica("sin_fin")
		return
	cinematica("inicio_primera")
	cinematica("piso_inicio:%d" % Datos.mapa_id)

# ---------------------------------------------------------------- 2.0: llaves y efectos de puertas
func cambiar_llaves(n: int) -> void:
	llaves = maxi(0, llaves + n)
	if n > 0 and hud:
		hud.aviso("+%d llave%s" % [n, "s" if n > 1 else ""])
	if reliquias.has(83):
		_recalcular_reliquias()

## Gasta una llave (dos con Cerraduras complejas; ninguna con la Llave de plata). false si no tienes.
func usar_llave() -> bool:
	if rel.has("llave_plata"):
		return true
	var coste := 2 if rel.has("m_cerraduras") else 1
	if llaves < coste:
		return false
	cambiar_llaves(-coste)
	Datos.sumar_stat("llaves_usadas", coste)
	return true

## Al cruzar una puerta (modo clásico) o cada minuto en los demás modos: Puerta de espinas, Bolsa desgastada, Caja de Pandora.
func _al_cruzar_puerta(en_sala: bool) -> void:
	if rel.has("m_espinas"):
		jugador.recibir(maxf(1.0, float(rel.m_espinas[0])))
	if rel.has("m_bolsa_gastada"):
		oro = maxi(0, oro - maxi(1, int(rel.m_bolsa_gastada[0])))
	if rel.has("pandora"):
		for k in mini(int(rel.pandora), bolsa.size()):
			bolsa[k] = hechizo_al_azar(int(Datos.hechizos[bolsa[k]].level), bolsa[k])
	if en_sala:
		_levita_t = 0.0
		if rel.has("m_disipacion"):
			for v in varitas:
				v.mp = 0.0
		if rel.has("m_timidez"):
			_timidez_t = maxf(1.0, float(rel.m_timidez[2]))

## Al aparecer un jefe: Disipación mágica y Timidez (fuera del clásico).
func al_aparecer_jefe() -> void:
	if cl:
		return
	if rel.has("m_disipacion"):
		for v in varitas:
			v.mp = 0.0
	if rel.has("m_timidez"):
		_timidez_t = maxf(1.0, float(rel.m_timidez[2]))

## Apuesta sombría: tras un jefe (o una sala limpia en el clásico) pierdes o ganas vida máxima según si te hirieron.
func _apuesta() -> void:
	if rel.has("m_apuesta"):
		var a: Array = rel.m_apuesta
		vida_permanente += -float(a[0]) if _apuesta_herido else maxf(1.0, float(a[1]))
		_recalcular_reliquias()
	_apuesta_herido = false

## Llave del reinicio: reforja todo lo que llevas (como en el original) y la llave desaparece.
func reforjar_todo() -> void:
	for v in varitas + varitas_guardadas:
		for k in v.ranuras.size():
			if int(v.ranuras[k]) != 0:
				v.ranuras[k] = hechizo_al_azar(int(Datos.hechizos[v.ranuras[k]].level), v.ranuras[k])
	for k in bolsa.size():
		bolsa[k] = hechizo_al_azar(int(Datos.hechizos[bolsa[k]].level), bolsa[k])
	var nuevas := {}
	for r in reliquias:
		var d: Dictionary = Datos.reliquias[r]
		if bool(d.get("personaje", false)):
			nuevas[r] = reliquias[r]
			continue
		var otras: Array = Datos.reliquias.keys().filter(func(x): return int(Datos.reliquias[x].rareza) == int(d.rareza) and not nuevas.has(x) and not reliquias.has(x) and not Datos.reliquia_bloqueada(int(x)) and str(Datos.reliquias[x].efecto) != "llave_reinicio")
		nuevas[otras[randi() % otras.size()] if not otras.is_empty() else r] = 1
	reliquias = nuevas
	for k in pociones.size():
		pociones[k] = _pocion_al_azar()
	var nm := maldiciones.size()
	maldiciones.clear()
	for k in nm:
		ganar_maldicion()
	_recalcular_reliquias()
	hud.aviso("Llave del reinicio: ¡todo se reforja!")
	Sonido.efecto("SE_RewardShow")

func _mundo_final() -> void:
	if _final_jefe != null and is_instance_valid(_final_jefe) and _final_jefe.vivo:
		return
	if Datos.modo == "pesadilla" and _secreto == null:
		_secreto = _crear_enemigo("j_productor", _punto_borde(randf() * TAU), 0.85, false)
		_secreto.set_meta("jefe_m", -2.0)
		_ajustar_a_dps(_secreto, 75.0)
		hud.jefe(_secreto)
		hud.aviso("¿Qué hace aquí el productor?")
		Sonido.musica("BGM_Boss_Dave")
		return
	if _secreto != null and is_instance_valid(_secreto) and _secreto.vivo:
		return
	en_final = false
	_mundo_hecho = true
	Datos.sumar_stat("mundos", 1)
	if _secreto != null:
		Datos.max_stat("productor", 1)
	_victoria()

func _derrota() -> void:
	if terminada:
		return
	await get_tree().create_timer(1.6).timeout
	terminada = true
	cerrar_partida(false)
	Sonido.parar_musica()
	hud.final(false)

# ---------------------------------------------------------------- 0.18: arpón, elección extra y trampas
var _ultima_eleccion: Dictionary = {}

func tiene_arpon() -> bool:
	for v in varitas:
		for s in v.ranuras + v.secundarias:
			if str(Datos.hechizos.get(int(s), {}).get("comportamiento", "")).begins_with("arpon"):
				return true
	for s in bolsa:
		if str(Datos.hechizos.get(int(s), {}).get("comportamiento", "")).begins_with("arpon"):
			return true
	return false

## Gafas de erudito / Segundo cerebro: tras elegir, otra elección con las opciones que quedan del mismo tipo.
func _quizas_reabrir(opciones: Array, o: Dictionary) -> void:
	if bool(o.get("_extra", false)):
		return
	var tipo := str(o.get("tipo", ""))
	var clave := "extra_hech" if tipo == "hechizo" else ("extra_rel" if tipo == "reliquia" else "")
	if clave == "" or not rel.has(clave):
		return
	var resto: Array = []
	for x in opciones:
		if x != o and str(x.get("tipo", "")) == tipo:
			var y: Dictionary = x.duplicate()
			y["_extra"] = true
			resto.append(y)
	if resto.is_empty():
		return
	_reabrir = resto
	mejoras_pendientes += 1

## Trampas del original según el bioma (telarañas, pinchos, pozos, lanzallamas y cintas).
const TRAMPAS_TEMA := {"bosque": ["telarana"], "bosque_rojo": ["telarana"], "cripta": ["pinchos", "telarana", "columnas"], "cripta_honda": ["pinchos", "telarana", "columnas", "reloj"],
	"ruinas": ["pozo", "pinchos", "columnas"], "ruinas_cristal": ["pozo", "pinchos", "reloj"], "templo": ["lanzallamas", "pinchos", "reloj", "columnas"], "templo_azul": ["lanzallamas", "pinchos", "reloj"],
	"abismo": ["cinta", "pozo", "pozo_inverso"], "abismo_hondo": ["cinta", "pozo", "lanzallamas", "pozo_inverso"]}

func _trampas(delta: float) -> void:
	en_telarana = false
	if cl:
		return
	if not bool(Opciones.v.get("trampas", true)):
		return
	_trampa_t -= delta
	var lista: Array = TRAMPAS_TEMA.get(str(mapa.get("tema", "bosque")), [])
	if _trampa_t <= 0.0 and trampas.size() < 7 and not lista.is_empty():
		_trampa_t = 18.0
		var t: Node2D = preload("res://scripts/juego/trampa.gd").new()
		t.partida = self
		t.tipo = str(lista[randi() % lista.size()])
		t.position = jugador.position + Vector2.from_angle(randf() * TAU) * randf_range(6.0, 11.0) * PX
		_capa_deco.add_child(t)
		trampas.append(t)
	var quedan: Array = []
	for t in trampas:
		if not is_instance_valid(t):
			continue
		if t.position.distance_to(jugador.position) > 32.0 * PX:
			t.queue_free()
			continue
		t.actualizar(delta)
		quedan.append(t)
	trampas = quedan

# ---------------------------------------------------------------- maldiciones (0.14)
func maldicion_al_azar() -> int:
	var l: Array = []
	for id in Datos.maldiciones:
		if Datos.sin_fin and not bool(Datos.maldiciones[id].get("sin_fin", true)):
			continue
		if int(maldiciones.get(id, 0)) < int(Datos.maldiciones[id].max):
			l.append(id)
	return int(l[randi() % l.size()]) if not l.is_empty() else 0

func ganar_maldicion(id: int = 0) -> void:
	if id == 0:
		id = maldicion_al_azar()
	if id == 0:
		return
	var md: Dictionary = Datos.maldiciones[id]
	if str(md.efecto) == "desvanecimiento":
		var l: Array = reliquias.keys().filter(func(r): return not bool(Datos.reliquias[r].get("personaje", false)))
		if not l.is_empty():
			var r: int = l[randi() % l.size()]
			reliquias.erase(r)
			hud.aviso("Maldición: pierdes %s" % str(Datos.reliquias[r].nombre))
		_recalcular_reliquias()
		return
	if str(md.efecto) == "olvido_llave":
		llaves = 0
		if hud:
			hud.aviso("Maldición: %s (pierdes todas las llaves)" % str(md.nombre))
		_recalcular_reliquias()
		return
	maldiciones[id] = int(maldiciones.get(id, 0)) + 1
	if hud:
		hud.aviso("Maldición: " + str(md.nombre))
	Sonido.efecto("SE_UICurseFlyFinish", -2)
	if str(md.efecto) == "caracol" and not is_instance_valid(get_meta("caracol", null)):
		set_meta("caracol", _crear_enemigo("caracol", jugador.position + Vector2(12.0 * PX, 0), 1.0, false))
	_recalcular_reliquias()

## Quita una maldición (la más reciente). Vieja herida duele al quitarla.
func purificar() -> bool:
	if maldiciones.is_empty():
		return false
	var id: int = maldiciones.keys()[maldiciones.size() - 1]
	var md: Dictionary = Datos.maldiciones[id]
	if str(md.efecto) == "vieja_herida":
		jugador.recibir(float(md.int1[0]) + float(md.int1[1]) * (int(maldiciones[id]) - 1))
	maldiciones[id] = int(maldiciones[id]) - 1
	if int(maldiciones[id]) <= 0:
		maldiciones.erase(id)
	if str(md.efecto) == "caracol" and not maldiciones.has(id):
		var c = get_meta("caracol", null)
		if is_instance_valid(c):
			c.queue_free()
			enemigos.erase(c)
	hud.aviso("Purificada: " + str(md.nombre))
	_recalcular_reliquias()
	return true

func _maldiciones_al_recibir() -> void:
	if rel.has("m_desliz"):
		oro = maxi(0, oro - int(rel.m_desliz[0]))
	if rel.has("m_inestable"):
		jugador.position += Vector2.from_angle(randf() * TAU) * randf_range(3.0, 6.0) * PX
	if rel.has("m_perpetuo") and randf() * 100.0 < float(rel.m_perpetuo[0]):
		vida_permanente -= 1.0
		_recalcular_reliquias()
	# Rigidez: no atacas un rato tras un golpe, pero luego tienes 3 s de margen para que no se encadene
	if rel.has("m_rigidez") and _rigidez_t <= -3.0:
		_rigidez_t = float(rel.m_rigidez[2])

func _maldiciones_vivas(delta: float) -> void:
	if _rigidez_t > -3.0:
		_rigidez_t -= delta
	if entrada_tactil != Vector2.ZERO:
		_ultima_dir = entrada_tactil.normalized()
	if rel.has("m_bombas"):
		_bomba_t -= delta
		if _bomba_t <= 0.0:
			_bomba_t = 15.0
			var p := jugador.position + Vector2.from_angle(randf() * TAU) * randf_range(1.0, 3.0) * PX
			anillo(p, 1.6, Color(1.0, 0.3, 0.2))
			Sonido.efecto("SE_Monster3_ExplosionBefore", -6)
			get_tree().create_timer(1.2).timeout.connect(func():
				explosion(p, 1.6, Color(1.0, 0.4, 0.2))
				Sonido.efecto("SE_Monster3_Explosion", -6)
				if jugador.position.distance_to(p) < 1.6 * PX:
					jugador.recibir(8.0))
	if rel.has("m_reloj"):
		_hist_pos.append([tiempo, jugador.position])
		while not _hist_pos.is_empty() and tiempo - float(_hist_pos[0][0]) > float(rel.m_reloj[2]) + 0.1:
			_hist_pos.pop_front()
		_reloj_t -= delta
		if _reloj_t <= 0.0 and not _hist_pos.is_empty():
			_reloj_t = 10.0
			jugador.position = _hist_pos[0][1]
			efecto_anim("Hit_Void", jugador.position, 90.0)
	if rel.has("m_ceguera") and _ceguera == null:
		_ceguera = ColorRect.new()
		var sh := Shader.new()
		sh.code = "shader_type canvas_item; void fragment(){ vec2 d = UV - vec2(0.5); d.x *= SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x; COLOR = vec4(0.0, 0.0, 0.02, smoothstep(0.18, 0.42, length(d)) * 0.93); }"
		var mat := ShaderMaterial.new()
		mat.shader = sh
		_ceguera.material = mat
		_ceguera.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ceguera.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hud.add_child(_ceguera)
		hud.move_child(_ceguera, 0)
	elif not rel.has("m_ceguera") and _ceguera != null:
		_ceguera.queue_free()
		_ceguera = null
	hud.ocultar_estado(rel.has("m_desconcierto"))

# ---------------------------------------------------------------- guardar a mitad de partida (0.12)
func _varita_a_dic(v: Varita) -> Dictionary:
	return {"id": v.id, "ranuras": Array(v.ranuras), "secundarias": Array(v.secundarias), "bloqueadas": Array(v.bloqueadas),
		"sec_bloqueadas": Array(v.sec_bloqueadas), "apuntado": v.apuntado, "compradas": int(v.get_meta("ranuras_compradas", 0))}

func _dic_a_varita(d: Dictionary) -> Varita:
	var v := Varita.new(int(d.id))
	v.ranuras.assign((d.ranuras as Array).map(func(x): return int(x)))
	v.secundarias.assign((d.secundarias as Array).map(func(x): return int(x)))
	v.bloqueadas.assign((d.bloqueadas as Array).map(func(x): return bool(x)))
	v.sec_bloqueadas.assign((d.sec_bloqueadas as Array).map(func(x): return bool(x)))
	v.apuntado = str(d.get("apuntado", "cercano"))
	v.set_meta("ranuras_compradas", int(d.get("compradas", 0)))
	return v

## Estado de la partida para "Guardar y salir" (los enemigos en pantalla no se guardan).
func guardar_estado() -> bool:
	var jefes_vivos: Array = []
	for e in enemigos:
		if is_instance_valid(e) and e.vivo and e.has_meta("jefe_m"):
			jefes_vivos.append(float(e.get_meta("jefe_m")))
	var hechos: Array = []
	for k in _jefes_hechos:
		if not jefes_vivos.has(float(k)):
			hechos.append(float(k))
	var rel_g := {}
	for r in reliquias:
		rel_g[str(r)] = reliquias[r]
	var d := {"version": 1, "mapa": Datos.mapa_id, "estrellas": Datos.estrellas, "personaje": Datos.personaje_id, "desafios": Datos.desafios,
		"tiempo": tiempo, "nivel": nivel, "exp": exp, "exp_siguiente": exp_siguiente, "oro": oro, "bajas": bajas, "dano_total": dano_total,
		"vida": jugador.vida, "escudo": jugador.escudo, "varitas": varitas.map(_varita_a_dic), "guardadas": varitas_guardadas.map(_varita_a_dic),
		"bolsa": Array(bolsa), "reliquias": rel_g, "pociones": Array(pociones), "bendiciones": bendiciones, "vida_permanente": vida_permanente,
		"revivir_usados": revivir_usados, "maldiciones": maldiciones, "reciclajes": reciclajes, "modo": Datos.modo, "jefes_hechos": hechos, "jefes_muertos": jefes_muertos, "esencia_partida": esencia_partida, "pociones_bebidas": pociones_bebidas,
		"reliquias_ganadas": reliquias_ganadas, "mercader": _mercader_minutos, "mejoras": mejoras_pendientes, "cofres": cofres_pendientes,
		"meta": {"estatuas_usadas": int(get_meta("estatuas_usadas", 0)), "ranuras_tienda": int(get_meta("ranuras_tienda", 0))},
		"sin_fin": sf.estado() if sf else {},
		"llaves": llaves,
		"mundo": {"tiempo_piso": tiempo_piso, "final": en_final} if Datos.mundo else {},
		"clasico": cl.estado().merged({"final": en_final}) if cl else {}}
	var f := FileAccess.open(Datos.ruta_partida(), FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(d))
	Datos.guardar_progreso()
	return true

func cargar_estado(d: Dictionary) -> void:
	tiempo = float(d.tiempo)
	nivel = int(d.nivel)
	exp = float(d.exp)
	exp_siguiente = float(d.exp_siguiente)
	oro = int(d.oro)
	bajas = int(d.bajas)
	dano_total = float(d.get("dano_total", 0.0))
	varitas.clear()
	for x in d.varitas:
		varitas.append(_dic_a_varita(x))
	varitas_guardadas.clear()
	for x in d.get("guardadas", []):
		varitas_guardadas.append(_dic_a_varita(x))
	bolsa.assign((d.bolsa as Array).map(func(x): return int(x)))
	reliquias.clear()
	for k in d.reliquias:
		reliquias[int(k)] = int(d.reliquias[k])
	pociones.assign((d.pociones as Array).map(func(x): return int(x)))
	bendiciones = d.get("bendiciones", {})
	vida_permanente = float(d.get("vida_permanente", 0.0))
	revivir_usados = int(d.get("revivir_usados", 0))
	reciclajes = int(d.get("reciclajes", 0))
	maldiciones.clear()
	for k in d.get("maldiciones", {}):
		maldiciones[int(k)] = int(d.maldiciones[k])
	_jefes_hechos.clear()
	for m in d.get("jefes_hechos", []):
		_jefes_hechos[float(m)] = true
	jefes_muertos = int(d.get("jefes_muertos", 0))
	esencia_partida = int(d.get("esencia_partida", 0))
	pociones_bebidas = int(d.get("pociones_bebidas", 0))
	reliquias_ganadas = int(d.get("reliquias_ganadas", 0))
	_mercader_minutos = d.get("mercader", [])
	mejoras_pendientes = int(d.get("mejoras", 0))
	cofres_pendientes = int(d.get("cofres", 0))
	for k in d.get("meta", {}):
		set_meta(k, d.meta[k])
	llaves = int(d.get("llaves", 0))
	if sf and d.get("sin_fin") is Dictionary:
		sf.cargar(d.sin_fin)
	if cl and d.get("clasico") is Dictionary:
		cl.cargar(d.clasico)
		if bool(d.clasico.get("final", false)):
			_empezar_final.call_deferred()
	if Datos.mundo and d.get("mundo") is Dictionary and not (d.mundo as Dictionary).is_empty():
		tiempo_piso = float(d.mundo.get("tiempo_piso", 0.0))
		if bool(d.mundo.get("final", false)):
			_empezar_final.call_deferred()
	_recalcular_reliquias()
	jugador.vida = minf(float(d.vida), jugador.vida_max)
	jugador.escudo = float(d.get("escudo", 0.0))
	hud.aviso("Partida recuperada")

# ---------------------------------------------------------------- meta-progresión (0.11)
## Diamantes, estadísticas, Grimorio y logros al terminar (ganando, perdiendo o abandonando).
func cerrar_partida(victoria: bool) -> Dictionary:
	if _cerrada:
		return resumen_meta
	_cerrada = true
	var n_des := Datos.desafios.values().count(true) + (2 if Datos.modo == "dificil" else (4 if Datos.modo == "pesadilla" else 0))
	if sf:
		return _cerrar_sin_fin()
	var pureza := 0.6 if rel.has("m_baja_pureza") else 1.0
	var dia := int(pureza * round((tiempo / 60.0 * 1.5 + bajas / 150.0 + jefes_muertos * 8.0 + (25.0 if victoria else 0.0)) * Datos.dif("premio") * (0.6 + 0.4 * float(mapa.get("id", 1)) / 2.0) * (1.0 + 0.25 * n_des)))
	if FileAccess.file_exists(Datos.ruta_partida()):
		DirAccess.remove_absolute(Datos.ruta_partida())
	Datos.progreso.diamantes = int(Datos.progreso.diamantes) + dia
	Datos.sumar_stat("partidas", 1)
	Datos.sumar_stat("bajas_total", bajas)
	Datos.sumar_stat("jefes_total", jefes_muertos)
	Datos.sumar_stat("pociones_total", pociones_bebidas)
	Datos.sumar_stat("reliquias_total", reliquias_ganadas)
	Datos.max_stat("bajas_partida", bajas)
	Datos.max_stat("nivel_partida", nivel)
	for v in varitas + varitas_guardadas:
		_vistos.varitas[v.id] = true
		for s in v.ranuras + v.secundarias:
			if int(s) != 0 and Datos.hechizos.has(int(s)):
				_vistos.hechizos[str(Datos.hechizos[int(s)].familia)] = true
	for s in bolsa:
		_vistos.hechizos[str(Datos.hechizos[s].familia)] = true
	for c in _vistos:
		for id in _vistos[c]:
			Datos.ver(c, id)
	var nuc := jefes_muertos + (1 if victoria else 0)
	Datos.progreso.nucleos = int(Datos.progreso.get("nucleos", 0)) + nuc
	if _mundo_hecho:   # 2.1.28: el Gunmancer se desbloquea al terminar el Mundo completo en ★★★★+
		Datos.max_stat("mundo_estrellas", Datos.estrellas)
	var nuevos: Array = Datos.revisar_misiones(int(mapa.get("id", 1)), victoria, bajas, pociones_bebidas)
	nuevos.append_array(Datos.revisar_desbloqueos())
	if nuc > 0:
		nuevos.push_front("+%d núcleos del caos (para Nimiao)" % nuc)
	if _mundo_hecho:
		var extra := 150 + (150 if _secreto != null else 0)
		Datos.progreso.diamantes = int(Datos.progreso.diamantes) + extra
		dia += extra
		nuevos.push_front("¡Mundo completo! +%d ◆" % extra)
	if Datos.extremo():   # 2.1.22: esencia abisal: élites y jefes, más un bono al ganar
		var es := esencia_partida + ((10 * maxi(1, Datos.estrellas - 3) + (10 if Datos.mapa_id >= 9 else 0)) if victoria else 0)
		if es > 0:
			Datos.progreso["esencia"] = Datos.esencia() + es
			Datos.guardar_progreso()
			nuevos.push_front("+%d esencia abisal" % es)
	resumen_meta = {"diamantes": dia, "nuevos": nuevos}
	return resumen_meta

## 0.19: fin de una partida de Sin Fin: récord, ranking local (10 mejores), diamantes y núcleos.
func _cerrar_sin_fin() -> Dictionary:
	var hecha: int = int(sf.oleada) - 1
	if FileAccess.file_exists(Datos.ruta_partida()):
		DirAccess.remove_absolute(Datos.ruta_partida())
	var dia := int(round((hecha * 3.0 + bajas / 200.0 + jefes_muertos * 8.0) * (1.0 + 0.25 * Datos.desafios.values().count(true))))
	Datos.progreso.diamantes = int(Datos.progreso.diamantes) + dia
	Datos.progreso.nucleos = int(Datos.progreso.get("nucleos", 0)) + jefes_muertos
	Datos.sumar_stat("partidas", 1)
	Datos.sumar_stat("bajas_total", bajas)
	Datos.sumar_stat("jefes_total", jefes_muertos)
	Datos.max_stat("bajas_partida", bajas)
	Datos.max_stat("nivel_partida", nivel)
	Datos.max_stat("sin_fin", hecha)
	for c in _vistos:
		for id in _vistos[c]:
			Datos.ver(c, id)
	var nuevos: Array = Datos.registrar_sin_fin(hecha, tiempo, bajas, nivel)
	nuevos.append_array(Datos.revisar_desbloqueos())
	if jefes_muertos > 0:
		nuevos.push_front("+%d núcleos del caos (para Nimiao)" % jefes_muertos)
	resumen_meta = {"diamantes": dia, "nuevos": nuevos}
	return resumen_meta

var _ev_tienda_sf: Node = null
func abrir_tienda_sin_fin() -> void:
	# un surtido nuevo en cada visita del mercader
	if _ev_tienda_sf and is_instance_valid(_ev_tienda_sf):
		_ev_tienda_sf.queue_free()
	_ev_tienda_sf = Node.new()
	add_child(_ev_tienda_sf)
	abrir_tienda(_ev_tienda_sf)

func _reliquias_personaje(delta: float) -> void:
	Datos.max_stat("varitas", varitas.size())
	Datos.max_stat("oro_partida", oro)
	if segador != null and is_instance_valid(segador):
		_segador_t += delta
		if _segador_t >= 30.0:
			Datos.max_stat("segador", 1)
	_pj_t += delta
	_pj_t2 += delta
	var enf := clampf(1.0 - float(rel.get("enfriamiento", 0.0)) / 100.0, 0.4, 1.0)
	if rel.has("pj_espadachin") and _pj_t >= float(rel.pj_espadachin) * enf:
		_pj_t = 0.0
		varitas[0].mp = varitas[0].mp_max
	if rel.has("pj_bian") and _pj_t2 >= 5.0 * enf:
		_pj_t2 = 0.0
		var d := 25.0 * float(rel.pj_bian) * float(rel.dano_mult)
		for e in enemigos_cerca(jugador.position, 3.0 * PX):
			if e.vivo:
				e.recibir(d, (e.position - jugador.position).normalized(), false)
		efecto_anim("Hit_Void", jugador.position + Vector2(0, -20), 3.0 * PX * 2.0)
		Sonido.efecto("SE_Spell1012Explosion", -10)
	if rel.has("pj_forma"):
		var f: Array = rel.pj_forma
		if _pj_t >= float(f[3]) * enf:
			_pj_t = 0.0
			for e in enemigos_cerca(jugador.position, float(f[2]) * PX):
				if e.vivo:
					e.recibir(e.vida_max * float(f[1] if e.es_jefe else f[0]) / 100.0, (e.position - jugador.position).normalized(), false)
			explosion(jugador.position, float(f[2]), Color(1.0, 0.6, 0.3))
			hud.sacudir(6.0)
	if rel.has("pj_druida"):
		var dr: Array = rel.pj_druida
		for e in enemigos_cerca(jugador.position, float(dr[1]) * PX):
			if e.vivo and not e.es_segador:
				e.lento = maxf(e.lento, 0.25)
		if _pj_t >= 1.0:
			_pj_t = 0.0
			jugador.curar(1.0)

# ---------------------------------------------------------------- reliquias en vivo (0.6)
func varitas_max() -> int:
	if Datos.desafios.get("una_varita", false):
		return 1
	return maxi(1, int(Datos.b("jugador", "varitas_max", 3)) + int(rel.get("varitas_mod", 0.0)))

func mult_velocidad() -> float:
	var m := 0.5 if en_telarana else 1.0
	m *= 1.0 + (float(rel.get("velocidad", 0)) + float(varitas[0].glob.get("velocidad", 0.0))) / 100.0
	if rel.has("tobillera"):
		var t: Array = rel.tobillera
		m *= lerpf(float(t[0]) / 100.0, float(t[1]) / 100.0, clampf(_sin_dano_t / maxf(0.1, float(t[2])), 0.0, 1.0))
	if _rapidez_t > 0.0:
		m *= 1.0 + _rapidez_pct / 100.0
	if rel.has("m_grilletes"):
		m *= 0.75
	if rel.has("m_degeneracion") and _disparo_t > 0.0:
		m *= 0.8
	if _levita_t > 0.0:
		m *= 1.2
	return m

## Una reliquia nueva o de más nivel, con sus efectos de una sola vez.
func ganar_reliquia(id: int) -> void:
	var d: Dictionary = Datos.reliquias[id]
	if str(d.efecto) == "llave_reinicio":
		_vistos.reliquias[id] = true
		reliquias_ganadas += 1
		reforjar_todo()
		return
	reliquias_ganadas += 1
	_vistos.reliquias[id] = true
	reliquias[id] = int(reliquias.get(id, 0)) + 1
	var lv := int(reliquias[id])
	var i1: float = float(d.int1[0]) + float(d.int1[1]) * (lv - 1)
	var i2: float = float(d.int2[0]) + float(d.int2[1]) * (lv - 1)
	var i3: float = float(d.int3[0]) + float(d.int3[1]) * (lv - 1)
	match str(d.efecto):
		"hombreras_oseas": jugador.escudo += i1
		"semilla":
			jugador.semilla += i1
			jugador.semilla_premio = i2
		"bolsa_valor": oro += int(i3)
		"tesoro": mejorar_reliquia_al_azar()
	_recalcular_reliquias()

func mejorar_reliquia_al_azar() -> void:
	var l: Array = []
	for r in reliquias:
		if int(reliquias[r]) < int(Datos.reliquias[r].max) and str(Datos.reliquias[r].efecto) != "tesoro" and not bool(Datos.reliquias[r].get("personaje", false)) and not Datos.reliquia_bloqueada(int(r)):
			l.append(r)
	if l.is_empty():
		var comunes: Array = []
		for r in Datos.reliquias:
			if int(Datos.reliquias[r].rareza) == 1 and not reliquias.has(r) and not Datos.reliquia_bloqueada(int(r)):
				comunes.append(r)
		if comunes.is_empty():
			return
		var nueva: int = comunes[randi() % comunes.size()]
		reliquias[nueva] = 1
		if hud: hud.aviso("Reliquia nueva: " + str(Datos.reliquias[nueva].nombre))
	else:
		var r: int = l[randi() % l.size()]
		reliquias[r] = int(reliquias[r]) + 1
		if hud: hud.aviso("%s sube a Nv.%d" % [str(Datos.reliquias[r].nombre), int(reliquias[r])])
	_recalcular_reliquias()

func _al_recibir_dano() -> void:
	_sin_dano_t = 0.0
	_apuesta_herido = true
	_maldiciones_al_recibir()
	if rel.has("corona"):
		var c: Array = rel.corona
		for e in enemigos:
			if is_instance_valid(e) and e.vivo:
				var pct := float(c[2]) if e.es_jefe else float(c[1])
				e.recibir(e.vida_max * pct / 100.0 + float(c[0]), Vector2.ZERO, false, false)
		anillo(jugador.position, 6.0, Color(0.6, 0.85, 1.0))
	if rel.has("oido"):
		_rapidez_t = maxf(_rapidez_t, 1.5)
		_rapidez_pct = maxf(_rapidez_pct, float(rel.oido[0]))
		jugador.invencible = maxf(jugador.invencible, float(rel.oido[1]))
	if rel.has("alas"):
		_rapidez_t = 10.0
		_rapidez_pct = maxf(_rapidez_pct, float(rel.alas))

func _reliquias_al_matar(e: Enemigo) -> void:
	_cuenta_muertes += 1
	if rel.has("m_espiritus") and not e.es_jefe and e.clave != "ojo" and randf() * 100.0 < float(rel.m_espiritus[0]):
		var g := _crear_enemigo("ojo", e.position, 0.5, false)
		if g:
			g.modulate = Color(0.7, 0.85, 1.0, 0.7)
			get_tree().create_timer(maxf(2.0, float(rel.m_espiritus[2]))).timeout.connect(func():
				if is_instance_valid(g) and g.vivo:
					g.morir())
	_vistos.enemigos[e.clave] = true
	if e.es_jefe:
		jefes_muertos += 1
	if (e.es_jefe or e.es_elite) and rel.has("pj_boti"):
		_boti_cuenta += 1
		if _boti_cuenta % int(rel.pj_boti[0]) == 0:
			dar_pocion(_pocion_al_azar())
	if rel.has("escudo_muerte") and jugador.escudo < 10.0 and randf() * 100.0 < float(rel.escudo_muerte):
		jugador.escudo += 1.0
	if rel.has("escudo_cada") and _cuenta_muertes % maxi(1, int(rel.escudo_cada[0])) == 0:
		jugador.escudo += float(rel.escudo_cada[1])
	if rel.has("corona_osea") and _cuenta_muertes % maxi(1, int(rel.corona_osea[0])) == 0:
		jugador.escudo = minf(jugador.escudo + float(rel.corona_osea[1]), 30.0)
	if rel.has("cola"):
		var q: Dictionary = Datos.hechizos[10011].duplicate()
		var pr := varitas[0]._parametros(q, [], rel)
		pr.giro = 360.0
		pr.duracion = 3.0
		pr.dano = e.vida_max * float(rel.cola) / 100.0 * float(rel.dano_mult)
		crear_proyectil(pr, e.position, Vector2.from_angle(randf() * TAU), e.position)

func _reliquias_vivas(delta: float) -> void:
	_sin_dano_t += delta
	if rel.has("merodeador") and _sin_dano_t >= float(rel.merodeador):
		invisible_t = maxf(invisible_t, 0.15)
	_trampas(delta)
	if rel.has("escudo_extra") and jugador.escudo > _escudo_prev + 0.01:
		jugador.escudo += (jugador.escudo - _escudo_prev) * float(rel.escudo_extra) / 100.0
	_escudo_prev = jugador.escudo
	_reliquias_personaje(delta)
	_maldiciones_vivas(delta)
	if _rapidez_t > 0.0:
		_rapidez_t -= delta
		if _rapidez_t <= 0.0:
			_rapidez_pct = 0.0
	if invisible_t > 0.0:
		invisible_t -= delta
		jugador.modulate.a = 0.45
		if invisible_t <= 0.0:
			jugador.modulate.a = 1.0
	if despertar_t > 0.0:
		despertar_t -= delta
	if _firma_dinamica != "" and _calc_firma_dinamica() != _firma_dinamica:
		_recalcular_reliquias()
	_min_t -= delta
	if _min_t <= 0.0:
		_min_t = 60.0
		if cl == null:
			_al_cruzar_puerta(false)
		if rel.has("min_escudo"):
			jugador.escudo += float(rel.min_escudo)
		if rel.has("min_cura") and jugador.vida < jugador.vida_max:
			jugador.curar(float(rel.min_cura))
		if rel.has("amuleto") and not maldiciones.is_empty() and randf() * 100.0 < float(rel.amuleto):
			var ids: Array = maldiciones.keys()
			var mid: int = ids[randi() % ids.size()]
			maldiciones[mid] = int(maldiciones[mid]) - 1
			if int(maldiciones[mid]) <= 0:
				maldiciones.erase(mid)
			hud.aviso("Amuleto de protección: maldición eliminada")
			_recalcular_reliquias()
		if rel.has("min_oro"):
			oro += mini(int(rel.min_oro[1]), int(oro * float(rel.min_oro[0]) / 100.0))
	if rel.has("snap"):
		_snap_t -= delta
		if _snap_t <= 0.0:
			_snap_t = 60.0
			var l := enemigos.filter(func(x): return is_instance_valid(x) and x.vivo and not x.es_jefe)
			l.shuffle()
			for e in l.slice(0, l.size() / 2):
				e.recibir(e.vida + 1.0, Vector2.ZERO, false, false)
			hud.aviso("¡Chasquido!")
			Sonido.efecto("SE_Relic_FiniteGlove_Snap")
			hud.sacudir(8.0)
	_actualizar_duendes(delta, int(rel.get("duendes", 0)))

## 2.1.19: los monstruos mecánicos hablan en combate, con las frases del original («¡Alerta! ¡Intruso humano
## detectado!»…). Uno al azar de los que se ven, cada 14-24 s, y nunca encima de lo que esté diciendo un NPC.
var _frases: Dictionary = {}
var _frase_t := 8.0
func _frases_enemigos(delta: float) -> void:
	_frase_t -= delta
	if _frase_t > 0.0:
		return
	_frase_t = randf_range(14.0, 24.0)
	if _frases.is_empty():
		var f := FileAccess.open("res://data/frases_enemigos.json", FileAccess.READ)
		var d: Variant = JSON.parse_string(f.get_as_text()) if f else null
		_frases = d if d is Dictionary else {"mecanico": []}
	var lista: Array = _frases.get("mecanico", [])
	if lista.is_empty() or (hud._bocadillo != null and is_instance_valid(hud._bocadillo)):
		return
	var cerca: Array = []
	for e in enemigos:
		if is_instance_valid(e) and e.vivo and not e.es_jefe and e.position.distance_to(jugador.position) < 7.0 * PX:
			var id := int(Datos.enemigos.get(e.clave, {}).get("id", 0))
			if (id >= 130000 and id < 140000) or bool(Datos.enemigos.get(e.clave, {}).get("mecanico", false)):
				cerca.append(e)
	if cerca.is_empty():
		return
	var e: Enemigo = cerca[randi() % cerca.size()]
	hud.bocadillo(str(Datos.enemigos[e.clave].get("nombre", "")), str(lista[randi() % lista.size()]), e.position + Vector2(0, -e.radio * PX * 2.2), 2.8, e)

## Duendecillos guardianes (2.1.18.1): orbitan y borran las balas que tocan, como siempre. Además, si hay un
## enemigo cerca, cada uno se separa, se estira en un láser verde que atraviesa la fila y vuelve a ser bolita.
## El rango es corto a propósito: siguen cerca para no dejarte sin protección contra las balas.
const DUENDE_RANGO := 5.5
const DUENDE_LASER := 0.32
func _actualizar_duendes(delta: float, n: int) -> void:
	while _duendes.size() < n:
		var d := Sprite2D.new()
		d.texture = Datos.tex("res://assets/fx/glow1.png")
		d.material = Datos.mat_suma
		d.modulate = Color(0.5, 1.0, 0.7, 0.9)
		d.scale = Vector2.ONE * 0.35
		_capa_fx.add_child(d)
		var l := Line2D.new()
		l.material = Datos.mat_suma
		l.default_color = Color(0.55, 1.0, 0.65, 0.95)
		l.begin_cap_mode = Line2D.LINE_CAP_ROUND
		l.end_cap_mode = Line2D.LINE_CAP_ROUND
		l.visible = false
		_capa_fx.add_child(l)
		_duendes.append({"n": d, "linea": l, "estado": 0, "obj": null, "t": 0.0, "cd": randf_range(0.2, 1.2), "pos": jugador.position})
	var tomados := {}
	for du in _duendes:
		if du.obj != null and is_instance_valid(du.obj):
			tomados[du.obj.get_instance_id()] = true
	var cant := maxf(1.0, _duendes.size())
	for i in _duendes.size():
		var du: Dictionary = _duendes[i]
		var nodo: Sprite2D = du.n
		var orbita: Vector2 = jugador.position + Vector2(0, -24) + Vector2.from_angle(tiempo * 2.4 + TAU * i / cant) * 1.4 * PX
		var pos: Vector2 = du.pos
		du.cd = float(du.cd) - delta
		var obj: Enemigo = du.obj if du.obj != null and is_instance_valid(du.obj) and du.obj.vivo else null
		if obj == null and int(du.estado) in [1, 2]:
			du.estado = 3
		match int(du.estado):
			0:  # en órbita
				pos = orbita
				if float(du.cd) <= 0.0:
					du.cd = 0.25
					var e := enemigo_mas_cercano(jugador.position, DUENDE_RANGO * PX, tomados)
					if e == null:
						e = enemigo_mas_cercano(jugador.position, DUENDE_RANGO * PX)
					if e:
						du.obj = e
						du.estado = 1
						du.t = 0.0
						tomados[e.get_instance_id()] = true
			1:  # se separa y vuela a por su enemigo
				du.t = float(du.t) + delta
				var meta: Vector2 = obj.position + (pos - obj.position).normalized() * 1.8 * PX
				pos = pos.move_toward(meta, 900.0 * delta)
				if pos.distance_to(meta) < 8.0 or float(du.t) > 0.45:
					du.estado = 2
					du.t = 0.0
					_duende_disparo(pos, obj)
			2:  # láser: se estira hacia el enemigo y se encoge de vuelta
				du.t = float(du.t) + delta
				if float(du.t) >= DUENDE_LASER:
					du.estado = 3
			3:  # vuelve a su sitio en la órbita
				pos = pos.move_toward(orbita, 1100.0 * delta)
				if pos.distance_to(orbita) < 10.0:
					du.estado = 0
					du.obj = null
					du.cd = randf_range(1.2, 1.7)
		du.pos = pos
		nodo.position = pos
		var l: Line2D = du.linea
		if int(du.estado) == 2 and obj != null:
			# la bolita se convierte en el láser y vuelve a su forma al acabar
			var k := sin(PI * clampf(float(du.t) / DUENDE_LASER, 0.0, 1.0))
			var dir: Vector2 = (obj.position + Vector2(0, -obj.radio * PX * 0.5) - pos).normalized()
			l.visible = true
			l.clear_points()
			l.add_point(pos)
			l.add_point(pos + dir * (1.8 + 2.4) * PX * k)
			l.width = 16.0 * k
			nodo.rotation = dir.angle()
			nodo.scale = Vector2(0.35 * (1.0 + 1.6 * k), 0.35 * (1.0 - 0.55 * k))
			nodo.modulate = Color(0.75, 1.0, 0.8, 1.0)
		else:
			l.visible = false
			nodo.rotation = 0.0
			nodo.scale = nodo.scale.lerp(Vector2.ONE * 0.35, minf(1.0, delta * 12.0))
			nodo.modulate = Color(0.5, 1.0, 0.7, 0.9)
		borrar_balas(pos, 22.0)

## Golpe del láser de un duendecillo: atraviesa la fila de enemigos hasta ~4 metros.
func _duende_disparo(desde: Vector2, obj: Enemigo) -> void:
	var hasta := desde + (obj.position - desde).normalized() * 4.2 * PX
	var dano := (5.0 + nivel * 0.5) * float(rel.dano_mult)
	var antes := _fuente
	_fuente = -2
	for e: Enemigo in enemigos_cerca((desde + hasta) * 0.5, 2.3 * PX):
		if not e.vivo:
			continue
		var q := Geometry2D.get_closest_point_to_segment(e.position, desde, hasta)
		if q.distance_to(e.position) < 18.0 + e.radio * PX:
			e.recibir(dano, Vector2.ZERO, false)
	_fuente = antes
	chispa(obj.position, Color(0.55, 1.0, 0.65), 0.9)

# ---------------------------------------------------------------- pociones (0.6)
func _pocion_al_azar() -> int:
	var l: Array = Datos.pociones.keys()
	return int(l[randi() % l.size()]) if not l.is_empty() else 1

func dar_pocion(id: int) -> void:
	if pociones.size() >= pociones_max:
		# huecos llenos: la poción se bebe sola
		hud.aviso("Pociones llenas: ¡te la bebes!")
		_efecto_pocion(id)
		return
	pociones.append(id)
	Sonido.efecto("SE_ItemDrop_Potion", -4)

func usar_pocion(i: int) -> void:
	if i < 0 or i >= pociones.size() or en_pausa or terminada:
		return
	Sonido.efecto("SE_PotionUseFinish", -2)
	efecto_anim("Recover", jugador.position + Vector2(0, -30), 150.0)
	var id := pociones[i]
	pociones.remove_at(i)
	pociones_bebidas += 1
	if rel.has("m_alergia"):
		jugador.vida = maxf(1.0, jugador.vida - float(rel.m_alergia[0]))
	_vistos.pociones[id] = true
	_efecto_pocion(id)
	if rel.has("pj_boti"):
		jugador.curar(float(rel.pj_boti[1]))
	if rel.has("pocion_vida"):
		vida_permanente += float(rel.pocion_vida)
		bendiciones["pm"] = float(bendiciones.get("pm", 0.0)) + float(rel.get("pocion_pm", 0.0))
		_recalcular_reliquias()
	if rel.has("elixir") and randf() * 100.0 < float(rel.elixir):
		dar_pocion(_pocion_al_azar())
		hud.aviso("¡Elixir infinito!")

func _efecto_pocion(id: int) -> void:
	var p: Dictionary = Datos.pociones.get(id, {})
	if p.is_empty():
		return
	Sonido.efecto("SE_PickItem", -2)
	var i1 := float(p.int1)
	var f1 := float(p.float1)
	var perdida := jugador.vida_max - jugador.vida
	match str(p.efecto):
		"hidra": jugador.curar(randf_range(i1, float(p.int2)))
		"protectora": jugador.escudo += minf(perdida, i1)
		"reforja":
			for k in bolsa.size():
				bolsa[k] = hechizo_al_azar(int(Datos.hechizos[bolsa[k]].level), bolsa[k])
		"despertar": despertar_t = f1
		"renovacion":
			if cl:
				cl.renovar()
			else:
				for ev in eventos.duplicate():
					if is_instance_valid(ev) and not ev._hecho:
						var pos: Vector2 = ev.position
						eventos.erase(ev)
						ev.queue_free()
						crear_evento(["altar", "estatua", "cofre_cerrado", "manantial", "visitante", "sintetizador"][randi() % 6], pos)
			hud.aviso("Todo cambia a tu alrededor")
		"cerrajera":
			cambiar_llaves(2)
			if cl:
				cl.abrir_cerrada()
		"levitacion": _levita_t = 30.0
		"maestro_llaves": cambiar_llaves(llaves if llaves > 0 else maxi(1, int(i1)))
		"midas":
			for e in enemigos_cerca(jugador.position, 9.0 * PX):
				if e.vivo and not e.es_jefe:
					_soltar("oro", e.position, 1)
					e.recibir(e.vida + 1.0, Vector2.ZERO, false, false)
		"descuento": descuento = true
		"invisibilidad": invisible_t = f1
		"invencibilidad": jugador.invencible = f1
		"petrificadora": jugador.petrificado = f1
		"agilidad": bendecir("velocidad", i1)
		"cristal": bendecir("pm_regen", i1)
		"roja":
			vida_permanente += i1 if randf() < 0.4 else float(p.int2)
			_recalcular_reliquias()
		"azul": bendecir("pm", i1 if randf() < 0.4 else float(p.int2))
		"riqueza": oro += int(oro * f1 / 100.0)
		"reliquia": mejorar_reliquia_al_azar()
		"sacrificio":
			var c := jugador.vida * i1 / 100.0
			jugador.vida -= c
			oro += int(c)
		"duplicadora":
			for b in botin.duplicate():
				if b.tipo in ["oro", "exp", "corazon"] and b.n.position.distance_to(jugador.position) < 10.0 * PX:
					_soltar(b.tipo, b.n.position + Vector2(10, 6), float(b.valor))
		"poder": bendecir("dano", i1)
		"cofre": cofres_pendientes += 1
		"emergencia": jugador.escudo += perdida
		"conversion":
			var c2 := jugador.vida * i1 / 100.0
			jugador.vida -= c2
			jugador.escudo += c2
		"critica": bendecir("critico", i1)
		"definitiva":
			vida_permanente += perdida * i1 / 100.0
			_recalcular_reliquias()
			jugador.vida = 1.0
		"proliferativa":
			for k in int(i1):
				dar_pocion(_pocion_al_azar())
		"agua_sagrada":
			if not maldiciones.is_empty():
				var ids: Array = maldiciones.keys()
				var mid: int = ids[randi() % ids.size()]
				maldiciones.erase(mid)
				_recalcular_reliquias()
		"purificadora":
			maldiciones.clear()
			jugador.escudo = 0.0
			_recalcular_reliquias()
			jugador.vida = 1.0
		"lagrima":
			if maldiciones.size() >= int(i1):
				maldiciones.clear()
				_recalcular_reliquias()
		"transformacion":
			var lr: Array = reliquias.keys().filter(func(r): return not bool(Datos.reliquias[r].get("personaje", false)))
			if not lr.is_empty():
				var vieja: int = lr[randi() % lr.size()]
				var rz := int(Datos.reliquias[vieja].rareza)
				var otras: Array = Datos.reliquias.keys().filter(func(r): return int(Datos.reliquias[r].rareza) == rz and not reliquias.has(r) and not bool(Datos.reliquias[r].get("personaje", false)) and not bool(Datos.reliquias[r].get("arpon", false)) and not Datos.reliquia_bloqueada(int(r)))
				if not otras.is_empty():
					var nueva: int = otras[randi() % otras.size()]
					reliquias.erase(vieja)
					reliquias[nueva] = 1
					hud.aviso("%s → %s" % [str(Datos.reliquias[vieja].nombre), str(Datos.reliquias[nueva].nombre)])
					_recalcular_reliquias()
		"caos":
			for k in randi_range(1, int(i1)):
				ganar_maldicion()
			for k in randi_range(1, maxi(1, int(p.int2))):
				mejorar_reliquia_al_azar()
		"tamano":
			jugador.scale *= f1
			jugador.radio *= f1
	hud.aviso(str(p.nombre))

## Hechizo al azar de un nivel (para reforjar y reciclar).
func hechizo_al_azar(nivel_h: int, distinto_de: int = 0) -> int:
	var l: Array = []
	for f in Datos.familias:
		for i in Datos.familias[f]:
			if int(Datos.hechizos[i].level) == nivel_h and i != distinto_de:
				l.append(i)
	return int(l[randi() % l.size()]) if not l.is_empty() else distinto_de

# ---------------------------------------------------------------- mercader (0.6)
func _mercader(_delta: float) -> void:
	if cl:
		return
	if rel.has("orbe_mercader") and not has_meta("orbe_ok"):
		set_meta("orbe_ok", true)
		_mercader_minutos.append_array([minuto() + 2.0, minuto() + 11.0])
		_mercader_minutos.sort()
	if _mercader_minutos.is_empty() or minuto() < float(_mercader_minutos[0]):
		return
	_mercader_minutos.pop_front()
	var ev: Node2D = EVENTO.new()
	ev.partida = self
	ev.tipo = "mercader"
	ev.position = jugador.position + Vector2.from_angle(randf() * TAU) * 8.0 * PX
	_capa_deco.add_child(ev)
	eventos.append(ev)
	hud.aviso("¡Ha llegado el mercader!")

func abrir_tienda(ev: Node, solo_vender: bool = false, solo_pociones: bool = false) -> void:
	if tienda_abierta:
		return
	if not solo_vender and auto_pociones:
		auto_pociones.antes_de_tienda()   # 2.1.7: descuento, riqueza y sacrificio antes de comprar
	# 2.1.15: tienda automática: compra sola, sin abrir la pantalla ni parar la partida
	var AT = preload("res://scripts/juego/auto_tienda.gd")
	if not solo_vender and AT.activa():
		var compradas: Array = AT.comprar(self, ev, solo_pociones)
		_recalcular_reliquias()
		if hud:
			if compradas.is_empty():
				hud.nota("Tienda: nada que te convenga o no te alcanza", null, Color(0.8, 0.8, 0.8))
			for x in compradas:
				hud.nota("Comprado: " + str(x), null, Color(0.6, 1.0, 0.6))
		for x in compradas:
			registro_auto.append("Tienda: " + str(x))
		return
	tienda_abierta = true
	en_pausa = true
	hud._soltar_joy()
	var t: Control = preload("res://scripts/ui/tienda.gd").new()
	t.partida = self
	t.evento = ev
	t.solo_vender = solo_vender
	t.solo_pociones = solo_pociones
	hud.add_child(t)
	var musica_antes := Sonido._musica.stream
	Sonido.musica("BGM_Store")
	t.cerrado.connect(func():
		if musica_antes:
			Sonido._musica.stream = musica_antes
			Sonido._musica.play()
		tienda_abierta = false
		en_pausa = false
		_recalcular_reliquias())

# ---------------------------------------------------------------- eventos del mapa (0.9)
## Altares, estatuas, cofres malditos y salas de desafío aparecen cerca del jugador cada cierto tiempo.
func crear_evento(tipo: String, pos: Vector2) -> Node2D:
	var ev: Node2D = EVENTO.new()
	ev.partida = self
	ev.tipo = tipo
	ev.position = pos
	if tipo == "visitante":
		ev.npc = Datos.npcs[randi() % Datos.npcs.size()] if not Datos.npcs.is_empty() else {}
	_capa_deco.add_child(ev)
	eventos.append(ev)
	return ev

func _eventos(delta: float) -> void:
	_evento_t -= delta
	if _evento_t <= 0.0 and cl == null:
		_evento_t = 40.0 if rel.has("brujula") else (52.0 if rel.has("sombrero") else 65.0)
		if eventos.size() < (4 if rel.has("sombrero") else 3) and _jefe_final == null:
			var tipos := ["altar", "altar", "estatua", "estatua", "cofre_maldito", "altar_maldito", "desafio", "desafio", "visitante", "visitante"]
			var piso := int(mapa.get("id", 1))
			if Datos.lab("manantial") > 0:
				tipos.append("manantial")
			if Datos.lab("bayas") > 0 and piso <= 2:
				tipos.append_array(["bayas", "bayas"])
			if Datos.lab("caja_fuerte") > 0 and piso in [3, 4]:
				tipos.append_array(["caja_fuerte", "caja_fuerte"])
			if Datos.lab("lenguas") > 0 and piso in [5, 6]:
				tipos.append_array(["lenguas", "lenguas"])
			if Datos.lab("reciclador") > 0 and piso >= 7:
				tipos.append("reciclador")
			tipos.append_array(["sintetizador", "refundidor", "bendicion_sangre", "tienda_pociones", "cofre_cerrado"])
			# 2.1.16: objetos de mapa del original
			tipos.append_array(["convertidora", "todo_en_uno", "cofre_pinchos", "cofre_pinchos", "npc_encerrado"])
			if not eventos.any(func(x): return is_instance_valid(x) and x.tipo == "espantapajaros"):
				tipos.append("espantapajaros")
			var ev: Node2D = EVENTO.new()
			ev.partida = self
			ev.tipo = tipos[randi() % tipos.size()]
			ev.position = jugador.position + Vector2.from_angle(randf() * TAU) * randf_range(10.0, 15.0) * PX
			_capa_deco.add_child(ev)
			eventos.append(ev)
			if ev.tipo == "visitante":
				ev.npc = Datos.npcs[randi() % Datos.npcs.size()] if not Datos.npcs.is_empty() else {}
			if ev.tipo == "npc_encerrado":
				# los encerrados del original son Bella (NPC4) y Grey (NPC5)
				var encerrados: Array = Datos.npcs.filter(func(x): return int(x.get("id", 0)) in [401, 501])
				ev.npc = encerrados[randi() % encerrados.size()] if not encerrados.is_empty() else {"id": 401, "nombre": "Bella", "regalo": "reliquia"}
			hud.aviso({"sintetizador": "Sintetizador de hechizos cerca", "refundidor": "Refundidor de hechizos cerca", "bendicion_sangre": "Altar de sangre cerca", "tienda_pociones": "Tienda de pociones cerca", "manantial": "Un manantial apareció", "bayas": "Arbusto de bayas cerca", "caja_fuerte": "Una caja fuerte apareció", "lenguas": "Racimo de lenguas carroñeras cerca", "reciclador": "El Reciclador ha llegado", "visitante": "Alguien te espera cerca", "altar_maldito": "Un altar maldito apareció", "altar": "Un altar apareció cerca", "estatua": "Una estatua antigua apareció", "cofre_maldito": "Un cofre maldito apareció", "desafio": "Sala de desafío cerca", "convertidora": "Una convertidora de reliquias apareció", "todo_en_uno": "Máquina «todo en uno» cerca", "cofre_pinchos": "Un cofre con pinchos apareció", "espantapajaros": "Espantapájaros de entrenamiento cerca", "npc_encerrado": "Alguien está encerrado cerca"}.get(ev.tipo, ""))
	var quedan: Array = []
	for ev in eventos:
		if not is_instance_valid(ev):
			continue
		if ev.actualizar(delta) and (cl != null or ev.position.distance_to(jugador.position) < 45.0 * PX):
			quedan.append(ev)
		else:
			ev.queue_free()
	eventos = quedan

func bendecir(clave: String, cant: float) -> void:
	bendiciones[clave] = float(bendiciones.get(clave, 0.0)) + cant
	_recalcular_reliquias()
