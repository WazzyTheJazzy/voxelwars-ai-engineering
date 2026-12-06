"""The Raid: Raid_Chest.  Front = -Y (roblox -Z), up = +Z."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from hd import *
from build_decor import leaf, orient


def raid_chest():
    parts = []
    W, Dp, H = 4.5, 3.0, 2.3       # body
    z0 = 0.25
    LR = Dp / 2                     # lid radius (half cylinder along X)
    # ---- body: horizontal planks
    for i in range(3):
        h = H / 3
        pl = box(W, Dp, h - 0.08, loc=(0, 0, z0 + h * (i + 0.5)), color='wood', bevel=0.06, bseg=2)
        pl['prt'] = [0.2, 0.75, 0.45][i]
        parts.append(pl)
    parts.append(box(W - 0.2, Dp - 0.2, H, loc=(0, 0, z0 + H / 2), color='wood_dark'))  # fills plank gaps
    # ---- lid: half cylinder made of curved slats
    zl = z0 + H
    seg = 8
    for k in range(seg):
        a0 = math.pi * k / seg; a1 = math.pi * (k + 1) / seg
        pts = [(math.cos(a0) * LR, math.sin(a0) * LR), (math.cos(a1) * LR, math.sin(a1) * LR),
               (math.cos(a1) * (LR - 0.3), math.sin(a1) * (LR - 0.3)), (math.cos(a0) * (LR - 0.3), math.sin(a0) * (LR - 0.3))]
        # prism draws in XZ, extrudes along Y -> rotate so the cylinder axis is X
        poly = [(y, z) for (y, z) in pts]
        sl = prism(poly, W - 0.04, color='wood', bevel=0.04, bseg=2)
        sl['prt'] = (k * 0.37) % 1.0
        sl.data.transform(Matrix.Translation((0, 0, zl)) @ Matrix.Rotation(D(90), 4, 'Z'))
        parts.append(sl)
    # lid end caps (wood_dark half discs)
    for s in (-1, 1):
        cap = cyl(LR - 0.05, 0.2, loc=(s * (W / 2 - 0.12), 0, zl), rot=(0, 90, 0), color='wood_dark', seg=24)
        warp(cap, lambda p: Vector((p.x, p.y, max(p.z, zl))))
        parts.append(cap)
    # ---- gold trim: base band, lid rim band, corner posts, two straps over the lid
    parts.append(box(W + 0.2, Dp + 0.2, 0.3, loc=(0, 0, z0 + 0.12), color='gold', bevel=0.05, bseg=2))
    parts.append(box(W + 0.2, Dp + 0.2, 0.26, loc=(0, 0, zl - 0.02), color='gold', bevel=0.05, bseg=2))
    for sx in (-1, 1):
        for sy in (-1, 1):
            parts.append(box(0.32, 0.32, H, loc=(sx * (W / 2 + 0.02), sy * (Dp / 2 + 0.02), z0 + H / 2), color='gold',
                             bevel=0.05, bseg=2))
            parts.append(sphere(0.3, loc=(sx * (W / 2 - 0.15), sy * (Dp / 2 - 0.15), 0.22), color='gold', seg=14, rings=8))
    for sx in (-1.25, 1.25):
        parts.append(torus(LR + 0.04, 0.12, loc=(sx, 0, zl), rot=(90, 0, 90), color='gold', seg=24, sides=8, arc=180))
        parts.append(box(0.36, Dp + 0.12, 0.14, loc=(sx, 0, z0 + 0.15), color='gold', bevel=0.03, bseg=2))
        for sy in (-1, 1):
            parts.append(box(0.36, 0.12, H, loc=(sx, sy * (Dp / 2 + 0.03), z0 + H / 2), color='gold', bevel=0.03, bseg=2))
    # gold rivets on the straps
    for sx in (-1.25, 1.25):
        for z in (z0 + 0.6, z0 + 1.5):
            parts.append(sphere(0.08, loc=(sx, -Dp / 2 - 0.1, z), color='brass', seg=10, rings=5))
    # ---- Lurker-tooth lock: dark teal scale plate + gold ring + big bone tooth as the latch
    fz = zl - 0.3
    plate = prism([(-0.55, -0.7), (0.55, -0.7), (0.65, 0.2), (0, 0.65), (-0.65, 0.2)], 0.16, color='dark_teal', bevel=0.04)
    xf(plate, loc=(0, -Dp / 2 - 0.12, fz))
    parts.append(plate)
    parts.append(torus(0.6, 0.08, loc=(0, -Dp / 2 - 0.2, fz - 0.03), rot=(90, 0, 0), color='gold', seg=24, sides=8))
    parts.append(sphere(0.12, loc=(0, -Dp / 2 - 0.25, fz + 0.35), color='glow_cyan', seg=12, rings=6))
    tooth = tube([(0, -Dp / 2 - 0.3, zl + 0.45), (0, -Dp / 2 - 0.42, zl + 0.0), (0, -Dp / 2 - 0.38, zl - 0.55),
                  (0.0, -Dp / 2 - 0.28, zl - 1.05)], [0.24, 0.22, 0.14, 0.0], sides=12, color='bone')
    sm(tooth, 1)
    parts.append(tooth)
    parts.append(box(0.62, 0.2, 0.28, loc=(0, -Dp / 2 - 0.22, zl + 0.5), color='gold', bevel=0.05, bseg=2))   # hasp
    # ---- seaweed wrapped around the chest (diagonal straps hugging the surface) + dangling fronds
    # two seaweed strands over the lid and down the front/side
    s1 = [(-2.3, -1.62, 0.5), (-1.9, -1.64, 1.4), (-1.3, -1.66, 2.3), (-0.8, -1.2, 3.35), (-0.5, -0.2, 4.08),
          (-0.3, 0.8, 3.75), (-0.1, 1.55, 2.9), (0.2, 1.62, 1.8)]
    s2 = [(2.42, -1.2, 0.6), (2.43, -0.6, 1.5), (2.43, 0.2, 2.4), (2.0, 0.95, 3.6), (1.4, 0.0, 4.08), (0.9, -1.1, 3.45),
          (0.6, -1.66, 2.5), (0.9, -1.64, 1.6)]
    for st, c in ((s1, 'green'), (s2, 'dark_green')):
        parts.append(tube(st, 0.12, sides=7, color=c))
        for k in (1, 3, 6):
            p = Vector(st[k])
            n = Vector((0, -1 if p.y < 0 else 1, 0.4)) if abs(p.y) > 1 else Vector((1 if p.x > 0 else -1, 0, 0.2))
            lf = leaf(0.9, 0.45, 'lime' if k % 2 else 'green', wav=0.06)
            orient(lf, p, n + Vector((0, 0, -0.9)), roll=k)
            parts.append(lf)
    # hanging frond from the lid front edge
    for x in (-1.9, 1.7):
        lf = leaf(1.1, 0.5, 'green', wav=0.08)
        orient(lf, Vector((x, -1.65, zl + 0.05)), (0, -0.25, -1), roll=0.2)
        parts.append(lf)
    # barnacles + a starfish for the sea-salvage look
    for (x, y, z) in [(-1.95, -1.62, 0.8), (1.9, 1.62, 1.1), (2.37, -0.9, 2.0), (-2.37, 0.5, 1.4)]:
        b = lathe([(0, 0), (0.16, 0), (0.12, 0.14), (0.05, 0.14), (0, 0.09)], seg=10, colors=['bone', 'light_gray', 'gray', 'gray'])
        d = Vector((0, -1, 0)) if abs(y) > 1.5 and y < 0 else Vector((0, 1, 0)) if abs(y) > 1.5 else Vector((1 if x > 0 else -1, 0, 0))
        orient(b, Vector((x, y, z)), d)
        parts.append(b)
    star = []
    for k in range(10):
        a = D(90 + 36 * k)
        r = 0.45 if k % 2 == 0 else 0.18
        star.append((math.cos(a) * r, math.sin(a) * r))
    sf = prism(star, 0.1, color='orange', bevel=0.03, bseg=2)
    xf(sf, rot=(0, 0, 0))
    sf.data.transform(Matrix.Translation((1.15, -1.66, 0.95)) @ Matrix.Rotation(D(20), 4, 'Y'))
    parts.append(sf)
    fit(parts, (5, 4.5, 3.5))
    styles = {'wood': ('wood', dict(grain='x', density=2.0, var=0.12)), 'wood_dark': ('wood', dict(grain='z', density=2.0)),
              'gold': ('metal', dict(base=lin('gold'), axis='z', amp=0.12)), 'brass': ('metal', {}),
              'dark_teal': ('skin', dict(axis='z', spots=lin('teal'), spot_scale=12.0, k_back=1.0, k_belly=0.7)),
              'bone': ('grad', dict(axis='z', lo='f0.4', hi='f1.0', k0=0.85, k1=1.1)),
              'glow_cyan': ('glow', {}),
              'green': ('grad', dict(k0=0.6, k1=1.2)), 'dark_green': ('grad', dict(k0=0.6, k1=1.2)),
              'lime': ('grad', dict(k0=0.7, k1=1.2)), 'orange': ('speckle', dict(scale=30.0, dots=lin('yellow'))),
              'light_gray': ('plain', {}), 'gray': ('plain', {})}
    return hd_finalize('Raid_Chest', parts, styles=styles, smooth=40, tex=512, ao=0.45, ao_dist=0.5, normal=True, rough=0.55)


BUILDERS = {'Raid_Chest': raid_chest}
if __name__ == '__main__':
    run(BUILDERS)
