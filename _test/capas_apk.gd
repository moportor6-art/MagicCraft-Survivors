extends SceneTree
## 2.1.15: sin parche acumulado, las capas van directamente sobre la APK
func _initialize() -> void:
	await process_frame
	var A = root.get_node("Actualizador")
	var C = root.get_node("Datos").capas
	var fallos: Array = []
	var est_antes: Dictionary = A.estado_guardado.duplicate()
	A.estado_guardado["activo"] = ""
	C._borrar_capas()
	var v: String = A.version_actual
	var m := {"version": "9.9.9", "base_apk": A.VERSION_APK, "nativo": A.huella_nativa(), "capas_base": v,
		"capas": [{"version": v, "url": "x", "tam": 10}, {"version": "9.9.9", "url": "https://ejemplo/capa.pck", "tam": 4000, "sha256": "", "solo_datos": true, "archivos": []}], "parche": null}
	var r: String = C.evaluar(m)
	print("APK %s, base de capas %s: %s, pasos %d, %d bytes" % [v, v, r, C.plan.size(), C.tam_plan])
	if r != "disponible" or C.plan.size() != 1 or C.plan[0].tipo != "capa": fallos.append("debería bajar solo la capa nueva")
	# APK más nueva que la base de las capas: tampoco hace falta parche
	m.capas_base = "2.1.13"
	r = C.evaluar(m)
	if r != "disponible" or C.plan.any(func(x): return x.tipo == "acumulado"): fallos.append("APK más nueva que la base pidió parche")
	# APK de otra familia: pide APK nueva
	m.base_apk = "0.2"
	r = C.evaluar(m)
	if r != "apk": fallos.append("otra APK debería pedir APK nueva")
	if C.base_actual() != v: fallos.append("base_actual sin parche debería ser la APK")
	A.estado_guardado = est_antes
	print("CAPAS APK ", "OK" if fallos.is_empty() else "FALLA " + str(fallos))
	quit()
