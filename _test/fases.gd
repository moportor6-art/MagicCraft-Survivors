extends SceneTree
func _initialize() -> void:
	await process_frame
	root.get_node("Datos").mapa_id = 5
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	await process_frame
	var e = p._crear_enemigo("j_buzo", p.jugador.position + Vector2(300, 0), 1.0, false)
	print("ia=", e.ia, " pat=", e._patrones, " hoja=", e._hoja.keys())
	for i in 300:
		if i == 60: e.vida = e.vida_max * 0.5
		if i == 150: e.vida = e.vida_max * 0.2
		p.jugador.vida = 999
		p._process(1.0 / 30.0)
		if i % 30 == 0: print(i, " t=", e._t, " pausa=", p.en_pausa, " en_lista=", p.enemigos.has(e), " fase=", e.fase, " estado=", e._estado, " patron=", e._patron, " anim=", e._hoja_anim, " frame=", e._spr.frame, " pos=", e.position.round(), " balas=", p.balas.size())
	quit()
