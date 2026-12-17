extends SceneTree
## 2.1.14: sacudida por trauma y pausa de impacto (skill game-feel): vuelven siempre a reposo
func _initialize() -> void:
	await process_frame
	root.get_node("Opciones").v["cinematicas"] = "nunca"
	var p = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	for i in 5: await process_frame
	var fallos: Array = []
	# dos golpes a 30 ms: el segundo no puede acortar la pausa ni dejar la velocidad mal
	p.pausa_impacto(0.12)
	if not is_equal_approx(Engine.time_scale, 0.05): fallos.append("no frena")
	OS.delay_msec(30)
	p.pausa_impacto(0.05)
	var t0 := Time.get_ticks_msec()
	while Engine.time_scale < 1.0 and Time.get_ticks_msec() - t0 < 1000:
		await process_frame
	var dur := Time.get_ticks_msec() - t0
	print("pausa terminó a los %d ms (más los 30 de antes)" % dur)
	if not is_equal_approx(Engine.time_scale, 1.0): fallos.append("la velocidad no vuelve a 1")
	if dur > 400: fallos.append("dura demasiado")
	# tope de 0.15 s aunque pidan más
	p.pausa_impacto(5.0)
	t0 = Time.get_ticks_msec()
	while Engine.time_scale < 1.0 and Time.get_ticks_msec() - t0 < 2000:
		await process_frame
	if Time.get_ticks_msec() - t0 > 450: fallos.append("sin tope de duración")
	# desactivada en opciones
	root.get_node("Opciones").v["pausa_impacto"] = false
	p.pausa_impacto(0.12)
	if Engine.time_scale < 1.0: fallos.append("frena con la opción apagada")
	root.get_node("Opciones").v["pausa_impacto"] = true
	# sacudida: suma, se va sola en tiempo real aunque el juego esté frenado
	p.hud.sacudir(10.0)
	p.hud.sacudir(10.0)
	if p.hud._trauma > 1.0: fallos.append("trauma pasa de 1")
	p.pausa_impacto(0.15)
	t0 = Time.get_ticks_msec()
	var se_movio := false
	while p.hud._trauma > 0.0 and Time.get_ticks_msec() - t0 < 3000:
		await process_frame
		if p.camara.offset != Vector2.ZERO: se_movio = true
	await process_frame
	print("sacudida terminó a los %d ms, cámara %s" % [Time.get_ticks_msec() - t0, p.camara.offset])
	if not se_movio: fallos.append("la cámara no se movió")
	if p.camara.offset != Vector2.ZERO: fallos.append("la cámara no vuelve al centro")
	# salir de la partida a media pausa deja la velocidad bien
	p.pausa_impacto(0.15)
	p.queue_free()
	await process_frame
	await process_frame
	if not is_equal_approx(Engine.time_scale, 1.0): fallos.append("salir a media pausa deja el juego frenado")
	print("SENSACION ", "OK" if fallos.is_empty() else "FALLA " + str(fallos))
	quit()
