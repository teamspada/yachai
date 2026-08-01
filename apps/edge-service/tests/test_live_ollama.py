import os

import pytest
from fastapi.testclient import TestClient

from app.clients.ollama_client import OllamaClient
from app.clients.stt_client import FakeSttClient
from app.config import Settings
from app.main import create_app
from tests.test_api import evaluation_payload


pytestmark = pytest.mark.skipif(
    os.getenv("RUN_LIVE_TESTS") != "1",
    reason="RUN_LIVE_TESTS=1 required for the local Ollama smoke test",
)


@pytest.mark.parametrize(
    ("student_answer", "expected_level"),
    [
        ("Nina encontró una pequeña semilla dorada.", "correct"),
        ("Nina encontró algo.", "partial"),
        ("Nina encontró un río.", "incorrect"),
    ],
)
def test_real_ollama_evaluates_three_cases(student_answer: str, expected_level: str) -> None:
    settings = Settings()
    app = create_app(
        settings,
        ollama_client=OllamaClient(settings),
        stt_client=FakeSttClient(),
    )

    with TestClient(app) as client:
        response = client.post(
            "/evaluate",
            json=evaluation_payload(student_answer),
        )

    assert response.status_code == 200, response.text
    body = response.json()
    assert body["comprehension_level"] == expected_level
    assert body["show_answer"] is False
    assert "reasoning" not in body
