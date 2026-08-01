# YachAI — app móvil

App Flutter de comprensión lectora para niños (7–11). Contiene el flujo
completo de la Ruta: selector de mundo → mapa 2.5D → nivel → fase con
grabación, STT, evaluación y fallback a mocks.

## Correr con el edge

En un emulador Android, `10.0.2.2` apunta al equipo anfitrión. El modo edge
es el comportamiento predeterminado de la aplicación:

```bash
flutter pub get
flutter run
```

También puedes indicarlo explícitamente:

```bash
flutter run --dart-define=YACHAI_API_MODE=edge --dart-define=YACHAI_EDGE_BASE_URL=http://10.0.2.2:8000
```

En un teléfono físico, reemplaza `10.0.2.2` por la IP local del equipo que
ejecuta `apps/edge-service`. Si el edge no está disponible, la sesión cambia a
mocks y muestra un aviso; el botón **Reconectar** vuelve a comprobarlo.

## Empaquetar el APK para una demo

El APK puede incluir una dirección edge inicial. Esa dirección se usa
automáticamente al abrir una fase:

```bash
flutter build apk --release \
  --dart-define=YACHAI_API_MODE=edge \
  --dart-define=YACHAI_EDGE_BASE_URL=http://192.168.1.50:8000
```

La persona que prepara la demo puede cambiarla sin recompilar desde **Perfil →
Configurar servidor local**. Puede escribir la URL o escanear un QR cuyo
contenido sea, por ejemplo, `http://192.168.1.50:8000`. La app prueba `/health`
antes de guardar la dirección y la conserva localmente. También permite
restaurar la dirección incluida en el APK.

El teléfono y el equipo del edge deben estar en la misma red Wi-Fi. El edge
debe escuchar fuera de `localhost`:

```bash
uvicorn app.main:app --host 0.0.0.0 --port 8000
```

Para ejecutar la app deliberadamente sin el servidor local:

```bash
flutter run --dart-define=YACHAI_API_MODE=mock
```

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
- **TTS**: Android e iOS usan primero la voz nativa del dispositivo. La app
  prioriza una voz local `es-PE`, luego `es-MX`, `es-ES` y finalmente cualquier
  variante de español. En Android se ignoran las voces que requieren conexión.
  Si la voz nativa falla y la app está en modo edge, `FeedbackSpeaker` llama a
  `/speak` y reproduce el WAV de Piper. El feedback textual permanece visible
  aunque ambos sintetizadores fallen.
- **Voces Android**: para usar TTS completamente offline, instala una voz en
  español desde **Ajustes → Accesibilidad → Texto a voz → Instalar datos de
  voz**. La ubicación exacta puede variar según el fabricante.
- **Arte**: los PNG son placeholders de `tools/generate_placeholders.py`. El
  arte final puede reemplazarlos conservando las mismas rutas.
