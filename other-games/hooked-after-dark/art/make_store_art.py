"""Store icon + thumbnails from the real fish renders (art/renders/*.png, made by render_heroes.py).
python3 art/make_store_art.py  ->  art/icon_512.png, art/thumb_A.png, art/thumb_B.png
Design rules: one big focal character, rainbow "+1" branding (the trend), high contrast, readable at 150 px."""
import math, os, random
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageChops

HERE = os.path.dirname(os.path.abspath(__file__))
R = os.path.join(HERE, "renders")
FONT = "/usr/share/fonts/truetype/google-fonts/Poppins-Bold.ttf"
RAINBOW = [(255, 70, 70), (255, 160, 50), (255, 235, 70), (80, 230, 110), (70, 170, 255), (170, 90, 255), (255, 70, 200)]


def rainbow_strip(w, h, horizontal=True):
    img = Image.new("RGB", (w, h))
    d = ImageDraw.Draw(img)
    n = len(RAINBOW) - 1
    span = w if horizontal else h
    for i in range(span):
        t = i / max(1, span - 1) * n
        k = min(int(t), n - 1)
        f = t - k
        c = tuple(int(RAINBOW[k][j] + (RAINBOW[k + 1][j] - RAINBOW[k][j]) * f) for j in range(3))
        if horizontal:
            d.line([(i, 0), (i, h)], fill=c)
        else:
            d.line([(0, i), (w, i)], fill=c)
    return img


def rainbow_text(base, xy, text, size, stroke, anchor="mm", angle=0):
    font = ImageFont.truetype(FONT, size)
    W, H = base.size
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    d.text(xy, text, font=font, fill=(0, 0, 0, 255), stroke_width=stroke, stroke_fill=(10, 5, 20, 255), anchor=anchor)
    mask = Image.new("L", (W, H), 0)
    ImageDraw.Draw(mask).text(xy, text, font=font, fill=255, anchor=anchor)
    bbox = mask.getbbox()
    if bbox:
        strip = rainbow_strip(bbox[2] - bbox[0], bbox[3] - bbox[1])
        fill = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        fill.paste(strip, (bbox[0], bbox[1]))
        layer.paste(fill, (0, 0), mask)
        # glossy highlight on the top half of the letters
        gloss = Image.new("L", (W, H), 0)
        ImageDraw.Draw(gloss).rectangle([0, bbox[1], W, bbox[1] + (bbox[3] - bbox[1]) * 0.42], fill=70)
        white = Image.new("RGBA", (W, H), (255, 255, 255, 255))
        layer.paste(white, (0, 0), ImageChops.multiply(gloss, mask))
    if angle:
        layer = layer.rotate(angle, center=xy, resample=Image.BICUBIC)
    shadow = layer.split()[3].filter(ImageFilter.GaussianBlur(size * 0.06))
    sh = Image.new("RGBA", (W, H), (0, 0, 0, 160))
    base.paste(sh, (int(size * 0.05), int(size * 0.07)), shadow)
    base.alpha_composite(layer)


def outlined(base, xy, text, size, fill, stroke, anchor="mm"):
    font = ImageFont.truetype(FONT, size)
    ImageDraw.Draw(base).text(xy, text, font=font, fill=fill, stroke_width=stroke, stroke_fill=(10, 5, 20), anchor=anchor)


def background(W, H, seed=1):
    img = Image.new("RGBA", (W, H))
    d = ImageDraw.Draw(img)
    top, mid, water, deep = (40, 20, 90), (240, 110, 120), (30, 120, 160), (8, 35, 70)
    horizon = int(H * 0.52)
    for y in range(H):
        if y < horizon:
            t = y / horizon
            c = tuple(int(top[i] + (mid[i] - top[i]) * t ** 1.6) for i in range(3))
        else:
            t = (y - horizon) / (H - horizon)
            c = tuple(int(water[i] + (deep[i] - water[i]) * t) for i in range(3))
        d.line([(0, y), (W, y)], fill=c + (255,))
    # sun burst + rainbow rays
    cx, cy = W // 2, horizon
    rays = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    rd = ImageDraw.Draw(rays)
    for i in range(24):
        a0 = i * math.pi * 2 / 24
        a1 = a0 + math.pi / 30
        r = max(W, H)
        col = RAINBOW[i % len(RAINBOW)] + (60,)
        rd.polygon([(cx, cy), (cx + r * math.cos(a0), cy + r * math.sin(a0)), (cx + r * math.cos(a1), cy + r * math.sin(a1))], fill=col)
    img.alpha_composite(rays.filter(ImageFilter.GaussianBlur(6)))
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse([cx - H * 0.35, cy - H * 0.35, cx + H * 0.35, cy + H * 0.35], fill=(255, 230, 160, 170))
    img.alpha_composite(glow.filter(ImageFilter.GaussianBlur(H * 0.08)))
    # water sparkle lines
    rnd = random.Random(seed)
    d = ImageDraw.Draw(img)
    for _ in range(70):
        y = rnd.uniform(horizon + 6, H)
        x = rnd.uniform(0, W)
        L = rnd.uniform(20, 90) * (y - horizon) / (H - horizon) + 10
        d.line([(x - L, y), (x + L, y)], fill=(180, 230, 255, 90), width=max(1, int(H / 400)))
    return img


def fish(name, height, flip=False, glow=None):
    im = Image.open(os.path.join(R, name + ".png")).convert("RGBA")
    im = im.crop(im.getbbox())
    s = height / im.height
    im = im.resize((int(im.width * s), int(im.height * s)), Image.LANCZOS)
    if flip:
        im = im.transpose(Image.FLIP_LEFT_RIGHT)
    if glow:
        a = im.split()[3]
        pad = int(height * 0.12)
        g = Image.new("RGBA", (im.width + pad * 2, im.height + pad * 2), (0, 0, 0, 0))
        col = Image.new("RGBA", g.size, glow + (255,))
        m = Image.new("L", g.size, 0)
        m.paste(a, (pad, pad))
        m = m.filter(ImageFilter.GaussianBlur(pad * 0.45)).point(lambda v: min(255, v * 2))
        g.paste(col, (0, 0), m)
        g.alpha_composite(im, (pad, pad))
        im = g
    return im


def place(base, im, cx, cy):
    base.alpha_composite(im, (int(cx - im.width / 2), int(cy - im.height / 2)))


def badge(base, cx, cy, r, text, fill=(255, 220, 60)):
    d = ImageDraw.Draw(base)
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(10, 5, 20))
    d.ellipse([cx - r * 0.9, cy - r * 0.9, cx + r * 0.9, cy + r * 0.9], fill=fill)
    outlined(base, (cx, cy + r * 0.05), text, int(r * 0.8), (255, 255, 255), max(2, int(r * 0.09)))


def make_icon(path):
    S = 1024
    img = background(S, S, 3)
    place(img, fish("PescatriceSuprema", int(S * 0.62), glow=(255, 235, 120)), S * 0.52, S * 0.55)
    rainbow_text(img, (S * 0.5, S * 0.14), "+1", int(S * 0.24), int(S * 0.025))
    badge(img, S * 0.82, S * 0.84, S * 0.11, "⚡" if False else "+1")
    img = img.resize((512, 512), Image.LANCZOS)
    img.convert("RGB").save(path)


def make_thumb(path, headline, sub, lineup, label):
    W, H = 1920, 1080
    img = background(W, H, 5)
    for name, x, y, h, flip in lineup[1:]:
        place(img, fish(name, h, flip), x, y)
    name, x, y, h, flip = lineup[0]
    place(img, fish(name, h, flip, glow=(255, 235, 120)), x, y)
    rainbow_text(img, (W * 0.5, H * 0.13), headline, 150, 16)
    outlined(img, (W * 0.5, H * 0.27), sub, 64, (255, 255, 255), 8)
    if label:
        rainbow_text(img, (x, y + h * 0.62), label, 68, 8)
    for bx, by in ((W * 0.07, H * 0.4), (W * 0.93, H * 0.4), (W * 0.06, H * 0.88), (W * 0.94, H * 0.62)):
        badge(img, bx, by, 62, "+1")
    img.convert("RGB").save(path)


if __name__ == "__main__":
    make_icon(os.path.join(HERE, "icon_512.png"))
    make_thumb(os.path.join(HERE, "thumb_A.png"), "+1 CAST POWER", "EVERY SECOND — catch BRAINROT fish!",
               [("PescatriceSuprema", 960, 610, 470, False), ("TostapaneTunarino", 400, 720, 330, True), ("DiscoballAngleroni", 1520, 720, 330, False),
                ("DonuttoDorado", 650, 930, 220, True), ("BurgerfinBassolini", 1270, 930, 220, False)], "SECRET")
    make_thumb(os.path.join(HERE, "thumb_B.png"), "BRAINROT FISHING", "+1 Cast Power every second!",
               [("TrumpettoSharkatino", 1150, 610, 440, False), ("LurkerinoLarvissimo", 520, 660, 380, True), ("ToastiniTroutini", 1640, 860, 220, False)], "BRAINROT GOD")
    print("wrote icon_512.png, thumb_A.png, thumb_B.png")
