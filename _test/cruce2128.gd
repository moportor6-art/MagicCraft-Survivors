extends SceneTree
## 2.1.28: crossover con Wizards and Guns: el Gunmancer (personaje 13), bloqueado hasta terminar el Mundo completo
## en ★★★★+, con sus armas como varitas, su reliquia (esquiva con cargas) y su Árbol de investigación.
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	root.get_node("Opciones").v["cinematicas"] = "nunca"
	root.get_node("Opciones").v["modo_libre"] = false
	var copia: Dictionary = D.progreso.duplicate(true)
	var pj_antes: int = D.personaje_id
	var ok := true
	var fallo := func(t: String): print("FALLO ", t)
	var A = load("res://scripts/core/arbol_gm.gd")
	var pj: Dictionary = D.personaje(13)
	if str(pj.get("nombre", "")) != "Gunmancer": ok = false; fallo.call("personaje 13")
	for vid in [141, 142, 143]:
		if not D.varitas.has(vid) or D.icono_varita(vid) == null: ok = false; fallo.call("varita %d" % vid)
		for s in D.varitas.get(vid, {}).get("ranuras", []):
			if int(s) != 0 and not D.hechizos.has(int(s)): ok = false; fallo.call("hechizo %d" % int(s))
	if not D.reliquias.has(940): ok = false; fallo.call("reliquia 940")
	if not ResourceLoader.exists("res://assets/personajes/13/GroundWalkDown.png"): ok = false; fallo.call("sprites")
	# desbloqueo
	D.progreso["pj_abiertos"] = (D.progreso.get("pj_abiertos", []) as Array).filter(func(x): return int(x) != 13)
	D.progreso.stats["mundo_estrellas"] = 3
	D.revisar_desbloqueos()
	if D.pj_desbloqueado(13): ok = false; fallo.call("★★★ no basta")
	D.progreso.stats["mundo_estrellas"] = 4
	D.revisar_desbloqueos()
	if not D.pj_desbloqueado(13): ok = false; fallo.call("★★★★ lo desbloquea")
	# árbol
	D.progreso["arbol_gm"] = {}
	D.progreso.diamantes = 100000
	if A.comprar("tercera"): ok = false; fallo.call("no se salta filas")
	if A.comprar("rastreo"): ok = false; fallo.call("rastreo pide un elemento")
	for n in ["recamara", "recarga", "fuego", "esquiva", "rastreo", "segunda", "tercera"]:
		if not A.comprar(n): ok = false; fallo.call("comprar " + n)
	if A.comprados().size() != 7: ok = false; fallo.call("comprados")
	var ui: Control = load("res://scripts/ui/personajes.gd").new()
	root.add_child(ui)
	await process_frame
	ui._arbol(D.personaje(13))
	await process_frame
	ui.queue_free()
	# partida
	D.personaje_id = 13
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	for i in 5: await process_frame
	var v = p.varitas[0]
	print("Gunmancer: varitas %s · ranuras %d · esquiva %d cargas (recarga %.1f s) · crítico %.0f" % [p.varitas.map(func(x): return x.id), v.ranuras.size(), p.jugador.gm_max, p.jugador.gm_recarga, float(p.rel.get("critico", 0))])
	if p.varitas.size() != 3 or v.id != 141: ok = false; fallo.call("tres armas")
	if v.ranuras.size() != 6 + 3 or not 31111 in v.ranuras or not 30101 in v.ranuras: ok = false; fallo.call("ranuras del árbol")
	if p.jugador.gm_max != 2 or p.jugador.gm_cargas < 2.0: ok = false; fallo.call("esquiva: 1 + árbol")
	if float(v.datos.coolDown) > 1.0: ok = false; fallo.call("recarga rápida")
	if not p.jugador._mira_izq or p.jugador._anim.scale.x < 0.7: ok = false; fallo.call("sprite del Gunmancer")
	# esquiva: el primer golpe no hace daño
	var vida: float = p.jugador.vida
	p.jugador.invencible = 0.0
	p.jugador.recibir(20.0)
	if p.jugador.vida != vida or p.jugador.gm_cargas > 1.01: ok = false; fallo.call("esquiva evita el golpe")
	p.jugador.invencible = 0.0
	p.jugador.recibir(20.0)
	p.jugador.invencible = 0.0
	p.jugador.recibir(20.0)
	if p.jugador.vida >= vida: ok = false; fallo.call("sin cargas, el golpe entra")
	p.queue_free()
	await process_frame
	D.progreso = copia
	D.personaje_id = pj_antes   # que las demás pruebas sigan con su personaje
	D.guardar_progreso()
	print("CRUCE GUNMANCER " + ("OK" if ok else "FALLA"))
	quit()
