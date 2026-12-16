extends SceneTree
## 0.19: Sin Fin con un bot sencillo (se queda quieto, coge la primera mejora, compra lo primero que puede).
## args: <segundos> [inmortal] -> imprime oleada por minuto y dónde cae.
func _initialize() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	var seg := float(args[0]) if args.size() > 0 else 600.0
	var D = root.get_node("Datos")
	D.sin_fin = true
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	await process_frame
	p.bendecir("dano", 150.0)
	var t := 0
	while p.tiempo < seg and not p.terminada:
		if p.en_pausa:
			for c in p.hud.get_children():
				if not is_instance_valid(c) or c.is_queued_for_deletion(): continue
				if c.has_signal("cerrado"):
					for it in c._items:
						if not it.vendido and p.oro >= int(it.precio):
							c._comprar(it)
					c.cerrado.emit(); c.queue_free(); break
				if c.has_signal("elegido"):
					c.elegido.emit(c.opciones[0]); break
		if args.has("inmortal"):
			p.jugador.vida = p.jugador.vida_max
		p.entrada_tactil = Vector2.from_angle(p.tiempo * 0.3) * 0.6
		p._process(1.0 / 30.0)
		t += 1
		if t % 300 == 0: await process_frame
		if t % 1800 == 0:
			print("ola %d  min %d  nv %d  vida %d/%d  bajas %d  enemigos %d  botin %d  oro %d  rel %d  maldic %d" % [p.sf.oleada, int(p.tiempo / 60), p.nivel, p.jugador.vida, p.jugador.vida_max, p.bajas, p.enemigos.size(), p.botin.size(), p.oro, p.reliquias.size(), p.maldiciones.size()])
	await create_timer(2.0).timeout
	print("FIN oleada ", p.sf.oleada, " tiempo ", int(p.tiempo), " terminada ", p.terminada, " resumen ", p.resumen_meta, " ranking ", D.progreso.get("sin_fin", {}).get("record", 0))
	quit()
