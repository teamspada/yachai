from html import escape
from io import BytesIO

import qrcode
from fastapi import APIRouter, Request
from fastapi.responses import HTMLResponse, Response
from qrcode.image.svg import SvgPathImage


router = APIRouter(tags=["setup"])


@router.get("/setup", response_class=HTMLResponse, include_in_schema=False)
async def setup_page(request: Request) -> HTMLResponse:
    base_url = _base_url(request)
    capabilities = await _capabilities(request)
    return HTMLResponse(
        content=_render_setup_page(
            base_url=base_url,
            qr_svg=_qr_svg(base_url),
            capabilities=capabilities,
        )
    )


@router.get("/setup/qr.svg", response_class=Response, include_in_schema=False)
async def setup_qr(request: Request) -> Response:
    base_url = _base_url(request)
    return Response(content=_qr_svg(base_url), media_type="image/svg+xml")


def _base_url(request: Request) -> str:
    host = request.headers.get("host") or request.url.netloc
    return f"{request.url.scheme}://{host}".rstrip("/")


async def _capabilities(request: Request) -> dict[str, bool]:
    try:
        gemma_available = await request.app.state.ollama_client.check_available()
    except Exception:
        gemma_available = False

    try:
        stt_available = request.app.state.stt_client.check_available()
    except Exception:
        stt_available = False

    try:
        tts_available = request.app.state.tts_client.check_available()
    except Exception:
        tts_available = False

    return {
        "Gemma": gemma_available,
        "STT": stt_available,
        "TTS": tts_available,
    }


def _qr_svg(value: str) -> str:
    qr = qrcode.QRCode(
        error_correction=qrcode.constants.ERROR_CORRECT_M,
        box_size=8,
        border=4,
    )
    qr.add_data(value)
    qr.make(fit=True)
    image = qr.make_image(image_factory=SvgPathImage)
    buffer = BytesIO()
    image.save(buffer)
    return buffer.getvalue().decode("utf-8")


def _render_setup_page(
    *,
    base_url: str,
    qr_svg: str,
    capabilities: dict[str, bool],
) -> str:
    safe_url = escape(base_url)
    capability_rows = "".join(_capability_row(name, available) for name, available in capabilities.items())
    return f"""<!doctype html>
<html lang="es">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>YachAI Edge · Configuración</title>
  <style>
    :root {{ color-scheme: light; font-family: system-ui, sans-serif; }}
    body {{ margin: 0; background: #f7f3ea; color: #17324d; }}
    main {{ box-sizing: border-box; max-width: 560px; margin: 0 auto; padding: 32px 20px 48px; text-align: center; }}
    .card {{ background: white; border-radius: 24px; box-shadow: 0 8px 24px #17324d1c; padding: 24px; }}
    h1 {{ margin: 0 0 8px; }}
    p {{ line-height: 1.5; }}
    .qr {{ display: inline-block; background: white; padding: 16px; border-radius: 16px; margin: 16px 0; }}
    .qr svg {{ display: block; width: min(72vw, 320px); height: auto; }}
    code {{ display: inline-block; background: #eef5f2; border-radius: 8px; padding: 8px 12px; overflow-wrap: anywhere; }}
    ul {{ list-style: none; padding: 0; margin: 24px 0 0; text-align: left; }}
    li {{ display: flex; justify-content: space-between; gap: 16px; padding: 10px 0; border-bottom: 1px solid #e6e9e5; }}
    li:last-child {{ border-bottom: 0; }}
    .ok {{ color: #2f855a; }}
    .missing {{ color: #b94a48; }}
    .note {{ color: #526575; font-size: 0.95rem; }}
  </style>
</head>
<body>
  <main>
    <section class="card">
      <h1>YachAI Edge</h1>
      <p>Escanea este código QR desde la configuración del APK para conectar el celular a este servidor.</p>
      <div class="qr" data-edge-url="{safe_url}">{qr_svg}</div>
      <p><strong>URL del servidor</strong><br><code>{safe_url}</code></p>
      <p class="note">El celular y este equipo deben estar en la misma red Wi-Fi.</p>
      <ul aria-label="Estado de capacidades">{capability_rows}</ul>
    </section>
  </main>
</body>
</html>"""


def _capability_row(name: str, available: bool) -> str:
    status_class = "ok" if available else "missing"
    status_label = "Disponible" if available else "No disponible"
    return (
        f'<li><span>{escape(name)}</span>'
        f'<strong class="{status_class}">{status_label}</strong></li>'
    )
