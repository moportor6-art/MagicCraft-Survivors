extends SceneTree
## 2.1.19: la Armería (Enter the Gungeon): 19 monstruos con su arte, élites y jefes; cada tirador dispara y los
## kamikazes explotan; el piso se abre al ganar el 10.
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	D.mapa_id = 12
	root.get_node("Opciones").v["cinematicas"] = "nunca"
	var fallos: Array = []
	var m: Array = D.pisos.filter(func(x): return int(x.id) == 12)
	if m.is_empty(): fallos.append("no hay mapa 12")
	var ros: Array = m[0].roster if not m.is_empty() else []
	if ros.size() != 19: fallos.append("roster %d" % ros.size())
	for k in ros + m[0].elites + m[0].jefes.map(func(j): return j.tipo):
		if D.tex("res://assets/enemigos/%s/0.png" % k) == null: fallos.append("sin arte " + k)
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	for i in 5: await process_frame
	p.set_process(false)
	for k in ros:
		for e in p.enemigos:
			if is_instance_valid(e): e.queue_free()
		p.enemigos.clear()
		for b in p.balas: b.n.queue_free()
		p.balas.clear()
		await process_frame
		p.jugador.position = Vector2.ZERO
		var e = p._crear_enemigo(k, Vector2(3.5 * p.PX, 0), 50.0, false)
		var max_balas := 0
		var murio := false
		for i in 180:
			p._spawn_t = 1e9
			p.jugador.vida = p.jugador.vida_max
			p.jugador.invencible = 0.0
			p._process(1.0 / 30.0)
			max_balas = maxi(max_balas, p.balas.size())
			if not is_instance_valid(e) or not e.vivo: murio = true
		var ia: String = D.enemigos[k].ia
		var ok := (max_balas > 0) if ia == "pistolero" else (murio if ia == "kamikaze" else true)
		print("%s %s (%s): balas %d · %s" % ["OK   " if ok else "FALLO", D.enemigos[k].nombre, ia, max_balas, "explotó" if murio else ""])
		if not ok: fallos.append(k)
	print("abierto sin ganar el 10: %s" % D.mapa_abierto(12))
	print("FALLOS: %s" % [fallos])
	if fallos.is_empty(): print("GUNGEON OK")
	quit()
