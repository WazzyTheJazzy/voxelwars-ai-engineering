"""Generates placeholder store art for Hooked After Dark (icon + 2 thumbnail variants for A/B tests).
Usage: python3 art/make_art.py   -> writes art/icon_512.png, art/thumb_A.png, art/thumb_B.png
Replace with real art when you can; these follow the plan's CTR rules: one focal point,
high contrast (warm orange/yellow on dark teal), readable at 150 px, no tiny details."""
import math, os, random
from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
FONT = "/usr/share/fonts/truetype/google-fonts/Poppins-Bold.ttf"
SS = 2  # supersampling


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def gradient(w, h, stops):
    img = Image.new("RGB", (w, h))
    d = ImageDraw.Draw(img)
    for y in range(h):
        t = y / (h - 1)
        for i in range(len(stops) - 1):
            (t0, c0), (t1, c1) = stops[i], stops[i + 1]
            if t0 <= t <= t1:
                d.line([(0, y), (w, y)], fill=lerp(c0, c1, (t - t0) / max(1e-6, t1 - t0)))
                break
    return img


def glow(size, center, radius, color, blur):
    layer = Image.new("RGBA", size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    x, y = center
    d.ellipse([x - radius, y - radius * 0.6, x + radius, y + radius * 0.6], fill=color + (255,))
    return layer.filter(ImageFilter.GaussianBlur(blur))


def draw_eye(img, cx, cy, w, h):
    """The Lurker's eye: almond shape, yellow iris, black slit pupil, glow."""
    size = img.size
    img.alpha_composite(glow(size, (cx, cy), w * 0.75, (255, 170, 40), w * 0.18))
    d = ImageDraw.Draw(img)
    # almond = intersection of two big circles -> approximate with polygon
    pts = []
    for i in range(0, 361, 4):
        a = math.radians(i)
        x = cx + (w / 2) * math.cos(a)
        y = cy + (h / 2) * math.sin(a) * (abs(math.cos(a)) ** 0.15 if False else 1) * (1 - 0.25 * abs(math.cos(a)))
        pts.append((x, y))
    d.polygon(pts, fill=(20, 10, 5))
    # iris
    ir = h * 0.46
    iris = Image.new("RGBA", size, (0, 0, 0, 0))
    di = ImageDraw.Draw(iris)
    for k in range(int(ir), 0, -1):
        t = k / ir
        di.ellipse([cx - k, cy - k, cx + k, cy + k], fill=lerp((255, 245, 150), (230, 120, 10), t) + (255,))
    mask = Image.new("L", size, 0)
    ImageDraw.Draw(mask).polygon(pts, fill=255)
    img.paste(iris, (0, 0), Image.composite(iris, Image.new("RGBA", size), mask).split()[3])
    d = ImageDraw.Draw(img)
    # slit pupil
    pw, ph = ir * 0.22, ir * 0.9
    d.ellipse([cx - pw, cy - ph, cx + pw, cy + ph], fill=(5, 0, 0))
    # highlight
    hr = ir * 0.16
    d.ellipse([cx - ir * 0.5 - hr, cy - ir * 0.5 - hr, cx - ir * 0.5 + hr, cy - ir * 0.5 + hr], fill=(255, 255, 230))


def draw_teeth(d, cx, top_y, width, n, tooth_h):
    step = width / n
    for i in range(n):
        x0 = cx - width / 2 + i * step
        h = tooth_h * (0.7 + 0.3 * math.sin(i * 1.7) ** 2)
        d.polygon([(x0, top_y), (x0 + step, top_y), (x0 + step / 2, top_y + h)], fill=(235, 228, 205))


def draw_bobber(d, x, y, r):
    d.line([(x, y - r * 2.2), (x, y - r)], fill=(240, 240, 240), width=max(2, int(r * 0.15)))
    d.pieslice([x - r, y - r, x + r, y + r], 180, 360, fill=(230, 45, 45))
    d.pieslice([x - r, y - r, x + r, y + r], 0, 180, fill=(250, 250, 250))
    d.ellipse([x - r, y - r, x + r, y + r], outline=(20, 20, 20), width=max(2, int(r * 0.08)))


def ripples(d, x, y, r, n=3, color=(120, 220, 230)):
    for i in range(1, n + 1):
        rr = r * (1 + i * 0.8)
        d.ellipse([x - rr * 1.8, y - rr * 0.35, x + rr * 1.8, y + rr * 0.35], outline=color, width=max(2, int(r * 0.08)))


def water_line(d, w, y, amp, color, width):
    pts = [(x, y + amp * math.sin(x / (w / 9))) for x in range(0, w + 1, 4)]
    d.line(pts, fill=color, width=width)


def stars(d, w, h, n, seed=3):
    rnd = random.Random(seed)
    for _ in range(n):
        x, y, r = rnd.uniform(0, w), rnd.uniform(0, h), rnd.uniform(1, 3) * SS
        d.ellipse([x - r, y - r, x + r, y + r], fill=(220, 230, 255))


def outlined_text(d, xy, text, font, fill, outline, stroke, anchor="mm"):
    d.text(xy, text, font=font, fill=fill, stroke_width=stroke, stroke_fill=outline, anchor=anchor)


def make_icon(path):
    S = 512 * SS
    img = gradient(S, S, [(0, (12, 18, 45)), (0.42, (20, 40, 70)), (0.43, (10, 60, 75)), (1, (2, 12, 20))]).convert("RGBA")
    d = ImageDraw.Draw(img)
    stars(d, S, S * 0.4, 25)
    waterline = S * 0.42
    draw_eye(img, S * 0.5, S * 0.70, S * 0.78, S * 0.36)
    d = ImageDraw.Draw(img)
    # darken the eye slightly with "water" overlay so it reads as underwater
    over = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(over).rectangle([0, waterline, S, S], fill=(0, 60, 80, 60))
    img.alpha_composite(over)
    d = ImageDraw.Draw(img)
    water_line(d, S, waterline, S * 0.008, (90, 200, 210), int(S * 0.012))
    ripples(d, S * 0.5, waterline + S * 0.01, S * 0.04)
    d.line([(S * 1.02, -S * 0.02), (S * 0.5, waterline - S * 0.09)], fill=(235, 235, 235), width=int(S * 0.006))
    draw_bobber(d, S * 0.5, waterline - S * 0.01, S * 0.06)
    img = img.resize((512, 512), Image.LANCZOS)
    img.convert("RGB").save(path)


def make_thumb(path, headline, sub):
    W, H = 1920 * SS, 1080 * SS
    img = gradient(W, H, [(0, (10, 14, 40)), (0.5, (22, 40, 72)), (0.51, (8, 55, 70)), (1, (1, 8, 14))]).convert("RGBA")
    d = ImageDraw.Draw(img)
    stars(d, W, H * 0.45, 60)
    # moon
    img.alpha_composite(glow((W, H), (W * 0.84, H * 0.16), H * 0.12, (200, 220, 255), H * 0.05))
    d = ImageDraw.Draw(img)
    d.ellipse([W * 0.84 - H * 0.07, H * 0.16 - H * 0.07, W * 0.84 + H * 0.07, H * 0.16 + H * 0.07], fill=(235, 240, 255))
    waterline = H * 0.5
    # the Lurker below the boat: eye + jaw
    draw_eye(img, W * 0.5, H * 0.74, H * 0.62, H * 0.3)
    d = ImageDraw.Draw(img)
    draw_teeth(d, W * 0.5, H * 0.9, H * 0.9, 11, H * 0.09)
    over = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(over).rectangle([0, waterline, W, H], fill=(0, 70, 90, 70))
    img.alpha_composite(over)
    d = ImageDraw.Draw(img)
    water_line(d, W, waterline, H * 0.006, (90, 200, 210), int(H * 0.008))
    # tiny boat + lantern + fisher silhouette
    bx, by = W * 0.5, waterline - H * 0.005
    d.polygon([(bx - H * 0.16, by - H * 0.05), (bx + H * 0.16, by - H * 0.05), (bx + H * 0.11, by + H * 0.02), (bx - H * 0.11, by + H * 0.02)], fill=(70, 45, 30))
    d.ellipse([bx - H * 0.035, by - H * 0.2, bx + H * 0.035, by - H * 0.13], fill=(15, 15, 20))  # head
    d.rectangle([bx - H * 0.03, by - H * 0.14, bx + H * 0.03, by - H * 0.05], fill=(15, 15, 20))  # body
    img.alpha_composite(glow((W, H), (bx + H * 0.12, by - H * 0.12), H * 0.07, (255, 180, 60), H * 0.03))
    d = ImageDraw.Draw(img)
    d.rectangle([bx + H * 0.105, by - H * 0.145, bx + H * 0.135, by - H * 0.095], fill=(255, 210, 90))
    d.line([(bx + H * 0.02, by - H * 0.1), (bx - H * 0.38, by - H * 0.27)], fill=(120, 80, 50), width=int(H * 0.008))  # rod
    d.line([(bx - H * 0.38, by - H * 0.27), (bx - H * 0.42, waterline)], fill=(235, 235, 235), width=int(H * 0.003))
    draw_bobber(d, bx - H * 0.42, waterline, H * 0.018)
    ripples(d, bx, waterline + H * 0.01, H * 0.05, 2)
    # text
    big = ImageFont.truetype(FONT, int(H * 0.13))
    small = ImageFont.truetype(FONT, int(H * 0.055))
    outlined_text(d, (W * 0.5, H * 0.13), headline, big, (255, 190, 60), (10, 5, 0), int(H * 0.012))
    outlined_text(d, (W * 0.5, H * 0.26), sub, small, (230, 240, 255), (10, 5, 0), int(H * 0.008))
    img = img.resize((1920, 1080), Image.LANCZOS)
    img.convert("RGB").save(path)


if __name__ == "__main__":
    make_icon(os.path.join(HERE, "icon_512.png"))
    make_thumb(os.path.join(HERE, "thumb_A.png"), "HOOKED AFTER DARK", "Fish by day. Survive the night.")
    make_thumb(os.path.join(HERE, "thumb_B.png"), "SOMETHING BIT BACK", "Rare fish only bite at night…")
    print("wrote icon_512.png, thumb_A.png, thumb_B.png")
