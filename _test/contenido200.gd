extends SceneTree
## 2.0: todas las reliquias, pociones y maldiciones nuevas, las llaves y el cofre cerrado, en survivor y en el clásico.
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	var bien := true
	for clasico in [false, true]:
		D.clasico = clasico
		var p: Node = load("res://escenas/partida.tscn").instantiate()
		root.add_child(p)
		await process_frame
		p.jugador.vida_max = 99999.0
		for r in [13, 28, 32, 39, 52, 59, 62, 64, 67, 70, 76, 83]:
			p.ganar_reliquia(r)
		var antes: int = p.reliquias.size()
		p.ganar_reliquia(69)   # llave del reinicio: reforja y desaparece
		if p.reliquias.has(69):
			bien = false; print("MAL la llave del reinicio se quedó")
		for c in [2, 3, 10, 12, 16, 17, 18, 26, 32, 34, 40, 42, 55, 58]:
			p.ganar_maldicion(c)
		p.cambiar_llaves(3)
		p.ganar_maldicion(61)  # olvidé la llave
		if p.llaves != 0 or p.maldiciones.has(61):
			bien = false; print("MAL olvidé la llave")
		for id in [7, 8, 11, 26]:
			p.dar_pocion(id)
			p.usar_pocion(p.pociones.size() - 1)
		print("llaves tras pociones ", p.llaves, " levita ", p._levita_t > 0.0, " reliquias ", antes, "->", p.reliquias.size())
		p.crear_evento("cofre_cerrado", p.jugador.position)
		p.bendecir("dano", 300.0)
		for t in 30 * 200:
			if p.en_pausa:
				for c in p.hud.get_children():
					if not is_instance_valid(c) or c.is_queued_for_deletion(): continue
					if c.has_signal("cerrado"): c.cerrado.emit(); c.queue_free(); break
					if c.has_signal("elegido"): c.elegido.emit(c.opciones[0]); break
			p.jugador.vida = p.jugador.vida_max
			if clasico and t % 300 == 0 and not p.cl.combate:
				var d0: String = p.cl.salas[p.cl.actual].puertas.keys()[0]
				p.cl._cruzar(int(p.cl.salas[p.cl.actual].puertas[d0]), d0)
			p._process(1.0 / 30.0)
			if t % 10 == 0: await process_frame
		print("modo ", "clásico" if clasico else "survivor", " bajas ", p.bajas, " llaves ", p.llaves, " vida_max ", int(p.jugador.vida_max), " oro ", p.oro)
		p.queue_free()
		await process_frame
	D.clasico = false
	if bien: print("OK")
	quit()
