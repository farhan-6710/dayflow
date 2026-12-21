#!/usr/bin/env python3
"""Build every DayFlow logo-mark icon (web, desktop, mobile) from one source pair.

The only source: apps/web/client/public/logo-{light,dark}-icon.webp, 1024 x 1024. Their framing (where the
mark sits in the square) is kept exactly in every output; nothing is trimmed or re-centred.

Writes:
  apps/web/client/public           favicon.ico, favicon-{light,dark}.ico, favicon-{light,dark}.png, apple-touch-icon.png
  apps/web/client/src-tauri/icons  32x32.png, 128x128.png, 128x128@2x.png, icon.png, icon.ico, icon.icns
  apps/mobile/images/brand  logo-{light,dark}-icon.png
  apps/mobile ios/android   AppIcon.appiconset/*.png, mipmap-*/ic_launcher.png (Android 7 and older),
                            mipmap-*/ic_launcher_{foreground,monochrome}.png and
                            mipmap-night-*/ic_launcher_foreground.png (Android 8+, follow the phone's dark mode),
                            drawable-*/ic_stat_dayflow.png (white status-bar mark for notifications)

Needs Pillow. Run from anywhere: python3 apps/web/client/scripts/generate-brand-icons.py
"""

import json

from PIL import Image

from android_adaptive_icon import write_adaptive
from brand_icon_render import PUBLIC, WEB, cream, load_source, mark, on_background, on_tile, save_ico

ROOT = WEB.parents[2]
MOBILE = ROOT / "apps" / "mobile"
TAURI = WEB / "src-tauri" / "icons"
IOS = MOBILE / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
ANDROID = MOBILE / "android" / "app" / "src" / "main" / "res"

MODES = ("light", "dark")
# Favicons crop the same amount from every side, so the mark fills a tiny tab icon but keeps the
# source's centring. The source's tightest margin is 7%, so 6% never clips the mark.
FAVICON_ZOOM_INSET = 0.06
FAVICON_PNG_SIZE = 192
FAVICON_ICO_SIZES = (16, 32, 48)
APPLE_TOUCH_SIZE = 180
MOBILE_LOGO_SIZE = 512
TAURI_ICO_SIZES = (16, 32, 48, 64, 128, 256)
ICNS_SIZES = (16, 32, 64, 128, 256, 512, 1024)
ANDROID_SIZES = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
# Android status-bar icons are 24dp and drawn from alpha only, so the mark is white on clear,
# trimmed to its own outline with a small margin.
NOTIFICATION_SIZES = {"mdpi": 24, "hdpi": 36, "xhdpi": 48, "xxhdpi": 72, "xxxhdpi": 96}
NOTIFICATION_MARGIN = 0.08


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
    write_adaptive(ANDROID, sources)


def write_notification_icon(source: Image.Image) -> None:
    alpha = source.getchannel("A")
    alpha = alpha.crop(alpha.getbbox())
    side = max(alpha.size)
    margin = round(side * NOTIFICATION_MARGIN)
    square = Image.new("L", (side + 2 * margin,) * 2, 0)
    square.paste(alpha, (margin + (side - alpha.width) // 2, margin + (side - alpha.height) // 2))
    white = Image.new("RGBA", square.size, (255, 255, 255, 0))
    white.putalpha(square)
    for density, size in NOTIFICATION_SIZES.items():
        folder = ANDROID / f"drawable-{density}"
        folder.mkdir(exist_ok=True)
        white.resize((size, size), Image.Resampling.LANCZOS).save(folder / "ic_stat_dayflow.png", optimize=True)


def main() -> None:
    sources = {mode: load_source(mode) for mode in MODES}
    write_web(sources)
    write_tauri(sources["light"])
    write_mobile(sources)
    write_notification_icon(sources["light"])
    print("Wrote web favicons, desktop icons, mobile icons and the Android notification icon from logo-{light,dark}-icon")


if __name__ == "__main__":
    main()
