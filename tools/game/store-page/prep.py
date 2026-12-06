"""Store-page key art, step 1: bake character looks (skin + hair + eyes + team band) into one atlas each and dump the
sword sprite as pixels. Reads art/skins/upload only. python tools/store-page/prep.py"""
import json, os
from PIL import Image
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
UP = os.path.join(ROOT, 'art', 'skins', 'upload')
OUT = os.path.join(ROOT, 'art', 'store-page', 'work')
PARTS = ['Torso', 'Head', 'RightArm', 'LeftArm', 'RightLeg', 'LeftLeg']
FACES = ['Left', 'Right', 'Back', 'Front', 'Top', 'Bottom']
C = 64
def cell(part, face):
    i = PARTS.index(part) * 6 + FACES.index(face)
    return (i % 8) * C, (i // 8) * C
LOOKS = {  # every option is one the Locker and a match already offer
    'hero': dict(skin='Skin_Tan', hair='Hair_Ginger', eyes='Eyes_Green', band=(226, 48, 48)),
    'rival': dict(skin='Skin_Deep', hair='Hair_CurlyBlack', eyes='Eyes_Amber', band=(44, 120, 240)),
    'builder': dict(skin='Skin_Fair', hair='Hair_Blonde', eyes='Eyes_Grey', band=(44, 120, 240)),
    'ally': dict(skin='Skin_Brown', hair='Hair_Auburn', eyes='Eyes_Hazel', band=(226, 48, 48)),
}
band = Image.open(os.path.join(UP, 'TeamBand.png')).convert('RGBA').resize((C, C), Image.NEAREST)
for name, L in LOOKS.items():
    at = Image.open(os.path.join(UP, L['skin'] + '.png')).convert('RGBA')
    hair = Image.open(os.path.join(UP, L['hair'] + '.png')).convert('RGBA')
    for i, f in enumerate(FACES[:5]):
        at.alpha_composite(hair.crop((i * C, 0, (i + 1) * C, C)), cell('Head', f))
    eyes = Image.open(os.path.join(UP, L['eyes'] + '.png')).convert('RGBA').resize((C, C), Image.NEAREST)
    at.alpha_composite(eyes, cell('Head', 'Front'))
    r, g, b, a = band.split()
    tint = Image.merge('RGBA', tuple(ch.point(lambda v, k=k: v * k // 255) for ch, k in zip((r, g, b), L['band'])) + (a,))
    for f in ('Front', 'Back', 'Left', 'Right'):
        at.alpha_composite(tint, cell('Torso', f))
    at.save(os.path.join(OUT, f'look_{name}.png'))
for item in ('IronSword', 'StoneSword', 'WoodSword', 'IronPickaxe'):
    im = Image.open(os.path.join(UP, 'items', item + '.png')).convert('RGBA').resize((16, 16), Image.NEAREST)
    px = [[x, 15 - y, *im.getpixel((x, y))[:3]] for y in range(16) for x in range(16) if im.getpixel((x, y))[3] > 128]
    json.dump(px, open(os.path.join(OUT, item + '.json'), 'w'))
print('ok')
