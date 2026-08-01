from fastapi import APIRouter, Request

from app.api.schemas.health import (
    GemmaCapability,
    HealthCapabilities,
    HealthResponse,
    SttCapability,
    TtsCapability,
)

router = APIRouter(tags=["health"])


@router.get("/health", response_model=HealthResponse)
async def health(request: Request) -> HealthResponse:
    settings = request.app.state.settings
    ollama_client = request.app.state.ollama_client
    stt_client = request.app.state.stt_client
    tts_client = request.app.state.tts_client
    return HealthResponse(
        status="ok",
        service=settings.app_name,
        api_version=settings.api_version,
        capabilities=HealthCapabilities(
            gemma=GemmaCapability(
                available=await ollama_client.check_available(),
                model=settings.ollama_model,
            ),
            stt=SttCapability(
                available=stt_client.check_available(),
                backend=settings.stt_backend,
                language=settings.stt_language,
            ),
            tts=TtsCapability(
                available=tts_client.check_available(),
                backend=settings.tts_backend,
                voice=settings.tts_voice,
            ),
        ),
    )

