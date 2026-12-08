# Quiz Game (Godot 4)

Juego de preguntas y respuestas en castellano para PC, móvil, Android TV y mandos.

## Características

- **586 preguntas** en castellano en 7 categorías: Geografía, Historia, Ciencia y Naturaleza, Arte y Literatura, Deportes y Ocio, Entretenimiento y Videojuegos.
- Las opciones se **mezclan en cada carga** y la posición de la respuesta correcta está equilibrada, para que no se pueda acertar por patrón.
- **Modo en solitario:**
  - Clásico (10, 15 o 20 preguntas).
  - Supervivencia (hasta fallar).
  - Contrarreloj (60 segundos).
  - Racha (puntos según la racha).
  - Práctica (sin tiempo, sin guardar estadísticas; permite volver al menú en cualquier momento).
- **Multijugador local** de 2 a 4 jugadores por turnos, con pantalla de pase de mando (3 segundos + botón «Listo»).
- Selector de categoría/paquete antes de cada partida.
- 3 perfiles con estadísticas propias, incluyendo aciertos por categoría.
- 8 logros locales por perfil.
- Temporizador por pregunta configurable (10/15/20 s o sin tiempo).
- Sonido de acierto/error con opción de silenciar.
- Accesibilidad: tamaño de interfaz (Normal, Grande y Extra grande), alto contraste y animaciones activables/desactivables.
- Paquetes de preguntas descargables desde GitHub Pages (reemplazar o añadir al banco actual).

## Cómo ejecutar

1. Abre Godot 4.x.
2. Importa este proyecto (carpeta `pregunta`).
3. Ejecuta la escena principal (`F5`).

## Controles

- **Teclado:** flechas/WASD para navegar, Enter/Espacio para aceptar, Esc para volver.
- **Mando / control TV:** D-pad para navegar, botón A/Enter para aceptar, botón B/Back para volver.
- **Táctil:** tocar los botones.

## Estructura

- `scenes/` — escenas (menú principal, configuración, selector de categoría, juego, resultados, ajustes, estadísticas y logros).
- `scripts/` — lógica de UI/pantallas.
- `autoloads/` — estado global, carga de preguntas y guardado local.
- `data/questions.json` — banco local de preguntas.
- `docs/` — página de GitHub Pages y paquetes descargables (`docs/packs/`).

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
- Al cargar, el juego mezcla las opciones y recalcula `correct_index`.

## Notas para exportar

- **Android / Android TV:** instala los templates de exportación de Android en Godot, configura paquete/firma y prueba la navegación con D-pad en un dispositivo real. Todavía no hay un `export_presets.cfg` en el repositorio.
- **PC:** exportación estándar (Windows/Linux/macOS).
- **Consolas:** requiere el flujo oficial de porting; el proyecto ya usa navegación por foco y gamepad como base.

## GitHub / GitHub Pages

- Repositorio: <https://github.com/mrborcho/quiz-game-godot> (rama `master`).
- GitHub Pages se publica desde `master` con carpeta `/docs`:
  - Página: <https://mrborcho.github.io/quiz-game-godot/>
  - Banco general: <https://mrborcho.github.io/quiz-game-godot/questions.json>
  - Paquetes por tema: <https://mrborcho.github.io/quiz-game-godot/packs/general.json> y equivalentes por categoría (`geografia`, `historia`, `ciencia`, `arte-literatura`, `deportes`, `entretenimiento`, `videojuegos`).

Si cambias `data/questions.json`, regenera también `docs/questions.json` y los archivos de `docs/packs/` para que no queden desincronizados.
