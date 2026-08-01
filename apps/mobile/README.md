# YachAI móvil

La app inicia en modo mock para que el flujo de aprendizaje funcione sin el
servidor edge:

```powershell
flutter run
```

Para usar el edge real (con fallback automático a mocks si no responde):

```powershell
flutter run --dart-define=YACHAI_API_MODE=edge --dart-define=YACHAI_EDGE_BASE_URL=http://10.0.2.2:8000
```

`10.0.2.2` apunta al host desde el emulador Android. En un teléfono físico,
reemplázalo por la IP local del equipo que ejecuta el edge. Si el servidor
expone las rutas versionadas, incluye `/api/v1` al final de la URL base.
