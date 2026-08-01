import asyncio
import importlib.util
import io
import threading
import wave
from dataclasses import dataclass

from app.config import Settings
from app.errors import EdgeError


@dataclass(frozen=True)
class SpeechResult:
    audio: bytes
    backend: str
    voice: str


class PiperClient:
    """Lazy, reusable adapter for the local Piper Python API."""

    def __init__(self, settings: Settings) -> None:
        self.settings = settings
        self._voice = None
        self._synthesis_lock = threading.Lock()

    def check_available(self) -> bool:
        model_path = self.settings.piper_model_path
        config_path = self.settings.resolved_piper_config_path
        return bool(
            importlib.util.find_spec("piper") is not None
            and model_path is not None
            and model_path.is_file()
            and config_path is not None
            and config_path.is_file()
        )

    async def synthesize(self, text: str, speed: float) -> SpeechResult:
        return await asyncio.to_thread(self._synthesize_sync, text, speed)

    def _load_voice(self):
        if self._voice is not None:
            return self._voice

        model_path = self.settings.piper_model_path
        config_path = self.settings.resolved_piper_config_path
        if model_path is None or config_path is None:
            raise self._unavailable("La voz local de Piper no está configurada.")
        if not model_path.is_file() or not config_path.is_file():
            raise self._unavailable("Los archivos de la voz local de Piper no están disponibles.")

        try:
            from piper import PiperVoice
        except ImportError as exc:
            raise self._unavailable("El backend Piper no está instalado.") from exc

        try:
            self._voice = PiperVoice.load(
                str(model_path),
                config_path=str(config_path),
                use_cuda=self.settings.piper_use_cuda,
            )
        except Exception as exc:  # load failures depend on ONNX and the target platform
            raise self._unavailable("La voz local de Piper no pudo cargarse.") from exc
        return self._voice

    def _synthesize_sync(self, text: str, speed: float) -> SpeechResult:
        try:
            from piper import SynthesisConfig
        except ImportError as exc:
            raise self._unavailable("El backend Piper no está instalado.") from exc

        with self._synthesis_lock:
            voice = self._load_voice()
            audio_buffer = io.BytesIO()
            try:
                synthesis_config = SynthesisConfig(length_scale=1.0 / speed)
                with wave.open(audio_buffer, "wb") as wav_file:
                    voice.synthesize_wav(text, wav_file, syn_config=synthesis_config)
                audio = audio_buffer.getvalue()
            except EdgeError:
                raise
            except Exception as exc:  # synthesis failures vary by Piper/ONNX backend
                raise self._unavailable("Piper no pudo sintetizar el texto solicitado.") from exc

        if not audio:
            raise self._unavailable("Piper devolvió un audio vacío.")
        return SpeechResult(
            audio=audio,
            backend=self.settings.tts_backend,
            voice=self.settings.tts_voice,
        )

    @staticmethod
    def _unavailable(message: str) -> EdgeError:
        return EdgeError(
            code="TTS_UNAVAILABLE",
            message=message,
            status_code=503,
            retryable=True,
        )


class FakePiperClient:
    """Test double that avoids loading Piper or a real voice model."""

    def __init__(self, audio: bytes = b"RIFFfake-wav", available: bool = True) -> None:
        self.audio = audio
        self.available = available
        self.calls: list[tuple[str, float]] = []

    def check_available(self) -> bool:
        return self.available

    async def synthesize(self, text: str, speed: float) -> SpeechResult:
        self.calls.append((text, speed))
        if not self.available:
            raise PiperClient._unavailable("La voz local de Piper no está disponible.")
        return SpeechResult(audio=self.audio, backend="piper", voice="yachi-es")
