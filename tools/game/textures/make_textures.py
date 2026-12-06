"""VoxelWars block textures (experience-designer). v1 2026-10-29: original 16x16 pixel art drawn in code.
v2 2026-10-29 (architecture-fidelity rev 1 section 1 + rev 2 section B): pack colour cells where the mc_pack has the
block (Aiden's decision to reuse the pack as is), our seeded art for the rest; a stud colour layer and block seam at 512
(strong since look pass 2, 2026-11-02); a 512 normal map (studs + block-edge bevel + pixel relief, OpenGL +Y green up) and a
256 roughness map per MaterialVariant.

    python -P make_textures.py <out_dir> [--pack <mc_pack dir>] [--stud-grid 2] [--only VW_Stone,VW_Grass] [--colour-only]

Writes <out_dir>/16/<Name>.png (16-px colour source), 512/<Name>.png (colour v2, upload), normal/<Name>_n.png,
rough/<Name>_r.png, manifest.json (asset, block, BaseMaterial, role, source, files) and sheet.png (board).
The pack is read only as PNG pixels (no pack script runs). Same seeds as v1, so our art is unchanged.
"""
import json
import os
import random
import sys

from PIL import Image

N = 16
TEX = {}
NOTES = {}


def rgb(h):
    h = h.lstrip('#')
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def sh(c, f):
    """Scale a colour: f < 1 darker, f > 1 lighter (towards white)."""
    if f <= 1:
        return tuple(max(0, min(255, int(v * f))) for v in c)
    return tuple(max(0, min(255, int(v + (255 - v) * (f - 1)))) for v in c)


def new(c=(0, 0, 0)):
    return [[c for _ in range(N)] for _ in range(N)]


def noise(base, tones, rng, weights=None):
    """Per-pixel pick from shade factors around base."""
    pal = [sh(base, t) for t in tones]
    g = new()
    for y in range(N):
        for x in range(N):
            g[y][x] = rng.choices(pal, weights=weights)[0]
    return g


def put(name, g, note=''):
    TEX[name] = g
    if note:
        NOTES[name] = note


def rect(g, x0, y0, x1, y1, c):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if 0 <= x < N and 0 <= y < N:
                g[y][x] = c


def R(name):
    return random.Random(name)


# ── earth ────────────────────────────────────────────────────────────────────────────────────
def dirt(rng, base=rgb('#8a5a35')):
    g = noise(base, [0.78, 0.9, 1.0, 1.0, 1.1], rng)
    for _ in range(7):
        x, y = rng.randrange(N), rng.randrange(N)
        g[y][x] = sh(base, 0.6)
    for _ in range(4):
        x, y = rng.randrange(N), rng.randrange(N)
        g[y][x] = sh(rgb('#a7a9b2'), 0.9)
    return g


put('Dirt', dirt(R('Dirt')))
GRASS = rgb('#62b83c')
g = noise(GRASS, [0.8, 0.9, 1.0, 1.0, 1.12], R('GrassTop'))
for _ in range(10):
    x, y = R('gt2').randrange(N), R('gt3').randrange(N)
put('GrassTop', g, 'top face of Grass (a Texture on the Top face)')
g = dirt(R('GrassSideDirt'))
rng = R('GrassSide')
for x in range(N):
    depth = 3 + (1 if rng.random() < 0.5 else 0) + (2 if rng.random() < 0.18 else 0)
    for y in range(depth):
        g[y][x] = sh(GRASS, rng.choice([0.82, 0.92, 1.0, 1.08]))
    g[depth][x] = sh(GRASS, 0.62) if rng.random() < 0.6 else g[depth][x]
put('GrassSide', g, 'MaterialVariant for Grass blocks (sides); the top is GrassTop')
put('Sand', noise(rgb('#e2cf94'), [0.9, 0.96, 1.0, 1.0, 1.06], R('Sand')))
g = noise(rgb('#8f8a86'), [0.75, 0.9, 1.0, 1.1], R('Gravel'))
rng = R('Gravel2')
for _ in range(9):
    x, y = rng.randrange(N - 1), rng.randrange(N - 1)
    c = sh(rgb(rng.choice(['#a39e98', '#6e6a66', '#b8b1a6'])), 1.0)
    rect(g, x, y, x + 1, y + 1, c)
    g[y + 1][x + 1] = sh(c, 0.7)
put('Gravel', g)
g = noise(rgb('#f4f8fc'), [0.94, 0.98, 1.0, 1.0, 1.0], R('Snow'))
for _ in range(5):
    x, y = R('sn').randrange(N), R('sn2').randrange(N)
rng = R('Snow3')
for _ in range(6):
    g[rng.randrange(N)][rng.randrange(N)] = rgb('#d6e6f5')
put('Snow', g, 'Spleef floor')

# ── stone family ─────────────────────────────────────────────────────────────────────────────
STONE = rgb('#8e9097')


def stone(rng):
    g = noise(STONE, [0.84, 0.92, 1.0, 1.0, 1.06], rng)
    for _ in range(5):  # short dark cracks
        x, y = rng.randrange(1, N - 3), rng.randrange(1, N - 1)
        for i in range(rng.randint(2, 3)):
            g[y][x + i] = sh(STONE, 0.72)
    return g


put('Stone', stone(R('Stone')))
# cobblestone: rounded stones, dark gaps
g = new(sh(STONE, 0.55))
rng = R('Cobble')
stones = [(0, 0, 5, 4), (6, 0, 10, 3), (11, 0, 15, 4), (0, 5, 3, 9), (4, 4, 9, 8), (10, 5, 15, 9), (0, 10, 6, 15), (7, 9, 11, 13),
          (12, 10, 15, 15), (7, 14, 11, 15)]
for (x0, y0, x1, y1) in stones:
    c = sh(STONE, rng.choice([0.9, 1.0, 1.08, 0.96]))
    rect(g, x0, y0, x1 - 1, y1 - 1, c)
    rect(g, x0, y0, x1 - 1, y0, sh(c, 1.18))
    rect(g, x0, y1 - 1, x1 - 1, y1 - 1, sh(c, 0.8))
    g[y0][x0] = sh(STONE, 0.55)
put('Cobble', g)
# stone bricks: two courses of 8 px, offset joints, bevelled
def bricks(base, mortar, rows, rng, bevel=True, h=None):
    g = new(mortar)
    h = h or N // rows
    for r in range(rows):
        y0 = r * h
        off = 0 if r % 2 == 0 else (N // 4 if rows > 2 else N // 2)
        w = N // 2 if rows <= 2 else N // 2
        for k in range(-1, 3):
            x0 = k * w + off
            c = sh(base, rng.choice([0.94, 1.0, 1.04]))
            for y in range(y0, y0 + h - 1):
                for x in range(x0, x0 + w - 1):
                    if 0 <= x < N:
                        g[y][x] = sh(c, rng.choice([0.95, 1.0, 1.0, 1.04]))
            if bevel:
                for x in range(max(0, x0), min(N, x0 + w - 1)):
                    g[y0][x] = sh(c, 1.15)
                    g[y0 + h - 2][x] = sh(c, 0.82)
    return g


put('StoneBricks', bricks(STONE, sh(STONE, 0.58), 2, R('StoneBricks')), 'hub paths and stall walls')
put('Brick', bricks(rgb('#a94a3a'), rgb('#bdb6aa'), 4, R('Brick'), bevel=False))
g = noise(rgb('#ebe6dc'), [0.95, 1.0, 1.0, 1.02], R('Quartz'))
for i in range(N):
    g[0][i] = g[i][0] = sh(rgb('#ebe6dc'), 1.1)
    g[N - 1][i] = g[i][N - 1] = sh(rgb('#ebe6dc'), 0.86)
put('Quartz', g)
g = noise(rgb('#e3dea6'), [0.9, 0.96, 1.0, 1.04], R('EndStone'))
rng = R('EndStone2')
for _ in range(7):
    x, y = rng.randrange(N - 1), rng.randrange(N - 1)
    g[y][x] = rgb('#b9b27a')
    g[y][x + 1] = rgb('#cbc48c')
put('EndStone', g, 'Bed Wars defence block ("End Stone" in Blocks.luau)')
g = noise(rgb('#1d1530'), [0.8, 1.0, 1.0, 1.2], R('Obsidian'))
rng = R('Obsidian2')
for _ in range(5):
    x, y = rng.randrange(N - 3), rng.randrange(N)
    for i in range(3):
        g[y][x + i] = rgb('#4b2f7a') if i != 1 else rgb('#6b46a6')
put('Obsidian', g)
g = noise(rgb('#3a3a40'), [0.55, 0.8, 1.0, 1.25, 1.5], R('Bedrock'), [2, 3, 3, 2, 1])
put('Bedrock', g)
g = noise(rgb('#a5634b'), [0.92, 1.0, 1.0, 1.05], R('Clay'))
put('Clay', g, 'Hardened Clay')

# ores (stone + clusters)
def ore(name, gem, dark):
    g = stone(R(name + 'base'))
    rng = R(name)
    spots = [(2, 2), (9, 3), (4, 9), (11, 10), (6, 13)]
    for (x, y) in spots:
        x += rng.randint(-1, 1)
        y += rng.randint(-1, 1)
        g[y][x] = gem
        g[y][x + 1] = sh(gem, 1.2)
        g[y + 1][x] = dark
        if rng.random() < 0.6:
            g[y + 1][x + 1] = gem
    return g


put('IronOre', ore('IronOre', rgb('#e0b79a'), rgb('#9c7a63')))
put('GoldOre', ore('GoldOre', rgb('#f5c033'), rgb('#b9861a')))
put('DiamondOre', ore('DiamondOre', rgb('#5ee6e6'), rgb('#2a9a9a')))
put('EmeraldOre', ore('EmeraldOre', rgb('#2fcf72'), rgb('#1c8f4c')))


def generator(name, core):
    g = new(rgb('#3b3f4a'))
    for i in range(N):
        g[0][i] = g[i][0] = rgb('#5d6272')
        g[N - 1][i] = g[i][N - 1] = rgb('#23262e')
    for y in (3, 6, 9, 12):
        rect(g, 2, y, 13, y, rgb('#23262e'))
    rect(g, 5, 5, 10, 10, sh(core, 0.75))
    rect(g, 6, 6, 9, 9, core)
    rect(g, 6, 6, 7, 7, sh(core, 1.35))
    for (x, y) in ((1, 1), (14, 1), (1, 14), (14, 14)):
        g[y][x] = rgb('#9aa2b8')
    return g


for res, c in (('Iron', '#e6e6e6'), ('Gold', '#f5c033'), ('Diamond', '#5ee6e6'), ('Emerald', '#2fcf72')):
    put(res + 'Generator', generator(res, rgb(c)), 'Bed Wars generator pad top')

# ── wood ────────────────────────────────────────────────────────────────────────────────────
WOODS = {'Oak': '#b5874f', 'Birch': '#d9c58f', 'Spruce': '#6e4f31', 'Dark': '#4a3220', 'Maple': '#b8503a'}
BARK = {'Oak': ('#6b4a2e', '#4f3520'), 'Birch': ('#e8e4da', '#2e2a26'), 'Spruce': ('#4a3220', '#33221a'), 'Dark': ('#3a2a1e', '#241811'),
        'Maple': ('#7a3a2a', '#55271c')}


def planks(name, base):
    rng = R(name)
    g = new()
    for b in range(4):
        y0 = b * 4
        c = sh(base, rng.choice([0.96, 1.0, 1.04]))
        seam = rng.randrange(3, 13)
        for y in range(y0, y0 + 4):
            for x in range(N):
                g[y][x] = sh(c, rng.choice([0.94, 1.0, 1.0, 1.03]))
        for x in range(N):
            g[y0 + 3][x] = sh(base, 0.68)  # gap between boards
        for y in range(y0, y0 + 3):
            g[y][seam] = sh(base, 0.72)
        gx = rng.randrange(N - 5)
        for x in range(gx, gx + 4):
            g[y0 + 1][x] = sh(c, 0.84)  # grain
        g[y0 + 1][(seam + 2) % N] = sh(base, 0.6)  # nail
    return g


def log_side(name, bark, dark, birch=False):
    rng = R(name)
    g = new()
    for x in range(N):
        col = sh(rgb(bark), rng.choice([0.9, 1.0, 1.06]))
        for y in range(N):
            g[y][x] = sh(col, rng.choice([0.95, 1.0, 1.0]))
    if birch:
        for _ in range(9):
            x, y = rng.randrange(N - 3), rng.randrange(N)
            for i in range(rng.randint(2, 4)):
                g[y][min(N - 1, x + i)] = rgb(dark)
    else:
        for x in range(1, N, 3):
            y0 = rng.randrange(N)
            for i in range(rng.randint(4, 9)):
                g[(y0 + i) % N][x] = rgb(dark)
    return g


def log_end(name, wood, bark):
    rng = R(name)
    g = new(rgb(bark))
    rings = [sh(rgb(wood), f) for f in (1.0, 0.86, 1.0, 0.8, 1.06)]
    for y in range(1, N - 1):
        for x in range(1, N - 1):
            d = max(abs(x - 7.5), abs(y - 7.5))
            g[y][x] = rings[int(d) % len(rings)] if d < 6.5 else sh(rgb(wood), 0.9)
    g[7][7] = g[8][8] = sh(rgb(wood), 0.7)
    return g


for w, c in WOODS.items():
    put(w + 'Planks', planks(w + 'Planks', rgb(c)))
    put(w + 'LogSide', log_side(w + 'LogSide', *BARK[w], birch=(w == 'Birch')))
    put(w + 'LogEnd', log_end(w + 'LogEnd', c, BARK[w][1] if w != 'Birch' else '#e8e4da'))
NOTES['OakPlanks'] = 'Blocks.Wood ("Oak Planks")'
NOTES['SprucePlanks'] = 'Blocks.Planks ("Spruce Planks")'
NOTES['OakLogSide'] = 'Blocks.Log side; ends use OakLogEnd'
NOTES['MaplePlanks'] = 'hub stalls (autumn red wood, our own species)'


def leaves(name, base):
    rng = R(name)
    g = noise(rgb(base), [0.62, 0.8, 0.92, 1.0, 1.1, 1.22], rng, [1, 2, 3, 3, 2, 1])
    for _ in range(14):
        g[rng.randrange(N)][rng.randrange(N)] = sh(rgb(base), 0.42)  # gaps read as depth
    return g


put('Leaves', leaves('Leaves', '#4f9a35'), 'Blocks.Leaves (arenas)')
put('LeavesOrange', leaves('LeavesOrange', '#e8742a'), 'hub trees')
put('LeavesYellow', leaves('LeavesYellow', '#f2b52c'), 'hub trees')
put('LeavesRed', leaves('LeavesRed', '#c9442a'), 'hub trees')

# ── cloth, glass ────────────────────────────────────────────────────────────────────────────
WOOL = {'White': '#ecebe6', 'Red': '#d23c34', 'Blue': '#3f63d8', 'Green': '#4fa63a', 'Yellow': '#f2c531', 'Aqua': '#2bb6c4',
        'Pink': '#ec7fb0'}


def wool(name, base):
    rng = R(name)
    g = new()
    for y in range(N):
        for x in range(N):
            f = 1.0 if (x + y) % 4 < 2 else 0.93  # woven diagonal
            if (x * 3 + y * 5) % 7 == 0:
                f *= 0.88
            g[y][x] = sh(rgb(base), f * rng.choice([0.97, 1.0, 1.0, 1.03]))
    return g


for k, c in WOOL.items():
    put('Wool' + k, wool('Wool' + k, c))
NOTES['WoolWhite'] = 'Blocks.Wool; one variant tinted by Part.Color (team) if the tint test passes, else one per team'


def glass(name, frame, fill, streak):
    g = new(rgb(fill))
    for i in range(N):
        g[0][i] = g[i][0] = g[N - 1][i] = g[i][N - 1] = rgb(frame)
    for d in (0, 1):
        for i in range(3, 9):
            x, y = 2 + i + d, 12 - i
            if 1 <= x < N - 1 and 1 <= y < N - 1:
                g[y][x] = rgb(streak)
    for i in range(10, 13):
        g[15 - i][i] = rgb(streak)
    return g


put('GlassClear', glass('GlassClear', '#d8eef8', '#f2fbff', '#ffffff'), 'Blocks.Glass; Part.Transparency stays 0.35-0.5')
for k, c in (('Red', '#d23c34'), ('Blue', '#3f63d8'), ('Green', '#4fa63a'), ('Yellow', '#f2c531'), ('Purple', '#8a4fd0')):
    put('Glass' + k, glass('Glass' + k, c, rgb_hex := '#%02x%02x%02x' % sh(rgb(c), 1.55), '#%02x%02x%02x' % sh(rgb(c), 1.85)))

# ── special and props ───────────────────────────────────────────────────────────────────────
g = planks('ChestSide', rgb('#9b6a36'))
for i in range(N):
    g[0][i] = g[i][0] = g[N - 1][i] = g[i][N - 1] = rgb('#3d2716')
rect(g, 0, 6, 15, 6, rgb('#3d2716'))
put('ChestBare', [row[:] for row in g], 'Loot chest with no latch: VW_ChestSide, its sides and top. The latch is one Texture face, with the art below.')
rect(g, 7, 5, 8, 8, rgb('#c9ced8'))
g[7][7] = rgb('#3b3f4a')
put('Chest', g, 'Sky Wars loot chest')
g = new(rgb('#c8382f'))
rng = R('BedTop')
for y in range(N):
    for x in range(N):
        g[y][x] = sh(rgb('#c8382f'), rng.choice([0.94, 1.0, 1.04]))
rect(g, 1, 1, 14, 5, rgb('#eeeae2'))
rect(g, 1, 5, 14, 5, rgb('#cfc8bb'))
for x in range(N):
    g[N - 1][x] = rgb('#7a2a20')
put('BedTop', g, 'Bed (head end); Part.Color tints it to the team colour if tinting is used')
# TNT side: red sticks, cream band with our own block lettering
g = new()
for x in range(N):
    stick = sh(rgb('#c8382f'), 1.0 if x % 4 else 0.7)
    for y in range(N):
        g[y][x] = stick
rect(g, 0, 5, 15, 10, rgb('#efe8d8'))
LET = {'T': ['111', '010', '010', '010'], 'N': ['101', '111', '111', '101']}
x0 = 2
for ch in 'TNT':
    for yy, row in enumerate(LET[ch]):
        for xx, v in enumerate(row):
            if v == '1':
                g[6 + yy][x0 + xx] = rgb('#2a2422')
    x0 += 4
put('TntSide', g, 'TNT Run floor sides')
g = new(rgb('#c8382f'))
for y in range(N):
    for x in range(N):
        if (x % 4 == 0) or (y % 4 == 0):
            g[y][x] = rgb('#8e231c')
rect(g, 6, 6, 9, 9, rgb('#efe8d8'))
rect(g, 7, 7, 8, 8, rgb('#2a2422'))
put('TntTop', g, 'TNT Run floor top (what players stand on)')
# bookshelf
g = planks('BookshelfFrame', rgb('#b5874f'))
rng = R('Books')
spines = ['#c8382f', '#3f63d8', '#4fa63a', '#f2c531', '#8a4fd0', '#e8742a', '#2bb6c4', '#ecebe6']
for y0 in (2, 9):
    x = 1
    while x < 15:
        w = rng.choice([1, 2, 2])
        h = rng.choice([4, 5, 5])
        c = rgb(rng.choice(spines))
        rect(g, x, y0 + 5 - h, min(14, x + w - 1), y0 + 4, c)
        rect(g, x, y0 + 5 - h, x, y0 + 4, sh(c, 1.2))
        x += w
    rect(g, 1, y0 + 5, 14, y0 + 5, rgb('#5a3a20'))
put('Bookshelf', g, 'Index library')
# work counter (crafting-table style, our own layout)
g = planks('CounterTop', rgb('#b5874f'))
for i in range(N):
    g[0][i] = g[i][0] = g[N - 1][i] = g[i][N - 1] = rgb('#5a3a20')
for k in (5, 10):
    rect(g, k, 1, k, 14, rgb('#6b4a2e'))
    rect(g, 1, k, 14, k, rgb('#6b4a2e'))
put('CounterTop', g, 'stall counters (top)')
g = planks('CounterSide', rgb('#9b6a36'))
rect(g, 0, 0, 15, 1, rgb('#5a3a20'))
rect(g, 3, 4, 3, 11, rgb('#c9ced8'))  # hanging saw-free tools: a hammer and a trowel, toy-shaped
rect(g, 2, 4, 4, 5, rgb('#6e7380'))
rect(g, 11, 4, 11, 8, rgb('#6b4a2e'))
rect(g, 10, 9, 12, 12, rgb('#c9ced8'))
put('CounterSide', g, 'stall counters (sides)')
# lamp: amber glass panes in a dark frame
g = new(rgb('#3a2a1e'))
rng = R('Lamp')
for (x0, y0) in ((1, 1), (9, 1), (1, 9), (9, 9)):
    for y in range(y0, y0 + 6):
        for x in range(x0, x0 + 6):
            g[y][x] = sh(rgb('#ffcf5a'), rng.choice([0.92, 1.0, 1.08, 1.15]))
    g[y0][x0] = g[y0 + 1][x0] = g[y0][x0 + 1] = rgb('#fff2c4')
put('Lamp', g, 'hub lamp (pair with a PointLight; the variant itself does not glow)')

# ── the v1 set (architecture-hub revision 3 amendment, 2026-10-29) ──────────────────────────
# 21 assets: 20 MaterialVariants (one per Blocks.luau block that draws, Glass and Barrier excluded) plus the GrassTop face.
# Wool, Bed and Leaves are drawn light and near-grey, because the game tints them with Part.Color (team, leaf colour).
def light_grey(grid, lo=150, hi=250, tint=(1.0, 1.0, 1.0)):
    vals = [0.299 * r + 0.587 * g_ + 0.114 * b for row in grid for (r, g_, b) in row]
    mn, mx = min(vals), max(vals)
    outg = new()
    for y in range(N):
        for x in range(N):
            r, g_, b = grid[y][x]
            v = (0.299 * r + 0.587 * g_ + 0.114 * b - mn) / max(1, mx - mn)
            L = lo + v * (hi - lo)
            outg[y][x] = tuple(int(min(255, L * t)) for t in tint)
    return outg


bed = new()
rng = R('VW_Bed')
for y in range(N):
    for x in range(N):
        bed[y][x] = sh((214, 214, 214), rng.choice([0.95, 1.0, 1.0, 1.03]))
rect(bed, 1, 1, 14, 5, (250, 250, 250))  # pillow end (lighter, stays pale after tint)
rect(bed, 1, 5, 14, 5, (196, 196, 196))
for x in range(N):
    bed[N - 1][x] = (150, 150, 150)
    bed[0][x] = (170, 170, 170)
for y in range(N):
    bed[y][0] = bed[y][N - 1] = (170, 170, 170)

V1 = [
    # asset, block id, BaseMaterial (= the block's Material today, so a Part picks the variant by name), role, grid
    ('VW_Wool', 'Wool', 'Fabric', 'variant', light_grey(TEX['WoolWhite'], 185, 250)),
    ('VW_Clay', 'Clay', 'Slate', 'variant', TEX['Clay']),
    ('VW_Wood', 'Wood', 'WoodPlanks', 'variant', TEX['OakPlanks']),
    ('VW_EndStone', 'EndStone', 'Limestone', 'variant', TEX['EndStone']),
    ('VW_Obsidian', 'Obsidian', 'Basalt', 'variant', TEX['Obsidian']),
    ('VW_Cobble', 'Cobble', 'Cobblestone', 'variant', TEX['Cobble']),
    ('VW_Grass', 'Grass', 'Grass', 'variant', TEX['GrassSide']),
    ('GrassTop', 'Grass', 'Grass', 'face', TEX['GrassTop']),
    ('VW_Dirt', 'Dirt', 'Ground', 'variant', TEX['Dirt']),
    ('VW_Stone', 'Stone', 'Slate', 'variant', TEX['Stone']),
    ('VW_Sand', 'Sand', 'Sand', 'variant', TEX['Sand']),
    ('VW_Gravel', 'Gravel', 'Pebble', 'variant', TEX['Gravel']),
    ('VW_Snow', 'Snow', 'Snow', 'variant', TEX['Snow']),
    ('VW_Planks', 'Planks', 'WoodPlanks', 'variant', TEX['SprucePlanks']),
    ('VW_Brick', 'Brick', 'Brick', 'variant', TEX['Brick']),
    ('VW_Quartz', 'Quartz', 'Marble', 'variant', TEX['Quartz']),
    ('VW_Leaves', 'Leaves', 'Grass', 'variant', light_grey(TEX['Leaves'], 95, 245)),
    ('VW_Log', 'Log', 'Wood', 'variant', TEX['OakLogSide']),
    ('VW_Bed', 'Bed', 'Fabric', 'variant', bed),
    ('VW_Chest', 'Chest', 'WoodPlanks', 'variant', TEX['Chest']),
    ('VW_ChestSide', 'Chest', 'WoodPlanks', 'variant', TEX['ChestBare']),
    ('VW_Bedrock', 'Bedrock', 'Slate', 'variant', TEX['Bedrock']),
]
V1_NAMES = {a for a, *_ in V1}
LATER = [n for n in TEX if n not in ('WoolWhite', 'Clay', 'OakPlanks', 'EndStone', 'Obsidian', 'Cobble', 'GrassSide', 'GrassTop', 'Dirt',
                                     'Stone', 'Sand', 'Gravel', 'Snow', 'SprucePlanks', 'Brick', 'Quartz', 'Leaves', 'OakLogSide',
                                     'Chest', 'ChestBare', 'Bedrock', 'BedTop')]
for a, _b, _m, _r, grid in V1:
    TEX[a] = grid
# drop the board-only duplicates of v1 art so each picture has one name
for dup in ('WoolWhite', 'Clay', 'OakPlanks', 'EndStone', 'Obsidian', 'Cobble', 'GrassSide', 'Dirt', 'Stone', 'Sand', 'Gravel', 'Snow',
            'SprucePlanks', 'Brick', 'Quartz', 'Leaves', 'OakLogSide', 'Chest', 'ChestBare', 'Bedrock', 'BedTop'):
    TEX.pop(dup, None)
    NOTES.pop(dup, None)
TEX = {**{a: TEX[a] for a, *_ in V1}, **{n: TEX[n] for n in LATER}}

# ── v2 (architecture-fidelity rev 1 §1 + rev 2 §B, 2026-10-29) ──────────────────────────────
# Colour v2 = 16-px art (pack cell where the pack has the block, ours otherwise), nearest x32 to 512, plus a stud colour
# layer and a block seam composed at 512 (strong since look pass 2, so studs read where normals do not).
# Normal (512, tangent space, OpenGL +Y green up) = Sobel of studs + edge bevel + pixel relief.
# Roughness (256, greyscale) per block, stud caps -0.15.
import argparse
import shutil

import numpy as np

ap = argparse.ArgumentParser()
ap.add_argument('out')
ap.add_argument('--pack', help='mc_pack dir (reads textures/Block_*.png); omitted = our art only')
ap.add_argument('--stud-grid', type=int, default=2, help='studs per block face edge (2 = 2x2, the decision)')
ap.add_argument('--only', default='', help='comma list of asset names (comparison renders)')
ap.add_argument('--colour-only', action='store_true',
                help='rewrite only 512/ and manifest.json; leaves 16/, normal/ and rough/ as they are (no re-upload of those maps)')
ARGS = ap.parse_args()

STUD_GRID = ARGS.stud_grid
# Look pass 2 (2026-11-02): at 0.35 the stud layer was weaker than the art's own pixel noise and normals moved the render
# about 1 level in 255, so the studs now live in the colour map. Strength 1.0 with the coefficients in colour_v2.
STUD_COLOR_STRENGTH = 1.0
GRASSTOP_STUD_STRENGTH = 1.0
STUD_RIM = 0.42  # lift on the upper-left arc
STUD_OCC = 0.34  # drop on the lower-right arc
STUD_CAP = 0.07  # lift on the cap
STUD_RIM_WIDTH = 14  # px at 512, inside the stud edge
STUD_OCC_WIDTH = 18  # px at 512, outside the stud edge
SEAM_DROP = 0.22  # darkening at every face edge, so blocks stop merging into slabs
SEAM_WIDTH = 8  # px at 512
ART_NOISE = {'Wool': 0.7, 'Bed': 0.7, 'Grass': 0.7, 'Leaves': 0.7}  # art contrast around its mean, so the ring is not fighting noise
LIGHT_ART_RING = {'Wool': 0.22, 'Bed': 0.22, 'Snow': 0.22, 'Quartz': 0.22}  # no headroom for a light rim: add a full dark ring
LIGHT_ART_RING_WIDTH = 10  # px at 512, centred on the stud edge
# Per-block stud look, overriding the values above. Grass (VW_Grass and GrassTop, the most-seen surface) is a matte plastic bump:
# the rim multiplies, so it stays green instead of lifting toward white, and the pattern reads from the dark side at 15 studs.
STUD_STYLE = {'Grass': {'rim': 0.20, 'occ': 0.50, 'cap': 0.06, 'occ_width': 26, 'ring': 0.24, 'ring_width': 12, 'ground': 0.06,
                        'multiply_lift': True}}
# Direction of the painted shadow in the image (degrees, y down; default 45 = lower right). A Top face Texture shows the image turned
# 180 degrees (image right = world -X, image down = world -Z), so at the default the painted shadow pointed at the sun and studs read
# as dimples. 167 points it where GoldenHour's sun (direction -0.873, 0.445, 0.199) casts shadows: +X, a little -Z.
STUD_SHADOW_DEG = {'GrassTop': 167}
NORMAL_FLIP_G = False  # set True if a lit-from-above stud looks sunken in Studio, then re-export
SIZE = 512
ROUGH_SIZE = 256
STUD_RADIUS = 0.30  # of the stud cell
STUD_BEVEL = 6  # px at 512
EDGE_BEVEL = 10  # px at 512
RELIEF_BEVEL = 3  # px at 512
H_SCALE = 6.0  # height unit -> px, so the stud bevel is ~45 degrees
EDGE_H = 0.6

RELIEF = {'Cobble': 0.8, 'Stone': 0.8, 'Gravel': 0.8, 'Bedrock': 0.8, 'Planks': 0.6, 'Wood': 0.6, 'Log': 0.6, 'Chest': 0.6,
          'Brick': 0.7, 'Dirt': 0.35, 'Sand': 0.35, 'Snow': 0.35, 'TNT': 0.35}  # everything else 0.25
ROUGH = {'Stone': 0.85, 'Cobble': 0.85, 'Gravel': 0.85, 'Bedrock': 0.85, 'Dirt': 0.9, 'Sand': 0.88, 'Planks': 0.75, 'Wood': 0.75,
         'Log': 0.75, 'Chest': 0.75, 'Brick': 0.8, 'Wool': 0.95, 'Bed': 0.95, 'Clay': 0.7, 'Quartz': 0.45, 'EndStone': 0.7,
         'Obsidian': 0.25, 'Snow': 0.6, 'Leaves': 0.8, 'Grass': 0.85, 'TNT': 0.8}
STUD_CAP_ROUGH = -0.15

# pack cells (rev 2 §B): our asset -> (pack block, band 0 top / 1 side / 2 bottom, post-process)
PACK_SRC = {
    'VW_Grass': ('Grass', 1, None), 'GrassTop': ('Grass', 0, None), 'VW_Dirt': ('Dirt', 1, None), 'VW_Stone': ('Stone', 1, None),
    'VW_Cobble': ('Cobblestone', 1, None), 'VW_Sand': ('Sand', 1, None), 'VW_Obsidian': ('Obsidian', 1, None),
    'VW_EndStone': ('EndStone', 1, None), 'VW_Wood': ('OakPlanks', 1, None), 'VW_Planks': ('OakPlanks', 1, 'dark15'),
    'VW_Log': ('OakLog', 1, None), 'VW_Wool': ('WoolWhite', 1, 'grey'),
    'VW_Bed': ('WoolWhite', 1, 'grey'), 'VW_TNT': ('TNT', 1, None), 'TNTTop': ('TNT', 0, None),
}


def pack_cell(pack_dir, block, band):
    im = Image.open(os.path.join(pack_dir, 'textures', f'Block_{block}.png')).convert('RGB')
    assert im.size == (128, 384), (block, im.size)
    px = im.load()
    g = new()
    for y in range(N):
        for x in range(N):
            c = px[x * 8 + 4, band * 128 + y * 8 + 4]
            # the pack upscales x8 nearest: every 8x8 block must be one colour
            assert px[x * 8, band * 128 + y * 8] == c and px[x * 8 + 7, band * 128 + y * 8 + 7] == c, (block, x, y)
            g[y][x] = c
    return g


# the v2 set: V1 rows (BaseMaterial, role) + TNT; colour grid from the pack where listed
ROWS = [(a, b, m, r, grid) for a, b, m, r, grid in V1]
ROWS.append(('VW_TNT', 'TNT', 'Fabric', 'variant', TEX.get('TntSide')))
ROWS.append(('TNTTop', 'TNT', 'Fabric', 'face', TEX.get('TntTop')))
EXTRA = []  # files kept for later, not uploaded
SOURCE = {}
if ARGS.pack:
    out_rows = []
    for a, b, m, r, grid in ROWS:
        if a in PACK_SRC:
            blk, band, post = PACK_SRC[a]
            grid = pack_cell(ARGS.pack, blk, band)
            if post == 'dark15':
                grid = [[sh(c, 0.85) for c in row] for row in grid]
            elif post == 'grey':
                grid = light_grey(grid, 185, 250)
            SOURCE[a] = f'pack Block_{blk} {["top", "side", "bottom"][band]}' + (f' ({post})' if post else '')
        else:
            SOURCE[a] = 'ours (make_textures seeds)'
        out_rows.append((a, b, m, r, grid))
    ROWS = out_rows
    EXTRA.append(('LogTop', 'Log', 'Wood', 'later', pack_cell(ARGS.pack, 'OakLog', 0)))
    SOURCE['LogTop'] = 'pack Block_OakLog top (next_planned LogTop face, not uploaded)'
else:
    SOURCE = {a: 'ours' for a, *_ in ROWS}
if ARGS.only:
    keep = set(ARGS.only.split(','))
    ROWS = [row for row in ROWS if row[0] in keep]


def to_np(grid):
    return np.array(grid, dtype=np.float32)  # 16x16x3


def up(arr, size=SIZE):
    k = size // arr.shape[0]
    return np.repeat(np.repeat(arr, k, axis=0), k, axis=1)


def stud_fields(size=SIZE):
    """Per-pixel distance to the nearest stud centre, stud radius and local offsets at `size`."""
    cell = size / STUD_GRID
    ys, xs = np.mgrid[0:size, 0:size].astype(np.float32) + 0.5
    lx = (xs % cell) - cell / 2
    ly = (ys % cell) - cell / 2
    d = np.sqrt(lx * lx + ly * ly)
    return d, STUD_RADIUS * cell, lx, ly


def box1d(a, w, axis):
    if w <= 1:
        return a
    pad = w // 2
    p = np.pad(a, [(pad, pad) if i == axis else (0, 0) for i in range(a.ndim)], mode='edge')
    c = np.cumsum(p, axis=axis, dtype=np.float64)
    c = np.concatenate([np.zeros_like(np.take(c, [0], axis=axis)), c], axis=axis)
    n = a.shape[axis]
    hi = np.take(c, np.arange(w, w + n), axis=axis)
    lo = np.take(c, np.arange(0, n), axis=axis)
    return ((hi - lo) / w).astype(np.float32)


def colour_v2(grid, strength, block='', asset=''):
    art = up(to_np(grid))
    if strength <= 0:
        return art
    noise = ART_NOISE.get(block)
    if noise is not None:
        mean = art.mean(axis=(0, 1), keepdims=True)
        art = mean + (art - mean) * noise
    d, R, lx, ly = stud_fields()
    ang = np.arctan2(ly, lx)  # image coords, y down
    shadow = np.radians(STUD_SHADOW_DEG.get(asset, 45))
    ul = np.clip(np.cos(ang - (shadow + np.pi)), 0, 1)  # 1 on the lit side (upper-left by default)
    lr = np.clip(np.cos(ang - shadow), 0, 1)  # 1 on the shadow side (lower-right by default)
    style = STUD_STYLE.get(block, {})
    half_rim, half_occ = STUD_RIM_WIDTH / 2, style.get('occ_width', STUD_OCC_WIDTH) / 2
    rim = np.clip(1 - np.abs(d - (R - half_rim)) / half_rim, 0, 1) ** 0.6 * ul  # light crescent on the upper-left arc
    occ = np.clip(1 - np.abs(d - (R + half_occ)) / half_occ, 0, 1) ** 0.6 * lr  # shadow crescent outside the lower-right arc
    cap = np.clip((R - STUD_RIM_WIDTH - d) / 4.0, 0, 1)
    f = 1 + strength * (style.get('rim', STUD_RIM) * rim - style.get('occ', STUD_OCC) * occ + style.get('cap', STUD_CAP) * cap)
    ring = style.get('ring', LIGHT_ART_RING.get(block))
    if ring is not None:
        f = f - ring * np.clip(1 - np.abs(d - R) / (style.get('ring_width', LIGHT_ART_RING_WIDTH) / 2), 0, 1)
    f = f - style.get('ground', 0) * np.clip((d - R) / 2.0, 0, 1)  # the ground between studs sits a touch darker than the caps
    ys, xs = np.mgrid[0:SIZE, 0:SIZE].astype(np.float32) + 0.5
    e = np.minimum(np.minimum(xs, ys), np.minimum(SIZE - xs, SIZE - ys))
    f = np.clip(f - SEAM_DROP * np.clip(1 - e / SEAM_WIDTH, 0, 1), 0.3, None)
    if style.get('multiply_lift'):
        lifted = np.clip(art * f[..., None], 0, 255)  # keeps the hue
    else:
        lifted = art + (255 - art) * np.clip(f - 1, 0, None)[..., None]
    darkened = art * np.clip(f, None, 1)[..., None]
    return np.where((f >= 1)[..., None], lifted, darkened)


def height_field(grid, block):
    d, R, lx, ly = stud_fields()
    studs = np.clip((R - d) / STUD_BEVEL, 0, 1)
    ys, xs = np.mgrid[0:SIZE, 0:SIZE].astype(np.float32) + 0.5
    e = np.minimum(np.minimum(xs, ys), np.minimum(SIZE - xs, SIZE - ys))
    edge = np.clip(e / EDGE_BEVEL, 0, 1) * EDGE_H
    art = to_np(grid)
    lum = 0.299 * art[..., 0] + 0.587 * art[..., 1] + 0.114 * art[..., 2]
    t1, t2 = np.percentile(lum, [33.3, 66.6])
    lvl = np.where(lum <= t1, 0.0, np.where(lum <= t2, 0.5, 1.0)).astype(np.float32)
    relief = box1d(box1d(up(lvl), RELIEF_BEVEL, 0), RELIEF_BEVEL, 1) * RELIEF.get(block, 0.25)
    return (studs + edge + relief) * H_SCALE, studs


def normal_map(h):
    p = np.pad(h, 1, mode='edge')
    gx = ((p[:-2, 2:] + 2 * p[1:-1, 2:] + p[2:, 2:]) - (p[:-2, :-2] + 2 * p[1:-1, :-2] + p[2:, :-2])) / 8.0
    gy = ((p[2:, :-2] + 2 * p[2:, 1:-1] + p[2:, 2:]) - (p[:-2, :-2] + 2 * p[:-2, 1:-1] + p[:-2, 2:])) / 8.0
    nx, ny, nz = -gx, gy, np.ones_like(gx)  # OpenGL: +Y (green) toward the image top; y_img grows down
    if NORMAL_FLIP_G:
        ny = -ny
    ln = np.sqrt(nx * nx + ny * ny + nz * nz)
    n = np.stack([nx / ln, ny / ln, nz / ln], axis=-1)
    return np.clip((n * 0.5 + 0.5) * 255 + 0.5, 0, 255).astype(np.uint8)


def rough_map(grid, block, studs):
    base = ROUGH.get(block, 0.8)
    art = to_np(grid)
    lum = (0.299 * art[..., 0] + 0.587 * art[..., 1] + 0.114 * art[..., 2]) / 255.0
    var = up((lum - lum.mean()) * -0.08)  # brighter texels a touch smoother, about +-0.04
    r = np.clip(base + var + STUD_CAP_ROUGH * (studs > 0.5), 0.02, 1.0)
    im = Image.fromarray(np.clip(r * 255 + 0.5, 0, 255).astype(np.uint8), 'L')
    return im.resize((ROUGH_SIZE, ROUGH_SIZE), Image.BILINEAR)


def save_rgb(arr, path):
    Image.fromarray(np.clip(arr + 0.5, 0, 255).astype(np.uint8), 'RGB').save(path, optimize=True)


def save16(grid, path):
    im16 = Image.new('RGB', (N, N))
    im16.putdata([px for row in grid for px in row])
    im16.save(path)


out = ARGS.out
for sub in ('512',) if ARGS.colour_only else ('16', '512', 'normal', 'rough'):
    shutil.rmtree(os.path.join(out, sub), ignore_errors=True)
    os.makedirs(os.path.join(out, sub), exist_ok=True)
manifest = []
for a, b, m, r, grid in ROWS:
    if not ARGS.colour_only:
        save16(grid, os.path.join(out, '16', a + '.png'))
    if r == 'variant':
        strength = STUD_COLOR_STRENGTH
    else:  # GrassTop, TNTTop are Texture faces (no normal map): the studs live in colour only
        strength = GRASSTOP_STUD_STRENGTH
    save_rgb(colour_v2(grid, strength, b, a), os.path.join(out, '512', a + '.png'))
    entry = {'asset': a, 'block': b, 'baseMaterial': m, 'role': r, 'source': SOURCE.get(a, ''), 'studGrid': STUD_GRID,
             'studsPerTile': 3, 'pattern': 'Regular', 'files': {'color': f'512/{a}.png'}}
    if r == 'variant':
        if not ARGS.colour_only:
            h, studs = height_field(grid, b)
            Image.fromarray(normal_map(h), 'RGB').save(os.path.join(out, 'normal', a + '_n.png'), optimize=True)
            rough_map(grid, b, studs).save(os.path.join(out, 'rough', a + '_r.png'), optimize=True)
        entry['files']['normal'] = f'normal/{a}_n.png'
        entry['files']['rough'] = f'rough/{a}_r.png'
    manifest.append(entry)
    if a == 'VW_Chest':  # its latch, alone, on the one face VW_ChestSide leaves bare: a Texture of this same colour map
        manifest.append({**entry, 'asset': 'ChestFront', 'role': 'face', 'files': {'color': f'512/{a}.png'}})
if not ARGS.only:
    for a, b, m, r, grid in EXTRA:
        if not ARGS.colour_only:
            save16(grid, os.path.join(out, '16', a + '.png'))
        save_rgb(up(to_np(grid)), os.path.join(out, '512', a + '.png'))
with open(os.path.join(out, 'manifest.json'), 'w', encoding='utf-8', newline='\n') as f:
    json.dump({'version': 2, 'studGrid': STUD_GRID, 'studColorStrength': STUD_COLOR_STRENGTH,
               'normalConvention': 'OpenGL (+Y green up)', 'normalFlipG': NORMAL_FLIP_G, 'pack': bool(ARGS.pack),
               'assets': manifest, 'later': [a for a, *_ in EXTRA]}, f, indent=1)
names = [a for a, *_ in ROWS]
COLS = 12
sheet = Image.new('RGB', (COLS * N, ((len(names) + COLS - 1) // COLS) * N), (23, 26, 34))
for i, a in enumerate(names):
    sheet.paste(Image.open(os.path.join(out, '16', a + '.png')), ((i % COLS) * N, (i // COLS) * N))
sheet.save(os.path.join(out, 'sheet.png'))
print(len(manifest), 'assets ->', out, '| normals', sum(1 for e in manifest if 'normal' in e['files']))
