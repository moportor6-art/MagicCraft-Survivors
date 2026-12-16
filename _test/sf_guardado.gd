extends SceneTree
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	D.sin_fin = true
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	await process_frame
	p.jugador.vida_max = 9999.0
	for t in 30 * 200:
		if p.en_pausa:
			for c in p.hud.get_children():
				if not is_instance_valid(c) or c.is_queued_for_deletion(): continue
				if c.has_signal("cerrado"):
					c.cerrado.emit(); c.queue_free(); break
				if c.has_signal("elegido"):
					c.elegido.emit(c.opciones[0]); break
		p.jugador.vida = p.jugador.vida_max
		p._process(1.0 / 30.0)
	var ol: int = p.sf.oleada
	var ros: Array = p.sf.roster.duplicate()
	print("guardar ", p.guardar_estado(), " oleada ", ol, " mapa ", D.mapa_id, " modificada ", D.reliquias[6].nombre)
	var dd: Dictionary = JSON.parse_string(FileAccess.open(D.ruta_partida(), FileAccess.READ).get_as_text())
	p.queue_free()
	await process_frame
	D.sin_fin = false
	D.preparar_sin_fin(false)
	print("fuera de Sin Fin: ", D.reliquias[6].nombre, " bloqueada 1001: ", D.reliquia_bloqueada(1001))
	D.sin_fin = dd.get("sin_fin") is Dictionary and not (dd.sin_fin as Dictionary).is_empty()
	D.mapa_id = int(dd.mapa)
	D.partida_a_cargar = dd
	var q: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(q)
	await process_frame
	print("cargada oleada ", q.sf.oleada, " igual ", q.sf.oleada == ol and q.sf.roster.size() == ros.size(), " tema ", q.mapa.get("tema"), " nombre ", D.reliquias[6].nombre)
	quit()
