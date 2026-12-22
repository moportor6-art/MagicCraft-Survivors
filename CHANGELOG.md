# Cambios

## 2.1.28 — Crossover con Wizards and Guns: el Gunmancer

**El Gunmancer**, de Wizards and Guns Survivor, como personaje 13 (*Conjunto del Gunmancer*), con sus habilidades:
- **Desbloqueo, difícil**: termina el **Mundo completo** (los 10 pisos seguidos) en **★★★★ o más**.
- **Sus sprites** de Wizards and Guns: quieto y andando, de frente y de espaldas, y su muerte. Sale a su tamaño y sin las piezas del mago encima, porque no le encajan.
- **Sus armas como varitas**: el tambor es la fila de ranuras y la recarga, el enfriamiento, igual que en Wizard with a Gun.
  - Nivel 1, **Revólver del Gunmancer**: 6 balas mágicas seguidas, recarga 1,1 s y crítico 8 %.
  - Nivel 2, **Trabuco del Gunmancer**: lanzamiento múltiple, dispersión y disparo triple.
  - Nivel 3, **Carabina del Gunmancer**: penetración, lanzamiento preciso y crítico 15 %.
- **Su reliquia, Gunmancer**:
  - la **esquiva del original** con cargas: cada carga evita un golpe entero, te aparta y se recarga en 2,2 s; de 1 a 3 cargas según el nivel;
  - críticos +5 % por nivel.
- **Armería**: su botón de Entrenar se llama así y entrena todo lo de siempre.
- **Árbol de investigación** (botón nuevo en su tarjeta): 10 nodos en 4 filas, como el árbol de la Torre de Wizard with a Gun. Se pagan con diamantes, una vez, y valen en todas sus partidas.
  - Fila 1: Recámara extra y Recarga rápida (−15 %).
  - Fila 2: Balas de fuego, de escarcha, de chispa y venenosas (cristales en el arma), y Esquiva entrenada (+1 carga).
  - Fila 3: Balas buscadoras (Rastreo) y Segunda arma (empiezas también con el Trabuco).
  - Fila 4: Arsenal completo (empiezas también con la Carabina).
- Herramienta `tools/cruce_2128.py` (sprites e iconos desde el repo de Guns, varitas, reliquia, personaje y árbol). Nueva prueba `_test/cruce2128.gd`.

## 2.1.27 — +50 % de dificultad en general

Afecta a todos los mapas, las 5 dificultades y todos los modos (Mundo completo, clásico, sin fin, desafíos):
- **Vida** de todos los enemigos, élites y jefes ×1,5.
- **Daño** de los enemigos ×1,5: el de contacto, las balas y las ondas de los jefes. El segador no cambia.
- **Jefes**: duran al menos un 50 % más aunque tu build sea muy fuerte. El aguante de jefe pasa de 30 s a 45 s como mínimo, ajustado por la dificultad.
- Se ajusta en `data/balance.json` → `enemigos` (`dureza_vida`, `dureza_dano`, `jefe_segundos_min`).

## 2.1.26 — Lista completa: defensa, control, recogida y economía

**Entrenar** (por personaje, con diamantes; abisales con esencia):
- **Armadura** −3 % de daño recibido por nivel.
- **Esquiva** +2 % (cara, como los críticos).
- **Robo de vida** +3 % de curarte 2 PS al matar (cara).
- **Velocidad de proyectil** +6 %.
- **Empuje** +10 %.
- **Maná por baja** +0,5 PM en todas tus varitas.
- **Imán** +12 % de radio de recogida.
- **Experiencia** +5 % por gema.
- **Probabilidad de oro** +10 %.
- Nueva **carencia de daño**: personajes cuya varita inicial hace menos daño que la normal (Conjunto 8).

**Mercader** (en la partida, con oro): Piel de roble (armadura +4 %), Paso etéreo (esquiva +3 %), Sed de sangre (robo de vida +4 %), Viento de cola (proyectiles +10 % de velocidad), Golpe firme (empuje +15 %), Cosecha arcana (+1 PM por baja), Imán (+20 %), Sabiduría (+8 % de experiencia) y **Bolsa de la suerte** (+20 % de oro).

## 2.1.25 — Duración de proyectiles e invocaciones y proyectiles extra

**Entrenar** (Personajes, con diamantes):
- **Duración de proyectiles**: +6 % por nivel.
- **Duración de invocaciones**: +8 % por nivel.
- **Proyectiles extra**: +1 proyectil en cada hechizo (no en invocaciones). Muy fuerte: **tope 2**, **6 veces más cara** (90 ◆ y 180 ◆) y **sin niveles abisales**.

**Mercader** (en la partida, con oro):
- **Persistencia**: proyectiles +10 % de duración (hasta 5).
- **Vínculo duradero**: invocaciones +12 % de duración (hasta 5).
- **Multicanalización**: +1 proyectil por hechizo; 90 de oro y solo 2 compras.

## 2.1.24 — Regeneración de vida

- **Entrenar** (Personajes, con diamantes): nueva estadística **Regeneración de vida**, +0,3 PS por segundo por nivel (1,5 PS/s al nivel 5; 2,1 PS/s con los niveles abisales).
- **Mercader** (en la partida, con oro): nueva pasiva **Savia**, +0,5 PS por segundo por compra, hasta 6 (3 PS/s).
- Regenera hasta la vida máxima y se suma al Colgante del espíritu del árbol.
- Los PS máximos ya estaban: Entrenar (+6 por nivel) y Vigor en el mercader (+10).

## 2.1.23 — Pasivas abisales y aura abisal

En Personajes → Entrenar, nueva sección **Pasivas abisales ✦**: se compran **una vez por personaje** con esencia abisal.
- **Sobrecarga arcana** (30 ✦): con la varita llena de maná, sus hechizos hacen **+15 % de daño**.
- **Segundo aliento** (40 ✦): una vez por partida, al caer **revives con el 30 % de la vida** (se suma a las cargas del Reloj de arena si lo llevas).
- **Eco del abismo** (35 ✦): cada **10 bajas**, el siguiente hechizo **no gasta maná** (sale aunque la varita esté vacía).
- **Aura abisal**: el personaje con las tres lleva un anillo morado que late a sus pies, con chispas que suben.

## 2.1.22 — Esencia abisal y 5 estadísticas nuevas en Entrenar

**Estadísticas nuevas** en Personajes → Entrenar (12 en total), con diamantes:
- **Daño** +4 % por nivel.
- **Área de hechizo** +5 %.
- **Velocidad de movimiento** +4 %.
- **Probabilidad de crítico** +2 % y **Daño crítico** +10 %: cuestan **el doble**.

**Esencia abisal ✦** (moneda nueva, solo en modos extremos: **★★★★, ★★★★★ o mapas 9 a 12**):
- La sueltan las élites (1) y los jefes (5); al ganar, un bono de 10 por cada estrella por encima de ★★★ (mínimo 10) y 10 más en los mapas 9 a 12.
- Sale en el resumen de la partida y se guarda con la partida en curso.
- Sirve para los **niveles abisales**: cuando una estadística llega a su tope, la esencia la sube **2 niveles más** (carencias de 8 a 10; el resto de 5 a 7). 6 ✦ el primero y 12 ✦ el segundo (el doble en los críticos).

## 2.1.21 — Más difícil en todas las dificultades y mapas

**Dificultades** (vida · daño · aparición · élites; antes → ahora):
- ★ Paseo: 0.9 → 1.15 · 0.7 → 0.9 · aparición ×1.15 → ×1.05.
- ★★ Normal: 1.3 → 1.75 · 1.0 → 1.35 · ×1.0 → ×0.86 · élites cada ×0.85 (≈ el ★★★ de antes).
- ★★★: 1.85 → 2.55 · 1.3 → 1.75 · ×0.88 → ×0.76.
- ★★★★: 2.5 → 3.5 · 1.6 → 2.2 · ×0.78 → ×0.67.
- ★★★★★: 3.4 → 4.7 · 2.0 → 2.8 · ×0.68 → ×0.58.
- Las recompensas de ★★★ en adelante también suben (×1.25, ×1.5 y ×1.85).

**Mapas**: cada mapa pega y aguanta más que el anterior (vida ×1.0 en el 1 hasta ×2.1 en el 12; daño ×1.0 hasta ×1.5). En Mundo completo la vida por piso se queda como estaba (allí ya sube piso a piso) y el daño sí sube.

**Enemigos**: daño de contacto 4 → 5 (élites 6 → 8, jefes 10 → 14), balas 3 → 4, y la vida crece un 7 % por minuto (antes 5 %).

**Arreglo**: las balas de los enemigos no subían con la dificultad ni con el mapa (pegaban igual en ★ que en ★★★★★). Ahora sí.

Bot de balance (mapa 1, sin ayudas): en ★★ Normal antes llegaba al minuto 10 casi sin daño; ahora tiene que esquivar y en ★★★★★ cae hacia el minuto 10 (antes aguantaba 15 minutos con la vida llena).

## 2.1.20 — Entrenamiento de personajes y pasivas del mercader (maná y recarga)

**Entrenamiento (menú Personajes → botón Entrenar):** cada personaje desbloqueado se mejora para siempre con diamantes en 7 aspectos:
- Regeneración de PM +1.5/s y +6 % por nivel.
- PM máximos +8.
- Recarga de varitas −4 %.
- Coste de maná −4 %.
- Recarga de la habilidad −5 %.
- PS máximos +6.

**Carencias:** se detectan con su varita inicial (poca regeneración, pocos PM o recarga lenta) y salen marcadas. Cuestan un 40 % menos y llegan a nivel 8 (el resto, a nivel 5). Precio: 15 ◆ + 15 por nivel.

Recarga y coste de maná tienen un tope total de −40 % sumando entrenamiento y mercader.

### Pasivas del mercader

El mercader vende **3 pasivas al azar** por visita, con el oro de la partida. Cubren las carencias de maná y recarga de los personajes:
- **Flujo arcano**: regeneración de PM +3/s (hasta 8 veces).
- **Fuente de maná**: regeneración de PM +15 % (hasta 6).
- **Reserva arcana**: PM máximos +15 (hasta 8).
- **Reloj de arena**: recarga de las varitas −8 % (hasta −40 %).
- **Canalización eficiente**: coste de maná −8 % (hasta −40 %).
- **Mente serena**: habilidades del personaje +10 % más rápidas (hasta 5).
- **Vigor**: PS máximos +10 (hasta 6).

Cada compra sube su precio un 50 %. Duran toda la partida y se guardan con ella. La tienda automática también las compra.

## 2.1.19 — Auditoría original vs port IV: la Armería (Enter the Gungeon) y los diálogos del original

**La Armería, piso extra 12 (colaboración con Enter the Gungeon):**
- Los **19 monstruos** de la colaboración del original, con el arte que trae el cliente y no con un dibujo de relleno.
  - En la mayoría, el cuerpo, la mano y el arma vienen compuestos tal como están en su prefab.
  - Los murciélagos y la Doncella de plomo traen su animación original.
  - El Artillero de cadena y el Maníaco de las armas salen de su Spine.
- **Cada uno con su arma**, según su descripción del original:
  - Monstruo escopeta rojo, azul y experto: ráfagas en abanico (el experto apunta a donde vas).
  - Monstruo bala: dispara; el encapuchado, en ráfaga; el veterano anticipa tu movimiento.
  - Bala francotiradora: te apunta con una mira láser roja antes de disparar.
  - Monstruo granada y Banshee bomba: se lanzan contra ti y explotan (la Banshee además chilla anillos de balas).
  - Aprendiz de mago pistolero: ráfagas y teletransporte.
  - Murciélago bala, Murciélago pistola y Murciélago rey: vuelan y disparan (el rey, en abanico ancho).
  - Maníaco de las armas: ráfagas largas.
  - Artillero de cadena: barre a su alrededor con la cadena.
  - Doncella de plomo: anillos de balas.
  - Monstruo Kiki: lanza huevos que estallan en balas.
  - Monstruo cubo de hielo: embiste deslizándose.
  - Bala fantasmal: se vuelve invisible y reaparece para disparar.
- En el original salen en una zona propia de 50 salas, sin jefe. Aquí son un piso extra como la Legión mecánica, con oleadas que van sumando monstruos.
  - **Élites**: Doncella de plomo de hierro, Murciélago rey furioso y Mago pistolero.
  - **Jefes**: versiones gigantes de sus monstruos (Doncella de plomo colosal, Rey de los murciélagos bala, Gran artillero de cadena y el **Archimago pistolero** como jefe final).
- **Los pisos extra (Legión mecánica y la Armería) se abren al ganar el piso 10.** La tarjeta dice «Colaboración con Enter the Gungeon».

**Diálogos del original:** comparé las 907 líneas de historia del cliente con las del port. Faltaban 70:
- Una línea suelta en las escenas de Dave, Bancho y John Watson, ya puesta en su sitio y con quien la dice.
- **Tras vencer a Watson**, el final que faltaba: Dave encuentra el espejo del pueblo del mar y descubre cómo volver a casa.
- **El productor** ahora te cuenta una de sus tres charlas (el modo multijugador, Magicraft 2 o por qué parece un perro), una al azar. En el original eliges la pregunta.
- **El prólogo del original**: la partida de rol con el grupo («¡Tanque, mantén la amenaza!»), el «voy al baño»… y el despertar en otro mundo («¿Un bastón?»). En el final, el grupo sigue esperando a que vuelvas del baño.
- **Los monstruos mecánicos hablan en combate** con sus 29 frases del original («¡Alerta! ¡Intruso humano detectado!», «¡¿Por qué dispara ese palo?!»…) en un bocadillo. Sale uno cada 14-24 s y nunca tapa lo que diga un NPC.
- **Lo que no se añade**: los textos de la demo («has llegado a lo más profundo de esta versión…»), porque el port es el juego completo.
- Las **salas de acertijos** se quedan fuera: son minijuegos que no encajan en un survivor y no tienen diálogos propios.

**Herramientas y pruebas:**
- Herramientas nuevas: `tools/datos_219.py`, `tools/dialogos_219.py` y `tools/extraer/compone_prefab.py`. Esta última compone el aspecto de una unidad desde su prefab.
- Pruebas nuevas: `_test/gungeon.gd` (cada monstruo dispara o explota, y todos tienen arte) y el bot de 30 minutos en la Armería.

## 2.1.18.4 — Auditoría completa de modificadores, invocaciones y pasivos

Revisé uno por uno los 40 hechizos de ataque e invocaciones combinados con los 50 modificadores (2.040 combinaciones) y los 26 pasivos. Cada combinación se lanza contra una fila de enemigos y se mide si el modificador cambia algo: daño, enemigos golpeados, duración, distancia, velocidad, estados, copias, teletransporte. Lo que estaba roto:

- **Los gatillos no funcionaban nunca**: Dueto, Fuegos artificiales deslumbrantes, Enredo y Eco. La varita se paraba en el hechizo de la izquierda y el gatillo se leía en el siguiente lanzamiento como un modificador suelto, sin efecto.
  - Ahora se leen con su hechizo de la derecha, y el editor de varitas lo muestra («Bala mágica → Dueto: Láser»).
- **El Grimorio autómata no hacía daño**: disparaba una copia de sí mismo con 0 de daño. Ahora, como en el original, lanza el primer hechizo de ataque a su derecha en la varita. Si no hay ninguno, lanza Balas mágicas. Lo que lance lleva los modificadores que tenga el Grimorio delante.
- **Los hechizos que terminan de golpe ignoraban los efectos finales**: Láser, Explosión arcana, Tormenta eléctrica, Adava Keravda, Espada Rompemagia, Meteorito, Frasco alquímico, Mina trampa y Bomba estelar. Ahora sí aplican el Cristal de trueno, la Teletransportación final, la Separación, el Dueto y los Fuegos artificiales en el punto donde acaban.
- **Las invocaciones no aplicaban los cristales**: el aura del Cráneo, el zarpazo de la Mano, el rayo del Pilar y los bichos del Nido no envenenaban, quemaban, congelaban ni ralentizaban. Ahora sí, y además usan el crítico del hechizo. Las balas del Pop y del Genio ya se aceleran con el Acelerador.
- **Cadena de rayos**: ahora, como en el original, un rayo une el hechizo con el anterior (o contigo) y daña todo lo que hay en medio. Antes solo dañaba lo que tocaba el propio hechizo y casi nunca se notaba.
- **Burbuja de agua condensada con Órbita**: ahora gira a tu alrededor. Es lo único que faltaba de la Órbita después de la 2.1.18.3.
- **Pasivos**: los 26 hacen lo que dicen. Sin cambios.
- **Lo que no cambia, y por qué**:
  - En las combinaciones que siguen sin efecto, el modificador no tiene sentido con ese hechizo, igual que en el original. Por ejemplo, el Acelerador o la Duración en un Láser instantáneo, la Penetración en hechizos que ya atraviesan todo, o el Rebote en un rayo continuo.
  - Los modificadores de invocación sobre proyectiles ya avisan en el editor desde la 2.1.18.3.
- **Herramienta y prueba nuevas**:
  - `_test/matriz_mods.gd` lanza la matriz completa (`-- familias=… mods=…` para acotarla).
  - `_test/matriz_mods.gd -- comprobar` comprueba las 13 combinaciones que estaban rotas.
  - `_test/pasivos_audit.gd` revisa los pasivos.

## 2.1.18.3 — Auditoría de modificadores: Órbita en hechizos especiales, veneno visible y aviso de modificadores sin efecto

No era cosa del personaje ni de la Guadaña de muerte. Al revisar la varita (Cristal de veneno + Cordón umbilical + Órbita + Serpiente espectral) salieron tres problemas:

- **Órbita no funcionaba en los hechizos especiales**: solo la respetaban los proyectiles normales. La **Serpiente espectral**, la **Hoja bumerán**, la **Mariposa**, el **Agujero negro**, la **Nova arcana** y la **Mina trampa** salían volando como si no la tuvieran. Ahora giran alrededor del mago con el radio y la duración de la Órbita. Lo mismo vale para **Autorrastreo** y **Órbita libre**.
  - La serpiente sigue ondulando mientras gira.
  - El bumerán en órbita no vuelve a la mano: corta a los enemigos cada medio segundo.
- **El veneno no se notaba**: sí hacía daño, pero sin ninguna señal. Ahora el enemigo envenenado se tiñe de verde y suelta burbujas verdes. Con quemadura (Cristal de llama, Arpón de fuego…) se tiñe de naranja con chispas.
- **Cordón umbilical delante de un proyectil no hace nada**: en el original solo afecta a las invocaciones, igual que Suero de trol, Parásito, Indomabilidad, Explosión de cadáver, Enlace de alma, Invocación fusionada y Esencia del alma.
  - El editor de varitas ahora avisa debajo del hechizo: «Ojo: sin efecto aquí (solo sirve con invocaciones)».
  - Al colocarlos (a mano con auto-armar o en automático), estos modificadores van delante de una invocación si tienes alguna.
  - El modo automático casi no los elige si no llevas ninguna invocación.
- Prueba nueva: `_test/orbita_mods.gd` (Órbita con 6 tipos de hechizo, veneno aplicado, aviso del editor y colocación del Cordón).

## 2.1.18.2 — Actualizador de un solo botón en el menú

- Junto a **Opciones**, en el menú principal, hay un botón **Actualizar** que hace todo con un toque:
  - **Un toque** busca la última versión. Si hay una nueva, la descarga sola y muestra el porcentaje.
  - Si la versión necesita reinicio, el botón cambia a **Reiniciar para aplicar** (en Android, **Cerrar para aplicar**). Otro toque y listo.
  - Si solo cambian datos, texturas o sonidos, se aplica al momento sin reiniciar.
  - Si al abrir el juego ya encontró una versión nueva, el botón sale en dorado: **Actualizar a X (tamaño)**.
  - Si hace falta una APK nueva, el botón la abre para descargarla. Sin conexión, sale **Sin conexión: reintentar**.
- **Opciones → Actualizador** sigue igual, con todas sus opciones.
- Prueba nueva: `_test/menu_actualizar.gd`.

## 2.1.18.1 — Invocaciones en enjambre y duendecillos con láser

- **Las invocaciones cazan en enjambre**: antes flotaban a tu lado y atacaban desde ahí. Ahora, si hay enemigos a unos 7,5 m, cada una elige su propia presa y vuela a por ella. Se reparten entre los enemigos en vez de ir todas al mismo, y prefieren a los jefes. Rodean a su presa, cada una por su lado, y cuando no queda nadie vuelven contigo. Si la presa se aleja más de 10,5 m de ti, la sueltan.
- **Cada invocación tiene su papel**:
  - **Mano de Cthulhu**: cuerpo a cuerpo, rebota tras cada zarpazo.
  - **Cráneo de Cthulhu**: se mete en medio de la horda con su aura.
  - **Pop**: a corta distancia.
  - **Grimorio autómata** y **Nido explosivo**: a media distancia.
  - **Genio**: se queda atrás y gira más despacio.
  - **Pilar de luz**: sigue fijo en el suelo.
- Al volar se inclinan, miran hacia donde van y dejan una estela. Su brillo se vuelve rosado mientras cazan.
- **Duendecillo guardián**: siguen girando a tu alrededor y borrando balas. Además, cuando hay un enemigo a menos de 5,5 m, cada uno se separa, se estira en un **láser verde** que atraviesa la fila de enemigos y vuelve a ser bolita en su sitio. Cada duendecillo va a por un enemigo distinto. Mientras vuelan siguen borrando las balas que tocan. Daño por golpe: 5 + 0,5 por nivel, con tus bonus de daño.
- El monitor de daño por hechizo ya cuenta el daño de las invocaciones bajo su hechizo y tiene una línea nueva, «Duendecillos guardianes».
- Prueba nueva: `_test/enjambre.gd`. Comprueba que las invocaciones se reparten las presas y vuelven al acabar, y que los duendecillos se separan, disparan el láser y vuelven a su forma.

## 2.1.18 — Auditoría original vs port III: el capítulo mecánico (lo que tiene arte) + hotfix + automático más listo

**Hotfix (cierre en partidas largas):**
- Los rayos, láseres y chorros golpean los objetos en cada fotograma, y cada golpe creaba un texto de daño, dos chispas y una animación nuevos. En partidas largas eso eran cientos de nodos por segundo.
- Ahora el daño a cada objeto se acumula y se muestra como mucho ~8 veces por segundo. Hay un tope de 20 textos a la vez, y las animaciones viejas se cancelan antes de empezar otra.
- Es la causa más probable del cierre al minuto ~22 del mapa 2. Con renderizado real no logré reproducirlo (30 minutos en el mapa 2 sin cerrarse), así que si vuelve a pasar, avísame.

**Modo automático más inteligente:**
- Con las varitas llenas ya no aprende hechizos nuevos que se quedarían sueltos en la bolsa. Prioriza subir de nivel los que llevas montados, y si no los ofrecen, coge ranura, varita o reliquia. Solo coge un hechizo suelto si no hay ninguna otra opción.
- Con una varita nueva o una ranura nueva, monta solo los mejores hechizos de la bolsa para tu personaje. Después vuelve a aprender la magia ideal del personaje y la va mejorando.
- La mejora de un hechizo va siempre al que llevas montado en la varita (antes, si tenías una copia en la bolsa, la mejora iba a la copia).

- **8 monstruos mecánicos del original** en la **Legión mecánica** (mapa 11), con su arte, vida, velocidad e IA del original: Reptador, Tirador, Embestidor y Embestidor pesado, Monstruo volador y Monstruo volador pesado, Bobina y Torreta. Se mezclan con los enemigos que ya tenía el mapa y entran en las oleadas según su vida.
- **Crías mecánicas**: la Matriz defensiva y el Comandante de la legión ya invocan Reptadores, Tiradores y Monstruos voladores en lugar de enemigos cualquiera.
- **Sin Fin**: 8 unidades del capítulo mecánico que usaban un enemigo prestado ya usan el suyo.
- **Lo que NO entra, y por qué**: al revisar el arte del cliente original resulta que **casi todo el capítulo mecánico no tiene dibujo propio**. Sus iconos son una imagen de relleno repetida (la calavera del Mago esqueleto fusionado), y los modelos de las élites «Súper» y de los jefes nuevos son todos el mismo retrato. En el juego original esos enemigos se dibujan con otro sistema cuyos sprites no vienen en los archivos que tenemos. Por eso no los he metido con un dibujo falso. Se quedan fuera:
  - 21 monstruos: Cañón, Saltador, Monstruo láser, Teletransportador, drones, Aniquilador, Lanzamisiles, Peonza, Cubo de rayos, etc.;
  - las 18 élites «Súper»;
  - los 6 jefes: Arma hexápoda, Armadura de artillería flotante, Núcleo de control electrónico, Rueda rodante I y II, Portadrones.
  
  Los 5 jefes mecánicos que ya tenía el mapa (Horno, Tanque, Pionero, Matriz y Comandante) siguen igual.
- Herramienta nueva: `tools/datos_218.py`. Detecta sola el arte de relleno; si algún día aparecen los sprites, basta con volver a ejecutarla.
- Prueba nueva: los mecánicos aparecen con su arte, se mueven, mueren, están en las oleadas de la Legión mecánica, y la Matriz invoca sus crías.

## 2.1.17.1 — Arreglo: la magia rompe los objetos

- **Todos los tipos de hechizo golpean ya los objetos rompibles**: antes solo los proyectiles normales. Los rayos y láseres, los chorros continuos (Rayo desintegrador, Chorro de alta presión, Aliento de dragón), los tajos de espada y las zonas de daño los atravesaban sin hacerles nada. Los chorros continuos, además, apuntan a la caja marcada cuando no hay enemigos.
- **Ahora se nota el golpe**: el objeto tiembla, se pone rojo, saltan astillas y sale el daño que le hiciste (antes era un destello blanco casi invisible).
- Las columnas y los cristales (los más duros) aguantan menos: 60 de vida en lugar de 80; las cajas de hierro, 90 en lugar de 120.
- Los hechizos que atraviesan (Perforar) siguen pasando a través, pero ahora les hacen daño visible al pasar.

## 2.1.17 — Auditoría original vs port II: enemigos de los pisos 1 a 10 y crías de jefes

- **41 monstruos y 1 élite del original que faltaban**, cada uno en el mapa de su piso (sacados de las salas del original) y con su arte, vida (misma escala que el resto del mapa), velocidad y sonidos originales:
  - Bosque de setas: Lirio de agua, Orbe recolector creciente y mucoso, mixto y venenoso, Hongo infeccioso grande, Hongo mutante grande, Huevo grande de araña (y el de ojos rojos), Gusano, Flor carnívora, Escarabajo de concha, Cabeza de cara de serpiente, Viscosidad replicante, Pulpo de mariposas sangrientas grandes, Araña colmillo de lobo y la élite **Araña gigante**.
  - Bosque profundo: Fantasma enfurecido, Madre de mariposas sangrientas, Orbe recolector venenoso creciente, Aglomeración maligna, Flor carnívora de tallo largo, Gusano grande, Monstruo tumulto, Lirio de agua ágil, Escarabajo de concha grande y Urna espeluznante.
  - Cripta de huesos: Mago esqueleto, Interceptor grande, Urna fantasmal, Urna fantasmal brillante y Armadura viviente.
  - Cripta del mago: Soldado esqueleto fusionado y Mago esqueleto fusionado.
  - Ruinas carmesí: Ojo abisal, Bestia cornuda grande, Calavera del rey y Espina ósea Chthonia.
  - Ruinas de cristal: Arquero decapitado y Arquero decapitado teletransportador.
  - Templo sumergido: Bebedor de maná y Pilar sombrío grande.
  - Entran en las oleadas según su vida: los débiles pronto y los fuertes (más de 1000 PS en el original) más tarde y menos a menudo.
- **Crías de los jefes y élites del original** (11): al invocar, cada jefe ya no saca enemigos cualquiera del mapa sino sus crías:
  - Devorador eterno → Cría de devorador; El Indescriptible → Sanguijuela, Sanguijuela gigante y Tentáculos agarradores; Legión del nido → Vanguardia, Tirador, Tanque y Obispo del nido; Apóstol → Huevo de apóstol; Rafflesia → Rafflesia joven.
  - La élite **Incubador** suelta 2 crías de incubador cada 7 s.
  - Su vida guarda la proporción del original respecto a su jefe (sin pasar del 12 % de la del jefe).
- El mapa 1 tiene ahora sus propias oleadas (las de siempre más sus monstruos nuevos).
- **Las varitas atacan los objetos rompibles** cuando no hay enemigos a tiro (como en el original, donde apuntas tú): disparan solas a la caja, vasija o barril más cercano y lo rompen. Se puede quitar en Opciones → Mod Plus ("Sin enemigos cerca, disparar a las cajas…"). En cuanto aparece un enemigo, vuelven a él.
- Herramienta nueva: `tools/datos_217.py` (los añade a partir de las tablas del original).
- **No entran** (no salen en las salas de los pisos 1 a 10 del original, los invocan otros o no tienen arte): Hidra voladora, Gusano barbilargo, Cría de deambulador y Lianas; y las variantes que solo existen en Difícil o Pesadilla, que el port ya hace con su propio sistema de versiones reforzadas.
- Prueba nueva: los 53 enemigos nuevos aparecen con su arte, se mueven, mueren sin errores, están en las oleadas de su mapa o como crías, y los jefes invocan las suyas.

## 2.1.16 — Auditoría original vs port I: el mapa

- **Objetos rompibles del original**: las cajas, vasijas, tablones, huesos, cristales, pilares y arbustos del decorado (los mismos sprites del original) ahora se rompen con tus hechizos y con las explosiones, con su sonido. Los hechizos que los tocan se paran como en el original (salvo si atraviesan o rebotan); los que caen del cielo pasan por encima.
- **Dan recursos como en el original** (reglas de `OutputMgr` del cliente):
  - Cajas del bosque: 15 % de 1 moneda (5 monedas del piso 9 en adelante).
  - Cajas de la cripta: 15 % de 1 moneda. Con la investigación **Caja fuerte**, un 3 % salen **de hierro** (brillan y aguantan más) y dan 5 monedas, una llave o 10 de salud, a partes iguales.
  - Arbustos del bosque: con **Bayas silvestres**, un 3 % llevan bayas (salen con fruta) y dan 5 de salud.
  - El resto (vasijas, tablones, huesos, cristales, pilares) solo se rompen, como en el original.
  - Lo roto no vuelve a salir al volver a esa zona. Las monedas siguen la economía del port (cada moneda vale la mitad, 2.1.5).
- **Objetos de mapa del original** (aparecen como eventos):
  - **Convertidora de reliquias**: cambia una reliquia por otra de la misma rareza; la primera vez gratis y luego 20 PS más cada vez (como el original). Aquí cambia la última reliquia que cogiste.
  - **Máquina «todo en uno»**: funde 3 hechizos del mismo nivel de la bolsa en 1 del nivel siguiente.
  - **Cofre con pinchos**: al tocarlo se abre y da un hechizo.
  - **Espantapájaros de entrenamiento**: su interruptor enciende un **medidor de daño por segundo** (últimos 5 s). Con la investigación nueva **Espantapájaros avanzado** (la que faltaba de las 26) da el detalle por hechizo y se puede apagar.
  - **NPC encerrados**: Bella o Grey en una jaula; quédate dentro 3 s para liberarlas y te dan su regalo dos veces.
- **Trampas nuevas del original**: **reloj de pinchos** (una aguja que gira y daña), **columnas que suben y bajan** (arriba son un muro) y **pozo inverso** (dentro, el movimiento va al revés).
- Pruebas nuevas: objetos rompibles (qué se rompe, probabilidades de premio y que se recojan) y objetos de mapa y trampas.
- **Sin cambios respecto al original que quede pendiente aquí**: el agujero verde del original resultó ser solo decorado con luz (no hace nada), así que no hace falta como objeto.

## 2.1.15 — APK nueva de 81 MB y más automático

- **APK nueva (2.1.15) de 81 MB** (antes 128): las texturas grandes (personajes, aspectos, enemigos, jefes, mapas, efectos) se guardan en WebP con calidad 0,85. A simple vista son iguales (35–42 dB de diferencia media); la interfaz y los iconos siguen sin pérdida.
  - Con ella llegan el **icono nuevo en el lanzador de Android** y en el `.exe`.
  - Se instala encima de la anterior y **conservas tu progreso** (misma firma).
  - Desde esta APK, **las capas van directamente sobre la APK**: ya no hace falta bajar nunca más un parche grande de base.
  - Si usas la APK 0.2 con el actualizador, el juego te avisará de que hay APK nueva: descárgala desde ahí o desde GitHub.
- **Mejoras automáticas sin pausa** (Mod Plus y botón AUTO): elige "Sin pausa" y al subir de nivel o abrir cofres se escoge lo mejor para tu personaje sin abrir la pantalla ni parar el juego; sale un aviso pequeño ("Aprendido: Bola de fuego ★★"). En la pausa se ve todo lo elegido solo en la partida.
- **Tienda automática** (Mod Plus → Tienda del mercader): compra sola sin pausa. Primero quita maldiciones, luego compra lo que más le va a tu personaje mientras te alcance el oro (misma puntuación que las mejoras automáticas) y pociones solo si te queda hueco y oro de sobra. Avisa de cada compra.
- **Recordar lo que sobra**: al terminar, marca "Recordar mi elección" (o elígelo en Mod Plus) y se guardará en el baúl o se venderá solo.
- **Eventos inteligentes** (activado por defecto; se puede poner "Siempre" como el original): el altar maldito y el cofre maldito no se aceptan con poca vida o con 3 maldiciones o más; el altar de sangre, con poca vida; la estatua, si te deja sin oro; el círculo de desafío, con menos de la mitad de vida. Se avisa y no pasa nada; sal y vuelve a entrar para intentarlo de nuevo.
- **Modo del original encadenado**: en cada mapa, ganar en Normal abre Difícil y ganar en Difícil abre Pesadilla. Si ya habías ganado un mapa, ese mapa ya tiene Difícil abierto. El modo libre lo abre todo.
- HUD: con muchas ranuras de poción (laboratorio) las pociones van en filas de 3 y ya no se salen de la pantalla ni pisan el botón de cambiar varita; en vertical, el FPS ya no queda bajo el botón AUTO.
- Pruebas nuevas: mejoras sin pausa, tienda/eventos/sobrante automáticos, modos encadenados; el HUD se prueba también en vertical y horizontal.

## 2.1.14 — Transparencia en las mejoras, icono y sensación de golpe

- **Cada mejora dice exactamente qué da**, con números:
  - **Personajes:** debajo de "Mejorar" sale qué cambia al subir de nivel: la varita inicial (estadísticas antes → después), los hechizos con los que empiezas (p. ej. "Bala mágica ★ ×4 (antes ×3)") y los valores de su reliquia (p. ej. "4 → 4.5 m", "75 → 60 %"). Si un nivel no cambia nada en el port, lo dice.
  - **Reliquias al subir de nivel** (subida de nivel, cofres y tienda): "Nv.1 → Nv.2" y cada número que cambia como "20 → 40". Si el texto original no enseña el número, se añade aparte ("potencia del efecto: 5 → 9").
  - **Varitas nuevas:** todas sus estadísticas (ranuras, maná, maná por segundo, tiempo entre hechizos, recarga, cuántos lanza, dispersión, crítico, daño y coste de maná) y la comparación con tu varita, marcando cada cambio como mejor o peor.
  - **Hechizos que ya tienes:** qué cambia al subir de ★ (daño y maná antes → después). En la tienda, los hechizos también muestran daño y maná.
  - **Grimorio:** cada reliquia muestra sus valores de nivel 1 al nivel máximo.
  - **Editor de varitas:** añade crítico, daño, coste de maná y dispersión cuando no son los normales.
  - Las tarjetas de subir de nivel crecen si el detalle no cabe.
- **Icono del juego**: en el menú principal y como icono de la ventana en PC. El icono del lanzador de Android (y el del .exe) ya está preparado, pero solo cambia con una APK nueva, porque va dentro de la APK.
- **Sensación de golpe** (Opciones → Mod Plus):
  - La sacudida de cámara ya no vibra como estática: se mueve suave y se apaga sola. Fuerza ajustable: Nada / Suave / Normal / Fuerte.
  - **Pausa de impacto:** el juego se frena un instante (0,05–0,12 s) al matar élites y jefes y en los cambios de fase. Se puede quitar.
- Pruebas nuevas: todos los scripts compilan; sacudida y pausa de impacto vuelven siempre a la normalidad.
- Esta es la **primera actualización por capas**: se descarga solo lo que cambió.

## 2.1.13 — Actualizaciones pequeñas (solo lo que cambia)

- **El actualizador ya no baja el juego entero en cada versión.** Hasta ahora cada versión era un parche acumulado desde la APK (~100 MB aunque solo cambiara un número). Desde esta versión se publican **capas**: solo los archivos que cambiaron, normalmente de unos KB a pocos MB.
  - Esta 2.1.13 es la última descarga grande (~93 MB): deja instalada la base. Las siguientes ya son capas.
  - Si te saltas varias versiones, bajas solo las capas que te faltan, una tras otra.
- **Sin reiniciar cuando se puede:** si la actualización solo trae datos, texturas o sonidos (ajustes de equilibrio, mejoras de imágenes…), se aplica en el momento y vuelves al menú con la versión nueva.
- **Si hay que reiniciar** (la actualización trae código): en PC el juego se cierra y se vuelve a abrir solo. En Android el juego se cierra y lo abres tú; que se reabra solo en Android necesitaría una APK nueva.
- Seguridad: cada capa se comprueba (SHA-256) antes de instalarla; si una capa no deja arrancar el juego dos veces seguidas, se quita sola y vuelves a la versión anterior.
- Opciones > Actualizador muestra cuánto vas a bajar y cuántas capas llevas.

## 2.1.12 — Mejoras automáticas según tu personaje y botón AUTO

- **Elegir las mejoras solo** (subida de nivel y cofres), pensando en el personaje que llevas. Cada personaje tiene un perfil sacado de su varita y su reliquia del original:
  - Inicial: equilibrado (Bala mágica, salvas, lanzamiento múltiple…) · Conjunto de mago: área (explosión arcana, nova, meteorito, tormenta, aumento de área) · Invocador: invocaciones · Carrera veloz: lanzamiento rápido · Alma: más varitas · Combate cuerpo a cuerpo: espadas · Bi'an: espadas voladoras y órbitas · Reaper: quemadura y veneno · Bing: flechas · Boticario: alquimia y pociones · Dave: disparo triple · Mago rúnico: runas y reliquias.
  - Prioriza subir de nivel lo que ya llevas, luego los hechizos de su perfil y su tipo (proyectil, modificador, invocación); pide ranuras cuando no hay hueco libre y te cura si vas con poca vida.
  - La elección se ve marcada un momento antes de aplicarse; si tocas otra antes, manda la tuya.
- **Botón flotante AUTO** en la partida (arriba a la derecha): abre un panel con las mejoras automáticas, las pociones automáticas y armar las varitas solo. Muestra «AUTO ✓» cuando las mejoras automáticas están activas.
  - Se mueve y se agranda con Pausa > Editar HUD como el resto del HUD, y se puede ocultar en Opciones > Mod Plus.
- Las mejoras automáticas vienen apagadas; se activan con el botón AUTO o en Mod Plus.
- Nueva prueba automática: el perfil elige bien (subir lo que llevas, curarse con poca vida, invocaciones para el invocador, cristal de llama para la Segadora) y la pantalla de nivel se resuelve sola.

## 2.1.11 — Mapas y dificultades por orden

- **Cada mapa se abre al ganar el anterior**: para jugar el mapa 3 tienes que ganar el 2 (con cualquier dificultad), y así hasta el 10; el piso extra (Legión mecánica) sigue abriéndose al ganar el 10. Los mapas cerrados salen oscuros con «Gana el piso N para abrirlo».
- **Cada dificultad se abre al ganar la anterior en ese mismo mapa**: en un mapa nuevo solo está ★ Paseo; al ganarlo se abre ★★ Normal, luego ★★★ y así hasta ★★★★★. Las estrellas cerradas salen grises y la pantalla te dice cuál ganar para abrir la siguiente.
- Lo que ya habías ganado cuenta: si ganaste el mapa 1 con ★★, en ese mapa tienes abiertas hasta ★★★ y el mapa 2 abierto.
- El **modo libre** (Mod Plus > Pruebas) lo sigue abriendo todo.
- Nueva prueba automática del bloqueo de mapas y dificultades.

## 2.1.10 — El suelo ya no da saltos (mapa 2 en adelante)

- **Arreglado el "trompicón" al moverse desde el mapa 2.** El suelo es una imagen que se va recolocando cerca del jugador; se movía siempre en pasos de 512 px, pero los suelos de los mapas 2, 5 a 11 (Bosque profundo, ruinas, templos y abismos) miden 1024 px. Cada vez que cruzabas una de esas líneas, todo el suelo se desplazaba media baldosa de golpe: parecía que el terreno (y el personaje) daba un salto, aunque los FPS no bajaban. Ahora se recoloca en pasos del tamaño de su propia textura y el dibujo queda fijo en el mundo.
- Los mapas 1, 3 y 4 (suelos de 512 y 128 px) no tenían el fallo.
- Revisados los 11 mapas moviéndose 20 s seguidos: sin picos de tiempo por fotograma ni saltos raros en la posición del personaje.
- Nueva prueba automática: el suelo de los 10 escenarios se mantiene continuo al moverse.

## 2.1.9 — Pestaña «Mod Plus» en Opciones

- **Nueva pestaña «Mod Plus»** (justo después de Gráficos) con todo lo que se añadió al port y no está en el Magicraft original, en un solo sitio:
  - **Hechizos**: estilo (Original / Remaster), calidad de las partículas, tamaño de los hechizos, marca del enemigo y estelas del estilo Remaster.
  - **Personaje**: reliquias visibles en el mago.
  - **Automático**: pociones automáticas, umbral de curación y armar las varitas solo.
  - **Pruebas**: modo libre.
- Gráficos se queda con lo del juego (FPS, números de daño, sangre, trampas, cinemáticas, temporada, contadores y tope de proyectiles). La pestaña «Automático» pasa a ser parte de Mod Plus.

## 2.1.8 — Partículas originales de los hechizos (estilo Original / Remaster)

- **Nuevo estilo "Original" para los hechizos** (Opciones > Gráficos > Estilo de los hechizos), activado por defecto: los rastros, impactos y explosiones usan las **partículas del juego original**, sacadas del cliente de Magicraft (1013 efectos con partículas de 2270 prefabs; 80 familias de hechizos), con su versión por elemento: normal, fuego, rayo, hielo, veneno, limo y vacío.
  - El elemento sale de los cristales de la varita, como en el original: cristal de llama → fuego, de trueno o cadena de rayos → rayo, glacial → hielo, de veneno → veneno, de limo → limo.
  - Si un hechizo no tiene su propia variante, usa la de otro hechizo parecido del original con el mismo elemento.
  - El cuerpo brillante de la bala es el del port (en el original no está guardado como partículas).
- **Estilo "Remaster"**: los efectos que tenía el port hasta ahora (estelas dibujadas y destellos), por si los prefieres.
- **Calidad de las partículas**: Automática (media en el móvil, alta en PC), Alta, Media o Baja. Cada calidad pone un tope de efectos y rastros a la vez y de densidad de partículas; en Baja las balas no llevan rastro.
- Herramienta nueva `tools/fx/magicraft_fx.py` (basada en la de AnimonSurvivor): lee los sistemas de partículas de Unity (vida, velocidad, tamaño, color y tamaño a lo largo de la vida, ráfagas, forma, hoja de animación, mezcla aditiva y textura) y los deja listos para Godot.

## 2.1.7 — Pociones automáticas y baúl para lo que sobra

- **Las pociones se beben solas cuando conviene** (Opciones > Automático; viene activado en «Inteligente»):
  - **Curación** (Sangre de hidra, Protectora, Emergencia): cuando la vida baja del umbral (40 % por defecto; se puede poner 25, 55 o 70 %), eligiendo la que mejor cubre lo que te falta.
  - **Salvavidas** (Invencibilidad, Invisibilidad; Petrificadora solo en el último momento): si estás muy mal y rodeado o con un jefe encima.
  - **Mejoras permanentes** (Agilidad, Cristal, Poder, Crítica, Reliquia, Roja, Azul, Cofre, Proliferativa, Cerrajera, Tamaño): al momento, porque guardarlas no da nada.
  - **De situación**: Despertar y Levitación con un jefe cerca; Midas con 12 o más enemigos alrededor; Duplicadora con mucho botín en el suelo; Conversión con la vida llena y un jefe; Maestro de llaves con 2 o más llaves; Agua sagrada y Lágrima cuando quitan maldiciones; Descuento, Riqueza y Sacrificio justo antes de comprar al mercader.
  - **Nunca solas** (son decisiones tuyas o arriesgadas): Reforja, Renovación, Definitiva, Purificadora, Transformación y Caos.
  - Modos: Inteligente, Solo emergencias (curarte y salvarte) o No. Siempre puedes tocar una poción para bebértela tú.
- **Lo que sobra al terminar la partida se guarda o se vende** (en la pantalla final):
  - **Guardar en el baúl**: hasta 3 pociones y 2 llaves pasan a tu próxima partida (las que no quepan se venden).
  - **Vender todo**: a precio bajo, para que no sea una forma de hacerse rico: 1 ◆ por poción, 1 ◆ por llave, 1 ◆ por cada 50 monedas (máx. 4 ◆) y 1 ◆ por cada 3 hechizos de la bolsa (máx. 2 ◆).
  - Las monedas y los hechizos de la bolsa no se pueden guardar, solo vender. Si sales sin elegir, se guarda en el baúl lo que quepa y se vende el resto.
- La opción «Armar las varitas solo» también está en la nueva pestaña Automático.
- Nueva prueba automática: pociones automáticas en cada situación, baúl y venta.

## 2.1.6 — Los menús ya no se salen de la pantalla

- **El menú principal y la elección de mapa se salían por la derecha en el móvil.** Dos causas:
  - Con un personaje de nombre largo (p. ej. «Conjunto de mago de combate cuerpo a cuerpo») la línea de diamantes del menú y la línea «Personaje: …» de la elección de mapa no bajaban de línea y estiraban toda la pantalla. Ahora bajan de línea.
  - En la elección de mapa, el suelo de fondo de cada tarjeta exigía su tamaño real (1024 px) y obligaba a la tarjeta a medir eso. Ahora se adapta a la tarjeta.
- La ayuda de teclas y los avisos del HUD también se ajustan a ventanas estrechas.
- **Nueva prueba automática que revisa TODOS los menús** (menú principal, elección de mapa, Personajes, Aspectos, Grimorio con sus pestañas, Historia, Nimiao, Laboratorio, Opciones con sus pestañas, y en partida: HUD, subir de nivel, tienda, varitas, pausa y editor de HUD) en vertical, horizontal y PC, con el personaje de nombre más largo: ningún elemento puede salirse de la pantalla.

## 2.1.5 — Más reto: menos oro y botín, enemigos con más vida

- **La dificultad empezaba en ★ Paseo** (enemigos con 75 % de vida y 70 % de daño) aunque el modo dijera "Normal": son dos selectores distintos (las estrellas y el "Modo del original"). Ahora empieza en **★★ Normal**, y si nunca elegiste las estrellas a mano tu guardado pasa a ★★.
- **Más vida para los enemigos en todas las dificultades**: Normal +30 %, y las demás suben en proporción. Además crecen más rápido con el tiempo (+5 % por minuto en vez de +3,5 %).
- **Las élites aguantan +50 %** sobre eso.
- **El oro sale a la mitad**: cada moneda vale medio (se acumulan los medios, no se pierde nada).
- **Menos botín**: los corazones caen la mitad de veces, las élites sueltan cofre la mitad de las veces (los jefes, siempre) y poción el 15 % en vez del 30 %.
- La experiencia y los diamantes no cambian.

## 2.1.4 — Fixes urgentes: listas que se arrastran, diálogos en viñeta y jefes que aguantan

- **Las listas se arrastran con el dedo aunque empieces encima de una tarjeta o un botón** (Personajes, Aspectos, Tienda, Laboratorio, Grimorio, Historia, Opciones, editor de varitas...). Antes solo se movían si tocabas justo un hueco libre. Ahora tienen inercia, y soltar después de arrastrar ya no pulsa el botón que había debajo; un toque normal lo sigue pulsando.
- **Lo que dicen los NPC sale en un bocadillo de cómic** sobre el personaje, con colita, texto que baja de línea y ancho ajustado a la pantalla. Antes era un aviso de una sola línea que se salía del móvil. Los avisos del centro también bajan de línea.
- **Los diálogos de las cinemáticas son viñetas de cómic** que crecen hacia arriba con el texto (antes la caja tenía un alto fijo y el texto largo se salía), con la colita apuntando a quien habla.
- **Los jefes ya no caen en 5 segundos.** Había dos causas:
  - La vida de los jefes no subía con el tiempo (los enemigos normales sí). Ahora suben igual: +6 % por minuto.
  - No había ningún tope al daño que recibe un jefe. Ahora tiene un **aguante**: puede perder como mucho su vida en unos 30 s (en normal; más en dificultades altas), con una reserva de 3 s para los golpes fuertes. El daño que pasa del tope casi no cuenta. Con una build absurda un jefe del primer mundo dura unos 15 s; con una build normal muere a tu ritmo de siempre.
  - **Fallo encontrado de paso:** en Difícil y Pesadilla los jefes y élites empezaban con la vida a medias (se subía la vida máxima pero no la actual). Arreglado.
  - Las reliquias y las maldiciones sí tenían límite (cada una tiene su nivel máximo del original); lo que se disparaba era el daño contra los jefes.
- Arreglado un cierre de la partida: si el mercader desaparecía (al cambiar de piso) con la tienda abierta, el juego daba error al guardar el surtido.
- Nuevas pruebas automáticas: arrastrar listas sin pulsar botones y aguante de los jefes.

## 2.1.3 — Cada varita en su propio bloque del HUD

- **Las varitas se colocan por separado en el editor de HUD**: Varita 1, Varita 2, Varita 3 (y 4 y 5 si alguna reliquia da más ranuras de varita) son recuadros propios, cada uno con su posición y su tamaño.
- Los recuadros de varitas que aún no tienes salen vacíos en el editor para poder colocarlos antes.
- Las ranuras se pegan al borde de la pantalla más cercano: si mueves una varita a la izquierda, sus ranuras empiezan por la izquierda.
- Todas las varitas tienen el mismo ancho, para que se vean parejas.
- Por defecto se apilan abajo a la derecha con la **Varita 1 abajo del todo**; el botón «Cambiar varita» pasa junto a las pociones para no taparlas.
- Los HUD guardados: las varitas vuelven a su sitio por defecto (conservando su tamaño) porque cambió lo que contiene cada bloque; lo demás no se toca.
- Tocar cualquier varita sigue abriendo el editor de varitas.
- La prueba del HUD ahora también comprueba 3 varitas: que no se pisan con nada y que mover una no mueve las demás.

## 2.1.2 — HUD por piezas sueltas y Opciones que caben en el móvil

- **El editor de HUD ya separa cada valor**: antes "Vida y nivel" movía juntos el nivel, la barra de vida, las reliquias y los FPS, y "Bajas y monedas" movía juntas las bajas, las monedas y las llaves. Ahora cada uno es un recuadro propio: **Nivel, Vida, Reliquias, FPS, Bajas, Monedas y Llaves**, cada uno con su posición y su tamaño.
- **Las reliquias ya no se montan sobre las bajas y las monedas**: van en filas (10 por fila en horizontal, 8 en vertical) que bajan al llenarse.
- Nueva colocación por defecto; el minimapa y la barra de jefe se apartan de las reliquias (solo si seguían en su sitio de siempre).
- Los HUD ya guardados conservan todo lo demás; solo la vida y las bajas vuelven a su sitio por defecto, porque cambió lo que contienen.
- Las Llaves y los FPS se ven en el editor aunque no tengas llaves o tengas los FPS apagados, para poder colocarlos.
- Nueva prueba automática: ninguna pieza del HUD se pisa con otra con 25 reliquias, y mover una no mueve las demás.
- **La ventana de Opciones ya cabe en el móvil**: los textos largos de los interruptores y de los desplegables la estiraban fuera de la pantalla. Ahora los textos bajan de línea con el interruptor a la derecha (tocar el texto también lo cambia), los desplegables no se estiran y la ventana se ajusta al girar el teléfono. En vertical usa casi toda la altura.
- Nueva prueba automática: la ventana de Opciones cabe en vertical, horizontal y PC en todas las pestañas.

## 2.1.1 — Arreglos de visibilidad (auditoría)

- **Altares, mercaderes, estatuas y demás eventos se ven otra vez**: estaban dibujados por debajo del suelo (los 17 tipos de evento y las trampas). Seguían funcionando, pero no se veían.
- **Las reliquias se ven puestas en el mago**, como en el original: 69 reliquias con aspecto (sombreros, coronas, máscaras, hombreras, armaduras, capas, colas, botas...) se dibujan sobre el mago y siguen su animación. Se puede quitar en Opciones > Gráficos.
- **La "cara" encima de los enemigos** era la marca del enemigo al que apuntan las varitas (usaba la carita del puntero del original). Ahora en el móvil es una mira roja discreta y en PC no sale nada (ya apuntas con el ratón). Se puede elegir en Opciones > Gráficos: automática, mira, carita o ninguna.
- **Hechizos más grandes en el móvil** (x1,5); el tamaño se elige en Opciones > Gráficos.
- Faltaba una decoración del mapa (`thick`).
- Nueva prueba automática de visibilidad: eventos sobre el suelo, todos los hechizos lanzan y hacen daño, y las reliquias se dibujan en el mago.

## 2.1 — Port a PC (Windows)

- **MagicCraft Survivors para Windows**: el mismo juego, con el mismo progreso y el mismo actualizador por parches que el móvil.
  - Descarga en la rama `builds`, carpeta `pc/`: el ZIP con el `.exe` y el archivo `.pck`, que van juntos en la misma carpeta.
- **Teclado y ratón**:
  - WASD o flechas para moverte; apuntas con el ratón (las varitas siguen lanzando solas).
  - Rueda o Q para cambiar de varita, Tab o E para el editor de varitas, 1-3 para las pociones, Esc para pausar y F11 para la pantalla completa.
  - Clic en el panel de varitas para editarlas. Al empezar una partida sale una chuleta con los controles.
- **Cursor del original**: el ratón usa el puntero que elijas en Aspectos (las caritas del juego).
- **Mando**: funciona igual que en el móvil.
- **Opciones → PC**:
  - En ventana, pantalla completa o ventana sin bordes, con resolución de 1280x720 a 3840x2160.
  - Sincronía vertical, escala de la interfaz y apuntado con ratón (se puede quitar).
  - «Ratón como dedo», para portátiles con pantalla táctil.
  - Tope de proyectiles de hasta 4000.
- **HUD de PC**: tiene su propio perfil del editor de HUD, aparte del horizontal y el vertical del móvil.
- **Pasar el progreso entre Android y PC**:
  - Ya se podía con exportar/importar por el portapapeles.
  - En PC, además, se puede exportar e importar a un archivo en Documentos.
- **El móvil no cambia**: todo lo de PC solo se activa en el ordenador.

## 2.0 — Juego completo en Android (incluye la 1.2)

La 1.2 y la 2.0 salen juntas en este parche.

### 1.2 — Contenido extra del juego
- **8 aspectos de colaboración del mago**, montados con las piezas originales del esqueleto del juego:
  - Dave the Diver, Raven (Lost Castle 2), Cabeza de TV, Tomate, Rana, Calabaza (Halloween), Gata y Caballo (Año Nuevo lunar).
  - Nueva pantalla **Aspectos** en el menú: se desbloquean con diamantes, y el de la temporada en curso es gratis mientras dure.
  - El aspecto cambia cómo se ve tu personaje en todos los modos (no sus estadísticas).
- **19 punteros de objetivo del original** (las caritas que usa el juego como cursor), con su versión Normal, Difícil y Pesadilla. El puntero flota sobre el enemigo al que apuntan tus varitas.
- **Temporadas** (automáticas según la fecha, o eligiendo una en Opciones): Halloween, Navidad, Año Nuevo lunar y verano.
  - Cambian los cofres del suelo, la cabecera del menú y la ilustración de la pantalla de derrota, con el arte de temporada del juego.
- **Dave the Diver**: Dave, Bancho (con su restaurante de sushi) y Raven (Lost Castle 2) aparecen como visitantes en las partidas, cada uno con su regalo y su cinemática original.
- **John Watson** tiene sus diálogos al cambiar de fase: la armadura Sea Blue y el submarino Dekken-9.
- **El Productor** usa ya sus sprites del juego (corre y se ríe) en lugar de su retrato.
- **Los 5 jefes mecánicos del juego**: Tanque, Horno, Pionero mecánico, Matriz defensiva y Comandante de la legión.
  - Nuevo **piso extra 11, «Legión mecánica»**: se abre al ganar el piso 10 y tiene los 5 jefes seguidos.
  - También salen en las últimas etapas de Sin Fin.
  - Su arte es el modelo de la galería del juego: no tienen animación propia.

### 2.0 — Revisión de 0 a 100
Comparé todo el contenido del juego original con el del port: hechizos, varitas, reliquias, pociones, maldiciones, enemigos, logros y Grimorio. Esto es lo que faltaba:
- **Hechizos y varitas: todo lo que se puede conseguir en el original ya estaba.** Los 49 hechizos que no están en el port son internos o de monstruos, no los puede conseguir el jugador. La única varita que falta tampoco se puede conseguir.
- **13 reliquias más** (las de salas, puertas, llaves y habilidades activas), adaptadas al survivor y al modo clásico:
  - Alas de duendecillo, Orbe del mercader, Pipa, Orejas élficas, Perforador de nubes, Llave de plata, Llave de sangre.
  - Sombrero de explorador, Brújula plateada, Llave del reinicio, Caja de Pandora, Refrigerante, Ojo de cerradura mental.
- **Llaves**, como en el original:
  - Las sueltan los élites (20 %) y los jefes. En el modo clásico, también las salas limpias (15 %).
  - La sala del tesoro del clásico está cerrada con llave (y ahora da 2 cofres).
  - Nuevo evento «Cofre cerrado» en los demás modos.
- **4 pociones más**: Renovación, Cerrajera, Levitación y Maestro de llaves.
- **15 maldiciones más**: Puerta de niebla, Trampas mejoradas, Diamantes de baja pureza, Timidez, Puerta de espinas, Cerraduras complejas, Bolsa desgastada, Equilibrio inestable, Afasia, Grilletes, Apuesta sombría, Disipación mágica, Degeneración neural, Monstruo escurridizo y Olvidé la llave.
- **Efectos que no hacían nada y ahora funcionan**:
  - El hechizo **Modo carga**: sin enemigos acumula lanzamientos y los suelta de golpe.
  - El hechizo **Aumento de área**: el modificador de su derecha se aplica a tus otras varitas.
  - La maldición **Recursos caducados**: lo que no recoges a tiempo desaparece.
- **8 logros nuevos**: Mundo completo, el Productor, Sin Fin oleada 10 y 25, Legión mecánica, 20 cinemáticas, un aspecto equipado y 10 llaves usadas.
  - «Maestro del mundo aéreo» cuenta solo los 10 pisos del mundo, no el piso extra.
- **Grimorio al 100 % posible**: quité dos variantes de enemigo que no salían nunca y no se podían descubrir.
- **Arreglos**:
  - La Poción de renovación colgaba el juego al cambiar los eventos.
  - La pantalla de mapas se veía cortada en vertical.
  - La tienda del modo clásico ya se puede volver a visitar.
- **Pruebas automáticas**: 22 pruebas.
  - Nueva prueba de todo el contenido 2.0 en el survivor y en el modo clásico.
  - El bot juega ahora los pisos 1, 3, 5, 7, 9, 10 y 11.

## 1.1 — Modo clásico por salas y cinemáticas

- **Modo clásico**: el Magicraft original por salas dentro del port, con los 10 pisos en orden y la misma build de principio a fin.
  - Cada piso es un mapa de 10 a 14 salas: combate, desafío (a partir del piso 2), tesoro, tienda, evento y la sala del jefe al fondo.
  - Al entrar en una sala de combate se cierran las puertas y llegan oleadas de los enemigos del piso. Al limpiarla se abren, el botín vuela hacia ti y eliges recompensa. En las de desafío salen élites y das con 2 cofres.
  - Al vencer al jefe del piso se abre un portal al siguiente. Tras el piso 10, el jefe final (y en Pesadilla, el secreto).
  - Mapa de salas en el sitio del minimapa, la cámara se queda dentro de la sala y la tienda se puede volver a visitar.
  - Se apunta con el joystick derecho, que en este modo está siempre activo. Si lo sueltas, las varitas apuntan solas al enemigo más cercano.
  - Se puede guardar y continuar. Si sales a mitad de un combate, al volver empiezas en la sala de inicio del piso, con las salas ya limpias guardadas.
- **Cinemáticas**: 30 escenas con los diálogos originales en español. Como en el juego original no son vídeos, sino escenas montadas en el motor: barras de cine, fundidos, cámara lenta sobre el bioma, el mago animado, el jefe en escena, retratos que entran por los lados, texto que se escribe solo y su música.
  - Saltan en su momento: la primera partida, la vuelta al campamento, al empezar y acabar cada piso, al aparecer y caer algunos jefes (Calamar gigante, Cangrejo del camión, John Watson, el Rey demonio, el Productor), el final del mundo y la primera vez en Sin Fin.
  - Funcionan en todos los modos: pisos sueltos, Mundo completo, Sin Fin y clásico.
  - **Botón «Saltar »»»** arriba a la derecha (o B / Start / Escape en el mando). Tocar la pantalla adelanta el texto o pasa a la línea siguiente.
  - **Opciones → Gráficos → Cinemáticas**: solo la primera vez (por defecto), siempre o nunca.
  - En **Historia** puedes volver a ver todas las que ya has visto.
- El joystick de apuntar ahora manda también con las varitas que apuntan al más cercano.
- Nuevas pruebas automáticas: todas las cinemáticas hasta el final y el botón Saltar, la generación de pisos del modo clásico con guardar y cargar, y un bot que juega el modo clásico.

## 1.0 — Versión estable: el mundo completo y el jefe final

- **Mundo completo**: los 10 pisos en orden con el mismo personaje y la misma build. El piso 1 dura unos 20 min y los demás 15, cada uno con sus 3 jefes. Al pasar de piso recoges lo que quedó en el suelo, ganas un cofre y recuperas un 30 % de vida. Cada piso cuenta como ganado. Se puede guardar y continuar en cualquier piso.
- **Jefe final del original**: al acabar el piso 10 aparece el **Devorador eterno en su forma verdadera**, con todos sus ataques y escolta de élites. En **Pesadilla**, después llega el jefe secreto del original, **Productor • Li Shujian**.
- Completar el mundo da +150 ◆ (+300 ◆ con el jefe secreto) y cuenta en las estadísticas.
- **Balance revisado con el bot**:
  - El primer jefe de cada piso tiene un 25 % menos de vida (llegaba con la build demasiado verde).
  - Si una pelea contra un jefe pasa de 75 s, el jefe pierde un 10 % de vida cada 12 s, como en el Sin Fin original. Ninguna pelea se eterniza.
  - En Mundo completo cada piso pega más fuerte que el anterior, porque la build se conserva.
- **Pruebas automáticas**: `_test/todas.sh` lanza todas las pruebas: guardado, controles, reliquias, maldiciones, laboratorio, contenido, Sin Fin, Mundo completo, todas las familias de hechizos y el bot en los pisos 1, 5 y 10. `_test/bot.gd` es el nuevo bot de balance: mide cuánto dura cada jefe.
- Arreglos:
  - La pantalla de mapas ya no se sale por los lados con el teléfono en vertical.
  - El altar de sangre ya no deja la vida máxima en 1 si lo usas muchas veces.

## 0.19 — Modo Sin Fin

- **Nuevo modo Sin Fin** (se desbloquea al superar el piso 3), con las tablas del original: 32 oleadas de `EndlessWaveConfig` (y sigue después) y las unidades de `EndlessUnitConfig` en 6 grupos (básicos, cuerpo a cuerpo, reforzados, tiradores, tiradores reforzados y apoyo). La lista de enemigos crece oleada a oleada como en el juego.
- **Jefe cada 5 oleadas** (6, 11, 16…), de 3 grupos según la etapa. Si la pelea se alarga, el jefe se debilita.
- Al superar a un jefe: eliges **Modificación corporal** (vida máx. o daño, reliquias propias del modo) y llega el mercader.
- Cada oleada da un cofre y monedas, y las gemas vuelan hacia ti. El **bioma cambia cada 5 oleadas**.
- La vida de los enemigos sube por oleada y su daño por etapa (x1 a x4), como en el original (la vida algo suavizada).
- **18 reliquias "(modificada)"**: en Sin Fin usan los valores del original para este modo. Las reliquias y maldiciones que el original quita en Sin Fin tampoco salen aquí.
- **Récord y ranking local** (las 10 mejores partidas) en la pantalla de mapas. Las partidas de Sin Fin se pueden guardar y continuar.
- Tope de monedas y corazones sueltos en el suelo, para que el móvil no se arrastre en partidas largas.

## 0.18 — El contenido que faltaba

- **7 reliquias más del original:** Maleficio (más daño por cada maldición), Merodeador (te vuelves invisible tras un rato sin recibir daño), Observación minuciosa (barras de vida en élites y jefes), Amuleto de protección (puede quitar maldiciones cada minuto), Pagaré (compras sin oro a cambio de una maldición), Segundo cerebro y Gafas de erudito (eliges otra reliquia u otro hechizo de la misma tanda).
- **6 puntas de arpón** (solo salen si llevas un hechizo de arpón): daño, veneno, rayo encadenado, hielo, fuego por % de vida y capacidad. El Traje de buceo te da puntas en vez de pociones.
- **6 pociones más:** Agua bendita, Pequeñez, Purificadora, Lágrima, Transformación y Caos.
- **10 varitas Estandarte** (aparecen en cofres desde el minuto 20).
- **Prototipo de hechizo:** cae de los élites a tu bolsa. Llévalo al **Sintetizador** para subir de nivel un hechizo, o fusiona 3 del mismo nivel.
- **Máquinas nuevas:** Sintetizador, Refundidor (reforja la bolsa), Altar de sangre (25 % de vida máx. por 2 cofres) y Tienda de pociones.
- **Trampas del original por bioma:** telarañas, pinchos, pozos, lanzallamas giratorio y cintas transportadoras. Pinchos, lanzallamas y cintas también afectan a los enemigos. Se pueden quitar en Opciones.
- Los manantiales usan las fuentes del juego original según el bioma.

## 0.17 — Laboratorio y conjuntos de reliquias (parche)

**Laboratorio** (menú → Laboratorio): **25 investigaciones originales** (`ResearchConfig`), pagadas con diamantes (coste original ×8) y con sus requisitos en cadena:
- **Sendero secreto** 1 y 2: aparecen **manantiales** que curan el 50 % / 80 %.
- **Enciclopedia**, **Cinturón de pociones** 1-3 (+1/+2/+3 huecos), **Actualizador de tienda** 1-4 (el mercader renueva gratis 2/4/6/8 veces por visita), **Reforjador resistente** 1-2 (reciclar gratis 8/15 veces por partida).
- **Llavero** 1-3: empiezas con 1/2/3 cofres (en el original eran llaves).
- **Monitor de poder de combate**: el menú de pausa muestra el daño de cada hechizo en la partida.
- **Dispositivo de disipación**: botón para devolver todas tus invocaciones.
- **Bayas silvestres** (pisos 1-2), **Caja fuerte** (pisos 3-4), **Racimo de lenguas carroñeras** (pisos 5-6) y el **Reciclador** (desde el piso 7): eventos nuevos en esos pisos.
- **Atajos** de los tres biomas: empiezas esos pisos con 2 mejoras (en el original te saltabas pisos).
- **Intercambiador de recursos**: 60 ◆ por 1 núcleo del caos.

**5 conjuntos de reliquias originales** (`RelicGroupConfig`): al tener todas sus reliquias se activa su bono (se ven en la pausa):
- **Huesos del alma** (+20 % de escudo ganado), **Árbol guardián** (+100 de vida), **Merlín** (+300 de PM), **Caballero** (8 s de invencibilidad al aparecer cada jefe) y **Buscador de oro** (los enemigos normales que te tocan se convierten en monedas).
- Reliquia nueva **Botas de caballero** (necesaria para el Conjunto de caballero): inmunidad a las maldiciones que frenan o desvían tu movimiento.

Los conjuntos de personaje (`SetConfig`) ya llegaron en la 0.11.

**Pruebas**: `_test/laboratorio.gd` activa todas las investigaciones y los 5 conjuntos a la vez; bot de 30 minutos: sin errores.

**Compatibilidad**: parche sobre la APK 0.2.

## 0.16 — NPC, historia y Nimiao (parche)

**Historia** (menú → Historia): **202 escenas originales** (`HardDialogueConfig`) con el retrato y el nombre de quien habla: el héroe, el Espectro de la varita, **Vivian, Nimiao, Lyon, Bella, Grey, Lilian, Gina, Bancho, T8000**, John Watson, Dave, Raven… Repartidas en 10 capítulos; cada capítulo se abre al jugar su piso. Toca para avanzar; se guarda qué escenas has visto.

**Nimiao, la chica monstruo** (menú → Nimiao), el árbol de activación original (`ActivateGirlConfig`):
- Se paga con **núcleos del caos**: ganas 1 por cada jefe derrotado y 1 más por ganar el piso. Si ya jugabas, recibes de golpe tantos núcleos como jefes llevas derrotados, más 10.
- **12 paquetes de hechizos** (39 familias en total: elementales, suministros, activadores, carga, invocador, utilidad, piedras rompelímites, mar de estrellas, paranormales…). **Como en el original, los hechizos de un paquete no salen en las mejoras hasta que lo activas.**
- **Paquete de reliquias** (Oreja de conejo y Dado de ocho caras), **Preferencia de hechizos** y **Preferencia+** (+1 opción cada una), **Bloqueo de hechizos** (botón **Fijar** en las cartas: la carta vuelve a salir en la siguiente elección) y **Sentido de chica monstruo** ×3 (vetar 2 hechizos más cada uno, en la pestaña **Vetar hechizos**).
- 4 capas: la 2.ª pide 3 activaciones, la 3.ª seis y la 4.ª nueve.

**NPC visitantes**: durante la partida puede aparecer uno de los 9 NPC con su retrato. Al acercarte te dice una frase suya de la historia y te da su regalo: Vivian cura, Nimiao da un núcleo, Lyon una poción, Bella una reliquia, Grey 30 monedas, Lilian una mejora, Gina 30 de escudo, Bancho un cofre y T8000 +10 % de daño.

**Compañeros**: en el original son las invocaciones (Teammate 3 a 6), que ya están desde la 0.5.

**Compatibilidad**: parche sobre la APK 0.2.

## 0.15.1 — Arreglo (parche)

- Pisos 9 y 10: el élite que salía cada ~80 s era la Rafflesia como jefe completo (el original usa la misma unidad para las dos cosas). Ahora salen sus élites normales y los pisos se pueden terminar.

## 0.15 — Los jefes originales y los 10 pisos (parche)

**10 pisos** en lugar de 5 mapas, uno por piso del original, cada uno con su roster de enemigos sacado de sus propias salas (`RoomConfig`) y su suelo y decoración:
1 Bosque de setas · 2 Bosque profundo (tema 16) · 3 Cripta de huesos · 4 Cripta del mago (tema 18) · 5 Ruinas carmesí · 6 Ruinas de cristal (tema 22) · 7 Templo de las runas · 8 Templo sumergido (tema 9) · 9 Abismo de coral · 10 Corazón del abismo (tema 11).

**Los 11 jefes de capítulo del original y 6 jefes de élite**, con su **nombre y arte originales** (retratos completos de `bossicons` o su Spine), en los minutos 10, 20 y 30 de cada piso; el del minuto 30 es el jefe del piso en el original:
Gusano de jardín, **Huevo de araña venenosa**, **Acumulación de restos**, **Calamar gigante** (Spine), Rafflesia, Bestia corrupta Baddy, **Jaula**, Señor del Trueno, **Mago maldito** (Spine), Legión del nido, Apóstol, **El Indescriptible**, **Cangrejo ermitaño del camión**, **Señor del abismo**, Alas pálidas, **John Watson** (Spine) y, en el último piso, el **Devorador eterno**.
- Cada uno con sus patrones y sus 3 fases; la vida sube un 8 % por piso.
- La barra de jefe muestra su nombre original.
- Los jefes aceleran si te alejas demasiado, para que la pelea no se quede atrás.

**Tu progreso se conserva**: los mapas ganados 1 a 5 pasan a ser los pisos 1, 3, 5, 7 y 9 (también las misiones). Hay 10 logros de piso y "Maestro del mundo aéreo" ahora pide los 10 pisos con ★★★★★. Los personajes que pedían el mapa 2 o 4 ahora piden el piso 3 o 7 (los mismos biomas).

**Arreglos**: la maldición Rigidez ya no puede encadenarse hasta dejarte sin disparar (3 s de margen tras cada rigidez); las invocaciones de los jefes respetan el tope de enemigos.

**Pruebas**: bot de 30 minutos en los 10 pisos: sin errores y los 10 terminan con el jefe final derrotado.

**Compatibilidad**: parche sobre la APK 0.2.

## 0.14 — Maldiciones y dificultades originales (parche)

**45 maldiciones originales** (`CurseConfig`), con su icono, nombre y texto, que se acumulan durante la partida:
Recursos caducados, Secuaces sedientos de sangre, Espíritus vengativos, Desliz frenético, Espacio-tiempo inestable, Daño perpetuo, Rigidez, Atrofia muscular, Reflujo ácido, Fragilidad, Letargo, Proliferación salvaje, Moneda corroída, Centro de gravedad adelantado, Ceguera nocturna, Impaciencia, Supresión mágica, Lanzamiento ineficiente, Profanamiento, Sangre furiosa, Desconcierto, Mochila menguante, Alergia a pociones, Persecución explosiva, Desvanecimiento, Flaqueza, Reloj antiguo, Debilidad, Tienda letárgica, Miopía, Desaliño, **Caracol incansable**, Vieja herida, Impulso inverso, Vulnerabilidad, Compresión, Rencor hacia la riqueza, Rebelión, Complicado, Fricción nula, Marcha del mismo lado, Cofre mímico, Engaño, Plaga y No puedo contenerme.
- Se consiguen en los **cofres malditos** (ahora dan una maldición además de los 2 cofres) y en el evento nuevo **Altar maldito** (aceptas una maldición a cambio de un cofre).
- Se quitan con **Purificar maldición** en el mercader (25 monedas).
- Las tienes a la vista en el menú de pausa.
- Fuera (dependen de puertas, salas, llaves o textos): Puerta de niebla, Trampas mejoradas, Diamantes de baja pureza, Timidez, Puerta de espinas, Cerraduras complejas, Bolsa desgastada, Afasia, Grilletes, Apuesta sombría, Disipación mágica, Degeneración neural, Monstruo escurridizo y Olvidé la llave.

**Modos Difícil y Pesadilla del original** (pantalla de mapa, además de las ★):
- **Difícil**: casi todos los enemigos se cambian por su **versión reforzada original** (`MultiDifficultyConfig`: arte, vida y velocidad propios; 80 variantes), élites y jefes +25 % de vida y ×1,5 diamantes.
- **Pesadilla**: versiones de pesadilla, élites y jefes +60 %, empiezas con una maldición y ×2 diamantes.

**Pruebas**: `_test/maldiciones.gd` pone las 45 maldiciones a la vez en Pesadilla durante 4 minutos y las purifica todas; bot de 30 minutos en Difícil: sin errores.

**Compatibilidad**: parche sobre la APK 0.2.

## 0.13 — Controles avanzados en Android (parche)

- **Apuntado manual** (Opciones → Gráficos → "Apuntado manual"): la mitad izquierda de la pantalla mueve y la derecha es un **segundo joystick para apuntar**. Mientras lo mantienes, todas las varitas disparan al enemigo más cercano dentro de un cono hacia donde apuntas; al soltarlo vuelven a apuntar solas.
- **Cambio rápido de varita**: botón **Cambiar varita** en el HUD (sale con 2 o más varitas, movible en el editor de HUD) que pasa la siguiente varita al primer puesto.
- **Mando Bluetooth**: stick izquierdo mueve, **stick derecho apunta**, **Start** pausa, **Y** abre las varitas, **X** cambia de varita, **LB / RB** beben las pociones 1 y 2, y **A / cruceta** navegan y aceptan en los menús (mejoras, pausa, tienda, mapa, fin de partida).
- **Vibración** también al aparecer un jefe y en cada cambio de fase, con interruptor en Opciones.
- Los botones de pociones ya estaban desde la 0.9.1.

**Pruebas**: `_test/controles.gd` (apuntado por cono, cambio de varita y botones del mando simulados) y bot de 15 minutos: sin errores.

**Compatibilidad**: parche sobre la APK 0.2.

## 0.12 — Guardado, desafíos y misiones (parche)

**Guardado**
- **3 ranuras de progreso** (Opciones → Guardado): cada una con sus personajes, diamantes, logros, mapas y Grimorio. La ranura 1 es tu progreso de siempre.
- **Respaldo automático**: antes de cada guardado se copia el anterior (.bak); si el archivo se daña, se recupera solo.
- **Exportar / importar** el progreso con el portapapeles (texto que empieza por `MCS1:`), para pasarlo a otro teléfono o guardarlo en una nota.

**Guardar y salir a mitad de partida** (menú de pausa): se guardan el tiempo, el nivel, la experiencia, las monedas, las varitas con sus hechizos y ranuras, la bolsa, las reliquias, las pociones, las bendiciones, los jefes ya derrotados, el mercader y las mejoras pendientes. En el menú sale **Continuar partida**. Los enemigos en pantalla no se guardan; un jefe que estaba vivo vuelve a aparecer.

**Desafíos** (pantalla de mapa, se pueden combinar; **+25 % de diamantes cada uno**): Una sola varita, Sin reliquias, Solo invocaciones (los hechizos nuevos no son proyectiles), **Contrarreloj** (15 minutos con jefes en los minutos 5, 10 y 15) y **Horda infinita** (el doble de enemigos).

**Misiones por mapa** (5 en cada uno, con diamantes): ganar el mapa, ganar sin pociones, derrotar a muchos enemigos en una partida, ganar con un desafío y ganar con ★★★★. Se ven en la pantalla de mapa.

**Pruebas**: `_test/guardado.gd` juega, guarda a mitad, recarga y compara el estado (igual), y prueba exportar/importar y los desafíos.

**Compatibilidad**: parche sobre la APK 0.2.

## 0.11 — Personajes y meta-progresión (parche)

**12 personajes originales** (los "conjuntos" de Magicraft, `SetConfig`), cada uno con **su aspecto original** renderizado desde el Spine del mago, **su varita inicial** y **su reliquia de personaje**:
Inicial, Mago (Túnica de mago: lanzas desde cerca del enemigo, área −30 %), Invocador (Diadema de druida), Carrera veloz, Alma (Espejo espiritual: +1 varita), Combate cuerpo a cuerpo (Capa de espadachín), **Bi'an** (Warm Snow), **Reaper** (Backpack Battles), **Bing** (Bing in Wonderland), Boticario (Máscara con pico), **Dave** (Dave the Diver) y **Mago rúnico** (Lost Castle 2).
- Se eligen en **Personajes** (menú) o en **Cambiar personaje** (pantalla de mapa).
- **Mejoras con diamantes** con los costes originales: suben la varita inicial (Excaliwood dañada → reparada, lanzador rápido…) y el nivel de la reliquia de personaje.
- **Desbloqueos** adaptados al survivor (el original usa capítulos, armas concretas o el DLC): ganar el mapa 2, jugar el mapa 4, tener 3 varitas, 3000 enemigos, 10 jefes, 1500 enemigos en una partida, 6 personajes, 200 pociones, ganar con ★★★ y 350 reliquias.
- Opción **Modo libre** (Opciones → Gráficos) para tenerlos todos desbloqueados y probar.

**Diamantes ◆** (moneda permanente): se ganan al terminar cada partida (ganando, perdiendo o abandonando) según el tiempo, las bajas, los jefes, la victoria, el mapa y las ★. Se ven en el menú y en la pantalla final.

**32 logros** con premio en diamantes: partidas, bajas, jefes, cada mapa, ★★★ a ★★★★★, todos los mapas en ★★★★★, reliquias, pociones, nivel 50 y 100, 1500 bajas en una partida, 300 monedas, 3 varitas, sobrevivir al Segador, personajes y Grimorio.

**Grimorio** (menú → Grimorio y logros): hechizos, varitas, reliquias, pociones y enemigos con su **nombre y descripción originales**; lo no descubierto sale en sombra. Se va llenando con lo que consigues y derrotas. Incluye la lista de logros.

**Estadísticas guardadas**: partidas, bajas, jefes, pociones, reliquias y récords.

**Compatibilidad**: parche sobre la APK 0.2.

## 0.10 — Audio y efectos originales (parche)

**Música y ambiente**
- Música original de cada capítulo en su mapa (Capítulos 1 a 5), música de jefe, **música de jefe final del capítulo 5** en los mapas 4 y 5, música del Segador (BGM_BossHide) y **música de la tienda** mientras compras al mercader.
- **Sonido ambiente original de cada bioma** (Ambient_T3/T5/T6/T8) en bucle bajo la música; se apaga en el menú y sigue el volumen de la música.

**Efectos visuales originales**
- **Impactos animados del original por elemento**: cada hechizo, según su color, usa la animación de golpe de fuego, hielo, rayo, veneno, arcano o vacío (`10011_Hit_*`).
- **Explosiones animadas originales** (`FallExplosion` en 8 colores) en los hechizos con área, en la muerte de élites y jefes y en la lluvia de golpes de los jefes.
- Animación original de curación al beber una poción.
- Con un tope de 70 efectos a la vez para no bajar los FPS en el móvil (prueba de estrés: 1,95 ms por cuadro de mediana).

**Sonidos originales nuevos (25)**: pociones (soltar y beber), monedas, tienda (renovar), dados (renovar mejoras), Guantes finitos (chasquido), Reloj de arena (revivir), teletransporte, aviso de lluvia, portal de invocación y rugido de fase de los jefes, explosiones de muerte de élites y jefes, y la llegada del Segador.

**Simplificado**: los hechizos en vuelo siguen usando brillos propios (en el original son sistemas de partículas de Unity, que no se pueden convertir tal cual); lo original son los impactos y las explosiones.

**Compatibilidad**: parche sobre la APK 0.2.

## 0.9.2 — Interfaz con el estilo original (contenido de la 0.7, parche)

- **Fuente del juego original (MiSans Medium)** en todo el juego, recortada a los caracteres del español (42 KB en vez de 7,8 MB).
- **Marcos originales de Magicraft** en toda la interfaz: botones y paneles con los marcos de recompensa y de confirmación del juego, **tarjetas de mejora con el fondo común / raro / épico** según el nivel del hechizo o la rareza de la reliquia, ranuras de hechizo con el aro original (teñido por tipo), huecos de poción, marco de la **barra de jefe** y relleno original de las barras de vida, maná y experiencia.
- Lo mismo en el editor de varitas, las opciones, la tienda del mercader y la selección de mapa.

**Pendiente / simplificado**: no hay tooltips flotantes como en PC (en móvil la descripción ya sale en cada tarjeta y en el editor); los iconos de estado del HUD siguen siendo los de antes.

**Compatibilidad**: parche sobre la APK 0.2.

## 0.9.1 — Reliquias, pociones, mercader y reciclaje (contenido de la 0.6, parche)

Llega **por el actualizador** (se numera 0.9.1 porque el actualizador solo instala versiones más altas que la 0.9).

**Reliquias: de 21 a 65 originales**, con nombre, icono, texto y valores del original y su efecto real. Nuevas: Botas de explorador, Talismán de concentración (lanzas más rápido quieto), Armadura ósea espiritual, Corona electrificada, Cola de hueso demoníaco, Duendecillo guardián (orbitan y paran balas), Atuendo de buscador, Hombreras óseas, Hombreras/Diadema/Túnica del Árbol guardián y Cáliz de buscador (cada minuto, en vez de "al entrar por una puerta"), Máscara de segadora, Tobillera carmesí, Pendientes de la fortuna y Oreja de conejo (más opciones), Barba de Merlín, Cinturón de curación, Elixir infinito, Grilletes mágicos, Corazón demoníaco, Gota estancada, Corona ósea, Dado de seis y de ocho caras (**botón Renovar** en las mejoras), Tesoro polvoriento, Pico de buscador, Semilla de la avaricia, Talismán de cazador (la cámara se aleja), Yelmo de caballero, Físico resistente, Ojo de la ira, Guantes finitos (chasquido cada minuto), Sello de mano de infusión, Marca oscura, Cofre infinito, Oído agudo, Capa multicolor, Alas invisibles, Espejo guardacorazón, Bolsa de objetos de valor, Potenciador tónico, Campana de la suerte y Cinturón de pociones.
- Las reliquias que se repiten ahora **suman** (antes la última pisaba a la anterior) y el Reloj de arena ya no se recarga al subir de nivel.
- **Escudo**: barra azul sobre la vida y "+N" en el texto; lo dan reliquias y pociones y se gasta antes que la vida.

**Pociones (24 del original)**: 3 huecos en el HUD (bloque nuevo "Pociones", movible en el editor). Toca una para beberla. Salen de élites (30 %), de jefes (siempre), de cofres y del mercader. Si los huecos están llenos, la nueva se bebe sola. Incluye Sangre de hidra, Protectora, Reforja, Despertar, Midas, Descuento, Invisibilidad, Invencibilidad, Petrificadora, Agilidad, Cristal, Roja y Azul inestables, Riqueza, Reliquia, Sacrificio, Duplicadora, Poder de hechizo, Cofre del tesoro, Emergencia, Conversión, Crítica, Definitiva y Proliferativa.

**Mercader** (minutos 3, 8, 13, 18, 23 y 28; se queda 2 minutos, con flecha y marca en el minimapa): retrato original. Acércate para abrir la tienda:
- **Comprar**: 3 hechizos, 2 reliquias, 2 pociones y una ranura extra, con los precios originales. **Renovar surtido** (3 monedas, luego más caro).
- **Vender y reciclar**: vende hechizos de la bolsa (mitad de su precio) y varitas guardadas (10 monedas; sus hechizos vuelven a la bolsa), o **recicla** un hechizo por otro al azar del mismo nivel (2 monedas).

**Sin efecto en un survivor** (no se añaden): las reliquias de puertas, llaves, maldiciones permanentes, muros, salas especiales, vuelo, invisibilidad por no atacar, las de personajes y las de arpón; y las pociones de llaves, puertas, maldiciones y tamaño.

**Pruebas**: `_test/reliquias.gd` da las 64 reliquias a la vez, bebe las 24 pociones y compra, vende y recicla en la tienda: sin errores. Bot de 30 minutos que compra en el mercader y bebe pociones: sin errores.

**Compatibilidad**: parche sobre la APK 0.2.

## 0.9 — Enemigos, jefes y mapas originales (0.8 + 0.9, parche)

Llega **por el actualizador**.

**Mapas** (botón **Jugar** → elige mapa y dificultad)
- **5 mapas de 30 minutos**, uno por bioma del mundo aéreo, con el **suelo y la decoración originales** de cada tema:
  1. **Bosque de setas** (pisos 1 y 2): el de siempre.
  2. **Cripta de huesos** (pisos 3 y 4): cajas, cráneos, braseros y lápidas del tema 0.
  3. **Ruinas carmesí** (pisos 5 y 6): cristales rosas y verdes de los temas 6 y 22.
  4. **Templo de las runas** (pisos 7 y 8): columnas, obeliscos y ornamentos de los temas 8 y 9.
  5. **Abismo de coral** (pisos 6 a 8, los enemigos más duros): corales y estalactitas de los temas 11 y 12.
- **Dificultad ★ a ★★★★★** por mapa: cambia la vida y el daño de los enemigos, la frecuencia de oleadas y élites, y los premios de experiencia y oro. El menú guarda con cuántas estrellas ganaste cada mapa.
- **Minimapa** (bloque nuevo del editor de HUD): enemigos, élites, jefe y eventos alrededor del mago.
- **Flecha al jefe** en el borde de la pantalla cuando está fuera de vista; flechas más pequeñas hacia los eventos.
- **Eventos del mapa** (uno cada ~65 s, hasta 3 a la vez, marcados en el minimapa):
  - **Altar**: quédate 3 s dentro y te da una mejora y cura un 25 %.
  - **Estatua**: paga monedas (15, luego más caro) por una bendición para toda la partida: +12 % de daño, +20 de vida, +10 % de velocidad o +8 % de crítico.
  - **Cofre maldito**: da 2 cofres, pero salen 3 élites y durante 60 s aparecen más enemigos.
  - **Sala de desafío**: entra al círculo y aguanta 25 s sin salir mientras llegan enemigos; premio: un cofre y oro.

**Enemigos y jefes**
- **49 enemigos y élites nuevos** sacados de las salas originales de cada piso (`RoomConfig` + `UnitConfig`), con su arte original, si vuelan, su velocidad, sus restos y sonidos de muerte. Su vida se ajusta para que cada mapa empiece desde nivel 1.
- **Élites por mapa** (dos tipos distintos en cada uno).
- **Jefes con fases** en los minutos 10, 20 y 30: Ojo vigía, Gusano ocular, **Archimago** y **El Buzo** (animados con su Spine original), Sombra sonriente, Fauces de coral y **Señor del abismo**. Al bajar al 66 % y al 33 % de vida cambian de fase: más rápidos, más patrones y una onda de balas. Patrones: anillo de balas, abanico apuntado, espiral, embestida, **lluvia de golpes avisados**, invocar enemigos del mapa y teletransporte.
- **El Segador**: si el jefe final sigue vivo 2 minutos después del tiempo, aparece, no se le puede hacer daño, acelera sin parar y mata de un toque.
- Música de cada capítulo en su mapa y música de jefe final del capítulo 5 en los mapas 4 y 5.

**Simplificado respecto al original**: los mapas son abiertos (sin salas ni paredes); los patrones de jefes están rehechos a mano (no son los ataques exactos del original); los enemigos nuevos usan el arte del bestiario (un solo dibujo, animado por código).

**Pruebas**: bot de 30 minutos en los 5 mapas con ★2, ★3 y ★4: sin errores; los jefes pasan por sus 3 fases y el Segador aparece al minuto 32.

**Compatibilidad**: parche sobre la APK 0.2.

## 0.5 — Todos los hechizos y modificadores (parche)

**Funcionalidades**
- **114 familias de hechizos del original con sus 3 niveles** (292 entradas de `SpellConfig`; antes 34). Con nombre, descripción y valores originales en español:
  - **33 proyectiles**. Nuevos: Absorción de maná (recupera el PM al golpear), Rayo desintegrador, Chorro de alta presión y Aliento de dragón abrasador (**lanzamiento continuo** desde el mago), Mina trampa, Nova arcana (lanza disparos sola), Impulso relámpago (invencible mientras dura), Adava Keravda (mejora con las muertes), Moneda encantada (gasta tus monedas como daño y las suelta otra vez), Espada Rompemagia (tajo que **borra balas enemigas**), Burbuja de agua condensada (crece y daña más cada segundo), Flecha estelar brillante, Supernova, Errante dimensional (gasta todo el PM) y Arpón.
  - **7 invocaciones**: Pop, Cráneo de Cthulhu (aura de daño), Mano de Cthulhu (persigue), Pilar de luz (3 pilares que lanzan rayos), Grimorio autómata, Genio y Nido explosivo (bichos que explotan). Máximo 3 de cada tipo y 12 en total.
  - **50 modificadores**. Nuevos: Dispersión sobrecargada, Cristal de limo (ralentiza), Cristal de veneno, Cadena de rayos, Suspensión, Cristal de trueno, Modo ahorro de energía, Cubo mímico, Atracción intensa, Aluvión de explosiones, Autorrastreo, Teletransportación final, Órbita libre, Caída, Refracción, Sobrecarga, Expansión mágica, Conjuro inverso, **Ascenso mágico** (sube de nivel los hechizos de ambos lados), Distorsión temporal, Cristal del colapso, Teletransporte intermedio y los de invocación (Parásito, Suero de trol, Cordón umbilical, Invocación fusionada, Explosión de cadáver, Esencia del alma, Indomabilidad, Enlace de alma).
  - **Gatillos de izquierda y derecha**: **Dueto** (al terminar el hechizo izquierdo lanza el derecho y hereda daño), **Fuegos artificiales deslumbrantes** (lo libera varias veces al terminar), **Eco** (lo lanza al golpear), **Enredo** (el derecho orbita alrededor del izquierdo) y **Cadena** (el derecho cuesta menos maná).
  - **24 pasivos**. Nuevos: Espíritu guardián, Recarga forzada, Piedra de capacidad expandida, Runa de resonancia, Dispersión uniforme, **Barrera arcana** (el maná bloquea daño y lo devuelve), Martillo rúnico, Núcleo prismático, **Piedras rompelímites** (convierten el hueco de su derecha en una **ranura secundaria** de movimiento, inmovilidad, tiempo o lanzamiento), Espada voladora de Bi'an, Enredadera mágica, Conjuro a distancia, Transformador de maná, Arpón y las **piedras rúnicas** de Ashir, Parati y Nairu.
- **Sonido de disparo e impacto original** para los 80 hechizos que lo tienen.
- Los hechizos de cualquier tipo salen al subir de nivel; las invocaciones tienen su propio color en ranuras y tarjetas.

**Sin efecto en un survivor** (se dejan sin función por ahora): Modo carga, Prototipo de hechizo y el modo de ocupar dos ranuras (`slotCost`).

**Pruebas**: `_test/hechizos.gd` prueba cada una de las 114 familias (nivel 3) en una varita con enemigos delante: todas hacen daño y ninguna da error. Bot de 30 minutos sin errores.

**Compatibilidad**: parche sobre la APK 0.2.

## 0.4 — Varitas completas + editor de varita (parche)

Llega **por el actualizador**.

**Funcionalidades**
- **Editor de varitas**: toca el panel de varitas (abajo a la derecha) o Pausa → Varitas y hechizos. Toca un hechizo y después otra ranura o la bolsa para **moverlo o intercambiarlo** entre ranuras, entre varitas y con la bolsa. Cada varita muestra su maná, regeneración, intervalo, recarga y cuántos hechizos lanza a la vez, su habilidad especial y una **vista previa de la cadena** (qué lanza en cada disparo y cuánto maná cuesta).
- **Bolsa de hechizos**: los hechizos que no caben se guardan ahí en vez de perderse. Botón para colocarlos automáticamente.
- **Auto-armar** (activable en el editor): si está apagado, todo lo nuevo va a la bolsa y tú lo colocas.
- **Apuntado por varita**: al más cercano, al más fuerte, al grupo más denso o hacia donde caminas.
- **107 varitas originales** de los pisos 1, 2, 4, 6 y 8. En los cofres salen según el minuto: piso 1 hasta el minuto 8, piso 2 hasta el 16, piso 4 hasta el 24 y pisos 6 y 8 después.
- **Hasta 3 varitas equipadas** a la vez, más las **varitas guardadas** para cambiarlas en el editor.
- **Ranuras bloqueadas** del original: traen un hechizo fijo que no se puede mover.
- **Ranuras secundarias** del original: se cargan con su gatillo (al matar, al moverte, al golpear, quieto, al lanzar, golpes de 45+, críticos, al recibir daño o con el tiempo) y se disparan solas al llenarse, sin gastar maná. En el HUD, una barra verde muestra la carga.
- **Habilidades especiales** de las varitas: consumo de maná, maná máximo, radio y regeneración para todas las varitas (Microcosmos, Reliquia sagrada de expansión, Testigo de Grandes Hazañas, Fuente de Confluencia...); velocidad al llevarla; efectos aleatorios de congelación, quemadura o ralentización (Cetro tricolor, Ramillete radiante, Caleidoscopio); recarga instantánea (Varita ondulante); más daño con hechizos baratos (Varita energizante); hechizos al revés (Naturaleza desafiante); cuatro direcciones (Báculo cuádruple); cristales y monedas al matar; regeneración al estar quieto; maná completo periódico; varita batería (Orbe energizante); hechizos aleatorios en cada recarga (Bolsa del brujo, Bastón del coleccionista) y más carga de ranuras secundarias. Las que no aplican a un survivor (retroceso, vuelo, varita larga, curar invocaciones) lo indican en el editor.
- Si las varitas están llenas, los hechizos nuevos salen menos y la tarjeta avisa "irá a la bolsa"; la **ranura extra** aparece más.

**Arreglos**
- **El mago mira hacia donde camina** (antes miraba al revés).
- **Joystick en toda la pantalla**: ya funciona en cualquier lado, no solo en la izquierda (salvo sobre el botón de pausa y el panel de varitas). En el editor de HUD se puede fijar a la izquierda o a la derecha.

**Archivos**: `scripts/ui/editor_varitas.gd` (nuevo), `scripts/juego/varita.gd`, `scripts/juego/partida.gd`, `scripts/juego/proyectil.gd`, `scripts/juego/jugador.gd`, `scripts/ui/hud.gd`, `scripts/ui/editor_hud.gd`, `scripts/ui/mejora.gd`, `data/varitas.json`, `assets/iconos/gatillos/`.

**Pruebas**: bot de 30 minutos que además abre el editor cada 2 minutos y mueve hechizos al azar; capturas del editor en horizontal y vertical; parche probado sobre la APK 0.2.

**Compatibilidad**: parche sobre la APK 0.2.

## 0.3 — Rendimiento para miles de hechizos + Editor de HUD (parche)

Llega **por el actualizador**: no hace falta reinstalar la APK.

**Funcionalidades**
- **Editor de HUD** (Pausa → Editar HUD): arrastra los bloques (vida y nivel, tiempo, bajas y monedas, pausa, varitas, barra de jefe), cambia el tamaño de cada uno y elige el **lado del joystick**. Hay un perfil para el teléfono **horizontal** y otro para **vertical**. Preajustes: Predeterminado, Compacto, Grande, Zurdo (varitas a la izquierda y joystick a la derecha) y Mínimo. Se guarda en el teléfono.
- **Medidor de FPS y contadores** (Opciones → Gráficos → Mostrar FPS): FPS, enemigos y hechizos en pantalla, para medir el rendimiento en el Poco.
- **Máximo de proyectiles** configurable: 300, 600, 1000 (por defecto) o 2000.

**Rendimiento**
- **Pooling**: los proyectiles, chispas y números de daño se reutilizan en vez de crearse y borrarse.
- Separación entre enemigos por celdas y en cuadros alternos, y búsquedas en la rejilla sin crear listas: con 260 enemigos, la lógica del cuadro pasa de ~4,6 ms a ~1,8 ms.
- Los proyectiles guardan sus datos en variables tipadas al lanzarse en vez de leer diccionarios cada cuadro: con 1000 proyectiles y 260 enemigos, la lógica queda en ~7,8 ms por cuadro (PC de pruebas).
- Las estelas añaden un punto cada dos cuadros.
- El bot simula la partida de 30 minutos en ~35 s (antes ~80 s).

**Arreglos**
- **"No se pudo conectar (44)"** en el actualizador: el juego ya estaba buscando la actualización al abrirse y el botón lanzaba otra búsqueda encima (error ERR_BUSY). Ahora cancela la búsqueda anterior y vuelve a empezar.
- Trozos de carne más pequeños y menos duraderos; la mancha de sangre, un poco más grande.

**Balance**: el élite hace 6 de daño (antes 7) y aparece desde el minuto 6 (antes 5); el jefe final tiene ×7 de vida (antes ×9).

**Archivos**: `scripts/ui/editor_hud.gd` (nuevo), `scripts/ui/hud.gd`, `scripts/juego/proyectil.gd`, `scripts/juego/partida.gd`, `scripts/ui/opciones_ui.gd`, `scripts/core/opciones.gd`, `_test/estres.gd` (nuevo).

**Pruebas**: estrés con 250 enemigos y lluvia de 1000/2000 proyectiles; bot de 30 minutos (inmortal, normal y experto) sin errores; capturas del editor y del HUD en horizontal y vertical.

**Compatibilidad**: parche sobre la APK 0.2.

## 0.2 — Actualizador por parches (urgente) + arreglos

**Funcionalidades**
- **Actualizador por parches**, el mismo de Ragnarok y Animon: el juego busca la versión nueva al abrirse (se puede desactivar), avisa en el menú y la instala desde **Opciones → Actualizador** sin reinstalar la APK. Los parches (`.pck`) se descargan desde la rama `builds` del repo, se comprueban con SHA-256 y se aplican al reiniciar. Si una versión no arranca bien dos veces, el juego **vuelve solo a la anterior**. También hay botón para volver a la versión de la APK.
- **Opciones** (menú y pausa), guardadas en el teléfono:
  - Gráficos: límite de FPS (**sin tope** por defecto, 144, 120, 90, 60, 30), números de daño, estelas, sangre y restos, vibración.
  - Sonido: volumen de música y efectos.
  - Actualizador: versión instalada, buscar, descargar, reiniciar y volver a la APK.
- **Muertes como en el original**: salpicadura de sangre en el suelo (`BloodSplat`), chorro al morir y trozos de carne que saltan y se quedan un rato (`Corpse_Meat`), con el sonido de muerte de cada monstruo (`deadSEs`; la piedra suena a roca). Las manchas y restos tienen tope para no cargar el móvil.
- **Vibración** al recibir daño (desactivable).

**Arreglos**
- Los monstruos ya no se quedan congelados al morir: el nodo ahora se borra tras una animación de aplastado.
- Los enemigos con empuje negativo en el original (piedras) ya no se acercan al recibir golpes.
- Comprobaciones de seguridad para enemigos borrados a mitad de cuadro.

**Rendimiento**: todos los brillos, chispas y estelas comparten un único material aditivo, así el móvil los dibuja en lote.

**Archivos**: `scripts/core/actualizador.gd`, `scripts/core/opciones.gd`, `scripts/ui/opciones_ui.gd`, `tools/hacer_parche.py`, `data/version.json`, `assets/fx/sangre/`, `assets/fx/restos/`.

**Pruebas**: parche de prueba generado con `tools/hacer_parche.py` (cambia la vida del jugador), instalado, cargado al reiniciar y revertido automáticamente tras dos arranques sin confirmar. Bot de 30 minutos sin errores.

**Compatibilidad**: APK nueva necesaria una sola vez (la 0.1 no tenía actualizador). Está firmada con la misma clave que la 0.1, así que **se instala encima sin desinstalar**. A partir de aquí las mejoras llegan por parche.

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
