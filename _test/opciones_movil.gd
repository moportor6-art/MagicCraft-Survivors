extends SceneTree
## 2.1.2: la ventana de Opciones cabe en la pantalla del móvil (vertical y horizontal) en todas las pestañas.
## Uso: [xvfb-run] godot --path . --script res://_test/opciones_movil.gd -- [vertical|horizontal] [captura.png]
func _initialize() -> void:
	var args := Array(OS.get_cmdline_user_args())
	await process_frame
	await process_frame
	var ok := true
	for tam in ([Vector2i(720, 1560)] if args.has("vertical") else [Vector2i(1560, 720)] if args.has("horizontal") else [Vector2i(720, 1560), Vector2i(1560, 720), Vector2i(1280, 720)]):
		root.size = tam
		for i in 3: await process_frame
		var o: Control = load("res://scripts/ui/opciones_ui.gd").new()
		root.add_child(o)
		var vp := root.get_visible_rect().size
		var tabs: TabContainer = o.find_children("*", "TabContainer", true, false)[0]
		for t in tabs.get_tab_count():
			tabs.current_tab = t
			for i in 4: await process_frame
			var r: Rect2 = o._panel.get_global_rect()
			var minimo: Vector2 = o._panel.get_combined_minimum_size()
			var sc: ScrollContainer = tabs.get_current_tab_control()
			var cont: Control = sc.get_child(0)
			minimo.x = maxf(minimo.x, cont.get_combined_minimum_size().x + (r.size.x - sc.size.x))
			var dentro: bool = r.position.x >= 0 and r.end.x <= vp.x + 1 and r.position.y >= 0 and r.end.y <= vp.y + 1 and minimo.x <= r.size.x + 1
			print("%s %s: panel %s min %s %s" % [tam, tabs.get_tab_title(t), r, minimo, "OK" if dentro else "SE SALE"])
			ok = ok and dentro
			if t == 0 and args.size() > 0 and str(args[-1]).ends_with(".png"):
				root.get_viewport().get_texture().get_image().save_png(args[-1])
		o.queue_free()
		await process_frame
	print("OPCIONES MOVIL OK" if ok else "OPCIONES MOVIL FALLO")
	quit()
