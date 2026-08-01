import os
import tempfile
from pathlib import Path

from fastapi import UploadFile

from app.api.schemas.transcription import TranscriptionResponse
from app.config import Settings
from app.errors import EdgeError


class TranscriptionService:
    def __init__(self, stt_client, settings: Settings) -> None:
        self.stt_client = stt_client
        self.settings = settings

    async def transcribe(
        self,
        audio: UploadFile | None,
        language: str,
        phase_id: str | None = None,
    ) -> TranscriptionResponse:
        del phase_id  # Reserved metadata; it is not sent to STT.
        if audio is None:
            raise EdgeError(
                code="INVALID_AUDIO",
                message="Debe enviarse un archivo de audio.",
                status_code=400,
                retryable=False,
            )
        if not language or len(language) > 16:
            raise EdgeError(
                code="INVALID_REQUEST",
                message="El idioma de transcripción no es válido.",
                status_code=400,
                retryable=False,
            )
        if audio.content_type and not (
            audio.content_type.startswith("audio/")
            or audio.content_type == "application/octet-stream"
        ):
            raise EdgeError(
                code="INVALID_AUDIO",
                message="El archivo enviado no parece ser audio compatible.",
                status_code=400,
                retryable=False,
            )

        data = await audio.read(self.settings.max_audio_bytes + 1)
        if len(data) > self.settings.max_audio_bytes:
            raise EdgeError(
                code="AUDIO_TOO_LARGE",
                message="El audio supera el límite de 15 MB.",
                status_code=413,
                retryable=False,
            )
        if not data:
            raise EdgeError(
                code="INVALID_AUDIO",
                message="El archivo de audio está vacío.",
                status_code=400,
                retryable=False,
            )

        suffix = Path(audio.filename or "audio").suffix[:10] or ".audio"
        temporary_path: str | None = None
        try:
            with tempfile.NamedTemporaryFile(suffix=suffix, delete=False) as temporary_file:
                temporary_file.write(data)
                temporary_path = temporary_file.name
            result = await self.stt_client.transcribe(Path(temporary_path), language)
        finally:
            if temporary_path:
                try:
                    os.unlink(temporary_path)
                except FileNotFoundError:
                    pass

        return TranscriptionResponse(
            text=result.text,
            language=result.language,
            backend=result.backend,
            model=result.model,
            duration_ms=result.duration_ms,
        )

