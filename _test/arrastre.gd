extends SceneTree
## 2.1.4: en Personajes se puede arrastrar la lista aunque el dedo empiece encima de un botón "Elegir",
## y soltar después de arrastrar no elige ese personaje. Un toque sin arrastrar sí pulsa el botón.
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	for p in D.personajes:
		D.progreso["pj_%d" % int(p.id)] = 1
	var antes: int = D.personaje_id
	var original: int = D.personaje_id
	var progreso_antes: Dictionary = D.progreso.duplicate(true)
	root.size = Vector2i(540, 1170)
	await process_frame
	var ui = load("res://scripts/ui/personajes.gd").new()
	root.add_child(ui)
	for i in 4: await process_frame
	var sc: ScrollContainer = ui.find_children("*", "ScrollContainer", true, false)[0]
	# un botón "Elegir" visible de una tarjeta que no es la elegida
	var boton: Button = null
	for b in ui.find_children("*", "Button", true, false):
		if b.text == "Elegir" and not b.disabled and sc.get_global_rect().has_point(b.get_global_rect().get_center()):
			boton = b
			break
	var pos: Vector2 = boton.get_global_rect().get_center()
	_raton(pos, true)
	for k in 12:
		_mover(pos + Vector2(0, -k * 25.0))
		await process_frame
	_raton(pos + Vector2(0, -275), false)
	for i in 3: await process_frame
	var bajo: int = sc.scroll_vertical
	var sigue: bool = D.personaje_id == antes
	print("ARRASTRE scroll=", bajo, " elegido sin cambiar=", sigue)
	# un toque normal (sin arrastrar) sí elige
	antes = D.personaje_id
	sc.get_node("Arrastre")._vel = Vector2.ZERO   # que acabe la inercia
	sc.scroll_vertical = 0
	for i in 3: await process_frame
	var b2: Button = null
	for b in ui.find_children("*", "Button", true, false):
		if b.text == "Elegir" and not b.disabled and not b.is_queued_for_deletion() and sc.get_global_rect().has_point(b.get_global_rect().get_center()):
			b2 = b
			break
	if b2 == null:
		print("ARRASTRE FALLA (sin botón)")
		quit()
		return
	var c2: Vector2 = b2.get_global_rect().get_center()
	_raton(c2, true)
	await process_frame
	_raton(c2, false)
	for i in 3: await process_frame
	var toca: bool = D.personaje_id != antes
	print("TOQUE elige=", toca)
	print("ARRASTRE ", "OK" if bajo > 150 and sigue and toca else "FALLA")
	# deja el progreso como estaba (la prueba no debe cambiar el personaje de las demás)
	D.personaje_id = original
	D.progreso = progreso_antes
	D.guardar_progreso()
	quit()

func _raton(p: Vector2, pulsado: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pulsado
	p = root.get_final_transform() * p   # de la pantalla escalada a la ventana
	e.position = p
	e.global_position = p
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if pulsado else 0
	Input.parse_input_event(e)

func _mover(p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	p = root.get_final_transform() * p
	e.position = p
	e.global_position = p
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	Input.parse_input_event(e)
