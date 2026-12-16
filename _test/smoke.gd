extends SceneTree
## Prueba automática: juega una partida con un bot (se mueve en círculos y elige mejoras al azar)
## simulando N segundos a 30 pasos por segundo. Uso:
## godot --headless --script res://_test/smoke.gd -- 1800
func _initialize() -> void:
	var seg := 600.0
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		seg = float(args[0])
	await process_frame
	for a in args:
		if a == "clasico":
			root.get_node("Datos").clasico = true
		if a == "mundo":
			root.get_node("Datos").mundo = true
		if a == "sinfin":
			root.get_node("Datos").sin_fin = true
		if a.begins_with("modo="):
			root.get_node("Datos").modo = a.substr(5)
		if a.begins_with("pj="):
			root.get_node("Datos").personaje_id = int(a.substr(3))
		if a.begins_with("mapa="):
			root.get_node("Datos").mapa_id = int(a.substr(5))
		if a.begins_with("estrellas="):
			root.get_node("Datos").estrellas = int(a.substr(10))
	var escena: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(escena)
	await process_frame
	var p: Node = escena
	p.jugador.vida_max = 99999.0 if args.has("inmortal") else (p.jugador.vida_max * 2.0 if args.has("experto") else p.jugador.vida_max)
	p.jugador.vida = p.jugador.vida_max
	if args.has("fuerte"):
		p.bendecir("dano", 250.0)
	var dt := 1.0 / 30.0
	var t0 := Time.get_ticks_msec()
	var ultimo_min := -1
	var max_e := 0
	var max_p := 0
	while p.tiempo < seg and not p.terminada:
		var a: float = p.tiempo * 0.35
		var mov := Vector2(cos(a), sin(a)) * 0.9
		# va a por la gema más cercana si la hay, y se aparta de los enemigos muy cercanos
		var mejor := 1e9
		for b in p.botin:
			var d: float = b.n.position.distance_to(p.jugador.position)
			if d < mejor and d < 7.0 * 64.0:
				mejor = d
				mov = (b.n.position - p.jugador.position).normalized()
		var huir := Vector2.ZERO
		for e in p.enemigos_cerca(p.jugador.position, 110.0):
			if not is_instance_valid(e):
				continue
			huir += (p.jugador.position - e.position).normalized()
		if huir.length() > 0.5:
			mov = (mov + huir.normalized() * 1.5).normalized()
		p.entrada_tactil = mov
		if p.en_pausa:
			# elige una mejora
			for c in p.hud.get_children():
				if not is_instance_valid(c) or c.is_queued_for_deletion():
					continue
				if c.has_signal("cerrado"):
					for it in c._items:
						if not it.vendido and p.oro >= int(it.precio):
							c._comprar(it)
							break
					c.cerrado.emit()
					c.queue_free()
					break
				if c.has_signal("elegido"):
					var o: Array = c.opciones
					var elegida: Dictionary = o[randi() % o.size()]
					var hueco := false
					for v in p.varitas:
						if v.huecos() > 0:
							hueco = true
					for x in o:
						if x.tipo == "varita" or (x.tipo == "hechizo" and hueco) or (x.tipo == "ranura" and not hueco) or (x.tipo == "ranura" and elegida.tipo == "reliquia"):
							elegida = x
							break
					c.elegido.emit(elegida)
					break
		# cada 2 minutos: abre el editor de varitas, mueve hechizos al azar y coloca la bolsa
		if int(p.tiempo * 30) % 3600 == 1800 and not p.en_pausa:
			p.hud.abrir_editor_varitas()
			await process_frame
			var ed: Node = p.hud.get_child(p.hud.get_child_count() - 1)
			for k in 6:
				var v: int = randi() % p.varitas.size()
				var ra: Dictionary = {"t": "r", "v": v, "i": randi() % p.varitas[v].ranuras.size()}
				var rb: Dictionary = {"t": "b", "v": -1, "i": p.bolsa.size()} if randf() < 0.3 else {"t": "r", "v": v, "i": randi() % p.varitas[v].ranuras.size()}
				ed._tocar(ra, ed._valor(ra), p.varitas[v].bloqueada(ra.i))
				ed._tocar(rb, ed._valor(rb), false)
			ed._auto_colocar()
			ed._cerrar()
			await process_frame
		if args.has("inmortal"):
			p.jugador.vida = p.jugador.vida_max
		if not p.pociones.is_empty() and int(p.tiempo * 30) % 600 == 7:
			p.usar_pocion(0)
		p._process(dt)
		max_e = maxi(max_e, p.enemigos.size())
		max_p = maxi(max_p, p.proyectiles.size())
		if int(p.tiempo / 60.0) != ultimo_min:
			ultimo_min = int(p.tiempo / 60.0)
			var desc := ""
			for v in p.varitas:
				var ns: Array = []
				for s in v.ranuras:
					ns.append(root.get_node("Datos").hechizos[s].nombre.left(10) + str(root.get_node("Datos").hechizos[s].level) if s != 0 else "_")
				desc += "[%s] " % ", ".join(ns)
			print(("piso %d final %s exp %d/%d mp %d bot %d " % [root.get_node("Datos").mapa_id, p.en_final, p.exp, p.exp_siguiente, p.mejoras_pendientes, p.botin.size()] if root.get_node("Datos").mundo else "") + ("ola %d exp %d/%d mp %d bot %d pausa %s tienda %s " % [p.sf.oleada, p.exp, p.exp_siguiente, p.mejoras_pendientes, p.botin.size(), p.en_pausa, p.tienda_abierta] if p.sf else "") + "min %d nv %d vida %d/%d enemigos %d proy %d bajas %d reliquias %d ev %d jefes %s  %s" % [ultimo_min, p.nivel, p.jugador.vida, p.jugador.vida_max, p.enemigos.size(), p.proyectiles.size(), p.bajas, p.reliquias.size(), p.eventos.size(), str(p.enemigos.filter(func(x): return x.es_jefe).map(func(x): return "%s f%d %d/%d" % [x.clave, x.fase, x.vida, x.vida_max])), desc])
		if Time.get_ticks_msec() % 1 == 0:
			await process_frame if int(p.tiempo * 30) % 300 == 0 else null
	print("FIN tiempo %.0f s, terminada %s, muerto %s, nivel %d, bajas %d, max enemigos %d, max proyectiles %d, daño %d, real %.1f s" % [p.tiempo, p.terminada, p.jugador.muerto, p.nivel, p.bajas, max_e, max_p, p.dano_total, (Time.get_ticks_msec() - t0) / 1000.0])
	quit()
