extends SceneTree
## 2.1.18.4: matriz de auditoría. Cada hechizo de ataque se lanza solo y con cada modificador (por la varita, como en
## una partida) contra una fila de enemigos quietos, y se mide lo que pasa. Imprime una línea JSON por combinación
## ("MATRIZ {...}"); tools/auditar_mods.py compara con el lanzamiento sin modificador y dice qué modificador no cambia nada.
## Uso: godot --headless --script res://_test/matriz_mods.gd -- [familias=1001,1010] [mods=3009,3005]
const SEG := 7.0
const DT := 1.0 / 30.0

var p: Node
var D: Node
var v

func _initialize() -> void:
	await process_frame
	D = root.get_node("Datos")
	root.get_node("Opciones").v["cinematicas"] = "nunca"
	p = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	for i in 5: await process_frame
	p.rompibles = null
	p.set_process(false)   # solo avanza cuando la prueba llama a _process
	v = load("res://scripts/juego/varita.gd").new(1)
	# la varita de la partida se queda vacía (el HUD la necesita); la de la prueba lanza a mano
	for i in p.varitas[0].ranuras.size(): p.varitas[0].ranuras[i] = 0
	while p.varitas.size() > 1: p.varitas.pop_back()
	var fams: Array = []
	var mods: Array = []
	if "comprobar" in OS.get_cmdline_user_args():
		await _comprobar()
		quit()
		return
	for a in OS.get_cmdline_user_args():
		if a.begins_with("familias="): fams = Array(a.substr(9).split(",")).map(func(x): return int(x))
		if a.begins_with("mods="): mods = Array(a.substr(5).split(",")).map(func(x): return int(x))
	if fams.is_empty():
		for k in D.hechizos:
			var h: Dictionary = D.hechizos[k]
			if int(h.level) == 1 and str(h.tipo) in ["proyectil", "invocacion"]:
				fams.append(int(k))
	if mods.is_empty():
		for k in D.hechizos:
			var h: Dictionary = D.hechizos[k]
			if int(h.level) == 1 and str(h.tipo) == "modificador":
				mods.append(int(k))
	fams.sort()
	mods.sort()
	for f in fams:
		await _sim(f, 0)
		for m in mods:
			await _sim(f, m)
	print("MATRIZ FIN")
	quit()

func _limpiar() -> void:
	for pr in p.proyectiles:
		pr.vida = 0.0
		pr.vivo = false
	p._limpiar_proyectiles()
	for inv in p.invocaciones.duplicate():
		inv.terminar()
	p.invocaciones.clear()
	for e in p.enemigos:
		if is_instance_valid(e):
			e.queue_free()
	p.enemigos.clear()
	p._rehacer_grid()
	p.jugador.position = Vector2.ZERO
	# cada prueba empieza en el minuto 1 (si no, tras cientos de pruebas llegaría el jefe final y se acabaría la partida)
	p.tiempo = 60.0
	p.terminada = false
	p.jugador.vida = p.jugador.vida_max

func _sim(f: int, m: int) -> void:
	_limpiar()
	await process_frame
	seed(12345)
	var enemigos: Array = []
	# fila de 6 enemigos a la derecha, algo abiertos (para rastreo, rebote, penetración, refracción...)
	for k in 6:
		var pos := Vector2((3.0 + k * 0.9) * p.PX, (k % 2 * 2 - 1) * k * 0.35 * p.PX)
		var e = p._crear_enemigo("seta", pos, 400.0, false)
		e.velocidad = 0.0
		enemigos.append(e)
	p._rehacer_grid()
	# que terminen de aparecer (al nacer no se les puede golpear)
	for i in 10:
		p._spawn_t = 1e9
		p._process(0.1)
	for e in enemigos: e.position = e.get_meta("pos0") if e.has_meta("pos0") else e.position
	var vidas0: Array = enemigos.map(func(e): return e.vida)
	# Dueto, Fuegos, Enredo, Eco, Cadena: necesitan un hechizo a la derecha (otra Bala mágica)
	var lista: Array[int] = []
	var gat: bool = m != 0 and str(D.hechizos[m].comportamiento) in ["dueto", "fuegos", "cadena", "enredo", "eco"]
	if gat:
		lista = [f, m, 10011, 0, 0]
	elif m != 0:
		lista = [m, f, 0, 0, 0]
	else:
		lista = [f, 0, 0, 0, 0]
	v.ranuras = lista
	v.bloqueadas.assign([false, false, false, false, false])
	v.indice = 0
	v.mp = 99999.0
	var r = v._sacar(v.ranuras, 0, int(v.datos.get("shootCount", 1)))
	var disparos: Array = v._crear_disparos(r, p.rel)
	var obj = enemigos[0]
	p.dano_total = 0.0
	var mago0: Vector2 = p.jugador.position
	for d in disparos:
		d["varita"] = v
		p._lanzar(d, obj)
	# las copias (Lanzamiento múltiple, Cubo mímico) salen con un temporizador de 0,06 s
	await create_timer(0.3).timeout
	var ids := {}
	var t_nac := {}
	var max_vivos := 0
	var lejos := 0.0       # máxima distancia al mago de cualquier hechizo
	var dist_media := 0.0
	var muestras := 0
	var giro := 0.0
	var dirs := {}
	var t_ult := 0.0
	var escala := 0.0
	var salto := 0.0
	var pos_prev := {}
	var vel_ini := 0.0
	var dx_ini := 0.0
	var mago_mov := 0.0
	var est := {"congelado": false, "lento": false, "quemadura": false, "veneno": false}
	var n := int(SEG / DT)
	for i in n:
		p._spawn_t = 1e9
		p.en_pausa = false
		p.mejoras_pendientes = 0
		p.cofres_pendientes = 0
		p.jugador.vida = p.jugador.vida_max
		p._process(DT)
		if i % 30 == 0:
			await process_frame
		var vivos := 0
		for pr in p.proyectiles:
			if not pr.vivo: continue
			vivos += 1
			var k: int = pr.get_instance_id()
			# el pool reutiliza nodos: un _t que vuelve a empezar es un hechizo nuevo
			if not ids.has(k) or float(pr._t) < float(t_nac.get(k, 0.0)):
				ids[str(k) + ":" + str(i)] = true
				ids[k] = true
				pos_prev.erase(k)
				dirs.erase(k)
			t_nac[k] = pr._t
			var dd: float = pr.position.distance_to(p.jugador.position) / p.PX
			lejos = maxf(lejos, dd)
			dist_media += dd
			muestras += 1
			escala = maxf(escala, pr.scale.x)
			if dirs.has(k):
				giro += absf((dirs[k] as Vector2).angle_to(pr.dir))
			dirs[k] = pr.dir
			if pos_prev.has(k):
				var paso: float = (pr.position - pos_prev[k]).length() / p.PX
				if paso > 1.5: salto = maxf(salto, paso)
				if i <= 9 and paso > 0.0:
					vel_ini = maxf(vel_ini, paso / DT)
					dx_ini += (pr.position.x - pos_prev[k].x) / p.PX
			pos_prev[k] = pr.position
		for inv in p.invocaciones:
			if is_instance_valid(inv) and inv.vivo:
				vivos += 1
				ids[inv.get_instance_id()] = true
				lejos = maxf(lejos, inv.position.distance_to(p.jugador.position) / p.PX)
		if vivos > 0: t_ult = (i + 1) * DT
		max_vivos = maxi(max_vivos, vivos)
		mago_mov = maxf(mago_mov, p.jugador.position.distance_to(mago0) / p.PX)
		for e in enemigos:
			if not is_instance_valid(e): continue
			if e.congelado > 0: est.congelado = true
			if e.lento > 0: est.lento = true
			if e.quemadura > 0:
				est.quemadura = true
				if e.quemadura_veneno: est.veneno = true
	var golpeados := 0
	var dano := 0.0
	for k in enemigos.size():
		var e = enemigos[k]
		var dv: float = vidas0[k] - (e.vida if is_instance_valid(e) and e.vivo else 0.0)
		dano += dv
		if dv > 0.01: golpeados += 1
	var res := {"f": f, "m": m, "disparos": disparos.size(), "creados": ids.keys().filter(func(x): return x is String).size() + p.invocaciones.size(), "max_vivos": max_vivos,
		"dano": snappedf(dano, 0.1), "golpeados": golpeados, "t": snappedf(t_ult, 0.05), "lejos": snappedf(lejos, 0.01),
		"dist_media": snappedf(dist_media / maxf(1, muestras), 0.01), "giro": snappedf(giro, 0.01), "escala": snappedf(escala, 0.01),
		"salto": snappedf(salto, 0.01), "vel": snappedf(vel_ini, 0.1), "dx": snappedf(dx_ini, 0.01), "mago": snappedf(mago_mov, 0.01)}
	res.merge(est)
	print("MATRIZ " + JSON.stringify(res))
	ultimo = res

var ultimo := {}

## Modo prueba (todas.sh): las combinaciones que estaban rotas antes de la 2.1.18.4 tienen que hacer algo.
func _comprobar() -> void:
	var fallos: Array = []
	var casos := [
		# [hechizo, modificador, campo, cómo, valor, qué]
		[10011, 32011, "dano", ">", 10.0, "Dueto lanza el hechizo de la derecha"],
		[10011, 32051, "dano", ">", 10.0, "Eco lanza el hechizo de la derecha al golpear"],
		[10011, 32021, "creados", ">", 1, "Fuegos artificiales sueltan el de la derecha"],
		[10011, 32041, "creados", ">", 1, "Enredo lanza el de la derecha en órbita"],
		[20051, 0, "dano", ">", 0.0, "el Grimorio autómata hace daño"],
		[20051, 30051, "veneno", "==", true, "el Grimorio aplica el veneno de la varita"],
		[20021, 30051, "veneno", "==", true, "el aura del Cráneo envenena"],
		[20031, 31111, "quemadura", "==", true, "el zarpazo de la Mano quema"],
		[10041, 31161, "mago", ">", 1.0, "Láser + Teletransportación final te mueve"],
		[10081, 30131, "dano", ">", 20.0, "Explosión arcana + Separación"],
		[10131, 31011, "t", ">=", 0.0, "Meteorito + Cristal de trueno no rompe nada"],
		[10241, 30091, "dist_media", "<", 3.6, "la Burbuja con Órbita gira alrededor del mago"],
		[10101, 30091, "lejos", "<", 3.6, "la Serpiente con Órbita gira alrededor del mago"],
	]
	for c in casos:
		await _sim(int(c[0]), int(c[1]))
		var v: Variant = ultimo.get(c[2])
		var ok := false
		match str(c[3]):
			">": ok = float(v) > float(c[4])
			">=": ok = float(v) >= float(c[4])
			"<": ok = float(v) < float(c[4])
			"==": ok = v == c[4]
		print("%s %s (%s = %s)" % ["OK   " if ok else "FALLO", c[5], c[2], v])
		if not ok: fallos.append(c[5])
	print("FALLOS: %s" % [fallos])
	if fallos.is_empty(): print("AUDITORIA MODS OK")
