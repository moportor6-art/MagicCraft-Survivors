extends SceneTree
## Da todas las reliquias, bebe todas las pociones y abre la tienda: no debe haber errores.
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	await process_frame
	for r in D.reliquias:
		if str(D.reliquias[r].efecto) != "corazon_demoniaco":
			p.ganar_reliquia(r)
	print("reliquias=", p.reliquias.size(), " vida=", p.jugador.vida_max, " pociones_max=", p.pociones_max, " dano_mult=", p.rel.dano_mult)
	p.oro = 500
	for t in 3600:
		if t % 60 == 0:
			var ids: Array = D.pociones.keys()
			p.pociones.clear()
			p.dar_pocion(int(ids[(t / 60) % ids.size()]))
			p.usar_pocion(0)
		if t == 300:
			p.abrir_tienda(null)
			await process_frame
			var ti = p.hud.get_child(p.hud.get_child_count() - 1)
			for it in ti._items: ti._comprar(it)
			p.bolsa.append(10011)
			ti._pestana = "vender"; ti._refrescar()
			ti._renovar_tienda()
			ti.cerrado.emit(); ti.queue_free()
		if p.en_pausa:
			for c in p.hud.get_children():
				if c.has_signal("elegido") and not c.is_queued_for_deletion():
					c.elegido.emit(c.opciones[0]); break
		p.jugador.vida = p.jugador.vida_max
		p._process(1.0 / 30.0)
		if t % 300 == 0: await process_frame
	print("OK t=", p.tiempo, " bajas=", p.bajas, " escudo=", p.jugador.escudo, " oro=", p.oro)
	quit()
