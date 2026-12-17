extends SceneTree
## 2.1.18.2: el botón de actualizar del menú pasa por buscar → descargar → reiniciar con un solo botón.
func _initialize() -> void:
	await process_frame
	root.get_node("Opciones").v["buscar_al_iniciar"] = false
	root.get_node("Opciones").v["cinematicas"] = "nunca"
	var m: Control = load("res://escenas/menu.tscn").instantiate()
	root.add_child(m)
	for i in 3: await process_frame
	var C = root.get_node("Datos").capas
	var fallos: Array = []
	var b: Button = m.bt_actualizar
	if b == null or not b.visible: fallos.append("no hay botón")
	print("inicial: ", b.text)
	C.resultado.emit("al_dia")
	if m.act_estado != "al_dia" or not b.text.begins_with("Al día"): fallos.append("al día: " + b.text)
	C.manifiesto = {"version": "9.9.9"}
	C.tam_plan = 2048
	C.resultado.emit("disponible")
	print("disponible: ", b.text)
	if m.act_estado != "disponible" or not "9.9.9" in b.text: fallos.append("disponible: " + b.text)
	m.act_estado = "descargando"
	C.progreso.emit(50, 200)
	print("progreso: ", b.text)
	if b.text != "Descargando 25 %": fallos.append("progreso: " + b.text)
	C.resultado.emit("listo_reinicio")
	print("listo: ", b.text)
	if m.act_estado != "listo_reinicio": fallos.append("listo: " + b.text)
	C.resultado.emit("error")
	if not "reintentar" in b.text: fallos.append("error: " + b.text)
	m.queue_free()
	await process_frame
	C.resultado.emit("al_dia")  # ya sin menú: no debe fallar
	print("FALLOS: %s" % [fallos])
	if fallos.is_empty(): print("MENU ACTUALIZAR OK")
	quit()
