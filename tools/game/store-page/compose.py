"""Store-page key art, step 3: sky, glow, logo and captions over the renders and the real screenshots.
python tools/store-page/compose.py  ->  art/store-page/{icon-512,thumb-1,thumb-2,thumb-3}.png"""
import math, os, random
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageEnhance, ImageChops

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
WORK = os.path.join(ROOT, 'art', 'store-page', 'work')
OUT = os.path.join(ROOT, 'art', 'store-page')
IMPACT = 'C:/Windows/Fonts/impact.ttf'
BLACK = 'C:/Windows/Fonts/ariblk.ttf'
INK = (22, 18, 40)


def font(size, path=IMPACT):
    return ImageFont.truetype(path, size)


def vgrad(size, top, bottom):
    w, h = size
    g = Image.new('RGB', (1, h))
    for y in range(h):
        t = y / (h - 1)
        g.putpixel((0, y), tuple(int(a + (b - a) * t) for a, b in zip(top, bottom)))
    return g.resize((w, h)).convert('RGBA')


def rays(size, centre, n=18, alpha=46, colour=(255, 255, 255)):
    w, h = size
    im = Image.new('RGBA', size, (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    R = int(math.hypot(w, h))
    for i in range(n):
        a0 = 2 * math.pi * i / n
        a1 = a0 + math.pi / n
        d.polygon([centre, (centre[0] + R * math.cos(a0), centre[1] + R * math.sin(a0)),
                   (centre[0] + R * math.cos(a1), centre[1] + R * math.sin(a1))], fill=colour + (alpha,))
    return im.filter(ImageFilter.GaussianBlur(2))


def clouds(size, seed, count, band, cell):
    """Blocky clouds: stacked white bricks, the game's voxel look."""
    rnd = random.Random(seed)
    im = Image.new('RGBA', size, (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for _ in range(count):
        x, y = rnd.randrange(-100, size[0]), rnd.randrange(*band)
        n = rnd.randrange(4, 9)
        for row, (o, k) in enumerate(((1, n - 2), (0, n), (rnd.choice((0, 1)), n - 1))):
            d.rectangle((x + o * cell, y + row * cell // 2, x + (o + k) * cell, y + (row + 1) * cell // 2),
                        fill=(255, 255, 255, 235 if row < 2 else 200))
    return im


def glow(layer, radius, colour, strength=1.0):
    a = layer.split()[3].filter(ImageFilter.GaussianBlur(radius)).point(lambda v: min(255, int(v * strength)))
    g = Image.new('RGBA', layer.size, colour + (0,))
    g.putalpha(a)
    return g


def pop(layer, sat=1.25, con=1.08):
    rgb = ImageEnhance.Contrast(ImageEnhance.Color(layer.convert('RGB')).enhance(sat)).enhance(con)
    out = rgb.convert('RGBA')
    out.putalpha(layer.split()[3])
    return out


def word(text, size, top, bottom, stroke, tilt=0, path=IMPACT, track=0):
    """Chunky block lettering: vertical gradient fill, ink outline, hard drop, top shine."""
    f = font(size, path)
    pad = stroke * 3 + 12
    widths = [f.getlength(c) + track for c in text]
    w, h = int(sum(widths)) + pad * 2, int(size * 1.25) + pad * 2
    mask = Image.new('L', (w, h), 0)
    fat = Image.new('L', (w, h), 0)
    x = pad
    for c, cw in zip(text, widths):
        ImageDraw.Draw(mask).text((x, pad), c, font=f, fill=255)
        ImageDraw.Draw(fat).text((x, pad), c, font=f, fill=255, stroke_width=stroke, stroke_fill=255)
        x += cw
    out = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    drop = Image.new('RGBA', (w, h), INK + (255,))
    out.paste(drop, (0, int(stroke * 1.1)), fat)
    out.paste(drop, (0, 0), fat)
    box = mask.getbbox()
    fill = vgrad((w, box[3] - box[1]), top, bottom)
    canvas = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    canvas.paste(fill, (0, box[1]))
    shine = Image.new('RGBA', (w, h), (255, 255, 255, 0))
    sd = ImageDraw.Draw(shine)
    sd.rectangle((0, box[1], w, box[1] + (box[3] - box[1]) * 0.16), fill=(255, 255, 255, 120))
    canvas.alpha_composite(shine)
    out.paste(canvas, (0, 0), mask)
    out = out.crop(out.getbbox())
    return out.rotate(tilt, expand=True, resample=Image.BICUBIC) if tilt else out


def chip(text, size, bg, fg=(255, 255, 255), pad=(26, 12), path=BLACK):
    f = font(size, path)
    tw = int(f.getlength(text))
    asc, desc = f.getmetrics()
    w, h = tw + pad[0] * 2, asc + desc + pad[1] * 2
    im = Image.new('RGBA', (w + 8, h + 14), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((4, 10, w + 4, h + 10), 14, fill=INK + (255,))
    d.rounded_rectangle((4, 2, w + 4, h + 2), 14, fill=bg + (255,), outline=INK + (255,), width=5)
    d.text((4 + pad[0], 2 + pad[1] - 2), text, font=f, fill=fg, stroke_width=3, stroke_fill=INK)
    return im


def logo(scale=1.0, tilt=-4):
    a = word('VOXEL', int(250 * scale), (255, 244, 120), (255, 150, 20), int(16 * scale), path=IMPACT, track=4 * scale)
    b = word('WARS', int(250 * scale), (255, 110, 90), (190, 20, 40), int(16 * scale), path=IMPACT, track=4 * scale)
    gap = int(22 * scale)
    im = Image.new('RGBA', (a.width + b.width + gap, max(a.height, b.height)), (0, 0, 0, 0))
    im.alpha_composite(a, (0, 0))
    im.alpha_composite(b, (a.width + gap, 0))
    return im.rotate(tilt, expand=True, resample=Image.BICUBIC)


def vignette(im, strength=110):
    w, h = im.size
    m = Image.new('L', (w, h), 0)
    ImageDraw.Draw(m).ellipse((-w * 0.2, -h * 0.25, w * 1.2, h * 1.25), fill=255)
    m = ImageChops.invert(m.filter(ImageFilter.GaussianBlur(w // 8))).point(lambda v: v * strength // 255)
    dark = Image.new('RGBA', (w, h), (10, 10, 40, 0))
    dark.putalpha(m)
    im.alpha_composite(dark)


def put(base, layer, xy, anchor='lt'):
    x, y = xy
    if 'r' in anchor:
        x -= layer.width
    if 'b' in anchor:
        y -= layer.height
    if 'c' in anchor:
        x -= layer.width // 2
    base.alpha_composite(layer, (int(x), int(y)))


def thumb1():
    W, H = 1920, 1080
    im = vgrad((W, H), (24, 96, 232), (150, 226, 255))
    im.alpha_composite(rays((W, H), (700, 470), alpha=38))
    im.alpha_composite(clouds((W, H), 7, 9, (40, 520), 54))
    r = pop(Image.open(os.path.join(WORK, 'render_hero.png')).convert('RGBA'))
    im.alpha_composite(glow(r, 26, (255, 255, 255), 0.55))
    im.alpha_composite(r)
    vignette(im)
    put(im, logo(0.86), (36, H - 22), 'lb')
    x = W - 36
    for text, bg in (('BOTS FILL EVERY MATCH', (38, 132, 240)), ('6 MODES', (226, 48, 48))):
        c = chip(text, 46, bg)
        put(im, c, (x, 34), 'rt')
        x -= c.width + 8
    return im.convert('RGB')


def icon():
    S = 1024
    im = vgrad((S, S), (255, 196, 40), (236, 44, 44))
    im.alpha_composite(rays((S, S), (S // 2, 430), n=16, alpha=52, colour=(255, 240, 150)))
    r = pop(Image.open(os.path.join(WORK, 'render_icon.png')).convert('RGBA'))
    r = r.resize((int(S * 1.12), int(S * 1.12)), Image.LANCZOS)
    layer = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    layer.alpha_composite(r, (-70, -215))
    im.alpha_composite(glow(layer, 34, (255, 255, 255), 0.9))
    edge = layer.split()[3].filter(ImageFilter.MaxFilter(13))
    ink = Image.new('RGBA', (S, S), INK + (255,))
    im.paste(ink, (0, 0), edge)
    im.alpha_composite(layer)
    a = word('VOXEL', 215, (255, 250, 150), (255, 170, 20), 17, tilt=-5)
    b = word('WARS', 250, (255, 255, 255), (190, 225, 255), 18, tilt=-5)
    put(im, a, (S // 2 - 40, 610), 'ct')
    put(im, b, (S // 2 + 40, 770), 'ct')
    return im.convert('RGB').resize((512, 512), Image.LANCZOS)


def band(im, y0, y1, colour=(12, 14, 40), alpha=200):
    w = im.width
    g = Image.new('L', (1, y1 - y0))
    for y in range(y1 - y0):
        g.putpixel((0, y), int(alpha * min(1, y / ((y1 - y0) * 0.55))))
    layer = Image.new('RGBA', (w, y1 - y0), colour + (0,))
    layer.putalpha(g.resize((w, y1 - y0)))
    im.alpha_composite(layer, (0, y0))


def thumb2():
    """The real hub town (a play-session still), cropped to 16:9, with the meta loop named."""
    W, H = 1920, 1080
    src = Image.open(os.path.join(ROOT, 'art', 'world', 'town-art-01-plaza.jpg')).convert('RGB')
    w = int(src.height * 16 / 9)
    x0 = (src.width - w) // 2
    im = src.crop((x0, 0, x0 + w, src.height)).resize((W, H), Image.LANCZOS)
    im = ImageEnhance.Color(im).enhance(1.15).convert('RGBA')
    band(im, H - 330, H)
    put(im, word('ONE TOWN. SIX GAMES.', 150, (255, 244, 120), (255, 150, 20), 11, tilt=0, track=2), (W // 2, H - 300), 'ct')
    chips = [chip(t, 44, c) for t, c in (('8 CLASSES', (226, 48, 48)), ('UPGRADES', (56, 178, 60)), ('CHESTS', (240, 150, 20)),
                                         ('LOCKER', (38, 132, 240)), ('LEADERBOARDS', (150, 80, 220)))]
    total = sum(c.width for c in chips) + 14 * (len(chips) - 1)
    x = (W - total) // 2
    for c in chips:
        put(im, c, (x, H - 104))
        x += c.width + 14
    return im.convert('RGB')


def thumb3():
    """The six mode statues from the hub kit (the game's own models), each named."""
    W, H = 1920, 1080
    src = Image.open(os.path.join(ROOT, 'art', 'world', 'statues-still-1.png')).convert('RGB')
    src = src.crop((215, 160, 1425, 841)).resize((W, H), Image.LANCZOS)
    im = ImageEnhance.Contrast(ImageEnhance.Color(src).enhance(1.35)).enhance(1.08).convert('RGBA')
    band(im, H - 380, H, alpha=225)
    top = Image.new('RGBA', (W, 260), (12, 14, 40, 0))
    g = Image.new('L', (1, 260))
    for y in range(260):
        g.putpixel((0, y), int(190 * (1 - y / 260)))
    top.putalpha(g.resize((W, 260)))
    im.alpha_composite(top)
    put(im, word('PICK YOUR FIGHT', 170, (255, 244, 120), (255, 150, 20), 12, track=2), (W // 2, 26), 'ct')
    names = (('BED WARS', (226, 48, 48)), ('SKY WARS', (38, 132, 240)), ('DUELS', (240, 150, 20)), ('TNT RUN', (200, 40, 40)),
             ('SPLEEF', (60, 170, 220)), ('MYSTERY', (150, 80, 220)))
    xs = (184, 484, 773, 1084, 1361, 1700)
    for (t, c), x in zip(names, xs):
        put(im, chip(t, 40, c, pad=(18, 10)), (x, H - 300), 'ct')
    put(im, word('SIX VOXEL MINIGAMES IN ONE LOBBY', 84, (255, 255, 255), (190, 225, 255), 8, track=2), (W // 2, H - 170), 'ct')
    return im.convert('RGB')


if __name__ == '__main__':
    for name, fn in (('thumb-1', thumb1), ('icon-512', icon), ('thumb-2', thumb2), ('thumb-3', thumb3)):
        im = fn()
        im.save(os.path.join(OUT, name + '.png'))
        im.resize((im.width // 2, im.height // 2) if im.width > 600 else im.size).save(os.path.join(WORK, f'small_{name}.jpg'), quality=88)
        print(name, im.size)
