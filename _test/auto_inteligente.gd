extends SceneTree
## 2.1.18: el automático no aprende hechizos que se quedarían sueltos: con las varitas llenas sube lo montado,
## y con una varita o ranura nueva monta los mejores de la bolsa para el personaje.
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	var O = root.get_node("Opciones")
	O.v["cinematicas"] = "nunca"
	O.v["auto_mejoras"] = true
	O.v["auto_armar"] = true
	var fallos: Array = []
	var AM = load("res://scripts/juego/auto_mejoras.gd")
	D.personaje_id = 1
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	for i in 5: await process_frame
	# llenar las varitas con hechizos de nivel 1 de familias distintas
	var fams: Array = []
	for f in D.familias:
		var h0: Dictionary = D.hechizos[D.familias[f][0]]
		if str(h0.get("comportamiento", "")) == "material" or str(h0.get("tipo", "")) != "proyectil" or D.familias[f].size() < 2:
			continue
		fams.append(f)
	var k := 0
	for v in p.varitas:
		for i in v.ranuras.size():
			if v.ranuras[i] == 0 and not v.bloqueada(i):
				v.ranuras[i] = int(D.familias[fams[k]][0]); k += 1
	var montada: int = fams[0]
	var nueva: int = fams[k + 1]
	print("huecos: ", p.varitas.map(func(v): return v.huecos()))
	# varitas llenas: subir lo montado gana a un hechizo nuevo (aunque sea de su lista)
	var subir := {"tipo": "hechizo", "id": int(D.familias[montada][1])}
	var suelto := {"tipo": "hechizo", "id": int(D.familias[nueva][0])}
	var e: Dictionary = AM.elegir(p, [suelto, subir])
	print("llenas: ", e, " suelto=", AM.puntuar(p, suelto), " subir=", AM.puntuar(p, subir))
	if int(e.get("id", 0)) != int(subir.id): fallos.append("con las varitas llenas no sube lo montado")
	# un hechizo suelto pierde contra una reliquia o una ranura
	var e2: Dictionary = AM.elegir(p, [suelto, {"tipo": "ranura"}])
	if e2.tipo != "ranura": fallos.append("prefirió un hechizo suelto a una ranura")
	var e3: Dictionary = AM.elegir(p, [suelto, {"tipo": "reliquia", "id": D.reliquias.keys()[0]}])
	if e3.tipo != "reliquia": fallos.append("prefirió un hechizo suelto a una reliquia")
	# la mejora va a la varita aunque haya una copia en la bolsa
	p.bolsa.append(int(D.familias[montada][0]))
	p.guardar_hechizo(int(subir.id))
	if p.varitas[0].tiene_familia(montada) < 2: fallos.append("la mejora no fue a la varita")
	# ranura nueva: monta lo de la bolsa
	p.bolsa.clear()
	p.bolsa.append(int(D.familias[nueva][0]))
	p.aplicar_opcion({"tipo": "ranura"})
	var puesta := false
	for v in p.varitas:
		if v.tiene_familia(nueva) > 0: puesta = true
	print("bolsa tras ranura: ", p.bolsa)
	if not puesta or not p.bolsa.is_empty(): fallos.append("no montó el hechizo de la bolsa en la ranura nueva")
	print("AUTO INTELIGENTE ", "OK" if fallos.is_empty() else "FALLA " + str(fallos))
	quit(0 if fallos.is_empty() else 1)
