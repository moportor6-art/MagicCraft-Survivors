extends SceneTree
## 2.1.20: entrenamiento permanente de personajes (menú Personajes).
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	root.get_node("Opciones").v["cinematicas"] = "nunca"
	var copia: Dictionary = D.progreso.duplicate(true)
	D.progreso.entreno = {}
	D.progreso.diamantes = 100000
	var ok := true
	print("carencias: ", range(1, 13).map(func(i): return [i, D.carencias(i)]))
	ok = ok and "recarga_pct" in D.carencias(6) and "pm_regen" in D.carencias(3) and D.carencias(9).is_empty()
	# tope: 8 si es carencia, 5 si no
	for e in D.ENTRENO:
		for k in 10:
			D.entrenar(3, str(e.clave))
		ok = ok and D.entreno_nivel(3, str(e.clave)) == D.entreno_tope(3, str(e.clave))
	ok = ok and D.entreno_nivel(3, "pm_regen") == 8 and D.entreno_nivel(3, "vida") == 5
	# panel de personajes con entrenamiento
	var ui: Control = load("res://scripts/ui/personajes.gd").new()
	root.add_child(ui)
	await process_frame
	ui._entrenar(D.personaje(3))
	await process_frame
	ui.queue_free()
	# partida con el personaje entrenado
	D.personaje_id = 3
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	for i in 5: await process_frame
	var v = p.varitas[0]
	print("pj3 entrenado: regen %.1f · pm %.0f · recarga %.2f · coste %.2f · enfr %.0f" % [v.mp_regen, v.mp_max, float(p.rel.recarga), float(p.rel.coste_pm), float(p.rel.enfriamiento)])
	ok = ok and v.mp_regen > 8.0 and v.mp_max > 80.0 and float(p.rel.recarga) < 1.0 and float(p.rel.coste_pm) < 1.0
	D.progreso = copia
	print("ENTRENO OK" if ok else "ENTRENO FALLO")
	quit()
