extends SceneTree
## Juega 4 min, guarda a mitad, recarga la partida y compara el estado; prueba exportar/importar y desafíos.
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	D.mapa_id = 3
	D.desafios = {"una_varita": true, "horda": true, "contrarreloj": true}
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	await process_frame
	p.bendecir("dano", 300.0)
	for t in 30 * 340:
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
	var antes := [int(p.tiempo), p.nivel, p.oro, p.bajas, p.reliquias.size(), p.varitas.size(), p.varitas[0].ranuras, p.bolsa.size(), p.duracion, p._jefes_hechos.keys()]
	print("ANTES ", antes)
	print("guardado=", p.guardar_estado())
	var d: Dictionary = JSON.parse_string(FileAccess.open(D.ruta_partida(), FileAccess.READ).get_as_text())
	p.queue_free()
	await process_frame
	D.partida_a_cargar = d
	var q: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(q)
	await process_frame
	var despues := [int(q.tiempo), q.nivel, q.oro, q.bajas, q.reliquias.size(), q.varitas.size(), q.varitas[0].ranuras, q.bolsa.size(), q.duracion, q._jefes_hechos.keys()]
	print("DESPUES ", despues)
	print("IGUAL=", str(antes) == str(despues))
	for t in 30 * 60:
		q.jugador.vida = q.jugador.vida_max
		q._process(1.0 / 30.0)
	var ex: String = D.exportar_progreso()
	print("export len=", ex.length(), " import=", D.importar_progreso(ex), " bad=", D.importar_progreso("hola"))
	print("varitas_max=", q.varitas_max(), " OK")
	quit()
