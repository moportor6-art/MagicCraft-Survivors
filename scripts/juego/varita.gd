class_name Varita
extends RefCounted
## Varita de Magicraft: ranuras que se leen de izquierda a derecha, maná, intervalo y recarga.
## Los modificadores afectan a todos los proyectiles que vienen después en el mismo lanzamiento.

var id := 0
var datos: Dictionary = {}
var ranuras: Array[int] = []
var mp := 0.0
var mp_max := 50.0
var mp_regen := 10.0
var indice := 0
var espera := 0.0
var recargando := false
var progreso_recarga := 0.0   # 0..1 para el HUD
var _recarga_total := 0.0
var contadores: Dictionary = {}  # familia -> lanzamientos (Flecha de Bing, Bomba estelar)

func _init(id_varita: int) -> void:
	id = id_varita
	datos = Datos.varitas.get(id, {})
	for s in datos.get("ranuras", []):
		ranuras.append(int(s))
	recalcular({})
	mp = mp_max

func nombre() -> String:
	return str(datos.get("nombre", "Varita"))

func recalcular(rel: Dictionary) -> void:
	var extra_pct := 0.0
	var extra_regen := 0.0
	for s in ranuras:
		var h: Dictionary = Datos.hechizos.get(s, {})
		match str(h.get("comportamiento", "")):
			"reserva": extra_pct += float(h.float1)
			"serenidad": extra_regen += float(h.float1)
	mp_max = float(datos.get("maxMP", 50)) * (1.0 + extra_pct / 100.0) + float(rel.get("pm", 0))
	mp_regen = float(datos.get("mpRecovery", 10)) + extra_regen + float(rel.get("pm_regen", 0))
	mp = minf(mp, mp_max)

func huecos() -> int:
	return ranuras.count(0)

func _tiempo_recarga() -> float:
	var t := float(datos.get("coolDown", 0.5))
	for s in ranuras:
		t += float(Datos.hechizos.get(s, {}).get("coolDownAddSubRevise", 0.0))
	return maxf(0.08, t)

## Avanza el tiempo. Si toca lanzar y hay objetivo, devuelve la lista de disparos a crear.
func actualizar(delta: float, hay_objetivo: bool, rel: Dictionary) -> Array:
	mp = minf(mp_max, mp + mp_regen * delta)
	if espera > 0.0:
		espera -= delta
		if recargando:
			progreso_recarga = clampf(1.0 - espera / maxf(_recarga_total, 0.001), 0.0, 1.0)
		if espera > 0.0:
			return []
	if recargando:
		recargando = false
		progreso_recarga = 1.0
	if not hay_objetivo:
		return []
	return _lanzar(rel)

func _lanzar(rel: Dictionary) -> Array:
	var n := ranuras.size()
	if n == 0:
		return []
	var por_sacar := int(datos.get("shootCount", 1))
	var i := indice
	var mods: Array = []
	var copias := 0
	var salva_extra := 0
	var salva_coste := 100.0
	var salva_angulo := 0.0
	var grupo: Array = []
	var intervalo := float(datos.get("shootInterval", 0.2))
	var coste := 0.0
	while por_sacar > 0 and i < n:
		var s: int = ranuras[i]
		i += 1
		if s == 0:
			continue
		var h: Dictionary = Datos.hechizos.get(s, {})
		var tipo := str(h.get("tipo", ""))
		intervalo += float(h.get("shootIntervalAddSubRevise", 0.0))
		if tipo == "pasivo":
			continue
		coste += float(h.get("mpCost", 0))
		if tipo == "modificador":
			match str(h.comportamiento):
				"salva":
					por_sacar += int(h.int1)
					salva_extra += int(h.int1)
					salva_coste = float(h.float1)
					salva_angulo += float(h.int2)
				"multiple":
					copias += int(h.int1)
				_:
					mods.append(h)
			continue
		# proyectil
		grupo.append({"h": h, "mods": mods.duplicate(), "copias": copias})
		copias = 0
		por_sacar -= 1
	# coste: los hechizos extra de una salva cuestan float1 %
	if salva_extra > 0 and grupo.size() > 1:
		var base := coste / grupo.size()
		coste += base * (salva_coste / 100.0 - 1.0) * mini(salva_extra, grupo.size() - 1)
	coste *= float(datos.get("costCorrection", 100)) / 100.0 * float(rel.get("coste_pm", 1.0))
	if grupo.size() > 0 and mp < minf(coste, mp_max):
		return []  # espera a tener maná, sin avanzar
	mp = maxf(0.0, mp - coste)
	indice = i
	if indice >= n:
		indice = 0
		recargando = true
		_recarga_total = _tiempo_recarga() * float(rel.get("recarga", 1.0))
		espera = maxf(0.03, intervalo) + _recarga_total
		progreso_recarga = 0.0
	else:
		espera = maxf(0.03, intervalo)
	var disparos: Array = []
	for g in grupo:
		var p := _parametros(g.h, g.mods, rel)
		p["angulo_extra"] = salva_angulo + float(datos.get("angle", 0))
		_bonus_por_contador(g.h, p)
		for c in 1 + int(g.copias):
			var q := p.duplicate()
			q["retraso"] = c * 0.06
			disparos.append(q)
	return disparos

func _bonus_por_contador(h: Dictionary, p: Dictionary) -> void:
	var f := int(h.familia)
	match str(h.comportamiento):
		"flecha", "bomba":
			contadores[f] = int(contadores.get(f, 0)) + 1
			if contadores[f] > int(h.int1):
				contadores[f] = 0
				p["cantidad"] = int(p.cantidad) + int(h.int2)
				if str(h.comportamiento) == "flecha":
					p["dano"] = float(p.dano) * 2.0
					p["escala"] = 1.8

## Junta hechizo + modificadores + varita + reliquias en un solo paquete de parámetros.
func _parametros(h: Dictionary, mods: Array, rel: Dictionary) -> Dictionary:
	var dano_pct := 100.0
	var p := {
		"hechizo": int(h.id), "familia": int(h.familia), "comp": str(h.comportamiento),
		"velocidad": float(h.speed), "duracion": float(h.duration), "radio": float(h.radius),
		"empuje": float(h.knockback), "cantidad": int(h.shootCount), "abanico": float(h.angle),
		"critico": float(h.criticalChance) + float(datos.get("criticalChance", 0)) + float(rel.get("critico", 0)),
		"penetracion": 0, "rebotes": 0, "giro": 0.0, "orbita": 0.0, "orbita_radio": 0.0,
		"separar": 0, "separar_pct": 0.0, "congelar": 0.0, "quemar": 0.0, "quemar_seg": 0.0,
		"dps": bool(h.isDPS), "intervalo_dps": float(h.DPSDamageInterval), "escala": 1.0,
		"f1": float(h.float1), "f2": float(h.float2), "f3": float(h.float3),
		"i1": int(h.int1), "i2": int(h.int2), "i3": int(h.int3),
		"sonido": str(h.sonido), "sonido_impacto": str(h.sonido_impacto),
	}
	match p.comp:
		"bumeran": p.penetracion = int(h.int1)
		"bola": p.penetracion = 4
		"espada": p.penetracion = 2
		"laser", "serpiente", "agujero_negro", "explosion", "tormenta", "meteorito", "frasco": p.penetracion = 999
	var radio_pct := 100.0 + float(rel.get("area", 0))
	for m in mods:
		match str(m.comportamiento):
			"penetracion": p.penetracion += int(m.int1)
			"orbita":
				p.orbita = float(m.float1) + p.duracion
				p.orbita_radio = float(m.float3)
			"rastreo":
				p.velocidad += float(m.float1)
				p.duracion += float(m.float2)
				p.giro = maxf(p.giro, 25.0)
			"autonav": p.giro = maxf(p.giro, float(m.float1))
			"rebote":
				p.rebotes += int(m.int1)
				p["dur_rebote"] = float(m.float1)
			"separacion":
				p.separar = int(m.int1)
				p.separar_pct = float(m.int2)
			"potenciador": dano_pct += float(m.float1)
			"duracion": p.duracion += float(m.float1)
			"preciso":
				p.abanico = maxf(0.0, p.abanico + float(m.angle))
				p.critico += float(m.criticalChance)
				p["preciso"] = true
			"acelerador": p.velocidad += float(m.float1)
			"rango": radio_pct += float(m.float1)
			"glacial": p.congelar = maxf(p.congelar, float(m.float1))
			"llama":
				dano_pct += float(m.float1)
				p.quemar = float(m.int1)
				p.quemar_seg = float(m.float2)
		p.critico += float(m.get("criticalChance", 0.0)) if str(m.comportamiento) != "preciso" else 0.0
	p.radio *= radio_pct / 100.0
	p.escala *= sqrt(radio_pct / 100.0)
	p["dano"] = float(h.damage) * dano_pct / 100.0 * float(datos.get("damageCorrection", 100)) / 100.0 * float(rel.get("dano_mult", 1.0))
	p["empuje"] = float(p.empuje) * float(rel.get("empuje_mult", 1.0))
	return p

## Coloca un hechizo nuevo en la varita como lo haría un jugador ("auto-armar").
func colocar(s: int) -> bool:
	var h: Dictionary = Datos.hechizos.get(s, {})
	# mejora de nivel: misma familia, nivel menor
	for i in ranuras.size():
		var o: Dictionary = Datos.hechizos.get(ranuras[i], {})
		if not o.is_empty() and int(o.familia) == int(h.familia) and int(o.level) < int(h.level):
			ranuras[i] = s
			return true
	if huecos() == 0:
		return false
	var tipo := str(h.get("tipo", ""))
	if tipo == "modificador":
		# justo antes del primer proyectil que no tenga ya un modificador delante
		for i in ranuras.size():
			var o: Dictionary = Datos.hechizos.get(ranuras[i], {})
			if str(o.get("tipo", "")) == "proyectil":
				var antes := ranuras[i - 1] if i > 0 else -1
				var oa: Dictionary = Datos.hechizos.get(antes, {})
				if str(oa.get("tipo", "")) != "modificador":
					_insertar(i, s)
					return true
		_insertar(0, s)
		return true
	# proyectiles y pasivos: primer hueco libre, empezando por el final
	for i in range(ranuras.size() - 1, -1, -1):
		if ranuras[i] == 0:
			ranuras[i] = s
			return true
	return false

func _insertar(pos: int, s: int) -> void:
	# mueve a la derecha hasta el hueco libre más cercano
	var hueco := -1
	for j in range(pos, ranuras.size()):
		if ranuras[j] == 0:
			hueco = j
			break
	if hueco == -1:
		for j in range(pos - 1, -1, -1):
			if ranuras[j] == 0:
				ranuras.remove_at(j)
				ranuras.insert(pos - 1, s)
				return
		return
	ranuras.remove_at(hueco)
	ranuras.insert(pos, s)

func tiene_familia(f: int) -> int:
	for s in ranuras:
		var h: Dictionary = Datos.hechizos.get(s, {})
		if not h.is_empty() and int(h.familia) == f:
			return int(h.level)
	return 0
