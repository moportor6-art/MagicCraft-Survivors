extends SceneTree
## 1.0: Mundo completo. Pasa de piso, guarda y carga a mitad, y vence el final (y el jefe secreto en Pesadilla).
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	D.mundo = true
	D.modo = "pesadilla"
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	await process_frame
	p.jugador.vida_max = 99999.0
	for i in 8:
		p._siguiente_piso()
		for k in 30:
			p._process(1.0 / 30.0)
		await process_frame
	print("piso=", D.mapa_id, " tema=", p.mapa.get("tema"), " nombre=", p.mapa.get("nombre"))
	for k in 600:
		if p.en_pausa:
			for c in p.hud.get_children():
				if is_instance_valid(c) and not c.is_queued_for_deletion() and c.has_signal("elegido"):
					c.elegido.emit(c.opciones[0]); break
		p.jugador.vida = p.jugador.vida_max
		p._process(1.0 / 30.0)
		if k % 10 == 0: await process_frame
	var tp: float = p.tiempo_piso
	p.guardar_estado()
	var dd: Dictionary = JSON.parse_string(FileAccess.open(D.ruta_partida(), FileAccess.READ).get_as_text())
	p.queue_free()
	await process_frame
	D.mundo = dd.get("mundo") is Dictionary and not (dd.mundo as Dictionary).is_empty()
	D.mapa_id = int(dd.mapa)
	D.partida_a_cargar = dd
	var q: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(q)
	await process_frame
	print("cargado piso=", D.mapa_id, " igual=", absf(q.tiempo_piso - tp) < 0.5, " tema=", q.mapa.get("tema"))
	q.jugador.vida_max = 99999.0
	q._siguiente_piso()
	q._victoria()   # piso 10 superado -> jefe final
	print("final=", q.en_final, " jefe=", q._final_jefe.clave, " vida=", int(q._final_jefe.vida_max))
	q._final_jefe._tope_dps = 0.0   # 2.1.4: sin el aguante de jefe para probar el flujo de un golpe
	q._final_jefe.recibir(1e9, Vector2.ZERO, false)
	for k in 40:
		_elegir(q)
		q._process(1.0 / 30.0)
		await process_frame
	print("secreto=", q._secreto.clave if q._secreto else "-", " vida=", int(q._secreto.vida_max) if q._secreto else 0)
	q._secreto._tope_dps = 0.0
	q._secreto.recibir(1e9, Vector2.ZERO, false)
	for k in 40:
		_elegir(q)
		q._process(1.0 / 30.0)
		await process_frame
	print("terminada=", q.terminada, " resumen=", q.resumen_meta.get("nuevos", []).slice(0, 1))
	if q.terminada and str(q.resumen_meta).contains("Mundo completo") and D.mapa_id == 10:
		print("OK")
	quit()

func _elegir(p: Node) -> void:
	if not p.en_pausa:
		return
	for c in p.hud.get_children():
		if not is_instance_valid(c) or c.is_queued_for_deletion(): continue
		if c.has_signal("cerrado"):
			c.cerrado.emit(); c.queue_free(); return
		if c.has_signal("elegido"):
			c.elegido.emit(c.opciones[0]); return
