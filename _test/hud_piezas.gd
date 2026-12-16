extends SceneTree
## 2.1.2: el HUD por piezas sueltas. Comprueba que cada pieza es un bloque propio del editor,
## que con 25 reliquias, llaves y FPS ninguna pieza se monta sobre otra, y que mover una no mueve las demás.
## Uso: [xvfb-run] godot --path . --script res://_test/hud_piezas.gd -- [vertical|horizontal] [captura.png]
const PIEZAS := ["nivel", "estado", "reliquias", "fps", "datos", "monedas", "llaves"]

func _initialize() -> void:
	var args := Array(OS.get_cmdline_user_args())
	# tamaño de ventana: "vertical" (teléfono de pie) o "horizontal"
	await process_frame
	await process_frame
	var tam := Vector2i.ZERO
	if args.has("vertical"):
		tam = Vector2i(720, 1560)
		args.erase("vertical")
	elif args.has("horizontal"):
		tam = Vector2i(1560, 720)
		args.erase("horizontal")
	if tam != Vector2i.ZERO:
		root.size = tam
		for i in 3: await process_frame
	root.get_node("Opciones").v["cinematicas"] = "nunca"
	root.get_node("Opciones").v["mostrar_fps"] = true
	var escena: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(escena)
	await process_frame
	var p: Node = escena
	p.jugador.vida_max = 99999.0
	p.jugador.vida = 99999.0
	var n := 0
	for id in root.get_node("Datos").reliquias:
		p.reliquias[int(id)] = 1
		n += 1
		if n >= 25:
			break
	p.llaves = 1
	p.bajas = 540
	p.oro = 61
	for i in 30:
		await process_frame
	var hud: Node = p.hud
	var ok := true
	for k in PIEZAS:
		if not hud.bloques.has(k):
			print("FALTA bloque ", k); ok = false
	# ninguna pieza se pisa con otra
	var rects := {}
	for k in hud.bloques:
		if hud.bloques[k].visible:
			rects[k] = hud._rect_bloque(k)
	var ks := rects.keys()
	for i in ks.size():
		for j in range(i + 1, ks.size()):
			if (rects[ks[i]] as Rect2).grow(-2).intersects(rects[ks[j]].grow(-2)):
				print("SE PISAN ", ks[i], " y ", ks[j], " ", rects[ks[i]], " ", rects[ks[j]]); ok = false
	print("reliquias: ", hud._reliq_box.get_child_count(), " alto ", rects.get("reliquias", Rect2()).size.y)
	# mover una pieza no mueve las demás
	var antes := {}
	for k in PIEZAS:
		antes[k] = hud.bloques[k].position
	hud.perfil()["monedas"][1] = 0.5
	hud.aplicar_perfil()
	for k in PIEZAS:
		var movida: bool = hud.bloques[k].position != antes[k]
		if movida != (k == "monedas"):
			print("MAL al mover monedas: ", k); ok = false
	hud.perfil()["monedas"][1] = hud.POR_DEFECTO[hud.orientacion()]["monedas"][1]
	hud.aplicar_perfil()
	if args.size() > 0:
		for i in 5: await process_frame
		root.get_viewport().get_texture().get_image().save_png(args[0])
		hud.abrir_editor()
		for i in 10: await process_frame
		root.get_viewport().get_texture().get_image().save_png(args[0].replace(".png", "_editor.png"))
	print("HUD PIEZAS OK" if ok else "HUD PIEZAS FALLO")
	quit()
