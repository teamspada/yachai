from fastapi import APIRouter, File, Form, Request, UploadFile

from app.api.schemas.transcription import TranscriptionResponse

router = APIRouter(tags=["transcription"])


@router.post("/transcribe", response_model=TranscriptionResponse)
async def transcribe(
    request: Request,
    audio: UploadFile | None = File(default=None),
    language: str = Form(default="es"),
    phase_id: str | None = Form(default=None),
) -> TranscriptionResponse:
    return await request.app.state.transcription_service.transcribe(
        audio=audio,
        language=language,
        phase_id=phase_id,
    )

