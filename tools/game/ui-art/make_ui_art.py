"""VoxelWars cartoon UI art, drawn by code (experience-designer, UI round step 1, 2026-11-02).

Output, all under T-Interactive/games/voxelwars/art/ui/:

  Tiles (ScaleType.Tile, repeat cleanly: every edge pixel has alpha 0 or wraps):
    StudTile.png      64x64   one rounded stud, white highlight and face, black soft shadow
    Halftone.png      128x128 staggered diamond grid, pure white

  Stretched overlays (white, tinted at run time with ImageColor3 or a UIGradient):
    GlossStripe.png   256x128 diagonal glossy bands; use ScaleType.Crop so the angle stays true
    RayBurst.png      512x512 alternating long and short rays, soft centre; spin it, it is radially clean
    LightBeam.png     64x256  a soft tapered beam, narrow end at the bottom edge
    LightBeamPivot.png 64x512 the same beam in the top half, bottom half empty: a GuiObject rotates around its
                              centre whatever its AnchorPoint, so here the centre is the narrow end
    Sparkle.png       128x128 four-point star with a small halo

  In colour:
    RainbowArc.png    512x256 soft rainbow on transparent

  Icons, 256x256, in the style of the Simulator Icon Pack (thick dark outline, flat two-tone
  shading, a pale underside):
    Icon_Minus, Icon_PurpleGem, Icon_Redo, Icon_Revise, Icon_Armor, Icon_RobuxWhite
    Icon_ChestWood, Icon_ChestGem: the closed chest cropped square from Chest_*_Closed.png (run make_chest.py
    first), for HUD buttons and crate cards, so a small icon does not load a 512 px sprite.

ImageColor3 and UIGradient multiply RGB, so white takes the tint and the black stud shadow stays dark.
Nothing is traced from any game or from the pack; every shape is geometry in this file.
Re-running gives the same pixels. Needs Pillow and numpy.

Usage: python make_ui_art.py [--preview <dir>]
  --preview also writes contact sheets composited the way the UI will use the art, for judging by eye.
"""
import argparse
import math
import os

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.normpath(os.path.join(HERE, "..", "..", "art", "ui"))

OUTLINE = (14, 14, 22)  # the pack's near-black, a touch of navy


# ─── Pixel helpers ───────────────────────────────────────────────────────────


def rgb(hex_string):
    h = hex_string.lstrip("#")
    return tuple(int(h[i : i + 2], 16) for i in (0, 2, 4))


class Canvas:
    """A premultiplied float RGBA layer stack, composited back to front, drawn big and shrunk at the end."""

    def __init__(self, w, h):
        self.w, self.h = w, h
        self.rgb = np.zeros((h, w, 3), dtype=np.float32)
        self.a = np.zeros((h, w), dtype=np.float32)

    def over(self, color, mask, alpha=1.0):
        """Lay a colour through a 0..1 mask. color is an (r, g, b) tuple or an h*w*3 array in 0..255."""
        m = (mask * alpha)[..., None]
        c = np.asarray(color, dtype=np.float32) / 255.0
        self.rgb = c * m + self.rgb * (1 - m)
        self.a = m[..., 0] + self.a * (1 - m[..., 0])

    def image(self, size=None, bleed=None):
        """Shrink in premultiplied space (no fringes), then write unpremultiplied RGB.

        bleed: the RGB written under fully transparent pixels, so Roblox's bilinear filter never pulls
        a stray colour into an edge. Defaults to the outline colour for icons; tiles pass white.
        """
        pm = np.dstack([self.rgb, self.a])
        h, w = pm.shape[:2]
        tw, th = size if size else (w, h)
        if (tw, th) != (w, h):
            chans = []
            for i in range(4):
                im = Image.fromarray(pm[..., i], mode="F").resize((tw, th), Image.LANCZOS)
                chans.append(np.asarray(im, dtype=np.float32))
            pm = np.dstack(chans)
        pm = np.clip(pm, 0, 1)
        a = pm[..., 3]
        safe = np.maximum(a, 1e-4)[..., None]
        col = np.clip(pm[..., :3] / safe, 0, 1)
        fill = np.asarray(bleed if bleed is not None else OUTLINE, dtype=np.float32) / 255.0
        col = np.where((a < 1 / 255.0)[..., None], fill, col)
        out = np.dstack([col, a])
        return Image.fromarray((out * 255 + 0.5).astype(np.uint8), mode="RGBA")


def poly_mask(w, h, pts):
    im = Image.new("L", (w, h), 0)
    ImageDraw.Draw(im).polygon([tuple(p) for p in pts], fill=255)
    return np.asarray(im, dtype=np.float32) / 255.0


def stroke_mask(w, h, pts, width):
    """A thick round-capped, round-jointed polyline."""
    im = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(im)
    r = width / 2
    for a, b in zip(pts, pts[1:]):
        d.line([tuple(a), tuple(b)], fill=255, width=int(width))
    for x, y in pts:
        d.ellipse((x - r, y - r, x + r, y + r), fill=255)
    return np.asarray(im, dtype=np.float32) / 255.0


def dilate(mask, r):
    """Round dilation by convolving with a disc, in the frequency domain (fast at 1024 px)."""
    h, w = mask.shape
    ys, xs = np.ogrid[: h, : w]
    dx = np.minimum(xs, w - xs)
    dy = np.minimum(ys, h - ys)
    disc = (dx * dx + dy * dy <= r * r).astype(np.float32)
    conv = np.fft.irfft2(np.fft.rfft2(mask) * np.fft.rfft2(disc), s=mask.shape)
    return (conv > 0.5).astype(np.float32)


def erode(mask, r):
    return 1.0 - dilate(1.0 - mask, r)


def rounded(mask, r):
    """Round a shape's outer corners: shrink it, then grow it back."""
    return dilate(erode(mask, r), r)


def shift(mask, dx, dy):
    return np.roll(np.roll(mask, dy, axis=0), dx, axis=1)


def vgrad(h, w, top, bottom, y0=0, y1=None):
    """An h*w*3 vertical gradient from top to bottom between rows y0 and y1."""
    y1 = h if y1 is None else y1
    t = np.clip((np.arange(h, dtype=np.float32) - y0) / max(1, y1 - y0), 0, 1)[:, None, None]
    return np.asarray(top, np.float32) * (1 - t) + np.asarray(bottom, np.float32) * t * np.ones((h, w, 1))


def smoothstep(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def blur(mask, r):
    im = Image.fromarray((np.clip(mask, 0, 1) * 255).astype(np.uint8), mode="L")
    return np.asarray(im.filter(ImageFilter.GaussianBlur(r)), dtype=np.float32) / 255.0


def save(im, name):
    os.makedirs(OUT, exist_ok=True)
    path = os.path.join(OUT, name + ".png")
    im.save(path, optimize=True)
    print(f"{name:18s} {im.size[0]:4d}x{im.size[1]:<4d} {os.path.getsize(path):7d} bytes")


# ─── Tiles ───────────────────────────────────────────────────────────────────


def stud_tile():
    """One stud on a 64 px pitch. Lit from the top left: a white rim up there, a black shadow below right."""
    ss = 8
    n = 64 * ss
    size = int(0.62 * n)
    x0 = (n - size) // 2 - ss  # sits a little up and left, the shadow takes the other side
    y0 = (n - size) // 2 - ss
    radius = int(0.24 * size)
    im = Image.new("L", (n, n), 0)
    ImageDraw.Draw(im).rounded_rectangle((x0, y0, x0 + size, y0 + size), radius, fill=255)
    stud = np.asarray(im, dtype=np.float32) / 255.0

    c = Canvas(n, n)
    drop = blur(shift(stud, int(1.6 * ss), int(2.2 * ss)), 1.3 * ss)
    c.over((0, 0, 0), drop, 0.20)  # the soft shadow on the plate
    c.over((255, 255, 255), stud, 0.07)  # the raised face
    inner = shift(erode(stud, int(1.6 * ss)), int(1.2 * ss), int(1.4 * ss))
    c.over((255, 255, 255), stud * (1 - inner), 0.26)  # lit rim, top left
    low = shift(erode(stud, int(1.4 * ss)), -int(1.1 * ss), -int(1.3 * ss))
    c.over((0, 0, 0), stud * (1 - low) * inner, 0.12)  # shade inside the lower right edge
    # Every edge must be empty so the tile repeats with no seam under bilinear filtering.
    edge = np.ones((n, n), dtype=np.float32)
    edge[: ss, :] = edge[-ss:, :] = 0
    edge[:, : ss] = edge[:, -ss:] = 0
    c.rgb *= edge[..., None]
    c.a *= edge
    return c.image((64, 64), bleed=(255, 255, 255))


def halftone():
    """Staggered diamonds, seamless by construction: the lattice wraps at the tile edge."""
    n = 128
    pitch = 16
    half = 5.6
    ys, xs = np.mgrid[0:n, 0:n].astype(np.float32) + 0.5
    best = np.full((n, n), 1e9, dtype=np.float32)
    for row in range(-1, n // pitch + 2):
        for col in range(-1, n // pitch + 2):
            cx = col * pitch + (pitch / 2 if row % 2 else 0)
            cy = row * pitch
            d = np.abs(xs - cx) + np.abs(ys - cy)
            best = np.minimum(best, d)
    # A ~1 px anti-aliased edge along the 45 degree sides.
    mask = np.clip((half - best) / math.sqrt(2) + 0.5, 0, 1)
    c = Canvas(n, n)
    c.over((255, 255, 255), mask)
    return c.image(bleed=(255, 255, 255))


# ─── Stretched overlays ──────────────────────────────────────────────────────


def gloss_stripe():
    """Bands leaning like '/', 18 degrees off vertical. Crop-scaled so a wide header keeps the angle."""
    ss = 4
    w, h = 256 * ss, 128 * ss
    lean = math.tan(math.radians(18))
    ys, xs = np.mgrid[0:h, 0:w].astype(np.float32)
    u = xs / ss + (ys / ss - 64) * lean  # x at mid height, where Crop keeps the visible slice
    bands = [(6, 21), (26, 31), (112, 122), (176, 198), (203, 207)]
    mask = np.zeros((h, w), dtype=np.float32)
    for a, b in bands:
        mask = np.maximum(mask, ((u >= a) & (u <= b)).astype(np.float32))
    c = Canvas(w, h)
    c.over((255, 255, 255), mask, 0.26)
    return c.image((256, 128), bleed=(255, 255, 255))


def ray_burst():
    """Long and short rays, equal steps, nothing past the inscribed circle: a spin never shows a corner."""
    ss = 2
    n = 512 * ss
    ys, xs = np.mgrid[0:n, 0:n].astype(np.float32) + 0.5
    dx, dy = xs - n / 2, ys - n / 2
    r = np.sqrt(dx * dx + dy * dy) / (n / 2)
    th = np.arctan2(dy, dx)
    rays = 16  # 8 long, 8 short
    phase = th * rays / 2
    wave = np.cos(phase * 2)
    which = (np.floor((phase * 2 + math.pi) / (2 * math.pi)) % 2).astype(np.float32)
    ray = smoothstep(-0.35, 0.55, wave)
    reach = 0.98 - 0.22 * which  # odd rays stop short
    fall = np.clip(1 - r / reach, 0, 1) ** 0.75
    alpha = ray * fall * 0.62
    centre = np.exp(-((r / 0.30) ** 2)) * 0.72
    alpha = 1 - (1 - alpha) * (1 - centre)
    alpha *= smoothstep(1.0, 0.94, r)  # guaranteed empty at the edge
    c = Canvas(n, n)
    c.over((255, 255, 255), alpha)
    return c.image((512, 512), bleed=(255, 255, 255))


def rainbow_arc():
    """Seven soft bands on a half disc, ends fading out so it can sit behind anything."""
    ss = 2
    w, h = 512 * ss, 256 * ss
    bands = [rgb(x) for x in ("#FF3B47", "#FF9A2E", "#FFE93B", "#4FE36B", "#35B6FF", "#5A5CFF", "#B85CFF")]
    ys, xs = np.mgrid[0:h, 0:w].astype(np.float32) + 0.5
    dx = xs - w / 2
    dy = ys - h
    r = np.sqrt(dx * dx + dy * dy) / (w / 2)
    outer, inner = 0.97, 0.60
    t = np.clip((outer - r) / (outer - inner), 0, 1) * (len(bands) - 1)
    i0 = np.floor(t).astype(int)
    i1 = np.minimum(i0 + 1, len(bands) - 1)
    f = (t - i0)[..., None]
    f = f * f * (3 - 2 * f)
    pal = np.asarray(bands, dtype=np.float32)
    col = pal[i0] * (1 - f) + pal[i1] * f
    edge = smoothstep(outer + 0.02, outer - 0.035, r) * smoothstep(inner - 0.03, inner + 0.045, r)
    ends = smoothstep(0.0, 0.45, (h - ys) / h)  # both feet fade into the air
    c = Canvas(w, h)
    c.over(col, edge * ends, 0.92)
    return c.image((512, 256), bleed=(255, 255, 255))


def light_beam():
    """Narrow at the bottom (the chest), wide at the top, a hot core, gone before the far end."""
    ss = 4
    w, h = 64 * ss, 256 * ss
    ys, xs = np.mgrid[0:h, 0:w].astype(np.float32) + 0.5
    v = 1 - ys / h  # 0 at the bottom, 1 at the top
    half = 0.24 + 0.74 * v**0.8  # half width as a fraction of half the image
    x = np.abs(xs - w / 2) / (w / 2)
    across = np.exp(-((x / (half * 0.74)) ** 2))
    core = np.exp(-((x / (half * 0.30)) ** 2))
    profile = np.clip(across * 0.66 + core * 0.60, 0, 1)
    along = smoothstep(1.0, 0.45, v) * smoothstep(0.0, 0.04, v)
    profile *= smoothstep(1.0, 0.86, x)  # guaranteed empty at the side edges
    c = Canvas(w, h)
    c.over((255, 255, 255), profile * along)
    return c.image((64, 256), bleed=(255, 255, 255))


def light_beam_pivot():
    """Rotation pivots on a GuiObject's centre, so the narrow end has to be the image's centre."""
    out = Image.new("RGBA", (64, 512), (255, 255, 255, 0))
    out.paste(light_beam(), (0, 0))
    return out


def sparkle():
    ss = 4
    n = 128 * ss
    ys, xs = np.mgrid[0:n, 0:n].astype(np.float32) + 0.5
    dx, dy = np.abs(xs - n / 2) / (n / 2), np.abs(ys - n / 2) / (n / 2)
    r = np.sqrt(dx * dx + dy * dy)
    star = (np.sqrt(dx) + np.sqrt(dy) <= math.sqrt(0.95)).astype(np.float32)
    halo = np.exp(-((r / 0.34) ** 2)) * 0.45 * smoothstep(1.0, 0.7, r)
    c = Canvas(n, n)
    c.over((255, 255, 255), halo)
    c.over((255, 255, 255), star)
    return c.image((128, 128), bleed=(255, 255, 255))


# ─── Icons (drawn at 1024, shrunk to 256) ────────────────────────────────────

ICON = 1024
OUTLINE_R = 66  # the pack's outline is about 6.5% of the icon width
WHITE_TOP = rgb("#FFFFFF")
WHITE_LOW = rgb("#E3EBFF")
UNDER = rgb("#9DB6F6")  # the pale blue underside on the sheet's white icons
UNDER_DARK = rgb("#7E95E0")


def white_icon(body):
    """White face, pale blue underside down and right, thick outline around both."""
    under = np.maximum(body, shift(body, 22, 34))
    under = np.maximum(under, shift(body, 11, 17))
    c = Canvas(ICON, ICON)
    c.over(OUTLINE, dilate(under, OUTLINE_R))
    c.over(vgrad(ICON, ICON, UNDER, UNDER_DARK), under)
    c.over(vgrad(ICON, ICON, WHITE_TOP, WHITE_LOW), body)
    return c.image((256, 256))


def minus():
    w, h = ICON, ICON
    im = Image.new("L", (w, h), 0)
    ImageDraw.Draw(im).rounded_rectangle((104, 402, 900, 590), 94, fill=255)
    return white_icon(np.asarray(im, dtype=np.float32) / 255.0)


def arc_points(cx, cy, r, a0, a1, n=48):
    return [
        (cx + r * math.cos(math.radians(a0 + (a1 - a0) * i / n)), cy + r * math.sin(math.radians(a0 + (a1 - a0) * i / n)))
        for i in range(n + 1)
    ]


def redo():
    """A U-turn: in along the top, around the right side, back along the bottom to a head pointing left."""
    path = [(226, 300)] + [(600, 300)] + arc_points(600, 460, 160, -90, 90) + [(470, 620)]
    body = stroke_mask(ICON, ICON, path, 148)
    head = poly_mask(ICON, ICON, [(506, 400), (506, 840), (130, 620)])
    body = np.maximum(body, rounded(head, 36))
    return white_icon(body)


def revise():
    """Head pointing right along the top, the stem bending around the left side and back along the bottom."""
    path = [(556, 324)] + [(420, 324)] + arc_points(420, 484, 160, -90, -270) + [(784, 644)]
    body = stroke_mask(ICON, ICON, path, 148)
    head = poly_mask(ICON, ICON, [(528, 104), (528, 544), (904, 324)])
    body = np.maximum(body, rounded(head, 36))
    return white_icon(body)


def purple_gem():
    """Tilted brilliant cut: a pale table, two-tone crown facets, a deep pavilion."""
    cx, cy = 512, 512
    tilt = math.radians(-11)

    def t(x, y):
        dx, dy = x - cx, y - cy
        return (cx + dx * math.cos(tilt) - dy * math.sin(tilt), cy + dx * math.sin(tilt) + dy * math.cos(tilt))

    def poly(*pts):
        return poly_mask(ICON, ICON, [t(x, y) for x, y in pts])

    # Silhouette corners and girdle.
    tl, tr = (290, 206), (734, 206)
    gl, gr = (112, 412), (912, 412)
    b = (512, 906)
    g1, g2, g3 = (332, 412), (512, 412), (692, 412)
    m = (512, 206)
    sil = rounded(poly(tl, tr, gr, b, gl), 22)

    c = Canvas(ICON, ICON)
    c.over(OUTLINE, dilate(sil, OUTLINE_R))
    # Pavilion, left to right, dark to light to deep.
    facets = [
        ((gl, g1, b), "#C321DE"),
        ((g1, g2, b), "#E23DF2"),
        ((g2, g3, b), "#B216D2"),
        ((g3, gr, b), "#8A10B6"),
        # Crown.
        ((tl, gl, g1), "#F07BFB"),
        ((tl, g1, m), "#FFA8FF"),
        ((m, g1, g2), "#F663FB"),
        ((m, g2, g3), "#F884FD"),
        ((m, g3, tr), "#E94EF6"),
        ((tr, g3, gr), "#C92ADF"),
    ]
    for pts, col in facets:
        c.over(rgb(col), poly(*pts) * sil)
    # The sheet's gems carry one crisp highlight on the upper left of the crown.
    c.over((255, 255, 255), poly((300, 226), (428, 226), (316, 386), (226, 386)) * sil, 0.55)
    return c.image((256, 256))


def armor():
    """A chunky chestplate from the front, steel like the pack's sword, with a gold collar and hem."""
    w = ICON
    mid = 512
    # The right half, mirrored for the left; shoulders, arm notch, waist.
    half = [
        (mid, 262),  # bottom of the neck scoop
        (610, 232),
        (680, 110),  # neck meets shoulder
        (900, 182),  # shoulder top
        (944, 420),  # shoulder outer corner
        (760, 470),  # under the shoulder
        (700, 900),  # hem, outer
        (mid, 900),  # hem, centre
    ]
    mirrored = [(2 * mid - x, y) for x, y in reversed(half[1:-1])]
    outline_pts = half[1:-1] + [(mid, 900)] + mirrored + [(mid, 262)]
    sil = rounded(poly_mask(w, w, outline_pts), 30)

    steel_lit = rgb("#E2EAF2")
    steel = rgb("#B4C2D1")
    steel_dark = rgb("#8796AB")
    steel_deep = rgb("#667489")
    gold = rgb("#FFC42E")
    gold_dark = rgb("#E8891A")
    gold_lit = rgb("#FFE27A")

    c = Canvas(w, w)
    c.over(OUTLINE, dilate(sil, OUTLINE_R))
    c.over(steel, sil)
    # Right half in shade, the pack's split-tone trick.
    c.over(steel_dark, poly_mask(w, w, [(mid, 0), (w, 0), (w, w), (mid, w)]) * sil)
    # Shoulders: raised pads with their own darker lower edge.
    pad_r = poly_mask(w, w, [(680, 110), (900, 182), (944, 420), (778, 476), (700, 300)])
    pad_l = poly_mask(w, w, [(2 * mid - x, y) for x, y in [(680, 110), (900, 182), (944, 420), (778, 476), (700, 300)]])
    c.over(steel_deep, pad_r * sil)
    c.over(steel_dark, pad_l * sil)
    c.over(steel_lit, poly_mask(w, w, [(344, 110), (180, 170), (146, 300), (324, 262)]) * sil)
    c.over(steel_dark, poly_mask(w, w, [(684, 110), (850, 165), (870, 270), (706, 250)]) * sil, 0.65)
    # Chest plate: a pale pane on the lit side and a soft pec line.
    c.over(steel_lit, poly_mask(w, w, [(330, 322), (470, 322), (470, 570), (292, 500)]) * sil)
    c.over(steel, poly_mask(w, w, [(556, 322), (700, 322), (732, 500), (556, 570)]) * sil)
    # Centre seam.
    c.over(steel_deep, poly_mask(w, w, [(mid - 14, 262), (mid + 14, 262), (mid + 14, 780), (mid - 14, 780)]) * sil)
    # Gold collar following the neck scoop.
    collar_path = [(330, 150), (414, 232), (512, 280), (610, 232), (694, 150)]
    collar = stroke_mask(w, w, collar_path, 76) * sil
    c.over(gold_dark, collar)
    c.over(gold, shift(erode(collar, 4), 0, -12) * collar)
    # Gold hem with a lit top edge.
    hem = poly_mask(w, w, [(280, 776), (744, 776), (760, 960), (264, 960)]) * sil
    c.over(gold, hem)
    c.over(gold_dark, poly_mask(w, w, [(mid, 776), (830, 776), (830, 960), (mid, 960)]) * sil)
    c.over(gold_lit, poly_mask(w, w, [(280, 776), (mid, 776), (mid, 806), (276, 806)]) * sil)
    # Rivets on the pads, gold on a dark socket.
    for rx, ry in ((214, 300), (810, 300)):
        rim = Image.new("L", (w, w), 0)
        ImageDraw.Draw(rim).ellipse((rx - 44, ry - 44, rx + 44, ry + 44), fill=255)
        dot = Image.new("L", (w, w), 0)
        ImageDraw.Draw(dot).ellipse((rx - 28, ry - 32, rx + 28, ry + 24), fill=255)
        c.over(gold_dark, np.asarray(rim, dtype=np.float32) / 255.0 * sil)
        c.over(gold_lit, np.asarray(dot, dtype=np.float32) / 255.0 * sil)
    return c.image((256, 256))


def robux_white():
    """A white rounded hexagon with a square core: reads as Robux on the lime price button (references 33, 36)."""
    w = ICON
    cx, cy = 512, 512

    def hexagon(r):
        return [(cx + r * math.sin(math.radians(60 * i)), cy - r * math.cos(math.radians(60 * i))) for i in range(6)]

    outer = rounded(poly_mask(w, w, hexagon(420)), 56)
    hole_ring = rounded(poly_mask(w, w, hexagon(268)), 30)
    core = np.zeros((w, w), dtype=np.float32)
    im = Image.new("L", (w, w), 0)
    ImageDraw.Draw(im).rounded_rectangle((cx - 92, cy - 92, cx + 92, cy + 92), 24, fill=255)
    core = np.asarray(im, dtype=np.float32) / 255.0
    body = outer * (1 - hole_ring)
    face = np.maximum(body, core)
    under = np.maximum(face, shift(face, 0, 22))

    c = Canvas(w, w)
    c.over(OUTLINE, dilate(outer, 62))
    c.over(OUTLINE, hole_ring)  # the ring reads against the dark, not the button
    c.over(UNDER, under)
    c.over(vgrad(w, w, WHITE_TOP, WHITE_LOW), face)
    return c.image((256, 256))


def chest_icon(colourway):
    """The closed chest, cropped to a square around its opaque pixels and shrunk in premultiplied space."""
    path = os.path.join(OUT, f"Chest_{colourway}_Closed.png")
    arr = np.asarray(Image.open(path).convert("RGBA"), dtype=np.float32) / 255.0
    ys, xs = np.where(arr[..., 3] > 0.02)
    x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
    side = int(max(x1 - x0, y1 - y0)) + 8
    cx, cy = (x0 + x1) // 2, (y0 + y1) // 2
    left, top = int(cx - side // 2), int(cy - side // 2)
    crop = np.zeros((side, side, 4), dtype=np.float32)
    sy0, sy1 = max(top, 0), min(top + side, arr.shape[0])
    sx0, sx1 = max(left, 0), min(left + side, arr.shape[1])
    crop[sy0 - top : sy1 - top, sx0 - left : sx1 - left] = arr[sy0:sy1, sx0:sx1]
    c = Canvas(side, side)
    c.rgb = crop[..., :3] * crop[..., 3:4]
    c.a = crop[..., 3]
    return c.image((256, 256))


# ─── Preview (compositing the art the way the UI will) ───────────────────────


def tile_on(base, tile, size, alpha=1.0, tint=None):
    w, h = base.size
    t = tile.resize((size, size), Image.BILINEAR)
    if tint is not None:
        t = Image.fromarray((np.asarray(t, np.float32) * np.array([*tint, 255]) / 255).astype(np.uint8), "RGBA")
    layer = Image.new("RGBA", (w, h), (255, 255, 255, 0))
    for y in range(0, h, size):
        for x in range(0, w, size):
            layer.paste(t, (x, y))
    if alpha < 1:
        arr = np.asarray(layer, np.float32).copy()
        arr[..., 3] *= alpha
        layer = Image.fromarray(arr.astype(np.uint8), "RGBA")
    return Image.alpha_composite(base, layer)


def grad_rect(w, h, stops):
    ys = np.linspace(0, 1, h)
    arr = np.zeros((h, w, 4), np.uint8)
    arr[..., 3] = 255
    pos = [s[0] for s in stops]
    for i in range(3):
        arr[..., i] = np.interp(ys, pos, [rgb(s[1])[i] for s in stops]).astype(np.uint8)[:, None]
    return Image.fromarray(arr, "RGBA")


def crop_cover(img, w, h):
    s = max(w / img.width, h / img.height)
    r = img.resize((math.ceil(img.width * s), math.ceil(img.height * s)), Image.BILINEAR)
    x, y = (r.width - w) // 2, (r.height - h) // 2
    return r.crop((x, y, x + w, y + h))


def preview(out_dir):
    os.makedirs(out_dir, exist_ok=True)
    load = lambda n: Image.open(os.path.join(OUT, n + ".png")).convert("RGBA")
    stud, half, gloss, ray, arc, beam, spark = [
        load(n) for n in ("StudTile", "Halftone", "GlossStripe", "RayBurst", "RainbowArc", "LightBeam", "Sparkle")
    ]
    sheet = Image.new("RGBA", (980, 760), (40, 72, 88, 255))
    y = 10
    headers = [
        ("blue", [(0, "#00E0F5"), (0.5, "#00A6F7"), (1, "#006FED")], "#94BCF9", "#00337F", 24),
        ("red", [(0, "#FA484B"), (0.45, "#F52329"), (1, "#ED1014")], "#F7989A", "#7A0F12", 24),
        ("lime", [(0, "#F1F104"), (0.5, "#91CF04"), (1, "#25B301")], "#C6F06E", "#0E6100", 24),
    ]
    for _name, stops, lip, dark, tile in headers:
        h = 60
        head = grad_rect(960, h, stops)
        head = tile_on(head, stud, tile)
        head = Image.alpha_composite(head, crop_cover(gloss, 960, h))
        d = ImageDraw.Draw(head)
        d.rectangle((0, h - 7, 960, h - 5), fill=rgb(lip))
        d.rectangle((0, h - 4, 960, h), fill=rgb(dark))
        box = Image.new("RGBA", (966, h + 6), (0, 3, 8, 255))
        box.paste(head, (3, 3))
        sheet.alpha_composite(box, (7, y))
        y += h + 16

    # Cards: lime with rays and studs, yellow, pink, halftone.
    cards = [
        ([(0, "#EDEE00"), (0.5, "#92D619"), (1, "#089800")], False),
        ([(0, "#F6E36D"), (1, "#E3C13C")], False),
        ([(0, "#92FB98"), (1, "#3BDC2A")], False),
        ([(0, "#FF1DE2"), (1, "#EE067F")], True),
        ([(0, "#00C9FE"), (1, "#0258FE")], True),
    ]
    x = 7
    for stops, ht in cards:
        w, h = 180, 210
        card = grad_rect(w, h, stops)
        if ht:
            card = tile_on(card, half, 96, 0.20)
            card = Image.alpha_composite(card, crop_cover(gloss, w, h))
        else:
            card = tile_on(card, stud, 24)
        r = ray.resize((230, 230), Image.BILINEAR)
        rr = Image.new("RGBA", (w, h), (255, 255, 255, 0))
        rr.paste(r, ((w - 230) // 2, 25))
        card = Image.alpha_composite(card, rr)
        box = Image.new("RGBA", (w + 6, h + 6), (0, 3, 8, 255))
        box.paste(card, (3, 3))
        sheet.alpha_composite(box, (x, y))
        x += w + 12
    y += 226

    # Beams, rainbow, sparkles on a dim backdrop.
    dim = Image.new("RGBA", (960, 230), (10, 12, 26, 255))
    dim.alpha_composite(arc.resize((560, 280), Image.BILINEAR).crop((0, 0, 560, 230)), (200, 0))
    tints = [(255, 214, 70), (255, 255, 255), (150, 220, 255)]
    for i, t in enumerate(tints):
        b = beam.resize((90, 210), Image.BILINEAR)
        b = Image.fromarray((np.asarray(b, np.float32) * np.array([*t, 255]) / 255).astype(np.uint8), "RGBA")
        b = b.rotate((-22 + i * 22), expand=True, resample=Image.BILINEAR)
        dim.alpha_composite(b, (360 + i * 60, 10))
    for i, (sx, sy, sz) in enumerate(((60, 40, 64), (130, 110, 40), (820, 60, 72), (900, 150, 36))):
        dim.alpha_composite(spark.resize((sz, sz), Image.BILINEAR), (sx, sy))
    sheet.alpha_composite(dim, (10, y))
    y += 236

    sheet.save(os.path.join(out_dir, "preview_tiles.png"))

    # Icons at the sizes the UI uses, on dark and on lime.
    names = ["Icon_Minus", "Icon_PurpleGem", "Icon_Redo", "Icon_Revise", "Icon_Armor", "Icon_RobuxWhite"]
    ic = Image.new("RGBA", (980, 520), (70, 70, 80, 255))
    for i, n in enumerate(names):
        im = load(n)
        ic.alpha_composite(im.resize((150, 150), Image.LANCZOS), (10 + i * 160, 10))
        ic.alpha_composite(im.resize((64, 64), Image.LANCZOS), (10 + i * 160, 170))
        ic.alpha_composite(im.resize((32, 32), Image.LANCZOS), (84 + i * 160, 170))
    lime = grad_rect(980, 200, [(0, "#EFFE07"), (0.5, "#89FC33"), (1, "#49CC01")])
    for i, n in enumerate(names):
        im = load(n)
        lime.alpha_composite(im.resize((120, 120), Image.LANCZOS), (10 + i * 160, 40))
    ic.alpha_composite(lime, (0, 260))
    ic.save(os.path.join(out_dir, "preview_icons.png"))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--preview")
    args = ap.parse_args()
    save(stud_tile(), "StudTile")
    save(halftone(), "Halftone")
    save(gloss_stripe(), "GlossStripe")
    save(ray_burst(), "RayBurst")
    save(rainbow_arc(), "RainbowArc")
    save(light_beam(), "LightBeam")
    save(light_beam_pivot(), "LightBeamPivot")
    save(sparkle(), "Sparkle")
    save(minus(), "Icon_Minus")
    save(purple_gem(), "Icon_PurpleGem")
    save(redo(), "Icon_Redo")
    save(revise(), "Icon_Revise")
    save(armor(), "Icon_Armor")
    save(robux_white(), "Icon_RobuxWhite")
    for colourway in ("Wood", "Gem"):
        if os.path.exists(os.path.join(OUT, f"Chest_{colourway}_Closed.png")):
            save(chest_icon(colourway), f"Icon_Chest{colourway}")
    if args.preview:
        preview(args.preview)


if __name__ == "__main__":
    main()
