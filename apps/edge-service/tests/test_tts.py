from fastapi import FastAPI
from fastapi.testclient import TestClient

from app.clients.ollama_client import FakeOllamaClient
from app.clients.piper_client import FakePiperClient, PiperClient
from app.clients.stt_client import FakeSttClient
from app.config import Settings
from app.main import create_app


def create_test_app(
    settings: Settings | None = None,
    tts_client: FakePiperClient | None = None,
) -> FastAPI:
    return create_app(
        settings or Settings(),
        ollama_client=FakeOllamaClient("{}"),
        stt_client=FakeSttClient(),
        tts_client=tts_client or FakePiperClient(),
    )


def test_speak_returns_wav_contract() -> None:
    tts = FakePiperClient(audio=b"RIFF-test-audio")
    app = create_test_app(tts_client=tts)

    with TestClient(app) as client:
        response = client.post(
            "/speak",
            json={
                "text": "¡Muy bien! Entendiste la idea principal.",
                "language": "es",
                "voice": "yachi-es",
                "speed": 1.25,
            },
        )

    assert response.status_code == 200
    assert response.headers["content-type"] == "audio/wav"
    assert response.headers["x-tts-backend"] == "piper"
    assert response.headers["x-tts-voice"] == "yachi-es"
    assert response.content == b"RIFF-test-audio"
    assert tts.calls == [("¡Muy bien! Entendiste la idea principal.", 1.25)]


def test_speak_rejects_text_over_configured_limit() -> None:
    app = create_test_app(settings=Settings(tts_max_text_chars=5))

    with TestClient(app) as client:
        response = client.post("/speak", json={"text": "Demasiado texto"})

    assert response.status_code == 400
    assert response.json()["error"]["code"] == "INVALID_REQUEST"


def test_speak_rejects_unknown_language_and_voice() -> None:
    app = create_test_app()

    with TestClient(app) as client:
        language_response = client.post(
            "/speak",
            json={"text": "Hello", "language": "en"},
        )
        voice_response = client.post(
            "/speak",
            json={"text": "Hola", "voice": "otra-voz"},
        )

    assert language_response.status_code == 400
    assert language_response.json()["error"]["code"] == "INVALID_REQUEST"
    assert voice_response.status_code == 400
    assert voice_response.json()["error"]["code"] == "INVALID_REQUEST"


def test_speak_validates_request_schema() -> None:
    app = create_test_app()

    with TestClient(app) as client:
        empty_response = client.post("/speak", json={"text": ""})
        speed_response = client.post("/speak", json={"text": "Hola", "speed": 3})

    assert empty_response.status_code == 422
    assert empty_response.json()["error"]["code"] == "VALIDATION_ERROR"
    assert speed_response.status_code == 422
    assert speed_response.json()["error"]["code"] == "VALIDATION_ERROR"


def test_tts_status_and_health_report_configured_client() -> None:
    app = create_test_app(tts_client=FakePiperClient(available=True))

    with TestClient(app) as client:
        status_response = client.get("/tts/status")
        health_response = client.get("/health")

    assert status_response.status_code == 200
    assert status_response.json() == {
        "available": True,
        "backend": "piper",
        "voice": "yachi-es",
    }
    assert health_response.status_code == 200
    assert health_response.json()["capabilities"]["tts"] == {
        "available": True,
        "backend": "piper",
        "voice": "yachi-es",
    }


def test_unavailable_piper_returns_retryable_503() -> None:
    app = create_test_app(tts_client=FakePiperClient(available=False))

    with TestClient(app) as client:
        response = client.post("/speak", json={"text": "Hola"})

    assert response.status_code == 503
    assert response.json()["error"]["code"] == "TTS_UNAVAILABLE"
    assert response.json()["error"]["retryable"] is True


def test_piper_availability_requires_model_and_config_files(tmp_path) -> None:
    model_path = tmp_path / "voice.onnx"
    settings = Settings(piper_model_path=model_path)
    client = PiperClient(settings)

    assert client.check_available() is False

    model_path.write_bytes(b"model-placeholder")
    assert client.check_available() is False

    config_path = settings.resolved_piper_config_path
    assert config_path is not None
    config_path.write_text("{}", encoding="utf-8")
    assert client.check_available() is True
