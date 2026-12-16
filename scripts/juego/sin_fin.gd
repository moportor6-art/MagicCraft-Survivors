extends Node
## Modo Sin Fin (0.19), como en el original (SpecialObj301EndlessMonsterSpawner + EndlessBattleSpawnInfo):
## oleadas con duración y número de enemigos fijos; la lista de enemigos crece por grupos (básicos, cuerpo a cuerpo,
## élites, tiradores, apoyo) y cada 5 oleadas hay un jefe (oleadas 6, 11, 16…) y se cambian unidades al azar.
## La vida de los enemigos sube por oleada y el daño por etapa. Sin class_name: se carga con preload.

var partida: Node = null
var datos: Dictionary = {}
var oleada := 1
var roster: Array = []          # {id, enemigo, grupo, prob}
var _t := 0.0
var _por_salir := 0
var _spawn_t := 0.0
var _descanso := 3.0
var _en_curso := false
var jefe: Node = null
var record_superado := false
var _jefe_t := 0.0
var _tienda_pendiente := false
## Las oleadas duran más que en el original: en un survivor los enemigos llegan de todas partes a la vez.
const RITMO := 1.5
var _debil_t := 0.0

func _init() -> void:
	datos = Datos.sin_fin_datos

func etapa() -> int:
	return maxi(0, oleada - 2) / 5 + 1

func es_jefe(n: int) -> bool:
	return n > 1 and n % 5 == 1

func info(n: int) -> Dictionary:
	var l: Array = datos.get("oleadas", [])
	return l[clampi(n - 1, 0, l.size() - 1)]

## Multiplicador de vida: GetEndlessHpRatio del original suavizado (el survivor tiene muchos más enemigos a la vez).
func vida_oleada(n: int) -> float:
	var r := 1.0
	var tabla: Array = datos.get("vida_oleada", [1.2])
	for i in range(2, n + 1):
		r *= float(tabla[mini(i - 2, tabla.size() - 1)])
	return pow(r, 0.5)

func dano_etapa() -> float:
	var l: Array = datos.get("dano_etapa", [1.0])
	return float(l[clampi(etapa() - 1, 0, l.size() - 1)])

func _unidades(grupo: int) -> Array:
	var ya: Array = roster.map(func(u): return int(u.id))
	var l: Array = []
	for u in datos.get("unidades", []):
		if int(u.grupo) != grupo or int(u.etapa) > etapa() or ya.has(int(u.id)):
			continue
		# las variantes "02" solo si ya está su unidad "01" (como en el original)
		if int(u.id) % 10 == 2 and not ya.has(int(u.id) - 1):
			continue
		l.append(u)
	return l

func _anadir(grupo: int) -> void:
	var l := _unidades(grupo)
	if l.is_empty():
		return
	roster.append((l[randi() % l.size()] as Dictionary).duplicate())

func _quitar(grupo: int) -> void:
	var idx: Array = []
	for i in roster.size():
		if int(roster[i].grupo) == grupo:
			idx.append(i)
	if not idx.is_empty():
		roster.remove_at(idx[randi() % idx.size()])

## Ajusta la lista de enemigos a la tabla de la oleada; en las oleadas de jefe cambia 1–2 unidades al azar.
func _preparar(n: int) -> void:
	var g: Array = info(n).get("grupos", [])
	var todo_cero := true
	for x in g:
		if int(x) != 0:
			todo_cero = false
	if todo_cero or n > (datos.get("oleadas", []) as Array).size():
		for k in (2 if etapa() > 4 else 1):
			var grupo := randi_range(1, 6)
			var l := _unidades(grupo)
			if not l.is_empty() and not roster.is_empty():
				roster.remove_at(randi() % roster.size())
				roster.append((l[randi() % l.size()] as Dictionary).duplicate())
	else:
		for i in g.size():
			var grupo := i + 1
			var objetivo := int(g[i])
			var hay := roster.filter(func(u): return int(u.grupo) == grupo).size()
			for k in maxi(0, objetivo - hay):
				_anadir(grupo)
			for k in maxi(0, hay - objetivo):
				_quitar(grupo)
	if roster.is_empty():
		_anadir(1)

func empezar_oleada() -> void:
	_preparar(oleada)
	var inf := info(oleada)
	_por_salir = int(inf.enemigos) + maxi(0, oleada - 32) * 10
	_t = 0.0
	_spawn_t = 0.0
	_en_curso = true
	# cada 5 oleadas cambia el bioma (y el piso del que salen élites y música)
	var piso := clampi((etapa() - 1) % 10 + 1, 1, 10)
	if piso != Datos.mapa_id:
		Datos.mapa_id = piso
		partida.cambiar_tema()
	if es_jefe(oleada):
		_sacar_jefe()
		partida.hud.aviso("Oleada %d: ¡jefe!" % oleada)
	else:
		partida.hud.aviso("Oleada %d" % oleada)
	Sonido.efecto("SE_RewardShow", -6)

func _sacar_jefe() -> void:
	_jefe_t = 0.0
	_debil_t = 0.0
	var pools: Array = datos.get("jefes", [])
	var pool: Array = pools[clampi((etapa() - 1) / 2, 0, pools.size() - 1)]
	pool = pool.filter(func(k): return Datos.enemigos.has(k))
	if pool.is_empty():
		return
	var k: String = pool[randi() % pool.size()]
	var objetivo := 2720.0 * pow(1.55, float(oleada / 5 - 1))
	var base := float(Datos.enemigos[k].get("vida", 1000))
	var e: Node = partida._crear_enemigo(k, partida._punto_borde(randf() * TAU), objetivo / maxf(1.0, base), false)
	e.set_meta("jefe_m", float(oleada))
	jefe = e
	partida.hud.jefe(e)
	Sonido.musica("BGM_Boss")
	Opciones.vibrar(120)
	if partida.rel.has("inv_jefe"):
		partida.jugador.invencible = maxf(partida.jugador.invencible, float(partida.rel.inv_jefe))

func actualizar(delta: float) -> void:
	# el mercader llega cuando ya elegiste las mejoras (si no, las dos pantallas se pisan)
	if _tienda_pendiente and partida.mejoras_pendientes == 0 and partida.cofres_pendientes == 0 and not partida.en_pausa:
		_tienda_pendiente = false
		_descanso = maxf(_descanso, 2.0)
		partida.abrir_tienda_sin_fin()
		return
	if not _en_curso:
		_descanso -= delta
		if _descanso <= 0.0:
			empezar_oleada()
		return
	_t += delta
	var inf := info(oleada)
	var dur := float(inf.duracion) * RITMO
	var tope := int(Datos.b("combate", "tope_enemigos", 260))
	if _por_salir > 0:
		_spawn_t -= delta
		if _spawn_t <= 0.0 and partida.enemigos.size() < tope:
			var total := float(inf.enemigos)
			_spawn_t = maxf(0.25, dur * 0.85 / maxf(1.0, total / 3.0))
			var ang := randf() * TAU
			var peso := 0.0
			for u in roster:
				peso += float(u.prob)
			for i in mini(3, _por_salir):
				var r := randf() * peso
				var u: Dictionary = roster[0]
				for x in roster:
					r -= float(x.prob)
					if r <= 0.0:
						u = x
						break
				# los grupos "E_" del original son versiones reforzadas, no élites del survivor (no sueltan gema de élite)
				var fuerte := int(u.grupo) == 3 or int(u.grupo) == 5
				var m := vida_oleada(oleada) * (2.5 if fuerte else 1.0) * float(u.get("vida", 1.0))
				var en: Node = partida._crear_enemigo(partida.variante(str(u.enemigo)), partida._punto_borde(ang + randf_range(-0.5, 0.5)), m, false)
				if fuerte:
					en.scale *= 1.25
					en.modulate = Color(1.0, 0.8, 0.8)
				_por_salir -= 1
	if _t >= dur + 20.0:
		_por_salir = 0   # con el tope de enemigos lleno no se bloquea la oleada
	var jefe_vivo: bool = jefe != null and is_instance_valid(jefe) and jefe.vivo
	if jefe_vivo:
		_jefe_t += delta
		# como el "BossFightWeaken" del original: si la pelea se alarga, el jefe se debilita
		if _jefe_t > 45.0:
			_debil_t -= delta
			if _debil_t <= 0.0:
				_debil_t = 15.0
				jefe.recibir(jefe.vida_max * 0.08, Vector2.ZERO, false)
				partida.hud.aviso("El jefe se debilita")
		if jefe.position.distance_to(partida.jugador.position) > 14.0 * Datos.PX:
			jefe.position = partida.jugador.position + Vector2.from_angle(randf() * TAU) * 8.0 * Datos.PX
	var quedan := 0
	for e in partida.enemigos:
		if is_instance_valid(e) and e.vivo and not e.es_segador:
			quedan += 1
	# la oleada acaba cuando salieron todos, no hay jefe vivo y quedan pocos (o pasó el tiempo de margen)
	if _por_salir <= 0 and not jefe_vivo and (quedan <= 6 or _t >= dur + 20.0):
		_terminar()

func _terminar() -> void:
	_en_curso = false
	_descanso = 4.0
	partida.cofres_pendientes += 1
	# al acabar la oleada, gemas y monedas vuelan hacia ti (como en el original)
	for b in partida.botin:
		if b.tipo == "exp" or b.tipo == "oro":
			b.atraido = true
	var oro := 8 + oleada * 2
	partida.oro += oro
	if es_jefe(oleada):
		partida.jefes_muertos += 0  # (ya contado al matarlo)
		# recompensa del original tras el jefe: Modificación corporal (vida máx. o daño) y visita del mercader
		var ops: Array = []
		for rid in [1001, 1002]:
			if Datos.reliquias.has(rid):
				ops.append({"tipo": "reliquia", "id": rid, "peso": 1.0})
		if not ops.is_empty():
			partida._reabrir = ops
			partida.mejoras_pendientes += 1
		_tienda_pendiente = true
		Sonido.musica(partida.musica_mapa())
	partida.hud.aviso("Oleada %d superada  +%d ●" % [oleada, oro])
	var rec: Dictionary = Datos.progreso.get("sin_fin", {})
	if oleada > int(rec.get("record", 0)) and not record_superado and int(rec.get("record", 0)) > 0:
		record_superado = true
		partida.hud.aviso("¡Nuevo récord de Sin Fin!")
	oleada += 1

func estado() -> Dictionary:
	return {"oleada": oleada, "roster": roster}

func cargar(d: Dictionary) -> void:
	oleada = int(d.get("oleada", 1))
	roster = d.get("roster", [])
	_en_curso = false
	_descanso = 3.0
