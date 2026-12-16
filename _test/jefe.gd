extends SceneTree
func _initialize() -> void:
	await process_frame
	var k: String = OS.get_cmdline_user_args()[0]
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	await process_frame
	p.bendecir("dano", 300.0)
	var e = p._crear_enemigo(k, p.jugador.position + Vector2(250, 0), 1.0, false)
	for t in 30 * 20:
		p.jugador.vida = p.jugador.vida_max
		p._process(1.0 / 30.0)
		if t % 60 == 0:
			print(t / 30, "s vida=", int(e.vida), "/", int(e.vida_max), " dist=", int(e.position.distance_to(p.jugador.position)), " radio=", e.radio, " vuela=", e.vuela, " alt=", e._altura, " estado=", e._estado, " patron=", e._patron, " proy=", p.proyectiles.size())
	quit()
