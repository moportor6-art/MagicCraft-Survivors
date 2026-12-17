extends Node2D
## Eventos del mapa (0.9): altar, estatua, cofre maldito y sala de desafío.
## Sin class_name: se carga con preload (la APK 0.2 no conoce clases nuevas).

const PX := 64.0
const RADIO := {"convertidora": 1.4, "todo_en_uno": 1.3, "cofre_pinchos": 1.1, "espantapajaros": 1.0, "npc_encerrado": 1.5, "cofre_cerrado": 1.1, "sintetizador": 1.3, "refundidor": 1.3, "bendicion_sangre": 1.3, "tienda_pociones": 1.4, "manantial": 1.5, "bayas": 1.1, "caja_fuerte": 1.1, "lenguas": 1.1, "reciclador": 1.5, "visitante": 1.4, "altar_maldito": 1.4, "mercader": 1.5, "altar": 1.6, "estatua": 1.3, "cofre_maldito": 1.1, "desafio": 5.0}
const COLOR := {"convertidora": Color(1.0, 0.55, 0.45), "todo_en_uno": Color(0.5, 0.95, 1.0), "cofre_pinchos": Color(0.95, 0.75, 0.45), "espantapajaros": Color(0.9, 0.85, 0.6), "npc_encerrado": Color(1.0, 0.9, 0.55), "cofre_cerrado": Color(1.0, 0.8, 0.3), "sintetizador": Color(0.6, 0.9, 1.0), "refundidor": Color(0.8, 0.7, 1.0), "bendicion_sangre": Color(1.0, 0.25, 0.3), "tienda_pociones": Color(1.0, 0.5, 0.8), "manantial": Color(0.4, 0.8, 1.0), "bayas": Color(0.9, 0.3, 0.5), "caja_fuerte": Color(1.0, 0.85, 0.3), "lenguas": Color(0.8, 0.4, 0.7), "reciclador": Color(0.5, 1.0, 0.7), "visitante": Color(1.0, 0.8, 0.4), "altar_maldito": Color(0.85, 0.2, 0.45), "mercader": Color(0.45, 1.0, 0.55), "altar": Color(0.45, 0.85, 1.0), "estatua": Color(1.0, 0.85, 0.35), "cofre_maldito": Color(0.75, 0.3, 1.0), "desafio": Color(1.0, 0.35, 0.3)}
const BENDICIONES := [
	["dano", 12.0, "+12 % de daño"],
	["vida", 20.0, "+20 de vida máxima"],
	["velocidad", 10.0, "+10 % de velocidad"],
	["critico", 8.0, "+8 % de crítico"],
]

var partida: Node = null
var tipo := "altar"
var progreso := 0.0
var activo := false
var tiempo_desafio := 0.0
var _spawn := 0.0
var _hecho := false
var _t := 0.0
var _lbl: Label
var _spr: Sprite2D
var npc: Dictionary = {}

func _ready() -> void:
	# 2.1.1: antes z_index -1 los dejaba debajo del suelo (invisibles). En la capa de decorado ya quedan bajo los enemigos.
	z_index = 0
	_spr = Sprite2D.new()
	match tipo:
		"altar":
			_spr.texture = Datos.tex("res://assets/mapa/eventos/altar.png")
		"estatua":
			_spr.texture = Datos.tex("res://assets/mapa/eventos/estatua.png")
		"cofre_maldito":
			_spr.texture = Datos.tex("res://assets/iconos/recompensa/0.png")
			_spr.modulate = Color(0.75, 0.45, 1.0)
		"mercader":
			_spr.texture = Datos.tex("res://assets/npc/mercader.png")
		"visitante":
			_spr.texture = Datos.tex("res://assets/npc/retratos/%d.png" % int(npc.get("id", 101)))
		"manantial":
			var fuente: String = {"cripta": "T0", "cripta_honda": "T0", "ruinas": "T6", "ruinas_cristal": "T6", "templo": "T9", "templo_azul": "T9", "abismo": "T11", "abismo_hondo": "T11"}.get(str(partida.mapa.get("tema", "")), "T3")
			_spr.texture = Datos.tex("res://assets/mapa/trampas/SO17_1Base_%s.png" % fuente)
		"cofre_cerrado":
			_spr.texture = Datos.tex("res://assets/iconos/recompensa/0.png")
			_spr.modulate = Color(1.0, 0.85, 0.5)
		"sintetizador", "refundidor":
			_spr.texture = Datos.tex("res://assets/mapa/trampas/SO15.png")
			_spr.modulate = COLOR[tipo]
		"bendicion_sangre":
			_spr.texture = Datos.tex("res://assets/mapa/eventos/altar.png")
			_spr.modulate = Color(1.0, 0.35, 0.35)
		"tienda_pociones":
			_spr.texture = Datos.tex("res://assets/npc/mercader.png")
			_spr.modulate = Color(1.0, 0.75, 0.9)
		"bayas":
			_spr.texture = Datos.tex("res://assets/iconos/recursos/31.png")
			_spr.modulate = Color(1.0, 0.6, 0.8)
		"caja_fuerte":
			_spr.texture = Datos.tex("res://assets/iconos/recompensa/0.png")
			_spr.modulate = Color(1.0, 0.9, 0.5)
		"lenguas":
			_spr.texture = Datos.icono_pocion(1)
		"reciclador":
			_spr.texture = Datos.tex("res://assets/npc/mercader.png")
			_spr.modulate = Color(0.7, 1.0, 0.8)
		"altar_maldito":
			_spr.texture = Datos.tex("res://assets/mapa/eventos/altar.png")
			_spr.modulate = Color(1.0, 0.4, 0.55)
		# 2.1.16: objetos de mapa del original
		"convertidora":
			_spr.texture = Datos.tex("res://assets/mapa/objetos/SO226_Main.png")
		"todo_en_uno":
			_spr.texture = Datos.tex("res://assets/mapa/trampas/SO15.png")
			_spr.modulate = COLOR[tipo]
		"cofre_pinchos":
			_spr.texture = Datos.tex("res://assets/mapa/objetos/SO4_2_Close_Default.png")
		"espantapajaros":
			_spr.texture = Datos.tex("res://assets/mapa/objetos/SO36_Close.png")
		"npc_encerrado":
			_spr.texture = Datos.tex("res://assets/npc/retratos/%d.png" % int(npc.get("id", 401)))
			_spr.modulate = Color(0.75, 0.75, 0.8)
	if _spr.texture:
		var t := _spr.texture
		_spr.scale = Vector2.ONE * ((2.2 if tipo in ["mercader", "visitante"] else 1.6) * PX / maxf(t.get_width(), t.get_height()))
		_spr.offset = Vector2(0, -t.get_height() * 0.4)
		add_child(_spr)
	_lbl = Label.new()
	_lbl.add_theme_font_size_override("font_size", 18)
	_lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.1))
	_lbl.add_theme_constant_override("outline_size", 6)
	_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl.size = Vector2(260, 30)
	_lbl.position = Vector2(-130, -2.4 * PX if tipo != "desafio" else -RADIO.desafio * PX - 34)
	add_child(_lbl)
	if tipo == "mercader":
		tiempo_desafio = 120.0
	_texto()

func coste_estatua() -> int:
	return 15 + int(partida.get_meta("estatuas_usadas", 0)) * 12

func _texto() -> void:
	match tipo:
		"convertidora": _lbl.text = "Convertidora de reliquias (%s)" % ("gratis" if _usos_convertidora() == 0 else "%d PS" % (_usos_convertidora() * 20))
		"todo_en_uno": _lbl.text = "Todo en uno: 3 hechizos → 1 mejor"
		"cofre_pinchos": _lbl.text = "Cofre con pinchos"
		"espantapajaros": _lbl.text = "Medidor de daño: %s" % ("encendido" if partida.medidor_dps else "apagado")
		"npc_encerrado": _lbl.text = "Libera a %s: quédate dentro" % str(npc.get("nombre", "")) if progreso < 1.0 else ""
		"cofre_cerrado": _lbl.text = "Cofre cerrado: necesita una llave"
		"sintetizador": _lbl.text = "Sintetizador: fusiona hechizos de la bolsa"
		"refundidor": _lbl.text = "Refundidor: reforja la bolsa"
		"bendicion_sangre": _lbl.text = "Altar de sangre: 25 % de tu vida máx. por 2 cofres"
		"tienda_pociones": _lbl.text = "Tienda de pociones"
		"manantial": _lbl.text = "Manantial"
		"bayas": _lbl.text = "Bayas silvestres"
		"caja_fuerte": _lbl.text = "Caja fuerte"
		"lenguas": _lbl.text = "Lenguas carroñeras"
		"reciclador": _lbl.text = "Reciclador: vende o recicla hechizos"
		"visitante": _lbl.text = "%s: %s" % [str(npc.get("nombre", "")), str(npc.get("desc_regalo", ""))]
		"altar_maldito": _lbl.text = "Altar maldito: una maldición por un cofre"
		"mercader": _lbl.text = "Mercader (se va en %d s)" % ceili(tiempo_desafio)
		"altar": _lbl.text = "Altar: quédate dentro"
		"estatua": _lbl.text = "Estatua: %d ● por una bendición" % coste_estatua()
		"cofre_maldito": _lbl.text = "Cofre maldito"
		"desafio": _lbl.text = "Desafío: entra al círculo" if not activo else "¡Aguanta! %d" % ceili(tiempo_desafio)

var _avisado := false

## 2.1.15: por qué no conviene aceptar este evento ahora ("" = sí conviene o los eventos van "siempre")
func _no_conviene() -> String:
	if str(Opciones.v.get("eventos_auto", "inteligente")) != "inteligente":
		return ""
	var j = partida.jugador
	var vida: float = j.vida / maxf(1.0, j.vida_max)
	var malds: int = partida.maldiciones.size()
	match tipo:
		"altar_maldito":
			if vida < 0.5: return "vida baja"
			if malds >= 3: return "ya llevas %d maldiciones" % malds
		"cofre_maldito":
			if vida < 0.7: return "vida baja para 3 élites"
			if malds >= 3: return "ya llevas %d maldiciones" % malds
		"bendicion_sangre":
			if vida < 0.6: return "vida baja"
		"estatua":
			if partida.oro < coste_estatua() + 10: return "te dejaría sin oro"
		"desafio":
			if vida < 0.5: return "vida baja"
	return ""

func _nombre_corto() -> String:
	return {"altar_maldito": "Altar maldito", "cofre_maldito": "Cofre maldito", "bendicion_sangre": "Altar de sangre", "estatua": "Estatua", "desafio": "Desafío"}.get(tipo, tipo)

func radio_px() -> float:
	return float(RADIO.get(tipo, 1.5)) * PX

## Devuelve false cuando el evento terminó.
func actualizar(delta: float) -> bool:
	if _hecho:
		return false
	_t += delta
	var dentro: bool = partida.pos_jugador().distance_to(position) < radio_px()
	# 2.1.15: eventos inteligentes: los peligrosos no se aceptan solos si vas mal (sal y vuelve a entrar para reintentar)
	if tipo in ["altar_maldito", "cofre_maldito", "bendicion_sangre", "estatua"] or (tipo == "desafio" and not activo):
		if not dentro:
			_avisado = false
		elif _avisado:
			return true
		else:
			var por_que := _no_conviene()
			if por_que != "":
				_avisado = true
				partida.hud.nota("%s: no lo acepto (%s)" % [_nombre_corto(), por_que], null, Color(1.0, 0.8, 0.5))
				return true
	match tipo:
		"mercader":
			# se abre al entrar; para volver a abrir hay que salir y entrar
			if dentro and not activo:
				activo = true
				partida.abrir_tienda(self)
			elif not dentro:
				activo = false
			if tiempo_desafio > 0.0:
				tiempo_desafio -= delta
				_texto()
				if tiempo_desafio <= 0.0:
					_fin("El mercader se ha ido")
		"cofre_cerrado":
			if dentro and not activo:
				activo = true
				if partida.usar_llave():
					partida.cofres_pendientes += 2
					partida.oro += 15
					_fin("Cofre abierto: 2 cofres y 15 monedas")
				else:
					partida.hud.aviso("Necesitas una llave (las sueltan élites y jefes)")
			elif not dentro:
				activo = false
		"sintetizador":
			if dentro:
				_fin(_sintetizar())
		"refundidor":
			if dentro:
				for k in partida.bolsa.size():
					var h: Dictionary = Datos.hechizos[partida.bolsa[k]]
					if str(h.get("comportamiento", "")) != "material":
						partida.bolsa[k] = partida.hechizo_al_azar(int(h.level), partida.bolsa[k])
				_fin("Bolsa reforjada" if not partida.bolsa.is_empty() else "La bolsa estaba vacía")
		"bendicion_sangre":
			if dentro:
				if partida.jugador.vida_max < 40.0:
					_fin("El altar no acepta tan poca sangre")
				else:
					partida.vida_permanente -= partida.jugador.vida_max * 0.25
					partida._recalcular_reliquias()
					partida.cofres_pendientes += 2
					_fin("Sacrificio aceptado: 2 cofres")
		"tienda_pociones":
			if dentro and not activo:
				activo = true
				partida.abrir_tienda(self, false, true)
			elif not dentro:
				activo = false
		"manantial":
			if dentro:
				partida.jugador.curar(partida.jugador.vida_max * float(Datos.lab("manantial")) / 100.0)
				_fin("El manantial te restaura")
		"bayas":
			if dentro:
				partida.jugador.curar(float(Datos.lab("bayas")) * 5.0)
				_fin("¡Bayas!")
		"caja_fuerte":
			if dentro:
				for i in 25:
					partida._soltar("oro", position + Vector2.from_angle(i * 0.7) * 50.0, 1)
				_fin("Caja fuerte abierta")
		"lenguas":
			if dentro:
				partida.dar_pocion(partida._pocion_al_azar())
				_fin("Lenguas carroñeras: una poción")
		"reciclador":
			if dentro and not activo:
				activo = true
				partida.abrir_tienda(self, true)
			elif not dentro:
				activo = false
		"visitante":
			if dentro:
				partida.cinematica("npc:%d" % int(npc.get("id", 0)))
				_regalo_npc()
				var fr: Array = npc.get("frases", [])
				_fin("")
				# 2.1.4: la frase sale en un bocadillo de cómic sobre el NPC (antes se salía de la pantalla del móvil)
				partida.hud.bocadillo(str(npc.get("nombre", "")), str(fr[randi() % fr.size()]) if not fr.is_empty() else "...", position)
		"convertidora":
			# como SpecialObj226RelicReroller: la primera vez gratis y luego 20 PS más cada vez; cambia una reliquia
			# por otra de la misma rareza (aquí la última que cogiste que no sea del personaje)
			if dentro and not activo:
				activo = true
				var msg := _convertir_reliquia()
				partida.hud.nota(msg, null, COLOR[tipo])
				_texto()
			elif not dentro:
				activo = false
		"todo_en_uno":
			if dentro:
				_fin(_todo_en_uno())
		"cofre_pinchos":
			# como SpecialObj4_2: al tocarlo se abre y suelta un hechizo
			if dentro:
				var nv := clampi(1 + int(partida.minuto() / 10.0), 1, 3)
				var id: int = partida.hechizo_al_azar(nv)
				partida.guardar_hechizo(id)
				_fin("Cofre con pinchos: " + str(Datos.hechizos[id].nombre))
		"espantapajaros":
			# como SpecialObj36: el interruptor enciende el medidor de daño; con Espantapájaros avanzado también se apaga
			# y da el detalle por hechizo
			if dentro and not activo:
				activo = true
				if not partida.medidor_dps:
					partida.medidor_dps = true
					partida.hud.nota("Medidor de daño encendido" + (" (detallado)" if Datos.lab("espantapajaros") > 0 else ""), null, COLOR[tipo])
				elif Datos.lab("espantapajaros") > 0:
					partida.medidor_dps = false
					partida.hud.nota("Medidor de daño apagado", null, COLOR[tipo])
				_spr.texture = Datos.tex("res://assets/mapa/objetos/%s.png" % ("SO36_Open" if partida.medidor_dps else "SO36_Close"))
				_texto()
			elif not dentro:
				activo = false
		"npc_encerrado":
			# NPC encerrados del original (NPC4/NPC5 囚禁): se liberan quedándose dentro; dan su regalo dos veces
			progreso = clampf(progreso + (delta / 3.0 if dentro else -delta / 6.0), 0.0, 1.0)
			if progreso >= 1.0:
				_regalo_npc()
				_regalo_npc()
				partida.hud.bocadillo(str(npc.get("nombre", "")), "¡Gracias por sacarme de aquí!", position)
				Datos.sumar_stat("npc_liberados", 1)
				_fin("")
			_texto()
		"altar_maldito":
			if dentro:
				partida.ganar_maldicion()
				partida.cofres_pendientes += 1
				_fin("Aceptas la maldición")
		"altar":
			progreso = clampf(progreso + (delta / 3.0 if dentro else -delta / 6.0), 0.0, 1.0)
			if progreso >= 1.0:
				partida.mejoras_pendientes += 1
				partida.jugador.curar(partida.jugador.vida_max * 0.25 * (1.0 + float(partida.rel.get("tonico", 0.0)) / 100.0))
				_fin("¡El altar te bendice!")
		"estatua":
			if dentro and partida.oro >= coste_estatua():
				partida.oro -= coste_estatua()
				partida.set_meta("estatuas_usadas", int(partida.get_meta("estatuas_usadas", 0)) + 1)
				var b: Array = BENDICIONES[randi() % BENDICIONES.size()]
				partida.bendecir(str(b[0]), float(b[1]))
				_fin("Estatua: " + str(b[2]))
		"cofre_maldito":
			if dentro:
				for i in 3:
					partida._crear_enemigo(partida.tipo_elite(), position + Vector2.from_angle(TAU * i / 3.0) * 4.0 * PX, 1.0 + partida.minuto() * 0.1, true)
				partida.cofres_pendientes += 2
				partida.maldicion_t = 30.0
				partida.ganar_maldicion()
				_fin("¡Cofre maldito!")
		"desafio":
			if not activo and dentro:
				activo = true
				tiempo_desafio = 25.0
				Sonido.efecto("SE_Monster16_Charge", -4)
			elif activo:
				if not dentro:
					_fin("Desafío fallido: saliste del círculo")
					return false
				tiempo_desafio -= delta
				_spawn -= delta
				if _spawn <= 0.0:
					_spawn = 0.55
					var ros: Array = Datos.mapa().get("roster", [])
					for i in 3:
						if ros.is_empty():
							break
						var p := position + Vector2.from_angle(randf() * TAU) * radio_px() * 1.05
						partida._crear_enemigo(str(ros[randi() % ros.size()]), p, 1.0 + partida.minuto() * 0.06, false)
				if tiempo_desafio <= 0.0:
					partida.cofres_pendientes += 1
					for i in int(10.0 * (1.0 + float(partida.rel.get("campana", 0.0)) / 100.0)):
						partida._soltar("oro", position + Vector2.from_angle(i) * 40.0, 1)
					_fin("¡Desafío superado!")
			_texto()
	queue_redraw()
	return not _hecho

## Sintetizador: un Prototipo sube de nivel un hechizo del mismo nivel; si no, 3 hechizos del mismo nivel dan uno del siguiente.
func _sintetizar() -> String:
	var b: Array = partida.bolsa
	var hechas := 0
	for vuelta in 3:
		var proto := -1
		for k in b.size():
			if str(Datos.hechizos[b[k]].get("comportamiento", "")) == "material":
				proto = k
				break
		if proto >= 0:
			var nv := int(Datos.hechizos[b[proto]].level)
			var objetivo := -1
			for k in b.size():
				var h: Dictionary = Datos.hechizos[b[k]]
				if k != proto and str(h.get("comportamiento", "")) != "material" and int(h.level) == nv and nv < 3:
					objetivo = k
					break
			if objetivo >= 0:
				var fam: Array = Datos.familias.get(Datos.hechizos[b[objetivo]].familia, [])
				var nuevo: int = b[objetivo]
				for i in fam:
					if int(Datos.hechizos[i].level) == nv + 1:
						nuevo = i
				b[objetivo] = nuevo
				b.remove_at(proto)
				hechas += 1
				continue
		var por_nivel := {}
		for k in b.size():
			var h2: Dictionary = Datos.hechizos[b[k]]
			if str(h2.get("comportamiento", "")) == "material" or int(h2.level) >= 3:
				continue
			por_nivel[int(h2.level)] = por_nivel.get(int(h2.level), []) + [k]
		var hecho := false
		for nv2 in por_nivel:
			var idx: Array = por_nivel[nv2]
			if idx.size() >= 3:
				idx.sort()
				for j in range(2, -1, -1):
					b.remove_at(idx[j])
				b.append(partida.hechizo_al_azar(int(nv2) + 1))
				hechas += 1
				hecho = true
				break
		if not hecho:
			break
	return ("Sintetizador: %d fusión(es)" % hechas) if hechas > 0 else "Sintetizador: necesitas un Prototipo o 3 hechizos del mismo nivel en la bolsa"

func _usos_convertidora() -> int:
	return int(partida.get_meta("convertidora_usos", 0))

func _convertir_reliquia() -> String:
	var lista: Array = []
	for r in partida.reliquias:
		var d: Dictionary = Datos.reliquias.get(r, {})
		if not d.is_empty() and not bool(d.get("personaje", false)) and int(d.get("rareza", 0)) > 0:
			lista.append(r)
	if lista.is_empty():
		return "Convertidora: no tienes reliquias que cambiar"
	var coste := _usos_convertidora() * 20
	var j = partida.jugador
	if coste > 0 and j.vida + j.escudo <= coste:
		return "Convertidora: necesitas más de %d PS" % coste
	var vieja: int = lista[lista.size() - 1]
	var rareza := int(Datos.reliquias[vieja].get("rareza", 1))
	var opciones: Array = []
	for r in Datos.reliquias:
		var d: Dictionary = Datos.reliquias[r]
		if r != vieja and int(d.get("rareza", 0)) == rareza and not bool(d.get("personaje", false)) and not partida.reliquias.has(r) and not Datos.reliquia_bloqueada(int(r)) and not bool(d.get("arpon", false)):
			opciones.append(r)
	if opciones.is_empty():
		return "Convertidora: no hay otra reliquia de esa rareza"
	if coste > 0:
		j.recibir(float(coste))
	partida.set_meta("convertidora_usos", _usos_convertidora() + 1)
	var nv := int(partida.reliquias[vieja])
	partida.reliquias.erase(vieja)
	var nueva: int = opciones[randi() % opciones.size()]
	partida.ganar_reliquia(nueva)
	for k in nv - 1:
		if int(partida.reliquias.get(nueva, 0)) < int(Datos.reliquias[nueva].get("max", 1)):
			partida.ganar_reliquia(nueva)
	partida._recalcular_reliquias()
	Sonido.efecto("SE_Relic_Reroll", -4)
	return "Convertidora: %s → %s" % [str(Datos.reliquias[vieja].nombre), str(Datos.reliquias[nueva].nombre)]

## Como la máquina «todo en uno» del original (UIMoreInOne): varios hechizos del mismo nivel y rareza se funden en uno
## del nivel siguiente. Aquí, de 3 en 3, con los de la bolsa.
func _todo_en_uno() -> String:
	var b: Array = partida.bolsa
	var hechos: Array = []
	for vuelta in 3:
		var grupos := {}
		for k in b.size():
			var h: Dictionary = Datos.hechizos[b[k]]
			if str(h.get("comportamiento", "")) == "material" or int(h.level) >= 3 or not bool(h.get("canCompound", true)):
				continue
			var clave := "%d:%d" % [int(h.level), int(h.get("dropType", 0))]
			if not grupos.has(clave):
				grupos[clave] = []
			grupos[clave].append(k)
		var junta: Array = []
		var nivel := 0
		for c in grupos:
			if (grupos[c] as Array).size() >= 3:
				junta = (grupos[c] as Array).slice(0, 3)
				nivel = int(str(c).split(":")[0])
				break
		if junta.is_empty():
			break
		junta.sort()
		for k in range(junta.size() - 1, -1, -1):
			b.remove_at(junta[k])
		var nuevo: int = partida.hechizo_al_azar(nivel + 1)
		b.append(nuevo)
		hechos.append(str(Datos.hechizos[nuevo].nombre))
	if hechos.is_empty():
		return "Todo en uno: necesitas 3 hechizos del mismo nivel en la bolsa"
	return "Todo en uno: " + ", ".join(hechos)

func _regalo_npc() -> void:
	var j: Node = partida.jugador
	match str(npc.get("regalo", "")):
		"cura": j.curar(j.vida_max)
		"nucleo":
			Datos.progreso.nucleos = int(Datos.progreso.get("nucleos", 0)) + 1
		"pocion": partida.dar_pocion(partida._pocion_al_azar())
		"reliquia": partida.mejorar_reliquia_al_azar()
		"oro": partida.oro += 30
		"nivel": partida.mejoras_pendientes += 1
		"escudo": j.escudo += 30.0
		"cofre": partida.cofres_pendientes += 1
		"dano": partida.bendecir("dano", 10.0)
		"sushi":
			j.curar(j.vida_max * 0.5)
			partida.bendecir("dano", 10.0)
		"pesca":
			partida.oro += 40
			partida.dar_pocion(partida._pocion_al_azar())
		"hechizos":
			for k in 2:
				partida.bolsa.append(partida.hechizo_al_azar(clampi(1 + int(partida.minuto() / 12.0), 1, 3)))

func _fin(msg: String) -> void:
	_hecho = true
	if msg != "":
		partida.hud.aviso(msg)
	partida.anillo(position, float(RADIO.get(tipo, 1.5)), COLOR.get(tipo, Color.WHITE))
	Sonido.efecto("SE_RewardShow", -6)

func _draw() -> void:
	var c: Color = COLOR.get(tipo, Color.WHITE)
	var r := radio_px()
	var pulso := 0.6 + sin(_t * 3.0) * 0.2
	draw_arc(Vector2.ZERO, r, 0, TAU, 64, Color(c, 0.35 * pulso + 0.15), 4.0, true)
	if tipo == "desafio" and activo:
		draw_arc(Vector2.ZERO, r, -PI / 2, -PI / 2 + TAU * (tiempo_desafio / 25.0), 64, Color(c, 0.9), 7.0, true)
	if tipo in ["altar", "npc_encerrado"] and progreso > 0.0:
		draw_arc(Vector2.ZERO, r * 0.8, -PI / 2, -PI / 2 + TAU * progreso, 48, Color(0.6, 1.0, 1.0, 0.9), 8.0, true)
	draw_circle(Vector2.ZERO, r, Color(c, 0.06))
