from app.api.schemas.speech import SpeechRequest
from app.config import Settings
from app.errors import EdgeError


class TtsService:
    def __init__(self, tts_client, settings: Settings) -> None:
        self.tts_client = tts_client
        self.settings = settings

    async def synthesize(self, request: SpeechRequest) -> bytes:
        if len(request.text) > self.settings.tts_max_text_chars:
            raise EdgeError(
                code="INVALID_REQUEST",
                message=(
                    "El texto supera el límite de "
                    f"{self.settings.tts_max_text_chars} caracteres."
                ),
                status_code=400,
                retryable=False,
            )
        if request.language != self.settings.tts_language:
            raise EdgeError(
                code="INVALID_REQUEST",
                message="El idioma solicitado no está disponible para la voz configurada.",
                status_code=400,
                retryable=False,
            )
        if request.voice != self.settings.tts_voice:
            raise EdgeError(
                code="INVALID_REQUEST",
                message="La voz solicitada no está configurada en el servidor edge.",
                status_code=400,
                retryable=False,
            )

        result = await self.tts_client.synthesize(request.text, request.speed)
        return result.audio
