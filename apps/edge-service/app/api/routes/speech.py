from fastapi import APIRouter, Request, Response

from app.api.schemas.speech import SpeechRequest, TtsStatusResponse


router = APIRouter(tags=["speech"])


@router.post(
    "/speak",
    response_class=Response,
    responses={200: {"content": {"audio/wav": {}}}},
)
async def speak(request: Request, payload: SpeechRequest) -> Response:
    audio = await request.app.state.tts_service.synthesize(payload)
    settings = request.app.state.settings
    return Response(
        content=audio,
        media_type="audio/wav",
        headers={
            "X-TTS-Backend": settings.tts_backend,
            "X-TTS-Voice": settings.tts_voice,
        },
    )


@router.get("/tts/status", response_model=TtsStatusResponse)
async def tts_status(request: Request) -> TtsStatusResponse:
    settings = request.app.state.settings
    return TtsStatusResponse(
        available=request.app.state.tts_client.check_available(),
        backend=settings.tts_backend,
        voice=settings.tts_voice,
    )
