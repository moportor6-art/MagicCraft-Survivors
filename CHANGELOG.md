# Cambios

## 0.1 — Prototipo jugable grande para Android

**Funcionalidades**
- Partida completa de 30 minutos en el primer piso (tema del bosque: suelo, arbustos, barriles, huesos, espadas y velas originales).
- **Mago original**: el esqueleto Spine 4.2 del juego (`Player`, aspecto por defecto) pre-renderizado a hojas de sprites: quieto y andar hacia abajo y hacia arriba, y muerte.
- **Varita automática con la lógica del original**: ranuras que se leen de izquierda a derecha, maná, regeneración, intervalo entre lanzamientos, recarga al terminar la cadena, dispersión, crítico y corrección de daño y coste. Varita inicial: **Varita Excaliwood** (3 Balas mágicas y 2 huecos).
- **34 hechizos reales con sus 3 niveles** (103 entradas de `SpellConfig`), con su nombre y descripción en español del juego:
  - 18 proyectiles: Bala mágica, Mecha, Rock'n'Bola, Mariposa, Láser, Fuego fatuo, Agujero negro, Explosión arcana, Serpiente espectral, Meteorito, Arcoíris, Tormenta eléctrica, Hoja bumerán, Espada del juicio, Flecha de Bing (flechas grandes cada 50 lanzamientos), Disparo triple, Bomba estelar (bombas extra cada 3) y Frasco alquímico (charco).
  - 14 modificadores: Salva, Lanzamiento múltiple, Penetración, Órbita, Rastreo, Navegación automática, Rebote, Separación, Cristal glacial (congela), Cristal de llama (quema), Potenciador de daño, Duración extendida, Lanzamiento preciso, Acelerador y Aumento de rango.
  - 2 pasivos: Reserva mágica y Flor de serenidad.
- **Subida de nivel** con 3 opciones: hechizo nuevo, mejora de nivel (★ → ★★ → ★★★), ranura extra o reliquia. Colocación automática en la varita ("auto-armar"): los modificadores van delante de un proyectil.
- **21 reliquias originales** con sus valores y niveles: Hombreras de titán, Colgante del espíritu del árbol, Guantes de réplica, Mirada sanguinaria, Arcón óseo espiritual, Guantes de buscador, Sombrero, Túnica y Botas de Merlín, Coraza de caballero, Trébol de cuatro hojas, Taladro, Reloj de arena temporal, Corazón de brasas, Máscara demoníaca, Colmillos de bestia, Lente de varita, Hoja de la furia, Lupa, Tentáculos salvajes y Berserker.
- **Varitas nuevas** en los cofres de élites y jefes (66 varitas de los pisos 1 y 2), hasta 2 varitas a la vez.
- **Enemigos del primer piso** con su vida y velocidad originales: arañas, limos de agua, moco y fuego (saltan; el de fuego escupe), bolitas, setas, esferas, piedras (embisten), calamares (disparan) y ojos voladores. **Élite**: el gusano (650 PS, carga). **Jefe 1** (1.700 PS): salta, cae sobre el jugador y suelta anillos de balas; con media vida entra en furia. Jefes en los minutos 10, 20 y 30 (el del 30 cierra el piso).
- Gemas de experiencia, monedas, corazones y cofres con imán de recogida.
- **Interfaz táctil**: joystick flotante en la parte izquierda, barra de experiencia, vida, tiempo, bajas y monedas, varitas con sus ranuras, maná y recarga, reliquias, barra de jefe, pausa (números de daño y estelas activables) y pantalla de fin con estadísticas.
- **Horizontal y vertical**: la resolución base gira con el teléfono.
- **Audio original**: música del capítulo 1, del jefe y del menú; disparo e impacto de cada hechizo; pasos, recogidas, cofres, subida de nivel, muertes e interfaz.

**Archivos**
- `scripts/core/` (datos y sonido), `scripts/juego/` (partida, jugador, varita, proyectil, enemigo), `scripts/ui/` (HUD, mejoras, menú).
- `data/hechizos.json`, `varitas.json`, `reliquias.json`, `enemigos.json` generados con `tools/datos_01.py` desde las tablas originales; `data/balance.json` con todo lo propio del survivor.
- `assets/` preparados con `tools/preparar_01.py`; herramientas nuevas: `tools/extraer/recursos.py` (por ruta de Resources), `audio.py`, `clips.py` y `tools/spine/render.mjs` (Spine → hojas de sprites).

**Sistemas reutilizados**: el formato de roadmap y el bot de pruebas de Animon y Ragnarok.

**Alternativas documentadas**
- Los efectos de partículas originales de cada hechizo llegan en la 0.10. Mientras tanto se usan los brillos, destellos y anillos del propio juego, teñidos por hechizo.
- Las patas de las arañas, los saltos de los limos y la bola del jefe se mueven por código (en el original son piezas animadas por transformaciones).
- El Meteorito no daña al jugador (en el original es daño indiscriminado).

**Pruebas**: `_test/smoke.gd` (bot que juega la partida completa; `inmortal`, `experto` o normal) y `_test/captura.gd` (capturas en horizontal y vertical). Con mejoras elegidas al azar, el bot gana unas partidas (jefe final derrotado hacia el minuto 30:30) y pierde otras hacia el minuto 9–11. La partida de 30 minutos se simula en ~80 s en 2 núcleos.

**Pendiente**: balance fino con el bot (0.2), pooling (0.2), actualizador (0.3) y editor de varita a mano (0.4).

**Compatibilidad**: Android 5.0+ (arm64-v8a), Godot 4.3, renderizador de compatibilidad. APK firmada con una clave propia del proyecto (la misma servirá para las actualizaciones).
