import logging
from uuid import uuid4

from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from starlette.exceptions import HTTPException as StarletteHTTPException

from app.api.routes import evaluation, health, setup, speech, transcription
from app.api.schemas.common import ErrorBody, ErrorResponse
from app.clients.ollama_client import OllamaClient
from app.clients.piper_client import PiperClient
from app.clients.stt_client import FasterWhisperClient
from app.config import Settings, get_settings
from app.errors import EdgeError
from app.services.evaluation_service import EvaluationService
from app.services.transcription_service import TranscriptionService
from app.services.tts_service import TtsService

logger = logging.getLogger(__name__)


def create_app(
    settings: Settings | None = None,
    ollama_client=None,
    stt_client=None,
    tts_client=None,
) -> FastAPI:
    runtime_settings = settings or get_settings()
    runtime_ollama = ollama_client or OllamaClient(runtime_settings)
    runtime_stt = stt_client or FasterWhisperClient(runtime_settings)
    runtime_tts = tts_client or PiperClient(runtime_settings)

    app = FastAPI(
        title="YachAI Edge API",
        description="API local para evaluación, transcripción y síntesis de voz.",
        version=runtime_settings.api_version,
        responses={400: {"model": ErrorResponse}, 422: {"model": ErrorResponse}},
    )
    app.state.settings = runtime_settings
    app.state.ollama_client = runtime_ollama
    app.state.stt_client = runtime_stt
    app.state.tts_client = runtime_tts
    app.state.evaluation_service = EvaluationService(runtime_ollama, runtime_settings)
    app.state.transcription_service = TranscriptionService(runtime_stt, runtime_settings)
    app.state.tts_service = TtsService(runtime_tts, runtime_settings)

    app.include_router(health.router)
    app.include_router(setup.router)
    app.include_router(evaluation.router)
    app.include_router(transcription.router)
    app.include_router(speech.router)

    @app.exception_handler(EdgeError)
    async def edge_error_handler(request: Request, exc: EdgeError) -> JSONResponse:
        return _error_response(request, exc.status_code, exc.code, exc.message, exc.retryable)

    @app.exception_handler(RequestValidationError)
    async def validation_error_handler(
        request: Request,
        exc: RequestValidationError,
    ) -> JSONResponse:
        return _error_response(
            request,
            status_code=422,
            code="VALIDATION_ERROR",
            message="La solicitud no cumple el contrato de la API.",
            retryable=False,
            details=exc.errors(),
        )

    @app.exception_handler(StarletteHTTPException)
    async def http_error_handler(
        request: Request,
        exc: StarletteHTTPException,
    ) -> JSONResponse:
        return _error_response(
            request,
            status_code=exc.status_code,
            code="INVALID_REQUEST",
            message="La ruta o el método HTTP no son válidos.",
            retryable=False,
        )

    @app.exception_handler(Exception)
    async def unexpected_error_handler(request: Request, exc: Exception) -> JSONResponse:
        logger.exception("Unexpected edge service error: %s", type(exc).__name__)
        return _error_response(
            request,
            status_code=500,
            code="INTERNAL_ERROR",
            message="Ocurrió un error inesperado en el servidor edge.",
            retryable=False,
        )

    return app


def _error_response(
    request: Request,
    status_code: int,
    code: str,
    message: str,
    retryable: bool,
    details=None,
) -> JSONResponse:
    request_id = request.headers.get("x-request-id") or f"request-{uuid4()}"
    body = ErrorResponse(
        error=ErrorBody(
            code=code,
            message=message,
            retryable=retryable,
            request_id=request_id,
            details=details,
        )
    )
    return JSONResponse(status_code=status_code, content=body.model_dump())


app = create_app()
