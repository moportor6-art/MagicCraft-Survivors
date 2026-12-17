extends SceneTree
## 2.1.15: tienda automática sin pausa, eventos inteligentes y "recordar lo que sobra"
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	var O = root.get_node("Opciones")
	O.v["cinematicas"] = "nunca"
	var antes: Dictionary = O.v.duplicate()
	var fallos: Array = []
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	for i in 5: await process_frame
	# 1) tienda automática: quita la maldición primero y compra lo que conviene, sin pausa
	O.v["tienda_auto"] = "sin_pausa"
	p.ganar_maldicion()
	var mal0: int = 0
	for k in p.maldiciones: mal0 += int(p.maldiciones[k])
	p.en_pausa = false
	p.oro = 400
	var ev := Node.new()
	p.add_child(ev)
	p.abrir_tienda(ev)
	print("tienda: oro 400 -> ", p.oro, " maldiciones ", p.maldiciones.size(), " registro ", p.registro_auto)
	if p.en_pausa or p.tienda_abierta: fallos.append("la tienda pausó")
	var mal1: int = 0
	for k in p.maldiciones: mal1 += int(p.maldiciones[k])
	if mal1 != mal0 - 1: fallos.append("no quitó la maldición (%d -> %d)" % [mal0, mal1])
	if p.oro >= 400: fallos.append("no compró nada")
	for n in p.hud.get_children():
		if n.has_signal("cerrado"): fallos.append("abrió la pantalla de tienda")
	# sin oro no compra ni se rompe
	p.oro = 0
	var ev2 := Node.new()
	p.add_child(ev2)
	p.abrir_tienda(ev2)
	O.v["tienda_auto"] = "no"
	# 2) eventos inteligentes: el altar maldito no se acepta con poca vida, sí con mucha
	var Ev = load("res://scripts/juego/evento.gd")
	var e = Ev.new()
	e.partida = p
	e.tipo = "altar_maldito"
	e.position = p.pos_jugador()
	p.add_child(e)
	var m0: int = p.maldiciones.size()
	p.jugador.vida = p.jugador.vida_max * 0.3
	e.actualizar(0.1)
	var con_poca: int = p.maldiciones.size() - m0
	p.jugador.vida = p.jugador.vida_max
	e.actualizar(0.1)   # sigue dentro: no reintenta hasta salir
	e.position = p.pos_jugador() + Vector2(5000, 0)
	e.actualizar(0.1)   # sale
	e.position = p.pos_jugador()
	e.actualizar(0.1)   # vuelve a entrar con la vida llena
	var con_mucha: int = p.maldiciones.size() - m0
	print("altar maldito: con poca vida %d, después con vida llena %d" % [con_poca, con_mucha])
	if con_poca != 0: fallos.append("aceptó el altar maldito con poca vida")
	if con_mucha != 1: fallos.append("no aceptó el altar con vida llena tras salir y entrar")
	# "siempre": como el original
	O.v["eventos_auto"] = "siempre"
	var e2 = Ev.new()
	e2.partida = p
	e2.tipo = "altar_maldito"
	e2.position = p.pos_jugador()
	p.add_child(e2)
	p.jugador.vida = p.jugador.vida_max * 0.3
	var m1: int = p.maldiciones.size()
	e2.actualizar(0.1)
	if p.maldiciones.size() - m1 != 1: fallos.append("en modo siempre no aceptó")
	# 3) lo que sobra: con "guardar" se resuelve solo
	O.v["sobrante_auto"] = "guardar"
	p.pociones.append(p._pocion_al_azar())
	var caja := VBoxContainer.new()
	p.hud.add_child(caja)
	p.hud._bloque_sobrante(caja)
	print("sobrante resuelto: ", p.sobrante_resuelto)
	if not p.sobrante_resuelto: fallos.append("no guardó solo lo que sobra")
	for k in antes:
		O.v[k] = antes[k]
	print("AUTOMATICO ", "OK" if fallos.is_empty() else "FALLA " + str(fallos))
	quit()
