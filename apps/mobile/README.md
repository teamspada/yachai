# YachAI — app móvil

App Flutter de comprensión lectora para niños (7–11). Contiene el flujo
completo de la Ruta: selector de mundo → mapa 2.5D → nivel → fase con
grabación, STT, evaluación y fallback a mocks.

## Correr con mocks

```powershell
flutter pub get
flutter run
```

## Correr con el edge real

En un emulador Android, `10.0.2.2` apunta al equipo anfitrión:

```powershell
flutter run --dart-define=YACHAI_API_MODE=edge --dart-define=YACHAI_EDGE_BASE_URL=http://10.0.2.2:8000
```

En un teléfono físico, reemplaza `10.0.2.2` por la IP local del equipo que
ejecuta `apps/edge-service`. Si el edge no está disponible, la sesión cambia a
mocks y muestra un aviso; el botón **Reconectar** vuelve a comprobarlo.

`flutter test` ejecuta las pruebas de contenido, navegación, contratos HTTP y
sesión de aprendizaje.

## Estructura

```text
assets/content/          worlds.json + world_previews.json
assets/images/           placeholders de los mundos y fases
assets/mascot/           Yachi
assets/fonts/            Quicksand 500/600/700, disponible offline
lib/src/app/             tema, router, navegación y shell
lib/src/core/audio/      grabación y punto de integración para TTS
lib/src/core/networking/ clientes mock y edge
lib/src/shared/          modelos, ContentRepository y ProgressController
lib/src/features/route/  selector, mapa 2.5D y niveles
lib/src/features/learning_session/ fase real, STT y evaluación
```

## Notas para el equipo

- **IDs de contenido**: se conserva el esquema de `.local/datasets.md`, con
  IDs globalmente únicos y `worlds.json` + `world_previews.json`.
- **Shell / navegación**: las rutas siguen centralizadas en
  `lib/src/app/router.dart`. La sesión real reemplaza únicamente la antigua
  fase mock y recibe los mismos `worldId`, `levelId` y `phaseId`.
- **Persistencia**: `ProgressController` mantiene su interfaz y recibe la fase
  completada después de una evaluación exitosa.
- **Gemma/STT**: `LearningSessionRouteScreen` transforma el contenido cargado
  por `ContentRepository` al contrato de `/transcribe` y `/evaluate`.
- **TTS**: `FeedbackSpeaker` es el punto preparado para que Paul conecte
  `/speak`; el feedback textual funciona aunque TTS no esté disponible.
- **Arte**: los PNG son placeholders de `tools/generate_placeholders.py`. El
  arte final puede reemplazarlos conservando las mismas rutas.
