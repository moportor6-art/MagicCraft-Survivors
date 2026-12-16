extends SceneTree
func _initialize() -> void:
	await process_frame
	var pant := OS.get_cmdline_user_args()[0]
	var m: Node = load("res://escenas/menu.tscn").instantiate()
	root.add_child(m)
	await process_frame
	if pant != "menu":
		m.add_child(load("res://scripts/ui/%s.gd" % pant).new())
	for i in 8: await process_frame
	root.get_viewport().get_texture().get_image().save_png("/tmp/%s.png" % pant)
	quit()
