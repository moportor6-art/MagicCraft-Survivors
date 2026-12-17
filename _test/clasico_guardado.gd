extends SceneTree
## 1.1: modo clásico. Genera pisos (todas las salas alcanzables, una de jefe), limpia salas, guarda y carga.
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	D.clasico = true
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	await process_frame
	var cl: Node = p.cl
	var bien := true
	for k in 30:
		cl.nuevo_piso()
		var dist: Array = cl._distancias()
		var jefes: int = cl.salas.filter(func(s): return s.tipo == "jefe").size()
		if dist.has(-1) or jefes != 1:
			bien = false
			print("MAL piso generado: ", dist, " jefes ", jefes)
	print("generacion ", bien)
	var d0 := ""
	while d0 == "":
		cl.nuevo_piso()
		for d in cl.salas[0].puertas:
			if cl.salas[int(cl.salas[0].puertas[d])].tipo == "normal":
				d0 = d
	p.jugador.vida_max = 99999.0
	# entra en una sala de combate vecina y la limpia a la fuerza
	cl._cruzar(int(cl.salas[0].puertas[d0]), d0)
	for k in 400:
		for e in p.enemigos:
			if is_instance_valid(e) and e.vivo:
				e._tope_dps = 0.0
				e.recibir(1e9, Vector2.ZERO, false)
		for c in p.hud.get_children():
			if is_instance_valid(c) and not c.is_queued_for_deletion():
				if c.has_signal("elegido"): c.elegido.emit(c.opciones[0])
				elif c.has_signal("cerrado"): c.cerrado.emit(); c.queue_free()
		p.jugador.vida = p.jugador.vida_max
		p._process(1.0 / 30.0)
		if k % 5 == 0: await process_frame
		if not cl.combate and k > 30: break
	var lim: int = cl.salas.filter(func(s): return s.limpia).size()
	print("limpias ", lim, " combate ", cl.combate)
	var est: Dictionary = cl.estado()
	p.guardar_estado()
	var dd: Dictionary = JSON.parse_string(FileAccess.open(D.ruta_partida(), FileAccess.READ).get_as_text())
	p.queue_free()
	await process_frame
	D.clasico = dd.get("clasico") is Dictionary and not (dd.clasico as Dictionary).is_empty()
	D.partida_a_cargar = dd
	var q: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(q)
	await process_frame
	var igual: bool = q.cl.salas.size() == est.salas.size() and q.cl.salas.filter(func(s): return s.limpia).size() == lim
	print("cargado igual=", igual)
	if bien and igual and lim >= 5:
		print("OK")
	quit()
