"""VoxelWars Creator Hub store icons, drawn by code (experience-designer, 2026-11-02).

Output, 512x512 PNG under T-Interactive/games/voxelwars/art/ui/store/:
    VIP.png        gold crown on purple
    Gold2x.png     gold coin with "2X" on green, the colour of the pass's card in the Shop (Theme CardGold2x)
    Starter.png    gem and a little cape on warm orange; the cape is the in-world colour of Cape_Starter (#F2A201)

Same family as tools/ui-art/make_ui_art.py, whose helpers this imports: thick dark outline, two-tone shading, one crisp
highlight. Roblox can show pass and product thumbnails cropped to a circle, so the plate is a full-bleed rounded square
and every subject stays inside the inscribed circle (check_safe fails the run if one does not). The only text is "2X",
and it is geometry, not a font. No price or Robux mark anywhere: Roblox rejects images with text resembling a Robux offer.

Nothing is traced from any game or from the Simulator Icon Pack; every shape is geometry in this file.
Re-running gives the same pixels. Needs Pillow and numpy.

Usage: python make_store_icons.py [--preview <dir>]
  --preview writes a contact sheet: each icon at full size, at 150 px as a rounded square and as a circle, and at 64 px.
"""
import argparse
import importlib.util
import math
import os

import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
_spec = importlib.util.spec_from_file_location("make_ui_art", os.path.join(HERE, "make_ui_art.py"))
ui = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(ui)

Canvas, rgb, OUTLINE = ui.Canvas, ui.rgb, ui.OUTLINE
smoothstep, blur, shift = ui.smoothstep, ui.blur, ui.shift

OUT = os.path.normpath(os.path.join(HERE, "..", "..", "art", "ui", "store"))
SIZE = 512
N = 2048  # drawn at 4x and shrunk, as make_ui_art does
K = N / 1024  # every coordinate below is on a 1024 grid
CORNER = 190
OUTLINE_R = 50  # a touch thinner than the 256 px icons: here the subject fills less of the frame's edge
SAFE_RADIUS = 492  # subjects stay inside this circle (the crop is 512 on the same grid)


# ─── Masks on the 1024 grid ──────────────────────────────────────────────────


def poly(*pts):
    return ui.poly_mask(N, N, [(x * K, y * K) for x, y in pts])


def stroke(pts, width):
    return ui.stroke_mask(N, N, [(x * K, y * K) for x, y in pts], width * K)


def polar(cx, cy):
    ys, xs = np.mgrid[0:N, 0:N].astype(np.float32) + 0.5
    dx, dy = xs / K - cx, ys / K - cy
    return np.sqrt(dx * dx + dy * dy), np.arctan2(dy, dx)


def disc(cx, cy, r):
    return (polar(cx, cy)[0] <= r).astype(np.float32)


def rrect(x0, y0, x1, y1, r):
    im = Image.new("L", (N, N), 0)
    ImageDraw.Draw(im).rounded_rectangle((x0 * K, y0 * K, x1 * K - 1, y1 * K - 1), r * K, fill=255)
    return np.asarray(im, dtype=np.float32) / 255.0


def grow(mask, r):
    return ui.dilate(mask, r * K)


def nudge(mask, dx, dy):
    return shift(mask, int(dx * K), int(dy * K))


def star(cx, cy, r):
    """A four-point sparkle, the shape of Sparkle.png."""
    ys, xs = np.mgrid[0:N, 0:N].astype(np.float32) + 0.5
    dx, dy = np.abs(xs / K - cx) / r, np.abs(ys / K - cy) / r
    return (np.sqrt(dx) + np.sqrt(dy) <= 1.0).astype(np.float32)


def grad(*stops, y0=0, y1=1024):
    """An N*N*3 vertical gradient through evenly spaced hex stops, between rows y0 and y1 of the grid."""
    cols = np.array([rgb(s) for s in stops], dtype=np.float32)
    at = np.linspace(0, 1, len(stops))
    ys = np.clip((np.arange(N, dtype=np.float32) / K - y0) / (y1 - y0), 0, 1)
    row = np.stack([np.interp(ys, at, cols[:, i]) for i in range(3)], axis=1)
    return np.broadcast_to(row[:, None, :], (N, N, 3)).astype(np.float32)


# ─── The plate and the finish ────────────────────────────────────────────────


def plate(stops):
    """A bright rounded square: a vertical gradient, soft rays, a glow behind the subject, darker toward the corners."""
    c = Canvas(N, N)
    body = rrect(0, 0, 1024, 1024, CORNER)
    c.over(grad(*stops), body)
    r, th = polar(512, 512)
    rays = smoothstep(-0.12, 0.18, np.cos(th * 12))
    c.over((255, 255, 255), rays * smoothstep(640, 150, r) * body, 0.17)
    c.over((255, 255, 255), np.exp(-((r / 330) ** 2)) * body, 0.46)
    c.over(rgb(stops[-1]), smoothstep(400, 760, r) * body, 0.55)
    return c, body


def lay_outline(c, body, silhouette, shadow):
    """A soft drop shadow on the plate, then the thick dark outline around the subject. Returns the outlined shape."""
    outlined = ui.erode(grow(silhouette, OUTLINE_R + 14), 14 * K)  # closes the hair-thin slits between spikes
    c.over(rgb(shadow), blur(nudge(outlined, 0, 22), 14 * K) * body, 0.42)
    c.over(OUTLINE, outlined)
    return outlined


def sparkles(c, *rows):
    for cx, cy, r in rows:
        c.over((255, 255, 255), star(cx, cy, r))


def finish(c, stops):
    return c.image((SIZE, SIZE), bleed=rgb(stops[len(stops) // 2]))


def check_safe(name, shapes):
    """Everything drawn over the plate has to survive Roblox's circular crop."""
    r, _ = polar(512, 512)
    reach = max(float(r[shape > 0.5].max()) for shape in shapes)
    assert reach <= SAFE_RADIUS, f"{name}: reaches {reach:.0f} on the 1024 grid, the safe circle is {SAFE_RADIUS}"
    print(f"{name:8s} subject reaches {reach:3.0f} of {SAFE_RADIUS}")


# ─── VIP: a gold crown ───────────────────────────────────────────────────────

GOLD_LIT = "#FFE97A"
GOLD_TOP = "#FFDB4D"
GOLD = "#FFB81F"
GOLD_SHADE = "#F09A16"
GOLD_DARK = "#C96F0C"
GOLD_INK = "#A3540A"


def vip():
    stops = ("#D65CFF", "#9A2BF0", "#5B12C4")
    c, body = plate(stops)

    tips = [(160, 392), (334, 284), (512, 212), (690, 284), (864, 392)]
    valleys = [(300, 572), (432, 536), (592, 536), (724, 572)]
    feet = [(238, 700), (786, 700)]
    spikes = poly(feet[0], tips[0], valleys[0], tips[1], valleys[1], tips[2], valleys[2], tips[3], valleys[3], tips[4], feet[1])

    half, top, bottom, sag = 280, 668, 816, 34
    us = np.linspace(-1, 1, 41)
    edge_top = [(512 + u * half, top + sag * (1 - u * u)) for u in us]
    edge_low = [(512 + u * half, bottom + sag * (1 - u * u)) for u in us[::-1]]
    band = ui.rounded(poly(*edge_top, *edge_low), 18 * K)

    balls = [disc(x, y, 50) for x, y in tips]
    sil = np.maximum(spikes, band)
    for ball in balls:
        sil = np.maximum(sil, ball)

    lay_outline(c, body, sil, "#2A0870")
    c.over(grad(GOLD_LIT, GOLD_TOP, GOLD, y0=200, y1=720), spikes)

    # Each spike is lit on its left and shaded on its right, from the same light as the UI icons.
    rights = [valleys[0], valleys[1], valleys[2], valleys[3], feet[1]]
    for tip, right in zip(tips, rights):
        c.over(rgb(GOLD_SHADE), poly(tip, right, (right[0], 720), (tip[0], 720)) * spikes, 0.9)
        c.over((255, 255, 255), stroke([(tip[0] - 16, tip[1] + 74), (tip[0] - 40, tip[1] + 182)], 24) * spikes, 0.62)

    # The band: an inked seam, a lit top edge, a hard lower lip like the UI's buttons.
    c.over(rgb(GOLD_INK), grow(band, 13) * spikes)
    c.over(grad("#FFD23F", "#F5A01A", y0=670, y1=860), band)
    c.over(rgb(GOLD_LIT), band * (1 - nudge(band, 0, 18)))
    c.over(rgb(GOLD_DARK), band * (1 - nudge(band, 0, -28)))

    for ball, (x, y) in zip(balls, tips):
        c.over(grad(GOLD_LIT, GOLD, y0=y - 50, y1=y + 50), ball)
        c.over(rgb(GOLD_SHADE), ball * (1 - nudge(ball, -14, -14)))
        c.over((255, 255, 255), disc(x - 16, y - 18, 13))

    # Jewels: one ruby in the middle of the band, an aquamarine stud either side.
    mid_y = (top + bottom) / 2 + sag - 2
    ruby_pts = [(512, mid_y - 60), (574, mid_y), (512, mid_y + 60), (450, mid_y)]
    ruby = ui.rounded(poly(*ruby_pts), 6 * K)
    c.over(OUTLINE, grow(ruby, 15))
    c.over(rgb("#F0213E"), ruby)
    c.over(rgb("#B30F2E"), poly((512, mid_y), (574, mid_y), (512, mid_y + 60)) * ruby)
    c.over(rgb("#FF6F7E"), poly((512, mid_y - 60), (512, mid_y), (450, mid_y)) * ruby)
    c.over((255, 255, 255), poly((498, mid_y - 36), (512, mid_y - 42), (492, mid_y - 8), (476, mid_y - 8)) * ruby, 0.85)
    for x in (512 - 158, 512 + 158):
        u = (x - 512) / half
        y = (top + bottom) / 2 + sag * (1 - u * u) - 4
        stud = disc(x, y, 31)
        c.over(OUTLINE, grow(stud, 12))
        c.over(grad("#7FE4FF", "#1F9BE0", y0=y - 31, y1=y + 31), stud)
        c.over((255, 255, 255), disc(x - 9, y - 10, 9))

    sparkles(c, (818, 196, 64), (196, 214, 40))
    check_safe("VIP", [grow(sil, OUTLINE_R), star(818, 196, 64), star(196, 214, 40)])
    return finish(c, stops)


# ─── Gold2x: a coin with 2X ──────────────────────────────────────────────────


def gold2x():
    stops = ("#B5FFA8", "#62E85C", "#16B52A")
    c, body = plate(stops)

    cx, cy, R = 505, 500, 372
    face = disc(cx, cy, R)
    edge = np.maximum(np.maximum(face, nudge(face, 8, 13)), nudge(face, 16, 26))
    lay_outline(c, body, edge, "#0A5A14")
    c.over(grad("#D07A10", "#8F4A08", y0=200, y1=900), edge)

    r, th = polar(cx, cy)
    c.over(grad("#FFC42E", "#EE9614", y0=120, y1=880), face)
    ring = face * (r > R - 62).astype(np.float32)
    c.over(rgb("#CC7410"), smoothstep(0.45, 0.7, np.cos(th * 36)) * ring, 0.8)  # the reeded edge
    c.over(rgb("#FFEE9A"), smoothstep(0.1, 0.9, np.cos(th + math.radians(125))) * ring, 0.8)  # lit from the top left
    groove = (r <= R - 62).astype(np.float32)
    c.over(rgb(GOLD_INK), groove)
    inner = (r <= R - 76).astype(np.float32)
    c.over(grad("#FFE55F", "#FFCB33", "#F7AE1C", y0=180, y1=830), inner)
    c.over((255, 255, 255), poly((230, 470), (470, 150), (590, 150), (290, 560)) * inner, 0.24)
    c.over((255, 255, 255), poly((340, 620), (660, 180), (700, 190), (380, 650)) * inner, 0.16)

    # "2X" as thick round strokes, tilted a little, white over a pale blue underside like the UI's white icons.
    tilt = math.radians(-7)
    px, py = cx, cy

    def t(x, y):
        x, y = px + (x - px) * 0.94, py + (y - py) * 0.94
        dx, dy = x - px, y - py
        return (px + dx * math.cos(tilt) - dy * math.sin(tilt), py + dx * math.sin(tilt) + dy * math.cos(tilt))

    width = 100
    two = [t(x, y) for x, y in ui.arc_points(332, 400, 94, -180, 22, 40)]
    two += [t(226, 636), t(446, 636)]
    cross_a = [t(556, 316), t(778, 636)]
    cross_b = [t(778, 316), t(556, 636)]
    letters = np.maximum(np.maximum(stroke(two, width), stroke(cross_a, width)), stroke(cross_b, width))
    under = np.maximum(np.maximum(letters, nudge(letters, 3, 8)), nudge(letters, 6, 16))
    c.over(OUTLINE, grow(under, 30))
    c.over(grad("#9DB6F6", "#7E95E0", y0=280, y1=700), under)
    c.over(grad("#FFFFFF", "#E3EBFF", y0=270, y1=690), letters)

    sparkles(c, (812, 196, 58), (186, 800, 34))
    check_safe("Gold2x", [grow(edge, OUTLINE_R), star(812, 196, 58), star(186, 800, 34)])
    return finish(c, stops)


# ─── Starter: a gem and a little cape ────────────────────────────────────────

CAPE = "#F2A201"  # MetaConfig Cape_Starter.Color, what the cape looks like in the world
CAPE_LIT = "#FFCB45"
CAPE_SHADE = "#D98500"
CAPE_DEEP = "#B56D00"
COLLAR = "#A85400"
COLLAR_LIT = "#D97C0E"
CLASP = "#E23DF2"


def gem_points(scale, ox, oy, tilt_degrees=-11):
    """The cut of Icon_PurpleGem (make_ui_art.purple_gem), placed anywhere. Returns a point transform."""
    tilt = math.radians(tilt_degrees)

    def t(x, y):
        dx, dy = (x - 512) * scale, (y - 556) * scale
        return (ox + dx * math.cos(tilt) - dy * math.sin(tilt), oy + dx * math.sin(tilt) + dy * math.cos(tilt))

    return t


def bezier(p0, p1, p2, n=24):
    return [
        ((1 - u) ** 2 * p0[0] + 2 * (1 - u) * u * p1[0] + u * u * p2[0], (1 - u) ** 2 * p0[1] + 2 * (1 - u) * u * p1[1] + u * u * p2[1])
        for u in np.linspace(0, 1, n + 1)
    ]


def starter():
    stops = ("#FFB347", "#FF7E1F", "#E5400B")
    c, body = plate(stops)

    # An open cloak seen from the front: two panels hanging from a popped collar, the dark lining showing between them,
    # a scalloped hem with a pale trim. Front on, with the lining, is what makes it a cape and not a skirt at 150 px.
    hem_l, hem_r = (126, 650), (736, 748)

    def hem_at(u):
        x = hem_l[0] + (hem_r[0] - hem_l[0]) * u
        y = hem_l[1] + (hem_r[1] - hem_l[1]) * u
        return (x, y + 50 * abs(math.sin(u * 3 * math.pi)))

    hem = [hem_at(u) for u in np.linspace(0, 1, 61)]
    left_side = bezier((236, 284), (190, 450), hem_l)
    right_side = bezier(hem_r, (640, 450), (576, 284))
    cloak = ui.rounded(poly(*left_side, *hem, *right_side), 12 * K)

    neck_x, clasp_y = 406, 286
    wing_l = ui.rounded(poly((neck_x, clasp_y), (300, 150), (232, 170), (216, 300), (330, 336)), 12 * K)
    wing_r = ui.rounded(poly((neck_x, clasp_y), (512, 150), (580, 170), (596, 300), (482, 336)), 12 * K)
    wings = np.maximum(wing_l, wing_r)

    t = gem_points(0.52, 702, 628)
    gem_sil = ui.rounded(
        ui.poly_mask(N, N, [(x * K, y * K) for x, y in (t(290, 206), t(734, 206), t(912, 412), t(512, 906), t(112, 412))]),
        12 * K,
    )

    sil = np.maximum(np.maximum(cloak, wings), gem_sil)
    lay_outline(c, body, sil, "#8A2404")

    # The two panels, in the row's colour: the left lobe lit, the right side shaded, folds running to the hem's dips.
    dip1, dip2 = hem_at(1 / 3), hem_at(2 / 3)
    c.over(rgb(CAPE), cloak)
    c.over(rgb(CAPE_LIT), poly((236, 284), (318, 320), (dip1[0] - 22, dip1[1]), hem_l, (150, 500)) * cloak)
    c.over(rgb(CAPE_SHADE), poly((492, 320), (620, 280), (800, 770), (dip2[0] + 22, dip2[1])) * cloak)
    c.over(rgb(CAPE_DEEP), poly((302, 330), (326, 330), (dip1[0] + 2, dip1[1] + 8), (dip1[0] - 42, dip1[1] + 8)) * cloak)
    c.over((255, 255, 255), stroke([(226, 372), (188, 520)], 22) * cloak, 0.6)

    # The hem trim follows the scallops; a thin darker seam keeps it apart from the cloth at small sizes.
    c.over(rgb(CAPE_DEEP), cloak * (1 - nudge(cloak, 0, -52)))
    trim = cloak * (1 - nudge(cloak, 0, -40))
    c.over(rgb("#FFF1C4"), trim)
    c.over(rgb("#E8CF94"), trim * (1 - nudge(cloak, 0, -14)))

    # The lining between the panels, dark at the neck, and the panels' pale front edges either side of it.
    gap_l, gap_r = hem_at(0.40), hem_at(0.64)
    lining = poly((neck_x, clasp_y), (gap_r[0], gap_r[1] + 70), (gap_l[0], gap_l[1] + 70)) * cloak
    c.over(grad("#5E1006", "#B02E14", y0=clasp_y, y1=790), lining)
    for foot in (gap_l, gap_r):
        c.over(rgb("#FFF1C4"), stroke([(neck_x, clasp_y), (foot[0], foot[1] + 6)], 22) * cloak)

    # The popped collar and its clasp.
    c.over(OUTLINE, grow(wings, 12) * np.maximum(cloak, wings))
    c.over(rgb(COLLAR_LIT), wing_l)
    c.over(rgb(COLLAR), wing_r)
    c.over(rgb("#FFB23A"), wing_l * (1 - nudge(wing_l, 0, 20)))
    c.over(rgb(COLLAR_LIT), wing_r * (1 - nudge(wing_r, 0, 20)))
    clasp = ui.rounded(poly((neck_x, clasp_y - 56), (neck_x + 56, clasp_y), (neck_x, clasp_y + 56), (neck_x - 56, clasp_y)), 5 * K)
    c.over(OUTLINE, grow(clasp, 13))
    c.over(rgb(CLASP), clasp)
    c.over(rgb("#FFA8FF"), poly((neck_x, clasp_y - 56), (neck_x, clasp_y), (neck_x - 56, clasp_y)) * clasp)
    c.over(rgb("#A814C4"), poly((neck_x, clasp_y), (neck_x + 56, clasp_y), (neck_x, clasp_y + 56)) * clasp)

    # The gem, in front, in the facets of Icon_PurpleGem so it reads as the game's gems.
    def facet(*pts):
        return ui.poly_mask(N, N, [(x * K, y * K) for x, y in (t(*p) for p in pts)])

    c.over(OUTLINE, grow(gem_sil, OUTLINE_R))
    tl, tr, gl, gr, b = (290, 206), (734, 206), (112, 412), (912, 412), (512, 906)
    g1, g2, g3, m = (332, 412), (512, 412), (692, 412), (512, 206)
    for pts, col in (
        ((gl, g1, b), "#C321DE"),
        ((g1, g2, b), "#E23DF2"),
        ((g2, g3, b), "#B216D2"),
        ((g3, gr, b), "#8A10B6"),
        ((tl, gl, g1), "#F07BFB"),
        ((tl, g1, m), "#FFA8FF"),
        ((m, g1, g2), "#F663FB"),
        ((m, g2, g3), "#F884FD"),
        ((m, g3, tr), "#E94EF6"),
        ((tr, g3, gr), "#C92ADF"),
    ):
        c.over(rgb(col), facet(*pts) * gem_sil)
    c.over((255, 255, 255), facet((300, 226), (428, 226), (316, 386), (226, 386)) * gem_sil, 0.6)

    sparkles(c, (800, 326, 58), (150, 330, 34))
    check_safe("Starter", [grow(sil, OUTLINE_R), star(800, 326, 58), star(150, 330, 34)])
    return finish(c, stops)


# ─── Preview ─────────────────────────────────────────────────────────────────


def circle_crop(im):
    mask = Image.new("L", (im.width * 4, im.height * 4), 0)
    ImageDraw.Draw(mask).ellipse((0, 0, mask.width - 1, mask.height - 1), fill=255)
    mask = mask.resize(im.size, Image.LANCZOS)
    out = im.copy()
    alpha = np.asarray(out.getchannel("A"), dtype=np.float32) * np.asarray(mask, dtype=np.float32) / 255.0
    out.putalpha(Image.fromarray(alpha.astype(np.uint8), mode="L"))
    return out


def preview(out_dir, icons):
    os.makedirs(out_dir, exist_ok=True)
    sheet = Image.new("RGBA", (3 * 528 + 16, 528 + 340), (232, 234, 240, 255))
    dark = Image.new("RGBA", (sheet.width, 340), (27, 36, 48, 255))
    sheet.alpha_composite(dark, (0, 528))
    for i, im in enumerate(icons):
        x = 16 + i * 528
        sheet.alpha_composite(im, (x, 8))
        small = im.resize((150, 150), Image.LANCZOS)
        sheet.alpha_composite(small, (x, 546))
        sheet.alpha_composite(circle_crop(small), (x + 170, 546))
        sheet.alpha_composite(im.resize((64, 64), Image.LANCZOS), (x + 340, 546))
        sheet.alpha_composite(circle_crop(im).resize((150, 150), Image.LANCZOS), (x + 170, 706))
    sheet.save(os.path.join(out_dir, "store_icons.png"))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--preview")
    args = ap.parse_args()
    os.makedirs(OUT, exist_ok=True)
    icons = []
    for name, draw in (("VIP", vip), ("Gold2x", gold2x), ("Starter", starter)):
        im = draw()
        path = os.path.join(OUT, name + ".png")
        im.save(path, optimize=True)
        print(f"{name:8s} {im.width}x{im.height} {os.path.getsize(path):7d} bytes")
        icons.append(im)
    if args.preview:
        preview(args.preview, icons)


if __name__ == "__main__":
    main()
