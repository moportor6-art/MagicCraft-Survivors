# Inventario del cliente de Magicraft (auditoría 0.0)

Cliente revisado: versión de PC de Steam, carpeta `Magicraft/` (2,2 GB). Empresa en `app.info`: `bolang`.

## Motor y código
| Dato | Valor |
|---|---|
| Motor | Unity con DOTS (Entities, Burst, Rukhanka para animación en ECS) |
| Compilación | **Mono**: `Magicraft_Data/Managed/Assembly-CSharp.dll` |
| Código legible | Sí, con ILSpy (`ilspycmd -p`): 3.682 archivos `.cs` |
| Datos | JSON en `TextAsset` (`Configs/…`), leídos con Newtonsoft (`DataMgr.LoadConfig`) |
| Librerías | Spine (spine-unity 4.2), DOTween, Cartoon FX Remaster, KinoBloom, Steamworks, bilibili OpenBLive, IFix (parches en caliente) |
| Móvil | El código ya distingue móvil: `GameMgr.IsMobile_Static`, `ABResources.LoadPlatformAsset`, prefabs `_Mobile`, `MobileData`, `MobileVirtualButtonData` (310 archivos lo mencionan) |

## Tablas de datos
| Tabla | Entradas | Contenido |
|---|---|---|
| `SpellConfig` | 343 | Hechizos por nivel (1–3): coste de maná, daño, número de disparos, ángulo, intervalo, recarga, crítico, ranuras que ocupa, prefab, DPS. `useType`: 132 / 129 / 63 / 19 |
| `WandConfig` | 136 | Varitas: ranuras, ranuras bloqueadas, maná máximo, recuperación, intervalo, recarga, ángulo, disparos, crítico, corrección de daño y coste, gatillo de la ranura final, habilidad especial, piso donde cae |
| `RelicConfig` | 127 | Reliquias: habilidad, precio, máximo, runas (roja, verde, azul), reemplazo en Sin Fin, aspectos por colaboración |
| `RelicGroupConfig` | 5 | Grupos de reliquias |
| `UnitConfig` | 537 | Unidades: vida, velocidad, empuje, inmunidades, vuelo, cadáver, sonidos, efectos de muerte, galería |
| `CurseConfig` | 61 | Maldiciones (incluye si salen en Sin Fin) |
| `PotionConfig` | 34 | Pociones |
| `ResearchConfig` | 26 | Investigaciones (mejoras permanentes) |
| `ResourceConfig` | 22 | Recursos |
| `SetConfig` | 12 | Sets |
| `ActivateGirlConfig` | 19 | Personaje que se activa (aliada) |
| `MultiDifficultyConfig` | 102 | Dificultades |
| `RoomConfig-0` … `-3` | 286 / 285 / 285 / 285 | Salas: tipo, tema, tamaño, piso, oleadas, objetos y tiles |
| `SpecialObjConfig` | 218 | Objetos especiales del mapa |
| `EndlessWaveConfig` | 32 | Oleadas del modo Sin Fin |
| `EndlessUnitConfig` | 39 | Unidades del modo Sin Fin |
| `HandbookConfig` | 21 | Manual |
| `TextConfig_*` | — | Textos de hechizos, varitas, reliquias, unidades, maldiciones, pociones, historia, investigación, sets y más |

## Idiomas
16: chino simplificado y tradicional, inglés, japonés, alemán, coreano, ruso, **español de España**, francés, portugués de Brasil, sueco, polaco, turco, italiano y checo.

## Arte y audio (`resources.assets` y `sharedassets*`)
| Tipo | Cantidad |
|---|---|
| Texture2D | 10.961 |
| Sprite | 6.632 |
| ParticleSystem | 15.215 |
| AnimationClip | 1.482 |
| AnimatorController | 332 |
| Material | 3.112 |
| AudioClip | 885 (audio de Unity, sin FMOD ni Wwise) |
| VisualEffect (VFX Graph) | 42 |

## Esqueletos Spine 4.2 (`.txt` + `.atlas`)
Mago (`Player`, 350 piezas de aspecto; animaciones de andar, volar, recoger varita, muerte, tumbado y emojis), jefes (`Boss5`, `Boss9`, `Boss13_2`, `Boss15`), élites (`Elite6`, `Elite8`, `Elite10` a `Elite15`), monstruos (`Monster30`, `37`, `43`, `49`, `51`, `52`, `107`), NPC 1–9, compañeros (`Teammate3`, `Teammate6`), puertas y accesos, y el jefe de la colaboración con Dave the Diver.

## Colaboraciones y aspectos en los datos
Dave the Diver, TV Man, Tomate, Rana, Halloween, Navidad, Primavera y LC2.

## Herramientas
- `tools/extraer/textos.py`: extrae todas las tablas y textos (`TextAsset`) con UnityPy:
  `python3 -I tools/extraer/textos.py <ruta>/Magicraft_Data <carpeta_salida>`
- Código: `ilspycmd -p -o <salida> Magicraft_Data/Managed/Assembly-CSharp.dll -r Magicraft_Data/Managed`

## Siguiente paso (0.1)
Extraer sprites, iconos y audio del primer piso, decidir cómo usar Spine en Godot (recomendado: pre-renderizar a hojas de sprites para Android) y armar la primera APK.
