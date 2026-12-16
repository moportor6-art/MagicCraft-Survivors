extends SceneTree
## 1.0: bot de balance. Deja correr los fotogramas de verdad (tweens, temporizadores y queue_free).
## args: <segundos> [inmortal] [mundo|sinfin] [mapa=N] [estrellas=N] [modo=X] [pj=N] [dano=N]
## Imprime una línea por minuto, la duración de cada jefe y el resumen final.
func _initialize() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	var seg := float(args[0]) if args.size() > 0 else 600.0
	var D = root.get_node("Datos")
	var dano := 150.0
	for a in args:
		if a == "mundo": D.mundo = true
		if a == "sinfin": D.sin_fin = true
		if a.begins_with("mapa="): D.mapa_id = int(a.substr(5))
		if a.begins_with("estrellas="): D.estrellas = int(a.substr(10))
		if a.begins_with("modo="): D.modo = a.substr(5)
		if a.begins_with("pj="): D.personaje_id = int(a.substr(3))
		if a.begins_with("dano="): dano = float(a.substr(5))
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	await process_frame
	if dano > 0.0:
		p.bendecir("dano", dano)
	var t := 0
	var jefes := {}
	var duraciones: Array = []
	var cerca := 0.0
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
		# se mueve en círculos y va hacia el botín cercano, huyendo de lo que tiene encima
		var mov := Vector2.from_angle(p.tiempo * 0.35) * 0.8
		var mejor := 1e9
		for b in p.botin:
			var d: float = b.n.position.distance_to(p.jugador.position)
			if d < mejor and d < 8.0 * 64.0:
				mejor = d
				mov = (b.n.position - p.jugador.position).normalized()
		var huir := Vector2.ZERO
		for e in p.enemigos_cerca(p.jugador.position, 110.0):
			if is_instance_valid(e) and e.vivo:
				huir += (p.jugador.position - e.position).normalized()
		if huir.length() > 0.5:
			mov = (mov + huir.normalized() * 1.5).normalized()
		p.entrada_tactil = mov
		p._process(1.0 / 30.0)
		t += 1
		for e in p.enemigos:
			if is_instance_valid(e) and e.es_jefe and e.vivo and not e.es_segador and not jefes.has(e.get_instance_id()):
				jefes[e.get_instance_id()] = [e.clave, p.tiempo, e]
		for k in jefes.keys():
			var j: Array = jefes[k]
			if not is_instance_valid(j[2]) or not j[2].vivo:
				duraciones.append("%s %ds (min %d)" % [j[0], int(p.tiempo - float(j[1])), int(float(j[1]) / 60.0)])
				jefes.erase(k)
		if t % 10 == 0: await process_frame
		if t % 1800 == 0:
			var et := ("piso %d " % D.mapa_id) if D.mundo else (("ola %d " % p.sf.oleada) if p.sf else "")
			print("%smin %d  nv %d  vida %d/%d  bajas %d  enem %d  oro %d  rel %d  maldic %d  proy %d" % [et, int(p.tiempo / 60), p.nivel, p.jugador.vida, p.jugador.vida_max, p.bajas, p.enemigos.size(), p.oro, p.reliquias.size(), p.maldiciones.size(), p.proyectiles.size()])
	await create_timer(2.0).timeout
	print("JEFES ", duraciones, " vivos ", jefes.values().map(func(j): return "%s desde min %d" % [j[0], int(float(j[1]) / 60.0)]))
	print("FIN tiempo %d terminada %s muerto %s piso %d nivel %d bajas %d oro %d resumen %s" % [int(p.tiempo), p.terminada, p.jugador.vida <= 0, D.mapa_id, p.nivel, p.bajas, p.oro, str(p.resumen_meta)])
	quit()
