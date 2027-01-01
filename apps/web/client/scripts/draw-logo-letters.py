#!/usr/bin/env python3
"""Draw the D and the F of the DayFlow logo again, in the weight of the V in Verdiva's logo.

The tick, the leaf, the line and the name keep their pixels. Safe to run again: the old letters are removed first.

Writes apps/web/client/public/logo-{light,dark}-icon.webp and apps/web/client/design/brand/logo-{light,dark}.png.
Needs Pillow. After it, run `bun run icons:generate` and `bun run share-card`.
"""

from PIL import Image, ImageDraw, ImageFilter

from brand_icon_render import PUBLIC, WEB, theme_color

SUPERSAMPLE = 8
CURVE_STEPS = 60
# 7 removes an old letter with 3 pixels around it, so no soft edge stays behind
ERASE_FILTER = 7

# Where the letters sit in each picture: (scale, move) for x and for y, and how much higher the tick cuts the D
ICON = {"x": (1, 0), "y": (1, 0), "cut": 0}
WITH_NAME = {"x": (0.4565, -93.3), "y": (0.454, -48.2), "cut": 7}

D_STEM, F_STEM = (330, 500), (493, 600)  # a point inside each letter


def letter_d(cut):
    """The outline of the D on the 1024 square. Three points in a row make a curve, one or two make lines."""
    return [
        [(236.4, 210.6), (500.8, 210.6)],
        [(622.3, 210.6), (716.8, 278.5), (758.8 - cut / 2, 366.3 - cut)],  # outside of the bowl
        [(727, 388.4 - cut), (695, 411.6 - cut), (662, 438.5 - cut)],  # where the tick passes
        [(632, 322), (560, 254.6), (462, 254.6)],  # inside of the bowl
        [(412, 254.6)],
        [(386, 254.6), (377, 268), (377, 300)],
        [(377, 700)],
        [(377, 732), (391, 748.4), (422.7, 748.4)],
        [(422.7, 790.4), (236.4, 790.4)],
        [(236.4, 748.4)],
        [(256, 748.4), (265, 732), (265, 704)],
        [(265, 297)],
        [(265, 268), (256, 252.6), (236.4, 252.6)],
    ]


def letter_f():
    """The outline of the F, without its top arm: that is the tick."""
    return [
        [(412, 474.8)],
        [(463, 474.8), (518, 499), (560, 531)],  # where the tick passes
        [(560, 655), (604, 655)],
        [(630, 655), (645, 647), (656, 630.5)],
        [(677.5, 630.5), (625, 752.3)],
        [(605, 752.3)],
        [(612, 719), (602, 695.5), (574, 695.5)],
        [(560, 695.5), (560, 790)],
        [(560, 820), (573, 832.7), (597, 832.7)],
        [(597, 862.7), (407, 862.7)],
        [(407, 832.7)],
        [(440, 832.7), (456, 818), (456, 790)],
        [(456, 556)],
        [(456, 508), (440, 494), (408, 488)],
        [(399, 486), (400, 474.8), (412, 474.8)],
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
    for stem in (D_STEM, F_STEM):
        logo = without_letter(logo, placed(stem, place))
    logo = with_letter(logo, letter_d(place["cut"]), place, theme_color(mode, "foreground"))
    with_letter(logo, letter_f(), place, theme_color(mode, "brand")).save(path, **save_options)


def main() -> None:
    for mode in ("light", "dark"):
        redraw(PUBLIC / f"logo-{mode}-icon.webp", ICON, mode, lossless=True, method=6)
        redraw(WEB / "design" / "brand" / f"logo-{mode}.png", WITH_NAME, mode, optimize=True)
    print("Wrote the new letters in logo-{light,dark}-icon.webp and logo-{light,dark}.png")


if __name__ == "__main__":
    main()
