#!/bin/bash
# 1.0: lanza todas las pruebas automáticas. Uso: _test/todas.sh [completo]
# "completo" añade el bot de Mundo completo (unos 25 min).
cd "$(dirname "$0")/.."
G=${GODOT:-/opt/godot/Godot_v4.3-stable_linux.x86_64}
fallos=0
prueba() {  # nombre, marca esperada, segundos máx., script y argumentos
	local nombre=$1 marca=$2 max=$3; shift 3
	local salida
	salida=$(timeout "$max" "$G" --headless --path . --script "$@" 2>&1)
	if echo "$salida" | grep -q "SCRIPT ERROR"; then
		echo "FALLO  $nombre: errores de script"; echo "$salida" | grep -A1 "SCRIPT ERROR" | head -4; fallos=$((fallos+1))
	elif ! echo "$salida" | grep -q -- "$marca"; then
		echo "FALLO  $nombre: falta \"$marca\""; echo "$salida" | tail -3; fallos=$((fallos+1))
	else
		echo "OK     $nombre"
	fi
}
prueba "Guardado y exportar"            "IGUAL=true" 300 res://_test/guardado.gd
prueba "Visibilidad (eventos, hechizos, reliquias)" "AUDITORIA OK" 1500 res://_test/auditoria.gd
prueba "Controles y mando"              "OK" 200 res://_test/controles.gd
prueba "HUD por piezas (editor)"       "HUD PIEZAS OK" 200 res://_test/hud_piezas.gd
prueba "HUD por piezas (vertical)" "HUD PIEZAS OK" 200 res://_test/hud_piezas.gd -- vertical
prueba "HUD por piezas (horizontal)" "HUD PIEZAS OK" 200 res://_test/hud_piezas.gd -- horizontal
prueba "Mejoras automáticas por personaje" "AUTO MEJORAS OK" 200 res://_test/auto_mejoras.gd
prueba "Todos los scripts compilan" "COMPILADO OK" 120 res://_test/compilar.gd
prueba "Sacudida y pausa de impacto" "SENSACION OK" 120 res://_test/sensacion.gd
prueba "Tienda, eventos y sobrante automáticos" "AUTOMATICO OK" 200 res://_test/automatico.gd
prueba "Capas sobre la APK" "CAPAS APK OK" 120 res://_test/capas_apk.gd
prueba "Invocaciones en enjambre y duendecillos" "ENJAMBRE OK" 300 res://_test/enjambre.gd
prueba "Botón de actualizar del menú" "MENU ACTUALIZAR OK" 120 res://_test/menu_actualizar.gd
prueba "Órbita y modificadores en hechizos especiales" "ORBITA MODS OK" 200 res://_test/orbita_mods.gd
prueba "Auditoría de modificadores (gatillos, Grimorio, instantáneos, invocaciones)" "AUDITORIA MODS OK" 300 res://_test/matriz_mods.gd -- comprobar
prueba "La Armería (Enter the Gungeon)" "GUNGEON OK" 300 res://_test/gungeon.gd
prueba "Objetos rompibles" "ROMPIBLES OK" 200 res://_test/rompibles.gd
prueba "Objetos de mapa y trampas nuevas" "OBJETOS MAPA OK" 200 res://_test/objetos_mapa.gd
prueba "Enemigos y crías del original (2.1.17)" "ENEMIGOS 217 OK" 300 res://_test/enemigos_217.gd
prueba "Capítulo mecánico (2.1.18)" "ENEMIGOS 218 OK" 300 res://_test/enemigos_218.gd
prueba "Automático inteligente (2.1.18)" "AUTO INTELIGENTE OK" 200 res://_test/auto_inteligente.gd
prueba "Bloqueo de mapas y dificultades" "BLOQUEO MAPAS OK" 200 res://_test/bloqueo_mapas.gd
prueba "Suelo continuo en todos los mapas" "SUELO OK" 200 res://_test/suelo_continuo.gd
prueba "Todos los menús caben en la pantalla" "MENUS MOVIL OK" 600 res://_test/menus_movil.gd
prueba "Opciones caben en el móvil"     "OPCIONES MOVIL OK" 200 res://_test/opciones_movil.gd
prueba "Reliquias, pociones y tienda"   "OK t=" 300 res://_test/reliquias.gd
prueba "Maldiciones y dificultades"     "OK" 300 res://_test/maldiciones.gd
prueba "Laboratorio y conjuntos"        "OK" 300 res://_test/laboratorio.gd
prueba "Contenido 0.18"                 "OK" 400 res://_test/resto.gd
prueba "Sin Fin: guardar y cargar"      "igual true" 300 res://_test/sf_guardado.gd
prueba "Mundo completo y final"         "OK" 400 res://_test/mundo.gd
prueba "Cinemáticas (todas + Saltar)"    "OK" 600 res://_test/cinematicas.gd
prueba "Clásico: salas, guardar y cargar" "OK" 300 res://_test/clasico_guardado.gd
prueba "Clásico (bot, 20 min)"          "^FIN" 600 res://_test/clasico.gd -- 1200 inmortal
prueba "Contenido 2.0 (llaves, reliquias, pociones, maldiciones)" "OK" 500 res://_test/contenido200.gd
prueba "Listas: arrastrar sin pulsar botones" "ARRASTRE OK" 300 res://_test/arrastre.gd
prueba "Pociones automáticas y baúl" "AUTO POCIONES OK" 300 res://_test/auto_pociones.gd
prueba "Pasivas del mercader"          "PASIVAS_TIENDA OK" 300 res://_test/tienda_pasivas.gd
prueba "Entrenamiento de personajes"   "ENTRENO OK" 300 res://_test/entreno.gd
prueba "Crossover: el Gunmancer"   "CRUCE GUNMANCER OK" 300 res://_test/cruce2128.gd
prueba "Aguante de los jefes (tope de daño)" "AGUANTE JEFES OK" 300 res://_test/jefe_aguante.gd
prueba "Hechizos (todas las familias)"  "SIN DAÑO: \[\]" 600 res://_test/hechizos.gd
for m in 1 3 5 7 9 10 11 12; do
	prueba "Piso $m (bot, 30 min)"       "^FIN" 400 res://_test/smoke.gd -- 1900 inmortal fuerte mapa=$m
done
prueba "Sin Fin (bot, 15 min)"          "^FIN" 500 res://_test/smoke.gd -- 900 inmortal fuerte sinfin
if [ "$1" = "completo" ]; then
	prueba "Mundo completo (bot)"        "terminada true" 3000 res://_test/bot.gd -- 7000 inmortal mundo
fi
echo "----"
if [ $fallos -eq 0 ]; then echo "TODAS LAS PRUEBAS OK"; else echo "$fallos PRUEBA(S) FALLIDA(S)"; exit 1; fi
