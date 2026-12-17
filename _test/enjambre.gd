extends SceneTree
## 2.1.18.1: las invocaciones cazan en enjambre (cada una su presa, vuelven sin enemigos) y los duendecillos
## guardianes se separan, disparan su láser y vuelven a la órbita.
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	root.get_node("Opciones").v["cinematicas"] = "nunca"
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	for i in 5: await process_frame
	var fallos: Array = []
	var v = p.varitas[0]
	# 3 cráneos, 2 manos y 1 genio
	for id in [20021, 20021, 20021, 20031, 20031, 20061]:
		var d: Dictionary = v._parametros(D.hechizos[id], [], p.rel)
		p._invocar(d)
	var j: Vector2 = p.jugador.position
	var presas: Array = []
	for k in 5:
		presas.append(p._crear_enemigo("seta", j + Vector2.from_angle(TAU * k / 5.0) * 4.5 * p.PX, 400.0, false))
	for e in presas:
		e.velocidad = 0.0  # quietas: así se ve que las invocaciones salen a por ellas
	var pasos := func(n: int) -> void:
		for i in n:
			p._spawn_t = 1e9
			p.en_pausa = false
			p.mejoras_pendientes = 0
			p.cofres_pendientes = 0
			p.jugador.vida = p.jugador.vida_max
			p._process(0.05)
			await process_frame
	await pasos.call(70)
	var distintos := {}
	var lejos := 0
	for inv in p.invocaciones:
		if inv.objetivo != null and is_instance_valid(inv.objetivo):
			distintos[inv.objetivo.get_instance_id()] = true
		if inv.position.distance_to(p.jugador.position) > 2.5 * p.PX:
			lejos += 1
	print("invocaciones %d · presas distintas %d · lejos del mago %d" % [p.invocaciones.size(), distintos.size(), lejos])
	if distintos.size() < 4: fallos.append("no se reparten las presas (%d)" % distintos.size())
	if lejos < 4: fallos.append("no salen a cazar (%d)" % lejos)
	# sin enemigos: vuelven
	for e in p.enemigos:
		if is_instance_valid(e) and e.vivo:
			e.recibir(e.vida + 1.0, Vector2.ZERO, false, false)
	await pasos.call(60)
	var cerca := 0
	for inv in p.invocaciones:
		if inv.objetivo == null and inv.position.distance_to(p.jugador.position) < 2.6 * p.PX:
			cerca += 1
	print("de vuelta con el mago: %d de %d" % [cerca, p.invocaciones.size()])
	if cerca != p.invocaciones.size(): fallos.append("no vuelven al no haber enemigos")
	# duendecillos: láser
	for inv in p.invocaciones.duplicate():
		inv.terminar()
	p.rel["duendes"] = 4
	var e2 = p._crear_enemigo("seta", p.jugador.position + Vector2(4.0 * p.PX, 0), 400.0, false)
	e2.velocidad = 0.0
	var vida0: float = e2.vida
	var vio_laser := false
	var separado := false
	for i in 60:
		await pasos.call(1)
		for du in p._duendes:
			if int(du.estado) == 2 and du.linea.visible: vio_laser = true
			if du.pos.distance_to(p.jugador.position) > 2.2 * p.PX: separado = true
	print("duendes %d · separado %s · láser %s · daño %.0f · fuente %s" % [p._duendes.size(), separado, vio_laser, vida0 - e2.vida, p.dano_por_familia.get(-2, 0)])
	if p._duendes.size() != 4 or not separado or not vio_laser or e2.vida >= vida0: fallos.append("duendes sin láser")
	if float(p.dano_por_familia.get(-2, 0.0)) <= 0.0: fallos.append("el daño de los duendes no cuenta")
	e2.recibir(e2.vida + 1.0, Vector2.ZERO, false, false)
	await pasos.call(50)
	var en_orbita := 0
	for du in p._duendes:
		if int(du.estado) == 0 and not du.linea.visible and is_equal_approx(du.n.scale.x, 0.35): en_orbita += 1
	print("duendes de vuelta en la órbita y con su forma: %d" % en_orbita)
	if en_orbita != 4: fallos.append("los duendes no vuelven a ser bolita")
	print("FALLOS: %s" % [fallos])
	if fallos.is_empty(): print("ENJAMBRE OK")
	quit()
