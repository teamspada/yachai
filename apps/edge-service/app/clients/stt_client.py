import asyncio
import importlib.util
from dataclasses import dataclass
from pathlib import Path

from app.config import Settings
from app.errors import EdgeError


@dataclass(frozen=True)
class TranscriptionResult:
    text: str
    language: str
    backend: str
    model: str
    duration_ms: int


class FasterWhisperClient:
    def __init__(self, settings: Settings) -> None:
        self.settings = settings
        self._model = None

    def check_available(self) -> bool:
        return importlib.util.find_spec("faster_whisper") is not None

    async def transcribe(self, audio_path: Path, language: str) -> TranscriptionResult:
        return await asyncio.to_thread(self._transcribe_sync, audio_path, language)

    def _load_model(self):
        if self._model is not None:
            return self._model
        try:
            from faster_whisper import WhisperModel
        except ImportError as exc:
            raise EdgeError(
                code="STT_UNAVAILABLE",
                message="El backend faster-whisper no está instalado.",
                status_code=503,
                retryable=True,
            ) from exc

        try:
            self._model = WhisperModel(
                self.settings.stt_model,
                device=self.settings.stt_device,
                compute_type=self.settings.stt_compute_type,
            )
        except Exception as exc:  # model loading errors vary by platform/backend
            raise EdgeError(
                code="STT_UNAVAILABLE",
                message="El modelo local de STT no está disponible.",
                status_code=503,
                retryable=True,
            ) from exc
        return self._model

    def _transcribe_sync(self, audio_path: Path, language: str) -> TranscriptionResult:
        model = self._load_model()
        try:
            segments, info = model.transcribe(
                str(audio_path),
                language=language,
                vad_filter=True,
            )
            text_parts: list[str] = []
            last_end = 0.0
            for segment in segments:
                text_parts.append(segment.text.strip())
                last_end = max(last_end, float(getattr(segment, "end", 0.0)))
            text = " ".join(part for part in text_parts if part).strip()
            duration_seconds = float(getattr(info, "duration", last_end) or last_end)
        except EdgeError:
            raise
        except Exception as exc:
            raise EdgeError(
                code="INVALID_AUDIO",
                message="No se pudo procesar el archivo de audio.",
                status_code=400,
                retryable=False,
            ) from exc

        if not text:
            raise EdgeError(
                code="INVALID_AUDIO",
                message="No se detectó una respuesta hablada en el audio.",
                status_code=400,
                retryable=False,
            )

        return TranscriptionResult(
            text=text,
            language=language,
            backend=self.settings.stt_backend,
            model=self.settings.stt_model,
            duration_ms=max(0, round(duration_seconds * 1000)),
        )


class FakeSttClient:
    def __init__(self, result: TranscriptionResult | None = None, available: bool = True) -> None:
        self.result = result or TranscriptionResult(
            text="Respuesta de prueba.",
            language="es",
            backend="fake",
            model="fake",
            duration_ms=1000,
        )
        self.available = available
        self.calls: list[tuple[Path, str]] = []

    def check_available(self) -> bool:
        return self.available

    async def transcribe(self, audio_path: Path, language: str) -> TranscriptionResult:
        self.calls.append((audio_path, language))
        return self.result

