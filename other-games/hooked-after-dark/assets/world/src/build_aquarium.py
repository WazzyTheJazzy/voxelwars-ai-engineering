"""Aquarium plot set: Plot_Floor, Aquarium_Pedestal, Aquarium_Glass, CollectPad."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *


def plot_floor():
    parts = []
    W, Dp = 40.0, 30.0
    T = 1.6            # border trim width
    # dark base slab (shows through the plank gaps)
    parts.append(box(W - 0.2, Dp - 0.2, 0.8, loc=(0, 0, -0.1), color='wood_dark', bevel=0.02))
    # planks run along Y, staggered seams, nail pairs at every plank end
    inner_w = W - 2 * T
    n = 19
    pw = inner_w / n
    random.seed(2)
    for i in range(n):
        x = -inner_w / 2 + pw * (i + 0.5)
        seam = (-4.0 if i % 2 else 5.0) + random.uniform(-2, 2)
        y0, y1 = -Dp / 2 + T, Dp / 2 - T
        for (a, b) in ((y0, seam), (seam, y1)):
            c = 'wood_light' if (i + (a > y0)) % 3 else 'wood'
            parts.append(box(pw - 0.14, (b - a) - 0.14, 0.35, loc=(x, (a + b) / 2, 0.325), color=c, bevel=0.06))
            for yy in (a + 0.35, b - 0.35):
                for dx in (-0.45, 0.45):
                    parts.append(cyl(0.075, 0.04, loc=(x + dx, yy, 0.5), color='dark_gray', seg=5, bevel=0))
    # border trim beams (mitred look via overlapping corner caps)
    for s in (-1, 1):
        parts.append(box(W - 0.4, T, 0.9, loc=(0, s * (Dp / 2 - T / 2), 0.025), color='wood_dark', bevel=0.12, bseg=2))
        parts.append(box(T, Dp - 2 * T + 0.02, 0.9, loc=(s * (W / 2 - T / 2), 0, 0.025), color='wood_dark',
                         bevel=0.12, bseg=2))
    # corner caps (brass) with rivets + side brass studs
    for sx in (-1, 1):
        for sy in (-1, 1):
            cx, cy = sx * (W / 2 - T / 2), sy * (Dp / 2 - T / 2)
            parts.append(box(T + 0.3, T + 0.3, 1.0, loc=(cx, cy, 0.0), color='brass', bevel=0.16, bseg=3))
            for (dx, dy) in ((-0.5, -0.5), (0.5, -0.5), (-0.5, 0.5), (0.5, 0.5)):
                parts.append(sphere((0.12, 0.12, 0.07), loc=(cx + dx, cy + dy, 0.46), color='brass', seg=8, rings=4))
        for k in range(-3, 4):
            parts.append(sphere((0.2, 0.2, 0.1), loc=(k * 4.6, sx * (Dp / 2 - T / 2), 0.43), color='brass', seg=8,
                                rings=4))
        for k in range(-2, 3):
            parts.append(sphere((0.2, 0.2, 0.1), loc=(sx * (W / 2 - T / 2), k * 4.6, 0.43), color='brass', seg=8,
                                rings=4))
    return finalize('Plot_Floor', parts)


def aquarium_pedestal():
    parts = []
    # round stepped base, waisted column, round collar; rounded-square top the 5x5 tank sits on
    prof = [(0, 0.0), (2.85, 0.0), (3.0, 0.12), (3.0, 0.38), (2.75, 0.5), (2.3, 0.56), (2.0, 0.8),
            (1.55, 1.2), (1.45, 1.6), (1.6, 2.0), (2.1, 2.3), (2.2, 2.42), (0, 2.42)]
    cols = ['wood_dark', 'wood_dark', 'wood_dark', 'wood_dark', 'wood_dark', 'wood', 'wood', 'wood', 'wood', 'wood',
            'wood', 'wood']
    parts.append(lathe(prof, seg=28, colors=cols))
    # brass trims
    parts.append(torus(2.86, 0.1, loc=(0, 0, 0.42), color='brass', seg=28, sides=5))
    parts.append(torus(1.92, 0.09, loc=(0, 0, 0.9), color='brass', seg=24, sides=5))
    parts.append(torus(1.5, 0.09, loc=(0, 0, 1.6), color='brass', seg=24, sides=5))
    parts.append(torus(2.12, 0.1, loc=(0, 0, 2.32), color='brass', seg=24, sides=5))
    # vertical fluting ribs on the column
    for k in range(10):
        a = 2 * math.pi * k / 10
        r = 1.5
        parts.append(box(0.16, 0.16, 0.62, loc=(math.cos(a) * r, math.sin(a) * r, 1.27),
                         rot=(0, 0, math.degrees(a)), color='wood_dark', bevel=0.05))
    # top plate: rounded square, brass edge band, lighter inset top
    parts.append(slab(rsq(5.5, 5.5, 0.6, seg=4), 2.4, 2.75, color='wood_dark'))
    parts.append(slab(rsq(5.6, 5.6, 0.65, seg=4), 2.52, 2.64, color='brass'))
    parts.append(slab(rsq(5.2, 5.2, 0.45, seg=4), 2.75, 3.0, color='wood_light'))
    # brass corner studs on the top
    for sx in (-1, 1):
        for sy in (-1, 1):
            parts.append(sphere((0.2, 0.2, 0.12), loc=(sx * 2.42, sy * 2.42, 2.76), color='brass', seg=8, rings=4))
    # brass feet
    for k in range(6):
        a = D(30 + 60 * k)
        parts.append(sphere((0.32, 0.32, 0.2), loc=(math.cos(a) * 2.7, math.sin(a) * 2.7, 0.14), color='brass',
                            seg=8, rings=4))
    return finalize('Aquarium_Pedestal', parts, smooth=40)


def aquarium_glass():
    parts = []
    S = 5.0
    out = rsq(S - 0.3, S - 0.3, 0.55, seg=4)
    inn = rsq(S - 0.6, S - 0.6, 0.4, seg=4)
    # glass walls
    parts.append(wall(out, inn, 0.35, 4.65, color='ice'))
    # glass floor
    parts.append(slab(inn, 0.3, 0.42, color='ice'))
    # brass base frame and top rim (open top)
    parts.append(wall(rsq(S, S, 0.7, seg=4), rsq(S - 0.55, S - 0.55, 0.42, seg=4), 0.0, 0.42, color='brass',
                      top_color='brass'))
    parts.append(slab(rsq(S - 0.5, S - 0.5, 0.42, seg=4), 0.0, 0.3, color='brass'))
    parts.append(wall(rsq(S, S, 0.7, seg=4), rsq(S - 0.62, S - 0.62, 0.38, seg=4), 4.6, 5.0, color='brass'))
    # corner brass straps
    for sx in (-1, 1):
        for sy in (-1, 1):
            c = Vector((sx, sy, 0)).normalized()
            p = Vector((sx * (S / 2 - 0.62), sy * (S / 2 - 0.62), 2.5)) + c * 0.55 * 1.0
            parts.append(box(0.22, 0.22, 4.3, loc=(p.x, p.y, 2.5), rot=(0, 0, 45), color='brass', bevel=0.05))
    return finalize('Aquarium_Glass', parts, smooth=35)


def star_outline(R, r, n=5, rot=90):
    pts = []
    for k in range(n * 2):
        a = D(rot + 180 * k / n)
        rr = R if k % 2 == 0 else r
        pts.append((rr * math.cos(a), rr * math.sin(a)))
    return pts


def star_slab(R, r, z0, z1, color, n=5):
    """Star prism (non-convex) built as triangle fan from center."""
    pts = star_outline(R, r, n)
    bm = bmesh.new()
    cb = bm.verts.new((0, 0, z0)); ct = bm.verts.new((0, 0, z1))
    vb = [bm.verts.new((x, y, z0)) for x, y in pts]
    vt = [bm.verts.new((x, y, z1)) for x, y in pts]
    m = len(pts)
    for k in range(m):
        k1 = (k + 1) % m
        bm.faces.new((cb, vb[k1], vb[k]))
        bm.faces.new((ct, vt[k], vt[k1]))
        bm.faces.new((vb[k], vb[k1], vt[k1], vt[k]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return from_bm(bm, color)


def collect_pad():
    parts = []
    # base disc with gold rim
    parts.append(lathe([(0, 0.0), (3.85, 0.0), (4.0, 0.15), (4.0, 0.45), (3.8, 0.6), (3.4, 0.6), (3.3, 0.5),
                        (0, 0.5)], seg=32,
                       colors=['gold', 'gold', 'gold', 'gold', 'gold', 'dark_orange', 'dark_orange']))
    # glowing inner disc
    parts.append(cyl(3.3, 0.12, loc=(0, 0, 0.53), color='glow_yellow', seg=32))
    # rim bumps (studs)
    for k in range(16):
        a = 2 * math.pi * k / 16
        parts.append(sphere((0.2, 0.2, 0.12), loc=(math.cos(a) * 3.6, math.sin(a) * 3.6, 0.6), color='yellow',
                            seg=6, rings=3))
    # coin symbol on top
    parts.append(lathe([(0, 0.55), (2.0, 0.55), (2.1, 0.65), (2.1, 0.85), (2.0, 0.92), (0, 0.92)], seg=28,
                       color='gold'))
    parts.append(wall(circle(1.85, 28), circle(1.6, 28), 0.9, 0.97, color='yellow'))
    # reeded coin edge
    n = 72
    reed = [((2.13 if k % 2 == 0 else 2.09) * math.cos(2 * math.pi * k / n),
             (2.13 if k % 2 == 0 else 2.09) * math.sin(2 * math.pi * k / n)) for k in range(n)]
    inner = [(2.0 * math.cos(2 * math.pi * k / n), 2.0 * math.sin(2 * math.pi * k / n)) for k in range(n)]
    parts.append(wall(reed, inner, 0.6, 0.88, color='gold', bevel=0))
    parts.append(star_slab(1.25, 0.55, 0.9, 1.0, 'yellow'))
    return finalize('CollectPad', parts, smooth=35)


BUILDERS = {'Plot_Floor': plot_floor, 'Aquarium_Pedestal': aquarium_pedestal, 'Aquarium_Glass': aquarium_glass,
            'CollectPad': collect_pad}
if __name__ == '__main__':
    run(BUILDERS)
