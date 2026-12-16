extends SceneTree
## Capturas de pantalla de una partida con el bot. Uso:
## xvfb-run godot --rendering-driver opengl3 --resolution 1280x720 --script res://_test/captura.gd -- <seg> <salida.png> [mejoras]
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var seg := float(args[0]) if args.size() > 0 else 60.0
	var salida := args[1] if args.size() > 1 else "/tmp/cap.png"
	await process_frame
	for a in args:
		if a == "clasico":
			root.get_node("Datos").clasico = true
		if a == "mundo":
			root.get_node("Datos").mundo = true
		if a == "sinfin":
			root.get_node("Datos").sin_fin = true
		if a.begins_with("modo="):
			root.get_node("Datos").modo = a.substr(5)
		if a.begins_with("pj="):
			root.get_node("Datos").personaje_id = int(a.substr(3))
		if a.begins_with("mapa="):
			root.get_node("Datos").mapa_id = int(a.substr(5))
		if a.begins_with("jefe="):
			root.get_node("Datos").set_meta("jefe_prueba", a.substr(5))
	# 1.1: captura de una cinemática: cine=<id> (seg = segundos que corre antes de la foto; toques = líneas que avanza)
	var opc: Node = root.get_node("Opciones")
	opc.v["cinematicas"] = "siempre" if Array(args).any(func(x): return str(x).begins_with("cine=")) else "nunca"
	for a in args:
		if a.begins_with("cine="):
			var cv: Control = load("res://scripts/ui/cinematica.gd").new()
			cv.datos = root.get_node("Datos").cinematica(a.substr(5))
			root.add_child(cv)
			var t0 := Time.get_ticks_msec()
			while Time.get_ticks_msec() - t0 < seg * 1000.0:
				await process_frame
			for b in args:
				if b.begins_with("toques="):
					for k in int(b.substr(7)):
						cv._avanzar(); cv._avanzar()
						for f in 30: await process_frame
			root.get_viewport().get_texture().get_image().save_png(salida)
			quit()
			return
	for pant in ["personajes", "grimorio", "chica", "historia"]:
		if args.has(pant):
			var mm: Node = load("res://escenas/menu.tscn").instantiate()
			root.add_child(mm)
			await process_frame
			var x: Control = load("res://scripts/ui/%s.gd" % pant).new()
			mm.add_child(x)
			if pant == "grimorio":
				x._cat = "enemigos"
				x._refrescar()
			if pant == "historia":
				x._abrir(root.get_node("Datos").historia[0].escenas)
			for i in 6:
				await process_frame
			root.get_viewport().get_texture().get_image().save_png(salida)
			quit()
			return
	if args.has("seleccion"):
		var m: Node = load("res://escenas/menu.tscn").instantiate()
		root.add_child(m)
		await process_frame
		m.add_child(load("res://scripts/ui/seleccion.gd").new())
		for i in 6:
			await process_frame
		root.get_viewport().get_texture().get_image().save_png(salida)
		quit()
		return
	var escena: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(escena)
	await process_frame
	var p: Node = escena
	p.jugador.vida_max = 99999.0
	p.jugador.vida = 99999.0
	var dt := 1.0 / 30.0
	if root.get_node("Datos").has_meta("jefe_prueba"):
		var jb = p._crear_enemigo(str(root.get_node("Datos").get_meta("jefe_prueba")), p.jugador.position + Vector2(260, -60), 50.0, false)
		p.hud.jefe(jb)
	while p.tiempo < seg:
		var a: float = p.tiempo * 0.35
		p.entrada_tactil = Vector2(cos(a), sin(a)) * 0.6
		if p.en_pausa and not args.has("mejoras"):
			for c in p.hud.get_children():
				if c.has_signal("elegido"):
					var o: Array = c.opciones
					var el: Dictionary = o[0]
					for x in o:
						if x.tipo == "hechizo" or x.tipo == "varita":
							el = x
					c.elegido.emit(el)
					break
		elif p.en_pausa:
			break
		p._process(dt)
		if int(p.tiempo * 30) % 90 == 0:
			await process_frame
	if args.has("visitante"):
		var ev = load("res://scripts/juego/evento.gd").new()
		ev.partida = p
		ev.tipo = "visitante"
		ev.npc = root.get_node("Datos").npcs[2]
		ev.position = p.jugador.position + Vector2(200, 0)
		p._capa_deco.add_child(ev)
		p.eventos.append(ev)
	if args.has("ceguera"):
		p.ganar_maldicion(22)
		p.ganar_maldicion(4)
	if args.has("pociones"):
		for i in [1, 13, 29]:
			p.dar_pocion(i)
		p.jugador.vida_max = 80.0
		p.jugador.vida = 50.0
		p.jugador.escudo = 20.0
		for i in 20: await process_frame
	if args.has("tienda"):
		p.oro = 90
		p.bolsa.append_array([10011, 10141])
		p.abrir_tienda(null)
		for i in 6: await process_frame
	if args.has("varitas"):
		p.bolsa.append_array([10021, 30061, 10141])
		var w = load("res://scripts/juego/varita.gd").new(1028)
		p.varitas.append(w)
		p._recalcular_reliquias()
		p.hud.abrir_editor_varitas()
		await process_frame
		var ed = p.hud.get_child(p.hud.get_child_count() - 1)
		ed._tocar({"t": "b", "v": -1, "i": 0}, 10021, false)
	if args.has("editor"):
		p.hud.abrir_editor()
	if args.has("fps"):
		root.get_node("Opciones").v["mostrar_fps"] = true
	for i in 20:
		await process_frame
	root.get_viewport().get_texture().get_image().save_png(salida)
	print("captura ", salida, " tiempo ", p.tiempo)
	quit()
