# YachAI Edge Service

Servidor local FastAPI para YachAI. Expone la evaluación de comprensión con
Gemma mediante Ollama, transcripción con faster-whisper y síntesis local con
Piper.

## Requisitos

- Windows, macOS o Linux con Python 3.12 o 3.13.
- Ollama instalado.
- Modelo local `gemma4:e2b` descargado para usar `/evaluate`.
- FFmpeg disponible para los formatos de audio que procese faster-whisper.
- Una voz de Piper compatible para usar `/speak`.

El servicio no descarga modelos al repositorio y no conserva los audios
recibidos después de procesarlos.

## Instalación

Desde `apps/edge-service` en macOS o Linux:

```bash
pyenv local 3.12.0
python -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
cp .env.example .env
```

Si no usas pyenv, selecciona cualquier Python 3.12 disponible antes de crear
`.venv`.

En Windows PowerShell:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
Copy-Item .env.example .env
```

## Gemma local

En otra terminal:

```bash
ollama serve
ollama pull gemma4:e2b
```

Comprueba que el modelo está instalado:

```bash
ollama list
```

## Ejecutar la API

```bash
source .venv/bin/activate
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

Documentación automática:

- `http://localhost:8000/docs`
- `http://localhost:8000/openapi.json`

## QR para conectar el APK

Abre `/setup` desde la IP local del equipo que ejecuta el edge, no desde
`localhost`:

```text
http://192.168.1.50:8000/setup
```

La página muestra un QR con `http://192.168.1.50:8000`, la URL que debe usar el
APK y el estado de Gemma, STT y TTS. Desde el APK entra a **Perfil → Configurar
servidor local → Escanear QR del servidor**. También está disponible el SVG
directo en `/setup/qr.svg`.

El QR se genera localmente dentro del edge; no se envía la dirección a ningún
servicio externo.

## Piper local

Piper y la voz se instalan fuera del repositorio. Desde el entorno virtual:

```bash
python -m pip install "piper-tts>=1.6,<2"
python -m piper.download_voices --data-dir local-models/piper es_MX-ald-medium
```

La descarga crea el modelo `.onnx` y su configuración `.onnx.json`. El paquete
actual de Piper se distribuye bajo GPL-3.0. Revisa además el `MODEL_CARD` antes
de distribuir una voz, porque cada modelo puede tener una licencia diferente.
La compatibilidad de estas licencias con la licencia final de YachAI debe
validarse antes de publicar la entrega.

Configura `.env` con la ruta del modelo:

```dotenv
TTS_BACKEND=piper
TTS_VOICE=yachi-es
TTS_LANGUAGE=es
TTS_MAX_TEXT_CHARS=1000
PIPER_MODEL_PATH=local-models/piper/es_MX-ald-medium.onnx
PIPER_USE_CUDA=false
```

El modelo se carga de forma diferida la primera vez que se solicita audio y se
reutiliza durante la vida del proceso. Los modelos y audios generados no se
versionan.

## Probar `/health`

```bash
curl http://localhost:8000/health
```

La respuesta es `200` aunque una capacidad local no esté disponible. La
capacidad concreta aparecerá con `available: false`.

## Probar `/evaluate`

```bash
curl -X POST http://localhost:8000/evaluate \
  -H 'Content-Type: application/json' \
  -d '{
    "session_id": "session-demo-001",
    "world_id": "bosque_magico",
    "level_id": "bosque_magico_nivel_01",
    "phase_id": "bosque_magico_nivel_01_fase_01",
    "grade": 4,
    "reading": "Una mañana, Nina encontró una pequeña semilla dorada entre las hojas.",
    "question": "¿Qué encontró Nina entre las hojas?",
    "expected_answer": "Encontró una pequeña semilla dorada.",
    "evaluation_criteria": [
      "Menciona que Nina encontró una semilla.",
      "La respuesta está respaldada por el párrafo."
    ],
    "student_answer": "Nina encontró una semilla dorada.",
    "attempt": 1
  }'
```

Gemma solo recibe los cinco campos educativos. Los identificadores, grado e
intento se conservan en la respuesta, pero no entran en el prompt.

## Probar `/transcribe`

```bash
curl -X POST http://localhost:8000/transcribe \
  -F 'audio=@/ruta/a/respuesta.wav;type=audio/wav' \
  -F 'language=es' \
  -F 'phase_id=bosque_magico_nivel_01_fase_01'
```

La primera transcripción puede descargar/cargar el modelo `small` de
faster-whisper. En ejecución real el archivo se escribe solo en un temporal y
se elimina al terminar.

## Probar `/speak`

```bash
curl -X POST http://localhost:8000/speak \
  -H 'Content-Type: application/json' \
  -d '{
    "text": "¡Muy bien! Entendiste la idea principal.",
    "language": "es",
    "voice": "yachi-es",
    "speed": 1.0
  }' \
  --output feedback.wav
```

La respuesta exitosa usa `Content-Type: audio/wav`. Consulta la disponibilidad
de la voz con:

```bash
curl http://localhost:8000/tts/status
```

## Pruebas

```bash
source .venv/bin/activate
pytest -q
```

Las pruebas por defecto no requieren Ollama ni descargar faster-whisper.

Para ejecutar el smoke test opcional contra un Ollama real:

```bash
RUN_LIVE_TESTS=1 pytest -q tests/test_live_ollama.py
```
