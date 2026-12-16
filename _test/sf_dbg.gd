extends SceneTree
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	D.sin_fin = true
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	await process_frame
	p.jugador.vida_max = 99999.0
	p.bendecir("dano", 250.0)
	for t in 30 * 130:
		if p.en_pausa:
			for c in p.hud.get_children():
				if not is_instance_valid(c) or c.is_queued_for_deletion(): continue
				if c.has_signal("cerrado"):
					c.cerrado.emit(); c.queue_free(); break
				if c.has_signal("elegido"):
					c.elegido.emit(c.opciones[0]); break
		p.jugador.vida = p.jugador.vida_max
		p._process(1.0 / 30.0)
		if t % 300 == 0: await process_frame
		if t % 1800 == 0:
			var cnt := {}
			var dmin := 1e9
			for e in p.enemigos:
				if is_instance_valid(e) and e.vivo:
					cnt[e.clave] = cnt.get(e.clave, 0) + 1
					dmin = minf(dmin, e.position.distance_to(p.jugador.position) / 64.0)
			print("ola ", p.sf.oleada, " t ", int(p.tiempo), " bajas ", p.bajas, " dmin ", snappedf(dmin, 0.1), " dano ", int(p.dano_total), " exp ", int(p.exp), " nv ", p.nivel, " botin ", p.botin.size(), " tipos ", (func(): var c := {}; for b in p.botin: c[b.tipo] = c.get(b.tipo, 0) + 1; return c).call(), " ", cnt, " roster ", p.sf.roster.map(func(u): return u.enemigo))
	quit()
