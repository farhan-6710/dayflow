"""Drawing helpers for generate-brand-icons.py: load the two logos and lay them out at any size."""

import json
from pathlib import Path

from PIL import Image, ImageDraw

WEB = Path(__file__).resolve().parents[1]
PUBLIC = WEB / "public"
THEME = WEB.parents[2] / "shared" / "brand" / "theme.json"

SOURCE_SIZE = 1024
# Desktop icon: a rounded cream tile with a margin, as macOS and Windows icons expect.
TILE_MARGIN = 0.06
TILE_RADIUS = 0.22
SUPERSAMPLE = 4


def theme_color(mode: str, name: str) -> str:
    """A colour from theme.json, such as theme_color("dark", "muted") -> "#2a2a2a"."""
    return json.loads(THEME.read_text())[mode]["colors"][name]


def cream() -> tuple[int, int, int, int]:
    value = theme_color("light", "background")
    return (*(int(value[i : i + 2], 16) for i in (1, 3, 5)), 255)


def load_source(mode: str) -> Image.Image:
    source = Image.open(PUBLIC / f"logo-{mode}-icon.webp").convert("RGBA")
    if source.size != (SOURCE_SIZE, SOURCE_SIZE):
        raise SystemExit(f"logo-{mode}-icon.webp must be {SOURCE_SIZE} x {SOURCE_SIZE}, so large icons stay sharp")
    return source


def mark(source: Image.Image, size: int, inset: float = 0.0) -> Image.Image:
    """The source square at `size`, optionally cropped by `inset` from every side (centre kept)."""
    if inset:
        cut = round(source.width * inset)
        source = source.crop((cut, cut, source.width - cut, source.height - cut))
    return source.resize((size, size), Image.Resampling.LANCZOS)


def on_background(source: Image.Image, size: int, background) -> Image.Image:
    canvas = Image.new("RGBA", (size, size), background)
    canvas.alpha_composite(mark(source, size))
    return canvas


def on_tile(source: Image.Image, size: int, background) -> Image.Image:
    """The mark on a rounded tile, drawn large then reduced so the corners are smooth."""
    big = size * SUPERSAMPLE
    margin = round(big * TILE_MARGIN)
    tile_size = big - 2 * margin
    canvas = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    shape = Image.new("L", (big, big), 0)
    ImageDraw.Draw(shape).rounded_rectangle(
        (margin, margin, margin + tile_size - 1, margin + tile_size - 1), radius=round(tile_size * TILE_RADIUS), fill=255
    )
    tile = Image.new("RGBA", (big, big), background)
    tile.putalpha(shape)
    canvas.alpha_composite(tile)
    canvas.alpha_composite(mark(source, tile_size), (margin, margin))
    return canvas.resize((size, size), Image.Resampling.LANCZOS)


def save_ico(images: list[Image.Image], path: Path) -> None:
    largest = max(images, key=lambda image: image.width)
    largest.save(path, format="ICO", sizes=[image.size for image in images], append_images=images)
