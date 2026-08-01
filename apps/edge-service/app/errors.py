from dataclasses import dataclass
from typing import Any


@dataclass
class EdgeError(Exception):
    code: str
    message: str
    status_code: int
    retryable: bool = False
    details: Any | None = None

    def __str__(self) -> str:
        return self.message

