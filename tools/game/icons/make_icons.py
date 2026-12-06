"""VoxelWars UI icons: our own 16x16 pixel art, drawn by code (experience-designer, build 1, 2026-10-29).

Output (all under T-Interactive/games/voxelwars/art/icons/):
  16/<IconKey>.png    the 16x16 source sprite
  64/<IconKey>.png    nearest-neighbour x4 (one file per icon, if the Game Master prefers single uploads)
  atlas.png           every icon at 64x64 in a 16-column grid (ONE upload covers the whole UI)
  icons.json          IconKey -> {file, atlas: {x, y, w, h}} plus the atlas size

Nothing is traced from any game; shapes are plain geometric pixel drawings. Re-running gives the same pixels.
Light sprites (Fx_Leaf, Fx_Confetti, Glow) are drawn white so ParticleEmitter.Color / ImageColor3 tints them.
"""
import json
import math
import os

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.normpath(os.path.join(HERE, "..", "..", "art", "icons"))
N = 16
SCALE = 4
COLS = 16


def hx(h, a=255):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


def shade(c, f):
    return (max(0, min(255, int(c[0] * f))), max(0, min(255, int(c[1] * f))), max(0, min(255, int(c[2] * f))), c[3])


OUTLINE = (12, 14, 20, 255)


class S:
    def __init__(self):
        self.im = Image.new("RGBA", (N, N), (0, 0, 0, 0))
        self.px = self.im.load()

    def p(self, x, y, c):
        if 0 <= x < N and 0 <= y < N:
            self.px[x, y] = c

    def rect(self, x0, y0, x1, y1, c):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.p(x, y, c)

    def circle(self, cx, cy, r, c):
        for y in range(N):
            for x in range(N):
                if (x + 0.5 - cx) ** 2 + (y + 0.5 - cy) ** 2 <= r * r:
                    self.p(x, y, c)

    def line(self, x0, y0, x1, y1, c, w=1):
        steps = max(abs(x1 - x0), abs(y1 - y0), 1)
        for i in range(steps + 1):
            x = round(x0 + (x1 - x0) * i / steps)
            y = round(y0 + (y1 - y0) * i / steps)
            self.rect(x, y, x + w - 1, y + w - 1, c)

    def poly(self, pts, c):
        # even-odd fill on pixel centres
        for y in range(N):
            for x in range(N):
                px, py = x + 0.5, y + 0.5
                inside = False
                j = len(pts) - 1
                for i in range(len(pts)):
                    xi, yi = pts[i]
                    xj, yj = pts[j]
                    if (yi > py) != (yj > py) and px < (xj - xi) * (py - yi) / (yj - yi) + xi:
                        inside = not inside
                    j = i
                if inside:
                    self.p(x, y, c)

    def outline(self, c=OUTLINE):
        src = self.im.copy().load()
        for y in range(N):
            for x in range(N):
                if src[x, y][3] == 0:
                    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        nx, ny = x + dx, y + dy
                        if 0 <= nx < N and 0 <= ny < N and src[nx, ny][3] > 0 and src[nx, ny] != c:
                            self.px[x, y] = c
                            break
        return self


# ---- building blocks ---------------------------------------------------------------------------
def cube(s, top, side, x0=1, y0=1, size=14):
    """Isometric block: a top rhombus and two side faces (left lit, right shaded)."""
    k = size / 14.0
    def P(x, y):
        return (x0 + x * k, y0 + y * k)
    s.poly([P(7, 0), P(14, 3.5), P(7, 7), P(0, 3.5)], top)
    s.poly([P(0, 3.5), P(7, 7), P(7, 14), P(0, 10.5)], side)
    s.poly([P(7, 7), P(14, 3.5), P(14, 10.5), P(7, 14)], shade(side, 0.72))
    return s


def flat_block(s, c, x0=3, y0=3, x1=12, y1=12, grain=None):
    s.rect(x0, y0, x1, y1, c)
    s.rect(x0, y0, x1, y0, shade(c, 1.2))
    s.rect(x0, y1, x1, y1, shade(c, 0.7))
    if grain:
        for y in range(y0 + 2, y1, 3):
            s.rect(x0 + 1, y, x1 - 1, y, grain)
    return s


def coin(s, c=hx("#f5c033")):
    s.circle(8, 8, 6.5, shade(c, 0.75))
    s.circle(8, 8, 5.2, c)
    s.rect(6, 4, 7, 5, shade(c, 1.25))
    s.rect(7, 6, 9, 10, shade(c, 0.8))
    s.rect(8, 7, 8, 9, c)
    return s


def gem(s, c=hx("#2fcf72"), x=0, y=0, small=False):
    if small:
        pts = [(x + 3, y + 0), (x + 6, y + 0), (x + 9, y + 3), (x + 4.5, y + 9), (x + 0, y + 3)]
        s.poly(pts, c)
        s.rect(int(x + 3), int(y + 1), int(x + 4), int(y + 2), shade(c, 1.4))
        return s
    s.poly([(4, 2), (12, 2), (15, 6), (8, 15), (1, 6)], c)
    s.poly([(4, 2), (8, 2), (6, 6), (1, 6)], shade(c, 1.3))
    s.poly([(8, 6), (15, 6), (8, 15)], shade(c, 0.75))
    s.rect(5, 3, 6, 4, (255, 255, 255, 255))
    return s


def sword(s, blade, handle=hx("#6e4527"), guard=hx("#5e5e66")):
    s.line(12, 2, 5, 9, blade, 2)
    s.line(12, 2, 12, 2, shade(blade, 1.3))
    s.line(3, 8, 7, 12, guard, 2)
    s.line(4, 12, 2, 14, handle, 2)
    return s


def ingot(s, c):
    s.poly([(3, 7), (13, 7), (15, 12), (1, 12)], c)
    s.rect(4, 7, 12, 8, shade(c, 1.25))
    s.rect(1, 12, 15, 12, shade(c, 0.7))
    return s


def chest_plate(s, c):
    s.rect(3, 3, 12, 13, c)
    s.rect(6, 3, 9, 5, (0, 0, 0, 0))
    s.rect(3, 3, 4, 7, shade(c, 1.15))
    s.rect(11, 3, 12, 7, shade(c, 0.85))
    s.rect(5, 8, 10, 8, shade(c, 0.75))
    s.rect(5, 11, 10, 11, shade(c, 0.75))
    return s


def bust(s, torso, prop=None):
    skin = hx("#e8b98a")
    s.rect(5, 1, 10, 6, skin)
    s.rect(5, 1, 10, 2, hx("#5a3a22"))
    s.rect(6, 4, 6, 4, OUTLINE)
    s.rect(9, 4, 9, 4, OUTLINE)
    s.rect(3, 7, 12, 14, torso)
    s.rect(3, 7, 12, 7, shade(torso, 1.2))
    s.rect(1, 8, 2, 13, shade(torso, 0.85))
    s.rect(13, 8, 14, 13, shade(torso, 0.85))
    if prop:
        prop(s)
    return s


def hat(s, c, kind):
    if kind == "pumpkin":
        s.circle(8, 10, 5.5, c)
        s.rect(7, 3, 8, 5, hx("#5e7a2e"))
        s.rect(5, 6, 5, 14, shade(c, 0.8))
        s.rect(10, 6, 10, 14, shade(c, 0.8))
    elif kind == "beanie":
        s.circle(8, 10, 6, c)
        s.rect(1, 11, 14, 14, shade(c, 0.8))
        s.circle(8, 3.5, 2, hx("#f2f2f2"))
        s.rect(0, 15, 15, 15, (0, 0, 0, 0))
    elif kind == "helm":
        s.rect(3, 3, 12, 13, c)
        s.rect(3, 3, 12, 4, shade(c, 1.2))
        s.rect(4, 8, 11, 9, OUTLINE)
        s.rect(7, 10, 8, 13, shade(c, 0.7))
    elif kind == "crown":
        s.poly([(2, 13), (2, 5), (5, 9), (8, 3), (11, 9), (14, 5), (14, 13)], c)
        s.rect(2, 11, 14, 13, shade(c, 0.8))
        s.rect(7, 7, 8, 8, hx("#e0433a"))
    elif kind == "halo":
        for a in range(0, 360, 6):
            x = 8 + 6 * math.cos(math.radians(a))
            y = 9 + 3 * math.sin(math.radians(a))
            s.rect(int(x), int(y), int(x), int(y), c)
        s.poly([(5, 8), (6, 2), (8, 6), (10, 1), (11, 8)], shade(c, 1.15))
    return s


def cape(s, c):
    s.poly([(4, 2), (12, 2), (14, 14), (2, 14)], c)
    s.rect(4, 2, 12, 3, shade(c, 0.7))
    s.line(6, 4, 5, 13, shade(c, 0.82))
    s.line(10, 4, 11, 13, shade(c, 0.82))
    return s


def ribbon(s, c):
    s.rect(1, 5, 14, 10, c)
    s.rect(1, 5, 14, 5, shade(c, 1.25))
    s.poly([(0, 10), (3, 10), (3, 14), (1.5, 12.5), (0, 14)], shade(c, 0.75))
    s.poly([(12, 10), (15, 10), (15, 14), (13.5, 12.5), (12, 14)], shade(c, 0.75))
    s.rect(4, 7, 11, 8, shade(c, 0.7))
    return s


def frame_icon(s, c):
    s.rect(2, 2, 13, 13, c)
    s.rect(5, 5, 10, 10, (0, 0, 0, 0))
    s.rect(2, 2, 13, 2, shade(c, 1.25))
    s.rect(2, 13, 13, 13, shade(c, 0.7))
    return s


def bubble(s, c):
    s.rect(1, 2, 14, 10, c)
    s.poly([(3, 10), (7, 10), (3, 14)], c)
    s.rect(1, 2, 14, 2, shade(c, 1.2))
    s.rect(4, 5, 11, 5, shade(c, 0.6))
    s.rect(4, 7, 9, 7, shade(c, 0.6))
    return s


def trail(s, c1, c2):
    for i in range(6):
        c = c1 if i % 2 == 0 else c2
        s.line(2 + i, 14 - i * 2, 4 + i, 12 - i * 2, c, 2)
    s.circle(12, 4, 2.8, c1)
    s.rect(11, 3, 11, 3, (255, 255, 255, 255))
    return s


def name_color(s, c):
    # "Aa" in the colour
    s.rect(1, 4, 2, 13, c)
    s.rect(5, 4, 6, 13, c)
    s.rect(2, 3, 5, 4, c)
    s.rect(2, 8, 5, 9, c)
    s.rect(9, 7, 13, 8, c)
    s.rect(13, 8, 14, 13, c)
    s.rect(9, 10, 10, 13, c)
    s.rect(10, 10, 13, 10, c)
    s.rect(9, 13, 14, 13, c)
    return s


# ---- the icon set ------------------------------------------------------------------------------
GOLD, GEMC, XP = hx("#f5c033"), hx("#2fcf72"), hx("#5fd35a")
WHITE, IRON, WOOD, DWOOD = hx("#f4f5fa"), hx("#d8d8d8"), hx("#a8743f"), hx("#6e4527")
RAR = {"Common": hx("#b8b8b8"), "Uncommon": hx("#7fdc6a"), "Rare": hx("#4ea3ff"), "Epic": hx("#b26cff"),
       "Legendary": hx("#ffb02e"), "Mythic": hx("#ff5a8a")}

ICONS = {}


def icon(key):
    def deco(fn):
        ICONS[key] = fn
        return fn
    return deco


def make(key, fn):
    ICONS[key] = fn


# HUD and panels
make("Gold", lambda s: coin(s))
make("Gems", lambda s: gem(s))
make("Xp", lambda s: (s.poly([(8, 1), (10, 6), (15, 6), (11, 9), (13, 15), (8, 11), (3, 15), (5, 9), (1, 6), (6, 6)], XP),
                      s.rect(7, 4, 8, 6, shade(XP, 1.3))))
make("Goal", lambda s: (s.rect(3, 1, 4, 15, DWOOD), s.poly([(5, 2), (14, 4), (5, 8)], hx("#e0433a")),
                        s.rect(5, 2, 7, 3, shade(hx("#e0433a"), 1.25))))
make("Classes", lambda s: (s.poly([(3, 2), (13, 2), (13, 8), (8, 14), (3, 8)], WHITE), s.rect(7, 3, 8, 12, hx("#2f7fd6")),
                           s.rect(4, 6, 12, 7, hx("#2f7fd6"))))
make("Locker", lambda s: (s.line(8, 2, 8, 4, WHITE), s.poly([(8, 4), (15, 9), (1, 9)], WHITE),
                          s.rect(1, 9, 15, 10, WHITE), s.rect(4, 11, 12, 14, shade(WHITE, 0.85))))
make("Upgrades", lambda s: (s.poly([(8, 1), (15, 8), (11, 8), (11, 14), (5, 14), (5, 8), (1, 8)], WHITE),
                            s.rect(7, 3, 8, 12, shade(WHITE, 0.82))))
make("Index", lambda s: (s.rect(2, 2, 13, 14, WHITE), s.rect(7, 2, 8, 14, shade(WHITE, 0.7)),
                         s.rect(3, 5, 6, 5, hx("#d9479a")), s.rect(9, 5, 12, 5, hx("#d9479a")),
                         s.rect(3, 8, 6, 8, hx("#d9479a")), s.rect(9, 8, 12, 8, hx("#d9479a"))))
make("Shop", lambda s: (s.rect(2, 6, 13, 14, WHITE), s.rect(5, 2, 6, 6, WHITE), s.rect(9, 2, 10, 6, WHITE),
                        s.rect(5, 2, 10, 3, WHITE), s.rect(2, 6, 13, 7, shade(WHITE, 0.8)), coin_small(s)))
make("Crates", lambda s: (flat_block(s, WOOD, 2, 3, 13, 14, DWOOD), s.rect(2, 7, 13, 7, DWOOD), s.rect(7, 6, 8, 9, GOLD)))
make("Play", lambda s: s.poly([(4, 2), (14, 8), (4, 14)], WHITE))
make("Lock", lambda s: (s.rect(4, 2, 11, 4, IRON), s.rect(4, 2, 5, 8, IRON), s.rect(10, 2, 11, 8, IRON),
                        s.rect(2, 7, 13, 14, GOLD), s.rect(7, 9, 8, 12, OUTLINE)))


def coin_small(s):
    s.circle(8, 10.5, 2.6, GOLD)
    return s


def glow(s):
    for y in range(N):
        for x in range(N):
            d = math.hypot(x + 0.5 - 8, y + 0.5 - 8) / 8
            a = max(0, 1 - d) ** 1.6
            if a > 0.02:
                s.p(x, y, (255, 255, 255, int(255 * a)))
    return s


make("Glow", glow)
make("Heart", lambda s: (s.circle(5, 6, 3.5, hx("#e0433a")), s.circle(11, 6, 3.5, hx("#e0433a")),
                         s.poly([(1.5, 7), (14.5, 7), (8, 14.5)], hx("#e0433a")), s.rect(4, 4, 5, 5, hx("#ff9a8a"))))
make("Armor", lambda s: chest_plate(s, IRON))
make("Res_Iron", lambda s: ingot(s, IRON))
make("Res_Gold", lambda s: ingot(s, hx("#ffc828")))
make("Res_Emerald", lambda s: gem(s, hx("#3cdc64")))
make("Fx_Leaf", lambda s: (s.poly([(2, 14), (3, 6), (8, 2), (14, 2), (13, 8), (9, 13)], WHITE),
                           s.line(3, 13, 12, 4, shade(WHITE, 0.8))))
make("Fx_Confetti", lambda s: s.rect(4, 4, 11, 11, WHITE))

# Classes: a bust in the class's torso colour (architecture Classes.Rows Look torso) with a prop
CLASS = {
    "Brawler": ("#c9462c", lambda s: (s.rect(12, 9, 15, 12, hx("#c97a5a")), s.rect(13, 10, 14, 11, hx("#f2f2f2")))),
    "Builder": ("#e8b13a", lambda s: flat_block(s, hx("#f2f2f2"), 10, 9, 15, 14)),
    "Miner": ("#7d7d86", lambda s: (s.line(10, 9, 15, 14, DWOOD), s.line(10, 12, 13, 9, IRON, 2))),
    "Scout": ("#5ab0f0", lambda s: (s.rect(10, 12, 15, 14, DWOOD), s.rect(10, 10, 12, 12, DWOOD))),
    "Knight": ("#d8d8d8", lambda s: (s.rect(5, 0, 10, 3, IRON), s.rect(5, 3, 10, 3, OUTLINE))),
    "Forager": ("#5e7a2e", lambda s: (s.line(11, 8, 15, 14, DWOOD), s.rect(10, 8, 12, 10, IRON))),
    "Medic": ("#f2f2f2", lambda s: (s.rect(7, 9, 8, 13, hx("#e0433a")), s.rect(5, 10, 10, 11, hx("#e0433a")))),
    "Tank": ("#5e5e66", lambda s: (s.rect(9, 8, 15, 15, IRON), s.rect(11, 10, 13, 13, shade(IRON, 0.7)))),
}
for cid, (torso, prop) in CLASS.items():
    make("Class_" + cid, (lambda t, pr: (lambda s: bust(s, hx(t), pr)))(torso, prop))

# Items
make("Item_Steak", lambda s: (s.circle(8, 8, 5.5, hx("#a8452f")), s.circle(7, 7, 2.5, hx("#d9786a")),
                              s.rect(12, 11, 15, 13, hx("#f2f2f2"))))
make("Item_WoodSword", lambda s: sword(s, WOOD))
make("Item_StoneSword", lambda s: sword(s, hx("#9a9aa2")))
make("Item_Wool", lambda s: cube(s, hx("#ffffff"), hx("#e3e3e3")))
make("Item_Wood", lambda s: cube(s, hx("#c9945a"), WOOD))
make("Item_Shears", lambda s: (s.line(3, 3, 12, 12, IRON, 2), s.line(12, 3, 3, 12, IRON, 2),
                               s.circle(3.5, 12.5, 2.2, hx("#e0433a")), s.circle(12.5, 12.5, 2.2, hx("#e0433a"))))
make("Item_WoodPickaxe", lambda s: (s.line(4, 13, 11, 6, DWOOD, 2), s.poly([(3, 4), (8, 1), (14, 7), (11, 9), (8, 5), (5, 6)], WOOD)))
make("Item_Boots", lambda s: (s.rect(2, 4, 6, 12, DWOOD), s.rect(2, 12, 8, 14, DWOOD), s.rect(9, 4, 13, 12, WOOD),
                              s.rect(9, 12, 15, 14, WOOD)))
make("Item_ChainArmor", lambda s: (chest_plate(s, hx("#a0a0a8")), [s.p(x, y, OUTLINE) for y in range(6, 13, 2) for x in range(4, 12, 2)]))
make("Item_IronArmor", lambda s: chest_plate(s, IRON))
make("Item_IronAxe", lambda s: (s.line(4, 14, 11, 4, DWOOD, 2), s.poly([(9, 2), (14, 3), (14, 8), (10, 6)], IRON)))
make("Item_GoldenApple", lambda s: (s.circle(8, 9, 5.5, GOLD), s.rect(8, 2, 8, 4, DWOOD), s.rect(9, 2, 11, 3, XP),
                                    s.rect(5, 6, 6, 7, shade(GOLD, 1.3))))

# Modes
make("Mode_BedWars", lambda s: (s.rect(1, 8, 14, 12, hx("#e0433a")), s.rect(1, 6, 5, 8, WHITE), s.rect(1, 12, 2, 14, DWOOD),
                                s.rect(13, 12, 14, 14, DWOOD), s.rect(6, 8, 14, 8, shade(hx("#e0433a"), 1.2))))
make("Mode_SkyWars", lambda s: (s.rect(2, 7, 13, 9, hx("#62b83c")), s.poly([(3, 10), (12, 10), (8, 15)], hx("#8a5a3b")),
                                s.rect(5, 2, 10, 6, hx("#a8743f")), s.rect(5, 2, 10, 2, GOLD)))
make("Mode_Duels", lambda s: (s.line(2, 2, 12, 12, IRON, 2), s.line(13, 2, 3, 12, IRON, 2),
                              s.rect(1, 12, 3, 14, DWOOD), s.rect(12, 12, 14, 14, DWOOD)))
make("Mode_TNTRun", lambda s: (flat_block(s, hx("#d8483a"), 2, 2, 13, 13), s.rect(2, 6, 13, 9, WHITE),
                               s.rect(4, 7, 5, 8, OUTLINE), s.rect(7, 7, 8, 8, OUTLINE), s.rect(10, 7, 11, 8, OUTLINE)))
make("Mode_Spleef", lambda s: (cube(s, hx("#ffffff"), hx("#cfe3f2"), 0, 5, 10), s.line(9, 13, 14, 2, DWOOD, 1),
                               s.poly([(12, 1), (15, 1), (15, 5), (13, 5)], IRON)))
make("Mode_MurderMystery", lambda s: (s.circle(6, 6, 5, IRON), s.circle(6, 6, 3.4, hx("#9ccbf3")),
                                      s.line(9, 9, 14, 14, DWOOD, 2), s.rect(4, 4, 5, 5, WHITE)))

# Upgrades
make("Upgrade_StartBlocks", lambda s: (flat_block(s, hx("#f2f2f2"), 1, 8, 7, 14), flat_block(s, WOOD, 8, 8, 14, 14),
                                       flat_block(s, hx("#e8b13a"), 4, 2, 11, 7)))
make("Upgrade_StartIron", lambda s: (ingot(s, IRON), s.rect(10, 1, 12, 5, XP), s.rect(9, 2, 13, 4, XP)))
make("Upgrade_SharpStart", lambda s: sword(s, hx("#9a9aa2")))
make("Upgrade_ToughSkin", lambda s: (ICONS["Heart"](s), s.rect(11, 1, 12, 6, WHITE), s.rect(9, 3, 14, 4, WHITE)))
make("Upgrade_ApplePouch", lambda s: (s.circle(8, 10, 5.5, hx("#a8743f")), s.rect(6, 3, 10, 5, DWOOD), s.circle(8, 10, 2.6, GOLD)))
make("Upgrade_GoldRush", lambda s: (s.rect(2, 11, 9, 13, GOLD), s.rect(2, 8, 9, 10, shade(GOLD, 0.85)), s.rect(2, 5, 9, 7, GOLD),
                                    s.rect(11, 2, 12, 9, XP), s.poly([(9, 4), (14, 4), (11.5, 0.5)], XP)))

# Locker slots
make("Slot_Head", lambda s: hat(s, hx("#e07a2e"), "beanie"))
make("Slot_NameColor", lambda s: name_color(s, WHITE))
make("Slot_Title", lambda s: ribbon(s, GOLD))
make("Slot_Frame", lambda s: frame_icon(s, WOOD))
make("Slot_KillMessage", lambda s: bubble(s, WHITE))
make("Slot_DropTrail", lambda s: trail(s, GOLD, WHITE))
make("Slot_Cape", lambda s: cape(s, hx("#c9462c")))

# Crates and packs
make("Crate_Wood", lambda s: (flat_block(s, WOOD, 1, 3, 14, 14, DWOOD), s.rect(1, 7, 14, 7, DWOOD), s.rect(6, 6, 9, 9, IRON)))
make("Crate_Gem", lambda s: (flat_block(s, hx("#1f9e8f"), 1, 3, 14, 14, shade(hx("#1f9e8f"), 0.7)),
                             s.rect(1, 7, 14, 7, shade(hx("#1f9e8f"), 0.6)), gem(s, GEMC, 3.5, 4.5, True)))
make("Pack_GemPouch", lambda s: (s.circle(8, 10, 5, hx("#a8743f")), s.rect(6, 3, 10, 5, DWOOD), gem(s, GEMC, 3.5, 6, True)))
make("Pack_GemSack", lambda s: (s.circle(8, 10, 6, hx("#a8743f")), s.rect(5, 2, 11, 4, DWOOD), gem(s, GEMC, 1, 6, True), gem(s, GEMC, 6, 6, True)))
make("Pack_GemChest", lambda s: (flat_block(s, WOOD, 1, 7, 14, 14, DWOOD), gem(s, GEMC, 0, 0, True), gem(s, GEMC, 6, 1, True)))
make("Pack_GemVault", lambda s: (flat_block(s, IRON, 1, 6, 14, 14), s.rect(6, 9, 9, 12, GOLD), gem(s, GEMC, 0, -1, True),
                                 gem(s, GEMC, 4, 0, True), gem(s, GEMC, 8, -1, True)))

# Cosmetics (architecture Cosmetics.Rows; colours from the rows, else the rarity)
HEADS = {"Head_PumpkinHat": ("#e07a2e", "pumpkin"), "Head_Beanie": ("#5ab0f0", "beanie"), "Head_KnightHelm": ("#d8d8d8", "helm"),
         "Head_Crown": ("#ffc83d", "crown"), "Head_FlameHalo": ("#ff7a2e", "halo")}
for k, (c, kind) in HEADS.items():
    make("Cos_" + k, (lambda cc, kk: (lambda s: hat(s, hx(cc), kk)))(c, kind))
for k, c in {"Name_Leaf": "#e8a33d", "Name_Sky": "#5ab0f0", "Name_Ruby": "#e0433a", "Name_Emerald": "#3ccb6a", "Name_Gold": "#ffc83d"}.items():
    make("Cos_" + k, (lambda cc: (lambda s: name_color(s, hx(cc))))(c))
for k, r in {"Title_Rookie": "Common", "Title_Bridger": "Uncommon", "Title_BedBreaker": "Rare", "Title_Untouchable": "Epic",
             "Title_Legend": "Legendary", "Title_Mythic": "Mythic", "Title_Completionist": "Legendary"}.items():
    make("Cos_" + k, (lambda rr: (lambda s: ribbon(s, RAR[rr])))(r))
for k, c in {"Frame_Oak": "#a8743f", "Frame_Iron": "#d8d8d8", "Frame_Diamond": "#5ae6e6", "Frame_Ember": "#ff7a2e"}.items():
    make("Cos_" + k, (lambda cc: (lambda s: frame_icon(s, hx(cc))))(c))
for k, r in {"Kill_Bonk": "Common", "Kill_Yeet": "Uncommon", "Kill_Leaves": "Rare", "Kill_Pie": "Epic", "Kill_Thunder": "Legendary"}.items():
    make("Cos_" + k, (lambda rr: (lambda s: bubble(s, RAR[rr])))(r))
for k, (a, b) in {"Trail_Leaves": ("#e8742a", "#f5b82e"), "Trail_Sparks": ("#f5c033", "#ffffff"), "Trail_Emerald": ("#2fcf72", "#b8ffd8"),
                  "Trail_Ember": ("#ff7a2e", "#c9442a"), "Trail_Void": ("#7a4fd0", "#2a1840")}.items():
    make("Cos_" + k, (lambda aa, bb: (lambda s: trail(s, hx(aa), hx(bb))))(a, b))
for k, c in {"Cape_Red": "#c9462c", "Cape_Autumn": "#e07a2e", "Cape_Knight": "#5e5e66", "Cape_Emerald": "#3ccb6a",
             "Cape_Phoenix": "#ff7a2e", "Cape_Starfall": "#7a4fd0"}.items():
    make("Cos_" + k, (lambda cc: (lambda s: cape(s, hx(cc))))(c))

make("Res_Diamond", lambda s: gem(s, hx("#5ae6e6")))  # added for MatchHud #33; last so no existing cell moves

NO_OUTLINE = {"Glow", "Fx_Leaf", "Fx_Confetti"}


def main():
    os.makedirs(os.path.join(OUT, "16"), exist_ok=True)
    os.makedirs(os.path.join(OUT, "64"), exist_ok=True)
    keys = list(ICONS.keys())
    rows = math.ceil(len(keys) / COLS)
    cell = N * SCALE
    atlas = Image.new("RGBA", (COLS * cell, rows * cell), (0, 0, 0, 0))
    meta = {"atlas": "atlas.png", "cell": cell, "cols": COLS, "size": [COLS * cell, rows * cell], "icons": {}}
    for i, k in enumerate(keys):
        s = S()
        ICONS[k](s)
        if k not in NO_OUTLINE:
            s.outline()
        s.im.save(os.path.join(OUT, "16", k + ".png"))
        big = s.im.resize((cell, cell), Image.NEAREST)
        big.save(os.path.join(OUT, "64", k + ".png"))
        x, y = (i % COLS) * cell, (i // COLS) * cell
        atlas.paste(big, (x, y))
        meta["icons"][k] = {"file": "64/" + k + ".png", "atlas": {"x": x, "y": y, "w": cell, "h": cell}}
    atlas.save(os.path.join(OUT, "atlas.png"))
    with open(os.path.join(OUT, "icons.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(meta, f, indent=1)
    print(len(keys), "icons; atlas", atlas.size)


if __name__ == "__main__":
    main()
