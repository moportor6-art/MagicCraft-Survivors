extends SceneTree
## 2.1.10: el suelo no debe "saltar" al moverte. El suelo es un sprite que se recoloca cerca del jugador; su dibujo
## tiene que quedar siempre en el mismo sitio del mundo (desfase constante respecto al tamaño de su textura).
func _initialize() -> void:
	await process_frame
	var D = root.get_node("Datos")
	root.get_node("Opciones").v["cinematicas"] = "nunca"
	var ok := true
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	for i in 3: await process_frame
	var temas := ["bosque", "bosque_rojo", "cripta", "cripta_honda", "ruinas", "ruinas_cristal", "templo", "templo_azul", "abismo", "abismo_hondo"]
	for tema in temas:
		p._poner_tema(tema)
		var s: Sprite2D = p._suelo
		var tam := float(s.texture.get_width())
		var desfases := {}
		var saltos := 0
		for k in 400:
			p.jugador.position = Vector2(k * 7.3, k * 3.1)
			p._actualizar_suelo()
			# esquina del dibujo en el mundo, módulo el tamaño de la textura
			var esquina: Vector2 = s.position - s.region_rect.size / 2.0
			var d := Vector2(fposmod(esquina.x, tam), fposmod(esquina.y, tam))
			desfases[str(d.round())] = true
		var bien := desfases.size() == 1
		ok = ok and bien
		print("SUELO %-15s textura %4d px: %s" % [tema, int(tam), "continuo" if bien else "SALTA (%d posiciones distintas)" % desfases.size()])
	print("SUELO ", "OK" if ok else "FALLA")
	quit()
