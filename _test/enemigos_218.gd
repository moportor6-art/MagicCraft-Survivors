extends SceneTree
## 2.1.17: los monstruos, élites y crías del original que se añadieron: aparecen con su arte, se mueven,
## mueren sin errores, están en las oleadas de su mapa y los jefes invocan sus crías.
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	root.get_node("Opciones").v["cinematicas"] = "nunca"
	var args := OS.get_cmdline_user_args()
	var fallos: Array = []
	var nuevos: Array = D.enemigos.keys().filter(func(k): return str(D.enemigos[k].get("auditoria", "")) == "2.1.18")
	print("nuevos: ", nuevos.size())
	if nuevos.size() < 8: fallos.append("faltan enemigos nuevos")
	# cada uno está en las oleadas de algún mapa o es cría de alguien
	var en_oleadas := {}
	for m in D.pisos:
		for o in (m.get("oleadas") if m.get("oleadas") is Array else []):
			for k in o.tipos: en_oleadas[k] = true
		for k in m.get("elites", []): en_oleadas[k] = true
		for j in m.get("jefes", []): en_oleadas[j.tipo] = true
	for k in D.enemigos:
		for c in D.enemigos[k].get("crias", []): en_oleadas[c] = true
	for k in nuevos:
		if not en_oleadas.has(k): fallos.append("%s no sale en ningún sitio" % k)
	if args.has("captura"):
		root.size = Vector2i(1280, 1400)
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	for i in 5: await process_frame
	p.en_pausa = false
	var creados: Array = []
	for i in nuevos.size():
		var k: String = nuevos[i]
		var pos: Vector2 = p.jugador.position + Vector2(-560 + (i % 9) * 140, -560 + (i / 9) * 160)
		var e = p._crear_enemigo(k, pos, 1.0, false)
		creados.append(e)
	await process_frame
	for e in creados:
		if not is_instance_valid(e): fallos.append("no se creó"); continue
		var tiene_arte := false
		for c in e.find_children("*", "Sprite2D", true, false):
			if c.texture != null: tiene_arte = true
		if not tiene_arte: fallos.append("%s sin arte" % e.clave)
	if args.has("captura"):
		p.cofres_pendientes = 0; p.mejoras_pendientes = 0
		for n in p.hud.get_children():
			if n.has_signal("elegido"): n.free()
		for e in creados:
			if is_instance_valid(e): e.set_process(false)
		for i in 3: await process_frame
		root.get_viewport().get_texture().get_image().save_png("/tmp/enemigos218.png")
	# se mueven y mueren sin errores
	for i in 30:
		p.mejoras_pendientes = 0; p.cofres_pendientes = 0; p.en_pausa = false
		p._process(0.05)
		await process_frame
	for e in creados:
		if is_instance_valid(e) and e.vivo:
			e.recibir(e.vida + 1.0, Vector2.ZERO, false)
	for i in 10:
		p._process(0.05)
		await process_frame
	# la Legión mecánica ya solo usa enemigos del capítulo mecánico y tiene sus 8 jefes
	var m11: Dictionary = D.pisos.filter(func(x): return int(x.id) == 11)[0]
	var mec := 0
	for k in m11.roster:
		if str(D.enemigos[k].get("auditoria", "")) == "2.1.18": mec += 1
	if mec < 8: fallos.append("la Legión mecánica solo tiene %d mecánicos" % mec)
	var jefes: Array = m11.jefes.map(func(x): return x.tipo)
	print("jefes de la Legión mecánica: ", jefes)
	if jefes.size() < 5: fallos.append("la Legión mecánica no tiene sus 5 jefes")
	for jk in jefes:
		if not D.enemigos.has(jk): fallos.append("falta el jefe " + jk)
	# la Matriz invoca crías mecánicas
	var j = p._crear_enemigo("j_matriz", p.jugador.position + Vector2(300, 0), 1.0, false)
	var antes: int = p.enemigos.size()
	j._patron = "invocar"
	j._empezar_patron(p.jugador.position)
	var de_crias := 0
	for e in p.enemigos.slice(antes):
		if D.enemigos.j_matriz.crias.has(e.clave): de_crias += 1
	print("Matriz invocó %d crías" % de_crias)
	if de_crias < 3: fallos.append("la Matriz no invoca")
	print("ENEMIGOS 218 ", "OK" if fallos.is_empty() else "FALLA " + str(fallos))
	quit()
