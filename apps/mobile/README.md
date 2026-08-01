# YachAI — app móvil

App Flutter de comprensión lectora para niños (7–11). Este paquete contiene el
flujo de la Ruta: selector de mundo → mapa 2.5D → nivel → fase (mock, sin
Gemma/STT todavía).

## Correr

```bash
flutter pub get
flutter run
```

`flutter test` corre los tests de contenido y el flujo E2E de navegación.

## Estructura

```
assets/content/        worlds.json + world_previews.json (contratos de datos)
assets/images/         placeholders generados por script (ver abajo)
assets/mascot/         Yachi (cuy guía)
assets/fonts/          Quicksand 500/600/700 (OFL, bundleada: offline-first)
lib/src/app/           theme (Andean Explorer), router (onGenerateRoute), app
lib/src/shared/        modelos, ContentRepository, ProgressController
lib/src/features/route/  selector, mapa 2.5D, nivel, fase mock
```

## Notas para el equipo

- **IDs de contenido (Daniel/Salim)**: se congeló el esquema de
  `.local/datasets.md` — IDs globalmente únicos
  (`bosque_magico_nivel_01_fase_01`), un solo `worlds.json` +
  `world_previews.json`. Si `contracts.md` §6/§8 dice otra cosa, hay que
  alinearlo a esto.
- **Shell / BottomNavBar (Anjali)**: las rutas son nombradas y centralizadas en
  `lib/src/app/router.dart`. La tab "Ruta" debe montar `/route`; lo demás
  (`/route/world`, `/route/level`, `/route/phase`) cuelga de ahí.
- **Persistencia (Paul)**: `ProgressController` habla con la interfaz
  `ProgressRepository` (hoy `InMemoryProgressRepository`, se resetea al
  reiniciar). Enchufar una implementación con disco no toca pantallas.
- **Gemma/STT (Daniel)**: la fase mock (`phase_mock_screen.dart`) conserva
  todos los campos del contrato (`expected_answer`, `evaluation_criteria`,
  `hint`, `tts_text`, `question_type`). El swap por la sesión real es 1 línea
  en `router.dart` porque los argumentos de ruta son solo IDs.
- **Arte (quien toque assets)**: los PNGs son placeholders de
  `tools/generate_placeholders.py` (Pillow). El arte real reemplaza los
  archivos en las mismas rutas sin tocar código. Las rutas del JSON son
  relativas (`images/...`); en código se resuelven solo con
  `contentAsset()` de `content_models.dart`.
