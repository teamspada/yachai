from pydantic import Field

from app.api.schemas.common import StrictModel


class GemmaCapability(StrictModel):
    available: bool
    model: str


class SttCapability(StrictModel):
    available: bool
    backend: str
    language: str


class TtsCapability(StrictModel):
    available: bool
    backend: str
    voice: str


class HealthCapabilities(StrictModel):
    gemma: GemmaCapability
    stt: SttCapability
    tts: TtsCapability


class HealthResponse(StrictModel):
    status: str = Field(pattern="^ok$")
    service: str
    api_version: str
    capabilities: HealthCapabilities

