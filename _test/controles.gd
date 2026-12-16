extends SceneTree
## Apuntado manual por cono, cambio rápido de varita y botones del mando simulados.
func _initialize() -> void:
	await process_frame
	var p: Node = load("res://escenas/partida.tscn").instantiate()
	root.add_child(p)
	await process_frame
	p.varitas.append(load("res://scripts/juego/varita.gd").new(21))
	var e1 = p._crear_enemigo("arana", p.jugador.position + Vector2(300, 0), 1.0, false)
	var e2 = p._crear_enemigo("arana", p.jugador.position + Vector2(-150, 0), 1.0, false)
	p._process(0.016)
	p.apuntado_manual = Vector2.RIGHT
	var c = p._objetivo_cono(Vector2.RIGHT, 600.0)
	print("cono derecha -> ", c == e1, "  izquierda -> ", p._objetivo_cono(Vector2.LEFT, 600.0) == e2)
	var antes: int = p.varitas[0].id
	p.rotar_varitas()
	print("rotar: ", antes, " -> ", p.varitas[0].id)
	for b in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_X, JOY_BUTTON_START]:
		var ev := InputEventJoypadButton.new()
		ev.button_index = b
		ev.pressed = true
		p.hud._unhandled_input(ev)
	print("pausa con Start: ", p.en_pausa)
	for t in 60:
		p._process(0.016)
	print("OK")
	quit()
