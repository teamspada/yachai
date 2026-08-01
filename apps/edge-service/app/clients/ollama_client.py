from typing import Any

import httpx

from app.config import Settings
from app.errors import EdgeError


class OllamaClient:
    def __init__(
        self,
        settings: Settings,
        transport: httpx.AsyncBaseTransport | None = None,
    ) -> None:
        self.settings = settings
        self.transport = transport

    async def generate_evaluation(self, prompt: str, output_schema: dict[str, Any]) -> str:
        payload = {
            "model": self.settings.ollama_model,
            "messages": [
                {"role": "system", "content": self._system_prompt},
                {"role": "user", "content": prompt},
            ],
            "stream": False,
            "think": False,
            "format": output_schema,
            "options": {
                "temperature": self.settings.ollama_temperature,
                "num_predict": self.settings.ollama_num_predict,
            },
        }
        url = f"{self.settings.normalized_ollama_base_url}/api/chat"
        try:
            async with httpx.AsyncClient(
                timeout=self.settings.ollama_timeout_seconds,
                transport=self.transport,
            ) as client:
                response = await client.post(url, json=payload)
        except httpx.TimeoutException as exc:
            raise EdgeError(
                code="MODEL_TIMEOUT",
                message="La evaluación de Gemma excedió el tiempo permitido.",
                status_code=504,
                retryable=True,
            ) from exc
        except httpx.HTTPError as exc:
            raise EdgeError(
                code="GEMMA_UNAVAILABLE",
                message="Gemma no está disponible en el servidor edge.",
                status_code=503,
                retryable=True,
            ) from exc

        if response.status_code >= 400:
            raise EdgeError(
                code="GEMMA_UNAVAILABLE",
                message="Gemma no pudo procesar la evaluación.",
                status_code=503,
                retryable=True,
            )

        try:
            body = response.json()
            content = body["message"]["content"]
        except (ValueError, KeyError, TypeError) as exc:
            raise EdgeError(
                code="MODEL_INVALID_RESPONSE",
                message="Gemma devolvió una respuesta con formato inválido.",
                status_code=502,
                retryable=False,
            ) from exc

        if not isinstance(content, str) or not content.strip():
            raise EdgeError(
                code="MODEL_INVALID_RESPONSE",
                message="Gemma devolvió una respuesta vacía.",
                status_code=502,
                retryable=False,
            )
        return content

    async def check_available(self) -> bool:
        url = f"{self.settings.normalized_ollama_base_url}/api/tags"
        try:
            async with httpx.AsyncClient(
                timeout=self.settings.ollama_health_timeout_seconds,
                transport=self.transport,
            ) as client:
                response = await client.get(url)
            if response.status_code >= 400:
                return False
            models = response.json().get("models", [])
            return any(
                isinstance(model, dict)
                and model.get("name") == self.settings.ollama_model
                for model in models
            )
        except (httpx.HTTPError, ValueError, TypeError):
            return False

    @property
    def _system_prompt(self) -> str:
        from app.prompts.evaluation_prompt import SYSTEM_PROMPT

        return SYSTEM_PROMPT


class FakeOllamaClient:
    """Small test double with the same async interface as OllamaClient."""

    def __init__(self, content: str, available: bool = True) -> None:
        self.content = content
        self.available = available
        self.prompts: list[str] = []

    async def generate_evaluation(self, prompt: str, output_schema: dict[str, Any]) -> str:
        self.prompts.append(prompt)
        return self.content

    async def check_available(self) -> bool:
        return self.available
