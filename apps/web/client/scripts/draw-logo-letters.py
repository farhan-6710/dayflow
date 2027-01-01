#!/usr/bin/env python3
"""Draw the D, the F and the tick of the DayFlow logo again. Their weight is set by the outlines below.

The leaf, the line and the name keep their pixels. Safe to run again: the old shapes are removed first.

Writes apps/web/client/public/logo-{light,dark}-icon.webp and apps/web/client/design/brand/logo-{light,dark}.png.
Needs Pillow. After it, run `bun run icons:generate` and `bun run share-card`.
"""

from PIL import Image, ImageDraw, ImageFilter

from brand_icon_render import PUBLIC, WEB, theme_color

SUPERSAMPLE = 8
CURVE_STEPS = 60
# 7 removes an old letter with 3 pixels around it, so no soft edge stays behind
ERASE_FILTER = 7

# Where the letters sit in each picture: (scale, move) for x and for y
ICON = {"x": (1, 0), "y": (1, 0)}
WITH_NAME = {"x": (0.4565, -93.3), "y": (0.454, -48.2)}

D_STEM, F_STEM, TICK = (330, 500), (493, 600), (614, 499)  # a point inside each shape


def letter_d():
    """The outline of the D on the 1024 square. Three points in a row make a curve, one or two make lines."""
    return [
        [(236.4, 210.6), (500.8, 210.6)],
        [(614, 210.8), (708.7, 267.7), (758.8, 366.4)],  # outside of the bowl
        [(732, 384.5), (705, 404), (678.5, 425.3)],  # where the tick passes
        [(642.5, 301.6), (558.5, 243.5), (462, 244.8)],  # inside of the bowl
        [(408, 244.8)],
        [(380.3, 244.4), (371.5, 259), (372, 291.5)],
        [(372, 707.5)],
        [(371.3, 746), (386.7, 761.7), (422.7, 763)],
        [(422.7, 790.4), (236.4, 790.4)],
        [(236.4, 763)],
        [(266.8, 761.4), (279, 742.8), (279, 712)],
        [(279, 291)],
        [(278.3, 250.4), (259.8, 241.5), (236.4, 240)],
    ]


def letter_f():
    """The outline of the F, without its top arm: that is the tick."""
    return [
        [(412, 474.8)],
        [(460.8, 475.4), (506.5, 495), (544, 521)],  # where the tick passes
        [(544, 660), (608.5, 660)],
        [(634.6, 661), (652.2, 648.6), (662, 630.5)],
        [(677.5, 630.5), (625, 752.2)],
        [(609.8, 752.2)],
        [(619.8, 713.6), (605.5, 692.8), (578.5, 692.4)],
        [(544, 692.4), (544, 797.5)],
        [(545.2, 833.2), (565.8, 842.4), (590.3, 843.2)],
        [(590.3, 862.7), (404.5, 862.7)],
        [(404.5, 843.2)],
        [(441.5, 842.9), (457.5, 824.2), (457.5, 797.5)],
        [(457.5, 545.5)],
        [(457.3, 500.8), (438.3, 490.4), (408, 485.7)],
        [(399, 484), (400, 474.8), (412, 474.8)],
    ]


def tick():
    """The outline of the tick, the top arm of the F."""
    return [
        [(490, 475), (609, 475)],
        [(620.4, 475.6), (629.7, 482.5), (634, 486.5)],
        [(742.6, 386.3), (847.9, 325.5), (947.5, 283.3)],  # the upper edge
        [(951.5, 290)],
        [(823, 385), (722, 475), (628, 583)],  # the lower edge
        [(598, 520), (548, 497), (490, 479.5)],  # where the F passes
    ]


def outline(parts):
    """Every point of a letter, with its curves cut into short lines."""
    points = []
    for part in parts:
        if len(part) < 3:
            points += part
            continue
        corners = [points[-1], *part]
        for step in range(1, CURVE_STEPS + 1):
            t = step / CURVE_STEPS
            shares = ((1 - t) ** 3, 3 * (1 - t) ** 2 * t, 3 * (1 - t) * t**2, t**3)
            points.append(tuple(sum(s * corner[axis] for s, corner in zip(shares, corners)) for axis in (0, 1)))
    return points


def placed(point, place):
    """A point of the 1024 square, in the picture."""
    return tuple(value * scale + move for value, (scale, move) in zip(point, (place["x"], place["y"])))


def without_letter(logo, stem):
    """The picture without the letter that has `stem` inside it."""
    found = logo.getchannel("A").point(lambda alpha: 255 if alpha > 8 else 0)
    ImageDraw.floodfill(found, tuple(round(value) for value in stem), 128)
    letter = found.point(lambda value: 255 * (value == 128)).filter(ImageFilter.MaxFilter(ERASE_FILTER))
    return Image.composite(Image.new("RGBA", logo.size, (0, 0, 0, 0)), logo, letter)


def with_letter(logo, parts, place, color):
    """The picture with a letter drawn on it, large first so its edges are smooth."""
    mask = Image.new("L", [side * SUPERSAMPLE for side in logo.size], 0)
    points = [placed(point, place) for point in outline(parts)]
    ImageDraw.Draw(mask).polygon([(x * SUPERSAMPLE, y * SUPERSAMPLE) for x, y in points], fill=255)
    letter = Image.new("RGBA", logo.size, color)
    letter.putalpha(mask.resize(logo.size, Image.Resampling.BOX))
    return Image.alpha_composite(logo, letter)


def redraw(path, place, mode, **save_options) -> None:
    logo = Image.open(path).convert("RGBA")
    for stem in (D_STEM, F_STEM, TICK):
        logo = without_letter(logo, placed(stem, place))
    logo = with_letter(logo, letter_d(), place, theme_color(mode, "foreground"))
    for parts in (letter_f(), tick()):
        logo = with_letter(logo, parts, place, theme_color(mode, "brand"))
    logo.save(path, **save_options)


def main() -> None:
    for mode in ("light", "dark"):
        redraw(PUBLIC / f"logo-{mode}-icon.webp", ICON, mode, lossless=True, method=6)
        redraw(WEB / "design" / "brand" / f"logo-{mode}.png", WITH_NAME, mode, optimize=True)
    print("Wrote the new letters in logo-{light,dark}-icon.webp and logo-{light,dark}.png")


if __name__ == "__main__":
    main()
