# Roadmap de Magicraft Survivor

Fangame sin fines de lucro de *Magicraft* (Wave Game / bilibili). Es un survivor (Vampire Survivors + Brotato + Noita) con identidad propia: el mago no dispara a mano, **sus varitas lanzan solas** la cadena de hechizos que tú armas, de izquierda a derecha, igual que en el original.

## Reglas de desarrollo
- Inspeccionar antes de modificar, conservar lo que funciona y no reconstruir desde cero.
- Implementar una versión a la vez y probarla antes de seguir (`_test/smoke.gd` + simulación con bot).
- Todos los parámetros van en `data/balance.json`; los datos van separados del código.
- Usar recursos originales de Magicraft (sprites, datos de hechizos, varitas y reliquias, audio, efectos); si falta algo, usar una alternativa compatible y documentarla.
- **La lógica de las varitas es la del original**: ranuras, orden de lanzamiento, maná, intervalo, recarga, modificadores y gatillos. Si el survivor necesita cambiar un número, se cambia en `balance.json`, nunca en el código.
- **Tope de seguridad de proyectiles**: Magicraft permite combos que generan miles de proyectiles. Siempre hay un límite configurable (por varita y global) para que el móvil no se congele.
- Cada mapa dura 30 minutos (configurable) y se juega en un piso concreto del mundo original.
- **Puro Android** durante todo el desarrollo: Godot 4.3, APK, controles táctiles, pantalla horizontal y vertical, sin tope de 60 FPS. **El port a PC va al final del desarrollo del juego** (versión 2.1), cuando esté completo. Después llega el port de *Wizards and Guns* y, con los dos hechos, el crossover (2.2).
- El cliente original ya trae variantes móviles de su interfaz (`LoadPlatformAsset`, prefabs `_Mobile`, botones virtuales): se usan como base del HUD táctil.
- Cada versión entrega: funcionalidades, archivos, sistemas reutilizados, problemas, pruebas, errores pendientes y compatibilidad (`CHANGELOG.md`).
- Actualizaciones **grandes**: cada versión mete varios sistemas completos, no un cambio suelto.

## Versiones

| Versión | Contenido | Estado |
|---|---|---|
| **0.0** | **Auditoría** (detalle abajo): cliente Unity **Mono** (código legible con ILSpy), tablas JSON de 343 hechizos, 136 varitas, 127 reliquias, 537 unidades, 61 maldiciones y 34 pociones, textos en español, personajes en Spine 4.2 e inventario en `docs/inventario.md` | ✅ |
| **0.1** | **Prototipo jugable grande para Android**: extracción de sprites, iconos y audio del primer piso; mago original (Spine 4.2) con sus animaciones; varita automática con ranuras; 30+ hechizos y modificadores reales; enemigos del primer piso; gemas de EXP; mejoras al subir de nivel (hechizo, modificador, ranura, reliquia); oro, élites, jefes en el minuto 10, 20 y 30; partida de 30 min; joystick táctil y primera APK | ✅ |
| **0.2** | **URGENTE · Actualizador por parches + Opciones + arreglos**: el actualizador de Ragnarok y Animon (parches `.pck` desde la rama `builds`, comprobación SHA-256, vuelta atrás automática si una versión no arranca), aviso de versión nueva en el menú, Opciones con pestañas (gráficos con FPS sin tope, sonido, actualizador), muertes con la sangre y los restos originales (arregla los monstruos que se quedaban congelados), vibración al recibir daño y material de brillo compartido para dibujar en lote | ✅ |
| **0.3** | **Arquitectura para miles de proyectiles + Editor de HUD**: pooling de proyectiles y enemigos, colisiones por lotes, tope de proyectiles, perfil de rendimiento en móvil (Poco F8 Ultra), balance con el bot; editor de HUD con perfiles horizontal/vertical y preajustes | ✅ |
| **0.4** | **Varitas completas** (detalle abajo): 107 varitas originales (pisos 1, 2, 4, 6 y 8) con sus ranuras, ranuras bloqueadas, maná, regeneración, intervalo y recarga; **ranuras secundarias** con sus 9 gatillos (matar, moverse, golpear, quieto, lanzar, golpe fuerte, crítico, recibir daño, tiempo); **habilidades especiales** de las varitas; hasta 3 varitas equipadas y varitas guardadas; **editor de varita** (mover hechizos entre ranuras, varitas y bolsa); **bolsa de hechizos**; **auto-armar** activable; **apuntado por varita** (cercano, fuerte, grupo, marcha) | ✅ |
| **0.5** | **Todos los hechizos y modificadores** (detalle abajo): proyectiles, láseres, invocaciones, zonas, gatillos (al impactar, al expirar, con temporizador), multilanzamiento, modificadores de daño, velocidad, rebote, perforación, división y elemento; combos del original con su tope de seguridad | ✅ |
| **0.6** | **Reliquias, pociones y objetos**: todas las reliquias originales con sus efectos, pociones, cofres, objetos de un uso, tienda dentro de la partida con el mercader original, venta y reciclaje de hechizos sobrantes | ✅ |
| **0.7** | **HUD e interfaz originales de Magicraft**: barras de vida y maná, marcos de ranura, iconos de hechizos y reliquias, tooltips originales, barra de jefe, pantalla de mejora con el estilo del original y fuentes del juego | ✅ |
| **0.8** | **Enemigos y jefes** (detalle abajo): todos los enemigos originales por piso, arquetipos y comportamientos, élites con modificadores, **jefes originales con sus fases y ataques**, enemigos que lanzan hechizos y el **Segador** si te pasas del tiempo | ✅ |
| **0.9** | **Mapas originales**: un mapa por piso o bioma del mundo aéreo original, armado con sus tiles y decorados, colisiones, minimapa con flecha al jefe, eventos del piso (altares, estatuas, cofres malditos, salas de desafío) y dificultad por mapa ★ → ★★★★★ | ✅ |
| **0.10** | **Audio y efectos originales "tal cual"**: música de cada piso, de jefes y del título, sonido de cada hechizo, impactos, interfaz y ambientes; efectos visuales originales de cada hechizo (lanzamiento, viaje, impacto) | ✅ |
| **0.11** | **Personajes y meta-progresión**: todos los personajes jugables originales con sus varitas y pasivas iniciales; **tienda permanente** con la moneda de las partidas; **logros y desbloqueos** (personajes, varitas, mapas); **Grimorio** (enciclopedia de hechizos, varitas, reliquias y enemigos con bonos por descubrir) | ✅ |
| **0.12** | **Guardado, desafíos y rejugabilidad**: guardado con ranuras, respaldo automático y exportar/importar; guardar y salir a mitad de partida; misiones por mapa; desafíos (una sola varita, sin reliquias, solo invocaciones, contrarreloj, horda infinita) con premio; récord por mapa | ✅ |
| **0.13** | **Controles avanzados en Android**: apuntado manual opcional con un segundo joystick táctil, cambio rápido de varita, botones de pociones, vibración y **mando Bluetooth** en el móvil; todo por parche | ✅ |
| **0.14** | **Maldiciones y dificultades originales**: las 61 maldiciones de `CurseConfig` en el modo normal (cofres y altares malditos, maldiciones que se acumulan), y las dificultades **Difícil** y **Pesadilla** de `MultiDifficultyConfig` (102 enemigos que se cambian por sus versiones reforzadas); las ★ siguen como multiplicador | ✅ |
| **0.15** | **Los jefes originales y los 10 pisos**: cada jefe del original con su arte (Spine o sprites) y ataques inspirados en los suyos; un mapa por piso (10) en lugar de 5 agrupados | ✅ |
| **0.16** | **NPC e historia**: los 9 NPC con retrato, la chica que se activa con hechizos (`ActivateGirlConfig`, 19 etapas), los diálogos de `HardDialogueConfig` y los compañeros | ✅ |
| **0.17** | **Laboratorio y conjuntos**: el árbol de 26 investigaciones (`ResearchConfig`), los 12 conjuntos de varita + reliquia (`SetConfig`) y los 5 bonos de grupo de reliquias (`RelicGroupConfig`) | ✅ |
| **0.18** | **Todo el contenido restante**: las varitas especiales que faltan, reliquias de personaje y puntas de arpón, los hechizos que falten y los objetos especiales del mapa (`SpecialObjConfig`: fuentes, trampas, estatuas…) | ✅ |
| **0.19** | **Modo Sin Fin original**: las 32 oleadas de `EndlessWaveConfig` y sus unidades (`EndlessUnitConfig`) como modo aparte, con sus maldiciones, reliquias de reemplazo (`EndlessReplaceID`) y récords | ✅ |
| **1.0** | **Todos los pisos, jefe final y versión estable**: el mundo completo jugable en orden, el jefe final del original, balance revisado con el bot y pruebas automáticas sin fallos | ✅ |
| **1.1** | **Modo clásico y cinemáticas**: el original por salas (entrar a una sala, limpiarla, elegir recompensa) dentro del mismo juego, con las varitas y hechizos del survivor; cinemáticas de la historia en todos los modos con botón para saltarlas | ✅ |
| **1.2** | **Contenido extra del cliente**: las colaboraciones y aspectos que trae el juego (Dave the Diver, TV Man, Tomate, Rana, Halloween, Navidad, Primavera, LC2), con sus aspectos de reliquias, animaciones y jefe de Dave | ✅ |
| **2.0** | **Juego completo en Android**: todo el contenido del original, todos los logros, Grimorio al 100 % y modo libre con todos los mapas | ✅ |
| **2.1** | **Port a PC (Windows)**, al final del desarrollo de este juego: EXE con teclado y ratón (apuntado con el ratón opcional), mando, resoluciones y pantalla completa, opciones gráficas de PC (escalado, sombras, efectos completos sin el tope de móvil), HUD de PC con el editor de perfiles y el mismo actualizador por parches; el guardado se puede pasar entre Android y PC con exportar/importar | ✅ |
| **2.1.x** | **Correcciones y mejoras tras jugarlo en el móvil** (parches pequeños, uno por tanda de fallos; detalle en `CHANGELOG.md`) | ✅ |
| 2.1.1 | **Auditoría de visibilidad**: eventos, altares y mercaderes que no se veían, enemigos con la cara del mago, reliquias que ahora se ven en el mago (coronas, armaduras…), marca de objetivo y hechizos más grandes | ✅ |
| 2.1.2 | **HUD por piezas sueltas** (nivel, vida, reliquias, FPS, bajas, monedas y llaves se mueven por separado) y **Opciones que caben en el móvil** (textos que bajan de línea, desplegables que no se estiran) | ✅ |
| 2.1.3 | Cada varita en su propio bloque del editor de HUD | ✅ |
| 2.1.4 | **Fixes urgentes**: listas que se arrastran con el dedo sin pulsar botones por error, diálogos de NPC en **viñeta de cómic**, jefes con tope de daño por segundo para que no mueran en 5 s aunque acumules pasivas | ✅ |
| 2.1.5 | **Más reto**: dificultad por defecto ★★ Normal, más vida a enemigos y élites, oro y botín a la mitad | ✅ |
| 2.1.6 | **Menús que no se salen de la pantalla** + prueba automática de todos los menús en 3 resoluciones (vertical, horizontal y PC) | ✅ |
| 2.1.7 | **Automatización I**: pociones automáticas según la situación; al terminar, lo que sobra se guarda en un baúl pequeño o se vende barato | ✅ |
| 2.1.8 | **Partículas originales** de los hechizos (1013 efectos del cliente) con estilo Original o Remaster y calidad de partículas | ✅ |
| 2.1.9 | **Pestaña Mod Plus** en Opciones: todo lo añadido al port (que no está en el original) en un solo sitio | ✅ |
| 2.1.10 | El suelo ya no da saltos al moverse (mapa 2 en adelante) | ✅ |
| 2.1.11 | **Progresión por orden**: hay que ganar el mapa anterior para abrir el siguiente, y la dificultad anterior para abrir la siguiente | ✅ |
| 2.1.12 | **Automatización II**: mejoras automáticas según el personaje y **botón flotante AUTO** editable en el HUD | ✅ |
| 2.1.13 | **Actualizador por capas**: solo se descarga lo que cambia (KB en lugar de ~100 MB); datos, texturas y sonidos se aplican sin reiniciar; el código pide reinicio (en PC se reabre solo) | ✅ |
| 2.1.14 | **Transparencia en las mejoras** (personajes, reliquias, varitas y hechizos con sus números antes → después), **icono del juego** y **sensación de golpe** (sacudida suave y pausa de impacto); primera actualización por capas | ✅ |
| 2.1.15 | **APK nueva de 81 MB** (texturas WebP; icono en el lanzador; las capas van sobre la APK), **automático sin pausa** (mejoras y cofres), **tienda automática**, **recordar lo que sobra**, **eventos inteligentes** y **modo del original encadenado** (Normal → Difícil → Pesadilla) | ✅ |
| 2.1.16 | **Auditoría original vs port I — el mapa:** los **97 objetos rompibles** del original (cajas, vasijas, tablones, huesos, cristales, pilares, árboles y arbustos) con sus premios (15–20 % de monedas; cajas de hierro con la investigación Caja fuerte: monedas, llave o salud; arbustos de bayas con salud) y los **objetos de mapa** que faltan: espantapájaros de entrenamiento con la investigación **Espantapájaros avanzado**, máquina convertidora, máquina «todo en uno», cofre con pinchos, reloj de pinchos, columnas que suben y bajan, pozo inverso, agujero verde y NPC encerrados que se rescatan | ✅ |
| 2.1.17 | **Auditoría II — enemigos de los pisos 1 a 10:** los ~80 monstruos que faltan (huevos grandes de araña, reyes limo, hongos grandes, orbes recolectores, urnas fantasmales, gusanos, flores carnívoras, hidras voladoras, arqueros decapitados, armaduras vivientes, magos esqueleto, fantasmas enfurecidos…), las élites que faltan (Araña gigante, Mago corrupto Sabur, Señor del nido…) y las **crías que invocan jefes y élites** (cría de devorador, sanguijuelas, tentáculos, tropa del nido, cría de incubador) | ✅ |
| 2.1.18 | **Auditoría III — el capítulo mecánico:** 8 monstruos mecánicos con arte (Reptador, Tirador, Embestidor, Monstruo volador, Bobina, Torreta y variantes pesadas) en la **Legión mecánica** y en el Sin Fin, y crías mecánicas para la Matriz y el Comandante. ⚠️ El resto del capítulo (21 monstruos, 18 élites «Súper» y 6 jefes) **no tiene arte propio en el cliente** (solo una imagen de relleno), así que queda fuera hasta conseguir sus sprites | ✅ |
| 2.1.19 | **Auditoría IV — colaboración y diálogos:** los **19 monstruos de la colaboración con Enter the Gungeon** con su arte del cliente (prefab, animación o Spine) y su arma propia, en un piso extra nuevo, **la Armería** (mapa 12), con élites y jefes hechos con sus monstruos; y la **comparación de los diálogos del original** (907 líneas de historia): las 70 que faltaban, salvo los textos de la demo. Las **salas de acertijos quedan fuera** (son minijuegos que no encajan en un survivor y no tienen diálogos propios) | ✅ |
| — | **Pausa de MagicCraft-Survivors**: con la 2.1 el juego queda terminado. Se hace el **port survivor de *Wizards and Guns*** en su propio repo (mismo actualizador y formato de roadmap) | — |
| 2.2 | **Crossover con *Wizards and Guns***, cuando su port esté hecho: su mago como personaje invitado aquí (su arma como varita especial, sus disparos como hechizos de ranura), su bioma, enemigos y jefe como piso extra (también en Sin Fin y en el modo clásico), reliquias inspiradas en su juego; y el mago de Magicraft como invitado en su port. Mismo actualizador y guardado compartido | ⬜ |

## Auditoría original vs port (hecha en la 2.1.15)

Comparación de las tablas, los textos y el código del cliente original de Magicraft con lo que tiene el port.

**Completo:** hechizos, varitas, pociones, maldiciones, conjuntos de reliquias, personajes, la chica, el modo Sin Fin (32 oleadas) y las reliquias (con las «(modificadas)» del Sin Fin). Lo que no está de esas tablas son entradas internas del original sin nombre ni texto (49 hechizos de prueba, 1 varita, la reliquia y la maldición 999).

**Falta (y en qué versión entra):**

| Qué | Cuánto | Versión |
|---|---|---|
| Objetos rompibles con premio (cajas, vasijas, arbustos de bayas, cajas de hierro…) | 97 tipos | 2.1.16 ✅ |
| Objetos de mapa (espantapájaros + investigación, convertidora, «todo en uno», cofre con pinchos, reloj de pinchos, columnas, pozo inverso, agujero verde, NPC encerrados) | ~10 | 2.1.16 ✅ (el agujero verde es solo decorado) |
| Monstruos de los pisos 1 a 10 (sobre todo variantes grandes y especiales) | ~80 | 2.1.17 ✅ (41 que salen en las salas de esos pisos; el resto son variantes de Difícil/Pesadilla o no salen en salas) |
| Élites de los pisos 1 a 10 y jefes sin nombre en los textos | ~7 élites, 5 jefes | 2.1.17 ✅ (Araña gigante; las demás no salen en salas de los pisos 1 a 10) |
| Crías que invocan jefes y élites | ~12 | 2.1.17 ✅ (11) |
| Capítulo mecánico: monstruos, élites «Súper» y jefes | 8 de ~40 hechos; el resto sin arte en el cliente | 2.1.18 |
| Colaboración con Enter the Gungeon (enemigos) | 19 (las 50 salas del escenario 207) | 2.1.19 ✅ (la Armería, mapa 12) |
| Salas de acertijos | ~24 | Fuera: minijuegos sin diálogos propios |

**Notas:** algunos enemigos podrían estar ya en el port con otro nombre o como variante de dificultad: se confirma uno por uno al meterlos. Los «compañeros» del original (33 unidades) no se cuentan: el port hace las invocaciones con su propio código. Los diálogos se compararon en la 2.1.19 (907 líneas de historia; añadidas las 70 que faltaban, salvo los textos de la demo).

## Lecciones para el próximo roadmap

Las correcciones 2.1.x salieron de jugar en el móvil de verdad. En otro juego conviene meterlas en el plan **desde el principio**, en la versión que corresponda, en lugar de arreglarlas al final:

| Dónde entra | Qué planear desde el inicio | Lo aprendido en |
|---|---|---|
| Actualizador (primera versión) | **Por capas desde el día 1**: un parche base y capas pequeñas con solo lo cambiado; datos y texturas sin reiniciar; el código que carga las capas, separado del resto para poder parchearlo | 2.1.13 |
| Interfaz (cada versión con menús) | **Todo menú cabe en un móvil vertical**: textos que bajan de línea, nada más ancho que la pantalla, listas que se arrastran con el dedo sin pulsar botones por error; prueba automática de todas las pantallas en vertical, horizontal y PC | 2.1.2, 2.1.4, 2.1.6 |
| Diálogos e historia | Diálogos en **bocadillo de cómic** que crece hacia arriba y nunca se sale de la pantalla | 2.1.4 |
| Visibilidad (cada versión con arte) | Comprobar con capturas que **cada objeto, NPC, altar y efecto se ve** y que cada enemigo usa su propio sprite; lo que se equipa (coronas, armaduras) se ve en el personaje | 2.1.1 |
| Balance (cada versión con contenido) | Jefes con **tope de daño por segundo** (que siempre duren un mínimo); dificultad por defecto que sea un reto; economía revisada (oro y botín) con el bot | 2.1.4, 2.1.5 |
| Mapas | **Progresión por orden** (mapa y dificultad) y suelo que no da saltos con texturas de cualquier tamaño | 2.1.10, 2.1.11 |
| Automatización (versión propia) | Pociones, mejoras y armado automáticos según el personaje, con **botón flotante AUTO** editable en el HUD y desactivable | 2.1.7, 2.1.12 |
| Exportación (primera APK) | **APK de menos de 100 MB desde el principio** (límite de GitHub): texturas grandes en WebP con pérdida (calidad 0,85), interfaz e iconos sin pérdida | 2.1.15 |
| Automatización | Todo lo automático, **con pausa o sin pausa** a elegir; tienda, eventos y fin de partida también automáticos | 2.1.15 |
| Interfaz de mejoras | **Transparencia desde el principio**: toda mejora muestra sus números (estadísticas completas y antes → después) | 2.1.14 |
| Sensación | Sacudida de cámara suave por "trauma" y pausa de impacto en golpes grandes, con opción para quitarlas | 2.1.14 |
| Opciones | Una pestaña **Mod Plus** para todo lo que no viene del juego original, desde la primera opción añadida | 2.1.9 |
| Fin de partida | Qué pasa con lo que sobra (baúl pequeño o venta barata) para que no se pierda pero no haga rico al jugador | 2.1.7 |
| Revisar si el arte es de relleno antes de prometer contenido | En la 2.1.18 el roadmap prometía ~64 unidades mecánicas y solo 8 tenían dibujo real: comprobar el arte (imágenes repetidas) al hacer la auditoría, no al implementarla |

## Plan de las próximas versiones

También irá en GitHub como hitos e issues. Se publica con `python3 tools/roadmap/publicar.py` desde `tools/roadmap/plan.json`.

## 0.0 en detalle: auditoría (hecha)
- **Compilación**: Unity **Mono** (`Magicraft_Data/Managed/Assembly-CSharp.dll`), no IL2CPP. El código se lee completo con ILSpy (3.682 archivos): la lógica de varitas, gatillos y hechizos se puede copiar fiel. Usa Unity DOTS (Entities, Burst, Rukhanka) para el combate.
- **Datos**: tablas JSON en `TextAsset` (`Configs/…` dentro de `resources.assets`), cargadas con Newtonsoft. Se extraen con `tools/extraer/textos.py` (UnityPy).
- **Contenido**: 343 entradas de hechizos (proyectiles, modificadores y pasivos, con 3 niveles), 136 varitas, 127 reliquias, 537 unidades (monstruos, élites, jefes, objetos), 61 maldiciones, 34 pociones, 26 investigaciones, 12 sets, 22 recursos, 4 tablas de salas de unas 285 salas cada una, modo Sin Fin con 32 oleadas.
- **Textos**: 16 idiomas, **español de España incluido** (861 de 1.039 textos de hechizos con traducción; los vacíos son entradas sin texto).
- **Arte**: 10.961 texturas, 6.632 sprites, 15.215 sistemas de partículas, 1.482 clips de animación. El mago y los personajes grandes (jefes, élites, NPC, compañeros) son **esqueletos Spine 4.2** (el mago tiene 350 piezas de aspecto).
- **Audio**: 885 clips de audio de Unity (sin FMOD ni Wwise): se convierten directo a `.ogg`.
- **Móvil**: el código ya distingue móvil (`GameMgr.IsMobile_Static`, `LoadPlatformAsset`, prefabs `_Mobile`, `MobileVirtualButtonData`).
- **Decisión tomada en la 0.1**: los esqueletos Spine se **pre-renderizan a hojas de sprites** con `tools/spine/render.mjs` (más ligero en Android y como en los otros ports).
- Los archivos originales del cliente (`.assets`, `.resS`, ejecutables) **no** se suben al repo; sí los recursos convertidos que el juego necesita (sprites, iconos, audio y datos en `assets/` y `data/`). Detalle completo en `docs/inventario.md`.

## 0.1 en detalle: prototipo jugable grande (hecha; detalle en CHANGELOG.md)
- Mago original con sus animaciones (quieto, andar, lanzar, daño, muerte) en 4 u 8 direcciones.
- **Una varita** con sus ranuras originales que lanza sola hacia el enemigo más cercano, en orden de izquierda a derecha, con maná e intervalo.
- 30+ hechizos y modificadores reales del primer tramo del juego, con sus datos originales.
- Enemigos del primer piso con sus sprites, vida y ataques; oleadas que crecen con el tiempo.
- Gemas de EXP, subida de nivel con elección de 3: **hechizo nuevo, modificador, ranura extra o reliquia**.
- Oro que sueltan los enemigos (para la tienda de la 0.6).
- Élites a partir del minuto 5 y jefes en los minutos 10, 20 y 30.
- Pantalla de derrota y victoria con estadísticas.

## 0.4 en detalle: varitas completas
- Cada varita con sus datos originales: número de ranuras, maná máximo, regeneración, intervalo entre lanzamientos, tiempo de recarga y rasgo especial.
- **Varias varitas a la vez** (cantidad configurable): cada una lanza su propia cadena en paralelo.
- **Editor de varita** en la pausa: arrastrar hechizos entre ranuras, entre varitas y a la bolsa; vista previa del orden de lanzamiento y del coste de maná.
- **Auto-armar**: opción que coloca los hechizos nuevos en el mejor hueco según el tipo (modificadores antes de su proyectil, gatillos con su carga).
- **Apuntado**: al más cercano, al más fuerte, al grupo más denso o en la dirección de la marcha (por varita).
- Las varitas aparecen como botín, en cofres y en la tienda.

## 0.5 en detalle: hechizos y modificadores
- **Proyectiles**: balas mágicas, bolas de fuego, rayos, láseres, minas, sierras, meteoros y el resto del original.
- **Invocaciones** y **zonas** con su duración original.
- **Gatillos**: al impactar, al expirar y con temporizador, lanzando el siguiente hechizo de la cadena como en el original.
- **Multilanzamiento** y lanzamiento en abanico.
- **Modificadores**: daño, velocidad, tamaño, rebote, perforación, división, rastreo, elemento y coste de maná.
- **Elementos y estados**: quemar, congelar, electrocutar, veneno y los demás del original, con sus reacciones.
- **Tope de seguridad** por varita y global, y opción de calidad de efectos para móviles.
- Prueba automática: armar los combos más conocidos y comprobar que no pasan del tope ni bajan de los FPS objetivo.

## 0.8 en detalle: enemigos y jefes
- Todos los enemigos originales agrupados por piso, con su vida, velocidad, ataques y hechizos.
- **Arquetipos**: rápidos, resistentes, a distancia, explosivos, invocadores y voladores.
- **Comportamientos**: manadas, enemigos que huyen heridos y ladrones que roban gemas.
- **Élites** con modificadores (escudo, regeneración, reflejar proyectiles, velocidad).
- **Jefes originales** con sus fases, patrones de ataque y barra de jefe; duración mínima por fase (20 s jefe normal, 50 s jefe final) para que sus ataques se vean.
- **Segador**: enemigo imparable si pasas del tiempo del mapa.

## Sistemas del original y dónde entran
| Sistema original | Cómo entra en el survivor | Versión |
|---|---|---|
| Varitas con ranuras, maná, intervalo y recarga | La varita lanza sola su cadena | 0.1 / 0.4 |
| Hechizos (proyectiles, láseres, invocaciones) | Se consiguen al subir de nivel, en cofres y en la tienda | 0.1 / 0.5 |
| Modificadores y gatillos | Mejoras que se colocan en las ranuras | 0.1 / 0.5 |
| Reliquias | Mejoras pasivas al subir de nivel y en cofres | 0.1 / 0.6 |
| Pociones | Objetos activos con botón | 0.6 |
| Mercader y tienda | Tienda dentro de la partida con el oro | 0.6 |
| Pisos y biomas del mundo aéreo | Un mapa de 30 min por piso | 0.9 |
| Altares, estatuas y salas de desafío | Eventos dentro del mapa | 0.9 |
| Jefes originales | Jefes de los minutos 10, 20 y 30 | 0.8 |
| Personajes jugables | Selección de personaje con su varita inicial | 0.11 |
| Progresión entre partidas | Tienda permanente y desbloqueos | 0.11 |
| Maldiciones (61) | Penalizaciones a cambio de premios en el piso y en el Sin Fin | 0.9 / 0.14 |
| Investigación (26) y recursos (22) | Árbol de mejoras permanentes de la tienda | 0.11 |
| Sets de reliquias (12) | Bonos por juntar las reliquias de un set | 0.6 |
| Compañeros (`Teammate`) y chica a activar (`ActivateGirl`) | Aliados que pelean solos | 0.11 |
| Modo Sin Fin (32 oleadas) | Modo aparte | 0.14 |
| Salas del original | Modo clásico aparte | 1.1 |
| Colaboraciones del cliente | Contenido extra | 1.2 |

## Tomado de Ragnarok Survivor y Animon Survivor (y dónde entra)
| Función | Versión |
|---|---|
| Actualizador con parches, huella nativa y vuelta atrás | 0.2 ✅ |
| Opciones con pestañas y editor de HUD con perfiles y preajustes | 0.2 ✅ / 0.3 ✅ |
| Pooling y grid espacial | 0.3 ✅ |
| Bot de pruebas y simulador de balance | 0.1 ✅ / 0.3 |
| Comportamientos de monstruos (manadas, ladrones, los que huyen, invocadores) | 0.8 |
| Segador | 0.8 |
| Minimapa y flecha guía | 0.9 |
| Dificultad por mapa ★ → ★★★★★ | 0.9 |
| Logros, desbloqueos en cadena y enciclopedia con bonos (→ Grimorio) | 0.11 |
| Tienda permanente con moneda | 0.11 |
| Rebalanceo de economía y jefes con bot (lección de la 0.18.1 de Animon: la tienda debe durar 20–30 partidas y los jefes 20–90 s) | 0.11 / 1.0 |
| Guardado con ranuras, respaldo y exportar/importar | 0.12 |
| Desafíos con multiplicador | 0.12 |
| Menú con margen seguro, editor de menú y botones de desarrollador ocultos | 0.7 |

## Estructura de una partida (configurable)
- 0–5 min: supervivencia inicial con la varita de inicio.
- 5–10 min: más enemigos, aparición de élites y primer cofre de varita.
- 10 min: primer jefe.
- 10–20 min: más densidad, mercader y segundo jefe en el minuto 20.
- 20–30 min: oleadas avanzadas y jefe final del piso en el minuto 30.
