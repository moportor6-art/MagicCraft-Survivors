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
	for i in 40: await process_frame
	var abierta := false
	for n in p.hud.get_children():
		if n.has_signal("elegido") and not n.is_queued_for_deletion():
			abierta = true
	print("pantalla de nivel cerrada sola: ", not abierta, " en_pausa=", p.en_pausa)
	ok = ok and not abierta and not p.en_pausa
	O.v["auto_mejoras"] = false
	D.personaje_id = pj0
	print("AUTO MEJORAS ", "OK" if ok else "FALLA")
	quit()
