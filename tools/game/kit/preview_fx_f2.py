"""VoxelWars Slice 11 F round 2: flat before / after previews of the redone effects, for Aiden's phone page.

Plain Python (numpy and Pillow from the user site, so not -I); run from the game folder:  python tools/kit/preview_fx_f2.py [--out <folder>]
Output (default reports/v1/wardrobe-art/s11-f2-redo/img): f2-<effect>.jpg (each under 300 KB), f2-textures.jpg, and
previews.json (what each frame drew, with its particle count).

What a frame is. A flat (orthographic) approximation, not a capture and not the F0 board's rig: render_fx_board.py cannot start
today (make_voxels.build_models refuses the Cos_Title rows and the new Cape_ rows of MetaConfig), so this draws a block figure the
rig's size (6 studs, 1.5-stud head) and simulates each emitter from its manifest row: the real soft texture and flipbook frame,
Size, Transparency and Color over the particle's age, Speed, SpreadAngle, Acceleration, Drag, Rotation, RotSpeed, the orbit
loop, VelocityParallel (the card turned along its flight) and VelocityPerpendicular (a ring laid flat, seen at a low angle),
and LightEmission as its share of additive light (the board's rule: background x (1 - alpha x (1 - LE)) + colour x alpha). Before:
the frozen rows (fx-manifest.json B and A, mythic- and legendary-manifest.json); after: art/kit/fx/f2/f2-manifest.json. Grounds:
the town's pale paving under its bright sky (medians of the F review's town stills), the arena grass for KillFx. Cape
attachment heights are approximate (row pivots spaced down the back); Studio retakes are the proof.
"""
import json
import math
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

GAME = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
ART = os.path.join(GAME, "art", "kit", "fx")
OUT = os.path.join(GAME, "reports", "v1", "wardrobe-art", "s11-f2-redo", "img")
PX = 34  # pixels a stud
TOWN = {"paving": (228, 225, 218), "grout": (200, 195, 184), "sky": (156, 207, 238)}
ARENA = {"grass": (155, 227, 98), "sky": (148, 210, 238)}
WARM = 6.0  # seconds of spawns before t, so loops are at their steady state
HEAD_TOP = 6.0


def load_json(rel):
    return json.load(open(os.path.join(ART, rel), encoding="utf-8"))


FX = load_json("fx-manifest.json")
MY = load_json("mythic/mythic-manifest.json")
LE_ = load_json("legendary/legendary-manifest.json")
F2 = load_json("f2/f2-manifest.json")
TEX = {}
for man in (FX, MY, LE_, F2):
    for t in man["textures"]:
        if t["style"] == "soft":
            TEX[t["key"]] = t
_cache = {}


def texture(key):
    if key not in _cache:
        t = TEX[key]
        img = np.asarray(Image.open(os.path.join(ART, t["file"])).convert("RGBA")).astype(np.float32) / 255
        lay = t.get("layout") or "None"
        n = 1 if lay == "None" else int(lay[4])
        _cache[key] = (img, n)
    return _cache[key]


def interp(keys, f):
    if keys is None:
        return 0.0
    if isinstance(keys, (int, float)):
        return float(keys)
    ts = [k[0] for k in keys]
    return float(np.interp(f, ts, [k[1] for k in keys]))


def hexrgb(h):
    return np.array([int(h[1:3], 16), int(h[3:5], 16), int(h[5:7], 16)], np.float32) / 255


def colour(keys, f):
    if isinstance(keys, str):
        return hexrgb(keys)
    ts = [k[0] for k in keys]
    cs = np.array([hexrgb(k[1]) for k in keys])
    return np.array([np.interp(f, ts, cs[:, i]) for i in range(3)], np.float32)


# ── emitters in one form: from an F0 look row or a roblox_props item row ──

DIRS = {"up": "Top", "down": "Bottom", "out": "Right", "in": "Left", "sphere": "Top", "none": "Top", "back": "Back"}


def from_f0(row, origin):
    out = []
    for e in row["emitters"]:
        lk = e
        sp = lk.get("spread", 0)
        spread = list(sp) if isinstance(sp, list) else [sp, sp]
        if lk.get("dir") == "sphere":
            spread = [180, 180]
        spin = lk.get("spin")
        out.append({"tex": e["texture"], "rate": e["rate"], "life": e["lifetime"] if isinstance(e["lifetime"], list) else [e["lifetime"]] * 2,
                    "burst": e["burst"], "at": lk.get("emit_at", [0.0]), "speed": lk.get("speed", [0, 0]), "spread": spread,
                    "dir": DIRS.get(lk.get("dir", "none"), "Top"), "speedless": lk.get("dir") == "none", "accel": lk.get("accel", 0.0),
                    "drag": lk.get("drag", 0.0), "size": lk.get("size"), "alpha": lk.get("alpha", [[0, 0], [1, 0]]),
                    "colour": lk.get("colour", "#FFFFFF"), "le": lk.get("le", 0.0), "orient": {"vpar": "VelocityParallel", "flat": "VelocityPerpendicular"}.get(lk.get("orient"), "FacingCamera"),
                    "rot": list(lk["rot"]) if lk.get("rot") else ([0, 360] if spin else [0, 0]), "spin": list(spin) if spin else [0, 0],
                    "fb": lk.get("fb"), "fps": lk.get("fps", 8), "zoff": lk.get("zoff", 0.0), "inherit": 0.0, "lock": False,
                    "origin": origin(lk), "shape": lk.get("shape", ["point"]), "tilt": 0.0, "orbit": None})
    return out


def from_item(effect, place):
    out = []
    for e in effect["emitters"]:
        a = effect["attachments"][e["attachment"]]
        out.append({"tex": e["Texture"], "rate": e["Rate"], "life": list(e["Lifetime"]), "burst": 0, "at": [0.0], "speed": list(e["Speed"]),
                    "spread": list(e["SpreadAngle"]), "dir": e["EmissionDirection"], "speedless": False, "accel": e["Acceleration"][1],
                    "drag": e["Drag"], "size": e["Size"], "alpha": e["Transparency"], "colour": e["Color"], "le": e["LightEmission"],
                    "orient": e["Orientation"], "rot": list(e["Rotation"]), "spin": list(e["RotSpeed"]),
                    "fb": {"Loop": "loop", "OneShot": "oneshot"}.get(e["FlipbookMode"]), "fps": e["FlipbookFramerate"] or 8,
                    "zoff": e["ZOffset"], "inherit": e["VelocityInheritance"], "lock": e["LockedToPart"], "origin": place(a),
                    "shape": ["point"], "tilt": float(e.get("Tilt", 0.0)), "orbit": a.get("orbit")})
    return out


def direction(em, origin_info, rng):
    """World direction (x right, y up, z toward the viewer) of one spawn."""
    kind, tilt = em["dir"], math.radians(em["tilt"])
    radial = origin_info.get("radial")
    if kind == "Top":
        d = np.array([0.0, 1.0, 0.0])
    elif kind == "Bottom":
        d = np.array([0.0, -math.cos(tilt), math.sin(tilt)])
    elif kind in ("Right", "Left") and radial is not None:
        up = np.array([0.0, 1.0, 0.0]) if em["orbit"]["plane"] == "xz" else np.array([0.0, 0.0, 1.0])
        d = (radial if kind == "Right" else -radial) * math.cos(tilt) + up * math.sin(tilt)
    elif kind == "Back":
        d = np.array([0.0, 0.0, 1.0])
    else:
        d = np.array([1.0 if kind == "Right" else -1.0, 0.0, 0.0])
    sx, sy = em["spread"]
    if sx >= 180 or sy >= 180:
        z = rng.random() * 2 - 1
        t = rng.random() * 2 * math.pi
        return np.array([math.sqrt(1 - z * z) * math.cos(t), z, math.sqrt(1 - z * z) * math.sin(t)])
    e1 = np.cross(d, [0.0, 0.0, 1.0])
    if np.linalg.norm(e1) < 1e-3:
        e1 = np.cross(d, [1.0, 0.0, 0.0])
    e1 /= np.linalg.norm(e1)
    e2 = np.cross(d, e1)
    d = d + math.tan(math.radians(sx) * (2 * rng.random() - 1)) * e1 + math.tan(math.radians(sy) * (2 * rng.random() - 1)) * e2
    return d / np.linalg.norm(d)


def particles(em, t, seed):
    """Every live particle of one emitter at time t: (pos, size, alpha, rgb, frame, angle, le, zoff, orient, vel)."""
    rng = np.random.default_rng(seed)
    times = []
    if em["burst"]:
        for ta in em["at"]:
            times += [ta] * em["burst"]
    if em["rate"] > 0:
        n = int(math.floor(WARM * em["rate"]))
        times += [t - WARM + (k + rng.random()) / em["rate"] for k in range(n)]
    out = []
    g = np.array([0.0, em["accel"], 0.0])
    k = em["drag"]
    for ts in times:
        life = em["life"][0] + (em["life"][1] - em["life"][0]) * rng.random()
        info = em["origin"](ts)
        shape = em["shape"]
        off = np.zeros(3)
        if shape[0] in ("sphere", "disc"):
            r_ = shape[1] * rng.random() ** 0.5
            th = rng.random() * 2 * math.pi
            off = np.array([math.cos(th) * r_, (rng.random() * 2 - 1) * r_ if shape[0] == "sphere" else 0.0, math.sin(th) * r_])
        d = direction(em, info, rng)
        v0 = np.zeros(3) if em["speedless"] else d * (em["speed"][0] + (em["speed"][1] - em["speed"][0]) * rng.random())
        v0 = v0 + em["inherit"] * info.get("vel", np.zeros(3))
        rot0 = em["rot"][0] + (em["rot"][1] - em["rot"][0]) * rng.random()
        spin = em["spin"][0] + (em["spin"][1] - em["spin"][0]) * rng.random()
        phase = rng.random()
        a = t - ts
        if a < 0 or a >= life:
            continue
        f = a / life
        if k > 0:
            disp = g / k * a + (v0 - g / k) * (1 - math.exp(-k * a)) / k
            vel = g / k + (v0 - g / k) * math.exp(-k * a)
        else:
            disp = v0 * a + 0.5 * g * a * a
            vel = v0 + g * a
        base = em["origin"](t)["pos"] if em["lock"] else info["pos"]
        pos = base + off + disp
        img, n = texture(em["tex"])
        frames = n * n
        if frames == 1 or not em["fb"]:
            idx = 0
        elif em["fb"] == "oneshot":
            idx = min(int(f * frames), frames - 1)
        else:
            idx = int(a * em["fps"] + phase * frames) % frames
        out.append({"pos": pos, "size": interp(em["size"], f), "alpha": 1 - interp(em["alpha"], f), "rgb": colour(em["colour"], f),
                    "idx": idx, "angle": rot0 + spin * a, "le": em["le"], "zoff": em["zoff"], "orient": em["orient"], "vel": vel,
                    "tex": em["tex"]})
    return out


# ── drawing ──

class Canvas:
    def __init__(self, w, h, centre, ground, sky, grout=None):
        self.w, self.h, self.cx, self.gy = w, h, centre[0], centre[1]
        self.img = np.zeros((h, w, 3), np.float32)
        horizon = int(h * 0.42)
        self.img[:horizon] = np.array(sky, np.float32) / 255
        self.img[horizon:] = np.array(ground, np.float32) / 255
        if grout:
            for y in range(horizon, h, 30):
                self.img[y:y + 2] = np.array(grout, np.float32) / 255
            for x in range(0, w, 60):
                self.img[horizon:, x:x + 2] = np.array(grout, np.float32) / 255

    def to_px(self, p):
        return self.cx + p[0] * PX, self.gy - p[1] * PX

    def rect(self, x0, y0, x1, y1, rgb):
        a, b = self.to_px((x0, y1)), self.to_px((x1, y0))
        self.img[max(0, int(a[1])):int(b[1]), max(0, int(a[0])):int(b[0])] = np.array(rgb, np.float32)

    def card(self, p):
        img, n = texture(p["tex"])
        cell = img.shape[0] // n
        r, c = divmod(p["idx"], n)
        sub = img[r * cell:(r + 1) * cell, c * cell:(c + 1) * cell]
        size = max(2, int(round(p["size"] * PX)))
        im = Image.fromarray((sub * 255).astype(np.uint8), "RGBA").convert("RGBa").resize((size, size), Image.BILINEAR)
        angle = -p["angle"]
        if p["orient"] == "VelocityParallel":
            v = p["vel"]
            angle = -math.degrees(math.atan2(v[0], v[1])) + p["angle"] * 0
        if angle:
            im = im.rotate(angle, resample=Image.BILINEAR, expand=True)
        if p["orient"] == "VelocityPerpendicular":
            im = im.resize((im.width, max(1, int(im.height * 0.3))), Image.BILINEAR)
        a = np.asarray(im.convert("RGBA")).astype(np.float32) / 255  # resized and turned premultiplied (no dark fringe)
        x, y = self.to_px(p["pos"])
        x0, y0 = int(round(x - a.shape[1] / 2)), int(round(y - a.shape[0] / 2))
        xs0, ys0 = max(0, x0), max(0, y0)
        xs1, ys1 = min(self.w, x0 + a.shape[1]), min(self.h, y0 + a.shape[0])
        if xs1 <= xs0 or ys1 <= ys0:
            return
        sub = a[ys0 - y0:ys1 - y0, xs0 - x0:xs1 - x0]
        alpha = sub[..., 3:4] * max(0.0, min(1.0, p["alpha"]))
        rgb = sub[..., :3] * p["rgb"]
        dst = self.img[ys0:ys1, xs0:xs1]
        self.img[ys0:ys1, xs0:xs1] = np.clip(dst * (1 - alpha * (1 - p["le"])) + rgb * alpha, 0, 1)

    def draw(self, parts):
        for p in sorted(parts, key=lambda q: (q["zoff"], q["pos"][2])):
            self.card(p)

    def figure(self, hat=None, cape=None, back=False, x=0.0):
        skin, shirt, pants = (0.78, 0.6, 0.47), (0.18, 0.72, 0.78), (0.2, 0.25, 0.65)
        self.rect(x - 1.0, 0.0, x + 1.0, 2.6, pants)
        self.rect(x - 1.0, 2.6, x + 1.0, 4.5, shirt)
        self.rect(x - 1.5, 2.7, x - 1.0, 4.5, skin if not back else shirt)
        self.rect(x + 1.0, 2.7, x + 1.5, 4.5, skin if not back else shirt)
        self.rect(x - 0.75, 4.5, x + 0.75, 6.0, skin if not back else (0.12, 0.1, 0.1))
        if cape:
            self.rect(x - 0.95, 1.0, x + 0.95, 4.45, cape)
        if hat:
            self.rect(x - 0.85, 5.9, x + 0.85, 6.45, hat)

    def jpeg(self):
        return Image.fromarray((np.clip(self.img, 0, 1) * 255).astype(np.uint8), "RGB")


def ribbon(cv, key, texkey, width, length, life, le):
    """A Trail seen from the side behind a runner going right at 16 studs a second (FaceCamera, WidthScale 1 -> 0.55, the F0
    Transparency keys, the texture wrapped every TextureLength studs of distance)."""
    img, _n = texture(texkey)
    run = 16.0
    steps = 140
    for i in range(steps):
        age0, age1 = life * i / steps, life * (i + 1) / steps
        f = age0 / life
        ws = np.interp(f, [0, 1], [1, 0.55])
        tr = np.interp(f, [0, 0.6, 1], [0, 0.2, 1])
        xw0, xw1 = -run * age1, -run * age0
        u0 = ((-xw1) / length) % 1.0
        h = width * ws
        px0, py0 = cv.to_px((xw0 - 0.5, 3.375 + h / 2))
        px1, py1 = cv.to_px((xw1 - 0.5, 3.375 - h / 2))
        cw, ch = max(1, int(px1 - px0) + 1), max(1, int(py1 - py0))
        col = int(u0 * img.shape[1]) % img.shape[1]
        cols = [(col - j) % img.shape[1] for j in range(cw)]
        strip = img[:, cols]
        strip = np.asarray(Image.fromarray((strip * 255).astype(np.uint8), "RGBA").convert("RGBa").resize((cw, ch), Image.BILINEAR)
                           .convert("RGBA")).astype(np.float32) / 255
        x0, y0 = int(px0), int(py0)
        xs1, ys1 = min(cv.w, x0 + cw), min(cv.h, y0 + ch)
        if x0 < 0 or y0 < 0 or xs1 <= x0:
            continue
        sub = strip[:ys1 - y0, :xs1 - x0]
        alpha = sub[..., 3:4] * (1 - tr)
        dst = cv.img[y0:ys1, x0:xs1]
        cv.img[y0:ys1, x0:xs1] = np.clip(dst * (1 - alpha * (1 - le)) + sub[..., :3] * alpha, 0, 1)


def label(img, text):
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, img.width, 22], fill=(24, 24, 30))
    d.text((8, 5), text, fill=(255, 220, 140))
    return img


def strip(images, path):
    w = sum(i.width for i in images) + 6 * (len(images) - 1)
    h = max(i.height for i in images)
    out = Image.new("RGB", (w, h), (22, 22, 28))
    x = 0
    for i in images:
        out.paste(i, (x, 0))
        x += i.width + 6
    q = 88
    out.save(path, quality=q)
    while os.path.getsize(path) > 290_000 and q > 40:
        q -= 8
        out.save(path, quality=q)
    return os.path.getsize(path)


def trail_frame(key, after):
    row = next(t for t in FX["trails"] if t["key"] == key)
    width = {"Common": 1.6, "Uncommon": 1.6, "Rare": 1.8, "Epic": 2.0, "Legendary": 2.2, "Mythic": 2.2}[row["rarity"]]
    texkey = next((t["texture"] for t in F2["trails"] if t["key"] == key), key) if after else key
    cv = Canvas(520, 300, (420, 270), TOWN["paving"], TOWN["sky"], TOWN["grout"])
    ribbon(cv, key, texkey, width, row["textureLength"], row["lifetime"], row["lightEmission"])
    n = 0
    if after:
        e = next(x for x in F2["effects"] if x["key"] == key)

        def origin(lk):
            return lambda ts: {"pos": np.array([16.0 * ts - 0.5, 3.375, 0.0])}
        ems = from_f0(e, origin)
        parts = [p for i, em in enumerate(ems) for p in particles(em, 0.0, 70 + i)]
        cv.draw(parts)
        n = len(parts)
    cv.figure(back=False, x=0.0)
    return label(cv.jpeg(), "%s %s" % ("AFTER" if after else "BEFORE", "(ribbon + stream)" if after else "(ribbon only)")), n


def kill_frame(row, t, tag):
    cv = Canvas(330, 300, (165, 270), ARENA["grass"], ARENA["sky"])

    def origin(lk):
        return lambda ts: {"pos": np.array([lk.get("x", 0.0), lk.get("y", 0.0), lk.get("z", 0.0)])}
    ems = from_f0(row, origin)
    parts = [p for i, em in enumerate(ems) for p in particles(em, t, 11 + i)]
    cv.draw(parts)
    return label(cv.jpeg(), "%s %.2f S" % (tag, t)), len(parts)


def place_item(effect, back):
    hat = effect["kind"] == "Hat"
    rows_y = {"Row1": 4.45, "Row2": 3.75, "Row3": 3.05, "Row4": 2.35, "Row5": 1.65}

    def place(a):
        pos = np.array(a["pos"], float)
        if hat:
            base = np.array([pos[0], HEAD_TOP + pos[1], -pos[2]])
        else:
            base = np.array([pos[0], rows_y[a["parent"]] + pos[1], pos[2]])
        orbit = a.get("orbit")

        def at(ts):
            if not orbit:
                return {"pos": base}
            th = math.radians(orbit["degs"]) * ts
            if orbit["plane"] == "xz":
                radial = np.array([math.cos(th), 0.0, math.sin(th)])
                tang = np.array([-math.sin(th), 0.0, math.cos(th)])
            else:
                radial = np.array([math.cos(th), math.sin(th), 0.0])
                tang = np.array([-math.sin(th), math.cos(th), 0.0])
            w = math.radians(orbit["degs"]) * orbit["r"]
            return {"pos": base + radial * orbit["r"], "radial": radial, "vel": tang * w}
        return at
    return place


HOST_COLOUR = {"Mythic_FlameHalo": ((1.0, 0.55, 0.15), None), "Mythic_Starfall": (None, (0.13, 0.13, 0.36)),
               "Mythic_Void": (None, (0.16, 0.08, 0.3)), "Legendary_Crown": ((0.95, 0.75, 0.2), None),
               "Legendary_EmberLantern": ((0.8, 0.35, 0.15), None)}


def item_frame(effect, t, tag):
    hat = effect["kind"] == "Hat"
    cv = Canvas(330, 330, (165, 300), TOWN["paving"], TOWN["sky"], TOWN["grout"])
    ems = from_item(effect, place_item(effect, not hat))
    parts = [p for i, em in enumerate(ems) for p in particles(em, t, 31 + i)]
    behind = [p for p in parts if p["zoff"] < 0]
    front = [p for p in parts if p["zoff"] >= 0]
    cv.draw(behind)
    h, c = HOST_COLOUR[effect["key"]]
    cv.figure(hat=h, cape=c, back=not hat)
    cv.draw(front)
    return label(cv.jpeg(), "%s %s %.1f S" % (tag, "FRONT" if hat else "BACK", t)), len(parts)


def textures_sheet(path):
    keys = [t["key"] for t in F2["textures"]]
    tiles = []
    for bg in (TOWN["paving"], ARENA["grass"], (40, 40, 50)):
        row = []
        for k in keys:
            img, n = texture(k)
            im = Image.fromarray((img * 255).astype(np.uint8), "RGBA")
            im.thumbnail((256 if img.shape[1] <= 256 else 512, 128 if img.shape[1] > 256 else 256))
            tile = Image.new("RGB", (im.width + 12, im.height + 12), bg)
            tile.paste(im, (6, 6), im)
            row.append(tile)
        tiles.append(row)
    w = max(sum(t.width for t in r) for r in tiles)
    h = sum(max(t.height for t in r) for r in tiles)
    out = Image.new("RGB", (w, h), (22, 22, 28))
    y = 0
    for r in tiles:
        x = 0
        for t in r:
            out.paste(t, (x, y))
            x += t.width
        y += max(t.height for t in r)
    out.save(path, quality=88)
    return os.path.getsize(path)


def main():
    out = OUT
    if "--out" in sys.argv:
        out = sys.argv[sys.argv.index("--out") + 1]
    os.makedirs(out, exist_ok=True)
    record = {"version": 1, "pxPerStud": PX, "frames": {}}
    for key in ("Trail_Bubbles", "Trail_Snow", "Trail_Petals", "Trail_Storm"):
        b, nb = trail_frame(key, False)
        a, na = trail_frame(key, True)
        size = strip([b, a], os.path.join(out, "f2-%s.jpg" % key))
        record["frames"][key] = {"file": "f2-%s.jpg" % key, "bytes": size, "particles": [nb, na]}
    rows_b = {e["key"]: e for e in FX["effects"] if "B" in e["directions"]}
    kill_after = next(e for e in F2["effects"] if e["key"] == "Kill_Star")
    for name, row, tag in (("Kill_Pumpkin", rows_b["Kill_Pumpkin"], "PUMPKIN POP"), ("Kill_Star-before", rows_b["Kill_Star"], "STARBURST BEFORE"),
                           ("Kill_Star-after", kill_after, "STARBURST AFTER")):
        frames, counts = [], []
        for t in (0.15, 0.35, 0.7):
            img, n = kill_frame(row, t, tag)
            frames.append(img)
            counts.append(n)
        size = strip(frames, os.path.join(out, "f2-%s.jpg" % name))
        record["frames"][name] = {"file": "f2-%s.jpg" % name, "bytes": size, "particles": counts}
    items_before = {e["key"]: e for e in MY["effects"] + LE_["effects"]}
    for e in F2["items"]:
        key = e["key"]
        frames, counts = [], []
        for eff, t, tag in ((items_before[key], 2.0, "BEFORE"), (e, 2.0, "AFTER"), (e, 3.0, "AFTER")):
            img, n = item_frame(eff, t, tag)
            frames.append(img)
            counts.append(n)
        size = strip(frames, os.path.join(out, "f2-%s.jpg" % key))
        record["frames"][key] = {"file": "f2-%s.jpg" % key, "bytes": size, "particles": counts}
    record["frames"]["textures"] = {"file": "f2-textures.jpg", "bytes": textures_sheet(os.path.join(out, "f2-textures.jpg"))}
    with open(os.path.join(os.path.dirname(out), "previews.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(record, f, indent=1)
    for k, v in record["frames"].items():
        print(k, v)


if __name__ == "__main__":
    main()
