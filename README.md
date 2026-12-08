# Quiz Game (Godot 4)

Juego de preguntas y respuestas en castellano, compatible con:
- PC (teclado/mouse)
- Móvil (táctil)
- Android TV / TV con control remoto (D-pad + Aceptar/Volver)
- Mandos/gamepads

## Características actuales
- Menú principal con selección de **categoría** y número de **preguntas** (10/15/20).
- 204 preguntas en castellano repartidas en 6 categorías (Geografía, Historia, Ciencia y Naturaleza, Arte y Literatura, Deportes y Ocio, Entretenimiento).
- Temporizador configurable por pregunta (10/15/20 s o sin tiempo).
- Feedback visual de acierto/error y respuesta correcta.
- Pantalla de resultados + **récords/estadísticas locales** guardadas en `user://save.cfg`.
- Ajustes: tiempo por pregunta y pantalla completa.
- UI “TV-friendly”: foco visible, botones grandes, navegación con D-pad.

## Cómo ejecutar
1. Abre Godot 4.x.
2. Importa este proyecto (selecciona la carpeta `pregunta`).
3. Ejecuta la escena principal (`F5`).

## Controles
- **Teclado:** Flechas/WASD para navegar, Enter/Espacio para aceptar, Esc para volver.
- **Mando / control TV:** D-pad para navegar, botón A/Enter para aceptar, botón B/Back para volver.
- **Táctil:** tocar los botones.

## Estructura
- `scenes/` — escenas (menú, juego, resultados, ajustes, estadísticas)
- `scripts/` — lógica de UI/pantallas
- `autoloads/` — estado global, carga de preguntas y guardado local
- `data/questions.json` — banco de preguntas

## Formato de preguntas (`data/questions.json`)
```json
{
  "question": "Texto de la pregunta",
  "options": ["Opción 1", "Opción 2", "Opción 3", "Opción 4"],
  "correct_index": 1,
  "category": "Categoría"
}
```
- `correct_index` empieza en 0.

## Notas para exportar
- **Android / Android TV:** instala templates de exportación de Android en Godot, configura paquete/firma y prueba navegación con D-pad.
- **PC:** exportación estándar (Windows/Linux/macOS).
- **Consolas:** requiere flujo de porting con proveedor autorizado; el proyecto ya usa navegación por foco y gamepad (base “console-ready”).

## GitHub / GitHub Pages
Este proyecto incluye una carpeta `docs/` para publicar una página simple con descarga del banco de preguntas.

Pasos (en tu cuenta de GitHub):
1. Crea un repositorio vacío en GitHub.
2. En esta carpeta:
   - `git init`
   - `git add .`
   - `git commit -m "Initial commit: Quiz Game"`
   - `git branch -M main`
   - `git remote add origin https://github.com/TU_USUARIO/TU_REPO.git`
   - `git push -u origin main`
3. En GitHub: Settings → Pages → Source: `Deploy from a branch` → Branch: `main` / folder: `/docs`.

La página publicará `docs/index.html` y el archivo `docs/questions.json`.
