"""VoxelWars effect textures, Release 2 "Wardrobe" (Part B Slice 11): textured trails, particle flipbooks, emitter budgets.

Run headless (kitlib's noise lives with its paint, which needs Blender's Python; nothing here renders or touches Studio):
  "C:\\Program Files\\Blender Foundation\\Blender 5.1\\blender.exe" --factory-startup --background --python tools/kit/make_fx_tex.py -- \\
      [--only <key,...>] [--out <folder>] [--style crisp|soft|both]

Output (art/kit/fx/ unless --out names another folder; nothing else is written):
  <style>/trails/<key>.png     a Trail.Texture: RGBA 512 x 128, width along the trail (u, the time axis), height across it (v, 0 at
                               Attachment0, the top); Wrap rows tile in u with no seam (made periodic; the wrap step is checked)
  <style>/flipbooks/<key>.png  a ParticleEmitter.Texture: frames left to right, top to bottom, each 128 px, RGBA on a transparent
                               ground (Grid4x4, 16 frames, in both looks; a "sprite" is one frame, FlipbookLayout None)
  <style>/beams/<key>.png      a Beam.Texture (u along the beam), as a trail
  fx-manifest.json             per texture { key, style, kind, file, size, layout or mode, studs, pixelSha1, fileSha1, alphaCover,
                               bytes, gpuBytes }; per trail row its proposal (name, rarity, crates, colours, mode, length, lifetime,
                               light); per effect and direction its emitter plan
  fx-checks.json               seam (Wrap rows), the glow steps, flashes, bursts, the particle caps per scene and direction, sizes
  fx-contact.png               every texture over the hub floor, the arena grass and the sky, a flipbook's frames in a row

The two looks (F0's real choice; Aiden picks one). Both are crafted, non-voxel art: on 2026-11-10 Aiden asked for custom Blender
models instead of voxel hats and accessories, so the first draft's pixel-and-cube look ("Block Party") was dropped the same day.
  crisp (direction A, "Crisp Cut"): clean stylised shapes. The recipe is drawn, then its alpha is cut into flat layers (0, 1/3,
         2/3, 1 with a 0.035 anti-aliased step), its colour banded (6 levels a channel, smooth steps: cel tones, no airbrush), solid
         sprites and the leaf, snow and petal trails inked with a 2 px dark line; no halos; lines drawn 1.25 x bolder.
  soft  (direction B, "Glow Forge"): painterly glow. The recipe at full resolution, gradients and noise kept, glow sprites with a
         soft halo of their own colour.

Particle caps (Part B): at most 120 live particles in the hub, 80 in a match, half of each on a low-end device. EFFECTS lists every
planned emitter of an effect (rate a second, lifetime, burst, and its look); live = rate * max lifetime + burst (each Emit counted),
the worst case at once. check_caps() adds the effects a scene can show together and fails a scene over its cap:
  hub   = HUB_AURAS_FULL auras at their full tier + the rest of HUB_AURAS at their quiet tier + the trails of HUB_TRAILS players
          + a KillFx + a WinFx (the dressing room's previews)
  match = the larger of (MATCH_KILLS_AT_ONCE KillFx + the trails of MATCH_TRAILS players) and
          (KILLS_WITH_WIN KillFx + a WinFx + the trails); low-end: every emitter at its low rate and burst, every aura quiet.
KillFx reaches clients within 120 studs only, rate-limited (the server's job, Slice 11); Aura plays only in the hub.

Assumptions changed at F0 (2026-11-10), with the reason:
  - GROUNDS: the skeleton's "#2A2D3A" hub and "#C9D6E2" arena were guesses; the in-game captures (art/gear/gear-look-02/03/04) show
    a warm hall floor #F4AC4A and bright grass #9BE362 under a #94D2EE sky (medians of the captures). Both grounds are bright, so
    every effect needs an alpha body that reads on them; additive light alone washes out.
  - HUB_TRAILS = 6: CosmeticService.Dress attaches the DropTrail in the hub too (CosmeticService.luau 401-402), so when a trail has
    particles (direction B) the trails of the players in view count in the hub.
  - HUB_AURAS_FULL = 3: Part B's proof C134 names an aura LOD. Direction B's full-body aura plays in full on you and the 2 nearest
    players; the others take the quiet tier. Direction A's aura is quiet everywhere (its full and quiet tiers are the same).
  - KILLS_WITH_WIN = 1: the win ends the match, so only the deciding kill can overlap the WinFx (two KillFx and a WinFx at once
    cannot happen); MATCH_KILLS_AT_ONCE = 2 stays for the fighting part of a match.
  - The Wrap seam gate: the step ratio (last column to first over the mean step) flagged sparse textures whose petal edge sits on
    the wrap column (Trail_Petals 3.97 with no seam). The gate is now exact: the recipe painted with its origin moved half a
    texture must equal the texture rolled by half (at most 1 level in 8 bits), so the wrap pair is painted in one piece; the
    ratio is still reported (fx-checks.json seam.rows.*.ratio).
  - MAX_BURST = 40: Theme.Fx.MaxBurstSprites, the game's own burst cap; no Emit and no effect's live total goes over it.
  - GLOW_STEP: Part B's rarity look for loot (glow only from Epic up) as LightEmission: Common to Rare 0, Epic 0.5, Legendary 0.8,
    Mythic 1. Mythic adds one animated element (a turning ring, a twinkling star stream, an orbiting crown).

Mythic effects (2026-11-10, Slices 10-11): one fixed particle effect on each Mythic hat and cape (Flame Halo, Prism Halo,
Starfall Cape, Void Cape). Run with -- --mythic all (or effect keys): it writes only art/kit/fx/mythic/ (<style>/flipbooks/ in
both looks, mythic-manifest.json with each effect's attachments and its emitters as ParticleEmitter properties, mythic-checks.json,
mythic-contact.png), reads F0's files and proves them unchanged. The rows, tiers, rules and caps are in the "Mythic effects"
section below (MYTHIC, MYTHIC_RULES, check_mythic_rules, check_caps_mythic); F0's rows, textures and checks are untouched.
Legendary effects (2026-11-10, after Aiden approved the Mythic board): a weaker tier on Crown, Ember Lantern Crown, Phoenix Cape and
Thunder Cape. Run with -- --legendary all: it writes only art/kit/fx/legendary/ and proves the F0 and Mythic files and checks
unchanged (the "Legendary effects" section: LEGENDARY, LEGENDARY_ENVELOPE, check_legendary_rules, check_caps_tiers).

Approved and frozen: Aiden approved the Mythic effects on 2026-11-10 and the Legendary effects on 2026-11-11. art/kit/fx/frozen.json
pins each tier's files (textures, manifest, checks, contact sheet, host copies) and its board (media and page) by sha1. A frozen
tier's own folder is never written: --mythic and --legendary refuse it (exit 3) and rerun only into --out <folder>, where the
rerun's manifest (texture paths aside) and checks must equal the frozen ones (exit 2 if not). -- --frozen all checks every pinned
file on disk. A change to a frozen tier needs Aiden's approval and a new frozen record.

F0 picks (Aiden, 2026-11-15; Slice 11 decision 1): look B (soft) everywhere, KillFx B, Aura A, trails A (ribbon only; the Mythic
Void trail keeps its star stream), WinFx AB (F0_MIX). The mix takes each slot's rows from its own direction, so the F0 run adds
fx-checks.json "capsMix": check_caps, check_caps_mythic and check_caps_tiers on the chosen rows, check_rules on them, the look's
seam rows, Slice 11's fixed per-scene quotas (SLICE11_QUOTAS, decision 10, with C134 Caps' control) and the textures the mix uses.
  -- --mix DropTrail=A,KillFx=B,Aura=A,WinFx=AB [--out <folder>]   (Look=A|B optional, default B)
      with --out: the whole F0 run into <folder> (textures, manifest, checks) with that mix's capsMix; nothing else is written
      without --out: adds capsMix to the existing art/kit/fx/fx-checks.json only (the textures there must match fx-manifest.json)
The F0 tier is frozen as "f0" (the 23 soft files the mix uses, fx-manifest.json, fx-checks.json, fx-contact.png and the F0 board):
the F0 run and --mix refuse art/kit/fx/ (exit 3) and rerun only into --out <folder>, where the frozen mix's rerun must equal the
frozen manifest and checks (exit 2 if not); no texture is ever written over a pinned file (save_rgba refuses, exit 3).

F review redos (Aiden, 2026-11-18; the "F2" section near the end): -- --f2 [--out <folder>] paints the new soft textures (Fx_Bubble,
Fx_Petal, Fx_Flame and the repainted Trail_BubblesF2, Trail_SnowF2, Trail_PetalsF2) into art/kit/fx/f2/ only, with f2-manifest.json
(the redone rows, which tools/kit/make_fx_filing.py --f2 puts in place of their frozen rows by key), f2-checks.json (the frozen
rules and caps on the redone rows, every effect's cost before and after, the crowd scenarios) and f2-contact.png; every frozen tier
is read and proved unchanged. F2 is not frozen until Aiden re-reviews the retakes.

Status: F0 storyboard set (2026-11-10): 10 trails (5 upgraded, 5 new), 14 particle textures and a beam, in both looks, and the
KillFx / Aura / WinFx proposals (6 / 5 / 5) for both directions. The final set follows Aiden's pick at F0 and the P pool table.
"""
import hashlib
import json
import math
import os
import struct
import sys
import zlib

import numpy as np

sys.dont_write_bytecode = True
KIT_DIR = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, KIT_DIR)
from kitlib.rig import GAME  # noqa: E402
from kitlib.paint import hx, sstep, vnoise2, vnoise3  # noqa: E402

OUT_ROOT = os.path.join(GAME, "art", "kit", "fx")
FROZEN_PATH = os.path.join(OUT_ROOT, "frozen.json")  # the approved tiers' pinned files (see the docstring)
HUB_LIVE_MAX, MATCH_LIVE_MAX, LOW_END_FACTOR = 120, 80, 0.5
HUB_AURAS, MATCH_TRAILS, MATCH_KILLS_AT_ONCE = 6, 8, 2  # the worst case each scene plans for (hub: auras in view)
HUB_TRAILS = 6  # F0: trails are worn in the hub too (CosmeticService.Dress); see the docstring
HUB_AURAS_FULL = 3  # F0: aura LOD (C134): full on you and the 2 nearest, quiet beyond
KILLS_WITH_WIN = 1  # F0: only the deciding kill overlaps the WinFx
KILLFX_RANGE = 120  # studs: KillFx goes only to clients this close
MAX_BURST = 40  # Theme.Fx.MaxBurstSprites
MAX_FLASH_HZ = 3  # Theme.Fx.MaxFlashesPerSecond
SEAM_MAX = 1.5  # reported: a Wrap row's step from its last column to its first, over its mean step at the same phase
SEAM_ROLL_MAX = 1  # the gate: 8-bit levels between the texture rolled by half and the recipe painted with its origin moved by half
GROUNDS = {"hub floor": "#F4AC4A", "arena grass": "#9BE362", "sky": "#94D2EE"}  # F0: medians of the in-game captures
GLOW_STEP = {"Common": 0.0, "Uncommon": 0.0, "Rare": 0.0, "Epic": 0.5, "Legendary": 0.8, "Mythic": 1.0}
STYLES = {"crisp": {"direction": "A", "grid": 4, "line": 1.25}, "soft": {"direction": "B", "grid": 4, "line": 1.0}}
FRAME = 128  # px a flipbook frame or sprite
TRAIL_SIZE = (512, 128)  # 512 px over TextureLength 6.4 studs = 80 px a stud, the same as 128 px across the 1.6-stud width


# ─── PNG (RGBA, deterministic bytes) and sampling helpers ────────────────────


def save_rgba(rgba, path):
    """rgba: (h, w, 4) floats 0..1, row 0 the top. Plain zlib level 9, no metadata: the same pixels give the same file.
    A file a frozen tier pins (art/kit/fx/frozen.json) is never written, whatever the mode or --out (exit 3)."""
    refuse_pinned(path)
    a = (np.clip(rgba, 0, 1) * 255).round().astype(np.uint8)
    h, w = a.shape[:2]
    raw = b"".join(b"\x00" + a[y].tobytes() for y in range(h))

    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)
    return hashlib.sha1(a.tobytes()).hexdigest(), hashlib.sha1(png).hexdigest()


def grid(w, h):
    """u across 0..1 (left to right), v down 0..1 (top to bottom), texel centres."""
    u = (np.arange(w) + 0.5) / w
    v = (np.arange(h) + 0.5) / h
    return np.meshgrid(u, v)


def wrap_noise(u, v, period, scale_v, seed):
    """Value noise that tiles in u: sampled on a cylinder (vnoise3), period cells round, scale_v cells down."""
    r = period / (2 * math.pi)
    p = np.stack([np.cos(u * 2 * math.pi) * r, np.sin(u * 2 * math.pi) * r, v * scale_v], axis=-1).reshape(-1, 3)
    return vnoise3(p, seed).reshape(u.shape)


def over(dst, src):
    """src over dst, both (h, w, 4) straight alpha."""
    a = src[..., 3:4]
    out_a = a + dst[..., 3:4] * (1 - a)
    rgb = (src[..., :3] * a + dst[..., :3] * dst[..., 3:4] * (1 - a)) / np.maximum(out_a, 1e-6)
    return np.concatenate([rgb, out_a], axis=-1)


def disc(u, v, cu, cv, r, soft=0.5, wrap=True):
    du = u - cu
    if wrap:
        du = (du + 0.5) % 1.0 - 0.5
    d = np.sqrt(du * du + (v - cv) ** 2) / max(r, 1e-6)
    return 1.0 - sstep(1.0 - soft, 1.0, d)


def layer(colour, alpha):
    c = hx(colour) if isinstance(colour, str) else np.array(colour, float)
    return np.concatenate([np.broadcast_to(c, alpha.shape + (3,)), alpha[..., None]], axis=-1)


def mix(a, b, t):
    a = hx(a) if isinstance(a, str) else np.asarray(a, float)
    b = hx(b) if isinstance(b, str) else np.asarray(b, float)
    t = np.asarray(t, float)
    return a + (b - a) * (t[..., None] if t.ndim else t)


def blur(a, sigma):
    """Separable gaussian with wrapping rolls (a sprite keeps a margin, so nothing wraps into view)."""
    r = int(3 * sigma) + 1
    k = np.exp(-0.5 * (np.arange(-r, r + 1) / sigma) ** 2)
    k /= k.sum()
    out = sum(w * np.roll(a, i - r, axis=1) for i, w in enumerate(k))
    return sum(w * np.roll(out, i - r, axis=0) for i, w in enumerate(k))


def halo(img, sigma, strength):
    """A soft glow of the sprite's own colour under it (soft look)."""
    a = img[..., 3]
    pre = img[..., :3] * a[..., None]
    ba = blur(a, sigma)
    bp = np.stack([blur(pre[..., i], sigma) for i in range(3)], axis=-1)
    glow = np.concatenate([bp / np.maximum(ba[..., None], 1e-6), np.clip(ba * strength, 0, 1)[..., None]], axis=-1)
    return over(glow, img)


def crispify(img, outline=False, levels=6, steps=(0.12, 0.45, 0.8), edge=0.035, ink=2.0):
    """The crisp look: alpha cut into flat layers with an anti-aliased step at each threshold (a wake stays a clean see-through band,
    a sprite gets a hard edge), colour banded to `levels` a channel with smooth steps (cel tones instead of airbrush), and with
    outline a 2 px ink line of the shape's own colour darkened, under the shape (rolls wrap, so a Wrap trail's line wraps too)."""
    a = img[..., 3]
    lv = sum(sstep(th - edge, th + edge, a) for th in steps) / len(steps)
    x = np.clip(img[..., :3], 0, 1) * levels
    fl = np.floor(x)
    rgb = np.clip((fl + sstep(0.4, 0.6, x - fl)) / levels, 0, 1)
    out = np.dstack([rgb, lv])
    if outline:
        solid = sstep(0.4, 0.6, lv)
        dil = solid.copy()
        r = int(math.ceil(ink))
        for dy in range(-r, r + 1):
            for dx in range(-r, r + 1):
                if dx * dx + dy * dy <= ink * ink + 0.5:
                    dil = np.maximum(dil, np.roll(np.roll(solid, dy, 0), dx, 1))
        ring = np.clip(dil - solid, 0, 1)
        bs = blur(solid, 1.5)
        bp = np.stack([blur(rgb[..., i] * solid, 1.5) for i in range(3)], axis=-1)
        ncol = bp / np.maximum(bs[..., None], 1e-6) * 0.32
        out = over(np.dstack([ncol, ring * 0.95]), out)
    return out


# ─── Shapes in pixel space (signed distances; negative inside) ───────────────


class Canvas:
    """A texture being painted: X, Y pixel centres; wrap in X for a Wrap trail."""

    def __init__(self, w, h, wrap=False, shift=0, k=1.0, lk=1.0):
        self.w, self.h, self.wrap = w, h, wrap
        self.k, self.lk = k, lk  # sprite size and line weight multipliers (the crisp look draws its lines 1.25 x bolder)
        self.X, self.Y = np.meshgrid(np.arange(w) + 0.5 + shift, np.arange(h) + 0.5)
        self.u, self.v = self.X / w, self.Y / h
        self.img = np.zeros((h, w, 4))

    def local(self, cx, cy, rot=0.0):
        dx = self.X - cx
        if self.wrap:
            dx = (dx + self.w / 2) % self.w - self.w / 2
        dy = self.Y - cy
        c, s = math.cos(rot), math.sin(rot)
        return dx * c + dy * s, -dx * s + dy * c

    def put(self, colour, alpha):
        self.img = over(self.img, layer(colour, np.clip(alpha, 0, 1)))


def cov(d, aa=0.8):
    return np.clip(0.5 - d / aa, 0.0, 1.0)


def sd_circle(x, y, r):
    return np.sqrt(x * x + y * y) - r


def sd_ring(x, y, r, t):
    return np.abs(np.sqrt(x * x + y * y) - r) - t / 2


def sd_leaf(x, y, L, W, bend=0.0):
    """A pointed leaf along x, half-length L, half-width W (bend: one side fuller, a petal)."""
    t = np.clip(x / L, -1, 1)
    half = W * np.maximum(0, 1 - t * t) ** 0.85 * (1 + bend * t)
    return np.where(np.abs(x) <= L, np.abs(y) - half, np.hypot(np.abs(x) - L, y))


def sd_star(x, y, n, ro, ri, a0=-math.pi / 2):
    r = np.sqrt(x * x + y * y)
    a = np.arctan2(y, x) - a0
    seg = 2 * math.pi / n
    ph = (a / seg) % 1.0
    p = np.minimum(ph, 1 - ph) * 2  # 0 at a point, 1 between points
    rs = ro * (1 - p) + ri * p
    return r - rs


def sd_segment(x, y, ax, ay, bx, by):
    px, py = x - ax, y - ay
    vx, vy = bx - ax, by - ay
    h = np.clip((px * vx + py * vy) / max(vx * vx + vy * vy, 1e-9), 0, 1)
    return np.sqrt((px - vx * h) ** 2 + (py - vy * h) ** 2)


def sd_poly(x, y, pts):
    """Convex polygon, points counter-clockwise in screen space (y down) or clockwise; the sign is fixed below."""
    d = None
    n = len(pts)
    area = sum(pts[i][0] * pts[(i + 1) % n][1] - pts[(i + 1) % n][0] * pts[i][1] for i in range(n))
    s = 1.0 if area > 0 else -1.0
    for i in range(n):
        (ax, ay), (bx, by) = pts[i], pts[(i + 1) % n]
        ex, ey = bx - ax, by - ay
        L = math.hypot(ex, ey)
        dist = s * ((x - ax) * ey - (y - ay) * ex) / L
        d = dist if d is None else np.maximum(d, dist)
    return d


def snowflake(c, cx, cy, r, rot, col, edge, t=2.4):
    """Six arms with side branches."""
    x, y = c.local(cx, cy, rot)
    d = np.full(x.shape, 1e9)
    for k in range(6):
        a = k * math.pi / 3
        ex, ey = math.cos(a) * r, math.sin(a) * r
        d = np.minimum(d, sd_segment(x, y, 0, 0, ex, ey))
        for f in (0.55,):
            bx, by = math.cos(a) * r * f, math.sin(a) * r * f
            for s in (-1, 1):
                b2 = a + s * math.pi / 4
                d = np.minimum(d, sd_segment(x, y, bx, by, bx + math.cos(b2) * r * 0.35, by + math.sin(b2) * r * 0.35))
    c.put(edge, cov(d - t / 2 - 1.4))
    c.put(col, cov(d - t / 2))


def star5(c, cx, cy, r, rot, col, edge=None, ri=0.45):
    x, y = c.local(cx, cy, rot)
    d = sd_star(x, y, 5, r, r * ri)
    if edge:
        c.put(edge, cov(d - 1.2))
    c.put(col, cov(d))
    c.put("#FFFFFF", cov(sd_circle(x + r * 0.12, y + r * 0.12, r * 0.18)) * 0.8)


def glint(c, cx, cy, r, col="#FFFFFF", a=1.0):
    x, y = c.local(cx, cy, 0)
    d = sd_star(x, y, 4, r, r * 0.22, a0=0)
    c.put(col, cov(d) * a)


# ─── Trails (u along the trail, v across it; every shape wraps in u) ────────


def rng_points(seed, n, v0=0.2, v1=0.8):
    rng = np.random.default_rng(seed)
    out = []
    for i in range(n):
        out.append((((i + rng.random() * 0.8) / n), v0 + rng.random() * (v1 - v0), rng.random(), rng.random()))
    return out


def t_leaves(c, c1, c2, seed=5):
    """Falling Leaves: autumn leaves tumbling in a faint warm wake."""
    across = np.abs(c.v - 0.5) * 2
    wake = (1 - sstep(0.25, 1.0, across)) * 0.28 * (0.7 + 0.3 * wrap_noise(c.u, c.v, 12, 1.5, seed))
    c.put(c2, wake)
    cols = [c1, c2, "#C9462C"]
    for i, (pu, pv, r1, r2) in enumerate(rng_points(seed, 11, 0.22, 0.78)):
        L, W = (17 + r1 * 7) * c.k, (8 + r2 * 3) * c.k
        x, y = c.local(pu * c.w, pv * c.h, r1 * math.pi)
        d = sd_leaf(x, y, L, W)
        col = cols[i % 3]
        c.put("#7A3A16", cov(d - 1.6) * 0.9)
        shade = np.clip(0.5 + y / (2 * W), 0, 1)
        c.put(col, cov(d))
        c.put(mix(col, "#FFFFFF", 0.25), cov(d) * (1 - shade) * 0.5)
        c.put("#7A3A16", cov(np.abs(y) - 0.9) * (np.abs(x) < L * 0.8) * cov(d) * 0.75)


def t_sparks(c, c1, c2, seed=11):
    """Sparks, upgraded (V8: it read as the thinnest ribbon): a hot core with a dark-orange rim, a halo, sparks along it."""
    across = np.abs(c.v - 0.5) * 2
    flick = 0.8 + 0.2 * wrap_noise(c.u, c.v, 24, 2, seed)
    c.put(c2, (1 - sstep(0.3, 0.95, across)) * 0.55 * flick)
    c.put("#B4441A", (1 - sstep(0.30, 0.38, across)) * 0.95)  # the rim reads on bright grass
    c.put(c1, (1 - sstep(0.20, 0.28, across)) * flick)
    c.put("#FFFDF0", (1 - sstep(0.04, 0.12, across)) * flick)
    for pu, pv, r1, r2 in rng_points(seed, 20, 0.08, 0.92):
        glint(c, pu * c.w, pv * c.h, (5 + r1 * 7) * c.k, "#FFF6D8")


def t_emerald(c, c1, c2, seed=21):
    """Emerald Dust: a mint wake glittering with dust and a few cut emeralds."""
    across = np.abs(c.v - 0.5) * 2
    n = wrap_noise(c.u, c.v, 16, 2, seed)
    c.put(c2, (1 - sstep(0.2, 0.95, across)) * (0.35 + 0.25 * n))
    for pu, pv, r1, r2 in rng_points(seed, 34, 0.12, 0.88):
        glint(c, pu * c.w, pv * c.h, (3 + r1 * 5) * c.k, "#FFFFFF", 0.9)
    for pu, pv, r1, r2 in rng_points(seed + 1, 7, 0.3, 0.7):
        cx, cy, s = pu * c.w, pv * c.h, (9 + r1 * 5) * c.k
        x, y = c.local(cx, cy, 0)
        d = sd_poly(x, y, [(0, -s), (s * 0.7, 0), (0, s), (-s * 0.7, 0)])
        c.put("#0E5A2A", cov(d - 1.6))
        c.put(c1, cov(d))
        c.put("#1E8A44", cov(d) * (y > 0))
        c.put(c2, cov(sd_poly(x, y, [(0, -s * 0.8), (s * 0.4, -s * 0.15), (0, s * 0.1), (-s * 0.4, -s * 0.15)])) * 0.9)
        c.put("#FFFFFF", cov(sd_circle(x + s * 0.2, y + s * 0.45, 1.6)))


def t_ember(c, c1, c2, seed=31):
    """Ember: tongues of flame round a hot core, embers flicking off it."""
    across = np.abs(c.v - 0.5) * 2
    n1 = wrap_noise(c.u, c.v, 20, 2.5, seed)
    n2 = wrap_noise(c.u, c.v, 44, 4, seed + 3)
    edge = 0.62 + 0.30 * (n1 - 0.5) * 2 + 0.12 * (n2 - 0.5) * 2
    c.put("#7A1E10", (1 - sstep(edge - 0.02, edge + 0.06, across)) * 0.9)
    c.put(c2, (1 - sstep(edge - 0.10, edge - 0.04, across)))
    c.put(c1, (1 - sstep(edge * 0.62 - 0.05, edge * 0.62 + 0.02, across)))
    c.put("#FFD25A", (1 - sstep(edge * 0.3 - 0.04, edge * 0.3 + 0.03, across)))
    c.put("#FFF6D8", (1 - sstep(0.02, 0.08, across)) * 0.8)
    for pu, pv, r1, r2 in rng_points(seed, 16, 0.04, 0.96):
        if abs(pv - 0.5) < 0.25:
            continue
        x, y = c.local(pu * c.w, pv * c.h, 0)
        c.put("#FF7A2E", cov(sd_circle(x, y, (3.2 + r1 * 2.2) * c.k)))
        c.put("#FFE08A", cov(sd_circle(x, y, (1.4 + r1) * c.k)))


def t_void(c, c1, c2, seed=41):
    """Void: a strip of night torn through the air, violet rims, stars inside."""
    across = np.abs(c.v - 0.5) * 2
    n1 = wrap_noise(c.u, c.v, 14, 2.0, seed)
    n2 = wrap_noise(c.u, c.v, 30, 3.5, seed + 5)
    edge = 0.70 + 0.18 * (n1 - 0.5) * 2 + 0.08 * (n2 - 0.5) * 2
    body = 1 - sstep(edge - 0.03, edge + 0.02, across)
    c.put("#B58CFF", (1 - sstep(edge + 0.02, edge + 0.10, across)) * 0.95)
    c.put(c2, body * 0.96)
    neb = wrap_noise(c.u, c.v, 9, 1.6, seed + 9)
    c.put(c1, body * sstep(0.45, 0.8, neb) * 0.75)
    c.put("#3B2470", body * sstep(0.35, 0.6, n2) * 0.35)
    for pu, pv, r1, r2 in rng_points(seed, 40, 0.18, 0.82):
        x, y = c.local(pu * c.w, pv * c.h, 0)
        c.put("#FFFFFF", cov(sd_circle(x, y, (1.0 + r1 * 0.9) * c.lk)) * body)
    for pu, pv, r1, r2 in rng_points(seed + 2, 5, 0.3, 0.7):
        glint(c, pu * c.w, pv * c.h, (6 + r1 * 4) * c.k, "#F2E8FF")


def t_bubbles(c, c1, c2, seed=51):
    """Soap Bubbles: rings with a shine on a faint sky-blue wake."""
    across = np.abs(c.v - 0.5) * 2
    c.put(c1, (1 - sstep(0.3, 1.0, across)) * 0.18)
    for pu, pv, r1, r2 in rng_points(seed, 13, 0.22, 0.78):
        r = (7 + r1 * 13) * c.k
        x, y = c.local(pu * c.w, pv * c.h, 0)
        c.put(c2, cov(sd_circle(x, y, r)) * 0.22)
        c.put("#3F8FC4", cov(sd_ring(x, y, r, 3.6 * c.lk)) * 0.85)
        c.put(c1, cov(sd_ring(x, y, r, 2.2 * c.lk)))
        c.put("#FFFFFF", cov(sd_circle(x + r * 0.38, y + r * 0.38, r * 0.2)))


def t_snow(c, c1, c2, seed=61):
    """Snow Flurry: flakes in a frosty breath."""
    across = np.abs(c.v - 0.5) * 2
    c.put(c1, (1 - sstep(0.2, 1.0, across)) * (0.22 + 0.18 * wrap_noise(c.u, c.v, 18, 2, seed)))
    for pu, pv, r1, r2 in rng_points(seed, 10, 0.24, 0.76):
        snowflake(c, pu * c.w, pv * c.h, (11 + r1 * 6) * c.k, r2, "#FFFFFF", c2, t=2.4 * c.lk)
    for pu, pv, r1, r2 in rng_points(seed + 1, 22, 0.1, 0.9):
        x, y = c.local(pu * c.w, pv * c.h, 0)
        c.put("#FFFFFF", cov(sd_circle(x, y, 1.6 + r1 * 1.4)) * 0.9)


def t_petals(c, c1, c2, seed=71):
    """Blossom: petals tumbling in a pink breeze."""
    across = np.abs(c.v - 0.5) * 2
    c.put(c2, (1 - sstep(0.25, 1.0, across)) * 0.3)
    for i, (pu, pv, r1, r2) in enumerate(rng_points(seed, 13, 0.22, 0.78)):
        x, y = c.local(pu * c.w, pv * c.h, r1 * math.pi * 2)
        d = sd_leaf(x, y, (12 + r2 * 4) * c.k, 7.5 * c.k, bend=0.45)
        c.put("#C24A7E", cov(d - 1.5) * 0.8)
        c.put(c1, cov(d))
        c.put(c2, cov(d) * np.clip(x / 12, 0, 1) * 0.8)


def t_starlight(c, c1, c2, seed=81):
    """Starlight: a band of night sky with gold stars."""
    across = np.abs(c.v - 0.5) * 2
    n = wrap_noise(c.u, c.v, 12, 2, seed)
    edge = 0.66 + 0.12 * (n - 0.5) * 2
    body = 1 - sstep(edge - 0.05, edge + 0.03, across)
    c.put("#7E8CE0", (1 - sstep(edge + 0.02, edge + 0.09, across)) * 0.85)
    c.put(c1, body * 0.92)
    c.put("#1B2560", body * sstep(0.4, 0.75, wrap_noise(c.u, c.v, 22, 3, seed + 4)) * 0.6)
    for pu, pv, r1, r2 in rng_points(seed, 34, 0.2, 0.8):
        x, y = c.local(pu * c.w, pv * c.h, 0)
        c.put("#FFFFFF", cov(sd_circle(x, y, 0.9 + r1)) * body)
    for pu, pv, r1, r2 in rng_points(seed + 2, 7, 0.28, 0.72):
        star5(c, pu * c.w, pv * c.h, (8 + r1 * 5) * c.k, r2 * 1.2, c2, "#C98A1E")


def t_storm(c, c1, c2, seed=91):
    """Storm: a lightning bolt running the length of a storm cloud."""
    across = np.abs(c.v - 0.5) * 2
    n = wrap_noise(c.u, c.v, 16, 2.5, seed)
    c.put("#4A5A78", (1 - sstep(0.55 + 0.25 * n, 0.9 + 0.1 * n, across)) * 0.75)
    c.put("#2E3A52", (1 - sstep(0.5, 0.95, across)) * sstep(0.55, 0.8, n) * 0.5)
    rng = np.random.default_rng(seed)
    k = 9
    pts = [((i / k) * c.w, c.h * (0.5 + (0.26 if i % 2 else -0.26) * (0.6 + 0.4 * rng.random()))) for i in range(k)]
    pts.append((c.w, pts[0][1]))
    d = np.full(c.X.shape, 1e9)
    for (ax, ay), (bx, by) in zip(pts[:-1], pts[1:]):
        for off in (-c.w, 0, c.w):
            d = np.minimum(d, sd_segment(c.X, c.Y, ax + off, ay, bx + off, by))
    for i in (2, 6):
        ax, ay = pts[i]
        bx, by = ax + 26, ay + (18 if ay < c.h / 2 else -18)
        for off in (-c.w, 0, c.w):
            d = np.minimum(d, sd_segment(c.X, c.Y, ax + off, ay, bx + off, by) + 1.2)
    c.put(c1, np.exp(-((d / 9.0) ** 2)) * 0.7)
    c.put(c1, cov(d - 4.2 * c.lk))
    c.put(c2, cov(d - 2.4 * c.lk))
    for pu, pv, r1, r2 in rng_points(seed + 3, 10, 0.15, 0.85):
        glint(c, pu * c.w, pv * c.h, (4 + r1 * 4) * c.k, c2, 0.9)


def b_light(c, c1, c2, seed=101):
    """Beam_Light (Win_Beam): a column of light, u up the beam, v across it."""
    across = np.abs(c.v - 0.5) * 2
    n = wrap_noise(c.u, c.v, 10, 6, seed)
    c.put(c2, (1 - sstep(0.2, 1.0, across)) * (0.45 + 0.25 * n))
    c.put(c1, (1 - sstep(0.15, 0.45, across)) * (0.8 + 0.2 * n))
    c.put("#FFFFFF", (1 - sstep(0.03, 0.14, across)))


# ─── Particle frames (t 0..1 over the flipbook; each frame 128 px, its centre 64, 64) ─


def f_puff(c, t, seed=3):
    """Fx_Puff: a white cloud that swells, thins and breaks (the emitter tints it)."""
    r = (0.24 + 0.2 * t ** 0.6) * c.w
    x, y = c.local(c.w / 2, c.h / 2)
    lump = vnoise2(c.X / 18 + t * 0.4, c.Y / 18, seed)
    d = sd_circle(x, y, r * (0.86 + 0.28 * lump))
    a = cov(d, 3.0) * (1 - t) ** 1.1
    holes = vnoise2(c.X / 14, c.Y / 14 + t * 2.5, seed + 7) < t * 0.75
    a = np.where(holes, a * 0.2, a)
    shade = np.clip(0.5 + (x + y) / (2.6 * r), 0, 1)
    c.put(mix("#FFFFFF", "#C9CED8", shade), a)


def f_confetti(c, t, seed=0):
    """Fx_Confetti: a paper slip tumbling, front white, back grey (the emitter tints it). Loop."""
    ph = 2 * math.pi * t
    hgt = 0.04 + 0.14 * abs(math.cos(ph))
    x, y = c.local(c.w / 2, c.h / 2, math.radians(20 + 40 * t))
    d = sd_poly(x, y, [(-0.3 * c.w, -hgt * c.h), (0.3 * c.w, -hgt * c.h), (0.3 * c.w, hgt * c.h), (-0.3 * c.w, hgt * c.h)])
    face = "#FFFFFF" if math.cos(ph) >= 0 else "#B8B8B8"
    c.put(face, cov(d))
    c.put("#FFFFFF", cov(d) * cov(np.abs(y + hgt * c.h * 0.5) - 1.5) * 0.6)


def f_leaf(c, t, seed=0):
    """Fx_Leaf: a cream leaf with a dark vein, tumbling (tinted orange for autumn, pink for petals). Loop."""
    ph = 2 * math.pi * t
    x, y = c.local(c.w / 2, c.h / 2, ph)
    W = 0.18 * c.h * (0.25 + 0.75 * abs(math.cos(ph * 1.0)))
    d = sd_leaf(x, y, 0.38 * c.w, W)
    c.put("#8C6A50", cov(d - 2.5) * 0.9)
    c.put("#FFF4E6", cov(d))
    c.put("#D8C2AE", cov(d) * np.clip(y / max(W, 1), 0, 1) * 0.7)
    c.put("#8C6A50", cov(np.abs(y) - 1.6) * cov(d + 4) * 0.8)


def f_spark(c, t, seed=0):
    """Fx_Spark: a four-point twinkle that flares and fades. OneShot."""
    s = math.sin(math.pi * (0.12 + 0.88 * t)) ** 0.7  # visible from the first frame, gone on the last
    x, y = c.local(c.w / 2, c.h / 2, math.radians(15 * t))
    r = 0.44 * c.w * s + 1
    c.put("#FFFFFF", np.exp(-(x * x + y * y) / (2 * (0.12 * c.w * s + 1) ** 2)) * 0.9)
    c.put("#FFFFFF", cov(sd_star(x, y, 4, r, r * 0.16, a0=0)))


def f_mote(c, t, seed=0):
    """Fx_Mote: a soft dot that breathes (one pulse a loop; at 8 fps a loop is 2 s, 0.5 Hz). Loop."""
    p = 0.65 + 0.35 * math.cos(2 * math.pi * t)
    x, y = c.local(c.w / 2, c.h / 2)
    rr = x * x + y * y
    c.put("#FFFFFF", np.exp(-rr / (2 * (0.2 * c.w) ** 2)) * 0.55 * p)
    c.put("#FFFFFF", cov(sd_circle(x, y, 0.13 * c.w * (0.8 + 0.2 * p))))


def f_ring(c, t, seed=0):
    """Fx_Ring: a shockwave ring that widens and thins (laid flat). OneShot."""
    r = (0.12 + 0.34 * t ** 0.7) * c.w
    th = (0.11 - 0.08 * t) * c.w
    x, y = c.local(c.w / 2, c.h / 2)
    a = (1 - t) ** 1.2
    c.put("#FFFFFF", cov(sd_ring(x, y, r, th), 2.0) * a)
    c.put("#FFFFFF", cov(sd_circle(x, y, r - th * 0.5), 6.0) * 0.18 * a)


def f_aura_ring(c, t, seed=0):
    """Fx_AuraRing: a ground ring with twelve studs and an inner dashed ring (laid flat; Mythic turns it). Sprite."""
    x, y = c.local(c.w / 2, c.h / 2)
    c.put("#FFFFFF", cov(sd_ring(x, y, 0.40 * c.w, 0.045 * c.w)) * 0.95)
    ang = np.arctan2(y, x)
    dash = (np.cos(ang * 16) > 0)
    c.put("#FFFFFF", cov(sd_ring(x, y, 0.29 * c.w, 0.03 * c.w)) * dash * 0.7)
    for k in range(12):
        a = k * math.pi / 6
        px, py = math.cos(a) * 0.40 * c.w, math.sin(a) * 0.40 * c.w
        c.put("#FFFFFF", cov(sd_poly(x - px, y - py, [(0, -6), (6, 0), (0, 6), (-6, 0)])))


def f_star(c, t, seed=0):
    """Fx_Star: a five-point star turning a fifth of a turn a loop (seamless). Loop."""
    star5(c, c.w / 2, c.h / 2, 0.40 * c.w, 2 * math.pi / 5 * t, "#FFFFFF", "#BFA060")


def f_star_ring(c, t, seed=0):
    """Fx_StarRing: eight stars on a faint ring (laid flat and turned: the Mythic crown and Starburst ring). Sprite."""
    x, y = c.local(c.w / 2, c.h / 2)
    c.put("#FFFFFF", cov(sd_ring(x, y, 0.36 * c.w, 0.02 * c.w)) * 0.55)
    for k in range(8):
        a = k * math.pi / 4
        star5(c, c.w / 2 + math.cos(a) * 0.36 * c.w, c.h / 2 + math.sin(a) * 0.36 * c.w, 0.09 * c.w, a, "#FFFFFF", "#BFA060")


def f_bolt(c, t, seed=0):
    """Fx_Bolt: a bolt from the top of the frame to the bottom: lit for the first half, then fading (one flash). OneShot."""
    rng = np.random.default_rng(seed + 4)
    pts = [(c.w / 2, 0.0)]
    for i in range(1, 7):
        pts.append((c.w / 2 + (rng.random() - 0.5) * 0.42 * c.w, i * c.h / 6))
    d = np.full(c.X.shape, 1e9)
    for (ax, ay), (bx, by) in zip(pts[:-1], pts[1:]):
        d = np.minimum(d, sd_segment(c.X, c.Y, ax, ay, bx, by))
    a = 1.0 if t < 0.45 else max(0.0, 1 - (t - 0.45) / 0.55)
    c.put("#FFFFFF", np.exp(-((d / (0.08 * c.w)) ** 2)) * 0.6 * a)
    c.put("#FFFFFF", cov(d - 0.025 * c.w) * a)


def f_snow(c, t, seed=0):
    """Fx_Snow: one flake with a blue edge (turned by RotSpeed). Sprite."""
    snowflake(c, c.w / 2, c.h / 2, 0.40 * c.w, 0.0, "#FFFFFF", "#8EC9F2", t=0.07 * c.w * c.lk)


def f_coin(c, t, seed=0):
    """Fx_Coin: a gold coin spinning a full turn a loop (gold painted in; the emitter leaves it white). Loop."""
    ph = 2 * math.pi * t
    sx = abs(math.cos(ph))
    x, y = c.local(c.w / 2, c.h / 2)
    r = 0.36 * c.w
    rim_w = 0.06 * c.w
    wx = max(r * sx, 0.07 * c.w)
    d = np.sqrt((x / wx) ** 2 + (y / r) ** 2) - 1
    c.put("#8A5A10", cov(d * r - 1.5))
    c.put("#C98A1E", cov(d * r))
    inner = np.sqrt((x / max(wx - rim_w * sx, 0.04 * c.w)) ** 2 + (y / (r - rim_w)) ** 2) - 1
    c.put("#FFD25A", cov(inner * r))
    if sx > 0.35:
        sxx = x / max(sx, 1e-3)
        c.put("#E8A82A", cov(sd_star(sxx, y, 5, 0.17 * c.w, 0.08 * c.w)) * cov(inner * r))
    c.put("#FFF6D8", cov(sd_circle(x + wx * 0.45, y + r * 0.5, 0.05 * c.w)) * 0.9)


def f_seed(c, t, seed=0):
    """Fx_Seed: a pumpkin seed, cream with a rim and a shine (the emitter tints it; spun by RotSpeed). Sprite."""
    x, y = c.local(c.w / 2, c.h / 2, math.radians(25))
    d = sd_leaf(x, y, 0.36 * c.w, 0.2 * c.w, bend=0.35)
    c.put("#B8A27A", cov(d))
    c.put("#FFFFFF", cov(d + 0.035 * c.w))
    c.put("#F2E6CC", cov(d + 0.035 * c.w) * np.clip(y / (0.2 * c.w), 0, 1))
    c.put("#FFFFFF", cov(sd_circle(x + 0.12 * c.w, y + 0.06 * c.w, 0.05 * c.w)) * 0.9)


def f_wisp(c, t, seed=0):
    """Fx_Wisp: a tongue of violet smoke rising, curling and thinning, a bright rim (colours painted in). OneShot."""
    x, y = c.local(c.w / 2, c.h * (0.56 - 0.16 * t))
    yy = y / (0.38 * c.h)  # -1 at the tip (top), 1 at the base
    curl = (vnoise2(c.X / 34 + 3.1, c.Y / 30 + t * 1.2, seed) - 0.5) * 0.5 * c.w * np.clip(1 - yy, 0, 2) * 0.6
    half = (0.34 - 0.12 * t) * c.w * np.sqrt(np.clip((1 - yy) / 2, 0, 1)) * np.clip((1 + yy) / 2, 0, 1) ** 0.55
    d = np.where(np.abs(yy) <= 1, np.abs(x - curl) - half, 1e3)
    holes = vnoise2(c.X / 16, c.Y / 16 + t * 2.0, seed + 7) < t * 0.6
    a = (1 - t) ** 0.9 * min(1.0, 0.35 + t * 5)
    a = np.where(holes, a * 0.3, a)
    c.put("#B58CFF", cov(d - 3.5, 2.0) * a)
    c.put("#2A1748", cov(d, 2.0) * a)
    c.put("#5A3A9A", cov(d + half * 0.45, 3.0) * a * 0.8)


# ─── The roster ──────────────────────────────────────────────────────────────

# Trail rows (the cosmetic proposals for the P pool table): Id, Name, Rarity, Crates, Color, Color2 (the Locker swatch and today's
# flat ribbon), TextureMode, TextureLength studs, Lifetime s, LightEmission, status, set, recipe
TRAILS = [
    ("Trail_Leaves", "Falling Leaves", "Uncommon", "Wood", "#E07A2E", "#E8B13A", "Wrap", 6.4, 0.5, 0.0, "upgraded", "Autumn", t_leaves),
    ("Trail_Sparks", "Sparks", "Rare", "Wood+Gem", "#FFE08A", "#FF7A2E", "Wrap", 7.2, 0.6, 0.0, "upgraded", None, t_sparks),
    ("Trail_Emerald", "Emerald Dust", "Epic", "Gem", "#3CCB6A", "#B8F5C8", "Wrap", 8.0, 0.7, 0.5, "upgraded", "Emerald", t_emerald),
    ("Trail_Ember", "Ember", "Legendary", "Gem", "#FF7A2E", "#C9462C", "Wrap", 8.8, 0.8, 0.8, "upgraded", "Ember", t_ember),
    ("Trail_Void", "Void", "Mythic", "Gem", "#7A4FD0", "#1D1030", "Wrap", 8.8, 0.8, 0.0, "upgraded", "Void", t_void),
    ("Trail_Bubbles", "Soap Bubbles", "Common", "Wood", "#9ED8F5", "#FFFFFF", "Wrap", 6.4, 0.5, 0.0, "new", None, t_bubbles),
    ("Trail_Snow", "Snow Flurry", "Uncommon", "Wood", "#DDF1FF", "#8EC9F2", "Wrap", 6.4, 0.5, 0.0, "new", "Frost", t_snow),
    ("Trail_Petals", "Blossom", "Rare", "Wood+Gem", "#FF9EC4", "#FFE0EC", "Wrap", 7.2, 0.6, 0.0, "new", None, t_petals),
    ("Trail_Starlight", "Starlight", "Epic", "Gem", "#2B3A8C", "#FFE9A8", "Wrap", 8.0, 0.7, 0.5, "new", "Star", t_starlight),
    ("Trail_Storm", "Storm", "Legendary", "Gem", "#5FD4FF", "#E8FBFF", "Wrap", 8.8, 0.8, 0.8, "new", "Storm", t_storm),
]
# Every textured trail (F0 proposal): Width by rarity (the HumanoidRootPart's two attachments at +-Width/2; today +-0.8),
# TextureLength = 4 x Width (512 x 128 px stays square in the world), Color white (the texture carries the colour; Color and
# Color2 stay the Locker swatch), WidthScale 1 -> 0.55 and Transparency 0 -> 0.2 at 60% -> 1, so the picture reads down most of
# the ribbon (today's 1 -> 0 taper and 0.2 -> 1 fade squeeze a texture into a sliver). Void has no LightEmission: its body is dark,
# and additive light turns a dark body see-through; its glow is the twinkle stream.
TRAIL_WIDTH = {"Common": 1.6, "Uncommon": 1.6, "Rare": 1.8, "Epic": 2.0, "Legendary": 2.2, "Mythic": 2.2}
TRAIL_WIDTH_SCALE = [(0, 1.0), (1, 0.55)]
TRAIL_ALPHA = [(0, 0.0), (0.6, 0.2), (1, 1.0)]  # Transparency keys
TODAY = {"width": 1.6, "lifetime": 0.5, "widthScale": [(0, 1.0), (1, 0.0)], "alpha": [(0, 0.2), (1, 1.0)]}  # CosmeticService.attachTrail
TRAIL_ROWS = {r[0]: r for r in TRAILS}

# Shared particle textures: key, layout ("flipbook" OneShot/Loop or "sprite"), soft halo (sigma px, strength) or None, crisp ink line,
# what it is, recipe. A flipbook's FlipbookMode is the emitter's (OneShot or Loop); the frames are timed over t 0..1.
PARTICLES = [
    ("Fx_Puff", "flipbook", None, False, "a cloud that swells and breaks", f_puff),
    ("Fx_Confetti", "flipbook", None, True, "a paper slip tumbling (loop)", f_confetti),
    ("Fx_Leaf", "flipbook", None, True, "a leaf tumbling (loop)", f_leaf),
    ("Fx_Spark", "flipbook", (6, 0.6), False, "a twinkle that flares and fades", f_spark),
    ("Fx_Mote", "flipbook", (8, 0.5), False, "a soft dot breathing (loop)", f_mote),
    ("Fx_Ring", "flipbook", (5, 0.5), False, "a widening shockwave ring", f_ring),
    ("Fx_AuraRing", "sprite", (5, 0.45), False, "a studded ground ring", f_aura_ring),
    ("Fx_Star", "flipbook", (6, 0.45), True, "a star turning (loop)", f_star),
    ("Fx_StarRing", "sprite", (5, 0.45), True, "eight stars on a ring", f_star_ring),
    ("Fx_Bolt", "flipbook", (7, 0.6), False, "a lightning bolt, one flash", f_bolt),
    ("Fx_Snow", "sprite", (4, 0.35), True, "a snowflake", f_snow),
    ("Fx_Coin", "flipbook", None, True, "a gold coin spinning (loop)", f_coin),
    ("Fx_Seed", "sprite", None, True, "a pumpkin seed", f_seed),
    ("Fx_Wisp", "flipbook", None, False, "a curl of void smoke", f_wisp),
]
PARTICLE_ROWS = {r[0]: r for r in PARTICLES}
BEAMS = [("Beam_Light", "#FFE08A", "#FFB02E", "Wrap", 8.0, b_light)]


def E(tex, rate, life, burst, **look):
    """One emitter: texture key, Rate a second, Lifetime (s, or (min, max)), burst count (each Emit; emit_at lists the times),
    and its look (Roblox ParticleEmitter terms: size and alpha are NumberSequence keys (t, value), alpha being Transparency;
    colour a hex or (t, hex) keys; le LightEmission; at the anchor; shape; dir and spread; speed; accel; drag; spin; orient;
    fb flipbook mode and fps; low the (rate, burst) on the low-end path; quiet the aura's quiet-tier rate)."""
    return (tex, rate, life, burst, look)


def life_max(life):
    return max(life) if isinstance(life, (tuple, list)) else life


def live(emitters, tier="full"):
    """Live particles at worst: rate * max lifetime + every burst (each Emit counted). tier: full, quiet (an aura beyond the
    nearest players: quiet rates, no full-only emitters) or low (the low-end path: low rates and bursts, quiet tier)."""
    n = 0.0
    for tex, rate, life, burst, look in emitters:
        bursts = len(look.get("emit_at", [0.0])) if burst else 0
        if tier == "full":
            r, b = rate, burst
        else:
            if look.get("tier") == "full" and tier in ("quiet", "low"):
                continue
            r = look.get("quiet", rate)
            b = burst
            if tier == "low":
                lr, lb = look.get("low", (rate * 0.5, burst // 2))
                r, b = min(r, lr), lb
        n += r * life_max(life) + b * bursts
    return round(n, 2)


C3 = ("#FF5A5A", "#FFD24A", "#5AA9FF")  # confetti: three emitters, one colour each (a particle has one Color sequence)

# effect key, slot, Name, Rarity, Crates, set, scenes, directions ("A", "B" or "AB" when the plan is the same in both), emitters.
# Every KillFx plays at the spot of the kill (ground at 0), every Aura and WinFx on the character (feet at 0, root 3.4, head top 6).
EFFECTS = [
    # ── KillFx, A: a playful pop (it pops and falls, under 1.3 s) ──
    ("Kill_Poof", "KillFx", "Poof", "Common", "Wood", None, ("match", "hub"), "A", [
        E("Fx_Puff", 0, (0.6, 0.8), 6, at="spot", shape=("sphere", 0.8), y=1.2, dir="sphere", speed=(2, 4), drag=4,
          size=[(0, 1.6), (1, 2.8)], alpha=[(0, 0.0), (0.6, 0.2), (1, 1)], colour="#FFFFFF", fb="oneshot", low=(0, 3)),
        E("Fx_Spark", 0, (0.6, 0.9), 8, at="spot", shape=("sphere", 0.5), y=1.2, dir="up", spread=60, speed=(7, 10), accel=-35,
          size=[(0, 0.8), (1, 0.4)], colour="#FFFFFF", fb="oneshot", low=(0, 4))]),
    ("Kill_Confetti", "KillFx", "Confetti Pop", "Uncommon", "Wood", None, ("match", "hub"), "A",
        [E("Fx_Confetti", 0, (1.0, 1.3), 5, at="spot", shape=("sphere", 0.5), y=1.4, dir="up", spread=45, speed=(9, 13), accel=-22,
           drag=1.5, size=[(0, 0.6), (1, 0.6)], alpha=[(0, 0), (0.85, 0), (1, 1)], colour=col, spin=(-200, 200), fb="loop", fps=12,
           low=(0, 2)) for col in C3]
        + [E("Fx_Puff", 0, (0.5, 0.6), 3, at="spot", shape=("sphere", 0.4), y=1.2, dir="sphere", speed=(1, 3), drag=4,
             size=[(0, 1.2), (1, 2.2)], alpha=[(0, 0.1), (1, 1)], colour="#FFFFFF", fb="oneshot", low=(0, 1))]),
    ("Kill_Leaves", "KillFx", "Leaf Pile", "Rare", "Wood+Gem", "Autumn", ("match", "hub"), "A", [
        E("Fx_Leaf", 0, (1.1, 1.5), 7, at="spot", shape=("sphere", 0.6), y=1.2, dir="up", spread=70, speed=(5, 8), accel=-8, drag=2.5,
          size=[(0, 0.7), (1, 0.6)], alpha=[(0, 0), (0.8, 0), (1, 1)], colour="#E07A2E", spin=(-160, 160), fb="loop", fps=12, low=(0, 3)),
        E("Fx_Leaf", 0, (1.1, 1.5), 6, at="spot", shape=("sphere", 0.6), y=1.2, dir="up", spread=70, speed=(5, 8), accel=-8, drag=2.5,
          size=[(0, 0.7), (1, 0.6)], alpha=[(0, 0), (0.8, 0), (1, 1)], colour="#E8B13A", spin=(-160, 160), fb="loop", fps=12, low=(0, 3)),
        E("Fx_Puff", 0, (0.5, 0.7), 3, at="spot", shape=("disc", 0.8), y=0.4, dir="out", spread=80, speed=(2, 3), drag=3,
          size=[(0, 1.4), (1, 2.4)], alpha=[(0, 0.2), (1, 1)], colour="#D9B27A", fb="oneshot", low=(0, 1))]),
    ("Kill_Pumpkin", "KillFx", "Pumpkin Pop", "Epic", "Gem", "Autumn", ("match", "hub"), "A", [
        E("Fx_Puff", 0, (0.6, 0.8), 5, at="spot", shape=("sphere", 0.7), y=1.3, dir="sphere", speed=(2, 4), drag=4,
          size=[(0, 1.6), (1, 3.0)], alpha=[(0, 0), (0.6, 0.25), (1, 1)], colour="#FF8A2A", le=0.3, fb="oneshot", low=(0, 2)),
        E("Fx_Seed", 0, (0.7, 0.9), 8, at="spot", shape=("sphere", 0.5), y=1.3, dir="up", spread=55, speed=(8, 12), accel=-35,
          size=[(0, 0.6), (1, 0.5)], alpha=[(0, 0), (0.8, 0), (1, 1)], colour="#FFE7B0", spin=(-360, 360), low=(0, 4)),
        E("Fx_Leaf", 0, (0.7, 0.9), 3, at="spot", shape=("sphere", 0.5), y=1.3, dir="up", spread=55, speed=(8, 12), accel=-35,
          size=[(0, 0.6), (1, 0.5)], alpha=[(0, 0), (0.8, 0), (1, 1)], colour="#6FBF4A", spin=(-360, 360), fb="loop", fps=12, low=(0, 1)),
        E("Fx_Spark", 0, (0.5, 0.7), 3, at="spot", shape=("sphere", 1.0), y=1.6, dir="sphere", speed=(2, 4), drag=2,
          size=[(0, 0.9), (1, 0.4)], colour="#FFD25A", le=0.5, fb="oneshot", low=(0, 1))]),
    ("Kill_Thunder", "KillFx", "Thunderclap", "Legendary", "Gem", "Storm", ("match", "hub"), "A", [
        E("Fx_Bolt", 0, 0.3, 1, at="spot", shape=("point",), y=5.0, dir="none", speed=(0, 0), aspect=0.3, size=[(0, 10), (1, 10)],
          colour="#BFF2FF", le=0.8, fb="oneshot", flash=1, low=(0, 1)),
        E("Fx_Ring", 0, 0.5, 1, at="spot", shape=("point",), y=0.15, dir="none", orient="flat", size=[(0, 2), (1, 8)],
          alpha=[(0, 0.05), (1, 1)], colour="#5FD4FF", le=0.6, fb="oneshot", low=(0, 1)),
        E("Fx_Spark", 0, (0.5, 0.8), 10, at="spot", shape=("sphere", 0.6), y=1.0, dir="up", spread=70, speed=(8, 12), accel=-10, drag=1,
          size=[(0, 0.8), (1, 0.3)], colour="#E8FBFF", le=0.8, fb="oneshot", low=(0, 5)),
        E("Fx_Puff", 0, (0.7, 0.9), 4, at="spot", shape=("disc", 1.0), y=0.5, dir="out", spread=80, speed=(3, 5), drag=3,
          size=[(0, 1.8), (1, 3.0)], alpha=[(0, 0.15), (1, 1)], colour="#4A5A78", fb="oneshot", low=(0, 2))]),
    ("Kill_Star", "KillFx", "Starburst", "Mythic", "Gem", "Star", ("match", "hub"), "A", [
        E("Fx_Star", 0, (1.0, 1.3), 10, at="spot", shape=("sphere", 0.5), y=1.4, dir="out", spread=35, speed=(8, 11), drag=3,
          size=[(0, 0.9), (1, 0.5)], alpha=[(0, 0), (0.8, 0), (1, 1)], colour="#FFD25A", le=1.0, fb="loop", fps=12, low=(0, 5)),
        E("Fx_StarRing", 0, 1.2, 1, at="spot", shape=("point",), y=0.2, dir="none", orient="flat", size=[(0, 4), (0.3, 6), (1, 6.5)],
          alpha=[(0, 0.1), (0.7, 0.2), (1, 1)], colour="#FFE9A8", le=1.0, spin=(180, 180), animated=True, low=(0, 1)),
        E("Fx_Spark", 0, (0.5, 0.7), 6, at="spot", shape=("sphere", 1.2), y=1.8, dir="sphere", speed=(1, 3), drag=2,
          size=[(0, 1.0), (1, 0.4)], colour="#FFFFFF", le=1.0, fb="oneshot", low=(0, 3))]),

    # ── KillFx, B: a heroic burst (a ring on the ground, a column rising, up to 1.5 s) ──
    ("Kill_Poof", "KillFx", "Poof", "Common", "Wood", None, ("match", "hub"), "B", [
        E("Fx_Ring", 0, 0.5, 1, at="spot", shape=("point",), y=0.15, dir="none", orient="flat", size=[(0, 2), (1, 7)],
          alpha=[(0, 0.1), (1, 1)], colour="#FFFFFF", fb="oneshot", low=(0, 1)),
        E("Fx_Puff", 0, (0.7, 0.9), 6, at="spot", shape=("sphere", 0.6), y=1.0, dir="up", spread=30, speed=(3, 5), drag=3,
          size=[(0, 1.6), (1, 3.2)], alpha=[(0, 0.05), (0.6, 0.3), (1, 1)], colour="#FFFFFF", fb="oneshot", low=(0, 3)),
        E("Fx_Spark", 0, (0.5, 0.7), 6, at="spot", shape=("sphere", 0.5), y=1.0, dir="up", spread=20, speed=(9, 12), drag=2,
          size=[(0, 0.8), (1, 0.3)], colour="#FFFFFF", fb="oneshot", low=(0, 3))]),
    ("Kill_Confetti", "KillFx", "Confetti Pop", "Uncommon", "Wood", None, ("match", "hub"), "B",
        [E("Fx_Ring", 0, 0.5, 1, at="spot", shape=("point",), y=0.15, dir="none", orient="flat", size=[(0, 2), (1, 7)],
           alpha=[(0, 0.1), (1, 1)], colour="#FFF2B8", fb="oneshot", low=(0, 1))]
        + [E("Fx_Confetti", 0, (1.2, 1.5), 4, at="spot", shape=("sphere", 0.4), y=1.0, dir="up", spread=15, speed=(15, 19), accel=-14,
             drag=2.5, size=[(0, 0.6), (1, 0.6)], alpha=[(0, 0), (0.85, 0), (1, 1)], colour=col, spin=(-200, 200), fb="loop", fps=12,
             low=(0, 2)) for col in C3]
        + [E("Fx_Spark", 0, (0.5, 0.7), 4, at="spot", shape=("sphere", 0.5), y=1.2, dir="up", spread=25, speed=(8, 11), drag=2,
             size=[(0, 0.8), (1, 0.3)], colour="#FFFFFF", fb="oneshot", low=(0, 2))]),
    ("Kill_Leaves", "KillFx", "Leaf Pile", "Rare", "Wood+Gem", "Autumn", ("match", "hub"), "B", [
        E("Fx_Ring", 0, 0.5, 1, at="spot", shape=("point",), y=0.15, dir="none", orient="flat", size=[(0, 2), (1, 7)],
          alpha=[(0, 0.1), (1, 1)], colour="#E8B13A", fb="oneshot", low=(0, 1)),
        E("Fx_Leaf", 0, (1.2, 1.5), 6, at="spot", shape=("disc", 0.8), y=0.6, dir="up", spread=25, speed=(8, 11), accel=-6, drag=2.5,
          size=[(0, 0.7), (1, 0.6)], alpha=[(0, 0), (0.8, 0), (1, 1)], colour="#E07A2E", spin=(-160, 160), fb="loop", fps=12, low=(0, 3)),
        E("Fx_Leaf", 0, (1.2, 1.5), 6, at="spot", shape=("disc", 0.8), y=0.6, dir="up", spread=25, speed=(8, 11), accel=-6, drag=2.5,
          size=[(0, 0.7), (1, 0.6)], alpha=[(0, 0), (0.8, 0), (1, 1)], colour="#E8B13A", spin=(-160, 160), fb="loop", fps=12, low=(0, 3)),
        E("Fx_Puff", 0, (0.6, 0.8), 3, at="spot", shape=("disc", 0.8), y=0.4, dir="out", spread=80, speed=(2, 3), drag=3,
          size=[(0, 1.4), (1, 2.6)], alpha=[(0, 0.2), (1, 1)], colour="#D9B27A", fb="oneshot", low=(0, 1))]),
    ("Kill_Pumpkin", "KillFx", "Pumpkin Pop", "Epic", "Gem", "Autumn", ("match", "hub"), "B", [
        E("Fx_Ring", 0, 0.6, 1, at="spot", shape=("point",), y=0.15, dir="none", orient="flat", size=[(0, 2), (1, 8)],
          alpha=[(0, 0.05), (1, 1)], colour="#FF8A2A", le=0.5, fb="oneshot", low=(0, 1)),
        E("Fx_Puff", 0, (0.7, 0.9), 5, at="spot", shape=("sphere", 0.6), y=1.0, dir="up", spread=30, speed=(3, 5), drag=3,
          size=[(0, 1.6), (1, 3.2)], alpha=[(0, 0.05), (0.6, 0.3), (1, 1)], colour="#FF8A2A", le=0.3, fb="oneshot", low=(0, 2)),
        E("Fx_Spark", 0, (0.6, 0.9), 8, at="spot", shape=("sphere", 0.5), y=1.0, dir="up", spread=25, speed=(10, 14), drag=2,
          size=[(0, 0.9), (1, 0.3)], colour="#FFD25A", le=0.5, fb="oneshot", low=(0, 4)),
        E("Fx_Leaf", 0, (1.0, 1.3), 3, at="spot", shape=("sphere", 0.5), y=1.2, dir="up", spread=40, speed=(6, 9), accel=-8, drag=2.5,
          size=[(0, 0.6), (1, 0.5)], alpha=[(0, 0), (0.8, 0), (1, 1)], colour="#6FBF4A", spin=(-160, 160), fb="loop", fps=12, low=(0, 1))]),
    ("Kill_Thunder", "KillFx", "Thunderclap", "Legendary", "Gem", "Storm", ("match", "hub"), "B", [
        E("Fx_Bolt", 0, 0.3, 1, at="spot", shape=("point",), y=5.0, dir="none", speed=(0, 0), aspect=0.3, size=[(0, 10), (1, 10)],
          colour="#BFF2FF", le=0.8, fb="oneshot", flash=1, low=(0, 1)),
        E("Fx_Ring", 0, 0.6, 1, at="spot", shape=("point",), y=0.15, dir="none", orient="flat", size=[(0, 2), (1, 9)],
          alpha=[(0, 0.05), (1, 1)], colour="#5FD4FF", le=0.8, fb="oneshot", emit_at=[0.0, 0.15], low=(0, 1)),
        E("Fx_Spark", 0, (0.6, 0.9), 12, at="spot", shape=("disc", 1.0), y=0.3, dir="up", spread=12, speed=(10, 15), drag=1.5,
          size=[(0, 0.9), (1, 0.3)], colour="#E8FBFF", le=0.8, fb="oneshot", low=(0, 6)),
        E("Fx_Puff", 0, (0.8, 1.0), 3, at="spot", shape=("disc", 1.0), y=0.5, dir="out", spread=80, speed=(3, 5), drag=3,
          size=[(0, 1.8), (1, 3.2)], alpha=[(0, 0.2), (1, 1)], colour="#4A5A78", fb="oneshot", low=(0, 1))]),
    ("Kill_Star", "KillFx", "Starburst", "Mythic", "Gem", "Star", ("match", "hub"), "B", [
        E("Fx_StarRing", 0, 1.4, 1, at="spot", shape=("point",), y=0.2, dir="none", orient="flat", size=[(0, 4), (0.3, 6.5), (1, 7)],
          alpha=[(0, 0.1), (0.7, 0.2), (1, 1)], colour="#FFE9A8", le=1.0, spin=(180, 180), animated=True, low=(0, 1)),
        E("Fx_Ring", 0, 0.6, 1, at="spot", shape=("point",), y=0.15, dir="none", orient="flat", size=[(0, 2), (1, 9)],
          alpha=[(0, 0.05), (1, 1)], colour="#FFD25A", le=1.0, fb="oneshot", low=(0, 1)),
        E("Fx_Star", 0, (1.0, 1.4), 8, at="spot", shape=("disc", 0.8), y=0.5, dir="up", spread=20, speed=(10, 14), drag=2,
          size=[(0, 0.9), (1, 0.5)], alpha=[(0, 0), (0.8, 0), (1, 1)], colour="#FFD25A", le=1.0, fb="loop", fps=12, low=(0, 4)),
        E("Fx_Spark", 0, (0.6, 0.8), 8, at="spot", shape=("sphere", 1.2), y=2.0, dir="sphere", speed=(1, 3), drag=2,
          size=[(0, 1.0), (1, 0.4)], colour="#FFFFFF", le=1.0, fb="oneshot", low=(0, 4))]),

    # ── Aura, A: quiet (a ground ring and a few motes; every aura in view plays in full) ──
    ("Aura_Fireflies", "Aura", "Fireflies", "Uncommon", "Wood", None, ("hub",), "A", [
        E("Fx_AuraRing", 0.5, 4, 0, at="feet", shape=("point",), y=0.12, dir="none", orient="flat", size=[(0, 5), (1, 5)],
          alpha=[(0, 1), (0.25, 0.5), (0.75, 0.5), (1, 1)], colour="#FFE27A", lock=True, low=(0.25, 0)),
        E("Fx_Mote", 2, (2.5, 3), 0, at="feet", shape=("cyl", 2.2, 4.0), y=0.5, dir="sphere", speed=(0.3, 0.8), drag=1,
          size=[(0, 0.7), (1, 0.6)], alpha=[(0, 1), (0.2, 0.1), (0.8, 0.1), (1, 1)], colour="#FFE27A", fb="loop", fps=8, lock=True,
          low=(0.67, 0))]),
    ("Aura_Leaves", "Aura", "Leaf Swirl", "Rare", "Wood+Gem", "Autumn", ("hub",), "A", [
        E("Fx_AuraRing", 0.5, 4, 0, at="feet", shape=("point",), y=0.12, dir="none", orient="flat", size=[(0, 5), (1, 5)],
          alpha=[(0, 1), (0.25, 0.45), (0.75, 0.45), (1, 1)], colour="#C9862E", lock=True, low=(0.25, 0)),
        E("Fx_Leaf", 2, 3, 0, at="feet", shape=("ring", 1.9), y=0.3, dir="up", spread=30, speed=(0.5, 1.0), accel=0.15, drag=0.5,
          size=[(0, 0.6), (1, 0.6)], alpha=[(0, 1), (0.15, 0), (0.8, 0), (1, 1)], colour="#E07A2E", spin=(-90, 90), fb="loop", fps=12,
          lock=True, low=(0.67, 0))]),
    ("Aura_Frost", "Aura", "Frost Ring", "Epic", "Gem", "Frost", ("hub",), "A", [
        E("Fx_AuraRing", 0.5, 4, 0, at="feet", shape=("point",), y=0.12, dir="none", orient="flat", size=[(0, 5), (1, 5)],
          alpha=[(0, 1), (0.25, 0.35), (0.75, 0.35), (1, 1)], colour="#BFE8FF", le=0.4, lock=True, low=(0.25, 0)),
        E("Fx_Snow", 2, 3, 0, at="feet", shape=("disc", 2.4), y=6.5, dir="down", spread=10, speed=(0.8, 1.4), drag=0.3,
          size=[(0, 0.5), (1, 0.45)], alpha=[(0, 1), (0.15, 0), (0.8, 0), (1, 1)], colour="#FFFFFF", spin=(-60, 60), lock=True,
          low=(0.67, 0))]),
    ("Aura_Ember", "Aura", "Hearth Glow", "Legendary", "Gem", "Ember", ("hub",), "A", [
        E("Fx_AuraRing", 0.5, 4, 0, at="feet", shape=("point",), y=0.12, dir="none", orient="flat", size=[(0, 5), (1, 5)],
          alpha=[(0, 1), (0.25, 0.3), (0.75, 0.3), (1, 1)], colour="#FF8A3A", le=0.7, lock=True, low=(0.25, 0)),
        E("Fx_Spark", 3, 2, 0, at="feet", shape=("disc", 1.6), y=0.3, dir="up", spread=15, speed=(1.5, 2.5),
          size=[(0, 0.4), (1, 0.25)], colour="#FFB347", le=0.8, fb="loop", fps=8, lock=True, low=(1, 0))]),
    ("Aura_Void", "Aura", "Void Ring", "Mythic", "Gem", "Void", ("hub",), "A", [
        E("Fx_AuraRing", 0.5, 4, 0, at="feet", shape=("point",), y=0.12, dir="none", orient="flat", size=[(0, 5.2), (1, 5.2)],
          alpha=[(0, 1), (0.25, 0.25), (0.75, 0.25), (1, 1)], colour="#B58CFF", le=0.4, spin=(30, 30), animated=True, lock=True,
          low=(0.25, 0)),
        E("Fx_Star", 2, 3, 0, at="feet", shape=("disc", 1.8), y=0.3, dir="up", spread=10, speed=(0.8, 1.3),
          size=[(0, 0.45), (1, 0.3)], alpha=[(0, 1), (0.2, 0), (0.8, 0), (1, 1)], colour="#E8DCFF", le=1.0, fb="loop", fps=8, lock=True,
          low=(0.67, 0))]),

    # ── Aura, B: full body (a ring, a column of motes and a soft glow; LOD: full on you and the 2 nearest, quiet beyond) ──
    ("Aura_Fireflies", "Aura", "Fireflies", "Uncommon", "Wood", None, ("hub",), "B", [
        E("Fx_AuraRing", 0.5, 4, 0, at="feet", shape=("point",), y=0.12, dir="none", orient="flat", size=[(0, 5), (1, 5)],
          alpha=[(0, 1), (0.25, 0.5), (0.75, 0.5), (1, 1)], colour="#FFE27A", lock=True, low=(0.25, 0)),
        E("Fx_Mote", 3, 3, 0, at="feet", shape=("cyl", 1.8, 5.5), y=0.3, dir="up", spread=40, speed=(0.4, 0.9), drag=0.5,
          size=[(0, 0.75), (1, 0.6)], alpha=[(0, 1), (0.2, 0), (0.8, 0), (1, 1)], colour="#FFE27A", fb="loop", fps=8, lock=True,
          quiet=1, low=(0.67, 0)),
        E("Fx_Mote", 0.5, 2, 0, at="root", shape=("point",), y=0.0, dir="none", zoff=-2.5, size=[(0, 6.5), (1, 6.5)],
          alpha=[(0, 1), (0.3, 0.86), (0.7, 0.86), (1, 1)], colour="#FFE9A0", fb="loop", fps=8, lock=True, tier="full")]),
    ("Aura_Leaves", "Aura", "Leaf Swirl", "Rare", "Wood+Gem", "Autumn", ("hub",), "B", [
        E("Fx_AuraRing", 0.5, 4, 0, at="feet", shape=("point",), y=0.12, dir="none", orient="flat", size=[(0, 5), (1, 5)],
          alpha=[(0, 1), (0.25, 0.45), (0.75, 0.45), (1, 1)], colour="#C9862E", lock=True, low=(0.25, 0)),
        E("Fx_Leaf", 3, 3, 0, at="feet", shape=("ring", 1.7), y=0.3, dir="up", spread=20, speed=(1.2, 1.8), drag=0.4,
          size=[(0, 0.6), (1, 0.55)], alpha=[(0, 1), (0.15, 0), (0.8, 0), (1, 1)], colour="#E07A2E", spin=(-120, 120), fb="loop", fps=12,
          lock=True, quiet=1, low=(0.67, 0)),
        E("Fx_Mote", 0.5, 2, 0, at="root", shape=("point",), y=0.0, dir="none", zoff=-2.5, size=[(0, 6.5), (1, 6.5)],
          alpha=[(0, 1), (0.3, 0.88), (0.7, 0.88), (1, 1)], colour="#F2C46A", fb="loop", fps=8, lock=True, tier="full")]),
    ("Aura_Frost", "Aura", "Frost Ring", "Epic", "Gem", "Frost", ("hub",), "B", [
        E("Fx_AuraRing", 0.5, 4, 0, at="feet", shape=("point",), y=0.12, dir="none", orient="flat", size=[(0, 5), (1, 5)],
          alpha=[(0, 1), (0.25, 0.35), (0.75, 0.35), (1, 1)], colour="#BFE8FF", le=0.4, lock=True, low=(0.25, 0)),
        E("Fx_Snow", 3, 3, 0, at="feet", shape=("cyl", 1.9, 5.5), y=0.3, dir="up", spread=25, speed=(0.6, 1.1), drag=0.3,
          size=[(0, 0.6), (1, 0.5)], alpha=[(0, 1), (0.15, 0), (0.8, 0), (1, 1)], colour="#FFFFFF", spin=(-60, 60), lock=True,
          quiet=1, low=(0.67, 0)),
        E("Fx_Mote", 0.5, 2, 0, at="root", shape=("point",), y=0.0, dir="none", zoff=-2.5, size=[(0, 6.5), (1, 6.5)],
          alpha=[(0, 1), (0.3, 0.85), (0.7, 0.85), (1, 1)], colour="#BFE8FF", le=0.4, fb="loop", fps=8, lock=True, tier="full")]),
    ("Aura_Ember", "Aura", "Hearth Glow", "Legendary", "Gem", "Ember", ("hub",), "B", [
        E("Fx_AuraRing", 0.5, 4, 0, at="feet", shape=("point",), y=0.12, dir="none", orient="flat", size=[(0, 5), (1, 5)],
          alpha=[(0, 1), (0.25, 0.3), (0.75, 0.3), (1, 1)], colour="#FF8A3A", le=0.7, lock=True, low=(0.25, 0)),
        E("Fx_Spark", 4, 2, 0, at="feet", shape=("cyl", 1.5, 1.0), y=0.3, dir="up", spread=15, speed=(2, 3.2),
          size=[(0, 0.6), (1, 0.3)], colour="#FFB347", le=0.8, fb="loop", fps=6, lock=True, quiet=1.5, low=(1, 0)),
        E("Fx_Mote", 0.5, 2, 0, at="root", shape=("point",), y=0.0, dir="none", zoff=-2.5, size=[(0, 6.5), (1, 6.5)],
          alpha=[(0, 1), (0.3, 0.85), (0.7, 0.85), (1, 1)], colour="#FF9A4A", le=0.6, fb="loop", fps=8, lock=True, tier="full")]),
    ("Aura_Void", "Aura", "Void Ring", "Mythic", "Gem", "Void", ("hub",), "B", [
        E("Fx_AuraRing", 0.5, 4, 0, at="feet", shape=("point",), y=0.12, dir="none", orient="flat", size=[(0, 5.2), (1, 5.2)],
          alpha=[(0, 1), (0.25, 0.25), (0.75, 0.25), (1, 1)], colour="#B58CFF", le=0.4, spin=(30, 30), animated=True, lock=True,
          low=(0.25, 0)),
        E("Fx_Wisp", 1, 2, 0, at="feet", shape=("disc", 1.4), y=0.3, dir="up", spread=10, speed=(1.2, 1.8),
          size=[(0, 1.6), (1, 2.2)], alpha=[(0, 0.3), (1, 1)], colour="#FFFFFF", fb="oneshot", lock=True, tier="full"),
        E("Fx_Star", 2, 3, 0, at="feet", shape=("cyl", 1.7, 4.5), y=0.3, dir="up", spread=15, speed=(0.8, 1.3),
          size=[(0, 0.6), (1, 0.4)], alpha=[(0, 1), (0.2, 0), (0.8, 0), (1, 1)], colour="#E8DCFF", le=1.0, fb="loop", fps=8, lock=True,
          quiet=1, low=(0.67, 0)),
        E("Fx_Mote", 0.5, 2, 0, at="root", shape=("point",), y=0.0, dir="none", zoff=-2.5, size=[(0, 6.5), (1, 6.5)],
          alpha=[(0, 1), (0.3, 0.85), (0.7, 0.85), (1, 1)], colour="#7A4FD0", le=0.4, fb="loop", fps=8, lock=True, tier="full")]),

    # ── WinFx: the same plan in both directions (only the look differs); on the winner at the win and in the dressing room ──
    ("Win_Confetti", "WinFx", "Confetti Shower", "Uncommon", "Wood", None, ("match", "hub"), "AB",
        [E("Fx_Confetti", 0, (2.4, 3.0), 7, at="feet", shape=("disc", 3.5), y=12, dir="down", spread=20, speed=(1, 3), accel=-6, drag=1.2,
           size=[(0, 0.65), (1, 0.65)], alpha=[(0, 0), (0.85, 0), (1, 1)], colour=col, spin=(-200, 200), fb="loop", fps=10, low=(0, 3))
         for col in C3]
        + [E("Fx_Ring", 0, 0.6, 1, at="feet", shape=("point",), y=0.15, dir="none", orient="flat", size=[(0, 2), (1, 7)],
             alpha=[(0, 0.1), (1, 1)], colour="#FFF2B8", fb="oneshot", low=(0, 1))]),
    ("Win_Fireworks", "WinFx", "Fireworks", "Rare", "Wood+Gem", None, ("match", "hub"), "AB",
        [E("Fx_Spark", 0, 0.45, 1, at="feet", shape=("point",), y=1.0, dir="up", spread=4, speed=(22, 22), x=dx, z=dz,
           size=[(0, 0.7), (1, 0.5)], colour="#FFF2B8", fb="oneshot", emit_at=[t0], low=(0, 1))
         for dx, dz, t0 in ((-2.2, 0.6, 0.0), (2.4, -0.4, 0.5), (0.2, -1.6, 1.0))]
        + [E("Fx_Spark", 0, (0.8, 1.0), 7, at="feet", shape=("point",), y=10.6, x=dx, z=dz, dir="sphere", speed=(8, 11), drag=2.5,
             accel=-4, size=[(0, 1.4), (1, 0.4)], colour=col, fb="oneshot", emit_at=[t0], low=(0, 4))
           for dx, dz, t0, col in ((-2.2, 0.6, 0.45, "#FF5A8A"), (2.4, -0.4, 0.95, "#5AA9FF"), (0.2, -1.6, 1.45, "#FFD24A"))]),
    ("Win_Gold", "WinFx", "Gold Rush", "Epic", "Gem", None, ("match", "hub"), "AB", [
        E("Fx_Coin", 0, (1.2, 1.6), 12, at="feet", shape=("disc", 0.6), y=0.8, dir="up", spread=25, speed=(16, 20), accel=-40,
          size=[(0, 0.85), (1, 0.85)], colour="#FFFFFF", fb="loop", fps=12, low=(0, 6)),
        E("Fx_Spark", 0, (0.6, 0.9), 5, at="feet", shape=("cyl", 2.0, 5.0), y=0.5, dir="sphere", speed=(0.5, 1),
          size=[(0, 0.8), (1, 0.3)], colour="#FFD25A", le=0.5, fb="oneshot", emit_at=[0.25, 0.9], low=(0, 2)),
        E("Fx_Ring", 0, 0.6, 1, at="feet", shape=("point",), y=0.15, dir="none", orient="flat", size=[(0, 2), (1, 7)],
          alpha=[(0, 0.05), (1, 1)], colour="#FFD25A", le=0.5, fb="oneshot", low=(0, 1))]),
    ("Win_Beam", "WinFx", "Victory Beam", "Legendary", "Gem", None, ("match", "hub"), "AB", [
        E("Fx_Ring", 0, 0.7, 1, at="feet", shape=("point",), y=0.15, dir="none", orient="flat", size=[(0, 2), (1, 9)],
          alpha=[(0, 0.05), (1, 1)], colour="#FFE08A", le=0.8, fb="oneshot", emit_at=[0.0, 0.4], low=(0, 1)),
        E("Fx_Spark", 0, (1.4, 1.8), 14, at="feet", shape=("cyl", 1.4, 1.0), y=0.3, dir="up", spread=8, speed=(6, 10), drag=0.5,
          size=[(0, 0.7), (1, 0.25)], colour="#FFE08A", le=0.8, fb="oneshot", low=(0, 7)),
        E("Fx_Star", 0, (1.2, 1.6), 5, at="feet", shape=("cyl", 1.6, 1.0), y=6.0, dir="sphere", speed=(0.5, 1.2),
          size=[(0, 0.6), (1, 0.4)], colour="#FFFFFF", le=0.8, fb="loop", fps=8, emit_at=[0.3], low=(0, 2))],
        ),
    ("Win_Starfall", "WinFx", "Starfall Crown", "Mythic", "Gem", "Star", ("match", "hub"), "AB", [
        E("Fx_StarRing", 0, 3.0, 1, at="feet", shape=("point",), y=5.3, dir="none", zoff=-1.2, size=[(0, 0.5), (0.1, 3.8), (1, 3.8)],
          alpha=[(0, 0), (0.85, 0), (1, 1)], colour="#FFE9A8", le=1.0, spin=(120, 120), animated=True, lock=True, low=(0, 1)),
        E("Fx_Star", 0, (2.0, 2.6), 14, at="feet", shape=("disc", 4.0), y=13, dir="down", spread=10, speed=(2, 4), accel=-3,
          size=[(0, 0.75), (1, 0.6)], alpha=[(0, 0), (0.85, 0), (1, 1)], colour="#FFD25A", le=1.0, fb="loop", fps=8, low=(0, 7)),
        E("Fx_Spark", 0, (0.6, 0.9), 6, at="feet", shape=("cyl", 1.8, 5.0), y=0.5, dir="sphere", speed=(0.5, 1),
          size=[(0, 0.9), (1, 0.3)], colour="#FFFFFF", le=1.0, fb="oneshot", emit_at=[0.5], low=(0, 3))]),

    # ── Trail particles. A: the ribbon only (Mythic adds its twinkle); B: Rare and up shed a few particles ──
    ("Trail_Void", "DropTrail", "Void", "Mythic", "Gem", "Void", ("match", "hub"), "A", [
        E("Fx_Star", 6, 0.5, 0, at="trail", shape=("sphere", 0.6), dir="sphere", speed=(0.2, 0.6), size=[(0, 0.45), (1, 0.3)],
          colour="#E8DCFF", le=1.0, fb="loop", fps=8, animated=True, low=(0, 0))]),
    ("Trail_Sparks", "DropTrail", "Sparks", "Rare", "Wood+Gem", None, ("match", "hub"), "B", [
        E("Fx_Spark", 4, 0.5, 0, at="trail", shape=("sphere", 0.7), dir="sphere", speed=(0.5, 1.5), accel=-6,
          size=[(0, 0.7), (1, 0.25)], colour="#FFE08A", fb="oneshot", low=(0, 0))]),
    ("Trail_Petals", "DropTrail", "Blossom", "Rare", "Wood+Gem", None, ("match", "hub"), "B", [
        E("Fx_Leaf", 2.5, 0.8, 0, at="trail", shape=("sphere", 0.7), dir="sphere", speed=(0.3, 0.8), accel=-2,
          size=[(0, 0.45), (1, 0.4)], colour="#FF9EC4", spin=(-120, 120), fb="loop", fps=12, low=(0, 0))]),
    ("Trail_Emerald", "DropTrail", "Emerald Dust", "Epic", "Gem", "Emerald", ("match", "hub"), "B", [
        E("Fx_Spark", 5, 0.6, 0, at="trail", shape=("sphere", 0.7), dir="sphere", speed=(0.2, 0.8),
          size=[(0, 0.65), (1, 0.2)], colour="#B8F5C8", le=0.5, fb="oneshot", low=(0, 0))]),
    ("Trail_Starlight", "DropTrail", "Starlight", "Epic", "Gem", "Star", ("match", "hub"), "B", [
        E("Fx_Star", 5, 0.6, 0, at="trail", shape=("sphere", 0.7), dir="sphere", speed=(0.2, 0.6),
          size=[(0, 0.65), (1, 0.35)], colour="#FFE9A8", le=0.5, fb="loop", fps=8, low=(0, 0))]),
    ("Trail_Ember", "DropTrail", "Ember", "Legendary", "Gem", "Ember", ("match", "hub"), "B", [
        E("Fx_Spark", 5, 0.6, 0, at="trail", shape=("sphere", 0.6), dir="up", spread=40, speed=(1, 2.5), accel=3,
          size=[(0, 0.6), (1, 0.2)], colour="#FFB347", le=0.8, fb="oneshot", low=(0, 0))]),
    ("Trail_Storm", "DropTrail", "Storm", "Legendary", "Gem", "Storm", ("match", "hub"), "B", [
        E("Fx_Spark", 5, 0.6, 0, at="trail", shape=("sphere", 0.8), dir="sphere", speed=(1, 2.5),
          size=[(0, 0.7), (1, 0.2)], colour="#BFF2FF", le=0.8, fb="oneshot", low=(0, 0))]),
    ("Trail_Void", "DropTrail", "Void", "Mythic", "Gem", "Void", ("match", "hub"), "B", [
        E("Fx_Star", 4, 0.5, 0, at="trail", shape=("sphere", 0.6), dir="sphere", speed=(0.2, 0.6), size=[(0, 0.45), (1, 0.3)],
          colour="#E8DCFF", le=1.0, fb="loop", fps=8, animated=True, low=(0, 0)),
        E("Fx_Wisp", 2, 1.0, 0, at="trail", shape=("sphere", 0.4), dir="up", spread=30, speed=(0.3, 0.8),
          size=[(0, 1.2), (1, 1.6)], colour="#FFFFFF", fb="oneshot", low=(0, 0))]),
]
# Win_Beam also draws a Beam (no particles): Beam_Light from the feet to 40 studs up, Width0 3, Width1 1.5, FaceCamera, LightEmission 0.8,
# Transparency 0.25 at 0.2 s to 1 at 2.6 s (TextureSpeed 0: Legendary has no animated element)
BEAM_USES = {"Win_Beam": {"texture": "Beam_Light", "height": 40, "width0": 3.0, "width1": 1.5, "le": 0.8,
                          "alpha": [(0, 1), (0.08, 0.25), (0.6, 0.35), (1, 1)], "seconds": 2.6}}


def effects_for(direction):
    """The EFFECTS rows of one direction ("A" or "B"; a row marked "AB" is in both), or of a mix ({slot: "A" | "B" | "AB"},
    see F0_MIX): each slot takes the rows of its own direction."""
    if isinstance(direction, dict):
        return [e for e in EFFECTS if direction[e[1]] in e[7]]
    return [e for e in EFFECTS if direction in e[7]]


def effect_rows(direction):
    """{effect key: row} for one direction or a mix (the trail rows without particles count 0)."""
    out = {e[0]: e for e in effects_for(direction)}
    dirs = direction["DropTrail"] if isinstance(direction, dict) else direction
    for key, name, rarity, crates, c1, c2, mode, studs, life, le, status, set_, fn in TRAILS:
        if key not in out:
            out[key] = (key, "DropTrail", name, rarity, crates, set_, ("match", "hub"), dirs, [])
    return out


# Aiden's F0 picks (2026-11-15, state.json decisions; frozen.json tier "f0"): look B "Glow Forge" (the soft textures) everywhere,
# KillFx B (the heroic burst), Aura A (quiet), trails A (the ribbon only; Trail_Void keeps its one animated star stream), WinFx
# the same plan in both directions. Slice 11 decision 1 (reports/v1/roblox-architect-slice11-vfx.md).
F0_MIX = {"Look": "B", "DropTrail": "A", "KillFx": "B", "Aura": "A", "WinFx": "AB"}
MIX_SLOTS = ("DropTrail", "KillFx", "Aura", "WinFx")
LOOK_STYLE = {s["direction"]: k for k, s in STYLES.items()}  # "A" crisp, "B" soft


def parse_mix(text):
    """"DropTrail=A,KillFx=B,Aura=A,WinFx=AB" (Look=A|B optional, default B) -> a mix; every slot named once, every slot's rows
    found, no effect key twice (exit 2 otherwise)."""
    mix, bad = {"Look": "B"}, []
    for part in [p for p in text.split(",") if p.strip()]:
        slot, _, dirs = part.partition("=")
        slot, dirs = slot.strip(), dirs.strip().upper()
        if slot == "Look" and dirs in ("A", "B"):
            mix[slot] = dirs
        elif slot in MIX_SLOTS and dirs in ("A", "B", "AB") and slot not in mix:
            mix[slot] = dirs
        else:
            bad.append(part)
    missing = [s for s in MIX_SLOTS if s not in mix]
    if bad or missing:
        print("MIX: bad %s, missing %s (want e.g. DropTrail=A,KillFx=B,Aura=A,WinFx=AB)" % (bad, missing), flush=True)
        raise SystemExit(2)
    keys = [e[0] for e in effects_for(mix)]
    empty = [s for s in ("KillFx", "Aura", "WinFx") if not any(e[1] == s for e in effects_for(mix))]
    if len(keys) != len(set(keys)) or empty:
        print("MIX: %s selects an effect twice or a slot with no rows (%s)" % (mix, empty), flush=True)
        raise SystemExit(2)
    return {k: mix[k] for k in ("Look",) + MIX_SLOTS}


def check_caps(direction):
    """The worst case a scene plans for in one direction, against its cap and the low-end half."""
    rows = effect_rows(direction)
    per = {}
    for key, row in rows.items():
        per[key] = {"slot": row[1], "rarity": row[3], "live": live(row[8]), "quiet": live(row[8], "quiet"), "low": live(row[8], "low")}

    def worst(slot, field):
        return max([v[field] for v in per.values() if v["slot"] == slot] or [0])

    aura_q_low = worst("Aura", "low")
    hub = (HUB_AURAS_FULL * worst("Aura", "live") + (HUB_AURAS - HUB_AURAS_FULL) * worst("Aura", "quiet")
           + HUB_TRAILS * worst("DropTrail", "live") + worst("KillFx", "live") + worst("WinFx", "live"))
    hub_low = HUB_AURAS * aura_q_low + HUB_TRAILS * worst("DropTrail", "low") + worst("KillFx", "low") + worst("WinFx", "low")
    m_fight = MATCH_KILLS_AT_ONCE * worst("KillFx", "live") + MATCH_TRAILS * worst("DropTrail", "live")
    m_win = KILLS_WITH_WIN * worst("KillFx", "live") + worst("WinFx", "live") + MATCH_TRAILS * worst("DropTrail", "live")
    l_fight = MATCH_KILLS_AT_ONCE * worst("KillFx", "low") + MATCH_TRAILS * worst("DropTrail", "low")
    l_win = KILLS_WITH_WIN * worst("KillFx", "low") + worst("WinFx", "low") + MATCH_TRAILS * worst("DropTrail", "low")
    scenes = {
        "hub": {"live": round(hub, 2), "cap": HUB_LIVE_MAX, "lowEnd": round(hub_low, 2), "lowEndCap": HUB_LIVE_MAX * LOW_END_FACTOR,
                "sum": "%d x aura %s + %d x quiet aura %s + %d x trail %s + KillFx %s + WinFx %s" % (
                    HUB_AURAS_FULL, worst("Aura", "live"), HUB_AURAS - HUB_AURAS_FULL, worst("Aura", "quiet"), HUB_TRAILS,
                    worst("DropTrail", "live"), worst("KillFx", "live"), worst("WinFx", "live")),
                "lowSum": "%d x aura %s + %d x trail %s + KillFx %s + WinFx %s" % (HUB_AURAS, aura_q_low, HUB_TRAILS, worst("DropTrail", "low"),
                                                                              worst("KillFx", "low"), worst("WinFx", "low"))},
        "match": {"live": round(max(m_fight, m_win), 2), "cap": MATCH_LIVE_MAX, "lowEnd": round(max(l_fight, l_win), 2),
                  "lowEndCap": MATCH_LIVE_MAX * LOW_END_FACTOR, "fight": round(m_fight, 2), "win": round(m_win, 2),
                  "sum": "fight: %d x KillFx %s + %d x trail %s = %s; win: %d x KillFx + WinFx %s + trails = %s" % (
                      MATCH_KILLS_AT_ONCE, worst("KillFx", "live"), MATCH_TRAILS, worst("DropTrail", "live"), round(m_fight, 2),
                      KILLS_WITH_WIN, worst("WinFx", "live"), round(m_win, 2)),
                  "lowSum": "fight %s; win %s" % (round(l_fight, 2), round(l_win, 2))},
    }
    for r in scenes.values():
        r["pass"] = r["live"] <= r["cap"] and r["lowEnd"] <= r["lowEndCap"]
    return {"direction": direction, "effects": per, "scenes": scenes, "pass": all(r["pass"] for r in scenes.values()),
            "assumes": {"hubAuras": HUB_AURAS, "hubAurasFull": HUB_AURAS_FULL, "hubTrails": HUB_TRAILS, "matchTrails": MATCH_TRAILS,
                        "matchKillsAtOnce": MATCH_KILLS_AT_ONCE, "killsWithWin": KILLS_WITH_WIN, "killFxRange": KILLFX_RANGE}}


def check_rules(rows=None):
    """Glow steps, bursts, flashes and the Mythic animated element, per effect row (every row, or the rows given: a mix's) and
    trail."""
    faults = []
    for key, slot, name, rarity, crates, set_, scenes, dirs, ems in (EFFECTS if rows is None else rows):
        step = GLOW_STEP[rarity]
        anim = sum(1 for e in ems if e[4].get("animated"))
        total = 0
        for tex, rate, life, burst, look in ems:
            if look.get("le", 0) > step + 1e-9:
                faults.append("%s %s: %s LightEmission %s over the %s step %s" % (key, dirs, tex, look["le"], rarity, step))
            if burst > MAX_BURST:
                faults.append("%s %s: a burst of %d over %d" % (key, dirs, burst, MAX_BURST))
            if look.get("flash", 0) > MAX_FLASH_HZ:
                faults.append("%s: flashes %s a second" % (key, look["flash"]))
            if look.get("fb") == "loop" and tex == "Fx_Mote" and look.get("fps", 8) / 16 > MAX_FLASH_HZ:
                faults.append("%s: the mote pulses faster than %d a second" % (key, MAX_FLASH_HZ))
        total = live(ems)
        if total > MAX_BURST:
            faults.append("%s %s: %s live, over the effect cap %d" % (key, dirs, total, MAX_BURST))
        if rarity == "Mythic" and anim != 1:
            faults.append("%s %s: Mythic needs exactly one animated element, has %d" % (key, dirs, anim))
        if rarity != "Mythic" and anim:
            faults.append("%s %s: an animated element below Mythic" % (key, dirs))
    for key, name, rarity, crates, c1, c2, mode, studs, life, le, status, set_, fn in TRAILS:
        if le > GLOW_STEP[rarity] + 1e-9:
            faults.append("%s: trail LightEmission %s over the %s step" % (key, le, rarity))
    return {"faults": faults, "pass": not faults}


# ─── Building every texture in a style ───────────────────────────────────────


INK_TRAILS = {"Trail_Leaves", "Trail_Snow", "Trail_Petals"}  # trails whose sprites get the crisp ink line


def build_trail(fn, cols, style, size=TRAIL_SIZE, shift=0, key=None):
    c = Canvas(size[0], size[1], wrap=True, shift=shift, lk=STYLES[style]["line"])
    fn(c, *cols)
    img = c.img
    if style == "crisp":
        img = crispify(img, outline=key in INK_TRAILS)
    return img


def build_particle(row, style):
    key, layout, hal, outline, what, fn = row
    n = 1 if layout == "sprite" else STYLES[style]["grid"]
    frames = []
    for k in range(n * n):
        t = k / (n * n - 1) if n * n > 1 else 0.0
        c = Canvas(FRAME, FRAME, lk=STYLES[style]["line"])
        fn(c, t)
        img = c.img
        if style == "soft" and hal:
            img = halo(img, hal[0], hal[1])
        if style == "crisp":
            img = crispify(img, outline=outline)
        frames.append(img)
    out = np.zeros((n * FRAME, n * FRAME, 4))
    for k, img in enumerate(frames):
        y0, x0 = (k // n) * FRAME, (k % n) * FRAME
        out[y0 : y0 + FRAME, x0 : x0 + FRAME] = img
    layout_name = "None" if n == 1 else "Grid%dx%d" % (n, n)
    return out, n, layout_name


def seam_ratio(img, phase):
    """Reported only: the wrap step against the mean step over the other columns. A sparse
    texture whose petal or flake edge happens to sit on the wrap column scores high here without any seam, so it does not gate."""
    step = float(np.abs(img[:, 0] - img[:, -1]).mean())
    cols = list(range(phase, img.shape[1], phase))
    inner = float(np.mean([np.abs(img[:, j] - img[:, j - 1]).mean() for j in cols]))
    return round(step / max(inner, 1e-6), 3)


def seam_roll(fn, cols, style, img, key=None):
    """The gate (F0): the recipe painted again with its origin moved half a texture along u must equal the texture rolled by half,
    in 8-bit values. Then the wrap column pair sits in the middle of an image the recipe painted in one piece: no seam can show."""
    w = img.shape[1]
    again = build_trail(fn, cols, style, shift=w // 2, key=key)
    q = lambda x: (np.clip(x, 0, 1) * 255).round()  # noqa: E731
    return int(np.abs(q(again) - q(np.roll(img, -(w // 2), axis=1))).max())


def contact(items, path):
    """Each texture over the hub floor, the grass and the sky; a flipbook's frames in one row (at most 1024 px wide, 8-bit)."""
    rows = []
    W = 1024
    for key, img, kind, n in items:
        if kind == "flipbook" and n > 1:
            cell = img.shape[0] // n
            frames = [img[(k // n) * cell : (k // n + 1) * cell, (k % n) * cell : (k % n + 1) * cell] for k in range(n * n)]
            strip = np.concatenate(frames, axis=1)
        else:
            strip = img
        s = min(W / strip.shape[1], 1.0)
        ww = int(round(strip.shape[1] * s))
        hh = max(1, int(round(strip.shape[0] * s)))
        yi = np.minimum((np.arange(hh) / s).astype(int), strip.shape[0] - 1)
        xi = np.minimum((np.arange(ww) / s).astype(int), strip.shape[1] - 1)
        big = strip[yi][:, xi]
        pad = np.zeros((hh, W, 4))
        pad[:, :ww] = big
        for g in GROUNDS.values():
            rows.append((np.clip(over(layer(g, np.ones((hh, W))), pad)[..., :3], 0, 1) * 255).round().astype(np.uint8))
        rows.append(np.full((8, W, 3), 26, np.uint8))
    canvas = np.concatenate(rows, axis=0)
    rgba = np.concatenate([canvas, np.full(canvas.shape[:2] + (1,), 255, np.uint8)], axis=-1)
    save_rgba(rgba.astype(np.float32) / 255.0, path)


# ─── Mythic effects (Slices 10-11, 2026-11-10): one fixed particle effect on each Mythic hat and cape ──────────────
#
# Aiden: "For the special mythic items I want unique vfx effects that sit on the hats or cape that are tied to the theme
# of the clothing". Each Mythic wearable carries one fixed, original effect (not a random roll) born from its own theme;
# the player-facing slot name is "Mythic effect". The rows below follow F0's emitter format (E()) with these extra look
# keys, all in Roblox terms:
#   at      the attachment (a key of the effect's ATTACH map): its parent part ("Hat", the hat MeshPart in the seat frame,
#           origin at the head top; or "Row1".."Row5", the hinged cape rows <key>_RowN, origin at each row's hinge pivot,
#           axes of the cape at rest), its position there, and an optional client loop ("orbit": the attachment is moved
#           round a circle every frame; Roblox particles have no orbit, so the loop is the only moving part)
#   dir     "up" (Top), "down" (Bottom), "out" (Right: the orbit loop points the attachment's +X away from the centre),
#           "in" (Left), "sphere" (SpreadAngle 180); tilt degrees toward +Y (out, in) or +Z, away from the body (down)
#   spread  SpreadAngle (x, y) degrees; lock LockedToPart; inherit VelocityInheritance; orient "vpar" VelocityParallel
#           (default FacingCamera); quiet the rate on the quiet tier (absent: the emitter is off there)
# Tiers (MythicFx's LOD, client-side): full, quiet (the signature element at about a third), off; the low-end path halves
# every rate (MYTHIC_LOW_END); paused beyond MYTHIC_RANGE studs. MYTHIC_FULL_MAX and MYTHIC_QUIET_MAX are the per-effect
# budgets the caps below plan for (check_mythic_rules holds each effect to them).
# Round 2 (the Game Master's review, 2026-11-10): each effect has one "body" emitter (role "... (the body)"): a large, soft,
# long-lived sprite of at most MYTHIC_BODY_LIVE live particles that fills the effect's space and keeps its full rate on the quiet
# tier; the small particles ride in and round it. mythic_envelope measures the space every effect fills (ENVELOPE gates it).
# New textures go to art/kit/fx/mythic/<style>/flipbooks/ (both looks, so they follow Aiden's F0 pick); F0's books are
# reused by key (Fx_Spark, Fx_Star, Fx_Mote) and never rewritten: mythic_main() writes only under art/kit/fx/mythic/ and
# proves the F0 files on disk still match fx-manifest.json and F0's checks still PASS.

MYTHIC_OUT = os.path.join(OUT_ROOT, "mythic")
MYTHIC_RANGE = 60  # studs: beyond this the effect pauses
MYTHIC_LOW_END = 0.5  # every rate on the low-end path (saved graphics level <= Theme.Fx.LowQualityLevel)
MYTHIC_MAX_LOOPS = 1  # moving attachments (client loops) per effect
MYTHIC_FULL_MAX, MYTHIC_QUIET_MAX = 13.5, 4.5  # live particles an effect may have at its full and quiet tiers
MYTHIC_TWINKLE = ("Fx_Spark",)  # OneShot twinkles: their rate is a flash rate (each flares once)
SPECTRUM = ["#FF6F9F", "#FFAE52", "#FFE15C", "#6FE39A", "#5FC4FF", "#A486FF"]  # the prism's split light


def spectrum(s, cyclic=False):
    """Colours along the spectrum for s 0..1 (cyclic: violet runs back into red)."""
    cols = SPECTRUM + ([SPECTRUM[0]] if cyclic else [])
    arr = np.array([hx(c) for c in cols])
    s = np.clip(np.asarray(s, float), 0, 1) * (len(cols) - 1)
    i = np.minimum(np.floor(s).astype(int), len(cols) - 2)
    f = s - i
    return arr[i] * (1 - f[..., None]) + arr[i + 1] * f[..., None]


def mf_streak(c, t, seed=0):
    """Fx_Streak: a hot dot with a soft tail below it (the head leads along the velocity, VelocityParallel), white so the
    emitter tints it (an ember, a drawn-in mote). Loop: the core breathes 0.82-1 once a loop (4 frames at 6 fps, 1.5 Hz)."""
    f = 0.82 + 0.18 * math.cos(2 * math.pi * t)
    x, y = c.local(c.w / 2, c.h * 0.36)
    yy = np.where(y < 0, y / (0.14 * c.h), y / (0.5 * c.h))
    xx = x / (0.17 * c.w)
    c.put("#FFFFFF", np.exp(-(xx * xx + yy * yy) * 1.2) * 0.55 * f)
    xx2 = x / (0.09 * c.w)
    yy2 = np.where(y < 0, y / (0.09 * c.h), y / (0.3 * c.h))
    c.put("#FFFFFF", cov((np.sqrt(xx2 * xx2 + yy2 * yy2) - 1) * 0.09 * c.w) * f)


def mf_heat_plume(c, t, seed=8):
    """Fx_HeatPlume: a tall soft column of heat over the ring, not a flame: no tongues and no bright core, a warm haze that
    is widest low and rounded at the top, crossed by faint heat ripples, with a few warm specks. Colours painted in (gold low,
    peach high). It is the Ember Spiral's body: big, slow and see-through. Sprite, 256 px."""
    sv = np.clip((0.92 - c.Y / c.h) / 0.84, 0, 1)  # 0 at the base, 1 at the top
    half = c.w * (0.33 + 0.06 * np.sin(sv * math.pi) - 0.14 * sv ** 2)
    wob = 0.035 * c.w * np.sin(sv * 8 + 1.3) * sv
    across = np.abs(c.X - c.w / 2 - wob) / np.maximum(half, 1.0)
    body = np.exp(-(across ** 2) * 2.0) * sstep(0.0, 0.14, sv) * (1 - sstep(0.72, 1.0, sv))
    ripple = 0.8 + 0.2 * np.sin(sv * 30 + np.sin(c.X / c.w * 7) * 1.4)
    c.put(mix("#FFD27A", "#FFA88A", sv), body * ripple * 0.8)
    rng = np.random.default_rng(seed)
    for _k in range(10):
        fy, fx = 0.2 + 0.6 * rng.random(), (rng.random() - 0.5) * 0.36
        xx, yy = c.local(c.w * (0.5 + fx), c.h * fy)
        c.put("#FFF2C8", cov(sd_circle(xx, yy, 1.2 + rng.random() * 1.3)) * 0.8)


def mf_corona(c, t, seed=0):
    """Fx_Corona: a wide, soft corona of split light, the way thin cloud rings the moon: a broad faint ring whose colour runs
    by radius (violet inside to rose outside), a clear middle for the head and a soft outer edge; RotSpeed makes its grain
    shimmer. Colours painted in. The Prism Rays' body. Sprite, 256 px."""
    x, y = c.local(c.w / 2, c.h / 2)
    r = np.sqrt(x * x + y * y) / c.w
    band = sstep(0.17, 0.27, r) * (1 - sstep(0.36, 0.48, r))
    grain = 0.85 + 0.15 * np.cos(np.arctan2(y, x) * 9 + r * 40)
    col = spectrum(1 - np.clip((r - 0.2) / 0.27, 0, 1))
    c.put(col, band * grain * 0.7)
    c.put("#FFFFFF", np.exp(-((r - 0.2) / 0.012) ** 2) * 0.45)


def mf_nebula(c, t, seed=29):
    """Fx_Nebula: a wide, flat band of night sky (a little Milky Way), much wider than tall: indigo with violet and lavender
    drifts and star specks, a clear edge. Colours painted in. The Meteor Shower's body: it lies across the shoulders behind
    the head, its wings reaching out past the arms, the sky the stars fall from. Sprite, 256 px."""
    x, y = c.local(c.w / 2, c.h / 2)
    y = y + 0.05 * c.h * np.sin(x / c.w * 5.0)  # a gentle sway along the band
    d = np.sqrt((x / (0.48 * c.w)) ** 2 + (y / (0.24 * c.h)) ** 2)
    n = 0.6 * vnoise2(c.X / 40, c.Y / 34, seed) + 0.4 * vnoise2(c.X / 15, c.Y / 15, seed + 3)
    dens = (1 - sstep(0.5, 1.0, d)) * (0.6 + 0.4 * n)
    c.put("#2B2A6A", dens * 0.85)
    c.put("#6A4FC8", dens * sstep(0.5, 0.75, n) * 0.6)
    c.put("#CDB4FF", dens * sstep(0.68, 0.85, n) * 0.45)
    rng = np.random.default_rng(seed)
    for _k in range(22):
        a_, rr = rng.random() * 2 * math.pi, math.sqrt(rng.random()) * 0.8
        xx, yy = c.local(c.w / 2 + math.cos(a_) * rr * 0.47 * c.w, c.h / 2 + math.sin(a_) * rr * 0.22 * c.h)
        c.put("#FFFFFF", cov(sd_circle(xx, yy, 0.9 + rng.random() * 1.1)) * 0.9)
    for _k in range(3):
        a_, rr = rng.random() * 2 * math.pi, math.sqrt(rng.random()) * 0.6
        glint(c, c.w / 2 + math.cos(a_) * rr * 0.47 * c.w, c.h / 2 + math.sin(a_) * rr * 0.22 * c.h, 0.035 * c.w, "#F6F2FF", 0.9)


def mf_shard(c, t, seed=0):
    """Fx_Shard: a thin crystal sliver with the spectrum along it (rose at the top to violet), a white core and a glint that
    runs from its top to its bottom over the particle's life (OneShot, 4 frames). Colours painted in; the emitter leaves it
    white. With VelocityParallel the sliver lies along its flight, a ray of split light."""
    top, bot = 0.06 * c.h, 0.94 * c.h
    s = np.clip((c.Y - top) / (bot - top), 0, 1)
    half = 0.065 * c.w * np.clip(1 - np.abs(2 * s - 1) ** 1.6, 0, 1)
    inside = ((c.Y >= top) & (c.Y <= bot)).astype(float)
    dx = np.abs(c.X - c.w / 2)
    env = (0.7, 1.0, 1.0, 0.6)[min(3, int(round(t * 3)))]
    col = spectrum(s)
    c.put(col, cov(dx - half - 1.6 * c.lk) * inside * 0.5 * env)
    c.put(col, cov(dx - half * 0.8) * inside * env)
    c.put("#FFFFFF", cov(dx - np.maximum(half * 0.22, 0.6)) * inside * env)
    glint(c, c.w / 2, top + (bot - top) * (0.15 + 0.7 * t), 0.105 * c.w, "#FFFFFF", 0.95)


def mf_caustic(c, t, seed=0):
    """Fx_Caustic: a spot of split light: a soft ring whose colour runs round the spectrum, a pale fill, a thin bright inner
    edge and a glint (RotSpeed turns the colours round). Colours painted in. Sprite."""
    x, y = c.local(c.w / 2, c.h / 2)
    col = spectrum((np.arctan2(y, x) / (2 * math.pi)) % 1.0, cyclic=True)
    c.put("#FFFFFF", cov(sd_circle(x, y, 0.27 * c.w), 3.0) * 0.2)
    c.put(col, cov(sd_ring(x, y, 0.31 * c.w, 0.075 * c.w), 2.5) * 0.9)
    c.put("#FFFFFF", cov(sd_ring(x, y, 0.28 * c.w, 0.016 * c.w * c.lk)) * 0.55)
    glint(c, c.w * 0.31, c.h * 0.31, 0.075 * c.w, "#FFFFFF", 0.95)


def mf_meteor(c, t, seed=0):
    """Fx_Meteor: a shooting star: a four-point star head at the top (it leads along the velocity, VelocityParallel) and a
    tapering lavender tail with three small sparkles. Colours painted in. Sprite."""
    cx, hy = c.w / 2, 0.22 * c.h
    t0, t1 = hy + 0.03 * c.h, 0.96 * c.h
    s = np.clip((c.Y - t0) / (t1 - t0), 0, 1)
    inside = ((c.Y >= t0 - 2) & (c.Y <= t1)).astype(float)
    half = 0.095 * c.w * (1 - s) ** 1.1 + 0.008 * c.w
    tcol = mix(mix("#FFFFFF", "#CDB4FF", np.clip(s * 2, 0, 1)), "#8A50D8", np.clip(s * 2 - 1, 0, 1))
    c.put(tcol, cov(np.abs(c.X - cx) - half, 1.5) * inside * (1 - s) ** 0.6 * 0.95)
    c.put("#FFFFFF", cov(np.abs(c.X - cx) - half * 0.3) * inside * (1 - s) ** 1.5 * 0.9)
    for k, (fy, fx) in enumerate(((0.47, -0.05), (0.64, 0.06), (0.81, -0.03))):
        glint(c, cx + fx * c.w, fy * c.h, (0.06 - 0.012 * k) * c.w, "#F6F2FF", 0.9)
    x, y = c.local(cx, hy)
    c.put("#FFFFFF", np.exp(-(x * x + y * y) / (2 * (0.08 * c.w) ** 2)) * 0.7)
    d = sd_star(x, y, 4, 0.155 * c.w, 0.045 * c.w, a0=0)
    c.put("#CDB4FF", cov(d - 1.5 * c.lk))
    c.put("#FFFFFF", cov(d))


def mf_swirl(c, t, seed=17):
    """Fx_Swirl: a well of night sky: a dark violet eye, two soft lavender arms winding into it, star specks and a clear
    edge (RotSpeed turns it slowly; a galaxy seen from above, not a storm). Colours painted in. Sprite, 256 px."""
    x, y = c.local(c.w / 2, c.h / 2)
    r = np.sqrt(x * x + y * y) / c.w
    th = np.arctan2(y, x)
    edge = 1 - sstep(0.34, 0.49, r)
    c.put("#2A1748", (1 - sstep(0.14, 0.47, r)) * 0.45)
    for arm, col in ((0.0, "#7A4FD0"), (math.pi, "#B58CFF")):
        ph = (th - 2.6 * np.log(np.maximum(r, 0.02) / 0.1) - arm + math.pi) % (2 * math.pi) - math.pi
        c.put(col, np.exp(-(ph / 0.55) ** 2) * sstep(0.05, 0.14, r) * edge * 0.65)
    c.put("#1D1030", (1 - sstep(0.04, 0.13, r)) * 0.9)
    c.put("#C89AFF", np.exp(-((r - 0.13) / 0.02) ** 2) * 0.35)
    rng = np.random.default_rng(seed)
    for _k in range(16):
        rr, aa_ = 0.12 + 0.3 * rng.random(), rng.random() * 2 * math.pi
        xx, yy = c.local(c.w / 2 + math.cos(aa_) * rr * c.w, c.h / 2 + math.sin(aa_) * rr * c.w)
        c.put("#FFFFFF", cov(sd_circle(xx, yy, 1.0 + rng.random() * 1.2)) * 0.9)


# key, layout (loop, oneshot or sprite), grid (frames a side), frame px, soft halo, crisp ink line, what it is, recipe
MYTHIC_PARTICLES = [
    ("Fx_Streak", "loop", 2, 128, (6, 0.5), False, "a hot dot with a soft tail (ember, drawn-in mote)", mf_streak),
    ("Fx_HeatPlume", "sprite", 1, 256, None, False, "a tall soft column of heat (the Ember Spiral's body)", mf_heat_plume),
    ("Fx_Corona", "sprite", 1, 256, None, False, "a wide soft corona of split light (the Prism Rays' body)", mf_corona),
    ("Fx_Nebula", "sprite", 1, 256, None, False, "a soft cloud of night sky (the Meteor Shower's body)", mf_nebula),
    ("Fx_Shard", "oneshot", 2, 128, (4, 0.5), False, "a crystal sliver of split light, a glint running down it", mf_shard),
    ("Fx_Caustic", "sprite", 1, 128, (4, 0.4), False, "a spot of split light", mf_caustic),
    ("Fx_Meteor", "sprite", 1, 128, (5, 0.5), False, "a shooting star with its tail", mf_meteor),
    ("Fx_Swirl", "sprite", 1, 256, None, False, "a well of night sky", mf_swirl),
]
MYTHIC_TEX = {r[0]: r for r in MYTHIC_PARTICLES}

# Each effect: key, host (the wearable key), item name, kind, effect name, what the player sees, attachments, emitters.
# Hat positions are in the seat frame (origin the head top centre, +Y up, -Z the character's front; MeshPart-relative =
# seat position - the host manifest's centre). Cape positions are row-local (origin the row's hinge pivot).
MYTHIC = [
    ("Mythic_FlameHalo", "W0B_Hat_FlameHalo", "Flame Halo", "Hat", "Ember Spiral",
     "A tall, soft column of heat shimmers over the ring of flame, about a head and a half high and wider than the head. "
     "Embers lift off the flame tips in a slow corkscrew that widens as it climbs, and now and then a spark pops from a tip.",
     {"Mythic_Orbit": {"parent": "Hat", "pos": (0.0, 0.75, 0.0), "orbit": {"r": 1.0, "degs": 120, "plane": "xz"}},
      "Mythic_Plume": {"parent": "Hat", "pos": (0.0, 1.3, 0.0)}}, [
        E("Fx_HeatPlume", 0.6, 3.2, 0, at="Mythic_Plume", dir="up", speed=(0.12, 0.2), size=[(0, 3.6), (0.5, 4.0), (1, 4.2)],
          alpha=[(0, 1), (0.3, 0.45), (0.7, 0.45), (1, 1)], colour="#FFFFFF", le=0.5, lock=True, zoff=-0.8, rot=(-6, 6),
          spin=(-4, 4), quiet=0.6, role="heat plume (the body)"),
        E("Fx_Streak", 4.5, (1.6, 2.2), 0, at="Mythic_Orbit", dir="out", tilt=80, spread=(10, 10), speed=(1.0, 1.4), accel=0.6,
          drag=0.6, size=[(0, 0.6), (0.12, 1.3), (0.6, 1.05), (1, 0.4)], alpha=[(0, 1), (0.1, 0.0), (0.65, 0.1), (1, 1)],
          colour=[(0, "#FFF4D0"), (0.25, "#FFB04A"), (0.55, "#FF6A2A"), (1, "#B8321A")], le=0.6, orient="vpar", inherit=0.9,
          fb="loop", fps=6, quiet=1.0, role="embers (the signature)"),
        E("Fx_Spark", 1.5, (0.5, 0.7), 0, at="Mythic_Orbit", dir="up", spread=(40, 40), speed=(2.0, 3.0), accel=-5, drag=1.2,
          size=[(0, 0.35), (0.25, 0.8), (1, 0.2)], colour="#FFE08A", le=1.0, inherit=0.9, fb="oneshot", role="sparks")]),
    ("Mythic_PrismHalo", "W1_Hat_PrismHalo", "Prism Halo", "Hat", "Prism Rays",
     "A wide, soft corona of split light rings the crown, violet inside to rose outside, about a head and a half above the "
     "hat. Thin rainbow rays leave the turning crystals and reach well out; glints flash on the crystals one at a time; a few "
     "rainbow spots drift round the head.",
     {"Mythic_Orbit": {"parent": "Hat", "pos": (0.0, 0.33, 0.0), "orbit": {"r": 1.0, "degs": 65, "plane": "xz"}},
      "Mythic_Corona": {"parent": "Hat", "pos": (0.0, 0.65, 0.0)},
      "Mythic_Crown": {"parent": "Hat", "pos": (0.0, 0.6, 0.0)}}, [
        E("Fx_Corona", 0.45, 4.0, 0, at="Mythic_Corona", dir="none", speed=(0, 0), size=[(0, 3.3), (0.5, 3.6), (1, 3.8)],
          alpha=[(0, 1), (0.3, 0.45), (0.7, 0.45), (1, 1)], colour="#FFFFFF", le=0.6, lock=True, zoff=-1.0, spin=(10, 16),
          quiet=0.45, role="corona (the body)"),
        E("Fx_Shard", 3.0, (1.4, 1.8), 0, at="Mythic_Orbit", dir="out", tilt=32, spread=(12, 20), speed=(1.3, 1.7), accel=0.15,
          drag=0.75, size=[(0, 0.25), (0.15, 1.25), (0.7, 1.1), (1, 0.35)], alpha=[(0, 1), (0.15, 0.05), (0.75, 0.25), (1, 1)],
          colour="#FFFFFF", le=0.7, orient="vpar", inherit=0.9, fb="oneshot", quiet=1.0, role="rays (the signature)"),
        E("Fx_Spark", 2.0, (0.5, 0.7), 0, at="Mythic_Orbit", dir="sphere", speed=(0.1, 0.3),
          size=[(0, 0.3), (0.3, 0.85), (1, 0.2)], colour=[(0, "#FFFFFF"), (1, "#CDEBFF")], le=1.0, inherit=0.9, fb="oneshot",
          role="glints"),
        E("Fx_Caustic", 1.2, (2.4, 3.0), 0, at="Mythic_Crown", dir="sphere", speed=(0.6, 0.9), accel=0.25, drag=0.6,
          size=[(0, 0), (0.2, 0.85), (0.8, 0.75), (1, 0)], alpha=[(0, 1), (0.2, 0.3), (0.8, 0.45), (1, 1)], colour="#FFFFFF",
          le=0.6, spin=(60, 120), inherit=0.9, role="rainbow spots")]),
    ("Mythic_Starfall", "W0_Cape_Starfall", "Starfall Cape", "Cape", "Meteor Shower",
     "A wide band of night sky lies across the shoulders behind the head, its wings reaching out past the arms. Shooting "
     "stars launch from it and fan out down and past the cape like a meteor shower, dropping off the hem with their sparkle "
     "tails; a few stars twinkle over the shoulders.",
     {"Mythic_Sky": {"parent": "Row1", "pos": (0.0, 0.45, 0.35)},
      "Mythic_Radiant": {"parent": "Row3", "pos": (0.1, 2.25, 0.4)},
      "Mythic_Hem": {"parent": "Row5", "pos": (0.0, -0.62, 0.08)},
      "Mythic_Shoulders": {"parent": "Row1", "pos": (0.0, 0.05, 0.22)}}, [
        E("Fx_Nebula", 0.45, 4.0, 0, at="Mythic_Sky", dir="none", speed=(0, 0), size=[(0, 4.8), (0.5, 5.1), (1, 5.3)],
          alpha=[(0, 1), (0.3, 0.22), (0.7, 0.22), (1, 1)], colour="#FFFFFF", le=0.35, lock=True, zoff=-0.6, rot=(-5, 5),
          spin=(-3, 3), quiet=0.45, role="night sky (the body)"),
        E("Fx_Meteor", 3.0, (1.3, 1.6), 0, at="Mythic_Radiant", dir="down", tilt=6, spread=(32, 6), speed=(2.6, 3.4), accel=-1.2,
          size=[(0, 0.5), (0.15, 1.3), (0.8, 1.15), (1, 0.45)], alpha=[(0, 1), (0.15, 0.0), (0.8, 0.1), (1, 1)],
          colour=[(0, "#FFFFFF"), (1, "#E0D0FF")], le=1.0, orient="vpar", lock=True, quiet=1.2, role="shooting stars (the signature)"),
        E("Fx_Spark", 2.4, (0.7, 1.0), 0, at="Mythic_Hem", dir="down", spread=(80, 10), speed=(0.4, 0.9), accel=-2.5, drag=0.5,
          size=[(0, 0.2), (0.3, 0.6), (1, 0.12)], colour=[(0, "#FFFFFF"), (1, "#B26CFF")], le=1.0, inherit=0.6, fb="oneshot",
          role="hem sparkles"),
        E("Fx_Star", 1.0, (1.8, 2.4), 0, at="Mythic_Shoulders", dir="up", spread=(75, 25), speed=(0.45, 0.7), drag=0.8,
          size=[(0, 0), (0.25, 0.65), (0.75, 0.55), (1, 0)], alpha=[(0, 1), (0.25, 0.05), (0.75, 0.15), (1, 1)], colour="#F6F2FF",
          le=1.0, lock=True, fb="loop", fps=8, role="shoulder twinkles")]),
    ("Mythic_Void", "W0_Cape_Void", "Void Cape", "Cape", "Starwell",
     "A slow well of night sky turns behind the cape, rising above the shoulders and out past the arms. Lavender motes drift "
     "in from all round and are drawn into the middle of the cape, where the rifts breathe, and a soft light glows there.",
     {"Mythic_Well": {"parent": "Row3", "pos": (0.0, 0.3, 0.42)},
      "Mythic_Orbit": {"parent": "Row3", "pos": (0.0, 0.3, 0.42), "orbit": {"r": 1.5, "degs": -50, "plane": "xy"}},
      "Mythic_Core": {"parent": "Row3", "pos": (0.0, 0.3, 0.46)}}, [
        E("Fx_Swirl", 0.5, 4.0, 0, at="Mythic_Well", dir="none", speed=(0, 0), size=[(0, 4.0), (1, 4.6)],
          alpha=[(0, 1), (0.3, 0.42), (0.7, 0.42), (1, 1)], colour="#FFFFFF", le=0.0, spin=(-22, -22), lock=True, zoff=-0.5,
          quiet=0.5, role="the well (the body)"),
        E("Fx_Streak", 5.0, (1.3, 1.5), 0, at="Mythic_Orbit", dir="in", spread=(8, 8), speed=(0.95, 1.05),
          size=[(0, 0.25), (0.2, 0.7), (0.85, 0.45), (1, 0.1)], alpha=[(0, 1), (0.15, 0.05), (0.8, 0.2), (1, 1)],
          colour=[(0, "#F4E8FF"), (0.5, "#C89AFF"), (1, "#7A4FD0")], le=1.0, orient="vpar", inherit=1.0, fb="loop", fps=6,
          quiet=1.3, role="drawn-in motes (the signature)"),
        E("Fx_Mote", 0.8, 2.5, 0, at="Mythic_Core", dir="none", speed=(0, 0), size=[(0, 0.6), (0.5, 1.1), (1, 0.6)],
          alpha=[(0, 1), (0.4, 0.55), (0.6, 0.55), (1, 1)], colour="#C89AFF", le=1.0, lock=True, zoff=0.1, fb="loop", fps=8,
          role="the light in the rifts")]),
]
MYTHIC_ROWS = {m[0]: m for m in MYTHIC}

# The rules for who shows what (MythicFx; ranks every 0.25 s by distance from your character, within MYTHIC_RANGE):
#   hub    full on you and the nearest wearer; quiet on the other wearers in view; while the Dressing Room is open (it is
#          enclosed, under the camera) other players' auras and Mythic effects pause, and your clone plays yours in full
#   match  quiet on you and the nearest wearer, off beyond; every Mythic effect pauses while a WinFx plays
#   both   one effect a player: a Mythic hat's wins over a Mythic cape's (the cape keeps its glow and its mesh loop)
# The brief's starting point ("likely") is evaluated beside it so the numbers show why it changed.
MYTHIC_RULES = {
    "likely": {"text": "full on you and the 2 nearest wearers within 60 studs, quiet for the rest in the hub and off for the rest "
                       "in a match; plays through the WinFx; the Dressing Room's previews may show beside the hub",
               "hubFull": 3, "hubQuiet": 3, "matchN": 3, "matchTier": "full", "pauseOnWin": False, "roomPause": False},
    "chosen": {"text": "hub: full on you and the nearest wearer, quiet on the other wearers in view; match: quiet on you and the "
                       "nearest wearer, off beyond; off beyond 60 studs; paused while a WinFx plays and, for other players, "
                       "while your Dressing Room is open; one effect a player (the hat's wins)",
               "hubFull": 2, "hubQuiet": 4, "matchN": 2, "matchTier": "quiet", "pauseOnWin": True, "roomPause": True},
}
MYTHIC_RULE = "chosen"


def mythic_live(ems, tier="full", low_end=False):
    """Live particles at worst for one Mythic effect: rate (or its quiet rate; no quiet rate = off there) * max lifetime,
    halved on the low-end path. Mythic effects have no bursts."""
    n = 0.0
    for tex, rate, life, burst, look in ems:
        r = rate if tier == "full" else look.get("quiet", 0.0)
        if low_end:
            r *= MYTHIC_LOW_END
        n += r * life_max(life) + burst
    return round(n, 2)


def mythic_textures(effect):
    """The texture keys an effect draws: new (this file's MYTHIC_PARTICLES) and reused F0 books."""
    keys = []
    for em in effect[7]:
        if em[0] not in keys:
            keys.append(em[0])
    return {"new": [k for k in keys if k in MYTHIC_TEX], "f0": [k for k in keys if k in PARTICLE_ROWS]}


HEAD_W = 1.5  # Config.Character.Rig: the head is an 8 px (1.5 stud) cube, its top 6 studs above the feet
SHOULDER_TOP, ARM_OUT = 1.125, 1.5  # torso frame: the torso's top (the cape joint's height) and the arms' outer edge
# The presence each effect must reach (Game Master's rework, 2026-11-10). The body element fills the envelope and the small
# particles ride in and round it: a hat's body reaches about 1.5 studs above the hat's top and is 1.5-2.2 head widths wide; a
# cape's body reaches above the shoulders and out past the arms. The furthest small particle ("reach") is held to a ceiling
# so nothing sprawls. Measured by mythic_envelope on the rest pose; "visible" means what is drawn there is at least 12% opaque:
# the texture's alpha (the B look's files, content_fractions) times the particle's opacity at that age.
ENVELOPE = {"Hat": {"above": (1.45, 2.3), "width": (1.5, 2.2), "reachAbove": 2.6, "reachWidth": 3.4},
            "Cape": {"above": (0.75, 1.7), "out": (1.7, 2.3), "reachAbove": 2.2, "reachOut": 3.0}}
MYTHIC_BODY_MIN, MYTHIC_BODY_LIVE = 3.0, 2.0
VISIBLE = 0.12  # the least final alpha the envelope counts as seen
THRESHOLDS = (0.12, 0.15, 0.2, 0.25, 0.3, 0.4, 0.5, 0.6, 0.75, 0.9)  # the body element: at least this many studs across, at most this many live


def _seq(keys, f, default):
    if keys is None:
        return default
    if isinstance(keys, (int, float)):
        return float(keys)
    return float(np.interp(f, [k[0] for k in keys], [k[1] for k in keys]))


def content_fractions(keys, mythic_dir=None, extra=None):
    """Per texture and alpha threshold (THRESHOLDS): how far the texture's alpha at or over the threshold reaches from the
    card's middle, as a share of half the card: (across, up, down), the most over its frames. Read from the B look's files
    (F0's books from art/kit/fx/soft, read only)."""
    from kitlib.paint import load_png
    out = {}
    for key in keys:
        if extra and key in extra:
            path, n = extra[key]
        elif key in MYTHIC_TEX:
            path, n = os.path.join(mythic_dir or MYTHIC_OUT, "soft", "flipbooks", key + ".png"), MYTHIC_TEX[key][2]
        else:
            path, n = os.path.join(OUT_ROOT, "soft", "flipbooks", key + ".png"), 1 if PARTICLE_ROWS[key][1] == "sprite" else 4
        img = load_png(path)
        cell = img.shape[0] // n
        out[key] = {}
        for thr in THRESHOLDS:
            fx = fu = fd = 0.0
            for k in range(n * n):
                a = img[(k // n) * cell : (k // n + 1) * cell, (k % n) * cell : (k % n + 1) * cell, 3]
                ys, xs = np.nonzero(a >= thr)
                if len(xs):
                    h_ = cell / 2
                    fx = max(fx, max(xs.max() + 1 - h_, h_ - xs.min()) / h_)
                    fu = max(fu, (h_ - ys.min()) / h_)
                    fd = max(fd, (ys.max() + 1 - h_) / h_)
            out[key][str(thr)] = (round(min(fx, 1.0), 3), round(min(fu, 1.0), 3), round(min(fd, 1.0), 3))
    return out


def _reach(content, tex, opacity):
    """The texture's reach where alpha * opacity >= VISIBLE (the nearest threshold at or above VISIBLE / opacity)."""
    need = VISIBLE / max(opacity, 1e-6)
    for thr in THRESHOLDS:
        if thr >= need - 1e-9:
            return content[tex][str(thr)]
    return None


def _mythic_dir(look, radial, orbit, rng):
    kind, tilt = look.get("dir", "none"), math.radians(look.get("tilt", 0.0))
    if kind == "up":
        d = np.array([0.0, 1.0, 0.0])
    elif kind == "down":
        d = np.array([0.0, -math.cos(tilt), math.sin(tilt)])
    elif kind in ("out", "in"):
        up = np.array([0.0, 1.0, 0.0]) if orbit["plane"] == "xz" else np.array([0.0, 0.0, 1.0])
        d = (radial if kind == "out" else -radial) * math.cos(tilt) + up * math.sin(tilt)
    elif kind == "back":
        d = np.array([0.0, math.sin(tilt), math.cos(tilt)])
    elif kind == "sphere":
        z = rng.random() * 2 - 1
        a_ = rng.random() * 2 * math.pi
        return np.array([math.sqrt(1 - z * z) * math.cos(a_), z, math.sqrt(1 - z * z) * math.sin(a_)])
    else:
        return np.zeros(3)
    sp = look.get("spread", 0)
    sx, sy = sp if isinstance(sp, (tuple, list)) else (sp, sp)
    e1 = np.cross(d, [0.0, 0.0, 1.0])
    if np.linalg.norm(e1) < 1e-3:
        e1 = np.cross(d, [1.0, 0.0, 0.0])
    e1 /= np.linalg.norm(e1)
    e2 = np.cross(d, e1)
    d = d + math.tan(math.radians(sx) * (2 * rng.random() - 1)) * e1 + math.tan(math.radians(sy) * (2 * rng.random() - 1)) * e2
    return d / np.linalg.norm(d)


def mythic_envelope(effect, content, host, extra=False):
    """The space an effect fills, standing still (rest pose, cape unswung): every emitter's particles at six ages over 48
    spawns, each drawn to its texture's reach. Hats: the hat seat frame, against the hat's top and the head's width. Capes:
    the torso frame, against the torso's top (the shoulders) and the arms' outer edge."""
    key, _host, item, kind, name, what, att, ems = effect
    rng = np.random.default_rng(7)
    off = np.array(host["offset"], float)
    piv = [np.array(d["pivot"], float) - off for d in host.get("drape", [])]
    boxes = {}
    for tex, rate, life, burst, look in ems:
        X, Y = boxes.setdefault("body" if "body" in look.get("role", "") else "rest", ([], []))
        a = att[look["at"]]
        lo, hi = life if isinstance(life, (tuple, list)) else (life, life)
        sp = look.get("speed", (0, 0))
        g = np.array([0.0, look.get("accel", 0.0), 0.0])
        k = look.get("drag", 0.0)
        for i in range(48):
            pos = np.array(a["pos"], float)
            radial, orbit = None, a.get("orbit")
            if orbit:
                th = math.radians(orbit["degs"]) * (i / 48 * 12.0)
                radial = np.array([math.cos(th), 0.0, math.sin(th)]) if orbit["plane"] == "xz" else np.array([math.cos(th), math.sin(th), 0.0])
                pos = pos + radial * orbit["r"]
            v0 = _mythic_dir(look, radial, orbit, rng) * (sp[0] + (sp[1] - sp[0]) * rng.random())
            L = lo + (hi - lo) * rng.random()
            for f in (0.05, 0.2, 0.4, 0.6, 0.8, 0.95):
                reach = _reach(content, tex, 1 - _seq(look.get("alpha"), f, 0.0))
                if reach is None:
                    continue
                fx, fu, fd = reach
                age = f * L
                disp = (g / k * age + (v0 - g / k) * (1 - math.exp(-k * age)) / k) if k > 0 else v0 * age + 0.5 * g * age * age
                p = pos + disp
                if a["parent"] != "Hat":
                    p = p + piv[int(a["parent"][3:]) - 1] + off
                h_ = _seq(look.get("size"), f, 1.0) / 2
                if look.get("orient") == "vpar":
                    ex = eu = ed = h_ * max(fx, fu, fd)
                else:
                    ex, eu, ed = h_ * fx, h_ * fu, h_ * fd
                X += [p[0] - ex, p[0] + ex]
                Y += [p[1] - ed, p[1] + eu]
    out = {}
    allx = boxes.get("body", ([], []))[0] + boxes.get("rest", ([], []))[0]
    ally = boxes.get("body", ([], []))[1] + boxes.get("rest", ([], []))[1]
    for part, (X, Y) in (("body", boxes.get("body", (allx, ally))), ("reach", (allx, ally))):
        if kind == "Hat":
            top = host["centre"][1] + host["size"][1] / 2
            w = max(X) - min(X)
            out[part] = {"aboveHatTop": round(float(max(Y) - top), 2), "width": round(float(w), 2), "headWidths": round(float(w / HEAD_W), 2)}
        else:
            out[part] = {"aboveShoulders": round(float(max(Y) - SHOULDER_TOP), 2), "outFromSpine": round(float(max(abs(min(X)), abs(max(X)))), 2)}
            if extra:
                out[part]["belowShoulders"] = round(float(SHOULDER_TOP - min(Y)), 2)
    out["ref"] = {"hatTop": round(host["centre"][1] + host["size"][1] / 2, 3)} if kind == "Hat" else {"shoulderTop": SHOULDER_TOP, "armsEndAt": ARM_OUT}
    return out


def check_mythic_rules(env=None):
    """Per effect: the Mythic glow step, no bursts, no flash over 3 a second, at most one client loop, a quiet tier that
    still shows the signature element, and the full and quiet budgets the caps plan for."""
    faults, per = [], {}
    for key, host, item, kind, name, what, att, ems in MYTHIC:
        loops = sum(1 for a in att.values() if a.get("orbit") or a.get("sweep"))
        twinkle = 0.0
        for tex, rate, life, burst, look in ems:
            if tex not in MYTHIC_TEX and tex not in PARTICLE_ROWS:
                faults.append("%s: texture %s is in neither roster" % (key, tex))
            if look.get("at") not in att:
                faults.append("%s: %s rides an unknown attachment %s" % (key, tex, look.get("at")))
            if look.get("le", 0) > GLOW_STEP["Mythic"] + 1e-9:
                faults.append("%s: %s LightEmission %s over the Mythic step" % (key, tex, look["le"]))
            if tex == "Fx_Swirl" and look.get("le", 0) > 0.2:
                faults.append("%s: the dark well with LightEmission %s turns see-through" % (key, look["le"]))
            if burst:
                faults.append("%s: %s has a burst; Mythic effects are steady" % (key, tex))
            if tex in MYTHIC_TWINKLE:
                twinkle += rate
            row = MYTHIC_TEX.get(tex) or PARTICLE_ROWS.get(tex)
            if look.get("fb") == "loop" and tex in MYTHIC_TEX:
                frames = MYTHIC_TEX[tex][2] ** 2
                if look.get("fps", 8) / frames > MAX_FLASH_HZ:
                    faults.append("%s: %s pulses %.1f a second" % (key, tex, look.get("fps", 8) / frames))
            if look.get("fb") == "loop" and tex == "Fx_Mote" and look.get("fps", 8) / 16 > MAX_FLASH_HZ:
                faults.append("%s: the mote pulses faster than %d a second" % (key, MAX_FLASH_HZ))
            if row is None:
                continue
        if twinkle > MAX_FLASH_HZ + 1e-9:
            faults.append("%s: %.1f twinkles a second, over %d" % (key, twinkle, MAX_FLASH_HZ))
        if loops > MYTHIC_MAX_LOOPS:
            faults.append("%s: %d client loops, over %d" % (key, loops, MYTHIC_MAX_LOOPS))
        full, quiet = mythic_live(ems), mythic_live(ems, "quiet")
        sig = [e for e in ems if "signature" in e[4].get("role", "")]
        if len(sig) != 1 or not sig[0][4].get("quiet"):
            faults.append("%s: needs one signature emitter that keeps a quiet rate" % key)
        body = [e for e in ems if "body" in e[4].get("role", "")]
        if len(body) != 1:
            faults.append("%s: needs exactly one body element, has %d" % (key, len(body)))
        else:
            bt, br, bl_, _bb, bk = body[0]
            if abs(bk.get("quiet", 0.0) - br) > 1e-9:
                faults.append("%s: the body keeps its full rate on the quiet tier (quiet %s, rate %s)" % (key, bk.get("quiet"), br))
            if max(v for _t, v in bk["size"]) < MYTHIC_BODY_MIN:
                faults.append("%s: the body is under %s studs" % (key, MYTHIC_BODY_MIN))
            if br * life_max(bl_) > MYTHIC_BODY_LIVE + 1e-9:
                faults.append("%s: the body has %.2f live, over %s" % (key, br * life_max(bl_), MYTHIC_BODY_LIVE))
        if env and key in env:
            b_, r_, lim = env[key]["body"], env[key]["reach"], ENVELOPE[kind]
            if kind == "Hat":
                checks_ = (("body above the hat's top", b_["aboveHatTop"], lim["above"]), ("body head widths", b_["headWidths"], lim["width"]),
                           ("reach above the hat's top", r_["aboveHatTop"], (0, lim["reachAbove"])),
                           ("reach head widths", r_["headWidths"], (0, lim["reachWidth"])))
            else:
                checks_ = (("body above the shoulders", b_["aboveShoulders"], lim["above"]), ("body out from the spine", b_["outFromSpine"], lim["out"]),
                           ("reach above the shoulders", r_["aboveShoulders"], (0, lim["reachAbove"])),
                           ("reach out from the spine", r_["outFromSpine"], (0, lim["reachOut"])))
            for what_, v_, (lo_, hi_) in checks_:
                if not lo_ <= v_ <= hi_:
                    faults.append("%s: %s %.2f, outside %s-%s" % (key, what_, v_, lo_, hi_))
        if full > MYTHIC_FULL_MAX + 1e-9:
            faults.append("%s: %s live at full, over the %s budget" % (key, full, MYTHIC_FULL_MAX))
        if quiet > MYTHIC_QUIET_MAX + 1e-9:
            faults.append("%s: %s live at quiet, over the %s budget" % (key, quiet, MYTHIC_QUIET_MAX))
        if full > MAX_BURST:
            faults.append("%s: %s live, over the effect cap %d" % (key, full, MAX_BURST))
        per[key] = {"full": full, "quiet": quiet, "lowFull": mythic_live(ems, "full", True), "lowQuiet": mythic_live(ems, "quiet", True),
                    "loops": loops, "twinklesPerSecond": round(twinkle, 2), "envelope": (env or {}).get(key)}
    return {"faults": faults, "pass": not faults, "effects": per}


def check_caps_mythic(direction, rule_key=MYTHIC_RULE):
    """F0's scenes for one direction (check_caps, unchanged) with the Mythic effects added under a rule. Worst case: every
    player in view wears a Mythic item and the heaviest effect. Scenes:
      hub floor      F0's hub without the Dressing Room's previews + Mythic (hubFull at full + hubQuiet at quiet)
      dressing room  your aura (full) + your trail + a KillFx and a WinFx preview + your Mythic in full (the room is enclosed
                     under the camera; with roomPause the others' effects pause while it is open)
      hub (F0 sum)   F0's own hub sum, previews included, + the same Mythic: the gating hub scene when roomPause is off
      match          F0's fight and win + matchN effects at matchTier (none during the win when pauseOnWin)
    Low-end: F0's low-end sums + every Mythic rate halved; caps as F0 (120 / 80, half on low-end)."""
    rule = MYTHIC_RULES[rule_key]
    base = check_caps(direction)
    per = base["effects"]

    def worst(slot, field):
        return max([v[field] for v in per.values() if v["slot"] == slot] or [0])

    mrows = [m[7] for m in MYTHIC]
    M = {(tier, low): max(mythic_live(e, tier, low) for e in mrows) for tier in ("full", "quiet") for low in (False, True)}
    hub0, match0 = base["scenes"]["hub"], base["scenes"]["match"]
    prev, prev_low = worst("KillFx", "live") + worst("WinFx", "live"), worst("KillFx", "low") + worst("WinFx", "low")
    hub_m = rule["hubFull"] * M[("full", False)] + rule["hubQuiet"] * M[("quiet", False)]
    hub_m_low = rule["hubFull"] * M[("full", True)] + rule["hubQuiet"] * M[("quiet", True)]
    mt = rule["matchTier"]
    match_m, match_m_low = rule["matchN"] * M[(mt, False)], rule["matchN"] * M[(mt, True)]
    aura_full, aura_low = worst("Aura", "live"), worst("Aura", "low")
    trail, trail_low = worst("DropTrail", "live"), worst("DropTrail", "low")
    l_fight = MATCH_KILLS_AT_ONCE * worst("KillFx", "low") + MATCH_TRAILS * trail_low
    l_win = KILLS_WITH_WIN * worst("KillFx", "low") + worst("WinFx", "low") + MATCH_TRAILS * trail_low
    win_add = 0.0 if rule["pauseOnWin"] else match_m
    win_add_low = 0.0 if rule["pauseOnWin"] else match_m_low

    def scene(live_, cap, low, gating, sum_):
        return {"live": round(live_, 2), "cap": cap, "lowEnd": round(low, 2), "lowEndCap": cap * LOW_END_FACTOR, "gating": gating,
                "sum": sum_, "pass": live_ <= cap + 1e-9 and low <= cap * LOW_END_FACTOR + 1e-9}
    scenes = {
        "hubFloor": scene(hub0["live"] - prev + hub_m, HUB_LIVE_MAX, hub0["lowEnd"] - prev_low + hub_m_low, rule["roomPause"],
                          "F0 hub %s - previews %s + Mythic %d x %s + %d x %s" % (hub0["live"], prev, rule["hubFull"], M[("full", False)],
                                                                               rule["hubQuiet"], M[("quiet", False)])),
        "dressingRoom": scene(aura_full + trail + prev + M[("full", False)], HUB_LIVE_MAX,
                              aura_low + trail_low + prev_low + M[("full", True)], rule["roomPause"],
                              "aura %s + trail %s + previews %s + your Mythic %s" % (aura_full, trail, prev, M[("full", False)])),
        "hubF0Sum": scene(hub0["live"] + hub_m, HUB_LIVE_MAX, hub0["lowEnd"] + hub_m_low, not rule["roomPause"],
                          "F0 hub %s + Mythic %s" % (hub0["live"], round(hub_m, 2))),
        "matchFight": scene(match0["fight"] + match_m, MATCH_LIVE_MAX, l_fight + match_m_low, True,
                            "F0 fight %s + %d x Mythic %s %s" % (match0["fight"], rule["matchN"], mt, M[(mt, False)])),
        "matchWin": scene(match0["win"] + win_add, MATCH_LIVE_MAX, l_win + win_add_low, True,
                          "F0 win %s + %s" % (match0["win"], "Mythic paused" if rule["pauseOnWin"] else round(match_m, 2))),
    }
    return {"direction": direction, "rule": rule_key, "ruleText": rule["text"], "mythic": {"%s%s" % (k[0], "Low" if k[1] else ""): v for k, v in M.items()},
            "f0": {"hub": hub0["live"], "hubLow": hub0["lowEnd"], "fight": match0["fight"], "win": match0["win"], "f0Pass": base["pass"]},
            "scenes": scenes, "pass": all(s["pass"] for s in scenes.values() if s["gating"])}


def build_mythic_particle(row, style):
    key, layout, n, px, hal, outline, what, fn = row
    frames = []
    for k in range(n * n):
        if layout == "oneshot":
            t = k / (n * n - 1) if n * n > 1 else 0.0
        else:
            t = k / (n * n)  # a loop's last frame runs back into its first
        c = Canvas(px, px, lk=STYLES[style]["line"])
        fn(c, t)
        img = c.img
        if style == "soft" and hal:
            img = halo(img, hal[0], hal[1])
        if style == "crisp":
            img = crispify(img, outline=outline)
        frames.append(img)
    out = np.zeros((n * px, n * px, 4))
    for k, img in enumerate(frames):
        out[(k // n) * px : (k // n + 1) * px, (k % n) * px : (k % n + 1) * px] = img
    return out, ("None" if n == 1 else "Grid%dx%d" % (n, n))


ORIENT = {"vpar": "VelocityParallel", "flat": "VelocityPerpendicular", None: "FacingCamera"}
EMIT_DIR = {"up": "Top", "down": "Bottom", "out": "Right", "in": "Left", "sphere": "Top", "none": "Top", "back": "Back"}


def roblox_props(tex, rate, life, burst, look):
    """One emitter as the ParticleEmitter properties the build sets (sequences as (time, value) keys)."""
    lo, hi = life if isinstance(life, (tuple, list)) else (life, life)
    sp = look.get("speed", (0, 0))
    spread = look.get("spread", 0)
    spread = list(spread) if isinstance(spread, (tuple, list)) else [spread, spread]
    if look.get("dir") == "sphere":
        spread = [180, 180]
    col = look.get("colour", "#FFFFFF")
    tex_row = MYTHIC_TEX.get(tex) or globals().get("LEGENDARY_TEX", {}).get(tex) or globals().get("F2_TEX", {}).get(tex)
    lay = tex_row[2] if tex_row else (1 if PARTICLE_ROWS[tex][1] == "sprite" else 4)
    p = {"Texture": tex, "Rate": rate, "Lifetime": [lo, hi], "Speed": list(sp), "SpreadAngle": spread,
         "EmissionDirection": EMIT_DIR.get(look.get("dir", "none"), "Top"), "Acceleration": [0, look.get("accel", 0.0), 0],
         "Drag": look.get("drag", 0.0), "Size": look.get("size"), "Transparency": look.get("alpha", [(0, 0), (1, 0)]),
         "Color": [(0, col), (1, col)] if isinstance(col, str) else col, "LightEmission": look.get("le", 0.0),
         "LockedToPart": bool(look.get("lock")), "VelocityInheritance": look.get("inherit", 0.0),
         "Orientation": ORIENT[look.get("orient")], "ZOffset": look.get("zoff", 0.0),
         "Rotation": list(look["rot"]) if look.get("rot") else ([0, 360] if look.get("spin") else [0, 0]),
         "RotSpeed": list(look.get("spin", (0, 0))),
         "FlipbookLayout": "None" if lay == 1 else "Grid%dx%d" % (lay, lay),
         "FlipbookMode": {"loop": "Loop", "oneshot": "OneShot"}.get(look.get("fb"), None),
         "FlipbookFramerate": look.get("fps") if look.get("fb") == "loop" else None,
         "FlipbookStartRandom": look.get("fb") == "loop", "Enabled": False,
         "RateQuiet": look.get("quiet", 0.0), "LowEndFactor": MYTHIC_LOW_END}
    if look.get("tilt"):
        p["Tilt"] = look["tilt"]
    return p


# ─── Approved and frozen tiers (art/kit/fx/frozen.json) ──────────────────────────────────────────────────────────────

def frozen_tiers():
    """The frozen record's tiers ({} before any tier is approved)."""
    if not os.path.exists(FROZEN_PATH):
        return {}
    return json.load(open(FROZEN_PATH, encoding="utf-8"))["tiers"]


def check_frozen(tier=None):
    """{tier: [pinned files that are missing or no longer have their sha1]} for every frozen tier, or one."""
    out = {}
    for name, t in frozen_tiers().items():
        if tier and name != tier:
            continue
        bad = []
        for rel, sha in t["files"].items():
            p = os.path.join(GAME, rel)
            if not os.path.exists(p) or hashlib.sha1(open(p, "rb").read()).hexdigest() != sha:
                bad.append(rel)
        out[name] = bad
    return out


def pinned_paths():
    """{normalised absolute path: tier} for every file a frozen tier pins."""
    out = {}
    for name, t in frozen_tiers().items():
        for rel in t["files"]:
            out[os.path.normcase(os.path.abspath(os.path.join(GAME, rel)))] = name
    return out


def refuse_pinned(path):
    """No mode writes a file a frozen tier pins, whatever --out says (exit 3); a rerun goes to --out <folder>."""
    tier = pinned_paths().get(os.path.normcase(os.path.abspath(path)))
    if tier:
        print("FROZEN: %s is pinned by the %s tier in %s and is never written. Rerun with --out <folder>; a change needs Aiden's "
              "approval and a new frozen record." % (path, tier, FROZEN_PATH), flush=True)
        raise SystemExit(3)


def guard_frozen(tier, out, default):
    """A frozen tier's own folder is never written: refuse it; a rerun goes to --out <folder>."""
    t = frozen_tiers().get(tier)
    if t and os.path.normcase(os.path.abspath(out)) == os.path.normcase(os.path.abspath(default)):
        print("FROZEN: the %s effects were approved by Aiden on %s (%s) and are pinned in %s. Rerun with --out <folder> to prove "
              "them; a change needs his approval and a new frozen record." % (tier, t["approved"], t["board"], FROZEN_PATH), flush=True)
        raise SystemExit(3)


def compare_frozen(tier, out, manifest_name, checks_name):
    """After a rerun into --out: True when the rerun's manifest (texture paths aside) and checks equal the frozen tier's and every
    pinned file is unchanged; None when the tier is not frozen."""
    t = frozen_tiers().get(tier)
    if not t:
        return None
    base = os.path.join(GAME, t["out"])
    load = lambda d, n: json.load(open(os.path.join(d, n), encoding="utf-8"))  # noqa: E731
    strip = lambda m: dict(m, textures=[{k: v for k, v in r.items() if k != "file"} for r in m["textures"]])  # noqa: E731
    same_m = strip(load(out, manifest_name)) == strip(load(base, manifest_name))
    same_c = load(out, checks_name) == load(base, checks_name)
    pinned = check_frozen(tier)[tier]
    print("FROZEN %s (approved %s): rerun manifest %s, checks %s; pinned files %s" % (
        tier, t["approved"], "SAME" if same_m else "DIFFERENT", "SAME" if same_c else "DIFFERENT",
        "UNCHANGED (%d)" % len(t["files"]) if not pinned else "CHANGED %s" % pinned), flush=True)
    return same_m and same_c and not pinned


def frozen_main():
    """--frozen all: every pinned file of every frozen tier on disk; exit 2 if one changed."""
    res = check_frozen()
    tiers = frozen_tiers()
    for name, bad in res.items():
        print("FROZEN %s (approved %s, %s): %d files %s" % (name, tiers[name]["approved"], tiers[name]["board"],
                                                          len(tiers[name]["files"]), "UNCHANGED" if not bad else "CHANGED %s" % bad), flush=True)
    if not res or any(res.values()):
        raise SystemExit(2)


def mythic_main(opts):
    """--mythic all|<keys>: the Mythic textures (both looks) under art/kit/fx/mythic/, mythic-manifest.json and mythic-checks.json;
    F0's files are read, never written. Frozen (approved 2026-11-10): reruns go to --out <folder> only."""
    out = opts.get("out", MYTHIC_OUT)
    guard_frozen("mythic", out, MYTHIC_OUT)
    only = [s for s in opts.get("mythic", "all").split(",") if s and s != "all"]
    styles = ["crisp", "soft"] if opts.get("style", "both") == "both" else [opts["style"]]
    rows, items, gpu = [], [], {s: 0 for s in styles}
    for style in styles:
        os.makedirs(os.path.join(out, style, "flipbooks"), exist_ok=True)
        for r in MYTHIC_PARTICLES:
            if only and r[0] not in only:
                continue
            img, lay = build_mythic_particle(r, style)
            path = os.path.join(out, style, "flipbooks", r[0] + ".png")
            pix, fsha = save_rgba(img, path)
            h, w = img.shape[:2]
            gpu[style] += w * h * 4
            items.append(("%s %s" % (style, r[0]), img, "flipbook" if r[2] > 1 else "sprite", r[2]))
            rows.append({"key": r[0], "style": style, "direction": STYLES[style]["direction"], "kind": "flipbook",
                         "file": os.path.relpath(path, OUT_ROOT).replace("\\", "/"), "size": [int(w), int(h)], "bytes": os.path.getsize(path),
                         "gpuBytes": w * h * 4, "pixelSha1": pix, "fileSha1": fsha, "alphaCover": round(float(img[..., 3].mean()), 4),
                         "layout": lay, "frames": r[2] * r[2], "mode": r[1], "what": r[6]})
    # F0 untouched: every texture in fx-manifest.json still has its file sha1 on disk, and F0's checks still pass
    f0 = json.load(open(os.path.join(OUT_ROOT, "fx-manifest.json"), encoding="utf-8"))
    changed = []
    for t in f0["textures"]:
        p = os.path.join(OUT_ROOT, t["file"])
        if not os.path.exists(p) or hashlib.sha1(open(p, "rb").read()).hexdigest() != t["fileSha1"]:
            changed.append(t["file"])
    f0_caps = {d: check_caps(d)["pass"] for d in ("A", "B")}
    f0_rules = check_rules()["pass"]
    hosts = json.load(open(os.path.join(MYTHIC_OUT, "hosts", "hosts-manifest.json"), encoding="utf-8"))["hosts"]
    content = content_fractions(sorted({em[0] for m in MYTHIC for em in m[7]}), out)
    env = {m[0]: mythic_envelope(m, content, hosts[m[1]]["piece"]) for m in MYTHIC if m[1] in hosts}
    mrules = check_mythic_rules(env)
    caps = {rk: {d: check_caps_mythic(d, rk) for d in ("A", "B")} for rk in MYTHIC_RULES}
    tex_mem = {}
    for key, host, item, kind, name, what, att, ems in MYTHIC:
        use = mythic_textures(MYTHIC_ROWS[key])
        tex_mem[key] = {"new": use["new"], "reusedF0": use["f0"],
                        "newGpuBytes": sum(rr["gpuBytes"] for rr in rows if rr["key"] in use["new"] and rr["style"] == styles[0]),
                        "reusedF0GpuBytes": sum(tt["gpuBytes"] for tt in f0["textures"] if tt["key"] in use["f0"] and tt["style"] == styles[0])}
    checks = {"f0": {"texturesUnchanged": not changed, "changed": changed, "capsA": f0_caps["A"], "capsB": f0_caps["B"], "rules": f0_rules},
              "rules": mrules, "caps": caps, "textureMemory": tex_mem,
              "textureBytes": {s: {"gpuUncompressed": gpu[s], "files": sum(r["bytes"] for r in rows if r["style"] == s)} for s in styles},
              "envelope": {"limits": ENVELOPE, "headWidth": HEAD_W, "shoulderTop": SHOULDER_TOP, "armOut": ARM_OUT, "content": content,
                           "effects": env},
              "assumes": {"range": MYTHIC_RANGE, "lowEnd": MYTHIC_LOW_END, "fullMax": MYTHIC_FULL_MAX, "quietMax": MYTHIC_QUIET_MAX,
                          "bodyMinStuds": MYTHIC_BODY_MIN, "bodyMaxLive": MYTHIC_BODY_LIVE, "hubInView": HUB_AURAS, "rule": MYTHIC_RULE}}
    checks["summary"] = {"f0Textures": "UNCHANGED" if not changed else "CHANGED", "f0CapsA": "PASS" if f0_caps["A"] else "FAIL",
                         "f0CapsB": "PASS" if f0_caps["B"] else "FAIL", "f0Rules": "PASS" if f0_rules else "FAIL",
                         "mythicRules": "PASS" if mrules["pass"] else "FAIL",
                         "capsA": "PASS" if caps[MYTHIC_RULE]["A"]["pass"] else "FAIL", "capsB": "PASS" if caps[MYTHIC_RULE]["B"]["pass"] else "FAIL",
                         "likelyA": "PASS" if caps["likely"]["A"]["pass"] else "FAIL", "likelyB": "PASS" if caps["likely"]["B"]["pass"] else "FAIL"}
    effects = []
    for key, host, item, kind, name, what, att, ems in MYTHIC:
        effects.append({"key": key, "host": host, "item": item, "kind": kind, "name": name, "what": what, "attachments": att,
                        "live": mrules["effects"][key], "textures": tex_mem[key],
                        "emitters": [dict(roblox_props(t, r, l, b, lk), role=lk.get("role", ""), attachment=lk.get("at")) for t, r, l, b, lk in ems]})
    with open(os.path.join(out, "mythic-manifest.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump({"version": 1, "textures": rows, "effects": effects, "rules": MYTHIC_RULES, "rule": MYTHIC_RULE}, f, indent=1)
    with open(os.path.join(out, "mythic-checks.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(checks, f, indent=1)
    if items and not only:
        contact(items, os.path.join(out, "mythic-contact.png"))
    print("MYTHIC", len(rows), "textures;", checks["summary"], flush=True)
    for rk in MYTHIC_RULES:
        for d in ("A", "B"):
            sc = caps[rk][d]["scenes"]
            print("  %s %s:" % (rk, d), {k: (v["live"], v["lowEnd"], "gate" if v["gating"] else "info", "PASS" if v["pass"] else "FAIL")
                                         for k, v in sc.items()}, flush=True)
    for k_, e_ in env.items():
        print("  envelope %s:" % k_, e_, flush=True)
    for fault in mrules["faults"]:
        print("  rule:", fault, flush=True)
    if changed:
        print("  F0 files changed:", changed, flush=True)
    frozen_ok = compare_frozen("mythic", out, "mythic-manifest.json", "mythic-checks.json") if not only else None
    if frozen_ok is False:
        raise SystemExit(2)
    if not (mrules["pass"] and not changed and all(f0_caps.values()) and f0_rules and caps[MYTHIC_RULE]["A"]["pass"] and caps[MYTHIC_RULE]["B"]["pass"]):
        raise SystemExit(2)


# ─── Legendary effects (Slices 10-11, 2026-11-10): a weaker tier below the Mythic effects ──────────────────────────
#
# Aiden, after the Mythic board: "Bigger works, I like the Mythic effects. Let's add weaker effects for legendary items as well."
# The four Mythic effects above are approved and frozen. The Legendary body wearables (Crown, Ember Lantern Crown, Phoenix Cape,
# Thunder Cape) each get one fixed, original effect born from the item, a clear step down: no body layer, at most
# LEGENDARY_EMITTERS emitters, a small envelope (LEGENDARY_ENVELOPE: about half the Mythic one), at most LEGENDARY_FULL_MAX
# live at full and LEGENDARY_QUIET_MAX quiet, cards no bigger than LEGENDARY_CARD_MAX studs, LightEmission within the Legendary
# glow step (0.8), and no client loop unless one small orbit is the whole idea (the row says so). Epic and below keep only
# their Neon glow. The rows use the Mythic format and rules (E(), attachments, tiers); one ranking and one LOD rule serve
# both tiers (one effect a player: Mythic over Legendary, hat over cape), so a Legendary only ever lowers the totals.
# --legendary all writes only art/kit/fx/legendary/ and proves the Mythic and F0 files and checks unchanged.
# Approved by Aiden 2026-11-11 ("Yes to both": the four effects, the Mythic LOD rule with one shared nearest-player ranking, the
# names) and frozen at the published size (art/kit/fx/frozen.json): these rows are not changed without his approval.

LEGENDARY_OUT = os.path.join(OUT_ROOT, "legendary")
LEGENDARY_FULL_MAX, LEGENDARY_QUIET_MAX, LEGENDARY_EMITTERS, LEGENDARY_CARD_MAX = 6.0, 2.0, 2, 1.0  # emitters besides the accent
# Round 2 (the Game Master's review: "the step down went too far"): about half the Mythic presence. Each effect may carry one
# small soft accent (role "... (the accent)"): at most LEGENDARY_ACCENT["share"] of its Mythic counterpart body's largest size,
# LightEmission at least LEGENDARY_ACCENT["leBelow"] under that body's (0 when the body's is 0), at most one live; it rides the
# item and never fills the space round it. The envelope is a range now, so the effect has to show as well as stay small.
LEGENDARY_ACCENT = {"share": 0.45, "leBelow": 0.1, "live": 1.0}
LEGENDARY_COUNTERPART = {"Legendary_Crown": "Mythic_PrismHalo", "Legendary_EmberLantern": "Mythic_FlameHalo",
                         "Legendary_Phoenix": "Mythic_Starfall", "Legendary_Thunder": "Mythic_Void"}
LEGENDARY_ENVELOPE = {"Hat": {"above": (0.7, 1.05), "width": (1.15, 1.65)},
                      "Cape": {"above": (-9.0, 0.65), "out": (1.1, 1.45), "down": 1.8}}  # down: studs below the shoulders it reaches
LEGENDARY_STEP = {"height": 0.7, "width": 0.7, "live": 0.55}  # at most these shares of the mean Mythic reach and full live
LEGENDARY_FLASH = ("Fx_Spark", "Fx_Gleam", "Fx_Arc")  # OneShot flares: their rate is a flash rate


def mf_gleam(c, t, seed=0):
    """Fx_Gleam: a shine sliding over polished gold: a long thin horizontal streak with a bright core and a short upright
    spike, warm white (OneShot, 4 frames: rising, full, falling, gone). Colours painted in."""
    env = (0.55, 1.0, 0.65, 0.25)[min(3, int(round(t * 3)))]
    x, y = c.local(c.w / 2, c.h / 2)
    L = 0.47 * c.w * (0.6 + 0.4 * env)
    taper = np.clip(1 - np.abs(x) / L, 0, 1)
    glow = np.exp(-(y / (0.07 * c.w)) ** 2) * taper ** 1.2
    line = np.exp(-(y / (0.03 * c.w * c.lk)) ** 2) * taper ** 1.2
    spike = np.exp(-(x / (0.022 * c.w * c.lk)) ** 2) * np.clip(1 - np.abs(y) / (0.2 * c.w), 0, 1) ** 1.5
    core = np.exp(-(x * x + y * y) / (2 * (0.07 * c.w) ** 2))
    c.put("#FFD86A", np.clip(glow, 0, 1) * env * 0.55)
    c.put("#FFF2C0", np.clip(line * 1.3, 0, 1) * env)
    c.put("#FFF6D8", np.clip(spike, 0, 1) * env * 0.8)
    c.put("#FFFFFF", np.clip(core * 1.3, 0, 1) * env)


def mf_sky_lantern(c, t, seed=0):
    """Fx_SkyLantern: a tiny paper lantern lit from below: a rounded body, gold at the bottom where the flame is to orange at
    the top, darker rims top and bottom, a bright spot inside. Colours painted in. Sprite."""
    x, y = c.local(c.w / 2, c.h * 0.52)
    hw = 0.15 * c.w + 0.03 * c.w * np.clip(-y / (0.22 * c.h), 0, 1)  # a little wider at the top
    hh, r = 0.22 * c.h, 0.06 * c.w
    qx, qy = np.abs(x) - (hw - r), np.abs(y) - (hh - r)
    d = np.sqrt(np.maximum(qx, 0) ** 2 + np.maximum(qy, 0) ** 2) + np.minimum(np.maximum(qx, qy), 0) - r
    sv = np.clip((y + hh) / (2 * hh), 0, 1)  # 0 top .. 1 bottom
    c.put(mix("#FF8A3A", "#FFD27A", sv), cov(d))
    c.put("#B8521E", cov(d) * ((np.abs(y + hh * 0.86) < 0.035 * c.h) | (np.abs(y - hh * 0.86) < 0.03 * c.h)) * 0.9)
    c.put("#FFF6D8", np.exp(-((x / (0.07 * c.w)) ** 2 + ((y - hh * 0.45) / (0.08 * c.h)) ** 2)) * cov(d) * 0.9)


def mf_feather(c, t, seed=0):
    """Fx_Feather: a glowing phoenix feather, tip up: a curved quill, a vane from red-orange at the base to gold at the tip with
    a few barb lines and two notches. Colours painted in. Sprite."""
    sv = np.clip((0.9 - c.Y / c.h) / 0.8, 0, 1)  # 0 at the base, 1 at the tip
    bend = 0.06 * c.w * sv ** 2
    x = c.X - c.w / 2 - bend
    half = 0.15 * c.w * np.clip(np.sin(np.clip(sv, 0, 1) * math.pi) ** 0.7, 0, 1) * (1 + 0.15 * np.sign(x))
    inside = ((c.Y / c.h >= 0.08) & (c.Y / c.h <= 0.92)).astype(float)
    notch = 1 - (((np.abs(sv - 0.45) < 0.025) & (x > half * 0.4)) | ((np.abs(sv - 0.68) < 0.02) & (x < -half * 0.4))).astype(float)
    vane = cov(np.abs(x) - half) * inside * notch
    col = mix(mix("#E0501A", "#FF8A2E", np.clip(sv * 2, 0, 1)), "#FFD86A", np.clip(sv * 2 - 1, 0, 1))
    c.put(col, vane)
    barb = (np.abs(((c.Y / c.h + np.abs(x) / c.w * 0.9) * 22) % 1.0 - 0.5) < 0.1).astype(float)
    c.put("#B8401A", vane * barb * 0.35)
    c.put("#FFF0C0", cov(np.abs(x) - 0.012 * c.w * c.lk) * ((c.Y / c.h >= 0.08) & (c.Y / c.h <= 0.97)).astype(float) * 0.95)


def mf_arc(c, t, seed=5):
    """Fx_Arc: a small spark of static, a jagged arc jumping across the frame: lit, still lit with its shape shifted a touch,
    dimming, gone (OneShot, 4 frames; one flash a particle). White core, pale gold glow, a faint cool rim. Colours painted in."""
    k = min(3, int(round(t * 3)))
    env = (1.0, 0.9, 0.5, 0.15)[k]
    rng = np.random.default_rng(seed)
    base = [(0.1 + 0.8 * i / 5, 0.5 + (rng.random() - 0.5) * 0.36) for i in range(6)]
    jit = np.random.default_rng(seed + 1 + k)
    pts = [(px * c.w, (py + (jit.random() - 0.5) * 0.06) * c.h) for px, py in base]
    d = np.full(c.X.shape, 1e9)
    for (ax, ay), (bx, by) in zip(pts[:-1], pts[1:]):
        d = np.minimum(d, sd_segment(c.X, c.Y, ax, ay, bx, by))
    c.put("#BFF2FF", np.exp(-((d / (0.07 * c.w)) ** 2)) * 0.45 * env)
    c.put("#FFF27A", np.exp(-((d / (0.03 * c.w)) ** 2)) * 0.9 * env)
    c.put("#FFFFFF", cov(d - 0.01 * c.w * c.lk) * env)


def mf_glow(c, t, seed=0):
    """Fx_Glow: a plain soft round glow, brightest in the middle, clear at the edge, white (the emitter tints it): a Legendary
    accent (lantern light, the warm hem, the storm glow round the bolt). Sprite."""
    x, y = c.local(c.w / 2, c.h / 2)
    r = np.sqrt(x * x + y * y) / c.w
    c.put("#FFFFFF", np.exp(-(r / 0.2) ** 2) * 0.85 * (1 - sstep(0.4, 0.5, r)))


def mf_sheen(c, t, seed=0):
    """Fx_Sheen: a thin ring of gold light with one bright arc (laid flat round the Crown's band, RotSpeed runs the bright arc
    round it). Colours painted in. Sprite, 256 px."""
    x, y = c.local(c.w / 2, c.h / 2)
    r = np.sqrt(x * x + y * y) / c.w
    ang = np.arctan2(y, x)
    arc = 0.35 + 0.65 * np.exp(-(((ang + math.pi) % (2 * math.pi) - math.pi) / 0.7) ** 2)
    c.put("#FFC23D", np.exp(-((r - 0.46) / 0.025) ** 2) * 0.6 * arc)
    c.put("#FFF2C0", np.exp(-((r - 0.46) / 0.008) ** 2) * arc)


# key, layout, grid, frame px, soft halo, crisp ink line, what it is, recipe (as MYTHIC_PARTICLES)
LEGENDARY_PARTICLES = [
    ("Fx_Gleam", "oneshot", 2, 128, (4, 0.5), False, "a shine sliding over gold", mf_gleam),
    ("Fx_SkyLantern", "sprite", 1, 128, (6, 0.55), False, "a tiny lit paper lantern", mf_sky_lantern),
    ("Fx_Feather", "sprite", 1, 128, (5, 0.5), True, "a glowing phoenix feather", mf_feather),
    ("Fx_Arc", "oneshot", 2, 128, (5, 0.5), False, "a small spark of static", mf_arc),
    ("Fx_Glow", "sprite", 1, 128, None, False, "a plain soft glow (a Legendary accent)", mf_glow),
    ("Fx_Sheen", "sprite", 1, 256, (4, 0.4), False, "a thin ring of gold light (the Crown's accent)", mf_sheen),
]
LEGENDARY_TEX = {r[0]: r for r in LEGENDARY_PARTICLES}

# key, host, item name, kind, effect name, what the player sees, attachments, emitters (the Mythic format; "orbitIsIdea" on the
# one attachment whose loop is the effect itself)
LEGENDARY = [
    ("Legendary_Crown", "W0B_Hat_Crown", "Crown", "Hat", "Gilded Gleam",
     "A thin ring of gold light hugs the top of the band, its bright arc running round; a shine slides over the band, catching "
     "each gem in turn; gold dust drifts up off the points and fades about a stud above the crown.",
     {"Leg_Band": {"parent": "Hat", "pos": (0.0, -0.08, 0.0), "orbit": {"r": 0.86, "degs": 140, "plane": "xz"}, "orbitIsIdea": True},
      "Leg_Sheen": {"parent": "Hat", "pos": (0.0, 0.1, 0.0)}, "Leg_Points": {"parent": "Hat", "pos": (0.0, 0.5, 0.0)}}, [
        E("Fx_Sheen", 0.35, 2.85, 0, at="Leg_Sheen", dir="up", speed=(0.01, 0.01), size=[(0, 1.6), (1, 1.7)],
          alpha=[(0, 1), (0.2, 0.2), (0.8, 0.2), (1, 1)], colour="#FFFFFF", le=0.45, lock=True, orient="flat", spin=(40, 40), quiet=0.35,
          role="the band's sheen (the accent)"),
        E("Fx_Gleam", 2.5, 0.7, 0, at="Leg_Band", dir="none", speed=(0, 0), size=[(0, 0.5), (0.4, 0.8), (1, 0.55)],
          alpha=[(0, 0.2), (0.5, 0.0), (1, 1)], colour="#FFFFFF", le=0.8, inherit=0.9, zoff=0.25, fb="oneshot", quiet=1.0,
          role="the shine (the signature)"),
        E("Fx_Mote", 1.3, (1.8, 2.4), 0, at="Leg_Points", dir="up", spread=(60, 60), speed=(0.6, 0.85), drag=0.7,
          size=[(0, 0), (0.2, 0.7), (0.8, 0.55), (1, 0)], alpha=[(0, 1), (0.2, 0.0), (0.8, 0.2), (1, 1)], colour="#FFF2C0", le=0.7,
          inherit=0.9, fb="loop", fps=8, role="gold dust")]),
    ("Legendary_EmberLantern", "W1_Hat_EmberLanternCrown", "Ember Lantern Crown", "Hat", "Lantern Drift",
     "Tiny paper lanterns lift off the crown one after another, lit gold from below, and float up about a stud before they fade, "
     "over a soft pool of lantern light; the lanterns' glass winks with ember light.",
     # measured on the built model (2026-11-11): hat top 0.56 above the seat, four lanterns at the corners (+-0.81, +-0.81), their
     # glass 0.05-0.32 above the seat, ember cores at 0.17
     {"Leg_Lanterns": {"parent": "Hat", "pos": (0.0, 0.4, 0.0)}, "Leg_Glass": {"parent": "Hat", "pos": (0.0, 0.17, 0.0)},
      "Leg_Light": {"parent": "Hat", "pos": (0.0, 0.62, 0.0)}}, [
        E("Fx_Glow", 0.35, 2.85, 0, at="Leg_Light", dir="none", speed=(0, 0), size=[(0, 1.7), (0.5, 1.85), (1, 1.8)],
          alpha=[(0, 1), (0.25, 0.45), (0.75, 0.45), (1, 1)], colour="#FFB04A", le=0.35, lock=True, zoff=-0.4, quiet=0.35,
          role="lantern light (the accent)"),
        E("Fx_SkyLantern", 1.2, (2.4, 3.0), 0, at="Leg_Lanterns", dir="up", spread=(65, 65), speed=(0.45, 0.65), accel=0.06,
          drag=0.6, size=[(0, 0), (0.15, 0.8), (0.8, 0.72), (1, 0.45)], alpha=[(0, 1), (0.15, 0.0), (0.75, 0.15), (1, 1)],
          colour="#FFFFFF", le=0.6, rot=(-10, 10), spin=(-15, 15), inherit=0.8, quiet=0.3, role="sky lanterns (the signature)"),
        E("Fx_Spark", 1.2, (0.4, 0.6), 0, at="Leg_Glass", dir="up", spread=(85, 85), speed=(3.0, 3.4), drag=2.5,
          size=[(0, 0.15), (0.3, 0.45), (1, 0.1)], colour="#FFB04A", le=0.8, inherit=0.9, fb="oneshot", role="ember winks")]),
    ("Legendary_Phoenix", "W0_Cape_Phoenix", "Phoenix Cape", "Cape", "Firefeathers",
     "A small warm glow sits at the hem; glowing feathers lift off the cape's sides and lower rows and drift out behind, turning "
     "slowly as they fade, and warm sparks rise off the ember tips.",
     {"Leg_Glow": {"parent": "Row5", "pos": (0.0, -0.35, 0.15)}, "Leg_Rows": {"parent": "Row4", "pos": (0.0, -0.2, 0.12)},
      "Leg_Tips": {"parent": "Row5", "pos": (0.0, -0.45, 0.1)}}, [
        E("Fx_Glow", 0.35, 2.85, 0, at="Leg_Glow", dir="none", speed=(0, 0), size=[(0, 1.7), (0.5, 1.9), (1, 1.8)],
          alpha=[(0, 1), (0.25, 0.3), (0.75, 0.3), (1, 1)], colour="#FFC060", le=0.2, lock=True, zoff=-0.15, quiet=0.35,
          role="the hem's warm glow (the accent)"),
        E("Fx_Feather", 1.5, (2.0, 2.6), 0, at="Leg_Rows", dir="back", spread=(40, 70), speed=(1.4, 1.9), accel=-0.4, drag=1.3,
          size=[(0, 0.3), (0.15, 0.85), (0.8, 0.8), (1, 0.4)], alpha=[(0, 1), (0.12, 0.0), (0.75, 0.15), (1, 1)], colour="#FFFFFF",
          le=0.5, spin=(-70, 70), inherit=0.6, quiet=0.35, role="feathers (the signature)"),
        E("Fx_Spark", 1.5, (0.5, 0.7), 0, at="Leg_Tips", dir="up", spread=(50, 20), speed=(0.6, 1.0), drag=1.0,
          size=[(0, 0.15), (0.3, 0.45), (1, 0.1)], colour="#FFC23D", le=0.8, inherit=0.6, fb="oneshot", role="warm sparks")]),
    ("Legendary_Thunder", "W0_Cape_Thunder", "Thunder Cape", "Cape", "Static Crackle",
     "A faint storm-blue glow sits round the lightning bolt; little sparks of static crackle along the cape's edges and hem, "
     "two or three a second, and charged motes drift up off the cloud collar.",
     {"Leg_Bolt": {"parent": "Row3", "pos": (0.0, 0.0, 0.12)}, "Leg_Edges": {"parent": "Row4", "pos": (0.0, 0.0, 0.1)},
      "Leg_Collar": {"parent": "Row1", "pos": (0.0, 0.0, 0.18)}}, [
        E("Fx_Glow", 0.35, 2.85, 0, at="Leg_Bolt", dir="none", speed=(0, 0), size=[(0, 1.8), (0.5, 2.0), (1, 1.9)],
          alpha=[(0, 1), (0.25, 0.3), (0.75, 0.3), (1, 1)], colour="#9FD0FF", le=0.0, lock=True, zoff=0.05, quiet=0.35,
          role="the storm glow (the accent)"),
        E("Fx_Arc", 2.8, 0.5, 0, at="Leg_Edges", dir="down", spread=(88, 8), speed=(4.0, 5.8), drag=6.0,
          size=[(0, 0.9), (1, 1.0)], colour="#FFFFFF", le=0.8, lock=True, spin=(0, 0), zoff=0.1, fb="oneshot", quiet=1.0,
          role="static sparks (the signature)"),
        E("Fx_Mote", 1.6, (1.8, 2.2), 0, at="Leg_Collar", dir="up", spread=(70, 30), speed=(0.3, 0.5), drag=0.8,
          size=[(0, 0), (0.2, 0.42), (0.8, 0.34), (1, 0)], alpha=[(0, 1), (0.2, 0.0), (0.8, 0.2), (1, 1)], colour="#BFE8FF", le=0.6,
          inherit=0.8, fb="loop", fps=8, role="charged motes")]),
]
LEGENDARY_ROWS = {m[0]: m for m in LEGENDARY}
# A host still being modelled is checked against its recipe's target box (make_wear.py hat(): box and centre, seat frame) until
# its FBX and manifest entry exist; the checks mark that envelope provisional. Empty since W1_Hat_EmberLanternCrown was exported
# (2026-11-11 00:04); it used {"offset": [0, 0.75, 0], "size": [2.1, 1.1, 2.1], "centre": [0, 0.16, 0]} until then.
PROVISIONAL_HOSTS = {}
# The Legendary LOD: the Mythic rule and ranking (MYTHIC_RULES["chosen"]) for both tiers. Compared in check_caps_tiers with
# "wide": Legendary in full on every wearer in view in the hub and quiet on every wearer within 60 studs in a match.
LEGENDARY_RULES = {
    "chosen": {"text": "the Mythic rule for both tiers, one ranking: hub full on you and the nearest wearer, quiet on the rest in "
                       "view; match quiet on you and the nearest wearer, off beyond; off beyond 60 studs; paused for the WinFx and "
                       "the dressing room; one effect a player (Mythic over Legendary, hat over cape)",
               "hubFull": 2, "matchN": 2, "legHubAllFull": False, "legMatchAllQuiet": False},
    "wide": {"text": "Legendary full on every wearer in view in the hub and quiet on every wearer within 60 studs in a match "
                     "(Mythic keeps its rule)", "hubFull": 2, "matchN": 2, "legHubAllFull": True, "legMatchAllQuiet": True},
}


def legendary_textures(effect):
    keys = []
    for em in effect[7]:
        if em[0] not in keys:
            keys.append(em[0])
    return {"new": [k for k in keys if k in LEGENDARY_TEX], "f0": [k for k in keys if k in PARTICLE_ROWS],
            "mythic": [k for k in keys if k in MYTHIC_TEX]}


def check_legendary_rules(env=None, mythic_env=None, mythic_full=None):
    """Per Legendary effect: the Legendary glow step, no bursts, no flash over 3 a second, at most LEGENDARY_EMITTERS emitters,
    no body (no card over LEGENDARY_CARD_MAX studs), at most one client loop and only when it is the idea, one signature that
    keeps a quiet rate, the full and quiet budgets, the envelope, and the step below Mythic (shares of the mean Mythic reach
    of the same kind and of the mean Mythic full)."""
    faults, per = [], {}
    for key, host, item, kind, name, what, att, ems in LEGENDARY:
        loops = [a for a in att.values() if a.get("orbit") or a.get("sweep")]
        flashes = sum(e[1] for e in ems if e[0] in LEGENDARY_FLASH)
        for tex, rate, life, burst, look in ems:
            if tex not in LEGENDARY_TEX and tex not in PARTICLE_ROWS and tex not in MYTHIC_TEX:
                faults.append("%s: texture %s is in no roster" % (key, tex))
            if look.get("at") not in att:
                faults.append("%s: %s rides an unknown attachment %s" % (key, tex, look.get("at")))
            if look.get("le", 0) > GLOW_STEP["Legendary"] + 1e-9:
                faults.append("%s: %s LightEmission %s over the Legendary step" % (key, tex, look["le"]))
            if burst:
                faults.append("%s: %s has a burst" % (key, tex))
            big = max(v for _t, v in look["size"])
            if "accent" in look.get("role", ""):
                mb = [e for e in MYTHIC_ROWS[LEGENDARY_COUNTERPART[key]][7] if "body" in e[4].get("role", "")][0]
                mb_size, mb_le = max(v for _t, v in mb[4]["size"]), mb[4].get("le", 0.0)
                if big > LEGENDARY_ACCENT["share"] * mb_size + 1e-9:
                    faults.append("%s: the accent is %.2f studs, over %s of its Mythic body's %.2f" % (key, big, LEGENDARY_ACCENT["share"], mb_size))
                if look.get("le", 0.0) > max(0.0, mb_le - LEGENDARY_ACCENT["leBelow"]) + 1e-9:
                    faults.append("%s: the accent's LightEmission %s is not under its Mythic body's %s" % (key, look.get("le", 0.0), mb_le))
                if rate * life_max(life) > LEGENDARY_ACCENT["live"] + 1e-9:
                    faults.append("%s: the accent has %.2f live, over %s" % (key, rate * life_max(life), LEGENDARY_ACCENT["live"]))
            elif big > LEGENDARY_CARD_MAX + 1e-9:
                faults.append("%s: %s is a %.2f-stud card, a body layer (over %s)" % (key, tex, big, LEGENDARY_CARD_MAX))
            if "body" in look.get("role", ""):
                faults.append("%s: Legendary has no body layer" % key)
            row = LEGENDARY_TEX.get(tex) or MYTHIC_TEX.get(tex)
            if look.get("fb") == "loop" and row and look.get("fps", 8) / row[2] ** 2 > MAX_FLASH_HZ:
                faults.append("%s: %s pulses too fast" % (key, tex))
        accents = [e for e in ems if "accent" in e[4].get("role", "")]
        if len(accents) > 1:
            faults.append("%s: %d accents, at most one" % (key, len(accents)))
        if len(ems) - len(accents) > LEGENDARY_EMITTERS:
            faults.append("%s: %d emitters besides the accent, over %d" % (key, len(ems) - len(accents), LEGENDARY_EMITTERS))
        if flashes > MAX_FLASH_HZ + 1e-9:
            faults.append("%s: %.1f flashes a second, over %d" % (key, flashes, MAX_FLASH_HZ))
        if len(loops) > 1 or any(not a.get("orbitIsIdea") for a in loops):
            faults.append("%s: a client loop that is not the effect's idea" % key)
        sig = [e for e in ems if "signature" in e[4].get("role", "")]
        if len(sig) != 1 or not sig[0][4].get("quiet"):
            faults.append("%s: needs one signature emitter that keeps a quiet rate" % key)
        full, quiet = mythic_live(ems), mythic_live(ems, "quiet")
        if full > LEGENDARY_FULL_MAX + 1e-9:
            faults.append("%s: %s live at full, over %s" % (key, full, LEGENDARY_FULL_MAX))
        if quiet > LEGENDARY_QUIET_MAX + 1e-9:
            faults.append("%s: %s live at quiet, over %s" % (key, quiet, LEGENDARY_QUIET_MAX))
        step = {}
        if env and key in env:
            r_, lim = env[key]["reach"], LEGENDARY_ENVELOPE[kind]
            if kind == "Hat":
                pairs = (("reach above the hat's top", r_["aboveHatTop"], lim["above"]), ("reach head widths", r_["headWidths"], lim["width"]))
            else:
                pairs = (("reach above the shoulders", r_["aboveShoulders"], lim["above"]), ("reach out from the spine", r_["outFromSpine"], lim["out"]),
                         ("reach down from the shoulders", r_.get("belowShoulders", 0.0), (lim["down"], 99.0)))
            for what_, v_, (lo_, hi_) in pairs:
                if not lo_ - 1e-9 <= v_ <= hi_ + 1e-9:
                    faults.append("%s: %s %.2f, outside %s-%s" % (key, what_, v_, lo_, hi_))
            if mythic_env:
                ms = [v["reach"] for k_, v in mythic_env.items() if MYTHIC_ROWS[k_][3] == kind]
                if kind == "Hat":
                    hm = sum(m["aboveHatTop"] for m in ms) / len(ms)
                    wm = sum(m["headWidths"] for m in ms) / len(ms)
                    step = {"height": round(max(r_["aboveHatTop"], 0) / hm, 2), "width": round(r_["headWidths"] / wm, 2)}
                else:
                    hm = sum(m["aboveShoulders"] for m in ms) / len(ms)
                    wm = sum(m["outFromSpine"] for m in ms) / len(ms)
                    step = {"height": round(max(r_["aboveShoulders"], 0) / hm, 2), "width": round(r_["outFromSpine"] / wm, 2)}
        if mythic_full:
            step["live"] = round(full / mythic_full, 2)
        for k_, v_ in step.items():
            if v_ > LEGENDARY_STEP[k_] + 1e-9:
                faults.append("%s: %s share of Mythic %.2f, over %s" % (key, k_, v_, LEGENDARY_STEP[k_]))
        per[key] = {"full": full, "quiet": quiet, "lowFull": mythic_live(ems, "full", True), "lowQuiet": mythic_live(ems, "quiet", True),
                    "emitters": len(ems), "loops": len(loops), "flashesPerSecond": round(flashes, 2), "envelope": (env or {}).get(key),
                    "shareOfMythic": step}
    return {"faults": faults, "pass": not faults, "effects": per}


def check_caps_tiers(direction, leg_rule="chosen"):
    """F0's scenes with Mythic and Legendary worn together (one effect a player, ranked together). Every way of handing the 6
    players in view (hub) or the 8 in a match a Mythic or a Legendary item is tried, and the worst kept; the heaviest effect
    of each tier stands in for it. Plus an 8-player match where everyone wears a Legendary item, under the rule and with no LOD
    (everyone in full), and all-Mythic with no LOD for comparison."""
    from itertools import product
    rule, lr = MYTHIC_RULES["chosen"], LEGENDARY_RULES[leg_rule]
    base = check_caps(direction)
    per = base["effects"]

    def worst(slot, field):
        return max([v[field] for v in per.values() if v["slot"] == slot] or [0])
    M = {(t, lo): max(mythic_live(m[7], t, lo) for m in MYTHIC) for t in ("full", "quiet") for lo in (False, True)}
    L = {(t, lo): max(mythic_live(m[7], t, lo) for m in LEGENDARY) for t in ("full", "quiet") for lo in (False, True)}
    hub0, match0 = base["scenes"]["hub"], base["scenes"]["match"]
    prev, prev_low = worst("KillFx", "live") + worst("WinFx", "live"), worst("KillFx", "low") + worst("WinFx", "low")
    trail_low = worst("DropTrail", "low")
    l_fight = MATCH_KILLS_AT_ONCE * worst("KillFx", "low") + MATCH_TRAILS * trail_low
    l_win = KILLS_WITH_WIN * worst("KillFx", "low") + worst("WinFx", "low") + MATCH_TRAILS * trail_low

    def hub_tier(tier_, rank):
        if tier_ == "L" and lr["legHubAllFull"]:
            return "full"
        return "full" if rank < rule["hubFull"] else "quiet"

    def match_tier(tier_, rank):
        if tier_ == "L" and lr["legMatchAllQuiet"]:
            return "quiet"
        return "quiet" if rank < rule["matchN"] else None

    def add(tier_, t_, low):
        if t_ is None:
            return 0.0
        return (M if tier_ == "M" else L)[(t_, low)]
    hub = {lo: max(sum(add(a, hub_tier(a, r), lo) for r, a in enumerate(asg)) for asg in product("ML", repeat=HUB_AURAS)) for lo in (False, True)}
    match = {lo: max(sum(add(a, match_tier(a, r), lo) for r, a in enumerate(asg)) for asg in product("ML", repeat=MATCH_TRAILS)) for lo in (False, True)}
    room = max(M[("full", False)], L[("full", False)])
    room_low = max(M[("full", True)], L[("full", True)])
    aura_full, aura_low = worst("Aura", "live"), worst("Aura", "low")
    trail = worst("DropTrail", "live")

    def scene(live_, cap, low, sum_):
        return {"live": round(live_, 2), "cap": cap, "lowEnd": round(low, 2), "lowEndCap": cap * LOW_END_FACTOR, "sum": sum_,
                "pass": live_ <= cap + 1e-9 and low <= cap * LOW_END_FACTOR + 1e-9}
    scenes = {
        "hubFloor": scene(hub0["live"] - prev + hub[False], HUB_LIVE_MAX, hub0["lowEnd"] - prev_low + hub[True],
                          "F0 hub %s - previews %s + the worst mix of Mythic and Legendary %s" % (hub0["live"], prev, round(hub[False], 2))),
        "dressingRoom": scene(aura_full + trail + prev + room, HUB_LIVE_MAX, aura_low + trail_low + prev_low + room_low,
                              "aura %s + trail %s + previews %s + your effect %s" % (aura_full, trail, prev, room)),
        "matchFight": scene(match0["fight"] + match[False], MATCH_LIVE_MAX, l_fight + match[True],
                            "F0 fight %s + the worst mix %s" % (match0["fight"], round(match[False], 2))),
        "matchWin": scene(match0["win"], MATCH_LIVE_MAX, l_win, "F0 win %s, every effect paused" % match0["win"]),
    }
    allleg = {"rule": round(match0["fight"] + sum(add("L", match_tier("L", r), False) for r in range(MATCH_TRAILS)), 2),
              "ruleEffects": round(sum(add("L", match_tier("L", r), False) for r in range(MATCH_TRAILS)), 2),
              "noLod": round(match0["fight"] + MATCH_TRAILS * L[("full", False)], 2), "noLodEffects": round(MATCH_TRAILS * L[("full", False)], 2),
              "allMythicNoLod": round(match0["fight"] + MATCH_TRAILS * M[("full", False)], 2), "cap": MATCH_LIVE_MAX,
              "f0Fight": match0["fight"]}
    return {"direction": direction, "legendaryRule": leg_rule, "ruleText": lr["text"],
            "worst": {"mythic": {"%s%s" % (k[0], "Low" if k[1] else ""): v for k, v in M.items()},
                      "legendary": {"%s%s" % (k[0], "Low" if k[1] else ""): v for k, v in L.items()}},
            "scenes": scenes, "pass": all(s_["pass"] for s_ in scenes.values()), "eightPlayersAllLegendary": allleg}


def legendary_main(opts):
    """--legendary all|<keys>: the Legendary textures (both looks) under art/kit/fx/legendary/, legendary-manifest.json and
    legendary-checks.json. Reads, never writes, F0's and the Mythic files, and proves both unchanged. Frozen (approved 2026-11-11):
    reruns go to --out <folder> only."""
    out = opts.get("out", LEGENDARY_OUT)
    guard_frozen("legendary", out, LEGENDARY_OUT)
    only = [s_ for s_ in opts.get("legendary", "all").split(",") if s_ and s_ != "all"]
    styles = ["crisp", "soft"] if opts.get("style", "both") == "both" else [opts["style"]]
    rows, items, gpu = [], [], {s_: 0 for s_ in styles}
    for style in styles:
        os.makedirs(os.path.join(out, style, "flipbooks"), exist_ok=True)
        for r in LEGENDARY_PARTICLES:
            if only and r[0] not in only:
                continue
            img, lay = build_mythic_particle(r, style)
            path = os.path.join(out, style, "flipbooks", r[0] + ".png")
            pix, fsha = save_rgba(img, path)
            h, w = img.shape[:2]
            gpu[style] += w * h * 4
            items.append(("%s %s" % (style, r[0]), img, "flipbook" if r[2] > 1 else "sprite", r[2]))
            rows.append({"key": r[0], "style": style, "direction": STYLES[style]["direction"], "kind": "flipbook",
                         "file": os.path.relpath(path, OUT_ROOT).replace("\\", "/"), "size": [int(w), int(h)], "bytes": os.path.getsize(path),
                         "gpuBytes": w * h * 4, "pixelSha1": pix, "fileSha1": fsha, "alphaCover": round(float(img[..., 3].mean()), 4),
                         "layout": lay, "frames": r[2] * r[2], "mode": r[1], "what": r[6]})
    # F0 and Mythic untouched: their files on disk match their manifests, and their checks recomputed now equal the files
    changed = []
    for man_path in (os.path.join(OUT_ROOT, "fx-manifest.json"), os.path.join(MYTHIC_OUT, "mythic-manifest.json")):
        for t in json.load(open(man_path, encoding="utf-8"))["textures"]:
            p_ = os.path.join(OUT_ROOT, t["file"])
            if not os.path.exists(p_) or hashlib.sha1(open(p_, "rb").read()).hexdigest() != t["fileSha1"]:
                changed.append(t["file"])
    f0_caps = {d: check_caps(d)["pass"] for d in ("A", "B")}
    f0_rules = check_rules()["pass"]
    mhosts = json.load(open(os.path.join(MYTHIC_OUT, "hosts", "hosts-manifest.json"), encoding="utf-8"))["hosts"]
    mcontent = content_fractions(sorted({em[0] for m in MYTHIC for em in m[7]}))
    menv = {m[0]: mythic_envelope(m, mcontent, mhosts[m[1]]["piece"]) for m in MYTHIC if m[1] in mhosts}
    mrules = check_mythic_rules(menv)
    mcaps = {rk: {d: check_caps_mythic(d, rk) for d in ("A", "B")} for rk in MYTHIC_RULES}
    mfile = json.load(open(os.path.join(MYTHIC_OUT, "mythic-checks.json"), encoding="utf-8"))
    norm = lambda x: json.loads(json.dumps(x))  # noqa: E731
    mythic_same = {"ruleEffects": norm(mrules["effects"]) == mfile["rules"]["effects"], "caps": norm(mcaps) == mfile["caps"],
                   "envelopes": norm(menv) == mfile["envelope"]["effects"], "rulesPass": mrules["pass"]}
    # the Legendary checks
    lhosts = json.load(open(os.path.join(LEGENDARY_OUT, "hosts", "hosts-manifest.json"), encoding="utf-8"))["hosts"]
    extra = {r[0]: (os.path.join(out, "soft", "flipbooks", r[0] + ".png"), r[2]) for r in LEGENDARY_PARTICLES}
    lcontent = content_fractions(sorted({em[0] for m in LEGENDARY for em in m[7]}), None, extra)
    lenv = {m[0]: mythic_envelope(m, lcontent, lhosts[m[1]]["piece"] if m[1] in lhosts else PROVISIONAL_HOSTS[m[1]], extra=True)
            for m in LEGENDARY if m[1] in lhosts or m[1] in PROVISIONAL_HOSTS}
    for m in LEGENDARY:
        if m[1] not in lhosts and m[0] in lenv:
            lenv[m[0]]["provisional"] = "recipe target box, the model is not built yet"
    mean_mfull = sum(mythic_live(m[7]) for m in MYTHIC) / len(MYTHIC)
    lrules = check_legendary_rules(lenv, menv, mean_mfull)
    caps = {lk: {d: check_caps_tiers(d, lk) for d in ("A", "B")} for lk in LEGENDARY_RULES}
    pending = [m[0] for m in LEGENDARY if m[1] not in lhosts]
    tex_mem = {}
    for m in LEGENDARY:
        use = legendary_textures(m)
        tex_mem[m[0]] = {"new": use["new"], "reusedF0": use["f0"],
                         "newGpuBytes": sum(rr["gpuBytes"] for rr in rows if rr["key"] in use["new"] and rr["style"] == styles[0])}
    checks = {"f0": {"capsA": f0_caps["A"], "capsB": f0_caps["B"], "rules": f0_rules},
              "untouched": {"texturesChanged": changed, "mythic": mythic_same},
              "rules": lrules, "caps": caps, "pendingHosts": pending, "textureMemory": tex_mem,
              "envelope": {"limits": LEGENDARY_ENVELOPE, "step": LEGENDARY_STEP, "accent": LEGENDARY_ACCENT, "content": lcontent, "effects": lenv,
                           "mythicMeanFull": round(mean_mfull, 2)},
              "textureBytes": {s_: {"gpuUncompressed": gpu[s_], "files": sum(r["bytes"] for r in rows if r["style"] == s_)} for s_ in styles},
              "assumes": {"fullMax": LEGENDARY_FULL_MAX, "quietMax": LEGENDARY_QUIET_MAX, "emitters": LEGENDARY_EMITTERS,
                          "cardMax": LEGENDARY_CARD_MAX, "rule": "chosen"}}
    ok_m = all(mythic_same.values())
    checks["summary"] = {"f0AndMythicTextures": "UNCHANGED" if not changed else "CHANGED", "mythicChecks": "UNCHANGED" if ok_m else "CHANGED",
                         "f0CapsA": "PASS" if f0_caps["A"] else "FAIL", "f0CapsB": "PASS" if f0_caps["B"] else "FAIL",
                         "f0Rules": "PASS" if f0_rules else "FAIL", "legendaryRules": "PASS" if lrules["pass"] else "FAIL",
                         "capsA": "PASS" if caps["chosen"]["A"]["pass"] else "FAIL", "capsB": "PASS" if caps["chosen"]["B"]["pass"] else "FAIL",
                         "wideA": "PASS" if caps["wide"]["A"]["pass"] else "FAIL", "wideB": "PASS" if caps["wide"]["B"]["pass"] else "FAIL"}
    effects = []
    for key, host, item, kind, name, what, att, ems in LEGENDARY:
        effects.append({"key": key, "host": host, "item": item, "kind": kind, "name": name, "what": what, "attachments": att,
                        "live": lrules["effects"][key], "textures": tex_mem[key], "pending": key in pending,
                        "emitters": [dict(roblox_props(t, r, l, b, lk), role=lk.get("role", ""), attachment=lk.get("at")) for t, r, l, b, lk in ems]})
    with open(os.path.join(out, "legendary-manifest.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump({"version": 1, "textures": rows, "effects": effects, "rules": LEGENDARY_RULES, "rule": "chosen"}, f, indent=1)
    with open(os.path.join(out, "legendary-checks.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(checks, f, indent=1)
    if items and not only:
        contact(items, os.path.join(out, "legendary-contact.png"))
    print("LEGENDARY", len(rows), "textures;", checks["summary"], "pending", pending, flush=True)
    for lk in LEGENDARY_RULES:
        for d in ("A", "B"):
            x = caps[lk][d]
            print("  %s %s:" % (lk, d), {k: (v["live"], v["lowEnd"], "PASS" if v["pass"] else "FAIL") for k, v in x["scenes"].items()},
                  "8 x Legendary:", x["eightPlayersAllLegendary"], flush=True)
    for k_, v_ in lrules["effects"].items():
        print("  %s: full %s quiet %s envelope %s share %s" % (k_, v_["full"], v_["quiet"], (v_["envelope"] or {}).get("reach"), v_["shareOfMythic"]), flush=True)
    for fault in lrules["faults"]:
        print("  rule:", fault, flush=True)
    if changed or not ok_m:
        print("  CHANGED:", changed, mythic_same, flush=True)
    frozen_ok = compare_frozen("legendary", out, "legendary-manifest.json", "legendary-checks.json") if not only else None
    if frozen_ok is False or check_frozen("mythic").get("mythic"):
        raise SystemExit(2)
    if not (lrules["pass"] and not changed and ok_m and all(f0_caps.values()) and f0_rules and caps["chosen"]["A"]["pass"] and caps["chosen"]["B"]["pass"]):
        raise SystemExit(2)


# ─── The F0 mix (Slice 11): Aiden's picks evaluated as one set ───────────────────────────────────────────────────────
#
# Slice 11 decision 10 (reports/v1/roblox-architect-slice11-vfx.md; Theme.Fx.Cos.Quotas): a fixed quota of effects per scene, so
# each cap holds whatever the crowd (12-player modes, an unbounded hub, team wins with several winners). Each quota counts the
# worst row of its slot in the mix; an item slot counts the heavier of the Mythic and Legendary tiers' worst effect (one shared
# ranking, one effect a player). Room: your own aura, trail stream, item effect (full) and the KillFx and WinFx previews, plus the
# dressing room's sparkle budget (Theme.Wardrobe.Budgets.RoomParticles), the town being off while it is open. At the win the item
# effects and the trail streams pause; the 2 KillFx still live and the WinFx stay. Low-end: each slot's low row, item effects
# at half (MYTHIC_LOW_END), the sparkle at half; caps as F0 (120 / 80, half on low-end).
SLICE11_QUOTAS = {
    "Hub": {"Aura": 6, "Stream": 6, "ItemFull": 2, "ItemQuiet": 4, "KillFx": 0, "WinFx": 0},
    "Match": {"Aura": 0, "Stream": 8, "ItemFull": 0, "ItemQuiet": 2, "KillFx": 2, "WinFx": 1},
    "Room": {"Aura": 1, "Stream": 1, "ItemFull": 1, "ItemQuiet": 0, "KillFx": 1, "WinFx": 1, "Sparkle": 24},
}
QUOTA_CONTROL = {"scene": "Hub", "kind": "Aura", "n": 12}  # C134 Caps' control (CosFx._SetQuota("Hub", "Aura", 12)): must fail


def check_quotas(direction, quotas=None):
    """Slice 11's scene sums (CosFx.SceneSum, C134 Caps) for a direction or a mix under the fixed quotas, plus the win with the
    streams left on (why they pause) and C134's control, the hub with 12 auras, which must fail its cap."""
    q = quotas or SLICE11_QUOTAS
    per = check_caps(direction)["effects"]

    def worst(slot, field):
        return max([v[field] for v in per.values() if v["slot"] == slot] or [0])
    items = [m[7] for m in MYTHIC] + [m[7] for m in LEGENDARY]
    unit = {"Aura": [worst("Aura", "live"), worst("Aura", "low")],
            "Stream": [worst("DropTrail", "live"), worst("DropTrail", "low")],
            "ItemFull": [max(mythic_live(e) for e in items), max(mythic_live(e, "full", True) for e in items)],
            "ItemQuiet": [max(mythic_live(e, "quiet") for e in items), max(mythic_live(e, "quiet", True) for e in items)],
            "KillFx": [worst("KillFx", "live"), worst("KillFx", "low")],
            "WinFx": [worst("WinFx", "live"), worst("WinFx", "low")],
            "Sparkle": [1.0, LOW_END_FACTOR]}

    def scene(counts, cap, kinds, gating=True):
        n = {k: counts[k] for k in kinds if counts.get(k)}
        live_ = sum(c * unit[k][0] for k, c in n.items())
        low = sum(c * unit[k][1] for k, c in n.items())
        return {"counts": n, "live": round(live_, 2), "cap": cap, "lowEnd": round(low, 2), "lowEndCap": cap * LOW_END_FACTOR,
                "gating": gating, "sum": " + ".join("%d %s x %s" % (c, k, unit[k][0]) for k, c in n.items()),
                "lowSum": " + ".join("%d %s x %s" % (c, k, unit[k][1]) for k, c in n.items()),
                "pass": live_ <= cap + 1e-9 and low <= cap * LOW_END_FACTOR + 1e-9}
    town = ("Aura", "Stream", "ItemFull", "ItemQuiet", "KillFx", "WinFx")
    scenes = {"Hub": scene(q["Hub"], HUB_LIVE_MAX, town),
              "Room": scene(q["Room"], HUB_LIVE_MAX, town + ("Sparkle",)),
              "RoomWithoutSparkle": scene(q["Room"], HUB_LIVE_MAX, town, False),
              "MatchFight": scene(q["Match"], MATCH_LIVE_MAX, ("Aura", "Stream", "ItemFull", "ItemQuiet", "KillFx")),
              "MatchWin": scene(q["Match"], MATCH_LIVE_MAX, ("KillFx", "WinFx")),
              "MatchWinWithStreams": scene(q["Match"], MATCH_LIVE_MAX, ("Stream", "KillFx", "WinFx"), False)}
    cq = dict(q[QUOTA_CONTROL["scene"]], **{QUOTA_CONTROL["kind"]: QUOTA_CONTROL["n"]})
    control = dict(scene(cq, HUB_LIVE_MAX, town, False), quota=dict(QUOTA_CONTROL))
    control["failedAsExpected"] = not control["pass"]
    return {"quotas": q, "unit": unit, "scenes": scenes, "control": control,
            "pass": all(s_["pass"] for s_ in scenes.values() if s_["gating"]) and control["failedAsExpected"]}


def mix_textures(direction, f0_rows, style):
    """The textures a mix draws in one look: the 10 trail ribbons, every texture of the chosen rows, Win_Beam's beam and the F0
    books the Mythic and Legendary effects reuse; the F0 textures it leaves out; and the texture memory per family and per scene
    (uncompressed RGBA8, 1 MB = 2^20 bytes, mipmaps a third more, BC3 about a quarter of that). Hub: ribbons, the trail stream,
    auras and item effects; match: ribbons, stream, KillFx, WinFx and item effects (no aura); room: everything."""
    uses = {}

    def add(key, slot):
        uses.setdefault(key, set()).add(slot)
    for r in TRAILS:
        add(r[0], "DropTrail")
    for e in effects_for(direction):
        for em in e[8]:
            add(em[0], "Stream" if e[1] == "DropTrail" else e[1])
        if e[0] in BEAM_USES:
            add(BEAM_USES[e[0]]["texture"], e[1])
    for m in MYTHIC:
        for k in mythic_textures(m)["f0"]:
            add(k, "ItemFx")
    for m in LEGENDARY:
        for k in legendary_textures(m)["f0"]:
            add(k, "ItemFx")
    own = [t for t in f0_rows if t["style"] == style]
    used = [{"key": t["key"], "kind": t["kind"], "file": t["file"], "size": t["size"], "fileSha1": t["fileSha1"],
             "gpuBytes": t["gpuBytes"], "slots": sorted(uses[t["key"]])} for t in own if t["key"] in uses]
    tiers = {}
    for name, path in (("mythic", os.path.join(MYTHIC_OUT, "mythic-manifest.json")), ("legendary", os.path.join(LEGENDARY_OUT, "legendary-manifest.json"))):
        tiers[name] = [{"key": t["key"], "file": t["file"], "fileSha1": t["fileSha1"], "gpuBytes": t["gpuBytes"]}
                       for t in json.load(open(path, encoding="utf-8"))["textures"] if t["style"] == style]

    def fam(rows_):
        b = sum(t["gpuBytes"] for t in rows_)
        return {"files": len(rows_), "bytes": b, "mb": round(b / 2 ** 20, 4)}

    def load(slots):
        f0 = [t for t in used if set(t["slots"]) & slots]
        b = sum(t["gpuBytes"] for t in f0) + sum(t["gpuBytes"] for v in tiers.values() for t in v)
        return {"f0": [t["key"] for t in f0], "tiers": sorted(tiers), "bytes": b, "mb": round(b / 2 ** 20, 4),
                "mbWithMips": round(b * 4 / 3 / 2 ** 20, 4), "mbCompressed": round(b / 3 / 2 ** 20, 4)}
    families = {"f0Trails": fam([t for t in used if t["kind"] == "trail"]),
                "f0Books512": fam([t for t in used if t["kind"] == "flipbook" and t["size"][0] == 512]),
                "f0Sprites128": fam([t for t in used if t["kind"] == "flipbook" and t["size"][0] == 128]),
                "f0Beams": fam([t for t in used if t["kind"] == "beam"]),
                "mythic": fam(tiers["mythic"]), "legendary": fam(tiers["legendary"]),
                "all": fam(used + tiers["mythic"] + tiers["legendary"])}
    every = {"DropTrail", "Stream", "KillFx", "Aura", "WinFx", "ItemFx"}
    return {"style": style, "used": used, "count": len(used), "unused": [t["key"] for t in own if t["key"] not in uses],
            "missing": sorted(k for k in uses if k not in {t["key"] for t in own}), "families": families,
            "scenes": {"hub": load({"DropTrail", "Stream", "Aura", "ItemFx"}), "match": load(every - {"Aura"}), "room": load(every)}}


def caps_mix(mix, f0_rows, seams):
    """fx-checks.json "capsMix": the F0 checks on a mix (F0_MIX, Aiden's picks): check_caps, check_caps_mythic and
    check_caps_tiers (the chosen rules) on the chosen rows, Slice 11's quotas, check_rules on the chosen rows, the look's seam
    rows and the textures the mix uses."""
    look = LOOK_STYLE[mix["Look"]]
    sel = effects_for(mix)
    f0c, myc, tic = check_caps(mix), check_caps_mythic(mix, MYTHIC_RULE), check_caps_tiers(mix, "chosen")
    quo, rul = check_quotas(mix), check_rules(sel)
    srows = {k: v for k, v in seams.items() if k.startswith(look + "/")}
    seam = {"rows": srows, "rollMax": SEAM_ROLL_MAX, "pass": bool(srows) and all(v["roll"] <= SEAM_ROLL_MAX for v in srows.values())}
    tex = mix_textures(mix, f0_rows, look)
    rows = {"DropTrail": {"ribbons": [r[0] for r in TRAILS], "particles": [e[0] for e in sel if e[1] == "DropTrail"]}}
    for s_ in ("KillFx", "Aura", "WinFx"):
        rows[s_] = [e[0] for e in sel if e[1] == s_]
    rows["beams"] = [e[0] for e in sel if e[0] in BEAM_USES]
    p = lambda ok: "PASS" if ok else "FAIL"  # noqa: E731
    summary = {"f0Caps": p(f0c["pass"]), "mythicCaps": p(myc["pass"]), "tiersCaps": p(tic["pass"]), "quotas": p(quo["pass"]),
               "quotaControl": "FAILED AS EXPECTED" if quo["control"]["failedAsExpected"] else "DID NOT FAIL", "rules": p(rul["pass"]),
               "seam": p(seam["pass"]), "textures": p(not tex["missing"])}
    ok = (f0c["pass"] and myc["pass"] and tic["pass"] and quo["pass"] and rul["pass"] and seam["pass"] and not tex["missing"])
    return {"mix": mix, "look": look, "rows": rows, "f0": f0c, "mythic": myc, "tiers": tic, "quotas": quo, "rules": rul, "seam": seam,
            "textures": tex, "summary": summary, "pass": ok}


def print_mix(cm):
    f0s, my, ti, qu = cm["f0"]["scenes"], cm["mythic"]["scenes"], cm["tiers"]["scenes"], cm["quotas"]["scenes"]
    print("MIX %s (look %s):" % ({k: v for k, v in cm["mix"].items()}, cm["look"]), cm["summary"], flush=True)
    print("  f0 check_caps: hub %s / %s; match %s / %s (fight %s, win %s)" % (
        f0s["hub"]["live"], f0s["hub"]["lowEnd"], f0s["match"]["live"], f0s["match"]["lowEnd"], f0s["match"]["fight"], f0s["match"]["win"]), flush=True)
    for name, sc in (("check_caps_mythic", my), ("check_caps_tiers", ti)):
        print("  %s:" % name, {k: (v["live"], v["lowEnd"], "info" if v.get("gating") is False else "gate", "PASS" if v["pass"] else "FAIL")
                               for k, v in sc.items()}, flush=True)
    print("  quotas:", {k: (v["live"], v["lowEnd"], "gate" if v["gating"] else "info", "PASS" if v["pass"] else "FAIL") for k, v in qu.items()},
          "control:", (cm["quotas"]["control"]["live"], "FAILED AS EXPECTED" if cm["quotas"]["control"]["failedAsExpected"] else "DID NOT FAIL"), flush=True)
    print("  rules:", "PASS" if cm["rules"]["pass"] else cm["rules"]["faults"], "| seam: %d %s rows, %s" % (
        len(cm["seam"]["rows"]), cm["look"], "PASS" if cm["seam"]["pass"] else "FAIL"), flush=True)
    tx = cm["textures"]
    print("  textures: %d used, unused %s, missing %s; MB hub %s room %s match %s" % (
        tx["count"], tx["unused"], tx["missing"], tx["scenes"]["hub"]["mb"], tx["scenes"]["room"]["mb"], tx["scenes"]["match"]["mb"]), flush=True)


def mix_main(mix):
    """--mix without --out: capsMix written into art/kit/fx/fx-checks.json from the files already there. Nothing is painted:
    every texture must still match fx-manifest.json and the file's F0 caps and rules must equal a recomputation (exit 2 if not).
    Refused once the F0 tier is frozen (guard_frozen in main, exit 3)."""
    man = json.load(open(os.path.join(OUT_ROOT, "fx-manifest.json"), encoding="utf-8"))
    path = os.path.join(OUT_ROOT, "fx-checks.json")
    old = json.load(open(path, encoding="utf-8"))
    changed = [t["file"] for t in man["textures"] if not os.path.exists(os.path.join(OUT_ROOT, t["file"]))
               or hashlib.sha1(open(os.path.join(OUT_ROOT, t["file"]), "rb").read()).hexdigest() != t["fileSha1"]]
    norm = lambda x: json.loads(json.dumps(x))  # noqa: E731
    stale = [k for k, v in (("capsA", norm(check_caps("A")) == old["caps"]["A"]), ("capsB", norm(check_caps("B")) == old["caps"]["B"]),
                            ("rules", norm(check_rules()) == old["rules"])) if not v]
    if changed or stale:
        print("MIX: art/kit/fx does not match its manifest and checks (textures changed %s, checks stale %s); nothing written" % (changed, stale), flush=True)
        raise SystemExit(2)
    cm = caps_mix(mix, man["textures"], old["seam"]["rows"])
    checks = {k: v for k, v in old.items() if k not in ("capsMix", "summary")}
    checks["capsMix"] = cm
    checks["summary"] = {k: v for k, v in old["summary"].items() if k != "capsMix"}
    checks["summary"]["capsMix"] = "PASS" if cm["pass"] else "FAIL"
    refuse_pinned(path)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        json.dump(checks, f, indent=1)
    print_mix(cm)
    print("MIX written: %s capsMix" % path, flush=True)
    if not cm["pass"]:
        raise SystemExit(2)


def main():
    a = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    opts = dict(zip([x.lstrip("-") for x in a[0::2]], a[1::2]))
    if "mythic" in opts:
        return mythic_main(opts)
    if "legendary" in opts:
        return legendary_main(opts)
    if "frozen" in opts:
        return frozen_main()
    if "f2" in opts:
        return f2_main(opts)
    mix = parse_mix(opts["mix"]) if "mix" in opts else dict(F0_MIX)
    out = opts.get("out", OUT_ROOT)
    guard_frozen("f0", out, OUT_ROOT)  # approved 2026-11-15: the F0 files are never rewritten in place
    if "mix" in opts and os.path.normcase(os.path.abspath(out)) == os.path.normcase(os.path.abspath(OUT_ROOT)):
        return mix_main(mix)
    only = [s for s in opts.get("only", "").split(",") if s]
    styles = ["crisp", "soft"] if opts.get("style", "both") == "both" else [opts["style"]]
    rows, seams, items = [], {}, []
    gpu = {s: 0 for s in styles}
    for style in styles:
        for sub in ("trails", "flipbooks", "beams"):
            os.makedirs(os.path.join(out, style, sub), exist_ok=True)
        jobs = [("trail", r[0], r) for r in TRAILS] + [("flipbook", r[0], r) for r in PARTICLES] + [("beam", r[0], r) for r in BEAMS]
        for kind, key, r in jobs:
            if only and key not in only:
                continue
            if kind == "trail":
                img = build_trail(r[12], (r[4], r[5]), style, key=key)
                path = os.path.join(out, style, "trails", key + ".png")
                seams["%s/%s" % (style, key)] = {"roll": seam_roll(r[12], (r[4], r[5]), style, img, key), "ratio": seam_ratio(img, 1)}
                n, extra = None, {"mode": r[6], "studs": r[7], "lifetime": r[8], "lightEmission": r[9], "rarity": r[2], "colours": [r[4], r[5]]}
            elif kind == "beam":
                img = build_trail(r[5], (r[1], r[2]), style)
                path = os.path.join(out, style, "beams", key + ".png")
                seams["%s/%s" % (style, key)] = {"roll": seam_roll(r[5], (r[1], r[2]), style, img), "ratio": seam_ratio(img, 1)}
                n, extra = None, {"mode": r[3], "studs": r[4]}
            else:
                img, n, lay = build_particle(r, style)
                path = os.path.join(out, style, "flipbooks", key + ".png")
                extra = {"layout": lay, "frames": n * n, "what": r[4]}
            pix, fsha = save_rgba(img, path)
            h, w = img.shape[:2]
            gpu[style] += w * h * 4
            items.append(("%s %s" % (style, key), img, "trail" if kind != "flipbook" else "flipbook", n))
            row = {"key": key, "style": style, "direction": STYLES[style]["direction"], "kind": kind,
                   "file": os.path.relpath(path, out).replace("\\", "/"), "size": [int(w), int(h)], "bytes": os.path.getsize(path),
                   "gpuBytes": w * h * 4, "pixelSha1": pix, "fileSha1": fsha, "alphaCover": round(float(img[..., 3].mean()), 4)}
            row.update(extra)
            rows.append(row)
    caps = {d: check_caps(d) for d in ("A", "B")}
    rules = check_rules()
    checks = {"seam": {"rows": seams, "rollMax": SEAM_ROLL_MAX, "ratioReported": SEAM_MAX,
                       "pass": all(v["roll"] <= SEAM_ROLL_MAX for v in seams.values())}, "caps": caps, "rules": rules,
              "textureBytes": {s: {"gpuUncompressed": gpu[s], "files": sum(r["bytes"] for r in rows if r["style"] == s)} for s in styles}}
    if not only and LOOK_STYLE[mix["Look"]] in styles:  # the picked mix (F0_MIX, or --mix): its checks beside A's and B's
        checks["capsMix"] = caps_mix(mix, rows, seams)
    checks["summary"] = {"seam": "PASS" if checks["seam"]["pass"] else "FAIL", "capsA": "PASS" if caps["A"]["pass"] else "FAIL",
                         "capsB": "PASS" if caps["B"]["pass"] else "FAIL", "rules": "PASS" if rules["pass"] else "FAIL"}
    if "capsMix" in checks:
        checks["summary"]["capsMix"] = "PASS" if checks["capsMix"]["pass"] else "FAIL"
    trail_rows = [{"key": k, "name": n, "rarity": ra, "crates": cr, "color": c1, "color2": c2, "mode": m, "textureLength": st, "lifetime": li,
                   "lightEmission": le, "status": s, "set": se} for k, n, ra, cr, c1, c2, m, st, li, le, s, se, _fn in TRAILS]
    for name in ("fx-manifest.json", "fx-checks.json"):
        refuse_pinned(os.path.join(out, name))
    with open(os.path.join(out, "fx-manifest.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump({"version": 2, "textures": rows, "trails": trail_rows, "beams": BEAM_USES,
                   "effects": [{"key": k, "slot": s, "name": n, "rarity": ra, "crates": cr, "set": se, "scenes": list(sc), "directions": d,
                                "live": live(em), "quiet": live(em, "quiet"), "low": live(em, "low"),
                                "emitters": [{"texture": t, "rate": r, "lifetime": l, "burst": b, **lk} for t, r, l, b, lk in em]}
                               for k, s, n, ra, cr, se, sc, d, em in EFFECTS]}, f, indent=1)
    with open(os.path.join(out, "fx-checks.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(checks, f, indent=1)
    if not only:
        contact(items, os.path.join(out, "fx-contact.png"))
    print("FX", len(rows), "textures;", checks["summary"], "; live", {d: {k: (v["live"], v["lowEnd"]) for k, v in caps[d]["scenes"].items()}
                                                                       for d in caps}, flush=True)
    for fault in rules["faults"]:
        print("  rule:", fault, flush=True)
    bad = {k: v for k, v in seams.items() if v["roll"] > SEAM_ROLL_MAX}
    if bad:
        print("  seams over:", bad, flush=True)
    if "capsMix" in checks:
        print_mix(checks["capsMix"])
    # a full rerun of the frozen pick into --out must equal the frozen F0 manifest and checks (an exploration of another mix
    # or a partial run is not compared)
    frozen_ok = compare_frozen("f0", out, "fx-manifest.json", "fx-checks.json") if (not only and len(styles) == 2 and mix == F0_MIX) else None
    if frozen_ok is False:
        raise SystemExit(2)
    if any(v != "PASS" for v in checks["summary"].values()):
        raise SystemExit(2)


# ─── F2: the Slice 11 F review redos (Aiden, 2026-11-18) ───────────────────────────────────────────────────────────
#
# Aiden marked the F review page (F2_REVIEW["page"], 2026-11-18): 14 effects Good, 15 Redo, with his notes (F2_REVIEW). This
# section redoes what the textures and emitters carry; the auras' "Fix placement" is CosmeticFx's feet frame
# (R2-S11-AURAFEET, luau-scripter), not a texture change. It never writes a frozen tier: -- --f2 [--out <folder>] writes only
# art/kit/fx/f2/ (new soft textures, f2-manifest.json with the redone rows, f2-checks.json, f2-contact.png) and proves every
# frozen file unchanged. tools/kit/make_fx_filing.py --f2 puts the redone rows in place of their frozen rows by key.
#   trails     Soap Bubbles, Snow Flurry and Blossom: a repainted ribbon (round 1's white wake made the three read as one
#              line: the motif is now bigger, outlined and tinted) and a client stream of their own motif on Stream, like
#              Void's; Storm: a stream of small bolts and sparks along the streak. Each stream is at most Void's 3 live and
#              off on low-end (decision 18), so the ribbon alone still carries the motif there.
#   Starburst  its own shape and colour: a star flare, shooting stars and a dome of lilac stars over a spinning star ring, not
#              Pumpkin Pop's gold fountain of sparks; the same 18 live (10 low-end).
#   Mythic     Ember Spiral: flame licks ride the orbit with bigger, warmer embers, and the plume reads by day. Meteor Shower's
#              band and Starwell's well are near-opaque so they read on the bright town; Starwell's core becomes a ring of
#              stars round the well. Each stays within the frozen worst item row (12.87 full, 4.12 quiet).
#   Legendary  Gilded Gleam and Lantern Drift trade additive light (it vanishes on the pale town) for colour: gold glints and
#              gold leaf; solid paper lanterns. Same budgets, inside the Legendary rules (6 / 2 live, cards 1 stud, accents).
# The daylight rule behind every redo (F review R5): LightEmission adds light to what is behind the particle, so on the bright
# town and sky it disappears; opacity, saturated colour and a dark edge are what read by day. The redos lower LightEmission where
# the effect must read in the town and raise opacity, inside the frozen glow steps and the Legendary accent rule.
# Budget-neutral by construction: no redone row is heavier than its slot's frozen worst row (KillFx 18 / 10, stream 3 / 0, item
# 12.87 / 4.12), so CosFx.SceneSum and the Slice 11 quotas read the same numbers; the new costs of Aiden's two crowd decisions
# (Mythic full in matches; every player in range in the town) are in f2-checks.json "scenarios" for the architect.

F2_OUT = os.path.join(OUT_ROOT, "f2")
F2_REVIEW = {
    "page": "https://claude.ai/artifact/Ki6xeyxz1MpMbfYnPHSkpx", "marked": "2026-11-18", "relayedBy": "the Game Master (state.json)",
    "notes": {"Trail_Bubbles": "Emphasize the bubbles moreso than the actual line that follows the player",
              "Trail_Snow": "Have small flakes visible in the lap", "Trail_Petals": "Make petals visible",
              "Trail_Storm": "have lightning effects in the streak", "Kill_Star": "Has the same star effect as the pumpkin pop",
              "Mythic_FlameHalo": "Not enough visuals", "Mythic_Starfall": "Redo (no note)", "Mythic_Void": "Redo (no note)",
              "Legendary_Crown": "Redo (no note)", "Legendary_EmberLantern": "Redo (no note)",
              "Aura_Fireflies,Aura_Leaves,Aura_Frost,Aura_Ember,Aura_Void": "Fix placement (R2-S11-AURAFEET; no art change here)"},
    "good": ["Trail_Starlight", "Kill_Poof", "Kill_Confetti", "Kill_Leaves", "Kill_Pumpkin", "Kill_Thunder", "Win_Confetti",
             "Win_Fireworks", "Win_Gold", "Win_Beam", "Win_Starfall", "Mythic_PrismHalo", "Legendary_Phoenix", "Legendary_Thunder"],
}
BUBBLE_FILM = ["#8FE6FF", "#FFA6DA", "#FFE69A", "#9DF2C9", "#8FE6FF"]  # the thin film's colours round the rim (cyclic)
BUBBLE_EDGE = "#2C7DA8"  # the dark teal line that keeps a bubble readable on the pale town and the sky


def film(angle, shift=0.0):
    """The bubble film's colour by angle round the rim (cyclic), turned on by shift."""
    s = ((np.asarray(angle) / (2 * math.pi) + shift) % 1.0) * (len(BUBBLE_FILM) - 1)
    arr = np.array([hx(c_) for c_ in BUBBLE_FILM])
    i = np.minimum(np.floor(s).astype(int), len(BUBBLE_FILM) - 2)
    f = s - i
    return arr[i] * (1 - f[..., None]) + arr[i + 1] * f[..., None]


def bubble(c, cx, cy, r, shift=0.0, sx=1.0, sy=1.0, a=1.0):
    """One soap bubble: a nearly clear middle, the film thickening to an iridescent rim, a dark teal edge outside it and a
    white highlight at the top left (the light over the left shoulder), a small one at the bottom right."""
    x, y = c.local(cx, cy)
    x, y = x / sx, y / sy
    d = np.sqrt(x * x + y * y)
    rr = d / r
    ang = np.arctan2(y, x)
    c.put(BUBBLE_FILM[0], cov(d - r) * (0.10 + 0.32 * sstep(0.55, 1.0, rr)) * a)
    c.put(film(ang, shift), cov(np.abs(d - r * 0.93) - max(1.6, r * 0.07)) * 0.95 * a)
    c.put(BUBBLE_EDGE, cov(np.abs(d - r) - 0.9 * c.lk) * 0.9 * a)
    hx_, hy_ = c.local(cx - r * 0.38 * sx, cy - r * 0.40 * sy, -0.7)
    c.put("#FFFFFF", cov(np.sqrt((hx_ / 1.8) ** 2 + hy_ ** 2) - r * 0.13) * 0.95 * a)
    c.put("#FFFFFF", cov(sd_circle(x - r * 0.45, y - r * 0.42, max(1.2, r * 0.06))) * 0.8 * a)


def f2_bubble(c, t, seed=0):
    """Fx_Bubble: a soap bubble that wobbles, then pops. OneShot over the particle's life (Grid2x2): three bubble frames (a small
    wobble, the film's colours running round the rim), then the pop (a broken ring of droplets). Colours painted in; the
    emitter keeps Color white. 256 px."""
    k = int(round(t * 3))
    cx = cy = c.w / 2
    if k < 3:
        sx, sy = ((1.0, 1.0), (1.045, 0.96), (0.965, 1.035))[k]
        bubble(c, cx, cy, 0.36 * c.w, shift=0.12 * k, sx=sx, sy=sy)
        return
    r = 0.34 * c.w
    x, y = c.local(cx, cy)
    d = np.sqrt(x * x + y * y)
    ang = np.arctan2(y, x)
    c.put(film(ang), cov(np.abs(d - r * 1.04) - 1.2) * (np.sin(ang * 5 + 0.6) > 0.25) * 0.55)
    rng = np.random.default_rng(seed + 3)
    for j in range(9):
        a_ = j / 9 * 2 * math.pi + rng.random() * 0.4
        rd = r * (1.06 + rng.random() * 0.14)
        dx, dy = c.local(cx + math.cos(a_) * rd, cy + math.sin(a_) * rd)
        s_ = 2.0 + rng.random() * 2.0
        c.put(BUBBLE_EDGE, cov(sd_circle(dx, dy, s_ + 0.9)) * 0.85)
        c.put("#DFF7FF", cov(sd_circle(dx, dy, s_)))


def petal_sd(x, y, L, W):
    """A cherry blossom petal along +x: narrow at the base (-L), a rounded fan out to the notched tip (+L)."""
    body = sd_leaf(x + L * 0.15, y, L * 0.85, W * 0.78, bend=0.35)
    lobes = np.minimum(sd_circle(x - L * 0.45, y - W * 0.36, W * 0.62), sd_circle(x - L * 0.45, y + W * 0.36, W * 0.62))
    return np.maximum(np.minimum(body, lobes), -sd_circle(x - L * 0.95, y, W * 0.28))


def paint_petal(c, cx, cy, L, W, rot, fy, lo="#E35C93", hi="#FFB3D2"):
    """One petal: a rose edge, pink deepening to the base, a pale tip and a faint middle vein; fy foreshortens it."""
    x, y = c.local(cx, cy, rot)
    y = y / fy
    d = petal_sd(x, y, L, W)
    c.put("#B8336E", cov(d - 1.5 * c.lk) * 0.95)
    c.put(mix(lo, hi, np.clip((x / L + 1) / 2, 0, 1)), cov(d))
    c.put("#FFF0F6", cov(d) * sstep(0.4, 0.95, x / L) * 0.6)
    c.put("#D9487F", cov(np.abs(y) - 0.7) * (x < L * 0.4) * (x > -L * 0.85) * cov(d) * 0.45)


def f2_petal(c, t, seed=0):
    """Fx_Petal: a cherry blossom petal tumbling (Loop, Grid2x2): it tips edge-on and back once a loop (the particle's RotSpeed
    turns it), so the frames read as a falling petal. Pink with a pale tip, a deeper base and a rose edge that reads on the pale
    town. Colours painted in. 256 px."""
    fy = 0.42 + 0.58 * abs(math.cos(math.pi * t))
    paint_petal(c, c.w / 2, c.h / 2, 0.40 * c.w, 0.25 * c.w, -0.5, fy)


def tongue(sv, scale, top):
    """A flame layer's half width (in units of the cell) at sv (0 the base, 1 the tip): a round foot below 0, narrowing to its
    own tip at sv = top."""
    s = sv / top
    foot = 0.75 * np.sqrt(np.clip(1 - (s / 0.22) ** 2, 0, 1))
    up = np.clip(1 - s, 0, 1) ** 0.75 * (0.75 + 0.25 * np.clip(s / 0.2, 0, 1))
    return scale * np.where(s < 0, foot, up) * (s > -0.22) * (s < 1)


def f2_flame(c, t, seed=0):
    """Fx_Flame: a small flame tongue licking up (Loop, Grid2x2: four frames of flicker, the tip swaying and the tongue
    stretching). A dark red edge (it reads by day), an orange-red body, a gold heart and a pale core low down. Colours painted
    in; the emitter keeps Color white. 256 px."""
    ph = 2 * math.pi * t
    base, top = c.h * 0.72, c.h * (0.1 + 0.05 * math.cos(2 * ph))
    sv = (base - c.Y) / (base - top)
    sway = c.w * 0.07 * math.sin(ph) * np.clip(sv, 0, 1) ** 1.5
    across = np.abs(c.X - c.w / 2 - sway)
    for colour, scale, tip, grow in (("#6E1A0C", 0.25, 1.0, 1.6 * c.lk), ("#E2401C", 0.25, 1.0, 0.0), ("#FF8A2A", 0.175, 0.85, 0.0),
                                     ("#FFD25A", 0.11, 0.62, 0.0), ("#FFF6D8", 0.06, 0.38, 0.0)):
        half = tongue(sv, scale * c.w, tip)
        c.put(colour, cov(across - half - grow) * (half > 0))


def t2_bubbles(c, c1, c2, seed=151):
    """Soap Bubbles (F2): the bubbles are the trail. Round 1's white wake (it read as a line) is down to a trace; bubbles of
    several sizes, each with its film rim, dark teal edge and highlight, bigger than round 1's."""
    across = np.abs(c.v - 0.5) * 2
    c.put(c1, (1 - sstep(0.15, 0.9, across)) * 0.06)
    for pu, pv, r1, r2 in rng_points(seed, 10, 0.27, 0.73):
        bubble(c, pu * c.w, pv * c.h, (13 + r1 * 12) * c.k, shift=r2)


def t2_snow(c, c1, c2, seed=161):
    """Snow Flurry (F2): flakes, not a breath. A faint ice-blue wash (round 1's white haze made a white sweep), bigger flakes
    with a deep blue edge, and small round flakes between them."""
    across = np.abs(c.v - 0.5) * 2
    c.put("#CFE9FF", (1 - sstep(0.2, 0.95, across)) * (0.08 + 0.08 * wrap_noise(c.u, c.v, 18, 2, seed)))
    for pu, pv, r1, r2 in rng_points(seed, 9, 0.26, 0.74):
        snowflake(c, pu * c.w, pv * c.h, (14 + r1 * 7) * c.k, r2, "#FFFFFF", "#3F86C6", t=3.0 * c.lk)
    for pu, pv, r1, r2 in rng_points(seed + 1, 18, 0.12, 0.88):
        x, y = c.local(pu * c.w, pv * c.h, 0)
        rr = 2.4 + r1 * 1.8
        c.put("#7FB6E6", cov(sd_circle(x, y, rr + 1.0)) * 0.9)
        c.put("#FFFFFF", cov(sd_circle(x, y, rr)))


def t2_petals(c, c1, c2, seed=171):
    """Blossom (F2): petals you can see. A faint pink wash and bigger petals (round 1's were small on a pink haze) in three
    pinks with a rose edge, turned every way."""
    across = np.abs(c.v - 0.5) * 2
    c.put("#FFC4DA", (1 - sstep(0.2, 0.95, across)) * 0.10)
    tones = (("#E35C93", "#FFB3D2"), ("#FF7FB0", "#FFD0E2"), ("#F06AA0", "#FFE0EC"))
    for i, (pu, pv, r1, r2) in enumerate(rng_points(seed, 11, 0.25, 0.75)):
        lo, hi = tones[i % 3]
        paint_petal(c, pu * c.w, pv * c.h, (17 + r2 * 5) * c.k, (10.5 + r1 * 2) * c.k, r1 * math.pi * 2, 0.6 + 0.4 * r2, lo, hi)


# New particle textures (the Mythic row format: key, mode, grid n, cell px, soft halo, crisp ink, what, recipe) and the
# repainted ribbons (row key -> new texture key, recipe; colours, width, length and lifetime stay the TRAILS row's).
F2_PARTICLES = [
    ("Fx_Bubble", "oneshot", 2, 128, (3, 0.3), False, "a soap bubble that wobbles, then pops (its last frame)", f2_bubble),
    ("Fx_Petal", "loop", 2, 128, None, True, "a cherry blossom petal tumbling", f2_petal),
    ("Fx_Flame", "loop", 2, 128, (5, 0.45), False, "a small flame tongue licking up", f2_flame),
]
F2_TEX = {r[0]: r for r in F2_PARTICLES}
F2_TRAILS = {"Trail_Bubbles": ("Trail_BubblesF2", t2_bubbles), "Trail_Snow": ("Trail_SnowF2", t2_snow),
             "Trail_Petals": ("Trail_PetalsF2", t2_petals)}

# The redone F0 rows (EFFECTS format; each replaces the frozen row of the same key and direction, or adds the trail's stream to
# the A direction the mix reads: DropTrail A, KillFx B).
F2_EFFECTS = [
    ("Kill_Star", "KillFx", "Starburst", "Mythic", "Gem", "Star", ("match", "hub"), "B", [
        E("Fx_StarRing", 0, 1.4, 1, at="spot", shape=("point",), y=0.2, dir="none", orient="flat", size=[(0, 3.0), (0.25, 7.0), (1, 8.5)],
          alpha=[(0, 0.05), (0.6, 0.15), (1, 1)], colour=[(0, "#FFFFFF"), (0.3, "#D9C6FF"), (1, "#A98BFF")], le=1.0, spin=(240, 240), animated=True,
          low=(0, 1)),
        E("Fx_Spark", 0, 0.5, 1, at="spot", shape=("point",), y=1.6, dir="none", speed=(0, 0), size=[(0, 1.5), (0.3, 4.5), (1, 2.5)],
          colour=[(0, "#FFFFFF"), (1, "#D8C8FF")], le=1.0, fb="oneshot", flash=1, low=(0, 1)),
        E("Fx_Ring", 0, 0.6, 1, at="spot", shape=("point",), y=0.15, dir="none", orient="flat", size=[(0, 2), (1, 10)],
          alpha=[(0, 0.05), (1, 1)], colour="#A98BFF", le=1.0, fb="oneshot", low=(0, 1)),
        E("Fx_Meteor", 0, (0.8, 1.1), 5, at="spot", shape=("disc", 0.5), y=1.0, dir="up", spread=70, speed=(9, 12), accel=-4, drag=2.5,
          size=[(0, 0.8), (0.2, 1.6), (1, 0.6)], alpha=[(0, 0), (0.75, 0.1), (1, 1)], colour=[(0, "#FFFFFF"), (1, "#9C7BFF")], le=0.4,
          orient="vpar", low=(0, 3)),
        E("Fx_Star", 0, (1.2, 1.6), 6, at="spot", shape=("disc", 0.8), y=0.6, dir="up", spread=80, speed=(5, 8), accel=-1.5, drag=3,
          size=[(0, 0.6), (0.2, 1.0), (1, 0.4)], alpha=[(0, 0), (0.75, 0), (1, 1)],
          colour=[(0, "#FFF4D0"), (0.3, "#D9C6FF"), (1, "#8F6BFF")], le=0.3, spin=(-90, 90), fb="loop", fps=12, low=(0, 3)),
        E("Fx_Spark", 0, (0.6, 0.8), 4, at="spot", shape=("sphere", 1.4), y=2.0, dir="sphere", speed=(1, 3), drag=2,
          size=[(0, 0.8), (1, 0.3)], colour="#D9C6FF", le=1.0, fb="oneshot", emit_at=[0.2], low=(0, 1))]),
    ("Trail_Bubbles", "DropTrail", "Soap Bubbles", "Common", "Wood", None, ("match", "hub"), "A", [
        E("Fx_Bubble", 2.5, (1.0, 1.2), 0, at="trail", shape=("sphere", 0.5), dir="up", spread=60, speed=(0.4, 0.9), accel=0.9, drag=1.2,
          size=[(0, 0.3), (0.15, 0.85), (0.85, 0.95), (1, 1.1)], alpha=[(0, 1), (0.1, 0.05), (0.85, 0.1), (1, 1)], fb="oneshot",
          low=(0, 0))]),
    ("Trail_Snow", "DropTrail", "Snow Flurry", "Uncommon", "Wood", "Frost", ("match", "hub"), "A", [
        E("Fx_Snow", 2.0, (1.2, 1.5), 0, at="trail", shape=("sphere", 0.7), dir="sphere", speed=(0.3, 0.8), accel=-1.0, drag=1.5,
          size=[(0, 0.35), (0.2, 0.5), (1, 0.4)], alpha=[(0, 1), (0.1, 0.0), (0.8, 0.1), (1, 1)], spin=(-60, 60), low=(0, 0))]),
    ("Trail_Petals", "DropTrail", "Blossom", "Rare", "Wood+Gem", None, ("match", "hub"), "A", [
        E("Fx_Petal", 2.0, (1.2, 1.5), 0, at="trail", shape=("sphere", 0.7), dir="sphere", speed=(0.4, 1.0), accel=-1.4, drag=1.4,
          size=[(0, 0.5), (1, 0.45)], alpha=[(0, 0), (0.8, 0), (1, 1)], spin=(-140, 140), fb="loop", fps=8, low=(0, 0))]),
    ("Trail_Storm", "DropTrail", "Storm", "Legendary", "Gem", "Storm", ("match", "hub"), "A", [
        E("Fx_Bolt", 2.5, 0.4, 0, at="trail", shape=("sphere", 0.8), dir="none", speed=(0, 0), size=[(0, 2.4), (1, 2.4)],
          colour=[(0, "#E8FBFF"), (0.3, "#5FD4FF"), (1, "#3FA0FF")], le=0.4, rot=(-35, 35), fb="oneshot", flash=1, low=(0, 0)),
        E("Fx_Spark", 3.0, (0.4, 0.6), 0, at="trail", shape=("sphere", 0.8), dir="sphere", speed=(1.0, 2.2), accel=-4, drag=1.5,
          size=[(0, 0.5), (1, 0.15)], colour="#BFF2FF", le=0.6, fb="oneshot", low=(0, 0))]),
]

# The redone item effects (the Mythic / Legendary row format; attachments and hosts unchanged, so hosts-r2 serves them as is).
F2_ITEMS = [
    ("Mythic_FlameHalo", "W0B_Hat_FlameHalo", "Flame Halo", "Hat", "Ember Spiral",
     "Flame licks run round the ring of fire and lift off in a corkscrew with bigger, hotter embers, over a column of heat that "
     "now reads by day as a warm glow; now and then a spark pops from a tip.",
     {"Mythic_Orbit": {"parent": "Hat", "pos": (0.0, 0.75, 0.0), "orbit": {"r": 1.0, "degs": 120, "plane": "xz"}},
      "Mythic_Plume": {"parent": "Hat", "pos": (0.0, 1.3, 0.0)}}, [
        E("Fx_HeatPlume", 0.6, 3.2, 0, at="Mythic_Plume", dir="up", speed=(0.12, 0.2), size=[(0, 3.6), (0.5, 4.0), (1, 4.2)],
          alpha=[(0, 1), (0.3, 0.28), (0.7, 0.28), (1, 1)], colour="#FFFFFF", le=0.3, lock=True, zoff=-0.8, rot=(-6, 6),
          spin=(-4, 4), quiet=0.6, role="heat plume (the body)"),
        E("Fx_Streak", 4.0, (1.4, 2.0), 0, at="Mythic_Orbit", dir="out", tilt=80, spread=(10, 10), speed=(1.1, 1.5), accel=0.6,
          drag=0.6, size=[(0, 0.7), (0.12, 1.5), (0.6, 1.2), (1, 0.45)], alpha=[(0, 1), (0.1, 0.0), (0.65, 0.08), (1, 1)],
          colour=[(0, "#FFF0B0"), (0.25, "#FFA030"), (0.55, "#FF5A1A"), (1, "#A82810")], le=0.35, orient="vpar", inherit=0.9,
          fb="loop", fps=6, quiet=1.1, role="embers (the signature)"),
        E("Fx_Flame", 2.5, (0.56, 0.76), 0, at="Mythic_Orbit", dir="out", tilt=80, spread=(25, 25), speed=(1.2, 1.8), accel=1.0,
          drag=1.0, size=[(0, 0.4), (0.25, 1.1), (1, 0.3)], alpha=[(0, 1), (0.12, 0.0), (0.7, 0.1), (1, 1)], colour="#FFFFFF",
          le=0.25, inherit=0.9, fb="loop", fps=10, role="flame licks"),
        E("Fx_Spark", 1.5, (0.5, 0.7), 0, at="Mythic_Orbit", dir="up", spread=(40, 40), speed=(2.0, 3.0), accel=-5, drag=1.2,
          size=[(0, 0.35), (0.25, 0.8), (1, 0.2)], colour="#FFC24A", le=0.6, inherit=0.9, fb="oneshot", role="sparks")]),
    ("Mythic_Starfall", "W0_Cape_Starfall", "Starfall Cape", "Cape", "Meteor Shower",
     "A wide band of night sky, dark enough to read against the day, lies across the shoulders behind the head, its wings past "
     "the arms. Shooting stars launch from it and fan out down and past the cape; a few stars twinkle over the shoulders.",
     {"Mythic_Sky": {"parent": "Row1", "pos": (0.0, 0.45, 0.35)},
      "Mythic_Radiant": {"parent": "Row3", "pos": (0.1, 2.25, 0.4)},
      "Mythic_Hem": {"parent": "Row5", "pos": (0.0, -0.62, 0.08)},
      "Mythic_Shoulders": {"parent": "Row1", "pos": (0.0, 0.05, 0.22)}}, [
        E("Fx_Nebula", 0.5, 4.0, 0, at="Mythic_Sky", dir="none", speed=(0, 0), size=[(0, 5.0), (0.5, 5.3), (1, 5.5)],
          alpha=[(0, 1), (0.3, 0.08), (0.7, 0.08), (1, 1)], colour="#FFFFFF", le=0.3, lock=True, zoff=-0.6, rot=(-5, 5),
          spin=(-3, 3), quiet=0.5, role="night sky (the body)"),
        E("Fx_Meteor", 3.0, (1.3, 1.6), 0, at="Mythic_Radiant", dir="down", tilt=6, spread=(32, 6), speed=(2.6, 3.4), accel=-1.2,
          size=[(0, 0.5), (0.15, 1.3), (0.8, 1.15), (1, 0.45)], alpha=[(0, 1), (0.15, 0.0), (0.8, 0.1), (1, 1)],
          colour=[(0, "#FFFFFF"), (1, "#C9B5FF")], le=0.7, orient="vpar", lock=True, quiet=1.2, role="shooting stars (the signature)"),
        E("Fx_Spark", 2.4, (0.7, 1.0), 0, at="Mythic_Hem", dir="down", spread=(80, 10), speed=(0.4, 0.9), accel=-2.5, drag=0.5,
          size=[(0, 0.2), (0.3, 0.6), (1, 0.12)], colour=[(0, "#FFFFFF"), (1, "#9C6BFF")], le=0.7, inherit=0.6, fb="oneshot",
          role="hem sparkles"),
        E("Fx_Star", 1.0, (1.8, 2.4), 0, at="Mythic_Shoulders", dir="up", spread=(75, 25), speed=(0.45, 0.7), drag=0.8,
          size=[(0, 0), (0.25, 0.65), (0.75, 0.55), (1, 0)], alpha=[(0, 1), (0.25, 0.05), (0.75, 0.15), (1, 1)], colour="#E8DCFF",
          le=0.7, lock=True, fb="loop", fps=8, role="shoulder twinkles")]),
    ("Mythic_Void", "W0_Cape_Void", "Void Cape", "Cape", "Starwell",
     "A slow well of night sky turns behind the cape, rising above the shoulders and out past the arms, dark enough to read by "
     "day. Lavender motes are drawn into it from all round, and a ring of stars turns round its middle.",
     {"Mythic_Well": {"parent": "Row3", "pos": (0.0, 0.3, 0.42)},
      "Mythic_Orbit": {"parent": "Row3", "pos": (0.0, 0.3, 0.42), "orbit": {"r": 1.5, "degs": -50, "plane": "xy"}},
      "Mythic_Core": {"parent": "Row3", "pos": (0.0, 0.3, 0.46)}}, [
        E("Fx_Swirl", 0.5, 4.0, 0, at="Mythic_Well", dir="none", speed=(0, 0), size=[(0, 4.2), (1, 4.8)],
          alpha=[(0, 1), (0.3, 0.22), (0.7, 0.22), (1, 1)], colour="#FFFFFF", le=0.0, spin=(-22, -22), lock=True, zoff=-0.5,
          quiet=0.5, role="the well (the body)"),
        E("Fx_Streak", 5.0, (1.3, 1.5), 0, at="Mythic_Orbit", dir="in", spread=(8, 8), speed=(0.95, 1.05),
          size=[(0, 0.3), (0.2, 0.85), (0.85, 0.55), (1, 0.12)], alpha=[(0, 1), (0.15, 0.05), (0.8, 0.2), (1, 1)],
          colour=[(0, "#FFFFFF"), (0.5, "#B98AFF"), (1, "#6A3FC8")], le=0.6, orient="vpar", inherit=1.0, fb="loop", fps=6,
          quiet=1.3, role="drawn-in motes (the signature)"),
        E("Fx_StarRing", 0.5, 2.5, 0, at="Mythic_Core", dir="none", speed=(0, 0), size=[(0, 2.4), (0.5, 2.8), (1, 2.6)],
          alpha=[(0, 1), (0.15, 0.05), (0.85, 0.1), (1, 1)], colour="#F1EAFF", le=0.8, lock=True, zoff=0.1, spin=(-40, -40),
          role="the well's ring of stars")]),
    ("Legendary_Crown", "W0B_Hat_Crown", "Crown", "Hat", "Gilded Gleam",
     "A ring of gold hugs the top of the band, its bright arc running round; gold glints slide over the band, and flakes of gold "
     "leaf lift off the points and tumble down about a stud above the crown.",
     {"Leg_Band": {"parent": "Hat", "pos": (0.0, -0.08, 0.0), "orbit": {"r": 0.86, "degs": 140, "plane": "xz"}, "orbitIsIdea": True},
      "Leg_Sheen": {"parent": "Hat", "pos": (0.0, 0.1, 0.0)}, "Leg_Points": {"parent": "Hat", "pos": (0.0, 0.5, 0.0)}}, [
        E("Fx_Sheen", 0.35, 2.85, 0, at="Leg_Sheen", dir="up", speed=(0.01, 0.01), size=[(0, 1.6), (1, 1.7)],
          alpha=[(0, 1), (0.2, 0.08), (0.8, 0.08), (1, 1)], colour="#FFC83A", le=0.3, lock=True, orient="flat", spin=(40, 40),
          quiet=0.35, role="the band's sheen (the accent)"),
        E("Fx_Gleam", 2.5, 0.7, 0, at="Leg_Band", dir="none", speed=(0, 0), size=[(0, 0.5), (0.4, 0.8), (1, 0.55)],
          alpha=[(0, 0.1), (0.5, 0.0), (1, 1)], colour="#FFB81F", le=0.35, inherit=0.9, zoff=0.25, fb="oneshot", quiet=1.0,
          role="the shine (the signature)"),
        E("Fx_Confetti", 1.2, (1.8, 2.4), 0, at="Leg_Points", dir="up", spread=(60, 60), speed=(0.65, 0.95), drag=0.7,
          size=[(0, 0), (0.15, 0.45), (0.85, 0.4), (1, 0)], alpha=[(0, 1), (0.15, 0.0), (0.8, 0.15), (1, 1)],
          colour=[(0, "#FFE07A"), (1, "#E89A1A")], le=0.2, spin=(-120, 120), inherit=0.9, fb="loop", fps=10, role="gold leaf")]),
    ("Legendary_EmberLantern", "W1_Hat_EmberLanternCrown", "Ember Lantern Crown", "Hat", "Lantern Drift",
     "Little paper lanterns, solid and lit from below, lift off the crown one after another and float up about a stud before "
     "they fade, over a pool of lantern light; the lanterns' glass winks with ember light.",
     {"Leg_Lanterns": {"parent": "Hat", "pos": (0.0, 0.4, 0.0)}, "Leg_Glass": {"parent": "Hat", "pos": (0.0, 0.17, 0.0)},
      "Leg_Light": {"parent": "Hat", "pos": (0.0, 0.62, 0.0)}}, [
        E("Fx_Glow", 0.35, 2.85, 0, at="Leg_Light", dir="none", speed=(0, 0), size=[(0, 1.7), (0.5, 1.85), (1, 1.8)],
          alpha=[(0, 1), (0.25, 0.3), (0.75, 0.3), (1, 1)], colour="#FF9A2A", le=0.15, lock=True, zoff=-0.4, quiet=0.35,
          role="lantern light (the accent)"),
        E("Fx_SkyLantern", 1.2, (2.4, 3.0), 0, at="Leg_Lanterns", dir="up", spread=(65, 65), speed=(0.45, 0.65), accel=0.06,
          drag=0.6, size=[(0, 0), (0.12, 0.95), (0.8, 0.9), (1, 0.55)], alpha=[(0, 1), (0.12, 0.0), (0.8, 0.05), (1, 1)],
          colour="#FFFFFF", le=0.15, rot=(-10, 10), spin=(-15, 15), inherit=0.8, quiet=0.3, role="sky lanterns (the signature)"),
        E("Fx_Spark", 1.2, (0.4, 0.6), 0, at="Leg_Glass", dir="up", spread=(85, 85), speed=(3.0, 3.4), drag=2.5,
          size=[(0, 0.2), (0.3, 0.6), (1, 0.15)], colour="#FF8A1A", le=0.4, inherit=0.9, fb="oneshot", role="ember winks")]),
]
F2_ITEM_ROWS = {m[0]: m for m in F2_ITEMS}
F2_TOWN_N = (6, 8, 12, 16, 24)  # players in range in the town (the place's Max Players sets the real top; 6 is today's quota)
F2_MATCH_N = (8, 12)  # BedWars and SkyWars seat 8, the 12-player modes 12


class _Swap:
    """The module's tables swapped while the frozen checks run on the F2 rows, then put back."""

    def __init__(self, tables):
        self.tables = tables

    def __enter__(self):
        self.old = {k: globals()[k] for k in self.tables}
        globals().update(self.tables)

    def __exit__(self, *exc):
        globals().update(self.old)


def f2_tables():
    """The frozen tables with the F2 rows put in by key (the frozen lists themselves are never changed)."""
    by = {(e[0], e[7]): e for e in F2_EFFECTS}
    effects = [by.pop((e[0], e[7]), e) for e in EFFECTS]
    effects += list(by.values())  # the A streams the frozen list did not have
    mythic = [F2_ITEM_ROWS.get(m[0], m) for m in MYTHIC]
    legendary = [F2_ITEM_ROWS.get(m[0], m) for m in LEGENDARY]
    return {"EFFECTS": effects, "MYTHIC": mythic, "MYTHIC_ROWS": {m[0]: m for m in mythic}, "LEGENDARY": legendary,
            "LEGENDARY_ROWS": {m[0]: m for m in legendary}, "MYTHIC_TEX": dict(MYTHIC_TEX, **F2_TEX)}


def f2_costs():
    """Every effect's live particles (CosFx units: rate x the longest lifetime + each burst) at each tier the code uses: full
    (FxLive), quiet (FxQuiet), low-end full (FxLow) and low-end quiet (FxLowQuiet). F0 rows have one rate on both tiers and their
    low row on low-end; item effects have their quiet rates and x 0.5 on low-end."""
    out = {}
    for key, row in effect_rows(F0_MIX).items():
        ems = row[8]
        lo = live(ems, "low")
        out[key] = {"slot": row[1], "name": row[2], "rarity": row[3], "full": live(ems), "quiet": live(ems, "quiet"), "low": lo,
                    "lowQuiet": lo}
    for tier, rows in (("Mythic", MYTHIC), ("Legendary", LEGENDARY)):
        for m in rows:
            out[m[0]] = {"slot": "ItemFx", "name": m[4], "rarity": tier, "full": mythic_live(m[7]), "quiet": mythic_live(m[7], "quiet"),
                         "low": mythic_live(m[7], "full", True), "lowQuiet": mythic_live(m[7], "quiet", True)}
    return out


def f2_scenarios(costs):
    """The crowd scenes Aiden's 2026-11-18 calls open (CosFx units; the architect sets the budgets). Town: every player within
    60 studs shows (no 6 / 6 quota): each one's aura and trail stream, and the item effect at full on you and the nearest wearer
    and quiet on the rest (the frozen LOD rank), with the all-full bound beside it. Match: two KillFx while fighting, the streams
    (quota 8, and every stream in a 12-player match), and Mythic at full on you and the nearest wearer, or on every wearer; at
    the win items and streams pause (unchanged). The worst row of each slot stands in for every player."""
    def worst(slot, field, rarity=None):
        return max([v[field] for v in costs.values() if v["slot"] == slot and (rarity is None or v["rarity"] == rarity)] or [0])
    A, S, K, W = (worst("Aura", "full"), worst("DropTrail", "full"), worst("KillFx", "full"), worst("WinFx", "full"))
    Al, Sl, Kl, Wl = (worst("Aura", "low"), worst("DropTrail", "low"), worst("KillFx", "low"), worst("WinFx", "low"))
    IF, IQ, IFl, IQl = (worst("ItemFx", "full"), worst("ItemFx", "quiet"), worst("ItemFx", "low"), worst("ItemFx", "lowQuiet"))
    MF, MFl = worst("ItemFx", "full", "Mythic"), worst("ItemFx", "low", "Mythic")
    r2 = lambda x: round(x + 1e-9, 2)  # noqa: E731
    town = {}
    for n in F2_TOWN_N:
        town[str(n)] = {"rank": r2(2 * (A + S + IF) + (n - 2) * (A + S + IQ)), "rankLow": r2(2 * (Al + Sl + IFl) + (n - 2) * (Al + Sl + IQl)),
                        "allFull": r2(n * (A + S + IF)), "allFullLow": r2(n * (Al + Sl + IFl)), "cap": HUB_LIVE_MAX,
                        "capLow": HUB_LIVE_MAX * LOW_END_FACTOR}
    match = {}
    for n in F2_MATCH_N:
        streams = min(n, MATCH_TRAILS)
        match[str(n)] = {
            "quietRank": r2(MATCH_KILLS_AT_ONCE * K + streams * S + 2 * IQ),
            "fullRank": r2(MATCH_KILLS_AT_ONCE * K + streams * S + 2 * MF), "fullRankLow": r2(MATCH_KILLS_AT_ONCE * Kl + streams * Sl + 2 * MFl),
            "fullEveryone": r2(MATCH_KILLS_AT_ONCE * K + streams * S + n * MF),
            "fullEveryoneLow": r2(MATCH_KILLS_AT_ONCE * Kl + streams * Sl + n * MFl),
            "fullEveryoneEveryStream": r2(MATCH_KILLS_AT_ONCE * K + n * S + n * MF),
            "win": r2(MATCH_KILLS_AT_ONCE * K + W), "winLow": r2(MATCH_KILLS_AT_ONCE * Kl + Wl), "streamsCounted": streams,
            "cap": MATCH_LIVE_MAX, "capLow": MATCH_LIVE_MAX * LOW_END_FACTOR}
    return {"units": {"aura": [A, Al], "stream": [S, Sl], "killFx": [K, Kl], "winFx": [W, Wl], "itemFull": [IF, IFl],
                      "itemQuiet": [IQ, IQl], "mythicFull": [MF, MFl]},
            "town": town, "match": match,
            "read": "town rank = 2 x (aura + stream + item full) + (N - 2) x (aura + stream + item quiet); allFull = N x (aura + stream "
                    "+ item full). match quietRank is today's rule (68.24 at 8); fullRank = Mythic full on you and the nearest wearer; "
                    "fullEveryone = Mythic full on every wearer in range; every second value is the low-end path"}


def f2_main(opts):
    """--f2 [--out <folder>]: the F review redos (see the section's head). Writes only art/kit/fx/f2/ (or --out): the new soft
    textures, f2-manifest.json, f2-checks.json and f2-contact.png. Reads every frozen tier and proves it unchanged (exit 2 if a
    pinned file changed or a rule fails). Not frozen itself until Aiden re-reviews the retakes."""
    out = opts.get("out", F2_OUT)
    guard_frozen("f2", out, F2_OUT)
    style = "soft"  # Aiden's F0 pick, look B "Glow Forge", everywhere
    pinned_before = check_frozen()
    rows, items, seams = [], [], {}
    os.makedirs(os.path.join(out, style, "flipbooks"), exist_ok=True)
    os.makedirs(os.path.join(out, style, "trails"), exist_ok=True)
    for r in F2_PARTICLES:
        img, lay = build_mythic_particle(r, style)
        path = os.path.join(out, style, "flipbooks", r[0] + ".png")
        pix, fsha = save_rgba(img, path)
        h, w = img.shape[:2]
        items.append(("%s %s" % (style, r[0]), img, "flipbook", r[2]))
        rows.append({"key": r[0], "style": style, "direction": STYLES[style]["direction"], "kind": "flipbook",
                     "file": os.path.relpath(path, OUT_ROOT).replace("\\", "/"), "size": [int(w), int(h)], "bytes": os.path.getsize(path),
                     "gpuBytes": w * h * 4, "pixelSha1": pix, "fileSha1": fsha, "alphaCover": round(float(img[..., 3].mean()), 4),
                     "layout": lay, "frames": r[2] * r[2], "mode": r[1], "what": r[6]})
    trails = []
    for key, (tkey, fn) in F2_TRAILS.items():
        t = TRAIL_ROWS[key]
        img = build_trail(fn, (t[4], t[5]), style, key=tkey)
        path = os.path.join(out, style, "trails", tkey + ".png")
        seams[tkey] = {"roll": seam_roll(fn, (t[4], t[5]), style, img, tkey), "ratio": seam_ratio(img, 1)}
        pix, fsha = save_rgba(img, path)
        h, w = img.shape[:2]
        items.append(("%s %s" % (style, tkey), img, "trail", None))
        rows.append({"key": tkey, "style": style, "direction": STYLES[style]["direction"], "kind": "trail",
                     "file": os.path.relpath(path, OUT_ROOT).replace("\\", "/"), "size": [int(w), int(h)], "bytes": os.path.getsize(path),
                     "gpuBytes": w * h * 4, "pixelSha1": pix, "fileSha1": fsha, "alphaCover": round(float(img[..., 3].mean()), 4),
                     "layout": "None", "mode": t[6], "studs": t[7], "lifetime": t[8], "lightEmission": t[9], "rarity": t[2],
                     "replaces": key, "what": fn.__doc__.split(":")[0]})
        trails.append({"key": key, "texture": tkey, "replaces": key})
    # before: the frozen tables as they are (their quotas must read the frozen capsMix's); after: the F2 rows in place
    costs_before = f2_costs()
    quotas_before = check_quotas(F0_MIX)
    frozen_quotas = json.load(open(os.path.join(OUT_ROOT, "fx-checks.json"), encoding="utf-8"))["capsMix"]["quotas"]
    norm = lambda x: json.loads(json.dumps(x))  # noqa: E731
    before_is_frozen = norm(quotas_before["scenes"]) == frozen_quotas["scenes"]
    extra = {r[0]: (os.path.join(out, style, "flipbooks", r[0] + ".png"), r[2]) for r in F2_PARTICLES}
    extra.update({r[0]: (os.path.join(LEGENDARY_OUT, "soft", "flipbooks", r[0] + ".png"), r[2]) for r in LEGENDARY_PARTICLES})
    with _Swap(f2_tables()):
        costs_after = f2_costs()
        mix_rows = list(effect_rows(F0_MIX).values())
        rules = check_rules(mix_rows)
        quotas_after = check_quotas(F0_MIX)
        mhosts = json.load(open(os.path.join(MYTHIC_OUT, "hosts", "hosts-manifest.json"), encoding="utf-8"))["hosts"]
        lhosts = json.load(open(os.path.join(LEGENDARY_OUT, "hosts", "hosts-manifest.json"), encoding="utf-8"))["hosts"]
        content = content_fractions(sorted({em[0] for m in MYTHIC + LEGENDARY for em in m[7]}), None, extra)
        menv = {m[0]: mythic_envelope(m, content, mhosts[m[1]]["piece"]) for m in MYTHIC}
        mrules = check_mythic_rules(menv)
        lenv = {m[0]: mythic_envelope(m, content, lhosts[m[1]]["piece"], extra=True) for m in LEGENDARY}
        mean_mfull = sum(mythic_live(m[7]) for m in MYTHIC) / len(MYTHIC)
        lrules = check_legendary_rules(lenv, menv, mean_mfull)
        tiers = {d: check_caps_tiers(d) for d in ("A", "B")}
        redo_f0 = [e for e in F2_EFFECTS]
        f0_out = [{"key": k, "slot": s, "name": n, "rarity": ra, "crates": cr, "set": se, "scenes": list(sc), "directions": d,
                   "live": live(em), "quiet": live(em, "quiet"), "low": live(em, "low"),
                   "emitters": [{"texture": t_, "rate": r_, "lifetime": l_, "burst": b_, **lk} for t_, r_, l_, b_, lk in em]}
                  for k, s, n, ra, cr, se, sc, d, em in redo_f0]
        item_out = []
        for m in F2_ITEMS:
            key, host, item, kind, name, what, att, ems = m
            tier = "Mythic" if key.startswith("Mythic_") else "Legendary"
            per = (mrules if tier == "Mythic" else lrules)["effects"][key]
            item_out.append({"key": key, "tier": tier, "host": host, "item": item, "kind": kind, "name": name, "what": what,
                             "attachments": att, "live": per,
                             "emitters": [dict(roblox_props(t_, r_, l_, b_, lk), role=lk.get("role", ""), attachment=lk.get("at"))
                                          for t_, r_, l_, b_, lk in ems]})
    scen_before, scen_after = f2_scenarios(costs_before), f2_scenarios(costs_after)
    changed = sorted(k for k in costs_after if costs_after[k] != costs_before.get(k))
    worst_ok = all(scen_after["units"][k] == scen_before["units"][k] for k in scen_before["units"])
    gpu_new = sum(r["gpuBytes"] for r in rows)
    retired = sorted(F2_TRAILS)
    f0_man = json.load(open(os.path.join(OUT_ROOT, "fx-manifest.json"), encoding="utf-8"))
    gpu_retired = sum(t["gpuBytes"] for t in f0_man["textures"] if t["style"] == style and t["key"] in retired)
    pinned_after = check_frozen()
    checks = {
        "review": F2_REVIEW,
        "seam": {"rows": seams, "rollMax": SEAM_ROLL_MAX, "pass": all(v["roll"] <= SEAM_ROLL_MAX for v in seams.values())},
        "rules": {"f0Mix": rules, "mythic": mrules, "legendary": lrules,
                  "legendaryMeanMythicFull": round(mean_mfull, 2)},
        "quotas": {"before": quotas_before, "after": quotas_after, "beforeIsFrozenCapsMix": before_is_frozen,
                   "sameScenes": norm(quotas_after["scenes"]) == norm(quotas_before["scenes"])},
        "capsTiers": tiers,
        "costs": {"before": costs_before, "after": costs_after, "changed": changed,
                  "units": "CosFx.TemplateLive: full FxLive, quiet FxQuiet, low FxLow, lowQuiet FxLowQuiet"},
        "scenarios": {"before": scen_before, "after": scen_after, "worstRowsUnchanged": worst_ok},
        "textureMemory": {"newGpuBytes": gpu_new, "retiredGpuBytes": gpu_retired, "netGpuBytes": gpu_new - gpu_retired,
                          "newMB": round(gpu_new / 2 ** 20, 3), "netMB": round((gpu_new - gpu_retired) / 2 ** 20, 3),
                          "netMipsMB": round((gpu_new - gpu_retired) / 2 ** 20 * 4 / 3, 3), "retired": retired},
        "frozen": {"before": pinned_before, "after": pinned_after,
                   "unchanged": not any(pinned_before.values()) and not any(pinned_after.values())},
    }
    checks["summary"] = {k: ("PASS" if v else "FAIL") for k, v in (
        ("seam", checks["seam"]["pass"]), ("f0MixRules", rules["pass"]), ("mythicRules", mrules["pass"]),
        ("legendaryRules", lrules["pass"]), ("quotasBeforeAreFrozen", before_is_frozen), ("quotasAfter", quotas_after["pass"]),
        ("quotaScenesUnchanged", checks["quotas"]["sameScenes"]), ("worstRowsUnchanged", worst_ok),
        ("capsTiersA", tiers["A"]["pass"]), ("capsTiersB", tiers["B"]["pass"]), ("frozenUnchanged", checks["frozen"]["unchanged"]))}
    os.makedirs(out, exist_ok=True)
    with open(os.path.join(out, "f2-manifest.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump({"version": 1, "review": F2_REVIEW, "textures": rows, "trails": trails, "retired": retired, "effects": f0_out,
                   "items": item_out}, f, indent=1)
    with open(os.path.join(out, "f2-checks.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(checks, f, indent=1)
    contact(items, os.path.join(out, "f2-contact.png"))
    print("F2", len(rows), "textures;", checks["summary"], flush=True)
    for k in changed:
        b_, a_ = costs_before[k], costs_after[k]
        print("  %s: full %s -> %s, quiet %s -> %s, low %s -> %s, lowQuiet %s -> %s" % (
            k, b_["full"], a_["full"], b_["quiet"], a_["quiet"], b_["low"], a_["low"], b_["lowQuiet"], a_["lowQuiet"]), flush=True)
    for k_, e_ in list(menv.items()) + list(lenv.items()):
        if k_ in F2_ITEM_ROWS:
            print("  envelope %s:" % k_, e_, flush=True)
    for fault in rules["faults"] + mrules["faults"] + lrules["faults"]:
        print("  rule:", fault, flush=True)
    print("  quotas after:", {k: (v["live"], v["lowEnd"]) for k, v in quotas_after["scenes"].items()}, flush=True)
    print("  town:", scen_after["town"], flush=True)
    print("  match:", scen_after["match"], flush=True)
    if any(v != "PASS" for v in checks["summary"].values()):
        raise SystemExit(2)


if __name__ == "__main__":
    main()
