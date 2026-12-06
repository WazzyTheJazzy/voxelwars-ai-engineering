"""VoxelWars item and cosmetic icons the UI atlas lacks, in the same 16x16 pixel style (experience-designer, 2026-11-02).

Reuses the drawing helpers in tools/icons/make_icons.py, so outlines, cubes, swords, capes and ribbons match the atlas.
Output: art/icons/items/<key>.png at 128 px (nearest x8), one image per icon, for Theme.Icons rows. The atlas is not
touched, so existing cells keep their ids. Everything is drawn by code; re-running gives the same pixels.
Usage: python make_item_icons.py [--sheet <png>]
"""
import argparse
import importlib.util
import os

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
_spec = importlib.util.spec_from_file_location("make_icons", os.path.join(HERE, "..", "icons", "make_icons.py"))
mi = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(mi)

S, hx, shade, cube, sword, chest_plate, cape, ribbon = mi.S, mi.hx, mi.shade, mi.cube, mi.sword, mi.chest_plate, mi.cape, mi.ribbon
DWOOD, IRON, RAR = mi.DWOOD, mi.IRON, mi.RAR
OUT = os.path.normpath(os.path.join(HERE, "..", "..", "art", "icons", "items"))
SIZE = 128

BRIGHT_IRON = hx("#e6e6ee")
DIAMOND = hx("#5ae6e6")


def speckle(s, points, c):
    for x, y in points:
        s.p(x, y, c)


def clay(s):
    cube(s, hx("#b9775a"), hx("#a06248"))
    speckle(s, [(3, 8), (5, 11), (6, 8), (10, 8), (12, 10), (13, 7), (7, 3), (10, 4), (5, 4)], hx("#8a5038"))


def glass(s):
    frame = hx("#8fc4e8")
    cube(s, hx("#e4f5ff"), hx("#c8e6ff"))
    # Shine across both faces, and the pane edges, so it reads as glass and not a pale block.
    for x, y in [(3, 7), (4, 8), (3, 8), (4, 9), (5, 10), (10, 7), (11, 6), (10, 8), (11, 7), (12, 6)]:
        s.p(x, y, hx("#ffffff"))
    s.line(1, 5, 1, 11, frame)
    s.line(8, 8, 8, 14, frame)
    s.line(14, 5, 14, 11, frame)
    s.line(1, 5, 8, 8, frame)
    s.line(8, 8, 14, 5, frame)


def endstone(s):
    cube(s, hx("#efefb8"), hx("#e2e2a8"))
    speckle(s, [(3, 7), (5, 9), (3, 11), (6, 12), (10, 7), (12, 9), (10, 11), (13, 11), (6, 3), (9, 4), (11, 4), (7, 5)], hx("#c0c088"))


def obsidian(s):
    cube(s, hx("#3c2a66"), hx("#2a1e46"))
    speckle(s, [(3, 8), (5, 10), (6, 7), (4, 12), (10, 8), (12, 7), (11, 11), (13, 9), (7, 3), (10, 4), (5, 4)], hx("#7a58c0"))


def cobble(s):
    cube(s, hx("#969696"), hx("#7c7c7c"))
    speckle(s, [(3, 7), (4, 7), (6, 9), (3, 10), (4, 10), (6, 12), (10, 8), (11, 8), (13, 7), (11, 11), (12, 11), (6, 3), (7, 3), (10, 4), (5, 5)], hx("#5a5a5a"))


def pickaxe(head):
    def draw(s):
        s.line(4, 13, 11, 6, DWOOD, 2)
        s.poly([(3, 4), (8, 1), (14, 7), (11, 9), (8, 5), (5, 6)], head)
        speckle(s, [(5, 4), (6, 3), (7, 3), (8, 2)], shade(head, 1.3))
    return draw


def shovel(s):
    s.line(3, 13, 9, 7, DWOOD, 2)
    s.poly([(8, 5), (11, 2), (14, 2), (14, 5), (11, 8)], DIAMOND)
    speckle(s, [(11, 3), (12, 3), (10, 4), (11, 4)], shade(DIAMOND, 1.3))


def knife(s):
    s.line(13, 2, 8, 7, BRIGHT_IRON, 2)
    s.p(13, 2, shade(BRIGHT_IRON, 1.1))
    s.line(6, 7, 9, 10, hx("#e0433a"), 2)
    s.line(6, 10, 3, 13, hx("#2c2c34"), 2)


def bow(s):
    limb = DWOOD
    for a, b in (((4, 2), (9, 3)), ((9, 3), (12, 6)), ((12, 6), (13, 11))):
        s.line(a[0], a[1], b[0], b[1], limb, 2)
    s.line(4, 3, 13, 12, hx("#e8e8e8"))
    s.line(3, 13, 11, 5, hx("#c9945a"))
    speckle(s, [(11, 4), (12, 4), (11, 5), (10, 4)], BRIGHT_IRON)
    speckle(s, [(3, 12), (2, 13), (3, 14), (4, 13)], hx("#e0433a"))


def starter_cape(s):
    """The atlas's cape in Cape_Starter's in-world colour. The pale hem and the gem clasp set it apart from Autumn."""
    cape(s, hx("#f2a201"))
    for x in range(16):
        for y in (12, 13):
            if s.px[x, y][3] > 0:
                s.p(x, y, hx("#fff1c4"))
    s.rect(7, 2, 8, 3, hx("#e23df2"))
    s.p(7, 2, hx("#ffa8ff"))


def starter_title(s):
    """Pioneer: the atlas's title ribbon in its rarity colour (Epic), with an amber star on it."""
    amber = hx("#ffd24a")
    ribbon(s, RAR["Epic"])
    speckle(s, [(7, 5), (8, 5), (5, 6), (6, 6), (7, 6), (8, 6), (9, 6), (10, 6), (6, 7), (7, 7), (8, 7), (9, 7)], amber)
    speckle(s, [(6, 8), (7, 8), (8, 8), (9, 8), (5, 9), (6, 9), (9, 9), (10, 9)], shade(amber, 0.85))


ICONS = {
    "Cos_Cape_Starter": starter_cape,
    "Cos_Title_Starter": starter_title,
    "Item_Clay": clay,
    "Item_Glass": glass,
    "Item_EndStone": endstone,
    "Item_Obsidian": obsidian,
    "Item_Cobble": cobble,
    "Item_IronSword": lambda s: sword(s, BRIGHT_IRON),
    "Item_DiamondSword": lambda s: sword(s, DIAMOND),
    "Item_IronPickaxe": pickaxe(BRIGHT_IRON),
    "Item_DiamondPickaxe": pickaxe(DIAMOND),
    "Item_DiamondShovel": shovel,
    "Item_DiamondArmor": lambda s: chest_plate(s, DIAMOND),
    "Item_Knife": knife,
    "Item_Gun": bow,
}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--sheet")
    args = ap.parse_args()
    os.makedirs(OUT, exist_ok=True)
    images = {}
    for key, draw in ICONS.items():
        s = S()
        draw(s)
        s.outline()
        big = s.im.resize((SIZE, SIZE), Image.NEAREST)
        big.save(os.path.join(OUT, key + ".png"), optimize=True)
        images[key] = big
    print(len(images), "icons at", SIZE, "px")
    if args.sheet:
        # New icons beside the atlas's own, on the well colour, so the style can be judged together.
        atlas_keys = ["Item_WoodSword", "Item_StoneSword", "Item_Wool", "Item_Wood", "Item_WoodPickaxe", "Item_IronArmor", "Item_ChainArmor", "Item_IronAxe"]
        sheet = Image.new("RGBA", (7 * 136 + 8, 3 * 136 + 8), (15, 42, 58, 255))
        x, y = 8, 8
        for key in atlas_keys[:8] + list(images):
            if key in images:
                im = images[key]
            else:
                s = S()
                mi.ICONS[key](s)
                s.outline()
                im = s.im.resize((SIZE, SIZE), Image.NEAREST)
            sheet.alpha_composite(im, (x, y))
            x += 136
            if x > 6 * 136 + 8:
                x, y = 8, y + 136
        sheet.save(args.sheet)


if __name__ == "__main__":
    main()
