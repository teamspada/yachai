# YachAI Edge Service

Servidor local FastAPI para YachAI. Expone la evaluación de comprensión con
Gemma mediante Ollama y la transcripción local mediante faster-whisper.

## Requisitos

- macOS/Linux con Python 3.12.
- Ollama instalado.
- Modelo local `gemma4:e2b` descargado para usar `/evaluate`.
- FFmpeg disponible para los formatos de audio que procese faster-whisper.

El servicio no descarga modelos al repositorio y no conserva los audios
recibidos después de procesarlos.

## Instalación

Desde `apps/edge-service`:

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

