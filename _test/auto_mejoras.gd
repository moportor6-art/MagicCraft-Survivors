extends SceneTree
## 2.1.12: mejoras automáticas según el personaje.
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	var O = root.get_node("Opciones")
	O.v["cinematicas"] = "nunca"
	var ok := true
	var AM = load("res://scripts/juego/auto_mejoras.gd")
	var pj0: int = D.personaje_id
	D.personaje_id = 1
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	for i in 5: await process_frame
	# 1) subir de nivel la Bala mágica que ya llevas gana a una reliquia común y a curarse con la vida llena
	var ops := [{"tipo": "reliquia", "id": D.reliquias.keys()[0]}, {"tipo": "hechizo", "id": 10012}, {"tipo": "curar"}]
	var e1: Dictionary = AM.elegir(p, ops)
	print("inicial: ", e1)
	ok = ok and e1.tipo == "hechizo" and int(e1.id) == 10012
	# 2) con poca vida, curarse
	p.jugador.vida = p.jugador.vida_max * 0.2
	var e2: Dictionary = AM.elegir(p, [{"tipo": "reliquia", "id": D.reliquias.keys()[0]}, {"tipo": "curar"}])
	print("poca vida: ", e2)
	ok = ok and e2.tipo == "curar"
	p.jugador.vida = p.jugador.vida_max
	# 3) el invocador prefiere una invocación nueva a un proyectil nuevo
	D.personaje_id = 3
	var e3: Dictionary = AM.elegir(p, [{"tipo": "hechizo", "id": 10131}, {"tipo": "hechizo", "id": 20021}])
	print("invocador: ", e3)
	ok = ok and int(e3.id) == 20021
	# 4) la Segadora prefiere el cristal de llama
	D.personaje_id = 8
	var e4: Dictionary = AM.elegir(p, [{"tipo": "hechizo", "id": 31061}, {"tipo": "hechizo", "id": 31111}])
	print("segadora: ", e4)
	ok = ok and int(e4.id) == 31111
	# 5) con la opción activa, la pantalla de nivel elige sola
	D.personaje_id = 1
	O.v["auto_mejoras"] = true
	O.v["auto_mejoras_espera"] = 0.2
	var nivel_antes: int = p.mejoras_pendientes
	p.mejoras_pendientes = 1
	p._abrir_mejora()
	var pant: Node = null
	for n in p.hud.get_children():
		if n.has_signal("elegido"): pant = n
	var hubo := pant != null
	await create_timer(0.8).timeout
	await process_frame
	await process_frame
	var abierta := is_instance_valid(pant) and not pant.is_queued_for_deletion()
	print("pantalla de nivel cerrada sola: ", not abierta)
	ok = ok and hubo and not abierta
	# cerrar lo que se haya abierto mientras tanto (la partida sigue y se puede subir de nivel)
	for n in p.hud.get_children():
		if n.has_signal("elegido"): n.free()
	p.en_pausa = false
	# 6) 2.1.15: sin pausa: no se abre ninguna pantalla, la partida no se para y queda en el registro
	O.v["auto_mejoras_modo"] = "sin_pausa"
	var reg0: int = p.registro_auto.size()
	p.mejoras_pendientes = 3
	p.cofres_pendientes = 1
	var pausada := false
	var pantalla := false
	for i in 12:
		p._process(0.016)
		if p.en_pausa: pausada = true
		for n in p.hud.get_children():
			if n.has_signal("elegido"): pantalla = true
		await process_frame
	print("sin pausa: elegidas ", p.registro_auto.size() - reg0, " ", p.registro_auto, " pausada=", pausada, " pantalla=", pantalla)
	ok = ok and p.registro_auto.size() - reg0 >= 4 and not pausada and not pantalla
	O.v["auto_mejoras_modo"] = "pausa"
	O.v["auto_mejoras"] = false
	D.personaje_id = pj0
	print("AUTO MEJORAS ", "OK" if ok else "FALLA")
	quit()
