from typing import Annotated

from pydantic import Field

from app.api.schemas.common import StrictModel


NonEmptyText = Annotated[str, Field(min_length=1)]


class SpeechRequest(StrictModel):
    text: NonEmptyText
    language: Annotated[str, Field(min_length=2, max_length=16)] = "es"
    voice: NonEmptyText = "yachi-es"
    speed: float = Field(default=1.0, ge=0.5, le=2.0)


class TtsStatusResponse(StrictModel):
    available: bool
    backend: str
    voice: str
