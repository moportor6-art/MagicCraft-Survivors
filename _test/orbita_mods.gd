extends SceneTree
## 2.1.18.3: auditoría de modificadores sobre hechizos especiales: la Órbita funciona con la Serpiente espectral y
## los demás proyectiles especiales, el veneno se ve, y el editor avisa de los modificadores de invocación sin efecto.
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	root.get_node("Opciones").v["cinematicas"] = "nunca"
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	for i in 5: await process_frame
	var fallos: Array = []
	var v = p.varitas[0]
	for i in v.ranuras.size(): v.ranuras[i] = 0
	var ids := [30051, 31101, 30091, 10101]
	for i in ids.size(): v.ranuras[i] = ids[i]
	var vp: String = v.vista_previa(p.rel)
	print(vp)
	if not "Cordón umbilical" in vp: fallos.append("no avisa del cordón sin efecto")
	var r = v._sacar(v.ranuras, 0, 1)
	var g = r.grupo[0]
	var d: Dictionary = v._parametros(g.h, g.mods, p.rel)
	print("serpiente: orbita %.1f radio %.1f veneno %s quemar %.0f" % [d.orbita, d.orbita_radio, d.get("veneno", false), d.quemar])
	if float(d.orbita) <= 0.0 or not d.get("veneno", false): fallos.append("parámetros mal")
	# cada comportamiento especial con Órbita se queda girando alrededor del mago
	for fam in [10101, 10221, 10031, 10071, 10151, 10011]:
		if not D.hechizos.has(fam): continue
		var h: Dictionary = D.hechizos[fam]
		var q: Dictionary = v._parametros(h, [D.hechizos[30091]], p.rel)
		q.cargas = []
		var n0: int = p.proyectiles.size()
		p.crear_proyectil(q, p.jugador.position, Vector2.RIGHT, p.jugador.position + Vector2(300, 0))
		if p.proyectiles.size() == n0: continue
		var pr = p.proyectiles[-1]
		var dmax := 0.0
		var dmin := 1e9
		for k in 30:
			p._spawn_t = 1e9
			pr.actualizar(0.05)
			if not pr.vivo: break
			var dd: float = pr.position.distance_to(p.jugador.position) / p.PX
			dmax = maxf(dmax, dd); dmin = minf(dmin, dd)
		print("%s con Órbita: distancia al mago %.1f–%.1f m" % [h.nombre, dmin, dmax])
		if dmax > float(q.orbita_radio) + 0.6: fallos.append("%s no orbita (%.1f m)" % [h.nombre, dmax])
		pr.vida = 0.0
		pr.actualizar(0.01)
	# veneno visible
	var e = p._crear_enemigo("seta", p.jugador.position + Vector2(200, 0), 50.0, false)
	e.velocidad = 0.0
	var q2: Dictionary = d.duplicate()
	q2.orbita = 0.0
	q2.cargas = []
	p.crear_proyectil(q2, e.position - Vector2(40, 0), Vector2.RIGHT, e.position)
	for k in 20:
		p._spawn_t = 1e9
		p.en_pausa = false
		p._process(0.05)
		await process_frame
	print("enemigo: quemadura %.1f veneno %s tinte %s" % [e.quemadura, e.quemadura_veneno, e._spr.self_modulate])
	if not e.quemadura_veneno or e.quemadura <= 0.0: fallos.append("veneno no aplicado")
	# colocar: el cordón va delante de una invocación, no del proyectil
	for i in v.ranuras.size(): v.ranuras[i] = 0
	v.ranuras[0] = 10101
	v.ranuras[2] = 20021
	v.colocar(31101)
	print("ranuras tras colocar el cordón: ", v.ranuras)
	if v.ranuras.find(31101) != v.ranuras.find(20021) - 1: fallos.append("el cordón no quedó delante de la invocación")
	print("FALLOS: %s" % [fallos])
	if fallos.is_empty(): print("ORBITA MODS OK")
	quit()
