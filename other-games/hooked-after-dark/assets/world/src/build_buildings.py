"""Stall_Market, Stall_RodShop, Leaderboard_Board.  Front = -Y (open counter / board face)."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from build_props import toy_fish

SIGNS = {}   # name -> dict(center (blender, pre-centering), size (w, h))


def record_signs(o, name):
    """After finalize (origin moved to bbox center) convert recorded sign panel to roblox offsets."""
    ex_path = WORLD + '/src/extra_notes.json'
    ex = json.load(open(ex_path)) if os.path.exists(ex_path) else {}
    s = SIGNS[name]
    c = Vector(s['center']) - Vector(s['bbox_center'])
    entry = ex.get(name, {})
    entry['signPanel'] = {
        'face': 'Front (-Z)',
        'center': [round(c.x, 2), round(c.z, 2), round(c.y, 2)],   # roblox (x, y, z), front = -Z
        'size': [round(s['size'][0], 2), round(s['size'][1], 2)],
    }
    entry['notes'] = s['note']
    ex[name] = entry
    json.dump(ex, open(ex_path, 'w'), indent=1)


def bbox_center(parts):
    xs = [p.matrix_world @ v.co for p in parts for v in p.data.vertices]
    mn = Vector((min(p.x for p in xs), min(p.y for p in xs), min(p.z for p in xs)))
    mx = Vector((max(p.x for p in xs), max(p.y for p in xs), max(p.z for p in xs)))
    return (mn + mx) / 2


def stall(name, stripe_a, stripe_b, trim, contents):
    parts = []
    W, Dd = 14.0, 10.0
    # platform with planks
    parts.append(box(W - 0.4, Dd - 1.2, 0.35, loc=(0, 0.4, 0.175), color='wood_dark', bevel=0.08))
    for i in range(7):
        y = -3.9 + 1.25 * i + 0.4 + 0.1
        parts.append(box(W - 0.6, 1.15, 0.18, loc=(0, y - 0.1, 0.42), color='wood' if i % 2 else 'wood_light',
                         bevel=0.04))
    # posts
    for sx in (-1, 1):
        for (y, h) in ((-3.7, 7.9), (4.5, 9.1)):
            p = box(0.6, 0.6, h, loc=(sx * 6.5, y, h / 2 + 0.3), color='wood', bevel=0.08)
            parts.append(p)
    # back wall (vertical planks)
    for i in range(13):
        x = -6.0 + i * 1.0
        parts.append(box(0.94, 0.25, 8.4, loc=(x, 4.6, 4.5), color='wood_light' if i % 3 else 'wood', bevel=0.04))
    # side half walls
    for sx in (-1, 1):
        parts.append(box(0.25, 7.6, 2.6, loc=(sx * 6.55, 0.4, 1.8), color='wood_light', bevel=0.05))
        parts.append(box(0.4, 7.8, 0.25, loc=(sx * 6.55, 0.4, 3.15), color='wood_dark', bevel=0.05))
    # counter
    parts.append(box(12.4, 1.5, 2.8, loc=(0, -3.4, 1.9), color='wood', bevel=0.06))
    for i in range(12):
        parts.append(box(0.9, 0.12, 2.5, loc=(-5.5 + i * 1.0, -4.18, 1.85), color='wood_light' if i % 2 else 'wood',
                         bevel=0.03))
    parts.append(box(13.0, 1.9, 0.3, loc=(0, -3.45, 3.45), color='wood_dark', bevel=0.08))
    parts.append(box(12.6, 0.2, 0.35, loc=(0, -4.25, 0.55), color=trim, bevel=0.04))
    # awning: striped sloped canopy (back high, front low) + scalloped valance
    y0, z0, y1, z1 = 4.9, 9.4, -4.4, 7.9
    slope = math.degrees(math.atan2(z0 - z1, y0 - y1))
    L = math.hypot(y0 - y1, z0 - z1)
    n = 10
    sw = W / n
    for i in range(n):
        x = -W / 2 + sw * (i + 0.5)
        c = stripe_a if i % 2 == 0 else stripe_b
        parts.append(box(sw + 0.002, L, 0.25, loc=(x, (y0 + y1) / 2, (z0 + z1) / 2), rot=(-slope, 0, 0), color=c))
        # scallop
        sc = cyl(sw / 2, 0.18, loc=(x, y1 - 0.12, z1 - 0.05), rot=(90, 0, 0), color=c, seg=10)
        warp(sc, lambda p, z=z1 - 0.05: Vector((p.x, p.y, min(p.z, z))))
        parts.append(sc)
    parts.append(box(W + 0.1, 0.35, 0.35, loc=(0, y1 + 0.05, z1 + 0.05), color=trim, bevel=0.06))
    parts.append(box(W + 0.1, 0.35, 0.35, loc=(0, y0, z0 + 0.05), color=trim, bevel=0.06))
    # sign board on top of the awning, flat cream front panel
    sw_, sh_ = 8.0, 1.9
    sy, sz = -1.6, 11.0 - 0.3 - sh_ / 2
    parts.append(box(sw_ + 0.6, 0.35, sh_ + 0.6, loc=(0, sy + 0.12, sz), color='wood_dark', bevel=0.1))
    parts.append(box(sw_, 0.12, sh_, loc=(0, sy - 0.1, sz), color='cream'))
    for sx in (-1, 1):
        parts.append(box(0.3, 0.3, 1.6, loc=(sx * 3.2, sy + 0.25, sz - sh_ / 2 - 0.4), color='wood_dark'))
    panel_center = Vector((0, sy - 0.16, sz))
    parts += contents(dict(W=W, counter_top=3.6, y_counter=-3.45))
    c = bbox_center(parts)
    SIGNS[name] = dict(center=tuple(panel_center), bbox_center=tuple(c), size=(sw_, sh_),
                       note='Blank cream sign board on top of the awning. signPanel = center of its flat front face '
                            '(Roblox studs from the origin, face points -Z) and its width x height.')
    o = finalize(name, parts, smooth=35)
    record_signs(o, name)
    return o


def market_contents(k):
    out = []
    ct, yc = k['counter_top'], k['y_counter']
    ice = box(10.6, 1.5, 0.35, loc=(0, yc, ct + 0.1), color='ice')
    subsurf(ice, 1, simple=True)
    jitter(ice, 0.1, 2.0, seed=4, axes=(0.3, 0.3, 1))
    out.append(ice)
    fishes = [(-4.4, 'salmon'), (-2.5, 'sky'), (-0.6, 'orange'), (1.3, 'teal'), (3.2, 'salmon')]
    for i, (x, c) in enumerate(fishes):
        out += toy_fish(1.7, c, loc=(x, yc + (0.1 if i % 2 else -0.15), ct + 0.45), rot=(90 if False else 0, 0, 90 + (i % 2) * 180 - 90))
    # lemon wedges / parsley accents
    for x in (-3.4, 0.4, 2.3):
        out.append(sphere((0.22, 0.3, 0.15), loc=(x, yc - 0.45, ct + 0.32), color='yellow', seg=6, rings=4))
    # crates of fish in front of the counter
    for (x, c) in ((-4.8, 'sky'), (4.6, 'salmon')):
        out.append(box(1.6, 0.9, 0.8, loc=(x, -4.5, 0.75), color='wood', bevel=0.05))
        out.append(box(1.4, 0.7, 0.1, loc=(x, -4.5, 1.1), color='ice'))
        out += toy_fish(1.2, c, loc=(x, -4.5, 1.25), rot=(0, 0, 10))
    # hanging scale from the front awning beam
    hx = 4.6
    out.append(torus(0.12, 0.04, loc=(hx, -4.3, 7.6), rot=(90, 0, 0), color='dark_gray', seg=8, sides=4))
    out.append(cyl(0.04, 1.4, loc=(hx, -4.3, 6.85), color='dark_gray', seg=5))
    out.append(cyl(0.55, 0.25, loc=(hx, -4.3, 5.75), rot=(90, 0, 0), color='red', seg=14))
    out.append(cyl(0.45, 0.06, loc=(hx, -4.44, 5.75), rot=(90, 0, 0), color='white', seg=14))
    out.append(box(0.06, 0.03, 0.4, loc=(hx + 0.08, -4.48, 5.85), rot=(0, 25, 0), color='black'))
    out.append(cyl(0.035, 0.7, loc=(hx, -4.3, 5.15), color='dark_gray', seg=5))
    for a in (0, 120, 240):
        aa = D(a)
        out.append(tube([(hx, -4.3, 4.8), (hx + math.cos(aa) * 0.6, -4.3 + math.sin(aa) * 0.6, 4.25)], 0.025,
                        color='dark_gray', sides=3))
    out.append(lathe([(0, 0), (0.7, 0.0), (0.8, 0.15), (0, 0.15)], seg=12, color='steel', loc=(hx, -4.3, 4.1)))
    out += toy_fish(1.0, 'orange', loc=(hx, -4.3, 4.4), rot=(0, 0, 15))
    # barrel in the back corner
    out.append(lathe([(0, 0), (0.6, 0), (0.72, 0.6), (0.6, 1.4), (0, 1.4)], seg=10, color='wood',
                     loc=(-5.4, 3.6, 0.5)))
    for z in (0.75, 1.55):
        out.append(torus(0.7, 0.05, loc=(-5.4, 3.6, z), color='dark_gray', seg=10, sides=4))
    return out


def rodshop_contents(k):
    out = []
    ct, yc = k['counter_top'], k['y_counter']
    # tackle boxes on the counter
    for (x, c, w) in ((-4.0, 'red', 1.8), (-1.6, 'green', 1.4), (3.6, 'orange', 1.6)):
        out.append(box(w, 0.9, 0.7, loc=(x, yc, ct + 0.35), color=c, bevel=0.08))
        out.append(box(w + 0.05, 0.95, 0.12, loc=(x, yc, ct + 0.55), color='dark_gray'))
        out.append(tube([(x - 0.3, yc, ct + 0.7), (x - 0.3, yc, ct + 0.9), (x + 0.3, yc, ct + 0.9), (x + 0.3, yc, ct + 0.7)],
                        0.06, color='dark_gray', sides=4))
        out.append(box(0.2, 0.04, 0.15, loc=(x, yc - 0.47, ct + 0.45), color='brass'))
    # bobber jar
    out.append(cyl(0.45, 0.9, loc=(1.0, yc, ct + 0.45), color='ice', seg=10))
    for (dx, dz) in ((-0.15, 0.25), (0.15, 0.4), (0.0, 0.65)):
        out.append(sphere(0.17, loc=(1.0 + dx, yc - 0.1, ct + dz), color='red', seg=8, rings=5))
    # rod rack on the back wall: rail + 6 rods standing
    out.append(box(11.0, 0.3, 0.35, loc=(0, 4.25, 6.3), color='wood_dark', bevel=0.05))
    out.append(box(11.0, 0.6, 0.3, loc=(0, 4.1, 0.75), color='wood_dark', bevel=0.05))
    rods = [('wood', 'wood_dark', 'brass'), ('wood_light', 'wood_dark', 'brass'), ('white', 'blue', 'steel'),
            ('black', 'red', 'chrome'), ('wood', 'brass', 'glow_yellow'), ('dark_purple', 'magenta', 'glow_cyan')]
    for i, (blank, grip, accent) in enumerate(rods):
        x = -4.5 + i * 1.8
        out.append(lathe([(0, 0.9), (0.2, 0.9), (0.2, 2.6), (0.13, 2.7), (0.09, 7.6), (0.05, 8.4), (0, 8.4)], seg=8,
                         colors=[grip, grip, grip, blank, blank, blank], loc=(x, 4.0, 0)))
        out.append(cyl(0.3, 0.3, loc=(x, 3.7, 2.9), rot=(90, 0, 0), color=accent, seg=10))
        out.append(torus(0.18, 0.05, loc=(x, 4.0, 6.3), rot=(0, 0, 0), color='brass', seg=8, sides=4))
    # big hanging fish-hook sign-ish decoration on the post
    out.append(tube([(6.5, -4.05, 7.0), (6.5, -4.05, 5.6), (6.5, -4.05, 5.0), (6.0, -4.05, 4.7), (5.6, -4.05, 5.1)],
                    [0.12, 0.12, 0.12, 0.1, 0.0], color='steel', sides=6))
    return out


def stall_market():
    return stall('Stall_Market', 'green', 'white', 'dark_green', market_contents)


def stall_rodshop():
    return stall('Stall_RodShop', 'blue', 'white', 'navy', rodshop_contents)


def leaderboard():
    parts = []
    # posts
    for sx in (-1, 1):
        parts.append(box(1.0, 1.0, 11.4, loc=(sx * 5.5, 0, 5.7), color='wood_dark', bevel=0.1))
        parts.append(lathe([(0, 11.4), (0.55, 11.4), (0.55, 11.6), (0.35, 11.9), (0.0, 12.0)], seg=8,
                           color='brass', loc=(sx * 5.5, 0, 0)))
        parts.append(box(1.1, 1.0, 0.5, loc=(sx * 5.5, 0, 0.25), color='wood_dark', bevel=0.1))
    # board frame + flat front panel (front face at y = -0.45)
    bw, bh = 9.6, 7.6
    bz = 6.3
    parts.append(box(bw + 0.9, 0.7, bh + 0.9, loc=(0, 0.05, bz), color='wood', bevel=0.12, bseg=2))
    parts.append(box(bw, 0.3, bh, loc=(0, -0.3, bz), color='cream'))
    # trim rails between posts
    parts.append(box(10.2, 0.6, 0.4, loc=(0, 0.05, bz - bh / 2 - 0.75), color='wood_dark', bevel=0.06))
    # ornate arched crest with scroll ends + gold emblem
    arch = []
    n = 12
    for i in range(n + 1):
        a = math.pi * i / n
        arch.append((math.cos(a) * 5.4, 0.9 + math.sin(a) * 1.6))
    arch_poly = [(5.4, 0.0)] + arch + [(-5.4, 0.0)]
    parts.append(prism(arch_poly, 0.6, color='wood', loc=(0, 0.05, bz + bh / 2 + 0.45), bevel=0.08))
    inner = []
    for i in range(n + 1):
        a = math.pi * i / n
        inner.append((math.cos(a) * 4.6, 0.85 + math.sin(a) * 1.15))
    parts.append(prism([(4.6, 0.25)] + inner + [(-4.6, 0.25)], 0.2, color='wood_dark', loc=(0, -0.3, bz + bh / 2 + 0.45)))
    for sx in (-1, 1):
        parts.append(torus(0.45, 0.17, loc=(sx * 5.3, -0.05, bz + bh / 2 + 0.75), rot=(90, 0, 0), color='brass', seg=10,
                           sides=5))
    # emblem: gold medallion with a star
    ez = bz + bh / 2 + 2.3
    parts.append(cyl(1.05, 0.35, loc=(0, -0.2, ez), rot=(90, 0, 0), color='gold', seg=18))
    parts.append(torus(1.05, 0.14, loc=(0, -0.2, ez), rot=(90, 0, 0), color='brass', seg=18, sides=5))
    from build_aquarium import star_slab
    st = star_slab(0.75, 0.33, 0, 0.18, 'yellow')
    xf(st, loc=(0, -0.37, ez), rot=(90, 0, 0))
    parts.append(st)
    # little crown on top of the medallion
    for k in range(3):
        x = (k - 1) * 0.45
        parts.append(cone(0.2, 0.5 + (0.15 if k == 1 else 0), loc=(x, -0.2, ez + 0.95), color='gold', seg=5))
    parts.append(box(1.4, 0.3, 0.25, loc=(0, -0.2, ez + 1.0), color='gold'))
    # brass corner brackets + bolts on the frame, cross brace behind the board
    for sx in (-1, 1):
        for sz in (-1, 1):
            cx, cz = sx * (bw / 2 + 0.2), bz + sz * (bh / 2 + 0.2)
            parts.append(box(0.7, 0.08, 0.7, loc=(cx, -0.33, cz), color='brass', bevel=0.03))
            parts.append(sphere((0.09, 0.05, 0.09), loc=(cx, -0.38, cz), color='brass', seg=10, rings=5))
    for k in range(5):
        parts.append(sphere((0.08, 0.05, 0.08), loc=(-4.0 + k * 2.0, -0.33, bz + bh / 2 + 0.25), color='brass', seg=8,
                            rings=4))
        parts.append(sphere((0.08, 0.05, 0.08), loc=(-4.0 + k * 2.0, -0.33, bz - bh / 2 - 0.25), color='brass', seg=8,
                            rings=4))
    for a in (1, -1):
        brace = box(0.35, 0.1, 10.0, loc=(0, 0.44, bz), rot=(0, a * 52, 0), color='wood_dark', bevel=0.03)
        parts.append(brace)
    panel_center = Vector((0, -0.45, bz))
    c = bbox_center(parts)
    SIGNS['Leaderboard_Board'] = dict(center=tuple(panel_center), bbox_center=tuple(c), size=(bw, bh),
                                      note='Flat cream text panel on the front (-Z). signPanel = center of the panel '
                                           'face in Roblox studs from the origin + width x height. The bbox front '
                                           'face is ~0.05 studs in front of the panel, so a SurfaceGui on Face=Front '
                                           'also works.')
    o = finalize('Leaderboard_Board', parts, smooth=35)
    record_signs(o, 'Leaderboard_Board')
    return o


BUILDERS = {'Stall_Market': stall_market, 'Stall_RodShop': stall_rodshop, 'Leaderboard_Board': leaderboard}
if __name__ == '__main__':
    run(BUILDERS)
