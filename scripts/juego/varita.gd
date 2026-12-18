class_name Varita
extends RefCounted
## Varita de Magicraft: ranuras que se leen de izquierda a derecha, maná, intervalo y recarga.
## Los modificadores afectan a todos los proyectiles que vienen después en el mismo lanzamiento.
## Ranuras secundarias: se cargan con su gatillo (matar, moverse, golpear...) y se disparan solas al llenarse.
## Habilidad especial: la del original (WandAbility), las que tienen sentido en un survivor.

const GATILLOS := {
	1: ["Al matar", "deathcharge"], 2: ["Al moverte", "movecharge"], 3: ["Al golpear", "spellhitcharge"],
	4: ["Quieto", "standcharge"], 5: ["Al lanzar", "castspellcharge"], 6: ["Golpe fuerte (45+)", "highdamage"],
	7: ["Crítico", "criticalhit"], 8: ["Al recibir daño", "takedamage"], 9: ["Con el tiempo", "timecharge"],
}
const APUNTADOS := ["cercano", "fuerte", "denso", "marcha"]
const NOMBRE_APUNTADO := {"cercano": "Al más cercano", "fuerte": "Al más fuerte", "denso": "Al grupo", "marcha": "Hacia donde caminas"}
## Habilidades del original que no tienen efecto en este survivor (retroceso, vuelo, varita larga, curar invocaciones...)
const HABILIDADES_SIN_EFECTO := [2, 3, 8, 9, 10, 17, 24, 25, 26]

var id := 0
var datos: Dictionary = {}
var ranuras: Array[int] = []
var secundarias: Array[int] = []
var bloqueadas: Array[bool] = []
var sec_bloqueadas: Array[bool] = []
var mp := 0.0
var mp_max := 50.0
var mp_regen := 10.0
var indice := 0
var espera := 0.0
var recargando := false
var progreso_recarga := 0.0   # 0..1 para el HUD
var _recarga_total := 0.0
var contadores: Dictionary = {}  # familia -> lanzamientos (Flecha de Bing, Bomba estelar)
var gatillo := 0
var ratio_gatillo := 0.0
var carga := 0.0
var carga_max := 0.0
var habilidad := 0
var apuntado := "cercano"
var _t_habilidad := 0.0
var quieto := false
var glob: Dictionary = {}   # efectos de "todas las varitas" que reparte la partida
var gastado := 0.0   # maná gastado (Piedra rúnica de Nairu)
var parati_t := 0.0
var parati_cargas := 0
var pasivos: Dictionary = {}  # pasivos colocados en la varita (comportamiento -> valor)

func _init(id_varita: int) -> void:
	id = id_varita
	datos = Datos.varitas.get(id, {})
	for s in datos.get("ranuras", []):
		ranuras.append(int(s))
	for s in datos.get("secundarias", []):
		secundarias.append(int(s) if Datos.hechizos.has(int(s)) else 0)
	for b in datos.get("bloqueadas", []):
		bloqueadas.append(bool(b))
	for b in datos.get("secundarias_bloqueadas", []):
		sec_bloqueadas.append(bool(b))
	gatillo = int(datos.get("gatillo", 0))
	ratio_gatillo = float(datos.get("PostSlotTriggerChargeRatio", 0))
	habilidad = int(datos.get("habilidad", 0))
	if habilidad in [19, 20]:
		_aleatorizar()
	recalcular({})
	mp = mp_max

func nombre() -> String:
	return str(datos.get("nombre", "Varita"))

func f(k: String) -> float:
	return float(datos.get(k, 0.0))

func bloqueada(i: int, secundaria: bool = false) -> bool:
	var l: Array[bool] = sec_bloqueadas if secundaria else bloqueadas
	return i < l.size() and l[i]

func recalcular(rel: Dictionary) -> void:
	var extra_pct := 0.0
	var extra_regen := 0.0
	var extra_pm := 0.0
	var regen_mult := 1.0
	pasivos = {}
	for k in ranuras.size():
		var s: int = ranuras[k]
		var h: Dictionary = Datos.hechizos.get(s, {})
		var c := str(h.get("comportamiento", ""))
		if str(h.get("tipo", "")) == "pasivo":
			pasivos[c] = float(h.get("float1", 0.0))
		match c:
			"reserva": extra_pct += float(h.float1)
			"serenidad": extra_regen += float(h.float1)
			"espiritu": regen_mult *= float(h.float1) / 100.0
			"capacidad": pasivos[c] = float(h.float2)
			"barrera":
				extra_pm += float(h.int2)
				pasivos[c] = float(h.float2)
			"martillo": pasivos[c] = float(h.float2)
			"prisma": pasivos[c] = float(h.int1) * 0.3
			"enredadera":
				var vacios := 0
				for j in range(k + 1, ranuras.size()):
					if ranuras[j] != 0:
						break
					vacios += 1
				extra_regen += float(datos.get("mpRecovery", 10)) * float(h.float1) / 100.0 * vacios
			"transformador": pasivos[c] = float(h.float3)
			"espadas_bian": pasivos[c] = [float(h.float1), float(h.float2)]
			"arpon_pasivo": pasivos[c] = float(h.float1)
			"resonancia": pasivos[c] = float(h.float1)
			"parati": pasivos[c] = [float(h.float2), int(h.int1), float(h.damage)]
			"nairu": pasivos[c] = [float(h.float2), int(h.int1), float(h.damage)]
			"ashir": pasivos[c] = float(h.damage)
			"modo_carga": pasivos[c] = float(h.get("int1", 3))
			"aumento_area":
				# el primer modificador a su derecha se aplica a todas las demás varitas (hasta su nivel)
				for j2 in range(k + 1, ranuras.size()):
					var hm: Dictionary = Datos.hechizos.get(ranuras[j2], {})
					if hm.is_empty():
						continue
					if str(hm.get("tipo", "")) == "modificador" and str(hm.get("comportamiento", "")) != "aumento_area" and (int(h.level) >= 3 or int(hm.get("level", 1)) <= int(h.level)):
						pasivos[c] = hm
					break
			"rompe_mov", "rompe_quieto", "rompe_tiempo", "rompe_lanzar": pasivos[c] = float(h.float1)
	mp_max = ((float(datos.get("maxMP", 50)) + extra_pm) * (1.0 + extra_pct / 100.0) * float(glob.get("pm_max", 1.0)) + float(rel.get("pm", 0))) * (1.0 + float(rel.get("pm_pct", 0.0)) / 100.0)
	mp_regen = (float(datos.get("mpRecovery", 10)) + extra_regen + float(rel.get("pm_regen", 0)) + float(glob.get("regen_suma", 0.0))) * regen_mult * maxf(0.1, 1.0 + float(rel.get("pm_regen_pct", 0.0)) / 100.0)
	if pasivos.has("transformador"):
		pasivos["carga_extra"] = mp_regen * float(pasivos.transformador)
		mp_regen = 0.0
	if habilidad == 11:
		mp_regen *= f("float1") / 100.0
	if habilidad == 31:
		mp_regen = 0.0
	mp = minf(mp, mp_max)
	_calcular_carga_max()

func _calcular_carga_max() -> void:
	carga_max = 0.0
	for s in secundarias:
		carga_max += float(Datos.hechizos.get(s, {}).get("mpCost", 0))
	for i in _virtuales():
		carga_max += float(Datos.hechizos.get(ranuras[i], {}).get("mpCost", 0))
	carga_max *= float(datos.get("costCorrection", 100)) / 100.0
	if carga_max <= 0.0 and (secundarias.any(func(x): return x != 0) or not _virtuales().is_empty()):
		carga_max = 10.0
	carga = minf(carga, maxf(carga_max, 0.0))

func huecos() -> int:
	var n := 0
	for i in ranuras.size():
		if ranuras[i] == 0 and not bloqueada(i):
			n += 1
	return n

func _tiempo_recarga() -> float:
	var t := float(datos.get("coolDown", 0.5))
	if pasivos.has("recarga_forzada"):
		t *= 0.6
	for s in ranuras:
		t += float(Datos.hechizos.get(s, {}).get("coolDownAddSubRevise", 0.0))
	return maxf(0.08, t)

## Suma carga a las ranuras secundarias si el evento es su gatillo.
func evento(tipo: int, cantidad: float = 1.0) -> void:
	if carga_max <= 0.0:
		return
	var ef := (1.0 + (float(glob.get("carga_sec", 0.0)) + float(pasivos.get("carga_extra", 0.0))) / 100.0)
	if gatillo == tipo:
		carga += ratio_gatillo * cantidad * ef
	# piedras rompelímites: movimiento (2), quieto (4), tiempo (9), lanzar (5)
	var piedra: String = {2: "rompe_mov", 4: "rompe_quieto", 9: "rompe_tiempo", 5: "rompe_lanzar"}.get(tipo, "")
	if piedra != "" and pasivos.has(piedra):
		carga += float(pasivos[piedra]) * cantidad * ef

## Avanza el tiempo. Si toca lanzar y hay objetivo, devuelve la lista de disparos a crear.
func actualizar(delta: float, hay_objetivo: bool, rel: Dictionary) -> Array:
	var regen := mp_regen
	if habilidad == 28 and quieto:
		regen *= f("float1") / 100.0
	mp = minf(mp_max, mp + regen * delta)
	if habilidad == 31:
		_t_habilidad += delta
		if _t_habilidad >= maxf(1.0, f("float1")):
			_t_habilidad = 0.0
			mp = mp_max
	evento(9, delta)
	if quieto:
		evento(4, delta)
	var disparos: Array = []
	if carga_max > 0.0 and carga >= carga_max and hay_objetivo:
		carga -= carga_max
		disparos.append_array(_lanzar_secundarias(rel))
	if espera > 0.0:
		espera -= delta
		if recargando:
			progreso_recarga = clampf(1.0 - espera / maxf(_recarga_total, 0.001), 0.0, 1.0)
		if espera > 0.0:
			return disparos
	if recargando:
		recargando = false
		progreso_recarga = 1.0
		if habilidad in [19, 20]:
			_aleatorizar()
	if not hay_objetivo:
		return disparos
	disparos.append_array(_lanzar(rel))
	return disparos

const GATILLOS_DER := ["dueto", "fuegos", "enredo", "eco"]

## Lee una lista de ranuras desde i y saca hasta "por_sacar" proyectiles con sus modificadores.
func _sacar(lista: Array[int], i: int, por_sacar: int, saltar: Array = []) -> Dictionary:
	var n := lista.size()
	var mods: Array = []
	var copias := 0
	var salva_extra := 0
	var salva_coste := 100.0
	var salva_angulo := 0.0
	var grupo: Array = []
	# 2.0: Aumento de área de otras varitas
	for par in glob.get("mods_area", []):
		if par[1] != self:
			mods.append(par[0])
	var intervalo := 0.0
	var coste := 0.0
	var gatillo_der: Dictionary = {}
	var ascender := false
	var abaratar := 0.0
	# 2.1.18.4: un gatillo (Dueto, Fuegos artificiales, Enredo, Eco) justo a la derecha del último hechizo sacado
	# también se lee, con su hechizo de la derecha. Antes el bucle paraba al sacar el hechizo de la izquierda y el
	# gatillo se leía en el siguiente lanzamiento como un modificador suelto: estos cuatro no funcionaban nunca.
	while i < n and (por_sacar > 0 or not gatillo_der.is_empty() or (not grupo.is_empty() and _gatillo_en(lista, i))):
		var idx := i
		var s: int = lista[i]
		i += 1
		if s == 0 or saltar.has(idx):
			continue
		var h: Dictionary = Datos.hechizos.get(s, {})
		var tipo := str(h.get("tipo", ""))
		intervalo += float(h.get("shootIntervalAddSubRevise", 0.0))
		if tipo == "pasivo":
			continue
		var c := float(h.get("mpCost", 0))
		if abaratar > 0.0 and tipo != "modificador":
			c *= abaratar
			abaratar = 0.0
		coste += c
		if tipo == "modificador":
			match str(h.comportamiento):
				"salva", "dispersion":
					por_sacar += int(h.int1)
					salva_extra += int(h.int1)
					if str(h.comportamiento) == "salva":
						salva_coste = float(h.float1)
						salva_angulo += float(h.int2)
					else:
						salva_angulo += float(h.angle)
				"multiple":
					copias += int(h.int1)
				"mimico":
					copias += 1
				"ascenso":
					ascender = true
					if not grupo.is_empty():
						grupo[-1].h = _subir_nivel(grupo[-1].h)
				"cadena":
					abaratar = float(h.int1) / 100.0
				_:
					if str(h.comportamiento) in GATILLOS_DER and not grupo.is_empty():
						gatillo_der = h
					else:
						mods.append(h)
			continue
		if ascender:
			h = _subir_nivel(h)
			ascender = false
		if not gatillo_der.is_empty():
			# el hechizo de la derecha viaja dentro del de la izquierda
			grupo[-1].cargas.append({"h": h, "mods": mods.duplicate(), "trig": gatillo_der})
			gatillo_der = {}
			continue
		grupo.append({"h": h, "mods": mods.duplicate(), "copias": copias, "cargas": []})
		# 2.1.18.4: el Grimorio autómata registra el primer hechizo de ataque a su derecha y es lo que lanza
		if str(h.get("comportamiento", "")) == "inv_grimorio":
			for j in range(i, n):
				var hd: Dictionary = Datos.hechizos.get(lista[j], {})
				if str(hd.get("tipo", "")) == "proyectil":
					grupo[-1]["registro"] = hd
					break
			# sin nada a su derecha lanza Balas mágicas (también con los modificadores que lleve delante)
			if not grupo[-1].has("registro") and Datos.hechizos.has(10011):
				grupo[-1]["registro"] = Datos.hechizos[10011]
		copias = 0
		por_sacar -= 1
	if salva_extra > 0 and grupo.size() > 1:
		var base := coste / grupo.size()
		coste += base * (salva_coste / 100.0 - 1.0) * mini(salva_extra, grupo.size() - 1)
	return {"grupo": grupo, "i": i, "coste": coste, "intervalo": intervalo, "salva_angulo": salva_angulo}

## ¿Hay un gatillo en la ranura i (saltando huecos vacíos)?
func _gatillo_en(lista: Array[int], i: int) -> bool:
	while i < lista.size():
		if lista[i] != 0:
			var h: Dictionary = Datos.hechizos.get(lista[i], {})
			return str(h.get("tipo", "")) == "modificador" and str(h.get("comportamiento", "")) in GATILLOS_DER
		i += 1
	return false

func _subir_nivel(h: Dictionary) -> Dictionary:
	var ids: Array = Datos.familias.get(int(h.familia), [])
	for x in ids:
		if int(Datos.hechizos[x].level) == int(h.level) + 1:
			return Datos.hechizos[x]
	return h

## Piedras rompelímites: el hueco de su derecha pasa a ser una ranura secundaria con su gatillo.
func _virtuales() -> Array:
	var res: Array = []
	for i in ranuras.size() - 1:
		var c := str(Datos.hechizos.get(ranuras[i], {}).get("comportamiento", ""))
		if c.begins_with("rompe_"):
			res.append(i + 1)
	return res

func coste_pm_mult(rel: Dictionary) -> float:
	return float(datos.get("costCorrection", 100)) / 100.0 * float(rel.get("coste_pm", 1.0)) * float(glob.get("coste_pm", 1.0))

func _lanzar(rel: Dictionary) -> Array:
	var n := ranuras.size()
	if n == 0:
		return []
	var r := _sacar(ranuras, indice, int(datos.get("shootCount", 1)), _virtuales())
	var coste := float(r.coste) * coste_pm_mult(rel)
	# 2.1.23: pasivas abisales: Eco del abismo (hechizo gratis) y Sobrecarga arcana (+15 % con maná lleno)
	rel["_mult_abisal"] = 1.15 if rel.get("ab_sobrecarga", false) and mp >= mp_max * 0.98 else 1.0
	var eco = rel.get("eco")
	if eco is Dictionary and bool(eco.listo) and (r.grupo as Array).size() > 0:
		eco.listo = false
		coste = 0.0
	if (r.grupo as Array).size() > 0 and mp < minf(coste, mp_max):
		# Orbe energizante (Battery): otra varita puede prestar su maná
		var prestamo: Varita = glob.get("bateria", null)
		if prestamo != null and prestamo != self and prestamo.mp >= coste - mp:
			prestamo.mp -= coste - mp
			mp = coste
		else:
			return []
	mp = maxf(0.0, mp - coste)
	gastado += coste
	indice = int(r.i)
	var intervalo := float(datos.get("shootInterval", 0.2)) + float(r.intervalo)
	if indice >= n:
		indice = 0
		recargando = true
		_recarga_total = _tiempo_recarga() * float(rel.get("recarga", 1.0))
		espera = maxf(0.03, intervalo) + _recarga_total
		progreso_recarga = 0.0
	else:
		espera = maxf(0.03, intervalo)
	if habilidad == 5 and randf() * 100.0 < f("float1"):
		# Varita ondulante: recarga al instante y maná lleno
		espera = 0.03
		mp = mp_max
	return _crear_disparos(r, rel)

func _lanzar_secundarias(rel: Dictionary) -> Array:
	var r := _sacar(secundarias, 0, 999)
	var res := _crear_disparos(r, rel)
	# ranuras convertidas por las piedras rompelímites
	var virt := _virtuales()
	if not virt.is_empty():
		var lista: Array[int] = []
		for i in virt:
			lista.append(ranuras[i])
		res.append_array(_crear_disparos(_sacar(lista, 0, 999), rel))
	return res

func _crear_disparos(r: Dictionary, rel: Dictionary) -> Array:
	var disparos: Array = []
	for g in r.grupo:
		evento(5)
		var p := _parametros(g.h, g.mods, rel)
		if g.has("registro"):
			p["registro"] = _parametros(g.registro, g.mods, rel)
		p["angulo_extra"] = float(r.salva_angulo) + float(datos.get("angle", 0))
		var cargas: Array = []
		for cg in g.get("cargas", []):
			var q := _parametros(cg.h, cg.mods, rel)
			q["varita"] = self
			cargas.append({"p": q, "trig": str(cg.trig.comportamiento), "i1": int(cg.trig.int1), "i2": int(cg.trig.int2), "i3": int(cg.trig.int3), "f1": float(cg.trig.float1), "f2": float(cg.trig.float2)})
		p["cargas"] = cargas
		if pasivos.has("uniforme"):
			p["uniforme"] = true
		if pasivos.has("a_distancia"):
			p["a_distancia"] = true
		_bonus_por_contador(g.h, p)
		_aplicar_habilidad(p, g.h)
		for c in 1 + int(g.copias):
			var q := p.duplicate()
			q["retraso"] = c * 0.06
			disparos.append(q)
	return disparos

func _aplicar_habilidad(p: Dictionary, h: Dictionary) -> void:
	p["varita"] = self
	match habilidad:
		1, 21, 22:
			# Cetro tricolor / Ramillete radiante / Caleidoscopio: efecto aleatorio
			var fuerte := habilidad == 22
			match randi() % 3:
				0: p.congelar = maxf(float(p.congelar), 1.2 if fuerte else 0.6)
				1:
					p.quemar = maxf(float(p.quemar), 60.0 if fuerte else 30.0)
					p.quemar_seg = maxf(float(p.quemar_seg), 3.0)
				2: p["lento"] = 2.5 if fuerte else 1.5
		4:
			if float(p.orbita_radio) > 0:
				p.orbita_radio = float(p.orbita_radio) * randf_range(0.5, 1.8)
		6: p["invertir"] = true
		7:
			if float(h.get("mpCost", 0)) < f("int1"):
				p.dano = float(p.dano) * (1.0 + f("float1") / 100.0)
		23: p["prob_cristal"] = f("float1")
		27: p["prob_moneda"] = f("float1")
		29: p["cuatro_direcciones"] = true

func _aleatorizar() -> void:
	# Bolsa del brujo / Bastón del coleccionista: hechizos aleatorios en cada recarga
	var ids: Array = []
	for k in Datos.hechizos:
		var h: Dictionary = Datos.hechizos[k]
		if habilidad == 19 and int(h.level) != 1:
			continue
		ids.append(k)
	for i in ranuras.size():
		if not bloqueada(i):
			ranuras[i] = ids[randi() % ids.size()] if randf() < 0.85 else 0

func _bonus_por_contador(h: Dictionary, p: Dictionary) -> void:
	var fam := int(h.familia)
	match str(h.comportamiento):
		"flecha", "bomba":
			contadores[fam] = int(contadores.get(fam, 0)) + 1
			if contadores[fam] > int(h.int1):
				contadores[fam] = 0
				p["cantidad"] = int(p.cantidad) + int(h.int2)
				if str(h.comportamiento) == "flecha":
					p["dano"] = float(p.dano) * 2.0
					p["escala"] = 1.8

## Junta hechizo + modificadores + varita + reliquias en un solo paquete de parámetros.
func _parametros(h: Dictionary, mods: Array, rel: Dictionary) -> Dictionary:
	var dano_pct := 100.0
	var p := {
		"hechizo": int(h.id), "familia": int(h.familia), "comp": str(h.comportamiento),
		"velocidad": float(h.speed) * float(rel.get("vel_proy", 1.0)), "duracion": float(h.duration), "radio": float(h.radius),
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
	var radio_pct := 100.0 + float(rel.get("area", 0)) + float(glob.get("radio", 0.0))
	# 2.1.25: entrenamiento y mercader: duración de proyectiles y proyectiles extra (las invocaciones no se multiplican)
	p.duracion = float(p.duracion) * (1.0 + float(rel.get("duracion_proy", 0.0)) / 100.0)
	if str(h.get("tipo", "")) != "invocacion":
		p.cantidad = int(p.cantidad) + int(rel.get("cantidad_extra", 0))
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
			"limo": p["lento"] = float(m.float1)
			"veneno":
				p.quemar = maxf(float(p.quemar), float(m.int1) * 0.5)
				p.quemar_seg = maxf(float(p.quemar_seg), float(m.float1))
				p["veneno"] = true
			"cadena_rayos":
				p["cadena_dano"] = float(p.get("cadena_dano", 0.0)) + float(m.int1)
				p["cadena_cada"] = float(m.float1)
			"suspension": p["suspender"] = float(p.get("suspender", 0.0)) + float(m.float1)
			"trueno": p["trueno"] = [float(m.float1), float(m.float2), float(m.float3)]
			"ahorro":
				p.duracion *= float(m.float2) / 100.0
				dano_pct *= float(m.float3) / 100.0
			"atraccion": p["atraccion"] = [float(m.float1), int(m.int2)]
			"aluvion":
				radio_pct *= float(m.float1) / 100.0
				dano_pct += float(m.float2) * 0.5
			"autorrastreo":
				p.orbita = p.duracion + float(m.float2)
				p.orbita_radio = 2.2
			"teleporte_final": p["teleporte"] = true
			"orbita_libre":
				p.orbita = p.duracion + float(m.float3)
				p.orbita_radio = randf_range(1.2, 4.0)
			"caida": p["caida"] = float(m.float1)
			"refraccion":
				dano_pct *= float(m.float2) / 100.0
				p.rebotes += int(m.int1)
			"sobrecarga": dano_pct += float(m.float1)
			"expansion":
				radio_pct += float(m.float1) * 0.5
				p.escala *= 1.0 + float(m.float1) / 300.0
			"inverso":
				p["invertir"] = true
				p.velocidad += float(m.float1)
			"distorsion":
				var antes := float(p.velocidad)
				p.velocidad *= float(m.float1) / 100.0
				p.duracion += (antes - float(p.velocidad)) * float(m.float2)
			"colapso": p["colapso"] = float(m.float2)
			"teleporte_medio":
				p["teleporte_medio"] = true
				p.duracion += float(m.float2)
			"parasito", "suero", "cordon", "fusion", "explosion_cadaver", "esencia", "indomable", "enlace":
				if not p.has("inv_mods"):
					p["inv_mods"] = []
				p.inv_mods.append(m)
		p.critico += float(m.get("criticalChance", 0.0)) if str(m.comportamiento) != "preciso" else 0.0
	p.radio *= radio_pct / 100.0
	p.escala *= sqrt(radio_pct / 100.0)
	if pasivos.has("capacidad"):
		dano_pct *= float(pasivos.capacidad) / 100.0
	var base_dano := float(h.damage) + float(pasivos.get("prisma", 0.0))
	p["dano"] = base_dano * dano_pct / 100.0 * float(datos.get("damageCorrection", 100)) / 100.0 * float(rel.get("dano_mult", 1.0)) * float(rel.get("_mult_abisal", 1.0))
	if str(h.get("tipo", "")) == "invocacion":
		p["invocacion"] = true
		p["vida_inv"] = float(h.get("vida_inv", 60))
	p["empuje"] = float(p.empuje) * float(rel.get("empuje_mult", 1.0))
	return p

## Coloca un hechizo nuevo en la varita como lo haría un jugador ("auto-armar").
## 2.1.18.3: modificadores que solo afectan a invocaciones (en el original igual): delante de un proyectil no hacen nada
const SOLO_INVOCACION := ["parasito", "suero", "cordon", "fusion", "explosion_cadaver", "esencia", "indomable", "enlace"]

static func solo_invocacion(h: Dictionary) -> bool:
	return str(h.get("tipo", "")) == "modificador" and str(h.get("comportamiento", "")) in SOLO_INVOCACION

func tiene_invocacion() -> bool:
	for lista in [ranuras, secundarias]:
		for s in lista:
			if str(Datos.hechizos.get(s, {}).get("tipo", "")) == "invocacion":
				return true
	return false

func colocar(s: int) -> bool:
	var h: Dictionary = Datos.hechizos.get(s, {})
	# mejora de nivel: misma familia, nivel menor (en ranuras normales o secundarias)
	for lista in [ranuras, secundarias]:
		for i in lista.size():
			var o: Dictionary = Datos.hechizos.get(lista[i], {})
			if not o.is_empty() and int(o.familia) == int(h.familia) and int(o.level) < int(h.level):
				lista[i] = s
				_calcular_carga_max()
				return true
	if huecos() == 0:
		# si hay ranuras secundarias libres, el hechizo va ahí
		for i in secundarias.size():
			if secundarias[i] == 0 and not bloqueada(i, true):
				secundarias[i] = s
				_calcular_carga_max()
				return true
		return false
	var tipo := str(h.get("tipo", ""))
	if tipo == "modificador":
		# los de invocación van delante de una invocación (delante de un proyectil no harían nada)
		var destinos := ["invocacion"] if solo_invocacion(h) else ["proyectil", "invocacion"]
		for i in ranuras.size():
			var o: Dictionary = Datos.hechizos.get(ranuras[i], {})
			if str(o.get("tipo", "")) in destinos:
				var oa: Dictionary = Datos.hechizos.get(ranuras[i - 1] if i > 0 else -1, {})
				if str(oa.get("tipo", "")) != "modificador":
					if _insertar(i, s):
						return true
		return _poner_en_hueco(s, false)
	return _poner_en_hueco(s, true)

func _poner_en_hueco(s: int, desde_final: bool) -> bool:
	var orden: Array = range(ranuras.size() - 1, -1, -1) if desde_final else range(ranuras.size())
	for i in orden:
		if ranuras[i] == 0 and not bloqueada(i):
			ranuras[i] = s
			return true
	return false

func _insertar(pos: int, s: int) -> bool:
	# hueco libre a la derecha (sin cruzar ranuras bloqueadas): todo se corre un lugar
	var hueco := -1
	for j in range(pos, ranuras.size()):
		if bloqueada(j):
			break
		if ranuras[j] == 0:
			hueco = j
			break
	if hueco == -1:
		return false
	for j in range(hueco, pos, -1):
		ranuras[j] = ranuras[j - 1]
	ranuras[pos] = s
	return true

func tiene_familia(fam: int) -> int:
	for lista in [ranuras, secundarias]:
		for s in lista:
			var h: Dictionary = Datos.hechizos.get(s, {})
			if not h.is_empty() and int(h.familia) == fam:
				return int(h.level)
	return 0

## Texto para el editor: lanzamientos de la cadena con su coste.
func vista_previa(rel: Dictionary) -> String:
	var lineas: Array = []
	var i := 0
	var guard := 0
	while i < ranuras.size() and guard < 20:
		guard += 1
		var r := _sacar(ranuras, i, int(datos.get("shootCount", 1)))
		if (r.grupo as Array).is_empty():
			break
		var nombres: Array = []
		var inutiles: Array = []
		for g in r.grupo:
			var t := str(g.h.nombre)
			if not (g.mods as Array).is_empty():
				t += " (+%d mod.)" % (g.mods as Array).size()
			# 2.1.18.3: avisa de los modificadores que no hacen nada sobre este hechizo
			if str(g.h.get("tipo", "")) != "invocacion":
				for m in g.mods:
					if solo_invocacion(m):
						inutiles.append(str(m.nombre))
			if int(g.copias) > 0:
				t += " ×%d" % (1 + int(g.copias))
			for cg in g.get("cargas", []):
				t += " → %s: %s" % [str(cg.trig.nombre), str(cg.h.nombre)]
			nombres.append(t)
		lineas.append("%d. %s · %d PM" % [lineas.size() + 1, ", ".join(nombres), roundi(float(r.coste) * coste_pm_mult(rel))])
		if not inutiles.is_empty():
			lineas.append("   Ojo: sin efecto aquí (solo sirve con invocaciones): %s" % ", ".join(inutiles))
		i = int(r.i)
	if lineas.is_empty():
		return "Sin hechizos de ataque: la varita no lanzará nada."
	return "\n".join(lineas)
