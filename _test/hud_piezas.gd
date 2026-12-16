extends SceneTree
## 2.1.2: el HUD por piezas sueltas. Comprueba que cada pieza es un bloque propio del editor,
## que con 25 reliquias, llaves y FPS ninguna pieza se monta sobre otra, y que mover una no mueve las demás.
## Uso: [xvfb-run] godot --path . --script res://_test/hud_piezas.gd -- [vertical|horizontal] [captura.png]
const PIEZAS := ["nivel", "estado", "reliquias", "fps", "datos", "monedas", "llaves", "varitas", "varita2", "varita3"]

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
	# 2.1.3: tres varitas, cada una en su bloque (la más ancha que se encuentre, para el peor caso)
	var ids: Array = root.get_node("Datos").varitas.keys()
	var dv: Dictionary = root.get_node("Datos").varitas
	# varitas de 8 ranuras (las de 13 no caben junto a nada en un móvil de pie; para eso está el editor)
	ids = ids.filter(func(x): return (dv[x].get("ranuras", []) as Array).size() <= 8)
	ids.sort_custom(func(a, b): return (dv[a].get("ranuras", []) as Array).size() > (dv[b].get("ranuras", []) as Array).size())
	print("varita más ancha: ", ids[0], " ranuras ", (dv[ids[0]].get("ranuras", []) as Array).size())
	var iv := 0
	while p.varitas.size() < 3:
		p.varitas.append(load("res://scripts/juego/varita.gd").new(int(ids[iv])))
		iv += 1
	p._recalcular_reliquias()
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
	for k in ["varitas", "varita2", "varita3"]:
		if not hud.bloques[k].visible or hud._cajas_varita[["varitas", "varita2", "varita3"].find(k)].get_child_count() != 1:
			print("MAL varita en ", k); ok = false
	hud.perfil()["monedas"][1] = 0.5
	hud.aplicar_perfil()
	for k in PIEZAS:
		var movida: bool = hud.bloques[k].position != antes[k]
		if movida != (k == "monedas"):
			print("MAL al mover monedas: ", k); ok = false
	hud.perfil()["monedas"][1] = hud.POR_DEFECTO[hud.orientacion()]["monedas"][1]
	hud.perfil()["varita2"][0] = 0.2
	hud.aplicar_perfil()
	for k in PIEZAS:
		if (hud.bloques[k].position != antes[k]) != (k == "varita2"):
			print("MAL al mover la varita 2: ", k); ok = false
	hud.perfil()["varita2"][0] = hud.POR_DEFECTO[hud.orientacion()]["varita2"][0]
	hud.aplicar_perfil()
	if args.size() > 0:
		for i in 5: await process_frame
		root.get_viewport().get_texture().get_image().save_png(args[0])
		hud.abrir_editor()
		for i in 10: await process_frame
		root.get_viewport().get_texture().get_image().save_png(args[0].replace(".png", "_editor.png"))
	print("HUD PIEZAS OK" if ok else "HUD PIEZAS FALLO")
	quit()
