extends SceneTree
## Auditoría: hechizos (¿se ven y hacen daño?), varita con invocación delante, eventos y texturas que faltan.
var p: Node
var _tapados := 0
func _initialize():
	await process_frame
	var D = root.get_node("Datos")
	var escena: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(escena)
	await process_frame
	p = escena
	p.jugador.vida_max = 1e9; p.jugador.vida = 1e9
	for c in p.hud.get_children():
		if c.has_signal("elegido"): c.queue_free()
	p.en_pausa = false
	# 1) cada hechizo de nivel 1 (proyectil o invocación) solo en la varita
	var malos: Array = []
	var ids: Array = []
	for h in D.hechizos.values():
		if str(h.tipo) in ["proyectil", "invocacion"] and int(h.level) == 1:
			ids.append(int(h.id))
	ids.sort()
	for id in ids:
		var r := await _probar([id])
		var h: Dictionary = D.hechizos[id]
		var linea := "%d %-32s %-10s disparos=%d invoc=%d visibles=%d dano=%d" % [id, h.nombre, h.tipo, r.disparos, r.inv, r.visibles, r.dano]
		if (r.disparos == 0 and r.inv == 0) or r.visibles == 0 or r.dano <= 0:
			malos.append(linea)
		print(linea)
	# 2) una invocación delante y balas detrás: ¿se lanzan las de detrás?
	var inv_id := 0
	for h in D.hechizos.values():
		if str(h.tipo) == "invocacion" and int(h.level) == 1 and str(h.comportamiento) == "inv_mano":
			inv_id = int(h.id)
	var r2 := await _probar([inv_id, 10011, 10011, 10011], 8.0)
	print("VARITA invocación+3 balas: disparos=%d invoc=%d" % [r2.disparos, r2.inv])
	# 3) eventos: textura y orden de dibujo frente al suelo
	for t in ["altar", "estatua", "mercader", "visitante", "sintetizador", "refundidor", "bendicion_sangre", "tienda_pociones", "manantial", "bayas", "caja_fuerte", "lenguas", "reciclador", "altar_maldito", "cofre_maldito", "cofre_cerrado", "desafio"]:
		var ev = p.crear_evento(t, p.jugador.position + Vector2(150, 0))
		await process_frame
		var spr: Sprite2D = ev._spr
		var z_ev: int = _z(spr if spr and spr.get_parent() else ev)
		var z_suelo: int = _z(p._suelo)
		if z_ev < z_suelo or (z_ev == z_suelo and _antes(ev, p._suelo)):
			_tapados += 1
		print("EVENTO %-16s textura=%s z=%d suelo_z=%d %s" % [t, "sí" if spr and spr.texture else "NO", z_ev, z_suelo, "TAPADO POR EL SUELO" if z_ev < z_suelo or (z_ev == z_suelo and _antes(ev, p._suelo)) else "ok"])
		p.eventos.erase(ev); ev.queue_free()
	# 4) texturas que faltan
	var faltan: Array = []
	for k in D._texturas:
		if D._texturas[k] == null:
			faltan.append(k)
	print("TEXTURAS QUE FALTAN: ", faltan)
	print("HECHIZOS CON PROBLEMAS: ", malos.size())
	for m in malos: print("  ", m)
	# 5) reliquias puestas en el mago
	p.jugador.poner_reliquias({1: 1, 20: 1, 10: 1})
	var capas := 0
	for par in p.jugador._capas:
		capas += par.size()
	print("CAPAS DE RELIQUIAS: ", capas)
	# los hechizos instantáneos (láser, explosión, Adava, tormenta, rompemagia) no crean proyectil: se comprobaron con capturas
	var instantaneos := ["Láser", "Explosión arcana", "Adava Keravda", "Tormenta eléctrica", "Espada Rompemagia", "Grimorio autómata"]
	var reales := malos.filter(func(m): return not instantaneos.any(func(n): return n in m))
	print("AUDITORIA ", "OK" if _tapados == 0 and reales.is_empty() and capas >= 3 and faltan.filter(func(x): return not "/enemigos/" in x).is_empty() else "FALLOS")
	quit()

func _z(n: CanvasItem) -> int:
	var z := 0
	var x: Node = n
	while x and x is CanvasItem:
		z += (x as CanvasItem).z_index
		if not (x as CanvasItem).z_as_relative:
			break
		x = x.get_parent()
	return z

func _antes(a: Node, b: Node) -> bool:
	# a se dibuja antes que b (a igual z) => queda debajo
	return a.get_index() < b.get_index() if a.get_parent() == b.get_parent() else a.get_parent().get_index() < b.get_parent().get_index()

func _probar(ranuras: Array, seg: float = 4.0) -> Dictionary:
	for e in p.enemigos.duplicate():
		e.queue_free()
	p.enemigos.clear()
	for x in p.proyectiles.duplicate():
		x.visible = false
	var v = p.varitas[0]
	v.ranuras.clear()
	for s in ranuras:
		v.ranuras.append(int(s))
	v.indice = 0; v.espera = 0.0; v.recargando = false
	v.mp_max = 9999; v.mp = 9999; v.mp_regen = 9999
	var e = p._crear_enemigo("seta", p.jugador.position + Vector2(160, 0), 1.0, false)
	e.vida = 1e7; e.vida_max = 1e7; e.velocidad = 0.0
	var max_d := 0
	var max_i := 0
	var vis := 0
	var vida0: float = e.vida
	var n := int(seg * 30)
	for i in n:
		p.jugador.vida = 1e9
		p.en_pausa = false
		p.mejoras_pendientes = 0
		p._process(1.0 / 30.0)
		var activos = p.proyectiles.filter(func(x): return is_instance_valid(x) and x.visible)
		max_d = maxi(max_d, activos.size())
		max_i = maxi(max_i, p.invocaciones.size())
		for x in activos + p.invocaciones:
			if _tiene_visual(x):
				vis += 1
		if i % 30 == 0:
			await process_frame
	var dano: float = vida0 - e.vida if is_instance_valid(e) else vida0
	if is_instance_valid(e):
		e.queue_free()
	p.enemigos = p.enemigos.filter(func(x): return is_instance_valid(x) and x != e)
	for x in p.invocaciones:
		if is_instance_valid(x): x.queue_free()
	p.invocaciones.clear()
	return {"disparos": max_d, "inv": max_i, "visibles": vis, "dano": int(dano)}

func _tiene_visual(n: Node) -> bool:
	if not n is CanvasItem or not (n as CanvasItem).visible:
		return false
	for c in n.get_children():
		if c is Sprite2D and c.visible and c.texture and c.modulate.a > 0.05 and c.scale.length() > 0.01:
			return true
		if c is Line2D and c.visible and c.points.size() > 1:
			return true
		if c is GPUParticles2D or c is CPUParticles2D:
			return true
	return n.has_method("_draw") and n.get_script() != null
