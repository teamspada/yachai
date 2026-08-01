from functools import lru_cache

from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Runtime configuration loaded from environment variables."""

    app_name: str = "yachai-edge"
    api_version: str = "v1"

    ollama_base_url: str = "http://localhost:11434"
    ollama_model: str = "gemma4:e2b"
    ollama_timeout_seconds: float = Field(default=120.0, gt=0)
    ollama_health_timeout_seconds: float = Field(default=2.0, gt=0)
    ollama_temperature: float = Field(default=0.1, ge=0, le=2)
    ollama_num_predict: int = Field(default=256, gt=0, le=2048)

    stt_backend: str = "faster-whisper"
    stt_model: str = "small"
    stt_language: str = "es"
    stt_device: str = "auto"
    stt_compute_type: str = "int8"
    max_audio_bytes: int = Field(default=15 * 1024 * 1024, gt=0)

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    @property
    def normalized_ollama_base_url(self) -> str:
        return self.ollama_base_url.rstrip("/")


@lru_cache
def get_settings() -> Settings:
    return Settings()

