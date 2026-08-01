from fastapi.testclient import TestClient

from app.clients.ollama_client import FakeOllamaClient
from app.clients.piper_client import FakePiperClient
from app.clients.stt_client import FakeSttClient
from app.config import Settings
from app.main import create_app


def _app():
    return create_app(
        Settings(),
        ollama_client=FakeOllamaClient("{}", available=True),
        stt_client=FakeSttClient(available=False),
        tts_client=FakePiperClient(available=False),
    )


def test_setup_page_uses_request_host_and_shows_capabilities() -> None:
    with TestClient(_app()) as client:
        response = client.get(
            "/setup",
            headers={"host": "192.168.1.50:8000"},
        )

    assert response.status_code == 200
    assert response.headers["content-type"].startswith("text/html")
    assert 'data-edge-url="http://192.168.1.50:8000"' in response.text
    assert "http://192.168.1.50:8000" in response.text
    assert "<svg" in response.text
    assert "Gemma" in response.text
    assert "Disponible" in response.text
    assert "STT" in response.text
    assert "No disponible" in response.text


def test_setup_qr_endpoint_returns_svg_for_the_request_host() -> None:
    with TestClient(_app()) as client:
        response = client.get(
            "/setup/qr.svg",
            headers={"host": "192.168.1.50:8000"},
        )

    assert response.status_code == 200
    assert response.headers["content-type"].startswith("image/svg+xml")
    assert response.text.startswith("<?xml") or response.text.startswith("<svg")
