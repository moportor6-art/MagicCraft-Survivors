extends SceneTree
## 2.1.4: aguante de los jefes. Con un daño absurdo (100 veces su vida por segundo) un jefe del primer mundo en normal
## dura al menos ~15 s; con un daño normal muere al ritmo de siempre (el tope no lo vuelve inmortal).
func _initialize() -> void:
	await process_frame
	root.get_node("Opciones").v["cinematicas"] = "nunca"
	var ok := true
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	await process_frame
	# 2.1.27: los jefes duran al menos 45 s (antes 30): una build floja (1,2 % de su vida por segundo) no llega al tope
	for caso in [["jefe1", 100.0], ["j_gusano_jardin", 100.0], ["j_huevo", 100.0], ["j_trueno", 100.0], ["jefe1", 0.012], ["j_huevo", 0.012]]:
		var e = p._crear_enemigo(str(caso[0]), p.jugador.position + Vector2(2000, 0), 1.0, false)
		var dps: float = e.vida_max * float(caso[1])
		var t := 0.0
		var dt := 1.0 / 30.0
		while e.vivo and t < 300.0:
			e._reserva = minf(e._tope_dps * 3.0, e._reserva + e._tope_dps * dt)
			e._fuga = minf(e._tope_dps * 1.5, e._fuga + e._tope_dps * 0.5 * dt)
			e.recibir(dps * dt, Vector2.ZERO, false, false)
			t += dt
		print("JEFE %s, daño por segundo = %s x su vida: muere en %.1f s (vida %d)" % [caso[0], str(caso[1]), t, int(e.vida_max)])
		if float(caso[1]) > 1.0 and t < 14.0:
			ok = false
		if float(caso[1]) < 1.0 and (e.vivo or t > 1.0 / float(caso[1]) + 2.0):
			ok = false
		e.queue_free()
	print("AGUANTE JEFES ", "OK" if ok else "FALLA")
	quit()
