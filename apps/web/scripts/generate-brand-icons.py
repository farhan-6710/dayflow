#!/usr/bin/env python3
"""Build every DayFlow logo-mark icon (web, desktop, mobile) from one source pair.

Source of truth: apps/web/public/logo-{light,dark}-icon.webp. Their framing (where the mark sits in
the square) is kept exactly in every output; nothing is trimmed or re-centred. The pixels come from
the same art at full size, apps/web/design/brand/logo-{light,dark}-icon.png, so large app icons stay
sharp. The script stops if a master and its webp no longer match.

Writes:
  apps/web/public           favicon.ico, favicon-{light,dark}.ico, favicon-{light,dark}.png, apple-touch-icon.png
  apps/web/src-tauri/icons  32x32.png, 128x128.png, 128x128@2x.png, icon.png, icon.ico, icon.icns
  apps/mobile/images/brand  logo-{light,dark}-icon.png
  apps/mobile ios/android   AppIcon.appiconset/*.png, mipmap-*/ic_launcher.png

Needs Pillow. Run from anywhere: python3 apps/web/scripts/generate-brand-icons.py
"""

import json
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw

WEB = Path(__file__).resolve().parents[1]
ROOT = WEB.parents[1]
MOBILE = ROOT / "apps" / "mobile"
BRAND = WEB / "design" / "brand"
PUBLIC = WEB / "public"
TAURI = WEB / "src-tauri" / "icons"
THEME = ROOT / "shared" / "brand" / "theme.json"
IOS = MOBILE / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
ANDROID = MOBILE / "android" / "app" / "src" / "main" / "res"

MODES = ("light", "dark")
# Favicons crop the same amount from every side, so the mark fills a tiny tab icon but keeps the
# source's centring. The source's tightest margin is just under 10%, so 8% never clips the mark.
FAVICON_ZOOM_INSET = 0.08
FAVICON_PNG_SIZE = 192
FAVICON_ICO_SIZES = (16, 32, 48)
APPLE_TOUCH_SIZE = 180
MOBILE_LOGO_SIZE = 512
# Desktop icon: a rounded cream tile with a margin, as macOS and Windows icons expect.
TILE_MARGIN = 0.06
TILE_RADIUS = 0.22
TAURI_ICO_SIZES = (16, 32, 48, 64, 128, 256)
ICNS_SIZES = (16, 32, 64, 128, 256, 512, 1024)
ANDROID_SIZES = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
SUPERSAMPLE = 4


def cream() -> tuple[int, int, int, int]:
    value = json.loads(THEME.read_text())["light"]["colors"]["background"]
    return (*(int(value[i : i + 2], 16) for i in (1, 3, 5)), 255)


def load_source(mode: str) -> Image.Image:
    """The full-size master, after checking its shape matches the shipped webp."""
    master = Image.open(BRAND / f"logo-{mode}-icon.png").convert("RGBA")
    webp = Image.open(PUBLIC / f"logo-{mode}-icon.webp").convert("RGBA")
    if master.width != master.height:
        raise SystemExit(f"logo-{mode}-icon.png must be square")
    scaled = master.resize(webp.size, Image.Resampling.LANCZOS).getchannel("A")
    low, high = ImageChops.difference(scaled, webp.getchannel("A")).getextrema()
    if high > 8:
        raise SystemExit(f"logo-{mode}-icon.png no longer matches logo-{mode}-icon.webp (alpha differs by {high})")
    return master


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


def write_web(sources: dict[str, Image.Image]) -> None:
    for mode, source in sources.items():
        mark(source, FAVICON_PNG_SIZE, FAVICON_ZOOM_INSET).save(PUBLIC / f"favicon-{mode}.png", optimize=True)
        save_ico([mark(source, size, FAVICON_ZOOM_INSET) for size in FAVICON_ICO_SIZES], PUBLIC / f"favicon-{mode}.ico")
    save_ico([mark(sources["light"], size, FAVICON_ZOOM_INSET) for size in FAVICON_ICO_SIZES], PUBLIC / "favicon.ico")
    apple = on_background(sources["light"], APPLE_TOUCH_SIZE, cream()).convert("RGB")
    apple.save(PUBLIC / "apple-touch-icon.png", optimize=True)


def write_tauri(source: Image.Image) -> None:
    sizes = sorted(set(TAURI_ICO_SIZES) | set(ICNS_SIZES))
    tiles = {size: on_tile(source, size, cream()) for size in sizes}
    TAURI.mkdir(exist_ok=True)
    tiles[32].save(TAURI / "32x32.png", optimize=True)
    tiles[128].save(TAURI / "128x128.png", optimize=True)
    tiles[256].save(TAURI / "128x128@2x.png", optimize=True)
    tiles[512].save(TAURI / "icon.png", optimize=True)
    save_ico([tiles[size] for size in TAURI_ICO_SIZES], TAURI / "icon.ico")
    tiles[1024].save(TAURI / "icon.icns", format="ICNS", append_images=[tiles[size] for size in ICNS_SIZES])


def write_mobile(sources: dict[str, Image.Image]) -> None:
    for mode, source in sources.items():
        mark(source, MOBILE_LOGO_SIZE).save(MOBILE / "images" / "brand" / f"logo-{mode}-icon.png", optimize=True)
    contents = json.loads((IOS / "Contents.json").read_text())
    for entry in contents["images"]:
        points = float(entry["size"].split("x")[0])
        size = round(points * int(entry["scale"].rstrip("x")))
        icon = on_background(sources["light"], size, cream()).convert("RGB")
        icon.save(IOS / entry["filename"], optimize=True)
    for density, size in ANDROID_SIZES.items():
        icon = on_background(sources["light"], size, cream()).convert("RGB")
        icon.save(ANDROID / f"mipmap-{density}" / "ic_launcher.png", optimize=True)


def main() -> None:
    sources = {mode: load_source(mode) for mode in MODES}
    write_web(sources)
    write_tauri(sources["light"])
    write_mobile(sources)
    print("Wrote web favicons, desktop icons and mobile icons from logo-{light,dark}-icon")


if __name__ == "__main__":
    main()
