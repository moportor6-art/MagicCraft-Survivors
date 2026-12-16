extends SceneTree
## Prueba de estrés: varita con Salvas y Arcoíris nivel 3 + tope de enemigos. Mide ms por cuadro de lógica.
func _initialize() -> void:
	await process_frame
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	await process_frame
	var D = root.get_node("Datos")
	root.get_node("Opciones").v["tope_proyectiles"] = int(OS.get_cmdline_user_args()[0]) if OS.get_cmdline_user_args().size() > 0 else 2000
	var v = p.varitas[0]
	v.ranuras.clear()
	for s in [30013, 30013, 30013, 10143, 10143, 10143, 10143, 10313, 10313, 10013, 10013, 10013]:
		v.ranuras.append(s)
	v.datos["maxMP"] = 99999; v.datos["mpRecovery"] = 99999
	v.recalcular({})
	p.jugador.vida_max = 1e9; p.jugador.vida = 1e9
	p.tiempo = 1200.0
	for i in (0 if OS.get_cmdline_user_args().has("sin_enemigos") else 250):
		p._crear_enemigo(["seta", "arana", "limo_agua", "esfera_morada"][i % 4], p.jugador.position + Vector2.from_angle(i) * (150 + i * 2), 500.0, false)
	var dt := 1.0 / 60.0
	var tiempos: Array = []
	var maxp := 0
	for i in 1800:
		p.entrada_tactil = Vector2(cos(i * 0.01), sin(i * 0.01)) * 0.5
		p.exp_siguiente = 1e12
		p.mejoras_pendientes = 0
		p.cofres_pendientes = 0
		p.en_pausa = false
		if OS.get_cmdline_user_args().has("lluvia"):
			var q: Dictionary = v._parametros(D.hechizos[10013], [], p.rel)
			q.duracion = 4.0; q.velocidad = 3.0; q.penetracion = 0 if OS.get_cmdline_user_args().has("sin_perforar") else 999
			for k in 40:
				p.crear_proyectil(q, p.jugador.position, Vector2.from_angle(randf() * TAU), p.jugador.position)
		var t0 := Time.get_ticks_usec()
		p._process(dt)
		tiempos.append((Time.get_ticks_usec() - t0) / 1000.0)
		maxp = maxi(maxp, p.proyectiles.size())
		if i % 120 == 0:
			await process_frame
	tiempos.sort()
	print("ESTRES proyectiles max %d, enemigos %d, ms/cuadro mediana %.2f, p95 %.2f" % [maxp, p.enemigos.size(), tiempos[tiempos.size() / 2], tiempos[int(tiempos.size() * 0.95)]])
	quit()
