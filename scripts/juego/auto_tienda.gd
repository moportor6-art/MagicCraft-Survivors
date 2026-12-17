extends RefCounted
## 2.1.15: tienda automática sin pausa. Usa la misma puntuación que las mejoras automáticas (según tu personaje):
## primero quita maldiciones, luego compra lo que más te conviene mientras te alcance el oro, y pociones solo con hueco y oro de sobra.
## Sin class_name (se carga con preload).

const AM := preload("res://scripts/juego/auto_mejoras.gd")
const MINIMO := 1.3   # por debajo de esto no vale la pena (lo mismo que no elegiría al subir de nivel)

static func activa() -> bool:
	return str(Opciones.v.get("tienda_auto", "no")) == "sin_pausa"

## Puntuación de un artículo (0 = no comprar)
static func puntuar(partida: Node, it: Dictionary) -> float:
	match str(it.tipo):
		"purificar":
			return 5.0 if not partida.maldiciones.is_empty() else 0.0
		"pocion":
			var hueco: bool = partida.pociones.size() < int(partida.pociones_max)
			return 1.35 if hueco else 0.0
		"ranura":
			return AM.puntuar(partida, {"tipo": "ranura"})
		"pasiva":
			return 1.6   # 2.1.20: pasivas del mercader, por detrás de subir hechizos y reliquias
	return AM.puntuar(partida, {"tipo": str(it.tipo), "id": it.id})

## Compra sola en la tienda del evento. Devuelve los nombres de lo comprado.
static func comprar(partida: Node, ev: Node, solo_pociones: bool) -> Array:
	var t = preload("res://scripts/ui/tienda.gd").new()
	t.partida = partida
	t.evento = ev
	t.solo_pociones = solo_pociones
	var items: Array = t.preparar_surtido()
	var compradas: Array = []
	for vuelta in 8:
		var mejor: Dictionary = {}
		var pm := 0.0
		for it in items:
			if bool(it.vendido) or int(it.precio) > partida.oro:
				continue
			var p := puntuar(partida, it)
			# las pociones solo si después aún te queda oro para algo más
			if str(it.tipo) == "pocion" and partida.oro - int(it.precio) < int(it.precio):
				continue
			if p >= MINIMO and p > pm:
				pm = p
				mejor = it
		if mejor.is_empty():
			break
		var nombre := str(t._info(mejor).nombre)
		t._comprar(mejor)
		compradas.append("%s (%d ●)" % [nombre, int(mejor.precio)])
	t.free()
	return compradas
