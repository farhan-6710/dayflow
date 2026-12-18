#!/usr/bin/env python3
"""Recolour the DayFlow logos to the current theme, then rebuild every size made from them.

Colours come from shared/brand/theme.json (repo root): the accent is chart-1, the ink is foreground for that theme.
Both themes are built from the dark masters, whose edges are clean, so the two logos match exactly.
Each pixel is split into accent and ink coverage and rebuilt from those. Safe to run again: the
accent is read as accent.

Writes apps/web/client/design/brand/logo-{light,dark}[-icon].png (masters) and apps/web/client/public/logo-{light,dark}-icon.webp
(the source of truth for every icon), then runs generate-brand-icons.py to rebuild the web, desktop and mobile icons.
"""

import colorsys
import json
import re
import runpy
from pathlib import Path

from PIL import Image

WEB = Path(__file__).resolve().parents[1]
THEME = WEB.parents[2] / "shared" / "brand" / "theme.json"
BRAND = WEB / "design" / "brand"
PUBLIC = WEB / "public"

MARK_WEBP_SIZE = 160
# Hues the accent can be, old gold or current coral.
ACCENT_HUES = (5 / 360, 65 / 360)
# Chroma range over which a pixel goes from ink to accent. Chroma rather than HSV saturation, which
# reads near-black as highly saturated and would tint the ink.
ACCENT_CHROMA = (0.15, 0.35)
# Brightness at which a master's ink counts as fully solid.
SOLID_INK_VALUE = 0.75


def theme_color(colors: dict[str, str], token: str) -> tuple[int, int, int]:
    value = colors.get(token)
    if value is None or not re.fullmatch(r"#[0-9a-fA-F]{6}", value):
        raise SystemExit(f"{token} is missing or not a hex colour in {THEME}")
    return tuple(int(value[i : i + 2], 16) for i in (1, 3, 5))


def recolor(source: Image.Image, accent: tuple[int, int, int], ink: tuple[int, int, int]) -> Image.Image:
    result = source.convert("RGBA")
    pixels = result.load()
    for y in range(result.height):
        for x in range(result.width):
            red, green, blue, alpha = pixels[x, y]
            if alpha == 0:
                continue
            hue, _, value = colorsys.rgb_to_hsv(red / 255, green / 255, blue / 255)
            chroma = (max(red, green, blue) - min(red, green, blue)) / 255
            low, high = ACCENT_CHROMA
            in_accent_hue = ACCENT_HUES[0] <= hue <= ACCENT_HUES[1]
            accent_share = min(1.0, max(0.0, (chroma - low) / (high - low))) if in_accent_hue else 0.0
            # The dark masters have pale ink, so brightness is how solid the ink is.
            ink_strength = min(1.0, value / SOLID_INK_VALUE)
            accent_alpha = accent_share
            ink_alpha = (1 - accent_share) * ink_strength
            total = accent_alpha + ink_alpha
            if total == 0:
                pixels[x, y] = (0, 0, 0, 0)
                continue
            mixed = [round((a * accent_alpha + i * ink_alpha) / total) for a, i in zip(accent, ink)]
            pixels[x, y] = (*mixed, round(alpha * min(1.0, total)))
    return result


def main() -> None:
    theme = json.loads(THEME.read_text())
    accent = theme_color(theme["light"]["colors"], "chart-1")

    # Load first: the dark masters are also written to in this loop.
    lockup = Image.open(BRAND / "logo-dark.png").convert("RGBA")
    icon = Image.open(BRAND / "logo-dark-icon.png").convert("RGBA")

    for name in ("light", "dark"):
        colors = theme[name]["colors"]
        ink = theme_color(colors, "foreground")
        recolor(lockup, accent, ink).save(BRAND / f"logo-{name}.png", optimize=True)
        recolor(icon, accent, ink).save(BRAND / f"logo-{name}-icon.png", optimize=True)
        print(f"{name}: accent {accent}, ink {ink}")

        mark = Image.open(BRAND / f"logo-{name}-icon.png")
        mark.resize((MARK_WEBP_SIZE, MARK_WEBP_SIZE), Image.Resampling.LANCZOS).save(
            PUBLIC / f"logo-{name}-icon.webp", quality=92, method=6
        )

    runpy.run_path(str(Path(__file__).with_name("generate-brand-icons.py")), run_name="__main__")


if __name__ == "__main__":
    main()
