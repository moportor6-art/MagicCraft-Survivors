extends Node
## 2.1.7: pociones automáticas. Cada poción se bebe sola cuando tu situación lo pide (Opciones > Automático).
##  - Curación (Sangre de hidra, Protectora, Emergencia): cuando tu vida baja del umbral (40 % por defecto),
##    eligiendo la que mejor cubre lo que te falta.
##  - Salvavidas (Invencibilidad, Invisibilidad, Petrificadora): si estás muy mal (vida < umbral/2) y rodeado,
##    o si no te queda curación.
##  - Mejoras permanentes (Agilidad, Cristal, Poder, Crítica, Reliquia, Roja, Azul, Cofre, Proliferativa, Cerrajera, Tamaño):
##    al momento: guardarlas no da nada.
##  - De situación: Despertar y Levitación con un jefe en pantalla; Midas con muchos enemigos cerca; Duplicadora con mucho
##    botín cerca; Conversión con la vida llena y un jefe; Maestro de llaves con 2 o más llaves; Agua sagrada y Lágrima
##    cuando sirven para quitar maldiciones; Descuento, Riqueza y Sacrificio justo antes de comprar al mercader.
##  - Nunca solas (decisiones tuyas o arriesgadas): Reforja, Renovación, Definitiva, Purificadora, Transformación y Caos.
## Modos: "inteligente" (todo lo anterior), "emergencia" (solo curación y salvavidas) y "no".
## Sin class_name (se carga con preload).

const CURA := ["hidra", "protectora", "emergencia"]
const SALVA := ["invencibilidad", "invisibilidad", "petrificadora"]
const YA := ["agilidad", "cristal", "poder", "critica", "reliquia", "roja", "azul", "cofre", "proliferativa", "cerrajera", "tamano"]
const TIENDA := ["descuento", "riqueza", "sacrificio"]
const NUNCA := ["reforja", "renovacion", "definitiva", "purificadora", "transformacion", "caos"]

var partida: Node
var _t := 0.0
var _espera := 0.0          # pausa entre dos pociones automáticas
var bebidas_auto := 0       # para las pruebas y el resumen

static func modo() -> String:
	return str(Opciones.v.get("pociones_auto", "inteligente"))

static func umbral() -> float:
	return clampf(float(Opciones.v.get("pociones_umbral", 40.0)), 10.0, 90.0) / 100.0

## Qué hace la poción con este efecto en modo automático (para el HUD y las Opciones)
static func categoria(efecto: String) -> String:
	if efecto in CURA: return "cura"
	if efecto in SALVA: return "salva"
	if efecto in YA: return "ya"
	if efecto in NUNCA: return "manual"
	return "situacion"

func _efecto(id: int) -> String:
	return str(Datos.pociones.get(id, {}).get("efecto", ""))

func _indice(efectos: Array) -> int:
	for i in partida.pociones.size():
		if _efecto(partida.pociones[i]) in efectos:
			return i
	return -1

func _beber(i: int) -> void:
	if i < 0:
		return
	bebidas_auto += 1
	_espera = 1.2
	partida.usar_pocion(i)

func paso(delta: float) -> void:
	_espera -= delta
	_t -= delta
	if _t > 0.0 or _espera > 0.0:
		return
	_t = 0.25
	var m := modo()
	if m == "no" or partida.pociones.is_empty() or partida.en_pausa or partida.terminada:
		return
	var j = partida.jugador
	if j == null or j.vida <= 0.0:
		return
	var vida: float = j.vida / maxf(1.0, j.vida_max)
	var cerca: Array = partida.enemigos_cerca(j.position, 5.0 * partida.PX)
	# 1) curación
	if vida < umbral():
		var i := _mejor_cura(j)
		if i >= 0:
			_beber(i)
			return
	# 2) salvavidas: muy mal y rodeado, o mal y sin curas
	if vida < umbral() * 0.5 and (cerca.size() >= 3 or _hay_jefe()) or (vida < umbral() and _indice(CURA) < 0 and cerca.size() >= 5):
		var s := _indice(["invencibilidad", "invisibilidad"])
		if s < 0 and vida < 0.2:
			s = _indice(["petrificadora"])
		if s >= 0:
			_beber(s)
			return
	if m != "inteligente":
		return
	# 3) mejoras permanentes: al momento
	var y := _indice(YA)
	if y >= 0:
		_beber(y)
		return
	# 4) de situación
	for k in partida.pociones.size():
		var id: int = partida.pociones[k]
		if _toca(_efecto(id), id, vida, cerca):
			_beber(k)
			return

func _mejor_cura(j) -> int:
	var falta: float = j.vida_max - j.vida
	var mejor := -1
	var puntos := -1.0
	for i in partida.pociones.size():
		var p: Dictionary = Datos.pociones.get(partida.pociones[i], {})
		var v := 0.0
		match str(p.get("efecto", "")):
			"hidra": v = (float(p.int1) + float(p.int2)) / 2.0
			"protectora": v = minf(falta, float(p.int1))
			"emergencia": v = falta
			_: continue
		# lo que cubre de lo que falta, sin desperdiciar mucho
		var util := minf(v, falta) - maxf(0.0, v - falta) * 0.3
		if util > puntos:
			puntos = util
			mejor = i
	return mejor

func _hay_jefe() -> bool:
	for e in partida.enemigos:
		if is_instance_valid(e) and e.vivo and e.es_jefe and not e.es_segador \
				and e.position.distance_to(partida.jugador.position) < 14.0 * partida.PX:
			return true
	return false

func _toca(ef: String, id: int, vida: float, cerca: Array) -> bool:
	var p: Dictionary = Datos.pociones.get(id, {})
	match ef:
		"despertar", "levitacion":
			return _hay_jefe() or cerca.size() >= 25
		"midas":
			return partida.enemigos_cerca(partida.jugador.position, 9.0 * partida.PX).filter(func(e): return e.vivo and not e.es_jefe).size() >= 12
		"duplicadora":
			var n := 0
			for b in partida.botin:
				if is_instance_valid(b.n) and b.tipo in ["oro", "exp", "corazon"] and b.n.position.distance_to(partida.jugador.position) < 10.0 * partida.PX:
					n += 1
			return n >= 15
		"conversion":
			return vida >= 0.9 and _hay_jefe()
		"maestro_llaves":
			return int(partida.llaves) >= 2
		"agua_sagrada":
			return not partida.maldiciones.is_empty()
		"lagrima":
			return partida.maldiciones.size() >= int(p.get("int1", 99))
	return false

## Justo antes de abrir la tienda del mercader: descuento, riqueza y sacrificio (con la vida alta)
func antes_de_tienda() -> void:
	if modo() != "inteligente":
		return
	var hecho := true
	while hecho:
		hecho = false
		for k in partida.pociones.size():
			var ef := _efecto(partida.pociones[k])
			var j = partida.jugador
			if (ef == "descuento" and not partida.descuento) or (ef == "riqueza" and int(partida.oro) >= 40) \
					or (ef == "sacrificio" and j.vida >= j.vida_max * 0.85):
				bebidas_auto += 1
				partida.usar_pocion(k)
				hecho = true
				break
