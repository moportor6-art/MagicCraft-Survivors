extends SceneTree
## 2.1.7: pociones automáticas según la situación.
func _initialize() -> void:
	await process_frame
	var O = root.get_node("Opciones")
	O.v["cinematicas"] = "nunca"
	O.v["pociones_auto"] = "inteligente"
	O.v["pociones_umbral"] = 40.0
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	for i in 5: await process_frame
	var ok := true
	p.pociones_max = 6
	p.pociones.clear()
	for id in [29, 4, 9, 1]:   # poder, reforja, midas, hidra
		p.pociones.append(id)
	p.jugador.vida = p.jugador.vida_max * 0.9
	_correr(p, 3.0)
	print("vida alta: ", p.pociones, " (poder bebida, cura guardada)")
	ok = ok and not p.pociones.has(29) and p.pociones.has(1) and p.pociones.has(4) and p.pociones.has(9)
	p.jugador.vida = p.jugador.vida_max * 0.3
	_correr(p, 2.0)
	print("vida 30 %: ", p.pociones, " (hidra bebida)")
	ok = ok and not p.pociones.has(1)
	for k in 16:
		var e = p._crear_enemigo("seta", p.jugador.position + Vector2.from_angle(k * 0.4) * 3.0 * p.PX, 1.0, false)
		e.velocidad = 0.0
	p.jugador.vida = p.jugador.vida_max
	_correr(p, 2.0)
	print("16 enemigos cerca: ", p.pociones, " (Midas bebida, reforja nunca)")
	ok = ok and not p.pociones.has(9) and p.pociones.has(4)
	# tienda: descuento antes de comprar
	p.pociones.append(10)
	p.descuento = false
	p.abrir_tienda(null, false)
	for i in 3: await process_frame
	print("tienda: ", p.pociones, " descuento usado=", not p.pociones.has(10))
	ok = ok and not p.pociones.has(10)
	for n in p.hud.get_children():
		if n.has_signal("cerrado"):
			n.cerrado.emit()
	for i in 3: await process_frame
	# solo emergencias: la de poder se guarda
	O.v["pociones_auto"] = "emergencia"
	p.pociones.append(29)
	p.jugador.vida = p.jugador.vida_max
	_correr(p, 2.0)
	print("emergencias: ", p.pociones, " (poder guardada)")
	ok = ok and p.pociones.has(29)
	O.v["pociones_auto"] = "no"
	p.pociones.append(1)
	p.jugador.vida = p.jugador.vida_max * 0.2
	_correr(p, 2.0)
	print("no: ", p.pociones, " (nada bebido)")
	ok = ok and p.pociones.has(1)
	O.v["pociones_auto"] = "inteligente"
	# lo que sobra al terminar: al baúl (con tope) y el resto vendido barato; la siguiente partida lo recibe
	var D = root.get_node("Datos")
	var copia: Dictionary = D.progreso.duplicate(true)
	D.progreso["baul"] = {"pociones": [], "llaves": 0}
	p.pociones.clear()
	for id in [1, 2, 15, 29, 18]:
		p.pociones.append(id)
	p.llaves = 3
	p.oro = 130
	p.cerrar_partida(false)
	var dia0: int = int(D.progreso.diamantes)
	var esperado: int = p.precio_sobrante("guardar")
	var txt: String = p.resolver_sobrante("guardar")
	print("sobrante: ", txt, " baúl=", D.progreso.baul, " +", int(D.progreso.diamantes) - dia0, " (esperado ", esperado, ")")
	ok = ok and (D.progreso.baul.pociones as Array).size() == 3 and int(D.progreso.baul.llaves) == 2 and int(D.progreso.diamantes) - dia0 == esperado and esperado == 2 + 1 + 2
	p.queue_free()
	await process_frame
	var q: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(q)
	for i in 5: await process_frame
	print("siguiente partida: pociones ", q.pociones, " llaves ", q.llaves, " baúl ", D.progreso.baul)
	# (la de agilidad se la bebe sola al momento: es una mejora permanente)
	ok = ok and q.pociones.size() + q.auto_pociones.bebidas_auto == 3 and q.llaves >= 2 and (D.progreso.baul.pociones as Array).is_empty()
	# vender todo
	q.pociones.clear(); q.pociones.append(1); q.llaves = 0; q.oro = 49
	q.cerrar_partida(false)
	var d1: int = int(D.progreso.diamantes)
	q.resolver_sobrante("vender")
	print("vender: +", int(D.progreso.diamantes) - d1)
	ok = ok and int(D.progreso.diamantes) - d1 == 1
	q.queue_free()
	await process_frame
	D.progreso = copia
	D.guardar_progreso()
	print("AUTO POCIONES ", "OK" if ok else "FALLA")
	quit()

func _correr(p: Node, seg: float) -> void:
	var t := 0.0
	while t < seg:
		p.en_pausa = false
		p.mejoras_pendientes = 0
		p.jugador.invencible = 99.0
		p.enemigos = p.enemigos.filter(func(x): return is_instance_valid(x) and x.vivo)
		p._rehacer_grid()
		p.auto_pociones.paso(1.0 / 30.0)
		t += 1.0 / 30.0
