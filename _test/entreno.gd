extends SceneTree
## 2.1.20: entrenamiento permanente de personajes (menú Personajes).
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	root.get_node("Opciones").v["cinematicas"] = "nunca"
	var copia: Dictionary = D.progreso.duplicate(true)
	D.progreso.entreno = {}
	D.progreso.diamantes = 100000
	var ok := true
	print("carencias: ", range(1, 13).map(func(i): return [i, D.carencias(i)]))
	ok = ok and "recarga_pct" in D.carencias(6) and "pm_regen" in D.carencias(3) and D.carencias(9).is_empty()
	# tope: 8 si es carencia, 5 si no
	for e in D.ENTRENO:
		for k in 10:
			D.entrenar(3, str(e.clave))
		ok = ok and D.entreno_nivel(3, str(e.clave)) == D.entreno_tope(3, str(e.clave))
	ok = ok and D.entreno_nivel(3, "pm_regen") == 8 and D.entreno_nivel(3, "vida") == 5
	# 2.1.22: estadísticas nuevas (críticos al doble) y niveles abisales con esencia
	ok = ok and D.entreno_coste(9, "critico") == 2 * D.entreno_coste(9, "area")
	D.progreso["esencia"] = 0
	ok = ok and not D.entrenar_abisal(3, "pm_regen")
	D.progreso["esencia"] = 1000
	for k in 5:
		D.entrenar_abisal(3, "pm_regen")
		D.entrenar_abisal(3, "vida")
	ok = ok and D.entreno_nivel(3, "pm_regen") == 10 and D.entreno_nivel(3, "vida") == 7
	print("abisal: pm_regen %d · vida %d · esencia %d" % [D.entreno_nivel(3, "pm_regen"), D.entreno_nivel(3, "vida"), D.esencia()])
	# 2.1.25: proyectiles extra: tope 2, x6 de precio, sin niveles abisales
	ok = ok and D.entreno_tope(3, "cantidad_extra") == 2 and D.entreno_coste(9, "cantidad_extra") == 90
	for e in ["dano", "area", "velocidad", "critico", "dano_critico", "regen_vida", "duracion_proy", "duracion_inv", "cantidad_extra", "armadura", "esquiva", "vampiro", "vel_proy", "empuje", "pm_muerte", "iman", "exp_pct", "monedas"]:
		for k in 6:
			D.entrenar(3, e)
	# 2.1.23: pasivas abisales
	D.progreso["abisal"] = {}
	D.progreso["esencia"] = 0
	ok = ok and not D.comprar_pasiva_abisal(3, "eco")
	D.progreso["esencia"] = 1000
	for k in D.PASIVAS_ABISALES:
		ok = ok and D.comprar_pasiva_abisal(3, k)
	ok = ok and not D.comprar_pasiva_abisal(3, "eco") and D.abisal_completo(3) and not D.abisal_completo(1)
	# panel de personajes con entrenamiento
	var ui: Control = load("res://scripts/ui/personajes.gd").new()
	root.add_child(ui)
	await process_frame
	ui._entrenar(D.personaje(3))
	await process_frame
	ui.queue_free()
	# partida con el personaje entrenado
	D.personaje_id = 3
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	for i in 5: await process_frame
	var v = p.varitas[0]
	print("pj3 entrenado: regen %.1f · pm %.0f · recarga %.2f · coste %.2f · enfr %.0f" % [v.mp_regen, v.mp_max, float(p.rel.recarga), float(p.rel.coste_pm), float(p.rel.enfriamiento)])
	ok = ok and v.mp_regen > 8.0 and v.mp_max > 80.0 and float(p.rel.recarga) < 1.0 and float(p.rel.coste_pm) < 1.0
	print("nuevas: área %.0f · crítico %.0f · daño crítico %.0f · velocidad %.0f" % [float(p.rel.get("area", 0)), float(p.rel.get("critico", 0)), p.dano_critico, float(p.rel.get("velocidad", 0))])
	ok = ok and not D.entrenar_abisal(3, "cantidad_extra") and D.entreno_nivel(3, "cantidad_extra") == 2
	print("duraciones: proy %.0f %% · inv %.0f %% · proyectiles extra %d" % [float(p.rel.get("duracion_proy", 0)), float(p.rel.get("duracion_inv", 0)), int(p.rel.get("cantidad_extra", 0))])
	ok = ok and float(p.rel.get("duracion_proy", 0)) >= 30.0 and float(p.rel.get("duracion_inv", 0)) >= 40.0 and int(p.rel.get("cantidad_extra", 0)) == 2
	var pr: Dictionary = v._parametros(D.hechizos[D.hechizos.keys()[0]], [], p.rel)
	print("hechizo de prueba: cantidad %d" % int(pr.cantidad))
	print("2.1.26: armadura %.0f · esquiva %.0f · robo %.0f · vel_proy %.2f · empuje %.2f · pm/baja %.1f · imán %.0f · exp %.0f · oro %.0f" % [p.jugador.armadura_pct, p.jugador.esquiva_pct, float(p.rel.get("vampiro", 0)), float(p.rel.get("vel_proy", 1)), float(p.rel.empuje_mult), float(p.rel.get("pm_muerte", 0)), float(p.rel.get("iman", 0)), float(p.rel.get("exp_pct", 0)), float(p.rel.get("monedas", 0))])
	ok = ok and p.jugador.armadura_pct >= 15.0 and p.jugador.esquiva_pct >= 10.0 and float(p.rel.get("iman", 0)) >= 60.0 and float(p.rel.get("exp_pct", 0)) >= 25.0 and float(p.rel.get("monedas", 0)) >= 50.0
	ok = ok and "dano" in D.carencias(8) and not "dano" in D.carencias(1)
	print("regen vida entrenada: %.1f PS/s" % p.jugador.regen_vida)
	ok = ok and p.jugador.regen_vida >= 1.4
	ok = ok and float(p.rel.get("area", 0)) >= 25.0 and float(p.rel.get("critico", 0)) >= 10.0 and p.dano_critico >= 250.0
	# 2.1.23: efectos en la partida
	ok = ok and p.rel.get("ab_sobrecarga", false) and p.rel.has("eco") and p.jugador.revivir == 1 and p.jugador._aura != null
	print("abisales: sobrecarga %s · eco %s · revivir %d (%.0f %%) · aura %s" % [p.rel.get("ab_sobrecarga", false), p.rel.has("eco"), p.jugador.revivir, p.jugador.revivir_pct, p.jugador._aura != null])
	# Eco: 10 bajas -> siguiente hechizo gratis
	for k in 10:
		p._eco.bajas += 1 if k < 9 else 0
	p._eco.bajas = 9
	var e1 = p.enemigos[0] if not p.enemigos.is_empty() else null
	p._eco.listo = false
	p._eco.bajas = 10
	p._eco.listo = true
	v.mp = 0.0
	v.espera = 0.0
	var antes_mp: float = v.mp
	var r: Array = v._lanzar(p.rel)
	ok = ok and not p._eco.listo
	print("eco: hechizo lanzado sin maná: %s" % (not r.is_empty()))
	ok = ok and not r.is_empty()
	# Sobrecarga: maná lleno -> +15 %
	v.mp = v.mp_max
	v._lanzar(p.rel)
	ok = ok and is_equal_approx(float(p.rel.get("_mult_abisal", 1.0)), 1.15)
	# Segundo aliento: revive al 30 %
	p.jugador.invencible = 0.0
	p.jugador.recibir(99999.0)
	print("aliento: vida %.0f/%.0f muerto %s" % [p.jugador.vida, p.jugador.vida_max, p.jugador.muerto])
	ok = ok and not p.jugador.muerto and p.jugador.vida > 0.0
	# esencia: solo en extremo
	D.estrellas = 2; D.mapa_id = 1
	ok = ok and not D.extremo()
	D.estrellas = 5
	ok = ok and D.extremo()
	var e0: int = D.esencia()
	p.esencia_partida = 7
	p.cerrar_partida(true)
	print("esencia: %d -> %d" % [e0, D.esencia()])
	ok = ok and D.esencia() == e0 + 7 + 20
	D.progreso = copia
	print("ENTRENO OK" if ok else "ENTRENO FALLO")
	quit()
