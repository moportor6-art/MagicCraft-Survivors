# MagicCraft Survivors

Fangame **sin fines de lucro** de *Magicraft* (Wave Game / bilibili) en formato *survivor*: tus varitas lanzan solas la cadena de hechizos que armas, como en el original. Hecho en **Godot 4.3** para **Android**; el port a PC llega al final del desarrollo.

Sin anuncios, sin donaciones, sin ventas. Todos los derechos de Magicraft y su arte pertenecen a sus autores. Este repositorio no incluye los archivos del cliente original; solo el código, las herramientas y los recursos ya convertidos que el juego usa.

Plan completo en [`ROADMAP.md`](ROADMAP.md) · Inventario del cliente en [`docs/inventario.md`](docs/inventario.md)

**Versión actual: 0.1** · Descarga la APK en [Releases](../../releases) · Cambios en [`CHANGELOG.md`](CHANGELOG.md)

## Cómo se juega
- Mueve al mago con el joystick (toca en la parte izquierda de la pantalla). Funciona con el teléfono horizontal o vertical.
- Tu varita lanza sola la cadena de hechizos de sus ranuras, de izquierda a derecha, hacia el enemigo más cercano.
- Al subir de nivel eliges un hechizo, un modificador, una ranura o una reliquia. Los élites y jefes sueltan cofres con varitas nuevas.
- Sobrevive 30 minutos y derrota al jefe final del piso.

## Estructura
- `data/`: datos originales convertidos (`hechizos`, `varitas`, `reliquias`, `enemigos`) y **`balance.json`** (todo lo del survivor).
- `scripts/`: `core/` (datos, sonido), `juego/` (partida, jugador, varita, proyectil, enemigo), `ui/` (HUD, mejoras, menú).
- `assets/`: recursos convertidos del cliente.
- `tools/`: extracción (`extraer/`), Spine a sprites (`spine/`), preparación de recursos y datos, roadmap.
- `_test/`: bot de pruebas y capturas.
