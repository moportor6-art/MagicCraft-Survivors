extends SceneTree
## 2.1.16: objetos rompibles del original: qué se rompe, premios con las probabilidades del original y que suelten su recurso
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	root.get_node("Opciones").v["cinematicas"] = "nunca"
	var R = load("res://scripts/juego/rompibles.gd")
	var fallos: Array = []
	var casos := {"T0_D1_1": "D1", "d1_2": "D1", "d4_fruit": "D4", "d4_1": "D4", "T6_D3_1_Full": "D3", "T12_D2_1": "D2",
		"T0_D2_H1": "", "T8_Ornament_1": "", "thick": "", "d2_h11": "", "T11_SO1_1": "", "T11_D1_1_H": ""}
	for n in casos:
		if R.clase_de(n) != casos[n]: fallos.append("%s -> %s (esperado %s)" % [n, R.clase_de(n), casos[n]])
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	for i in 5: await process_frame
	var rr = p.rompibles
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	# cajas del bosque: 15 % de 1 moneda
	var n_oro := 0
	for i in 20000:
		var pr: Dictionary = rr.premio("D1", "T3", rng)
		if pr.get("tipo", "") == "oro": n_oro += 1
	var pct := n_oro / 200.0
	print("cajas del bosque con moneda: %.1f %%" % pct)
	if absf(pct - 15.0) > 1.0: fallos.append("cajas del bosque: %.1f %%" % pct)
	# cripta con Caja fuerte investigada: ~3 % de hierro (monedas, llave o salud) + 15 % de moneda
	var lab_antes: Array = D.progreso.lab.duplicate()
	if not D.progreso.lab.has(121): D.progreso.lab.append(121)
	var hierro := 0
	var tipos := {}
	for i in 20000:
		var pr: Dictionary = rr.premio("D1", "T0", rng)
		if pr.get("hierro", false):
			hierro += 1
			tipos[pr.tipo] = int(tipos.get(pr.tipo, 0)) + 1
	print("cripta: hierro %.1f %% %s" % [hierro / 200.0, tipos])
	if absf(hierro / 200.0 - 3.0) > 0.6 or tipos.size() != 3: fallos.append("cajas de hierro mal")
	D.progreso.lab = lab_antes
	# vasijas y demás: nada
	for i in 200:
		if not rr.premio("D2", "T0", rng).is_empty(): fallos.append("una vasija dio premio"); break
	# romper una caja con premio y ver que suelta la moneda
	var s := Sprite2D.new()
	s.texture = D.tex("res://assets/mapa/deco/d1_1.png")
	s.position = p.jugador.position + Vector2(300, 0)
	p.add_child(s)
	var k := Vector2i(floori(s.position.x / 1024.0), floori(s.position.y / 1024.0))
	rr.registrar(k, 999, s, "D1", {"tipo": "oro", "valor": 1.0})
	var botin0: int = p.botin.size()
	var dio1: bool = rr.golpear(s.position + Vector2(0, -20), 10.0, 10.0)
	var dio2: bool = rr.golpear(s.position + Vector2(0, -20), 10.0, 100.0)
	var monedas := 0
	for b in p.botin.slice(botin0):
		if b.tipo == "oro": monedas += 1
	print("golpes: %s %s · rotos %d · monedas soltadas %d" % [dio1, dio2, rr.rotos_total, monedas])
	if not dio1 or not dio2 or rr.rotos_total != 1 or monedas != 1: fallos.append("romper y soltar mal")
	if rr.golpear(s.position, 10.0, 100.0): fallos.append("se pudo golpear lo ya roto")
	# llave y salud se recogen
	var ll0: int = p.llaves
	p._soltar("llave", p.jugador.position, 1.0)
	p.jugador.vida = p.jugador.vida_max * 0.5
	var v0: float = p.jugador.vida
	p._soltar("salud", p.jugador.position, 10.0)
	for i in 40:
		p.en_pausa = false
		p.mejoras_pendientes = 0
		p.cofres_pendientes = 0
		p._process(0.05)
		await process_frame
	print("llaves %d -> %d · vida %.0f -> %.0f" % [ll0, p.llaves, v0, p.jugador.vida])
	if p.llaves != ll0 + 1: fallos.append("no se recogió la llave")
	if p.jugador.vida < v0 + 9.0: fallos.append("no curó la salud")
	# 2.1.17: los rayos (segmento) también golpean y rompen
	var s3 := Sprite2D.new()
	s3.texture = D.tex("res://assets/mapa/deco/d1_1.png")
	s3.position = p.jugador.position + Vector2(0, 300)
	p.add_child(s3)
	rr.registrar(Vector2i(floori(s3.position.x / 1024.0), floori(s3.position.y / 1024.0)), 997, s3, "D2", {})
	var r0: int = rr.rotos_total
	var dio_r: bool = rr.golpear_segmento(p.jugador.position, p.jugador.position + Vector2(0, 600), 12.0, 50.0)
	print("rayo contra vasija: golpe ", dio_r, " rota ", rr.rotos_total > r0)
	if not dio_r or rr.rotos_total <= r0: fallos.append("los rayos no rompen")
	# 2.1.17: sin enemigos cerca, las varitas disparan solas a una caja y la rompen
	for e in p.enemigos:
		if is_instance_valid(e): e.queue_free()
	p.enemigos.clear()
	p._spawn_t = 9999.0
	var s2 := Sprite2D.new()
	s2.texture = D.tex("res://assets/mapa/deco/d1_1.png")
	s2.position = p.jugador.position + Vector2(180, 0)
	p.add_child(s2)
	var k2 := Vector2i(floori(s2.position.x / 1024.0), floori(s2.position.y / 1024.0))
	rr.registrar(k2, 998, s2, "D1", {})
	var rotos0: int = rr.rotos_total
	for i in 240:
		p.en_pausa = false; p.mejoras_pendientes = 0; p.cofres_pendientes = 0
		p._spawn_t = 9999.0
		for e in p.enemigos:
			if is_instance_valid(e) and e != p._blanco: e.queue_free()
		p.enemigos.clear()
		p._process(0.05)
		await process_frame
		if rr.rotos_total > rotos0: break
	print("varitas contra la caja sin enemigos: rota=", rr.rotos_total > rotos0)
	if rr.rotos_total <= rotos0: fallos.append("las varitas no atacan los objetos sin enemigos")
	print("ROMPIBLES ", "OK" if fallos.is_empty() else "FALLA " + str(fallos))
	quit()
