"""Genera imagenes placeholder para YachAI.

Uso:
    python tools/generate_placeholders.py

Crea PNGs deterministas (covers de mundos, banners de nivel, ilustraciones de
fase y la mascota Yachi) en apps/mobile/assets/. El arte final reemplaza estos
archivos sin tocar codigo: las rutas coinciden con las de assets/content/*.json.
"""

from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw

ASSETS = Path(__file__).resolve().parent.parent / "assets"

# Paleta "Andean Explorer"
CREAM = "#FEF9F3"
FOREST_GREEN = "#4CAF50"
FOREST_LIGHT = "#DFF4C8"
FOREST_BG = "#EAF7E1"
SKY_BLUE = "#00B4D8"
CORAL = "#FF7F50"
AMBER = "#FFC300"
BROWN = "#8D6E63"
DARK_TEXT = "#3E4A3D"


def _lerp(a: tuple[int, int, int], b: tuple[int, int, int], t: float) -> tuple[int, int, int]:
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def _rgb(hex_color: str) -> tuple[int, int, int]:
    h = hex_color.lstrip("#")
    return tuple(int(h[i : i + 2], 16) for i in (0, 2, 4))


def vertical_gradient(size: tuple[int, int], top: str, bottom: str) -> Image.Image:
    img = Image.new("RGB", size)
    draw = ImageDraw.Draw(img)
    a, b = _rgb(top), _rgb(bottom)
    for y in range(size[1]):
        draw.line([(0, y), (size[0], y)], fill=_lerp(a, b, y / max(1, size[1] - 1)))
    return img


def draw_sun(draw: ImageDraw.ImageDraw, cx: int, cy: int, r: int) -> None:
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=AMBER)


def draw_hill(draw: ImageDraw.ImageDraw, size: tuple[int, int], base_y: int, color: str) -> None:
    w, h = size
    draw.ellipse([-w * 0.3, base_y, w * 0.7, h + base_y], fill=color)
    draw.ellipse([w * 0.35, base_y + 20, w * 1.3, h + base_y + 20], fill=color)


def draw_tree(draw: ImageDraw.ImageDraw, x: int, y: int, scale: float, crown: str = FOREST_GREEN) -> None:
    trunk_w, trunk_h = int(14 * scale), int(40 * scale)
    crown_r = int(38 * scale)
    draw.rectangle([x - trunk_w // 2, y - trunk_h, x + trunk_w // 2, y], fill=BROWN)
    draw.ellipse(
        [x - crown_r, y - trunk_h - crown_r * 2 + 10, x + crown_r, y - trunk_h + 10],
        fill=crown,
    )


def draw_cloud(draw: ImageDraw.ImageDraw, x: int, y: int, scale: float) -> None:
    s = scale
    for dx, dy, r in [(0, 0, 34), (30, -12, 28), (60, 0, 30), (30, 10, 36)]:
        rr = int(r * s)
        draw.ellipse(
            [x + dx * s - rr, y + dy * s - rr, x + dx * s + rr, y + dy * s + rr],
            fill="#FFFFFF",
        )


def save(img: Image.Image, rel: str) -> None:
    path = ASSETS / rel
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path, "PNG")
    print(f"  {path.relative_to(ASSETS.parent)}")


def cover_bosque() -> Image.Image:
    size = (800, 500)
    img = vertical_gradient(size, "#BDE8F5", FOREST_BG)
    d = ImageDraw.Draw(img)
    draw_sun(d, 690, 90, 55)
    draw_cloud(d, 120, 90, 0.8)
    draw_hill(d, size, 300, FOREST_LIGHT)
    draw_hill(d, size, 380, FOREST_GREEN)
    draw_tree(d, 150, 430, 1.6)
    draw_tree(d, 330, 460, 2.1)
    draw_tree(d, 560, 440, 1.8, "#66BB6A")
    draw_tree(d, 700, 470, 1.4)
    return img


def cover_nubes() -> Image.Image:
    size = (800, 500)
    img = vertical_gradient(size, "#8ED4EE", "#D9F1FA")
    d = ImageDraw.Draw(img)
    draw_sun(d, 110, 90, 50)
    draw_cloud(d, 140, 300, 1.6)
    draw_cloud(d, 470, 200, 1.2)
    draw_cloud(d, 600, 380, 1.9)
    # isla flotante
    d.ellipse([300, 260, 560, 330], fill=FOREST_GREEN)
    d.polygon([(330, 310), (530, 310), (430, 430)], fill=BROWN)
    draw_tree(d, 430, 285, 1.0)
    return img


def cover_colibries() -> Image.Image:
    size = (800, 500)
    img = vertical_gradient(size, "#FFE3C9", "#FDF2E4")
    d = ImageDraw.Draw(img)
    draw_sun(d, 400, 120, 65)
    draw_hill(d, size, 320, "#F8C88F")
    draw_hill(d, size, 400, CORAL)
    # colibri estilizado
    d.ellipse([340, 200, 420, 260], fill=SKY_BLUE)
    d.polygon([(415, 220), (470, 205), (430, 245)], fill=SKY_BLUE)
    d.polygon([(360, 210), (320, 150), (395, 195)], fill="#48CAE4")
    d.line([340, 235, 290, 228], fill=DARK_TEXT, width=5)
    return img


def level_banner(n: int) -> Image.Image:
    size = (800, 360)
    img = vertical_gradient(size, "#BDE8F5", FOREST_BG)
    d = ImageDraw.Draw(img)
    draw_sun(d, 700, 70, 42)
    draw_hill(d, size, 220, FOREST_LIGHT)
    draw_hill(d, size, 280, FOREST_GREEN)
    if n == 1:
        # semilla dorada entre hojas
        d.ellipse([360, 190, 440, 290], fill=AMBER)
        d.ellipse([378, 208, 406, 240], fill="#FFE082")
        draw_tree(d, 140, 330, 1.4)
        draw_tree(d, 660, 340, 1.5)
    else:
        # arbol con luces
        draw_tree(d, 400, 330, 2.4)
        for lx, ly in [(340, 160), (420, 130), (470, 190), (370, 215), (440, 235)]:
            d.ellipse([lx - 10, ly - 10, lx + 10, ly + 10], fill=AMBER)
    return img


def phase_scene(level: int, phase: int) -> Image.Image:
    size = (700, 460)
    img = vertical_gradient(size, "#BDE8F5", FOREST_BG)
    d = ImageDraw.Draw(img)
    draw_hill(d, size, 300, FOREST_LIGHT)
    draw_hill(d, size, 370, FOREST_GREEN)
    if (level, phase) == (1, 1):
        # Nina encuentra la semilla
        draw_tree(d, 120, 400, 1.5)
        d.ellipse([320, 300, 380, 372], fill=AMBER)  # semilla
        d.ellipse([345, 318, 363, 338], fill="#FFE082")
    elif (level, phase) == (1, 2):
        # brote regado
        d.rectangle([330, 340, 370, 420], fill=BROWN)
        d.ellipse([310, 280, 350, 330], fill="#81C784")
        d.ellipse([352, 270, 392, 320], fill="#81C784")
        for wx in (300, 340, 385):
            d.ellipse([wx, 230, wx + 14, 250], fill=SKY_BLUE)  # gotas
    elif (level, phase) == (2, 1):
        # noche: arbol brillante
        night = vertical_gradient(size, "#1B2A49", "#31487A")
        img.paste(night, (0, 0))
        d = ImageDraw.Draw(img)
        d.ellipse([560, 50, 640, 130], fill="#F5F1DA")  # luna
        draw_hill(d, size, 340, "#27354F")
        draw_tree(d, 350, 430, 2.2, "#2E7D32")
        for lx, ly in [(290, 250), (360, 210), (420, 270), (330, 300), (400, 320)]:
            d.ellipse([lx - 9, ly - 9, lx + 9, ly + 9], fill=AMBER)
    else:
        # amigos alrededor del arbol
        draw_tree(d, 350, 380, 1.9)
        for i, cx in enumerate((200, 280, 430, 510)):
            color = [SKY_BLUE, CORAL, AMBER, "#9575CD"][i]
            d.ellipse([cx - 22, 380, cx + 22, 424], fill=color)  # cuerpo
            d.ellipse([cx - 14, 352, cx + 14, 380], fill="#FFD9B3")  # cara
    return img


def yachi() -> Image.Image:
    """Yachi, el cuy guia. RGBA con fondo transparente."""
    size = (512, 512)
    img = Image.new("RGBA", size, (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    body = "#C58A5A"
    belly = "#F2D8BC"
    # cuerpo redondo
    d.ellipse([76, 150, 436, 470], fill=body)
    d.ellipse([146, 280, 366, 460], fill=belly)
    # orejas
    d.ellipse([120, 110, 200, 190], fill=body)
    d.ellipse([312, 110, 392, 190], fill=body)
    d.ellipse([138, 128, 184, 174], fill="#A97143")
    d.ellipse([330, 128, 376, 174], fill="#A97143")
    # mechon amarillo (guia andina)
    d.polygon([(226, 130), (256, 60), (286, 130)], fill=AMBER)
    # ojos
    d.ellipse([170, 230, 226, 286], fill="#FFFFFF")
    d.ellipse([286, 230, 342, 286], fill="#FFFFFF")
    d.ellipse([192, 250, 220, 278], fill="#3B2F2F")
    d.ellipse([294, 250, 322, 278], fill="#3B2F2F")
    # nariz y boca
    d.ellipse([238, 300, 274, 328], fill=CORAL)
    d.arc([210, 310, 256, 360], 20, 160, fill="#3B2F2F", width=6)
    d.arc([256, 310, 302, 360], 20, 160, fill="#3B2F2F", width=6)
    # patitas
    d.ellipse([150, 430, 220, 482], fill="#A97143")
    d.ellipse([292, 430, 362, 482], fill="#A97143")
    return img


def main() -> None:
    print("Generando placeholders en", ASSETS)
    save(cover_bosque(), "images/worlds/bosque_magico/cover.png")
    save(level_banner(1), "images/worlds/bosque_magico/level_01.png")
    save(level_banner(2), "images/worlds/bosque_magico/level_02.png")
    save(phase_scene(1, 1), "images/worlds/bosque_magico/level_01_phase_01.png")
    save(phase_scene(1, 2), "images/worlds/bosque_magico/level_01_phase_02.png")
    save(phase_scene(2, 1), "images/worlds/bosque_magico/level_02_phase_01.png")
    save(phase_scene(2, 2), "images/worlds/bosque_magico/level_02_phase_02.png")
    save(cover_nubes(), "images/worlds/isla_de_las_nubes/cover.png")
    save(cover_colibries(), "images/worlds/valle_de_los_colibries/cover.png")
    save(yachi(), "mascot/yachi.png")
    print("Listo.")


if __name__ == "__main__":
    main()
