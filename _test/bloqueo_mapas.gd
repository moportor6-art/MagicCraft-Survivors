extends SceneTree
## 2.1.11: el mapa N se abre al ganar el N-1; cada dificultad, al ganar la anterior en ese mapa.
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	root.get_node("Opciones").v["modo_libre"] = false
	var copia: Dictionary = D.progreso.duplicate(true)
	var ok := true
	D.progreso.mapas = {}
	ok = ok and D.mapa_abierto(1) and not D.mapa_abierto(2) and D.estrellas_abiertas(1) == 1
	D.mapa_id = 3; D.estrellas = 4; D.ajustar_eleccion()
	ok = ok and D.mapa_id == 1 and D.estrellas == 1
	D.progreso.mapas = {"1": 1}
	ok = ok and D.mapa_abierto(2) and not D.mapa_abierto(3) and D.estrellas_abiertas(1) == 2 and D.estrellas_abiertas(2) == 1
	D.mapa_id = 2; D.estrellas = 2; D.ajustar_eleccion()
	ok = ok and D.mapa_id == 2 and D.estrellas == 1
	D.progreso.mapas = {"1": 2, "2": 1, "10": 5}
	ok = ok and D.mapa_abierto(3) and D.mapa_abierto(11) and D.estrellas_abiertas(1) == 3 and D.estrellas_abiertas(10) == 5
	root.get_node("Opciones").v["modo_libre"] = true
	ok = ok and D.mapa_abierto(9) and D.estrellas_abiertas(9) == 5
	root.get_node("Opciones").v["modo_libre"] = false
	# la pantalla de elegir mapa respeta los bloqueos
	D.progreso.mapas = {"1": 1}
	D.mapa_id = 1; D.estrellas = 1
	var s = load("res://scripts/ui/seleccion.gd").new()
	root.add_child(s)
	for i in 3: await process_frame
	var bloqueados := 0
	for b in s._tarjetas:
		if b.disabled: bloqueados += 1
	var dif_off := 0
	for b in s._dif:
		if b.disabled: dif_off += 1
	print("tarjetas bloqueadas ", bloqueados, " de ", s._tarjetas.size(), " · dificultades cerradas en el mapa 1: ", dif_off)
	ok = ok and bloqueados == s._tarjetas.size() - 2 and dif_off == 3
	s.queue_free()
	# 2.1.15: modo del original encadenado por mapa (Normal → Difícil → Pesadilla), con migración de partidas viejas
	D.progreso.erase("modos")
	D.progreso.mapas = {"1": 2}
	D.mapa_id = 1
	var mig: bool = D.modo_abierto("dificil") and not D.modo_abierto("pesadilla")
	D.mapa_id = 2
	var m2: bool = not D.modo_abierto("dificil")
	D.modo = "pesadilla"; D.ajustar_eleccion()
	var ajusta: bool = D.modo == "normal"
	D.mapa_id = 1; D.modo = "dificil"; D.estrellas = 1
	D.registrar_victoria()
	var tras_dificil: bool = D.modo_abierto("pesadilla")
	print("modos: migración ", mig, " · mapa 2 cerrado ", m2, " · ajuste ", ajusta, " · pesadilla tras ganar difícil ", tras_dificil)
	ok = ok and mig and m2 and ajusta and tras_dificil
	D.modo = "normal"
	D.progreso = copia
	D.guardar_progreso()
	print("BLOQUEO MAPAS ", "OK" if ok else "FALLA")
	quit()
