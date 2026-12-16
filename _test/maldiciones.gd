extends SceneTree
## Todas las maldiciones a la vez en Pesadilla, 4 minutos, y purificar.
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	D.modo = "pesadilla"
	D.mapa_id = 2
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	await process_frame
	for id in D.maldiciones:
		p.ganar_maldicion(id)
	p.dar_pocion(1)
	p.usar_pocion(0)
	print("maldiciones=", p.maldiciones.size(), " vel_proy=", p.rel.get("vel_proy"), " varitas_max=", p.varitas_max())
	var dif := 0
	for t in 30 * 240:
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
	for e in p.enemigos:
		if is_instance_valid(e) and e.clave.ends_with("_pesadilla"):
			dif += 1
	print("enemigos pesadilla vivos=", dif, " de ", p.enemigos.size())
	var n := 0
	while p.purificar():
		n += 1
	print("purificadas=", n, " OK")
	quit()
