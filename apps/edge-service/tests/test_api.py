import json
import httpx
import pytest
from fastapi.testclient import TestClient

from app.api.schemas.evaluation import EvaluationRequest
from app.clients.ollama_client import FakeOllamaClient, OllamaClient
from app.clients.piper_client import FakePiperClient
from app.clients.stt_client import FakeSttClient, TranscriptionResult
from app.config import Settings
from app.errors import EdgeError
from app.main import create_app


def evaluation_payload(student_answer: str = "Nina encontró una semilla dorada.") -> dict:
    return {
        "session_id": "session-demo-001",
        "world_id": "bosque_magico",
        "level_id": "bosque_magico_nivel_01",
        "phase_id": "bosque_magico_nivel_01_fase_01",
        "grade": 4,
        "reading": "Una mañana, Nina encontró una pequeña semilla dorada entre las hojas.",
        "question": "¿Qué encontró Nina entre las hojas?",
        "expected_answer": "Encontró una pequeña semilla dorada.",
        "evaluation_criteria": [
            "Menciona que Nina encontró una semilla.",
            "La respuesta está respaldada por el párrafo.",
        ],
        "student_answer": student_answer,
        "attempt": 1,
    }


@pytest.mark.parametrize(
    ("level", "next_question", "phase_completed", "stars", "points"),
    [
        ("correct", None, True, 1, 10),
        ("partial", "¿Qué objeto encontró Nina?", False, 0, 0),
        ("incorrect", "¿Qué dice la lectura que encontró Nina?", False, 0, 0),
    ],
)
def test_evaluate_handles_three_comprehension_levels(
    level: str,
    next_question: str | None,
    phase_completed: bool,
    stars: int,
    points: int,
) -> None:
    model_content = json.dumps(
        {
            "comprehension_level": level,
            "evidence": "La respuesta se comparó con la lectura.",
            "feedback": "Gracias por responder.",
            "next_question": next_question,
            "show_answer": False,
        }
    )
    ollama = FakeOllamaClient(model_content)
    app = create_app(
        Settings(),
        ollama_client=ollama,
        stt_client=FakeSttClient(),
        tts_client=FakePiperClient(available=False),
    )

    with TestClient(app) as client:
        response = client.post("/evaluate", json=evaluation_payload())

    assert response.status_code == 200
    body = response.json()
    assert body["comprehension_level"] == level
    assert body["next_question"] == next_question
    assert body["show_answer"] is False
    assert body["progression"] == {
        "phase_completed": phase_completed,
        "can_advance": phase_completed,
    }
    assert body["reward"] == {
        "stars_awarded": stars,
        "points_awarded": points,
    }


def test_evaluation_prompt_contains_only_educational_inputs() -> None:
    ollama = FakeOllamaClient(
        json.dumps(
            {
                "comprehension_level": "correct",
                "evidence": "Mencionó la semilla.",
                "feedback": "¡Muy bien!",
                "next_question": None,
                "show_answer": False,
            }
        )
    )
    app = create_app(
        Settings(),
        ollama_client=ollama,
        stt_client=FakeSttClient(),
        tts_client=FakePiperClient(available=False),
    )

    with TestClient(app) as client:
        response = client.post("/evaluate", json=evaluation_payload())

    assert response.status_code == 200
    prompt = ollama.prompts[0]
    assert "reading" in prompt
    assert "student_answer" in prompt
    assert "session-demo-001" not in prompt
    assert "bosque_magico_nivel_01" not in prompt
    assert '"grade"' not in prompt
    assert '"attempt"' not in prompt


@pytest.mark.parametrize(
    "content",
    [
        "not json",
        json.dumps(
            {
                "comprehension_level": "correct",
                "evidence": "válida",
                "feedback": "válido",
                "next_question": None,
                "show_answer": True,
            }
        ),
        json.dumps(
            {
                "comprehension_level": "correct",
                "evidence": "válida",
                "feedback": "válido",
                "next_question": None,
                "show_answer": False,
                "reasoning": "no debe aparecer",
            }
        ),
    ],
)
def test_invalid_model_output_is_a_non_retryable_502(content: str) -> None:
    app = create_app(
        Settings(),
        ollama_client=FakeOllamaClient(content),
        stt_client=FakeSttClient(),
        tts_client=FakePiperClient(available=False),
    )

    with TestClient(app) as client:
        response = client.post("/evaluate", json=evaluation_payload())

    assert response.status_code == 502
    assert response.json()["error"]["code"] == "MODEL_INVALID_RESPONSE"
    assert response.json()["error"]["retryable"] is False
    assert response.json()["error"]["request_id"].startswith("request-")


@pytest.mark.parametrize(
    ("score", "level", "extra"),
    [
        ("Correcta", "correct", {}),
        ("Parcialmente Correcto", "partial", {"analysis": {"criteria_met": []}}),
        ("Incorrecto", "incorrect", {"criteria_met": []}),
    ],
)
def test_evaluate_normalizes_known_ollama_legacy_shape(
    score: str,
    level: str,
    extra: dict,
) -> None:
    content = json.dumps(
        {
            "score": score,
            "feedback": "La respuesta fue evaluada.",
            **extra,
        }
    )
    app = create_app(
        Settings(),
        ollama_client=FakeOllamaClient(content),
        stt_client=FakeSttClient(),
        tts_client=FakePiperClient(available=False),
    )

    with TestClient(app) as client:
        response = client.post("/evaluate", json=evaluation_payload())

    assert response.status_code == 200
    body = response.json()
    assert body["comprehension_level"] == level
    assert body["show_answer"] is False
    if level == "correct":
        assert body["next_question"] is None
    else:
        assert isinstance(body["next_question"], str)
    assert body["progression"] == {
        "phase_completed": level == "correct",
        "can_advance": level == "correct",
    }
    assert body["reward"] == {
        "stars_awarded": 1 if level == "correct" else 0,
        "points_awarded": 10 if level == "correct" else 0,
    }


def test_evaluate_adds_follow_up_when_model_omits_non_correct_guidance() -> None:
    content = json.dumps(
        {
            "comprehension_level": "incorrect",
            "evidence": "La respuesta no está respaldada por la lectura.",
            "feedback": "Revisa la lectura.",
            "next_question": None,
            "show_answer": False,
        }
    )
    app = create_app(
        Settings(),
        ollama_client=FakeOllamaClient(content),
        stt_client=FakeSttClient(),
        tts_client=FakePiperClient(available=False),
    )

    with TestClient(app) as client:
        response = client.post("/evaluate", json=evaluation_payload())

    assert response.status_code == 200
    assert response.json()["next_question"] == (
        "¿Qué detalle de la lectura te ayuda a responder la pregunta?"
    )


class ErrorOllamaClient:
    async def generate_evaluation(self, prompt: str, output_schema: dict) -> str:
        raise EdgeError(
            code="MODEL_TIMEOUT",
            message="La evaluación de Gemma excedió el tiempo permitido.",
            status_code=504,
            retryable=True,
        )

    async def check_available(self) -> bool:
        return False


def test_gemma_timeout_is_retryable() -> None:
    app = create_app(
        Settings(),
        ollama_client=ErrorOllamaClient(),
        stt_client=FakeSttClient(),
        tts_client=FakePiperClient(available=False),
    )

    with TestClient(app) as client:
        response = client.post("/evaluate", json=evaluation_payload())

    assert response.status_code == 504
    assert response.json()["error"] == {
        "code": "MODEL_TIMEOUT",
        "message": "La evaluación de Gemma excedió el tiempo permitido.",
        "retryable": True,
        "request_id": response.json()["error"]["request_id"],
        "details": None,
    }


def test_ollama_http_error_is_reported_as_unavailable() -> None:
    transport = httpx.MockTransport(lambda request: httpx.Response(404, request=request))
    client = OllamaClient(Settings(), transport=transport)

    with pytest.raises(EdgeError, match="Gemma no pudo procesar") as error:
        import asyncio

        asyncio.run(client.generate_evaluation("prompt", {}))

    assert error.value.code == "GEMMA_UNAVAILABLE"
    assert error.value.status_code == 503


def test_ollama_health_reports_missing_model() -> None:
    transport = httpx.MockTransport(
        lambda request: httpx.Response(
            200,
            request=request,
            json={"models": [{"name": "another-model"}]},
        )
    )
    client = OllamaClient(Settings(), transport=transport)

    import asyncio

    assert asyncio.run(client.check_available()) is False


def test_health_reports_capabilities_without_failing_globally() -> None:
    settings = Settings(ollama_model="gemma4:e2b")
    app = create_app(
        settings,
        ollama_client=FakeOllamaClient("{}", available=False),
        stt_client=FakeSttClient(available=False),
        tts_client=FakePiperClient(available=False),
    )

    with TestClient(app) as client:
        response = client.get("/health")

    assert response.status_code == 200
    assert response.json() == {
        "status": "ok",
        "service": "yachai-edge",
        "api_version": "v1",
        "capabilities": {
            "gemma": {"available": False, "model": "gemma4:e2b"},
            "stt": {
                "available": False,
                "backend": "faster-whisper",
                "language": "es",
            },
            "tts": {
                "available": False,
                "backend": "piper",
                "voice": "yachi-es",
            },
        },
    }


def test_transcribe_uses_temporary_file_and_returns_contract() -> None:
    stt = FakeSttClient(
        TranscriptionResult(
            text="Nina encontró una semilla.",
            language="es",
            backend="faster-whisper",
            model="small",
            duration_ms=1400,
        )
    )
    app = create_app(
        Settings(),
        ollama_client=FakeOllamaClient("{}"),
        stt_client=stt,
        tts_client=FakePiperClient(available=False),
    )

    with TestClient(app) as client:
        response = client.post(
            "/transcribe",
            files={"audio": ("answer.wav", b"fake wav bytes", "audio/wav")},
            data={"language": "es", "phase_id": "phase-1"},
        )

    assert response.status_code == 200
    assert response.json() == {
        "text": "Nina encontró una semilla.",
        "language": "es",
        "backend": "faster-whisper",
        "model": "small",
        "duration_ms": 1400,
    }
    assert stt.calls[0][1] == "es"
    assert not stt.calls[0][0].exists()


def test_transcribe_missing_audio_returns_400() -> None:
    app = create_app(Settings(), ollama_client=FakeOllamaClient("{}"), stt_client=FakeSttClient())

    with TestClient(app) as client:
        response = client.post("/transcribe", data={"language": "es"})

    assert response.status_code == 400
    assert response.json()["error"]["code"] == "INVALID_AUDIO"


def test_transcribe_rejects_audio_over_limit() -> None:
    settings = Settings(max_audio_bytes=4)
    app = create_app(settings, ollama_client=FakeOllamaClient("{}"), stt_client=FakeSttClient())

    with TestClient(app) as client:
        response = client.post(
            "/transcribe",
            files={"audio": ("answer.wav", b"12345", "audio/wav")},
        )

    assert response.status_code == 413
    assert response.json()["error"]["code"] == "AUDIO_TOO_LARGE"


def test_transcribe_rejects_empty_audio() -> None:
    app = create_app(Settings(), ollama_client=FakeOllamaClient("{}"), stt_client=FakeSttClient())

    with TestClient(app) as client:
        response = client.post(
            "/transcribe",
            files={"audio": ("answer.wav", b"", "audio/wav")},
        )

    assert response.status_code == 400
    assert response.json()["error"]["code"] == "INVALID_AUDIO"


def test_evaluate_validates_required_contract_fields() -> None:
    app = create_app(Settings(), ollama_client=FakeOllamaClient("{}"), stt_client=FakeSttClient())

    with TestClient(app) as client:
        response = client.post("/evaluate", json={"student_answer": "algo"})

    assert response.status_code == 422
    assert response.json()["error"]["code"] == "VALIDATION_ERROR"


def test_evaluation_request_defaults_grade_and_attempt() -> None:
    payload = evaluation_payload()
    payload.pop("grade")
    payload.pop("attempt")

    request = EvaluationRequest.model_validate(payload)

    assert request.grade == 4
    assert request.attempt == 1
