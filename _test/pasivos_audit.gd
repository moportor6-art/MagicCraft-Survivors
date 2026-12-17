extends SceneTree
## 2.1.18.4: auditoría de los pasivos de varita. Cada pasivo se monta con una Bala mágica en la varita de la partida
## y se juegan 8 s contra enemigos quietos; se compara con la varita sin el pasivo. Imprime "PASIVO {...}".
const DT := 1.0 / 30.0

func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	root.get_node("Opciones").v["cinematicas"] = "nunca"
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	for i in 5: await process_frame
	p.rompibles = null
	p.set_process(false)
	var ids: Array = [0]
	for k in D.hechizos:
		if int(D.hechizos[k].level) == 1 and str(D.hechizos[k].tipo) == "pasivo":
			ids.append(int(k))
	ids.sort()
	var v = p.varitas[0]
	for pid in ids:
		for pr in p.proyectiles:
			pr.vida = 0.0
			pr.vivo = false
		p._limpiar_proyectiles()
		for e in p.enemigos:
			if is_instance_valid(e): e.queue_free()
		p.enemigos.clear()
		p._rehacer_grid()
		await process_frame
		p.tiempo = 60.0
		p.terminada = false
		p.jugador.position = Vector2.ZERO
		var lista: Array[int] = []
		lista.assign([pid, 10011, 0, 0, 0] if pid != 0 else [10011, 0, 0, 0, 0])
		if pid != 0 and str(D.hechizos[pid].comportamiento) in ["rompe_mov", "rompe_quieto", "rompe_tiempo", "rompe_lanzar", "aumento_area", "enredadera"]:
			lista.assign([10011, pid, 0, 10011, 0] if str(D.hechizos[pid].comportamiento) != "aumento_area" else [pid, 30051, 10011, 0, 0])
		while v.ranuras.size() < 5: v.ranuras.append(0)
		v.ranuras.assign(lista)
		v.bloqueadas.assign([false, false, false, false, false])
		v.indice = 0
		v.espera = 0.0
		p._recalcular_reliquias()
		v.recalcular(p.rel)
		v.mp = v.mp_max
		var enemigos: Array = []
		for k in 6:
			var e = p._crear_enemigo("seta", Vector2((2.0 + k * 0.8) * p.PX, (k % 2 * 2 - 1) * 0.4 * p.PX), 400.0, false)
			e.velocidad = 0.0
			enemigos.append(e)
		p._rehacer_grid()
		for i in 10: p._spawn_t = 1e9; p._process(0.1)
		var vidas0: Array = enemigos.map(func(e): return e.vida)
		var mp_max: float = v.mp_max
		var regen: float = v.mp_regen
		var vel0: float = p.mult_velocidad()
		var max_proy := 0
		var familias := {}
		var gasto := 0.0
		var mp_prev: float = v.mp
		var carga := 0.0
		for i in int(8.0 / DT):
			p._spawn_t = 1e9
			p.en_pausa = false
			p.mejoras_pendientes = 0
			p.cofres_pendientes = 0
			p.jugador.vida = p.jugador.vida_max
			p._process(DT)
			if i % 30 == 0: await process_frame
			max_proy = maxi(max_proy, p.proyectiles.size())
			for pr in p.proyectiles:
				if pr.vivo: familias[int(pr.p.get("familia", 0))] = true
			if v.mp < mp_prev: gasto += mp_prev - v.mp
			mp_prev = v.mp
			carga = maxf(carga, v.carga)
		var dano := 0.0
		for k in enemigos.size():
			var e = enemigos[k]
			dano += vidas0[k] - (e.vida if is_instance_valid(e) and e.vivo else 0.0)
		var res := {"id": pid, "nombre": str(D.hechizos[pid].nombre) if pid else "-", "dano": snappedf(dano, 0.1), "mp_max": snappedf(mp_max, 0.1),
			"regen": snappedf(regen, 0.01), "vel": snappedf(vel0, 0.01), "max_proy": max_proy, "familias": familias.keys(), "gasto": snappedf(gasto, 0.1),
			"carga": snappedf(carga, 0.1), "recarga": snappedf(v._tiempo_recarga(), 0.01)}
		print("PASIVO " + JSON.stringify(res))
	print("PASIVOS FIN")
	quit()
