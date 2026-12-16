# MagicCraft Survivors

Fangame **sin fines de lucro** de *Magicraft* (Wave Game / bilibili) en formato *survivor*: tus varitas lanzan solas la cadena de hechizos que armas, como en el original. Hecho en **Godot 4.3** para **Android**; el port a PC llega al final del desarrollo.

Sin anuncios, sin donaciones, sin ventas. Todos los derechos de Magicraft y su arte pertenecen a sus autores. Este repositorio no incluye los archivos del cliente original; solo el código, las herramientas y los recursos ya convertidos que el juego usa.

Plan completo en [`ROADMAP.md`](ROADMAP.md) · Inventario del cliente en [`docs/inventario.md`](docs/inventario.md)

**versión actual: 0.15.1** (parche sobre la APK 0.2) · [Descargar APK](https://raw.githubusercontent.com/moportor6-art/MagicCraft-Survivors/builds/apk/MagicCraft-Survivors-0.2.apk) · Cambios en [`CHANGELOG.md`](CHANGELOG.md)

## Cómo se juega
- Mueve al mago con el joystick (toca en la parte izquierda de la pantalla). Funciona con el teléfono horizontal o vertical.
- Tu varita lanza sola la cadena de hechizos de sus ranuras, de izquierda a derecha, hacia el enemigo más cercano.
- Al subir de nivel eliges un hechizo, un modificador, una ranura o una reliquia. Los élites y jefes sueltan cofres con varitas nuevas.
- Toca el panel de varitas para abrir el editor y armar tus cadenas a mano.
- Sobrevive 30 minutos y derrota al jefe final del piso.

## Estructura
- `data/`: datos originales convertidos (`hechizos`, `varitas`, `reliquias`, `enemigos`) y **`balance.json`** (todo lo del survivor).
- `scripts/`: `core/` (datos, sonido), `juego/` (partida, jugador, varita, proyectil, enemigo), `ui/` (HUD, mejoras, menú).
- `assets/`: recursos convertidos del cliente.
- `tools/`: extracción (`extraer/`), Spine a sprites (`spine/`), preparación de recursos y datos, roadmap.
- `_test/`: bot de pruebas y capturas.

## Actualizaciones
El juego se actualiza solo desde **Opciones → Actualizador** con parches de la rama `builds`.
Para publicar un parche (solo cambios de `scripts/`, `escenas/`, `data/` y `assets/`):
1. `python3 tools/hacer_parche.py <commit de la APK base> <versión> salida/ --notas "texto"`
2. Subir `salida/parche-<versión>.pck` y `salida/manifiesto.json` a la carpeta `actualizador/` de la rama `builds`.

Cambios en `project.godot`, los autoloads o `scripts/core/actualizador.gd` necesitan una APK nueva (en `builds/apk/`, firmada con la misma clave) y un manifiesto `--sin-parche`.
