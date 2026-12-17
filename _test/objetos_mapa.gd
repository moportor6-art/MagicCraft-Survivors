extends SceneTree
## 2.1.16: objetos de mapa del original: convertidora, todo en uno, cofre con pinchos, espantapájaros, NPC encerrados
## y las trampas nuevas (reloj de pinchos, columnas y pozo inverso).
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	root.get_node("Opciones").v["cinematicas"] = "nunca"
	var fallos: Array = []
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	for i in 5: await process_frame
	p.en_pausa = false
	p.jugador.vida_max = 500.0
	p.jugador.vida = 500.0
	var Ev = load("res://scripts/juego/evento.gd")
	var crear := func(tipo: String, npc: Dictionary = {}) -> Node:
		var e = Ev.new()
		e.partida = p
		e.tipo = tipo
		e.npc = npc
		e.position = p.pos_jugador()
		p.add_child(e)
		return e
	# convertidora: la primera gratis, la segunda cuesta 20 PS
	var rel := 0
	for r in D.reliquias:
		if int(D.reliquias[r].get("rareza", 0)) > 0 and not bool(D.reliquias[r].get("personaje", false)):
			rel = r; break
	p.ganar_reliquia(rel)
	var c = crear.call("convertidora")
	c.actualizar(0.1)
	var cambio: bool = not p.reliquias.has(rel)
	c.position += Vector2(5000, 0); c.actualizar(0.1); c.position = p.pos_jugador()
	var v0: float = p.jugador.vida
	c.actualizar(0.1)
	print("convertidora: cambió %s · vida %.0f -> %.0f" % [cambio, v0, p.jugador.vida])
	if not cambio: fallos.append("la convertidora no cambió la reliquia")
	if v0 - p.jugador.vida < 19.0: fallos.append("la segunda conversión no costó 20 PS")
	# todo en uno: 3 de nivel 1 -> 1 de nivel 2
	p.bolsa.clear()
	var unos: Array = []
	for k in D.hechizos:
		if int(D.hechizos[k].level) == 1 and str(D.hechizos[k].get("comportamiento", "")) != "material":
			unos.append(k)
		if unos.size() == 3: break
	p.bolsa.append_array(unos)
	crear.call("todo_en_uno").actualizar(0.1)
	print("todo en uno: bolsa ", p.bolsa, " niveles ", p.bolsa.map(func(x): return D.hechizos[x].level))
	if p.bolsa.size() != 1 or int(D.hechizos[p.bolsa[0]].level) != 2: fallos.append("todo en uno mal")
	# cofre con pinchos: un hechizo nuevo
	var antes: int = p.bolsa.size()
	var huecos := 0
	for v in p.varitas: huecos += v.huecos()
	crear.call("cofre_pinchos").actualizar(0.1)
	var huecos2 := 0
	for v in p.varitas: huecos2 += v.huecos()
	if p.bolsa.size() == antes and huecos2 == huecos: fallos.append("el cofre con pinchos no dio hechizo")
	# espantapájaros: enciende el medidor; con la investigación se apaga
	while D.progreso.lab.has(211): D.progreso.lab.erase(211)
	while D.progreso.lab.has(211.0): D.progreso.lab.erase(211.0)
	var lab0: Array = D.progreso.lab.duplicate()
	var es = crear.call("espantapajaros")
	es.actualizar(0.1)
	if not p.medidor_dps: fallos.append("el espantapájaros no encendió el medidor")
	for i in 6:
		p.dano_total += 100.0
		p.tiempo += 0.5
		p._medir_dps()
	print("medidor: ", p.texto_dps().replace("\n", " | "))
	if p.texto_dps() == "": fallos.append("el medidor no muestra nada")
	es.position += Vector2(5000, 0); es.actualizar(0.1); es.position = p.pos_jugador(); es.actualizar(0.1)
	if not p.medidor_dps: fallos.append("sin investigación no se puede apagar (debería seguir encendido)")
	D.progreso.lab.append(211)
	es.position += Vector2(5000, 0); es.actualizar(0.1); es.position = p.pos_jugador(); es.actualizar(0.1)
	if p.medidor_dps: fallos.append("con la investigación debería apagarse")
	D.progreso.lab = lab0
	# NPC encerrada: quedarse dentro 3 s
	var oro0: int = p.oro
	var n = crear.call("npc_encerrado", {"id": 501, "nombre": "Grey", "regalo": "oro"})
	for i in 35:
		n.actualizar(0.1)
	print("Grey liberada: oro %d -> %d" % [oro0, p.oro])
	if p.oro - oro0 != 60: fallos.append("la NPC encerrada no dio su regalo dos veces")
	# trampas nuevas
	var Tr = load("res://scripts/juego/trampa.gd")
	for tipo in ["reloj", "columnas", "pozo_inverso"]:
		var t = Tr.new()
		t.partida = p
		t.tipo = tipo
		t.position = p.jugador.position + Vector2(10, 0)
		p.add_child(t)
		await process_frame
		for i in 40:
			t.actualizar(0.1)
	print("pozo inverso: ", p.mov_invertido)
	if p.mov_invertido <= 0.0: fallos.append("el pozo inverso no invierte")
	print("OBJETOS MAPA ", "OK" if fallos.is_empty() else "FALLA " + str(fallos))
	quit()
