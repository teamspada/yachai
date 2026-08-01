from typing import Annotated

from pydantic import Field

from app.api.schemas.common import StrictModel


class TranscriptionResponse(StrictModel):
    text: Annotated[str, Field(min_length=1)]
    language: Annotated[str, Field(min_length=2, max_length=16)]
    backend: Annotated[str, Field(min_length=1)]
    model: Annotated[str, Field(min_length=1)]
    duration_ms: int = Field(ge=0)
