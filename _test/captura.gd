extends SceneTree
## Capturas de pantalla de una partida con el bot. Uso:
## xvfb-run godot --rendering-driver opengl3 --resolution 1280x720 --script res://_test/captura.gd -- <seg> <salida.png> [mejoras]
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var seg := float(args[0]) if args.size() > 0 else 60.0
	var salida := args[1] if args.size() > 1 else "/tmp/cap.png"
	var escena: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(escena)
	await process_frame
	var p: Node = escena
	p.jugador.vida_max = 99999.0
	p.jugador.vida = 99999.0
	var dt := 1.0 / 30.0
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
