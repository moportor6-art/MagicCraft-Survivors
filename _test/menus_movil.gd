extends SceneTree
## 2.1.6: ningún menú se sale de la pantalla del móvil (ni en horizontal ni en PC), con el personaje de nombre más largo.
## Revisa el menú principal, la elección de mapa y todas las pantallas que se abren desde ahí, más el HUD de pausa.
## Uso: godot --headless --path . --script res://_test/menus_movil.gd
var malos: Array = []

func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	root.get_node("Opciones").v["cinematicas"] = "nunca"
	root.get_node("Opciones").v["buscar_al_iniciar"] = false
	# el personaje con el nombre más largo, desbloqueado
	var largo: Dictionary = {}
	for p in D.personajes:
		if largo.is_empty() or str(p.nombre).length() > str(largo.nombre).length():
			largo = p
	D.progreso["pj_%d" % int(largo.id)] = 1
	var pj_antes: int = D.personaje_id
	D.personaje_id = int(largo.id)
	D.progreso.diamantes = maxi(int(D.progreso.diamantes), 123456)
	for tam in [Vector2i(720, 1560), Vector2i(1560, 720), Vector2i(1280, 720)]:
		root.size = tam
		for i in 3: await process_frame
		var menu: Node = load("res://escenas/menu.tscn").instantiate()
		root.add_child(menu)
		for i in 4: await process_frame
		_revisar(menu, "menú", tam)
		for ruta in ["seleccion", "personajes", "aspectos", "grimorio", "historia", "chica", "laboratorio", "opciones_ui"]:
			var pant: Control = load("res://scripts/ui/%s.gd" % ruta).new()
			menu.add_child(pant)
			for i in 4: await process_frame
			_revisar(pant, ruta, tam)
			# pestañas (si las hay)
			for tc in pant.find_children("*", "TabContainer", true, false):
				for t in tc.get_tab_count():
					tc.current_tab = t
					for i in 3: await process_frame
					_revisar(pant, "%s/%s" % [ruta, tc.get_tab_title(t)], tam)
			pant.queue_free()
			await process_frame
		menu.queue_free()
		await process_frame
		# pantallas de la partida: subir de nivel, tienda, varitas, pausa y HUD
		var pt: Node = load("res://escenas/partida.tscn").instantiate()
		root.add_child(pt)
		for i in 6: await process_frame
		_revisar(pt.hud, "hud", tam)
		for paso in ["mejora", "tienda", "varitas", "pausa", "editor_hud"]:
			var antes_n: int = pt.hud.get_child_count() + pt.get_child_count()
			match paso:
				"mejora": pt._abrir_mejora()
				"tienda": pt.abrir_tienda(null, false)
				"varitas": pt.hud.abrir_editor_varitas()
				"pausa": pt.hud._abrir_pausa()
				"editor_hud": pt.hud.abrir_editor()
			for i in 5: await process_frame
			_revisar(pt.hud, "partida/" + paso, tam)
			_revisar(pt, "partida/" + paso, tam)
			# cerrar lo que se abrió
			for n in pt.hud.get_children():
				if n is Control and n.has_signal("cerrado"):
					n.queue_free()
			for n in pt.hud.get_children():
				if n is Control and (n.has_signal("elegido") or str(n.name).begins_with("Pausa")):
					n.queue_free()
			pt.en_pausa = false
			get_root().get_tree().paused = false
			for i in 3: await process_frame
		pt.queue_free()
		await process_frame
	D.personaje_id = pj_antes
	for m in malos:
		print("SE SALE ", m)
	print("MENUS MOVIL ", "OK" if malos.is_empty() else "FALLA (%d)" % malos.size())
	quit()

func _revisar(raiz: Node, nombre: String, tam: Vector2i) -> void:
	var vp := root.get_visible_rect().size
	var vistos := {}
	for c in raiz.find_children("*", "Control", true, false):
		var ctl := c as Control
		if not ctl.is_visible_in_tree() or ctl.size.x <= 0:
			continue
		# lo que está dentro de una lista con scroll horizontal puede ser más ancho
		var p := ctl.get_parent()
		var en_scroll_h := false
		while p and p != raiz:
			if p is ScrollContainer and (p as ScrollContainer).horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
				en_scroll_h = true
			p = p.get_parent()
		if en_scroll_h:
			continue
		var r := ctl.get_global_rect()
		if r.end.x > vp.x + 2.0 or r.position.x < -2.0:
			var txt := ""
			if "text" in ctl:
				txt = str(ctl.text).substr(0, 50)
			var clave := "%s %s %s" % [nombre, ctl.get_class(), txt]
			if vistos.has(clave):
				continue
			vistos[clave] = true
			malos.append("[%dx%d] %s: %s «%s» x %d..%d" % [tam.x, tam.y, nombre, ctl.get_class(), txt, int(r.position.x), int(r.end.x)])
