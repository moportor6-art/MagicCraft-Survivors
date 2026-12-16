extends SceneTree
## 1.1: modo clásico con un bot que recorre las salas: va a la sala sin limpiar más cercana (o al portal),
## pelea dentro, elige recompensas y compra en la tienda. args: <segundos> [inmortal] [dano=N] [desde=N]
func _initialize() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	var seg := float(args[0]) if args.size() > 0 else 600.0
	var D = root.get_node("Datos")
	D.clasico = true
	var dano := 150.0
	for a in args:
		if a.begins_with("dano="): dano = float(a.substr(5))
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	await process_frame
	if dano > 0.0:
		p.bendecir("dano", dano)
	for a in args:
		if a.begins_with("desde="):
			for k in int(a.substr(6)) - 1:
				p.cl._pasar_piso()
	var cl: Node = p.cl
	print("salas piso 1: ", cl.salas.size(), " tipos ", cl.salas.map(func(s): return s.tipo))
	var t := 0
	var salas_hechas := 0
	var pisos := {}
	var stuck := 0.0
	var ultima_pos: Vector2 = p.jugador.position
	while p.tiempo < seg and not p.terminada:
		if p.en_pausa:
			for c in p.hud.get_children():
				if not is_instance_valid(c) or c.is_queued_for_deletion(): continue
				if c.has_signal("cerrado"):
					for it in c._items:
						if not it.vendido and p.oro >= int(it.precio):
							c._comprar(it)
					c.cerrado.emit(); c.queue_free(); break
				if c.has_signal("elegido"):
					c.elegido.emit(c.opciones[0]); break
		if args.has("inmortal"):
			p.jugador.vida = p.jugador.vida_max
		var mov := Vector2.ZERO
		if cl.combate:
			mov = Vector2.from_angle(p.tiempo * 0.9) * 0.7 + (cl.centro(cl.actual) - p.jugador.position).normalized() * 0.3
			var huir := Vector2.ZERO
			for e in p.enemigos_cerca(p.jugador.position, 120.0):
				if is_instance_valid(e) and e.vivo:
					huir += (p.jugador.position - e.position).normalized()
			if huir.length() > 0.5:
				mov = (mov + huir.normalized() * 1.5).normalized()
		else:
			var obj := _objetivo(cl, p)
			mov = (obj - p.jugador.position).normalized()
			# recoge lo que haya cerca antes de irse
			for b in p.botin:
				if b.n.position.distance_to(p.jugador.position) < 4.0 * 64.0 and not cl.portal:
					mov = (b.n.position - p.jugador.position).normalized()
					break
		p.entrada_tactil = mov
		p._process(1.0 / 30.0)
		t += 1
		pisos[root.get_node("Datos").mapa_id] = true
		if t % 10 == 0: await process_frame
		if t % 1800 == 0:
			var lim: int = cl.salas.filter(func(s): return s.limpia).size()
			print("min %d piso %d sala %d/%d (%s) limpias %d nv %d vida %d/%d bajas %d enem %d combate %s portal %s" % [int(p.tiempo / 60), root.get_node("Datos").mapa_id, cl.actual, cl.salas.size(), cl.salas[cl.actual].tipo, lim, p.nivel, p.jugador.vida, p.jugador.vida_max, p.bajas, p.enemigos.size(), cl.combate, cl.portal])
	await create_timer(1.0).timeout
	print("FIN tiempo %d terminada %s piso %d pisos %s nivel %d bajas %d final %s resumen %s" % [int(p.tiempo), p.terminada, root.get_node("Datos").mapa_id, pisos.keys(), p.nivel, p.bajas, p.en_final, str(p.resumen_meta).left(200)])
	quit()

## Punto al que ir: el portal, o la puerta del primer paso hacia la sala sin limpiar más cercana.
func _objetivo(cl: Node, p: Node) -> Vector2:
	if cl.portal:
		return cl.centro(cl.actual)
	var prev := {cl.actual: -1}
	var cola := [cl.actual]
	var meta := -1
	while not cola.is_empty():
		var i: int = cola.pop_front()
		if not cl.salas[i].limpia or (not cl.salas[i].visitada and i != cl.actual):
			meta = i
			break
		for d in cl.salas[i].puertas:
			var j: int = cl.salas[i].puertas[d]
			if not prev.has(j):
				prev[j] = i
				cola.append(j)
	if meta < 0:
		return cl.centro(cl.actual)
	var paso := meta
	while prev[paso] != cl.actual and prev[paso] != -1:
		paso = prev[paso]
	for d in cl.salas[cl.actual].puertas:
		if cl.salas[cl.actual].puertas[d] == paso:
			var dv: Vector2 = Vector2(cl.DIRS[d])
			return cl.centro(cl.actual) + dv * Vector2(cl.ANCHO, cl.ALTO) * 64.0 / 2.0 + dv * 64.0
	return cl.centro(cl.actual)
