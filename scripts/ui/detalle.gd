extends RefCounted
## 2.1.14: transparencia. Dice exactamente qué da cada mejora: estadísticas completas de las varitas
## y valores de antes → después al subir de nivel reliquias, hechizos y personajes.

## Igual que Datos.texto_con_valores, pero los números que cambian salen como "antes → después"
static func texto_cambio(texto: String, d: Dictionary, nivel_antes: int, nivel_despues: int) -> String:
	var t := texto
	for k in ["float1", "float2", "float3", "int1", "int2", "int3"]:
		if not d.has(k):
			continue
		var a := _valor(d[k], nivel_antes)
		var b := _valor(d[k], nivel_despues)
		var s := _num(b) if is_equal_approx(a, b) or nivel_antes < 1 else "%s → %s" % [_num(a), _num(b)]
		t = t.replace("PowFloat2&DMG", s).replace("PowInt2&DMG", s).replace(k + "&range", s).replace(k, s)
	return t

## Texto de la reliquia al subir de nivel; si el texto original no muestra el número que cambia, se añade aparte
static func reliquia_subida(d: Dictionary, nivel_antes: int, nivel_despues: int) -> String:
	var t := texto_cambio(str(d.desc), d, nivel_antes, nivel_despues)
	if "→" in t:
		return t
	var extra: Array = []
	for k in ["float1", "float2", "float3", "int1", "int2", "int3"]:
		if d.has(k) and not is_equal_approx(_valor(d[k], nivel_antes), _valor(d[k], nivel_despues)):
			extra.append("%s → %s" % [_num(_valor(d[k], nivel_antes)), _num(_valor(d[k], nivel_despues))])
	return t + ("\n(potencia del efecto: %s)" % ", ".join(extra) if not extra.is_empty() else "")

## Hechizos que trae puestos una varita (los del original al empezar)
static func hechizos_de_inicio(w: Dictionary, hechizos: Dictionary) -> Array:
	var r: Array = []
	for lista in [w.get("ranuras", []), w.get("secundarias", [])]:
		for id in lista:
			if int(id) > 0 and hechizos.has(int(id)):
				r.append(str(hechizos[int(id)].nombre) + " " + "★".repeat(int(hechizos[int(id)].level)))
	return r

## ¿Cambia algún número de la reliquia entre esos niveles?
static func reliquia_cambia(d: Dictionary, nivel_antes: int, nivel_despues: int) -> bool:
	for k in ["float1", "float2", "float3", "int1", "int2", "int3"]:
		if d.has(k) and not is_equal_approx(_valor(d[k], nivel_antes), _valor(d[k], nivel_despues)):
			return true
	return false

static func _valor(v: Variant, nivel: int) -> float:
	if v is Array:
		return float(v[0]) + float(v[1]) * (maxi(nivel, 1) - 1)
	return float(v)

static func _num(x: float) -> String:
	var s := str(snappedf(x, 0.01))
	return s.left(-2) if s.ends_with(".0") else s

# ---------------------------------------------------------------- varitas
## Estadísticas de una varita, en el orden en que importan
static func stats_varita(w: Dictionary) -> Array:
	var r: Array = []
	r.append(["Ranuras", float((w.get("ranuras", []) as Array).size()), ""])
	r.append(["Maná", float(w.get("maxMP", 0)), ""])
	r.append(["Maná por segundo", float(w.get("mpRecovery", 0)), ""])
	r.append(["Entre hechizos", float(w.get("shootInterval", 0)), " s"])
	r.append(["Recarga", float(w.get("coolDown", 0)), " s"])
	r.append(["Lanza a la vez", float(w.get("shootCount", 1)), ""])
	r.append(["Dispersión", float(w.get("angle", 0)), "°"])
	r.append(["Crítico", float(w.get("criticalChance", 0)), " %"])
	r.append(["Daño", float(w.get("damageCorrection", 100)), " %"])
	r.append(["Coste de maná", float(w.get("costCorrection", 100)), " %"])
	return r

## Texto con todas las estadísticas (las que están en su valor normal se omiten: crítico 0, daño y coste 100 %)
static func texto_varita(w: Dictionary) -> String:
	var partes: Array = []
	for s in stats_varita(w):
		if _normal(s):
			continue
		partes.append("%s %s%s" % [s[0], _num(s[1]), s[2]])
	return " · ".join(partes)

static func _normal(s: Array) -> bool:
	return (s[0] in ["Crítico", "Dispersión"] and s[1] == 0.0) or (s[0] in ["Daño", "Coste de maná"] and s[1] == 100.0) or (s[0] == "Lanza a la vez" and s[1] == 1.0)

## Lo que cambia de una varita a otra: "Ranuras 3 → 5 (mejor)". Para intervalo, recarga, dispersión y coste, menos es mejor.
static func comparar_varitas(antes: Dictionary, despues: Dictionary) -> String:
	var a := stats_varita(antes)
	var b := stats_varita(despues)
	var lineas: Array = []
	for i in a.size():
		var x: float = a[i][1]
		var y: float = b[i][1]
		if is_equal_approx(x, y):
			continue
		var menos_mejor: bool = a[i][0] in ["Entre hechizos", "Recarga", "Dispersión", "Coste de maná"]
		var mejor := (y < x) if menos_mejor else (y > x)
		lineas.append("%s %s → %s%s (%s)" % [a[i][0], _num(x), _num(y), a[i][2], "mejor" if mejor else "peor"])
	return "\n".join(lineas) if not lineas.is_empty() else "Mismas estadísticas"

# ---------------------------------------------------------------- hechizos
## Daño, maná y demás de un hechizo frente a otro del mismo tipo (subida de ★)
static func comparar_hechizos(antes: Dictionary, despues: Dictionary) -> String:
	var lineas: Array = []
	for par in [["damage", "Daño", false], ["mpCost", "Maná", true]]:
		if not antes.has(par[0]) or not despues.has(par[0]):
			continue
		var x := float(antes[par[0]])
		var y := float(despues[par[0]])
		if not is_equal_approx(x, y):
			lineas.append("%s %s → %s" % [par[1], _num(x), _num(y)])
	for k in ["float1", "float2", "float3", "int1", "int2", "int3"]:
		if antes.has(k) and despues.has(k) and not (antes[k] is Array):
			var x := float(antes[k])
			var y := float(despues[k])
			if not is_equal_approx(x, y):
				lineas.append("Efecto %s → %s" % [_num(x), _num(y)])
	return " · ".join(lineas)
