"""Draw the arena's three alpha images with Pillow (report 06 C3, route R4, made here at 0 credits).

    python arenaimages.py <images dir>

- arena.TrussLattice.png, 512 x 512: one 2 x 2-stud truss bay in chrome (two chords on the side edges, half-width
  horizontals on the top and bottom edges, one diagonal), transparent between the tubes. It tiles in both directions
  (StudsPerTile 2 x 2 on Truss0..8, TopBeam1..4 and SkyRigBody), so the chords meet the next tile's chords exactly.
- arena.CrowdStrip1.png and arena.CrowdStrip2.png, 1024 x 256: two rows of fan silhouettes seen from behind, cut from the
  8 crowd cards (images/crowd.Impostor<A-D>_<Sway|Up>.png), darkened so the field reads as a far crowd, with a soft
  violet rim. The figures wrap around the left and right edges, so the strip tiles along U (StudsPerTileU 8).
A Texture asks for alpha, so both are written as RGBA PNGs. A meshy_text_to_image would not tile and has no alpha.
- stadium.Banner.png, 1024 x 688: the stadium's sound-meter banner (14 LED bars in violet and teal on dark violet), for a
  flat BannerPanel Part over the shell's banner. Meshy gave the banner only thin, stretched UV islands, so its own paint
  smears across a diagonal seam (report 11).
"""
import os
import random
import sys

from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageFilter

CHROME_DARK = (92, 88, 112)
CHROME_MID = (176, 174, 190)
CHROME_LIGHT = (236, 236, 244)
RIM = (138, 92, 255)


def tube_line(draw, a, b, width):
    """A chrome tube: dark edge, mid body, light core line."""
    draw.line([a, b], fill=CHROME_DARK + (255,), width=width)
    draw.line([a, b], fill=CHROME_MID + (255,), width=max(2, int(width * 0.7)))
    draw.line([a, b], fill=CHROME_LIGHT + (255,), width=max(1, int(width * 0.22)))


def lattice(size=512):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    chord, brace = 40, 24
    # diagonal first, so the chords sit on top of its ends
    tube_line(draw, (chord // 2, size - chord // 4), (size - chord // 2, chord // 4), brace)
    # horizontals: half of each on this tile's edge, the other half on the neighbour's (they tile into one tube)
    for y in (0, size - 1):
        tube_line(draw, (0, y), (size - 1, y), chord // 2 + 2)
    # chords: centred on the left and right edges, so neighbours complete them
    for x in (0, size - 1):
        tube_line(draw, (x, 0), (x, size - 1), chord)
    return img


def load_cards(images_dir):
    cards = []
    for v in "ABCD":
        for pose in ("Sway", "Up"):
            cards.append(Image.open(os.path.join(images_dir, f"crowd.Impostor{v}_{pose}.png")).convert("RGBA"))
    return cards


def silhouette(card, height, shade):
    """Scale a card to height, darken it, and add a thin violet rim along its alpha edge."""
    w = round(card.width * height / card.height)
    fig = card.resize((w, height), Image.LANCZOS)
    alpha = fig.getchannel("A")
    dark = ImageEnhance.Brightness(fig.convert("RGB")).enhance(shade)
    edge = ImageChops.subtract(alpha, alpha.filter(ImageFilter.MinFilter(5)))
    rim = Image.new("RGB", fig.size, RIM)
    out = Image.composite(rim, dark, edge.point(lambda a: int(a * 0.8)))
    out.putalpha(alpha)
    return out


def strip(cards, seed, width=1024, height=256):
    rng = random.Random(seed)
    img = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    rows = [(0.80, 0.42, 14, 0), (1.00, 0.62, 10, height)]  # (scale of height, shade, figures, baseline y): back row, front row
    for scale, shade, count, base in rows:
        h = int(height * scale)
        step = width / count
        for i in range(count):
            fig = silhouette(rng.choice(cards), h, shade * rng.uniform(0.85, 1.1))
            x = int(i * step + rng.uniform(-0.25, 0.25) * step - fig.width / 2 + step / 2)
            y = (base if base else int(height * 0.9)) - fig.height
            for dx in (-width, 0, width):  # wrap so the strip tiles along U; paste clips at the edges
                img.paste(fig, (x + dx, y), fig)
    return img


def banner(width=1024, height=688):
    """Equaliser bars with LED segments and rounded caps, alternating violet and teal, on a dark violet panel."""
    img = Image.new("RGBA", (width, height), (28, 18, 54, 255))
    draw = ImageDraw.Draw(img)
    levels = [0.45, 0.30, 0.65, 0.55, 0.40, 0.85, 0.88, 0.42, 0.60, 0.75, 0.50, 0.35, 0.70, 0.55]
    colours = [(138, 92, 255), (63, 199, 208)]
    margin, gap = 40, 14
    bar_w = (width - 2 * margin - gap * (len(levels) - 1)) / len(levels)
    segment, seg_gap = 26, 6
    floor = height - margin
    for i, level in enumerate(levels):
        x0 = margin + i * (bar_w + gap)
        top = floor - level * (height - 2 * margin)
        colour = colours[i % 2]
        y = floor
        while y - segment >= top - 1:
            draw.rounded_rectangle([x0, y - segment, x0 + bar_w, y - seg_gap], radius=5, fill=colour + (255,))
            y -= segment
        draw.rounded_rectangle([x0, top - 18, x0 + bar_w, top - 8], radius=4, fill=(236, 236, 244, 255))  # peak cap
    return img


def main():
    if len(sys.argv) != 2:
        print(__doc__.splitlines()[2], file=sys.stderr)
        return 1
    out = sys.argv[1]
    lattice().save(os.path.join(out, "arena.TrussLattice.png"))
    cards = load_cards(out)
    strip(cards, 1).save(os.path.join(out, "arena.CrowdStrip1.png"))
    strip(cards, 2).save(os.path.join(out, "arena.CrowdStrip2.png"))
    banner().save(os.path.join(out, "stadium.Banner.png"))
    for name in ("arena.TrussLattice.png", "arena.CrowdStrip1.png", "arena.CrowdStrip2.png", "stadium.Banner.png"):
        im = Image.open(os.path.join(out, name))
        covered = sum(im.getchannel("A").histogram()[9:]) / (im.width * im.height)
        print(f"wrote {name}: {im.width} x {im.height} {im.mode}, {covered:.0%} opaque")
    return 0


if __name__ == "__main__":
    sys.exit(main())
