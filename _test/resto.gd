extends SceneTree
## 0.18: todas las reliquias nuevas, puntas de arpón, pociones nuevas, máquinas y trampas.
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	D.personaje_id = 11
	D.mapa_id = 10
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	await process_frame
	print("arpon=", p.tiene_arpon())
	for r in [37, 45, 61, 73, 77, 80, 903, 961, 962, 963, 964, 965, 966]:
		p.ganar_reliquia(r)
	for id in [3, 16, 20, 22, 24, 37]:
		p.dar_pocion(id)
		p.usar_pocion(p.pociones.size() - 1)
	p.bolsa.append_array([40201, 10011, 10021, 10031, 10041])
	for tipo in ["sintetizador", "refundidor", "bendicion_sangre", "manantial"]:
		var ev = load("res://scripts/juego/evento.gd").new()
		ev.partida = p
		ev.tipo = tipo
		ev.position = p.jugador.position
		p._capa_deco.add_child(ev)
		await process_frame
		ev.actualizar(0.1)
	for tipo in ["telarana", "pinchos", "pozo", "cinta", "lanzallamas"]:
		var t = load("res://scripts/juego/trampa.gd").new()
		t.partida = p
		t.tipo = tipo
		t.position = p.jugador.position + Vector2(30, 0)
		p._capa_deco.add_child(t)
		p.trampas.append(t)
	p.bendecir("dano", 200.0)
	for t in 30 * 240:
		if p.en_pausa:
			for c in p.hud.get_children():
				if not is_instance_valid(c) or c.is_queued_for_deletion():
					continue
				if c.has_signal("cerrado"):
					for it in c._items: c._comprar(it)
					c.cerrado.emit(); c.queue_free(); break
				if c.has_signal("elegido"):
					c.elegido.emit(c.opciones[0]); break
		p.jugador.vida = p.jugador.vida_max
		p._process(1.0 / 30.0)
		if t % 300 == 0: await process_frame
	print("bolsa=", p.bolsa.size(), " trampas=", p.trampas.size(), " maldiciones=", p.maldiciones.size(), " bajas=", p.bajas, " OK")
	quit()
