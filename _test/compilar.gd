extends SceneTree
## Compila todos los scripts del juego con los autoloads cargados (skill godot-gdscript): falla si alguno no compila.
func _initialize() -> void:
	await process_frame
	var malos: Array = []
	var n := 0
	var pend: Array = ["res://scripts"]
	while not pend.is_empty():
		var d: String = pend.pop_back()
		for sub in DirAccess.get_directories_at(d):
			pend.append(d + "/" + sub)
		for f in DirAccess.get_files_at(d):
			if f.ends_with(".gd"):
				n += 1
				var s = load(d + "/" + f)
				if s == null or not (s as GDScript).can_instantiate():
					malos.append(d + "/" + f)
	print("scripts: %d" % n)
	print("COMPILADO OK" if malos.is_empty() else "NO COMPILAN: " + str(malos))
	quit()
