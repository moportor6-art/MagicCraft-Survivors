# MagicCraft Survivors

Fangame **sin fines de lucro** de *Magicraft* (Wave Game / bilibili) en formato *survivor*: tus varitas lanzan solas la cadena de hechizos que armas, como en el original. Hecho en **Godot 4.3** para **Android** y **Windows**.

Sin anuncios, sin donaciones, sin ventas. Todos los derechos de Magicraft y su arte pertenecen a sus autores. Este repositorio no incluye los archivos del cliente original; solo el código, las herramientas y los recursos ya convertidos que el juego usa.

Plan completo en [`ROADMAP.md`](ROADMAP.md) · Inventario del cliente en [`docs/inventario.md`](docs/inventario.md)

**versión actual: 2.1.12** (parche sobre la APK 0.2) · [Descargar APK](https://raw.githubusercontent.com/moportor6-art/MagicCraft-Survivors/builds/apk/MagicCraft-Survivors-0.2.apk) · Cambios en [`CHANGELOG.md`](CHANGELOG.md)

## Descargas
- **Android**: [APK](https://raw.githubusercontent.com/moportor6-art/MagicCraft-Survivors/builds/apk/MagicCraft-Survivors-0.2.apk). Después, el juego se pone al día solo desde **Opciones → Actualizador**.
- **Windows**: carpeta [`pc/` de la rama builds](https://github.com/moportor6-art/MagicCraft-Survivors/tree/builds/pc). Baja `MagicCraft-Survivors-PC.zip` y `MagicCraftSurvivors.pck`, descomprime el ZIP y pon el `.pck` en la misma carpeta que el `.exe`. Se actualiza igual que el móvil.
- El progreso se pasa entre el móvil y el PC con **Opciones → Guardado → Exportar / Importar**.

## Cómo se juega
- Móvil: mueve al mago con el joystick (toca en la parte izquierda de la pantalla). Funciona con el teléfono horizontal o vertical.
- PC: WASD o flechas para moverte, el ratón para apuntar, rueda o Q para cambiar de varita, Tab o E para el editor de varitas, 1-3 para las pociones, Esc para pausar y F11 para la pantalla completa. El mando funciona en los dos.
- Tu varita lanza sola la cadena de hechizos de sus ranuras, de izquierda a derecha, hacia el enemigo más cercano.
- Al subir de nivel eliges un hechizo, un modificador, una ranura o una reliquia. Los élites y jefes sueltan cofres con varitas nuevas.
- Toca el panel de varitas para abrir el editor y armar tus cadenas a mano.
- Sobrevive 30 minutos y derrota al jefe final del piso.

## Modos
- **Pisos sueltos (1 a 10)**: cada uno con sus 3 jefes del original, dificultad de ★ a ★★★★★, modo Normal, Difícil o Pesadilla, y desafíos.
- **Mundo completo**: los 10 pisos en orden con el mismo personaje y la misma build (unos 20 min el piso 1 y 15 min cada uno de los demás). Al acabar el piso 10 llega el jefe final, el Devorador eterno en su forma verdadera, y en Pesadilla también un jefe secreto. Se puede guardar y continuar.
- **Modo clásico**: el original por salas. Entras, se cierran las puertas, limpias la sala, eliges recompensa y buscas la sala del jefe. Los 10 pisos en orden, con tienda, tesoro, eventos y desafíos.
- **Piso extra 11, Legión mecánica**: los 5 jefes mecánicos del juego, al ganar el piso 10.
- **Sin Fin**: las oleadas del modo infinito del original, con un jefe cada 5 oleadas, reliquias modificadas, récord y ranking local. Se desbloquea al superar el piso 3.

Los **aspectos de colaboración** (Dave the Diver, Lost Castle 2, TV Man…), los **punteros** y las **temporadas** (Halloween, Navidad, Año Nuevo lunar, verano) están en el menú Aspectos y en Opciones. Las **cinemáticas** de la historia salen en todos los modos y se pueden saltar; en Opciones eliges si salen solo la primera vez, siempre o nunca, y en Historia se vuelven a ver.

## Pruebas automáticas
`_test/todas.sh` lanza todas las pruebas con Godot sin ventana (guardado, controles, reliquias y pociones, maldiciones, laboratorio, contenido, Sin Fin, Mundo completo, todas las familias de hechizos y el bot en varios pisos) y dice si alguna falla. `_test/todas.sh completo` añade el bot que juega el Mundo completo entero (unos 25 min). `_test/bot.gd` es el bot de balance: imprime una línea por minuto y cuánto dura cada jefe.

## Estructura
- `data/`: datos originales convertidos (`hechizos`, `varitas`, `reliquias`, `enemigos`) y **`balance.json`** (todo lo del survivor).
- `scripts/`: `core/` (datos, sonido), `juego/` (partida, jugador, varita, proyectil, enemigo), `ui/` (HUD, mejoras, menú).
- `assets/`: recursos convertidos del cliente.
- `tools/`: extracción (`extraer/`), Spine a sprites (`spine/`), preparación de recursos y datos, roadmap.
- `_test/`: pruebas automáticas, bots y capturas.

## Actualizaciones
El juego se actualiza solo desde **Opciones → Actualizador** con lo que hay en la rama `builds` (`actualizador/`).
Desde la 2.1.13 hay dos tipos de entrega:
- **APK** (`apk/MagicCraft-Survivors-<versión>.apk`, ~81 MB desde la 2.1.15): el juego completo. Es la *base* de las capas.
- **Parche acumulado** (`parche-<versión>.pck`): todo lo cambiado desde la APK, solo si hace falta una base nueva sin cambiar de APK.
- **Capas** (`capa-<versión>.pck`, normalmente unos KB o pocos MB): solo los archivos que cambiaron desde la versión anterior. Se cargan encima de la base, en orden.
  - Si una capa solo trae datos, texturas o sonidos, se aplica **sin reiniciar**. Si trae código o escenas, hay que reiniciar (en PC se vuelve a abrir solo; en Android se cierra y lo abres tú).
  - Si una capa no deja arrancar el juego dos veces seguidas, se quita sola y vuelves a la versión anterior.

Para publicar (después de hacer commit de la versión):
`python3 tools/hacer_capa.py <commit de la APK base> <versión> salida/ <manifiesto.json publicado ahora> --notas "texto"`
y subir a `actualizador/` lo que deje en `salida/` (`capa-<versión>.pck` o `parche-<versión>.pck`, y `manifiesto.json`).
Hace un acumulado nuevo en vez de capa si cambió `scripts/core/datos.gd` o `scripts/core/capas.gd` (se cargan antes que las capas), si ya hay 40 capas o con `--acumulado`.

Cambios en `project.godot`, los autoloads o `scripts/core/actualizador.gd` necesitan una APK nueva (en `builds/apk/`, firmada con la misma clave) y un manifiesto `--sin-parche`.
