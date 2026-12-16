extends SceneTree
## Prueba cada familia de hechizos (nivel 3) en una varita durante 4 s con enemigos delante.
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	await process_frame
	p.jugador.vida_max = 1e9; p.jugador.vida = 1e9
	var v = p.varitas[0]
	v.datos["maxMP"] = 5000; v.datos["mpRecovery"] = 500
	var fams: Array = D.familias.keys()
	fams.sort()
	var malos: Array = []
	for f in fams:
		var ids: Array = D.familias[f]
		var s: int = ids[ids.size() - 1]
		var h: Dictionary = D.hechizos[s]
		v.ranuras.clear(); v.bloqueadas.clear()
		match str(h.tipo):
			"modificador":
				for x in [10011, s, 10011, 10141]: v.ranuras.append(x)
			"pasivo":
				for x in [s, 10011, 10011, 0]: v.ranuras.append(x)
			_:
				for x in [s, 10011]: v.ranuras.append(x)
		for x in v.ranuras: v.bloqueadas.append(false)
		v.indice = 0; v.espera = 0.0
		v.recalcular({})
		v.mp = v.mp_max
		var bajas0: int = p.bajas
		var dano0: float = p.dano_total
		for k in 12:
			p._crear_enemigo("seta", p.jugador.position + Vector2.from_angle(k) * 220.0, 3.0, false)
		for i in 120:
			p.exp_siguiente = 1e12; p.mejoras_pendientes = 0; p.cofres_pendientes = 0; p.en_pausa = false
			p.tiempo = 300.0
			p.entrada_tactil = Vector2(cos(i * 0.05), sin(i * 0.05)) * 0.3
			p._process(1.0 / 30.0)
			if i % 40 == 0:
				await process_frame
		var hizo: float = p.dano_total - dano0
		print("FAM %d %s (%s): daño %d, invocaciones %d" % [f, h.nombre, h.tipo, hizo, p.invocaciones.size()])
		if hizo <= 0.0 and str(h.tipo) in ["proyectil", "invocacion"]:
			malos.append("%d %s" % [f, h.nombre])
	print("SIN DAÑO: ", malos)
	quit()
