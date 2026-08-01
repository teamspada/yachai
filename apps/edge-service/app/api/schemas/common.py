from typing import Any

from pydantic import BaseModel, ConfigDict


class StrictModel(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)


class ErrorBody(StrictModel):
    code: str
    message: str
    retryable: bool
    request_id: str
    details: Any | None = None


class ErrorResponse(StrictModel):
    error: ErrorBody

