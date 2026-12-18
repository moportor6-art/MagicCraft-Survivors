extends SceneTree
## 2.1.20: pasivas del mercader (maná, recarga, coste, habilidades, vida).
func _initialize() -> void:
	await process_frame
	root.get_node("Opciones").v["cinematicas"] = "nunca"
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	for i in 5: await process_frame
	var T = load("res://scripts/ui/tienda.gd")
	var v = p.varitas[0]
	var regen0: float = v.mp_regen
	var pm0: float = v.mp_max
	var t = T.new()
	t.partida = p
	t.evento = Node.new()
	p.add_child(t.evento)
	p.oro = 10000
	t._generar()
	var pas: Array = t._items.filter(func(x): return str(x.tipo) == "pasiva")
	var ok: bool = pas.size() == 3
	# compra todas las pasivas hasta su tope
	for i in T.PASIVAS.size():
		for k in int(T.PASIVAS[i].tope) + 2:
			var it: Dictionary = {"tipo": "pasiva", "id": i, "precio": T.pasiva_precio(p, i), "vendido": false}
			if T.pasiva_compras(p, i) < int(T.PASIVAS[i].tope):
				t._comprar(it)
		ok = ok and T.pasiva_compras(p, i) == int(T.PASIVAS[i].tope)
	t._generar()
	ok = ok and t._items.filter(func(x): return str(x.tipo) == "pasiva").is_empty()
	print("regen %.1f -> %.1f · pm %.0f -> %.0f · recarga %.2f · coste %.2f · enfr %.0f" % [regen0, v.mp_regen, pm0, v.mp_max, float(p.rel.recarga), float(p.rel.coste_pm), float(p.rel.enfriamiento)])
	ok = ok and v.mp_regen > regen0 and v.mp_max > pm0 and is_equal_approx(float(p.rel.recarga), 0.6) and is_equal_approx(float(p.rel.coste_pm), 0.6) and float(p.rel.enfriamiento) >= 50.0
	# 2.1.24: Savia (regeneración de vida) al tope: 6 x 0,5 PS/s
	print("regen vida: %.1f PS/s" % p.jugador.regen_vida)
	ok = ok and is_equal_approx(p.jugador.regen_vida, 3.0)
	p.jugador.vida = 10.0
	t.free()
	print("PASIVAS_TIENDA OK" if ok else "PASIVAS_TIENDA FALLO")
	quit()
