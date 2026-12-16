extends SceneTree
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	D.progreso.lab = D.laboratorio.map(func(x): return int(x.id))
	D.mapa_id = 7
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	await process_frame
	for g in D.grupos_reliquias:
		for it in g.items:
			if not p.reliquias.has(int(it)):
				p.ganar_reliquia(int(it))
	print("grupos=", p.grupos_activos.size(), " pociones_max=", p.pociones_max, " cofres=", p.cofres_pendientes, " mejoras=", p.mejoras_pendientes)
	p.bendecir("dano", 200.0)
	for t in 30 * 200:
		if p.en_pausa:
			for c in p.hud.get_children():
				if not is_instance_valid(c) or c.is_queued_for_deletion():
					continue
				if c.has_signal("cerrado"):
					c.cerrado.emit(); c.queue_free(); break
				if c.has_signal("elegido"):
					c.elegido.emit(c.opciones[0]); break
		p.jugador.vida = p.jugador.vida_max
		p._process(1.0 / 30.0)
		if t % 300 == 0: await process_frame
	p.hud._abrir_pausa()
	await process_frame
	print("familias con daño=", p.dano_por_familia.size(), " bajas=", p.bajas, " OK")
	quit()
