extends SceneTree
## 1.1: reproduce todas las cinemáticas hasta el final tocando la pantalla, y prueba el botón Saltar.
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	var acabadas := 0
	for c in D.cinematicas:
		var v: Control = load("res://scripts/ui/cinematica.gd").new()
		v.datos = c
		var fin := [false]
		v.terminado.connect(func(): fin[0] = true)
		root.add_child(v)
		for f in 140: await process_frame   # entrada y título
		var n := 0
		while not fin[0] and n < 400:
			v._avanzar()
			n += 1
			for f in 3: await process_frame
		for f in 40: await process_frame
		if fin[0] and D.cine_visto(str(c.id)):
			acabadas += 1
		else:
			print("NO ACABA: ", c.id)
	# Saltar a mitad
	var s: Control = load("res://scripts/ui/cinematica.gd").new()
	s.datos = D.cinematica("final")
	var salto := [false]
	s.terminado.connect(func(): salto[0] = true)
	root.add_child(s)
	for f in 60: await process_frame
	s._saltar.pressed.emit()
	await create_timer(1.0).timeout
	print("cinematicas ", acabadas, "/", D.cinematicas.size(), " saltar ", salto[0])
	if acabadas == D.cinematicas.size() and salto[0]:
		print("OK")
	quit()
