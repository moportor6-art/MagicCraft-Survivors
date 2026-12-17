# Builds de MagicCraft Survivors

- `apk/`: APK completas (firmadas con la clave del proyecto).
- `actualizador/manifiesto.json`: lo que lee el juego para saber si hay versión nueva.
- `actualizador/parche-<versión>.pck`: parches.

## Juego completo (versión 2.1.15)

- **Android:** [`apk/MagicCraft-Survivors-2.1.15.apk`](apk/MagicCraft-Survivors-2.1.15.apk) (81 MB, firmada). Se instala encima de la anterior y conserva el progreso.
- **PC (Windows):** [`pc/MagicCraft-Survivors-PC.zip`](pc/MagicCraft-Survivors-PC.zip) + [`pc/MagicCraftSurvivors.pck`](pc/MagicCraftSurvivors.pck) en la misma carpeta (instrucciones en `pc/LEEME.txt`).

## Actualizador

- `actualizador/manifiesto.json`: lo que lee el juego para saber si hay versión nueva.
- `actualizador/capa-<versión>.pck`: actualizaciones pequeñas (solo lo que cambió), que se cargan encima de la APK.
- `actualizador/parche-<versión>.pck`: parche acumulado, solo si alguna vez hace falta una base nueva sin cambiar de APK.

APK base actual: **2.1.15**, commit de main `450319bcc291aab0b4c5d49755514bc07dd9c185` (úsalo como base en `tools/hacer_capa.py`).
