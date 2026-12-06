"""VoxelWars F0 storyboard (Release 2 "Wardrobe", Part B Slice 11): the effects of tools/kit/make_fx_tex.py, played on the rig.

Run headless after make_fx_tex.py (it reads art/kit/fx/fx-manifest.json and the textures; never Studio, never the Blender GUI):
  "C:\\Program Files\\Blender Foundation\\Blender 5.1\\blender.exe" --factory-startup --background --python tools/kit/render_fx_board.py -- \\
      [--dir A|B|AB] [--only trails,today,kill,aura,win,swatch or effect keys] [--draft] [--board <folder>]
  then once both directions are drawn: ... -- --only hero  (A beside B at the same moment: <board>/img/hero.jpg)
  Mythic effects (after make_fx_tex.py --mythic all): ... -- --mythic all|<effect keys> [--draft] [--clips 0|1] [--alt 0|1]
      the hosts from art/kit/fx/mythic/hosts/, frames to art/kit/fx/mythic/board/, JPEG and MP4 to
      reports/v1/wardrobe-art/mythic-board/img/ (see the "Mythic mode" section near the end)
  Approved tiers (Mythic 2026-11-10, Legendary 2026-11-11) are frozen in art/kit/fx/frozen.json: --mythic and --legendary refuse
      their own board (exit 3) and redraw only with --board <folder>, with the working frames in <folder>/frames-work.
  The F0 board is frozen too (tier "f0", Aiden's picks 2026-11-15): the F0 run (and --only hero) refuses
      reports/v1/wardrobe-art/f0-board (exit 3) and redraws only with --board <folder>.

Output:
  art/kit/fx/board/frames/<dir>/<effect>-<state or ms>.png   every frame, 400 x 300
  art/kit/fx/board/<dir>-<effect>.png                         the timed strip (frames side by side, time under each)
  art/kit/fx/board/board-frames-<dir>.json                    what was drawn: effect, direction, times, files, live particles
  <board>/img/<dir>-<effect>.jpg                              the strips as JPEG for the F0 board (default
                                                              reports/v1/wardrobe-art/f0-board), each under 300 KB

What a frame is. A pre-Studio approximation, not a capture: the rig (kitlib Poser, the clips of vw_anim.blend, read only) is dressed
by kitlib.stage.Stage with its class skin, and the class gear is appended read-only from art/gear/gear.blend at the gear manifest's
seats (kitlib has no loader for the saved gear, so this file has one; nothing under art/gear is written). Each character is frozen
into a static copy so two can share a shot (the stage has one rig). The ground is a stand-in for the arena's studded grass or the
hall's planks, coloured from the captures.

Effects are simulated from their EFFECTS rows the way a ParticleEmitter spawns them: bursts at emit_at times, Rate as evenly spread
spawns, a seeded random lifetime, shape point, SpreadAngle cone, speed, Acceleration, Drag (v' = a - k v, solved exactly),
NumberSequence size and Transparency over the particle's age, its Color, a flipbook frame by age (OneShot) or by FlipbookFramerate
from a random start (Loop), Rotation and RotSpeed, facing the camera or laid flat (VelocityPerpendicular). Each particle is a card
with the real texture; LightEmission is drawn as its share of additive light (Transparent + Emission mixed by alpha * (1 - LE),
plus Emission * alpha * LE). A Trail is a ribbon through the HumanoidRootPart's two attachments (0, +-0.8, 0.5) along the runner's
path over its Lifetime: FaceCamera, WidthScale 1 to 0, Transparency 0.2 to 1, the texture wrapped every TextureLength studs of
distance run. What F's Studio captures must prove is listed on the board; the Size scale of a particle is one of them.
"""
import json
import math
import os
import sys
import time
import zlib

import bpy
import numpy as np
from mathutils import Matrix, Vector

sys.dont_write_bytecode = True
KIT_DIR = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, KIT_DIR)
import kitlib  # noqa: E402
from kitlib.rig import CF, GAME, Poser, import_module, parse_inputs, parse_rig, rb_to_bl  # noqa: E402
from kitlib.stage import Stage, text_px, paste  # noqa: E402
from kitlib.paint import hx, load_png, save_png  # noqa: E402
import make_fx_tex as fx  # noqa: E402

CLASS_ORDER = ["Brawler", "Builder", "Miner", "Scout", "Knight", "Forager", "Medic", "Tank"]
FX_DIR = os.path.join(GAME, "art", "kit", "fx")
OUT = os.path.join(FX_DIR, "board")
GEAR_DIR = os.path.join(GAME, "art", "gear")
BOARD = os.path.join(GAME, "reports", "v1", "wardrobe-art", "f0-board")
MAKE_ATLAS = os.path.join(GAME, "tools", "models", "make_atlas.py")
STYLE_OF = {"A": "crisp", "B": "soft"}
W, H = 400, 300
HRP_Y = 3.375  # the HumanoidRootPart's centre above the feet (the torso's centre on the 6-stud rig)
RUN_SPEED = 16.0  # studs a second (Config WalkSpeed)
TIMES = {"KillFx": [0.0, 0.12, 0.3, 0.6, 1.0], "WinFx": [0.0, 0.3, 0.8, 1.4, 2.2], "Aura": [0.5, 1.4, 2.3]}
SETS = {"arena": {"grass": "#9BE362", "sky": "#94D2EE"}, "hub": {"floor": "#F4AC4A", "wall": "#EFCE6F", "timber": "#9A5F2C"}}


def args():
    a = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    out = {"dir": "AB", "only": "", "draft": False, "board": BOARD}
    i = 0
    while i < len(a):
        k = a[i].lstrip("-")
        if k == "draft":
            out[k] = True
            i += 1
        else:
            out[k] = a[i + 1]
            i += 2
    return out


def lin(hexcol):
    c = hx(hexcol) if isinstance(hexcol, str) else np.asarray(hexcol, float)
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def bl(p):
    return Vector(rb_to_bl(tuple(float(v) for v in p)))


def yaw_matrix(pos_rb, yaw):
    return Matrix.Translation(bl(pos_rb)) @ Matrix.Rotation(yaw, 4, "Z")


def yaw_to_face(d):
    """The yaw (about +Y) that turns the rig's front (-Z) toward the Roblox direction d."""
    return math.atan2(-d[0], -d[2])


# ─── Materials and images ────────────────────────────────────────────────────


def image_from(arr, name):
    h, w = arr.shape[:2]
    rgba = arr if arr.shape[2] == 4 else np.concatenate([arr, np.ones((h, w, 1))], axis=-1)
    img = bpy.data.images.new(name, w, h, alpha=True, float_buffer=False)
    img.colorspace_settings.name = "sRGB"
    img.alpha_mode = "STRAIGHT"
    img.pixels.foreach_set(rgba[::-1].astype(np.float32).reshape(-1))
    return img


def fx_material(name, img, closest, repeat):
    """Texture x tint; alpha blend for alpha * (1 - LE), additive emission for alpha * LE (Roblox LightEmission's share)."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    N, L = nt.nodes.new, nt.links.new
    out = N("ShaderNodeOutputMaterial")
    tex = N("ShaderNodeTexImage")
    tex.image = img
    tex.interpolation = "Closest" if closest else "Linear"
    tex.extension = "REPEAT" if repeat else "CLIP"
    tint = N("ShaderNodeAttribute")
    tint.attribute_name = "tint"
    le = N("ShaderNodeAttribute")
    le.attribute_name = "le"
    col = N("ShaderNodeVectorMath")
    col.operation = "MULTIPLY"
    L(tex.outputs["Color"], col.inputs[0])
    L(tint.outputs["Color"], col.inputs[1])
    a = N("ShaderNodeMath")
    a.operation = "MULTIPLY"
    L(tex.outputs["Alpha"], a.inputs[0])
    L(tint.outputs["Alpha"], a.inputs[1])
    inv = N("ShaderNodeMath")
    inv.operation = "SUBTRACT"
    inv.inputs[0].default_value = 1.0
    L(le.outputs["Fac"], inv.inputs[1])
    fac = N("ShaderNodeMath")
    fac.operation = "MULTIPLY"
    L(a.outputs[0], fac.inputs[0])
    L(inv.outputs[0], fac.inputs[1])
    em1 = N("ShaderNodeEmission")
    L(col.outputs[0], em1.inputs["Color"])
    tr = N("ShaderNodeBsdfTransparent")
    mixs = N("ShaderNodeMixShader")
    L(fac.outputs[0], mixs.inputs[0])
    L(tr.outputs[0], mixs.inputs[1])
    L(em1.outputs[0], mixs.inputs[2])
    ale = N("ShaderNodeMath")
    ale.operation = "MULTIPLY"
    L(a.outputs[0], ale.inputs[0])
    L(le.outputs["Fac"], ale.inputs[1])
    addc = N("ShaderNodeVectorMath")
    addc.operation = "SCALE"
    L(col.outputs[0], addc.inputs[0])
    L(ale.outputs[0], addc.inputs["Scale"])
    em2 = N("ShaderNodeEmission")
    L(addc.outputs[0], em2.inputs["Color"])
    add = N("ShaderNodeAddShader")
    L(mixs.outputs[0], add.inputs[0])
    L(em2.outputs[0], add.inputs[1])
    L(add.outputs[0], out.inputs[0])
    m.surface_render_method = "BLENDED"
    m.use_backface_culling = False
    if hasattr(m, "use_transparency_overlap"):
        m.use_transparency_overlap = True
    return m


def lit_material(name, img=None, colour=None, rough=0.9):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    bsdf = nt.nodes.get("Principled BSDF")
    bsdf.inputs["Roughness"].default_value = rough
    if img is not None:
        tex = nt.nodes.new("ShaderNodeTexImage")
        tex.image = img
        tex.interpolation = "Linear"
        nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    else:
        bsdf.inputs["Base Color"].default_value = (*lin(colour), 1)
    return m


# ─── The sets (stand-ins coloured from the captures) ─────────────────────────


def grass_tex():
    """4 x 4 blocks of the arena's grass (3 studs a block), each with its raised ring, as the captures show."""
    n, px = 4, 96
    s = n * px
    y, x = np.mgrid[0:s, 0:s] + 0.5
    cx, cy = (x % px) - px / 2, (y % px) - px / 2
    r = np.sqrt(cx * cx + cy * cy)
    base = hx(SETS["arena"]["grass"])
    rng = np.random.default_rng(3)
    var = rng.random((n, n))[(y // px).astype(int), (x // px).astype(int)] * 0.05 - 0.025
    img = np.broadcast_to(base, (s, s, 3)) + var[..., None]
    ring = np.clip(1 - np.abs(r - px * 0.33) / 4.0, 0, 1)
    light = np.clip(-(cx + cy) / (px * 0.5), -1, 1)
    img = img + ring[..., None] * (0.10 * light[..., None]) + np.clip(1 - r / (px * 0.33), 0, 1)[..., None] * 0.02
    edge = ((x % px) < 2) | ((y % px) < 2)
    img = np.where(edge[..., None], img * 0.93, img)
    return np.clip(img, 0, 1)


def plank_tex():
    """The hall's floor: warm planks, 1.33 studs wide (256 px = 8 studs)."""
    s = 256
    y, x = np.mgrid[0:s, 0:s] + 0.5
    board = (y // (s / 6)).astype(int)
    rng = np.random.default_rng(5)
    shade = rng.random(6)[board] * 0.08 - 0.04
    base = hx(SETS["hub"]["floor"])
    grain = (np.sin(x / 9 + np.sin(y / 5) * 1.5 + board * 2.1) * 0.5 + 0.5) * 0.05
    img = np.broadcast_to(base, (s, s, 3)) * (1 + shade[..., None] - grain[..., None])
    seam = (y % (s / 6)) < 2.5
    joint = ((x + board * 61) % 128) < 2.5
    img = np.where((seam | joint)[..., None], hx("#B86E2A"), img)
    return np.clip(img, 0, 1)


def plaster_tex():
    s = 128
    y, x = np.mgrid[0:s, 0:s] + 0.5
    n = (np.sin(x / 7) * np.cos(y / 9) + np.sin((x + y) / 13)) * 0.015
    return np.clip(np.broadcast_to(hx(SETS["hub"]["wall"]), (s, s, 3)) + n[..., None], 0, 1)


def plane(name, size_rb, centre_rb, normal, mat, uv_scale=(1, 1), coll=None):
    """A rectangle in Roblox space: normal "y" (ground) or "z" (a wall facing -Z)."""
    sx, sy = size_rb
    if normal == "y":
        pts = [(-sx / 2, 0, -sy / 2), (sx / 2, 0, -sy / 2), (sx / 2, 0, sy / 2), (-sx / 2, 0, sy / 2)]
    else:
        pts = [(-sx / 2, 0, 0), (sx / 2, 0, 0), (sx / 2, sy, 0), (-sx / 2, sy, 0)]
    vs = [bl((p[0] + centre_rb[0], p[1] + centre_rb[1], p[2] + centre_rb[2])) for p in pts]
    me = bpy.data.meshes.new(name)
    me.from_pydata(vs, [], [(0, 1, 2, 3)] if normal == "z" else [(0, 3, 2, 1)])
    uv = me.uv_layers.new(name="UVMap")
    uvs = [(0, 0), (uv_scale[0], 0), (uv_scale[0], uv_scale[1]), (0, uv_scale[1])]
    order = [0, 1, 2, 3] if normal == "z" else [0, 3, 2, 1]
    for li, vi in enumerate(order):
        uv.data[li].uv = uvs[vi]
    me.materials.append(mat)
    me.update()
    ob = bpy.data.objects.new(name, me)
    (coll or bpy.context.scene.collection).objects.link(ob)
    return ob


def box(name, size_rb, centre_rb, mat, coll):
    sx, sy, sz = size_rb
    vs = [bl((centre_rb[0] + dx * sx / 2, centre_rb[1] + dy * sy / 2, centre_rb[2] + dz * sz / 2)) for dx in (-1, 1) for dy in (-1, 1) for dz in (-1, 1)]
    me = bpy.data.meshes.new(name)
    me.from_pydata(vs, [], [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)])
    me.materials.append(mat)
    me.update()
    ob = bpy.data.objects.new(name, me)
    coll.objects.link(ob)
    return ob


def build_sets(scene):
    sets = {}
    arena = bpy.data.collections.new("SetArena")
    scene.collection.children.link(arena)
    gm = lit_material("Grass", image_from(grass_tex(), "GrassTex"))
    plane("ArenaGround", (360, 360), (0, 0, 0), "y", gm, uv_scale=(30, 30), coll=arena)
    box("RedWool", (3, 3, 3), (-16.5, 1.5, 27), lit_material("Wool", colour="#D84A4A"), arena)
    box("RedWool2", (3, 3, 3), (-13.5, 1.5, 27), lit_material("Wool2", colour="#C94242"), arena)
    box("Island", (12, 4, 9), (26, -1, 70), lit_material("Dirt", colour="#8A5A36"), arena)
    box("IslandTop", (12, 1, 9), (26, 1.5, 70), lit_material("Top", colour="#86CF55"), arena)
    sets["arena"] = arena
    hub = bpy.data.collections.new("SetHub")
    scene.collection.children.link(hub)
    plane("HubFloor", (120, 120), (0, 0, 0), "y", lit_material("Planks", image_from(plank_tex(), "PlankTex")), uv_scale=(15, 15), coll=hub)
    plane("HubWall", (80, 22), (0, 0, 13.0), "z", lit_material("Plaster", image_from(plaster_tex(), "PlasterTex")), uv_scale=(10, 3), coll=hub)
    tm = lit_material("Timber", colour=SETS["hub"]["timber"])
    for x in (-15, -5, 5, 15):
        box("Post%d" % x, (1.0, 22, 1.0), (x, 11, 12.6), tm, hub)
    box("Beam", (80, 1.0, 1.0), (0, 10.5, 12.6), tm, hub)
    box("Banner", (2.4, 4.0, 0.2), (-10, 6.5, 12.7), lit_material("Banner", colour="#2E6BD8"), hub)
    sets["hub"] = hub
    return sets


def show_set(sets, name, stage):
    for k, c in sets.items():
        c.hide_render = k != name
    stage.bg.inputs[0].default_value = (*lin(SETS["arena"]["sky"]), 1) if name == "arena" else (*lin("#B88A52"), 1)
    stage.bg.inputs[1].default_value = 1.0


# ─── Characters (frozen copies of the posed rig and its gear) ────────────────


class Cast:
    def __init__(self, scene, stage, poser, gear):
        self.scene, self.stage, self.poser, self.gear = scene, stage, poser, gear
        self.made = []

    def pose(self, cid, pos_rb, face_dir, clip=None, frame=0, gear=True, prop=False):
        st = self.stage
        for ob, row in self.gear.values():
            ob.hide_render = True
        pose = st.dress(cid, clip=clip, frame=frame, gear=False, prop=prop)
        if gear:
            for ob, row in self.gear.values():
                if row["class"] == cid:
                    self.poser.place(ob, row["part"], CF(p=tuple(row["offset"])), pose)
                    ob.hide_render = False
        bpy.context.view_layer.update()
        X = yaw_matrix(pos_rb, yaw_to_face(face_dir))
        self.freeze(X, cid)
        st.hide_all()
        for ob, row in self.gear.values():
            ob.hide_render = True

    def freeze(self, X, tag):
        dg = bpy.context.evaluated_depsgraph_get()
        rig = self.poser.rig
        skin = None
        cands = list(rig.parts.values()) + [ob for ob, _r in self.gear.values()] + list(self.stage.vox.values())
        for ob in cands:
            if ob.hide_render:
                continue
            ev = ob.evaluated_get(dg)
            me = bpy.data.meshes.new_from_object(ev, preserve_all_data_layers=True, depsgraph=dg)
            if ob in rig.parts.values():
                if skin is None:
                    img = rig.img.copy()
                    buf = np.empty(len(rig.img.pixels), np.float32)
                    rig.img.pixels.foreach_get(buf)
                    img.pixels.foreach_set(buf)
                    skin = ob.data.materials[0].copy()
                    for n in skin.node_tree.nodes:
                        if n.type == "TEX_IMAGE":
                            n.image = img
                me.materials.clear()
                me.materials.append(skin)
            cp = bpy.data.objects.new("Frz_%s_%s" % (tag, ob.name), me)
            cp.matrix_world = X @ ob.matrix_world
            self.scene.collection.objects.link(cp)
            self.made.append(cp)

    def clear(self):
        for ob in self.made:
            me = ob.data
            bpy.data.objects.remove(ob)
            if me.users == 0:
                bpy.data.meshes.remove(me)
        self.made = []


def load_gear(scene):
    man = json.load(open(os.path.join(GEAR_DIR, "gear-manifest.json"), encoding="utf-8"))
    with bpy.data.libraries.load(os.path.join(GEAR_DIR, "gear.blend"), link=False) as (src, dst):
        dst.objects = [r["key"] for r in man["pieces"]]
    mats = {}
    for sh in sorted({int(r.get("sheet", 1)) for r in man["pieces"]}):
        img = bpy.data.images.load(os.path.join(GEAR_DIR, "gear_atlas_%d.png" % sh), check_existing=True)
        img.colorspace_settings.name = "sRGB"
        mats[sh] = lit_material("GearSheet%d" % sh, img, rough=0.75)
    gear = {}
    for r in man["pieces"]:
        ob = bpy.data.objects[r["key"]]
        ob.data.materials.clear()
        ob.data.materials.append(mats[int(r.get("sheet", 1))])
        scene.collection.objects.link(ob)
        ob.hide_render = True
        gear[r["key"]] = (ob, r)
    return gear


# ─── Particles ───────────────────────────────────────────────────────────────


def interp(keys, f, default=0.0):
    if keys is None:
        return default
    if isinstance(keys, (int, float)):
        return float(keys)
    return float(np.interp(f, [k[0] for k in keys], [k[1] for k in keys]))


def colour_at(col, f):
    if isinstance(col, str):
        return lin(col)
    cs = [lin(k[1]) for k in col]
    return np.array([np.interp(f, [k[0] for k in col], [c[i] for c in cs]) for i in range(3)])


def rand_unit(rng):
    z = rng.random() * 2 - 1
    a = rng.random() * 2 * math.pi
    r = math.sqrt(1 - z * z)
    return np.array([r * math.cos(a), z, r * math.sin(a)])


def shape_offset(shape, rng):
    k = shape[0]
    if k == "sphere":
        return rand_unit(rng) * shape[1] * rng.random() ** (1 / 3)
    if k == "disc":
        a, rr = rng.random() * 2 * math.pi, shape[1] * math.sqrt(rng.random())
        return np.array([math.cos(a) * rr, 0.0, math.sin(a) * rr])
    if k == "ring":
        a = rng.random() * 2 * math.pi
        return np.array([math.cos(a) * shape[1], 0.0, math.sin(a) * shape[1]])
    if k == "cyl":
        a = rng.random() * 2 * math.pi
        return np.array([math.cos(a) * shape[1], rng.random() * shape[2], math.sin(a) * shape[1]])
    return np.zeros(3)


def direction(kind, spread, off, rng):
    if kind == "none":
        return np.zeros(3)
    if kind in ("up", "down"):
        th = math.radians(spread) * math.sqrt(rng.random())
        ph = rng.random() * 2 * math.pi
        d = np.array([math.sin(th) * math.cos(ph), math.cos(th), math.sin(th) * math.sin(ph)])
        if kind == "down":
            d[1] = -d[1]
        return d
    if kind == "sphere":
        return rand_unit(rng)
    h = np.array([off[0], 0.0, off[2]])
    if np.linalg.norm(h) < 1e-6:
        a = rng.random() * 2 * math.pi
        h = np.array([math.cos(a), 0.0, math.sin(a)])
    h /= np.linalg.norm(h)
    a = math.radians(spread) * rng.random()
    return h * math.cos(a) + np.array([0, 1.0, 0]) * math.sin(a)


class Emitter:
    """One EFFECTS emitter: its spawns between t0 and t1, every particle drawn once, then placed at any time."""

    def __init__(self, em, seed, origin, t0, t1, dirs, grid_n):
        self.tex, self.rate, self.life, self.burst, self.look = em
        self.origin, self.grid_n = origin, grid_n
        lk = self.look
        rng = np.random.default_rng(seed)
        times = []
        if self.burst:
            for ta in lk.get("emit_at", [0.0]):
                times += [ta] * self.burst
        if self.rate > 0:
            n = int(math.floor((t1 - t0) * self.rate))
            times += [t0 + (k + rng.random()) / self.rate for k in range(n)]
        lo, hi = (self.life if isinstance(self.life, (tuple, list)) else (self.life, self.life))
        sp = lk.get("speed", (0, 0))
        self.fps = lk.get("fps", 8)
        self.parts = []
        for ts in times:
            off = shape_offset(lk.get("shape", ("point",)), rng)
            d = direction(lk.get("dir", "none"), lk.get("spread", 0), off, rng)
            spin = lk.get("spin")
            self.parts.append({
                "ts": ts, "life": lo + (hi - lo) * rng.random(), "off": off,
                "v0": d * (sp[0] + (sp[1] - sp[0]) * rng.random()),
                "rot0": rng.random() * 360 if spin and spin[0] != spin[1] else (rng.random() * 360 if spin else 0.0),
                "spin": (spin[0] + (spin[1] - spin[0]) * rng.random()) if spin else 0.0, "phase": rng.random()})

    def at(self, t):
        lk = self.look
        g = np.array([0.0, lk.get("accel", 0.0), 0.0])
        k = lk.get("drag", 0.0)
        out = []
        n_frames = self.grid_n * self.grid_n
        for p in self.parts:
            a = t - p["ts"]
            if a < 0 or a >= p["life"]:
                continue
            f = a / p["life"]
            p0 = self.origin(p["ts"]) + p["off"]
            if k > 0:
                pos = p0 + g / k * a + (p["v0"] - g / k) * (1 - math.exp(-k * a)) / k
            else:
                pos = p0 + p["v0"] * a + 0.5 * g * a * a
            size = interp(lk.get("size"), f, 1.0)
            alpha = 1.0 - interp(lk.get("alpha"), f, 0.0)
            fb = lk.get("fb")
            if n_frames == 1 or not fb:
                idx = 0
            elif fb == "oneshot":
                idx = min(int(f * n_frames), n_frames - 1)
            else:
                idx = int(a * self.fps + p["phase"] * n_frames) % n_frames
            out.append({"pos": pos, "size": size, "alpha": alpha, "col": colour_at(lk.get("colour", "#FFFFFF"), f), "idx": idx,
                        "rot": p["rot0"] + p["spin"] * a, "le": lk.get("le", 0.0), "flat": lk.get("orient") == "flat",
                        "zoff": lk.get("zoff", 0.0), "aspect": lk.get("aspect", 1.0)})
        return out


class FxDraw:
    """Cards for the particles of one frame, one object per texture, faces sorted far to near."""

    def __init__(self, scene, manifest):
        self.scene = scene
        self.tex = {(r["style"], r["key"]): r for r in manifest["textures"]}
        self.mats, self.made = {}, []

    def grid_n(self, style, key):
        lay = self.tex[(style, key)].get("layout", "None")
        return 1 if lay == "None" else int(lay[4])

    def material(self, style, key, kind="flipbooks"):
        mk = (style, key)
        if mk not in self.mats:
            path = os.path.join(FX_DIR, self.tex[mk]["file"])
            img = bpy.data.images.load(path, check_existing=True)
            img.colorspace_settings.name = "sRGB"
            img.alpha_mode = "STRAIGHT"
            self.mats[mk] = fx_material("Fx_%s_%s" % (style, key), img, closest=False, repeat=kind != "flipbooks")
        return self.mats[mk]

    def cards(self, style, key, parts, cam):
        if not parts:
            return
        n = self.grid_n(style, key)
        cm = cam.matrix_world
        right, up, cpos = cm.col[0].to_3d().normalized(), cm.col[1].to_3d().normalized(), cm.col[3].to_3d()
        parts = sorted(parts, key=lambda q: -(bl(q["pos"]) - cpos).length)
        verts, faces, uvs, tints, les = [], [], [], [], []
        for q in parts:
            c = bl(q["pos"])
            if q["zoff"]:
                c = c + (cpos - c).normalized() * q["zoff"]  # ZOffset: toward the camera (+) or away (-)
            R, U = (Vector((1, 0, 0)), Vector((0, 1, 0))) if q["flat"] else (right, up)
            ph = math.radians(q["rot"])
            R2 = (R * math.cos(ph) + U * math.sin(ph)) * q["aspect"]  # aspect: Squash's width share
            U2 = -R * math.sin(ph) + U * math.cos(ph)
            h = q["size"] / 2
            i0 = len(verts)
            verts += [c - R2 * h - U2 * h, c + R2 * h - U2 * h, c + R2 * h + U2 * h, c - R2 * h + U2 * h]
            faces.append((i0, i0 + 1, i0 + 2, i0 + 3))
            col, row = q["idx"] % n, q["idx"] // n
            u0, u1 = col / n, (col + 1) / n
            v1, v0 = 1 - row / n, 1 - (row + 1) / n
            uvs += [(u0, v0), (u1, v0), (u1, v1), (u0, v1)]
            t = (*q["col"], max(0.0, min(1.0, q["alpha"])))
            tints += [t] * 4
            les += [q["le"]] * 4
        self.mesh("%s_%s" % (style, key), verts, faces, uvs, tints, les, self.material(style, key))

    def mesh(self, name, verts, faces, uvs, tints, les, mat):
        me = bpy.data.meshes.new("FxCards_" + name)
        me.from_pydata([tuple(v) for v in verts], [], faces)
        uv = me.uv_layers.new(name="UVMap")
        uv.data.foreach_set("uv", np.array(uvs, np.float32).reshape(-1))
        tc = me.color_attributes.new("tint", "FLOAT_COLOR", "CORNER")
        tc.data.foreach_set("color", np.array(tints, np.float32).reshape(-1))
        la = me.attributes.new("le", "FLOAT", "CORNER")
        la.data.foreach_set("value", np.array(les, np.float32))
        me.materials.append(mat)
        me.update()
        ob = bpy.data.objects.new("FxCards_" + name, me)
        if hasattr(ob, "visible_shadow"):
            ob.visible_shadow = False
        self.scene.collection.objects.link(ob)
        self.made.append(ob)

    def clear(self):
        for ob in self.made:
            me = ob.data
            bpy.data.objects.remove(ob)
            bpy.data.meshes.remove(me)
        self.made = []


# ─── The runner and the trail ribbon ─────────────────────────────────────────


def runner_path(age):
    """Where the runner was `age` seconds ago (running toward -Z at 16 studs a second, easing out of a slight curve)."""
    return np.array([1.8 * (1 - math.cos(5 * age)), 0.0, RUN_SPEED * age])


class Run:
    """A run that stopped `stopped` seconds ago (0: still running). pos(tau) is the root's ground point at time tau <= 0."""

    def __init__(self, stopped=0.0):
        self.stopped = stopped

    def age_on_path(self, tau):
        return max(0.0, -tau - self.stopped)

    def pos(self, tau):
        return runner_path(self.age_on_path(tau))

    def heading(self, tau):
        a = self.age_on_path(tau)
        p1, p0 = runner_path(a), runner_path(a + 0.01)
        d = p1 - p0
        return d / max(np.linalg.norm(d), 1e-6)

    def attach(self, tau, dy=0.0):
        """The trail attachment (0, dy, 0.5) on the HumanoidRootPart, in the world."""
        yaw = yaw_to_face(self.heading(tau))
        loc = np.array([math.sin(yaw) * 0.5, 0.0, math.cos(yaw) * 0.5])  # local +Z (behind) turned by yaw
        return self.pos(tau) + np.array([0, HRP_Y + dy, 0]) + loc

    def distance(self, tau):
        """Studs run up to time tau, counted back from now (for the Wrap texture: u = distance / TextureLength)."""
        a = self.age_on_path(tau)
        n = max(2, int(a * 200))
        s = np.linspace(0, a, n)
        pts = np.array([runner_path(x) for x in s])
        return 1000.0 - float(np.sum(np.linalg.norm(np.diff(pts, axis=0), axis=1)))


def ribbon(draw, run, row, cam, mat, today=False, steps=48):
    """The Trail: FaceCamera, WidthScale 1 -> 0, Transparency 0.2 -> 1 over Lifetime, Wrap texture along the distance run."""
    key, name, rarity, crates, c1, c2, mode, studs, life, le, status, set_, fn = row
    if today:
        life, le, width, wscale, alpha_k = fx.TODAY["lifetime"], 0.0, fx.TODAY["width"], fx.TODAY["widthScale"], fx.TODAY["alpha"]
    else:
        width, wscale, alpha_k = fx.TRAIL_WIDTH[rarity], fx.TRAIL_WIDTH_SCALE, fx.TRAIL_ALPHA
    cpos = cam.matrix_world.col[3].to_3d()
    pts = []
    for i in range(steps + 1):
        age = life * i / steps
        tau = -age
        top, bot = bl(run.attach(tau, width / 2)), bl(run.attach(tau, -width / 2))
        mid = (top + bot) / 2
        pts.append((age, mid, run.distance(tau)))
    verts, faces, uvs, tints, les = [], [], [], [], []
    tan_prev = Vector((0, 1, 0))
    for i, (age, mid, dist) in enumerate(pts):
        nb = pts[min(i + 1, len(pts) - 1)][1] - pts[max(i - 1, 0)][1]
        tan = nb.normalized() if nb.length > 1e-4 else tan_prev
        tan_prev = tan
        view = (mid - cpos).normalized()
        wdir = tan.cross(view)
        wdir = wdir.normalized() if wdir.length > 1e-6 else Vector((0, 0, 1))
        if wdir.z < 0:
            wdir = -wdir
        f = age / life
        half = width / 2 * interp(wscale, f, 1.0)
        verts += [mid + wdir * half, mid - wdir * half]
        u = dist / studs
        uvs += [(u, 1.0), (u, 0.0)]
        a = 1 - interp(alpha_k, f, 0.0)
        col = lin(c1) * (1 - f) + lin(c2) * f if today else np.ones(3)
        tints += [(*col, a), (*col, a)]
        les += [le, le]
    loops_uv, loops_t, loops_l = [], [], []
    for i in range(len(pts) - 1):
        a0, b0, a1, b1 = 2 * i, 2 * i + 1, 2 * i + 2, 2 * i + 3
        if (pts[i + 1][1] - pts[i][1]).length < 1e-5:
            continue
        faces.append((b0, b1, a1, a0))
        for vi in (b0, b1, a1, a0):
            loops_uv.append(uvs[vi])
            loops_t.append(tints[vi])
            loops_l.append(les[vi])
    if not faces:
        return
    draw.mesh("Trail_" + key, verts, faces, loops_uv, loops_t, loops_l, mat)


def white_material():
    img = image_from(np.ones((4, 4, 4)), "White")
    return fx_material("TrailToday", img, closest=False, repeat=True)


def beam(draw, use, style, t, cam, pos_rb=(0, 0, 0)):
    """Beam_Light for Win_Beam: a camera-facing column from the feet up, its Transparency over its seconds."""
    seconds = use["seconds"]
    f = t / seconds
    if f >= 1:
        return
    alpha = 1 - interp(use["alpha"], f, 0)
    cm = cam.matrix_world
    cpos = cm.col[3].to_3d()
    base = bl(pos_rb)
    up = Vector((0, 0, 1))
    side = up.cross((base - cpos)).normalized()
    hgt = use["height"]
    verts, faces, uvs = [], [], []
    k = 10
    for i in range(k + 1):
        y = hgt * i / k
        w = (use["width0"] + (use["width1"] - use["width0"]) * i / k) / 2
        c = base + up * y
        verts += [c + side * w, c - side * w]
        uvs += [(y / 8.0, 1.0), (y / 8.0, 0.0)]
    lu, lt, ll = [], [], []
    for i in range(k):
        a0, b0, a1, b1 = 2 * i, 2 * i + 1, 2 * i + 2, 2 * i + 3
        faces.append((b0, b1, a1, a0))
        for vi in (b0, b1, a1, a0):
            lu.append(uvs[vi])
            lt.append((1.0, 1.0, 1.0, alpha * (1 - 0.6 * (verts[vi] - base).z / hgt)))
            ll.append(use["le"])
    draw.mesh("Beam", verts, faces, lu, lt, ll, draw.material(style, use["texture"], kind="beams"))


# ─── Frames and strips ───────────────────────────────────────────────────────


def seed_of(*parts):
    return zlib.crc32("|".join(str(p) for p in parts).encode()) & 0x7FFFFFFF


def emitters_for(row, style, draw, origin_fn, t0, t1, direction):
    key, slot, name, rarity, crates, set_, scenes, dirs, ems = row
    out = []
    for i, em in enumerate(ems):
        n = draw.grid_n(style, em[0])
        out.append(Emitter(em, seed_of(key, direction, i), origin_fn(em[4]), t0, t1, dirs, n))
    return out


def draw_particles(draw, style, emitters, t, cam):
    by = {}
    for e in emitters:
        by.setdefault(e.tex, []).extend(e.at(t))
    n = 0
    for tex, parts in by.items():
        draw.cards(style, tex, parts, cam)
        n += len(parts)
    return n


def time_label(t):
    return (("%.2f" % t).rstrip("0").rstrip(".") if t else "0") + " S"


def strip(frames, labels, path):
    """Frames side by side, a dark bar under each with its label (kitlib's pixel font)."""
    bar = 34
    canvas = np.ones((H + bar, len(frames) * W + (len(frames) - 1) * 6, 3)) * np.array([0.09, 0.09, 0.11])
    for i, (img, lab) in enumerate(zip(frames, labels)):
        x = i * (W + 6)
        paste(canvas, img[..., :3] if img.shape[2] == 4 else img, x, 0)
        t = text_px(lab, 2, (1.0, 0.86, 0.55))
        paste(canvas, t, x + 8, H + 6)
    save_png(canvas, path)
    return canvas


def save_jpeg(rgb, path, quality=88):
    h, w = rgb.shape[:2]
    rgba = np.concatenate([rgb[..., :3], np.ones((h, w, 1))], axis=-1)[::-1].astype(np.float32)
    img = bpy.data.images.new("JpegWrite", w, h, alpha=False, float_buffer=False)
    img.colorspace_settings.name = "sRGB"
    img.pixels.foreach_set(rgba.reshape(-1))
    img.filepath_raw = path
    img.file_format = "JPEG"
    img.save(filepath=path, quality=quality)
    bpy.data.images.remove(img)
    q = quality
    while os.path.getsize(path) > 290_000 and q > 40:
        q -= 8
        img = bpy.data.images.new("JpegWrite", w, h, alpha=False, float_buffer=False)
        img.pixels.foreach_set(rgba.reshape(-1))
        img.file_format = "JPEG"
        img.save(filepath=path, quality=q)
        bpy.data.images.remove(img)
    return os.path.getsize(path)


class Board:
    def __init__(self, a, log):
        self.a, self.log = a, log
        kitlib.configure(CLASS_ORDER=CLASS_ORDER, GEAR=[])
        self.inv = parse_inputs()
        _px, rig_parts = parse_rig()
        bpy.ops.wm.read_factory_settings(use_empty=True)
        self.scene = scene = bpy.context.scene
        atlas_mod = import_module("make_atlas_for_fx", MAKE_ATLAS)
        vox_mod = atlas_mod.vox
        vox_models, _k, _kit = vox_mod.build_models()
        self.poser = Poser(atlas_mod, scene, rig_parts)
        self.stage = Stage(scene, self.poser, {}, {}, vox_mod, vox_models, self.inv, atlas_mod)
        self.stage.settings(W, H, samples=8 if a["draft"] else 24)
        scene.render.filter_size = 1.2
        self.gear = load_gear(scene)
        self.cast = Cast(scene, self.stage, self.poser, self.gear)
        self.sets = build_sets(scene)
        self.manifest = json.load(open(os.path.join(FX_DIR, "fx-manifest.json"), encoding="utf-8"))
        self.draw = FxDraw(scene, self.manifest)
        self.white = white_material()
        self.records = []

    def render(self, path):
        bpy.context.view_layer.update()
        img = self.stage.render(path)
        return img

    def finish_strip(self, d, key, frames, labels, meta):
        os.makedirs(OUT, exist_ok=True)
        png = os.path.join(OUT, "%s-%s.png" % (d, key))
        canvas = strip(frames, labels, png)
        jpg = os.path.join(self.a["board"], "img", "%s-%s.jpg" % (d, key))
        os.makedirs(os.path.dirname(jpg), exist_ok=True)
        size = save_jpeg(canvas, jpg)
        meta.update({"strip": os.path.relpath(png, GAME).replace("\\", "/"), "jpeg": "img/" + os.path.basename(jpg), "jpegBytes": size,
                     "labels": labels})
        self.records.append(meta)
        self.log("  %s %s: %d frames, %d KB" % (d, key, len(frames), size // 1024))

    # ── scenes ──

    def kill(self, d, row):
        style = STYLE_OF[d]
        key = row[0]
        cam = self.stage.cam
        frames, labels, counts = [], [], []
        spot = np.zeros(3)
        emitters = emitters_for(row, style, self.draw, lambda lk: (lambda ts, lk=lk: spot + np.array([lk.get("x", 0), lk.get("y", 0), lk.get("z", 0)])),
                                0.0, 0.0, d)
        show_set(self.sets, "arena", self.stage)
        for t in TIMES["KillFx"]:
            self.cast.clear()
            self.draw.clear()
            self.cast.pose("Brawler", (0, 0, 0.4), (0.8, 0, -1), clip="Death", frame=min(int(t * 30), self.poser.length("Death")), gear=False)
            self.cast.pose("Knight", (-4.8, 0, 2.2), (4.8, 0, -2.2), clip="Kill_Flex", frame=min(int(t * 30), self.poser.length("Kill_Flex")),
                           prop=True)
            self.stage.aim((3.4, 6.4, -10.8), (-1.0, 2.0, 0.8), fov_deg=44)
            bpy.context.view_layer.update()
            counts.append(draw_particles(self.draw, style, emitters, t, cam))
            p = os.path.join(OUT, "frames", d, "%s-%04d.png" % (key, int(t * 1000)))
            os.makedirs(os.path.dirname(p), exist_ok=True)
            frames.append(self.render(p))
            labels.append(time_label(t))
        self.finish_strip(d, key, frames, labels, {"effect": key, "slot": "KillFx", "direction": d, "times": TIMES["KillFx"],
                                                     "drawn": counts})

    def aura(self, d, row):
        style = STYLE_OF[d]
        key = row[0]
        cam = self.stage.cam
        frames, labels, counts = [], [], []
        feet = np.zeros(3)
        emitters = emitters_for(row, style, self.draw,
                                lambda lk: (lambda ts, lk=lk: feet + np.array([lk.get("x", 0), (HRP_Y if lk.get("at") == "root" else 0) + lk.get("y", 0),
                                                                               lk.get("z", 0)])), -8.0, 3.0, d)
        show_set(self.sets, "hub", self.stage)
        for t in TIMES["Aura"]:
            self.cast.clear()
            self.draw.clear()
            self.cast.pose("Forager", (0, 0, 0), (0.25, 0, -1), clip="Idle", frame=int(t * 30) % max(1, self.poser.length("Idle")))
            self.stage.aim((3.6, 5.0, -10.5), (0, 3.0, 0), fov_deg=36)
            bpy.context.view_layer.update()
            counts.append(draw_particles(self.draw, style, emitters, t, cam))
            p = os.path.join(OUT, "frames", d, "%s-%04d.png" % (key, int(t * 1000)))
            os.makedirs(os.path.dirname(p), exist_ok=True)
            frames.append(self.render(p))
            labels.append("LOOP " + time_label(t))
        self.finish_strip(d, key, frames, labels, {"effect": key, "slot": "Aura", "direction": d, "times": TIMES["Aura"], "drawn": counts})

    def win(self, d, row):
        style = STYLE_OF[d]
        key = row[0]
        cam = self.stage.cam
        frames, labels, counts = [], [], []
        feet = np.zeros(3)
        emitters = emitters_for(row, style, self.draw, lambda lk: (lambda ts, lk=lk: feet + np.array([lk.get("x", 0), lk.get("y", 0), lk.get("z", 0)])),
                                0.0, 0.0, d)
        show_set(self.sets, "arena", self.stage)
        n_dance = max(1, self.poser.length("Win_Dance1"))
        for t in TIMES["WinFx"]:
            self.cast.clear()
            self.draw.clear()
            self.cast.pose("Knight", (0, 0, 0), (0.2, 0, -1), clip="Win_Dance1", frame=int(t * 30) % n_dance)
            self.stage.aim((4.0, 5.6, -12.5), (0, 5.2, 0), fov_deg=52)
            bpy.context.view_layer.update()
            counts.append(draw_particles(self.draw, style, emitters, t, cam))
            if key in fx.BEAM_USES:
                beam(self.draw, fx.BEAM_USES[key], style, t, cam)
            p = os.path.join(OUT, "frames", d, "%s-%04d.png" % (key, int(t * 1000)))
            os.makedirs(os.path.dirname(p), exist_ok=True)
            frames.append(self.render(p))
            labels.append(time_label(t))
        self.finish_strip(d, key, frames, labels, {"effect": key, "slot": "WinFx", "direction": d, "times": TIMES["WinFx"], "drawn": counts})

    def trail(self, d, trow, prow):
        """Running (steady), then 0.3 s after stopping (the ribbon ages out)."""
        style = STYLE_OF[d] if d != "today" else None
        key = trow[0]
        cam = self.stage.cam
        frames, labels, counts = [], [], []
        show_set(self.sets, "arena", self.stage)
        for state, stopped in (("RUNNING", 0.0), ("STOPPED 0.3 S", 0.3)):
            run = Run(stopped)
            self.cast.clear()
            self.draw.clear()
            if stopped:
                self.cast.pose("Scout", run.pos(0), (0, 0, -1), clip="Idle", frame=0)
            else:
                self.cast.pose("Scout", run.pos(0), (0, 0, -1), clip="Run", frame=4)
            self.stage.aim((15.0, 6.2, -2.5), (0.8, 3.0, 5.2), fov_deg=44)
            bpy.context.view_layer.update()
            if d == "today":
                ribbon(self.draw, run, trow, cam, self.white, today=True)
            else:
                ribbon(self.draw, run, trow, cam, self.draw.material(style, key, kind="trails"))
            n = 0
            if prow:
                ems = emitters_for(prow, style, self.draw, lambda lk: (lambda ts, run=run: run.attach(ts, 0.0)), -2.0, 0.0, d)
                n = draw_particles(self.draw, style, ems, 0.0, cam)
            counts.append(n)
            p = os.path.join(OUT, "frames", d, "%s-%s.png" % (key, "run" if not stopped else "stop"))
            os.makedirs(os.path.dirname(p), exist_ok=True)
            frames.append(self.render(p))
            labels.append(state)
        return frames, labels, counts

    def swatch(self, d):
        """The direction's textures over the grass and the hall floor: the 10 trails, then each particle book's frames."""
        style = STYLE_OF[d]
        rows = [r for r in self.manifest["textures"] if r["style"] == style]
        Wc = 640
        parts = []
        grass, floor = hx(SETS["arena"]["grass"]), hx(SETS["hub"]["floor"])
        for r in rows:
            img = load_png(os.path.join(FX_DIR, r["file"]))
            if r["kind"] in ("trail", "beam"):
                half = img[::2, ::2]
                row = np.zeros((half.shape[0], Wc, 3))
                for i, g in enumerate((grass, floor)):
                    x0 = i * (half.shape[1] + 16)
                    row[:, x0 : x0 + half.shape[1]] = half[..., :3] * half[..., 3:4] + g * (1 - half[..., 3:4])
                lab = text_px(r["key"].replace("_", " "), 2, (1.0, 0.86, 0.55))
                pad = np.ones((lab.shape[0] + 6, Wc, 3)) * 0.09
                paste(pad, lab, 4, 3)
                parts += [pad, row]
        frames_rows = []
        for r in rows:
            if r["kind"] != "flipbook":
                continue
            img = load_png(os.path.join(FX_DIR, r["file"]))
            n = 1 if r["layout"] == "None" else int(r["layout"][4])
            pick = list(range(n * n)) if n <= 2 else [0, 3, 6, 9, 12, 15]
            cells = [img[(k // n) * 128 : (k // n + 1) * 128, (k % n) * 128 : (k % n + 1) * 128] for k in pick]
            row = np.ones((64 + 22, Wc, 3)) * 0.09
            for i, cimg in enumerate(cells):
                c = cimg[::2, ::2]
                x0 = 230 + i * 68
                g = grass if i % 2 == 0 else np.array([0.18, 0.15, 0.13])
                row[0:64, x0 : x0 + 64] = c[..., :3] * c[..., 3:4] + g * (1 - c[..., 3:4])
            lab = text_px(r["key"].replace("_", " "), 2, (1.0, 0.86, 0.55))
            paste(row, lab, 4, 20)
            lay = text_px(r["layout"], 1, (0.8, 0.8, 0.8))
            paste(row, lay, 4, 52)
            frames_rows.append(row)
        canvas = np.concatenate(parts + frames_rows, axis=0)
        png = os.path.join(OUT, "%s-textures.png" % d)
        save_png(canvas, png)
        jpg = os.path.join(self.a["board"], "img", "%s-textures.jpg" % d)
        size = save_jpeg(canvas, jpg, quality=84)
        self.records.append({"effect": "textures", "direction": d, "strip": os.path.relpath(png, GAME).replace("\\", "/"),
                             "jpeg": "img/" + os.path.basename(jpg), "jpegBytes": size})
        self.log("  %s textures: %d KB" % (d, size // 1024))


HERO = [("Trail_Void", "run", "VOID TRAIL, RUNNING"), ("Kill_Star", "0300", "STARBURST KILLFX, 0.3 S"), ("Aura_Void", "1400", "VOID RING AURA")]


def hero(board, log):
    """A beside B at the same moment, from frames already rendered (--only hero, after both directions ran)."""
    gap, bar = 6, 30
    head = np.ones((bar, 2 * W + gap, 3)) * 0.09
    for i, txt in enumerate(("A  CRISP CUT", "B  GLOW FORGE")):
        paste(head, text_px(txt, 2, (1.0, 0.86, 0.55)), i * (W + gap) + 8, 6)
    rows = [head]
    for key, tag, cap in HERO:
        row = np.ones((H + bar, 2 * W + gap, 3)) * 0.09
        for i, d in enumerate("AB"):
            img = load_png(os.path.join(OUT, "frames", d, "%s-%s.png" % (key, tag)))
            paste(row, img[..., :3], i * (W + gap), 0)
        paste(row, text_px(cap, 2, (0.85, 0.85, 0.85)), 8, H + 6)
        rows.append(row)
    canvas = np.concatenate(rows, axis=0)
    save_png(canvas, os.path.join(OUT, "hero.png"))
    size = save_jpeg(canvas, os.path.join(board, "img", "hero.jpg"), quality=88)
    log("hero: %d KB" % (size // 1024))


# ─── Mythic mode (Slices 10-11): each Mythic hat or cape worn, its effect simulated over time ──────────────────────
#
#   ... -- --mythic all|<effect keys> [--draft] [--board <folder>] [--clips 0|1]
# reads art/kit/fx/mythic/mythic-manifest.json (make_fx_tex.py --mythic) beside F0's manifest, and the hosts copied to
# art/kit/fx/mythic/hosts/ (hosts-manifest.json: the FBX, the sheet and the manifest row of each host; never art/kit/wear).
# Per effect: a loop strip (6 frames, 0.4 s apart), views (no effect, hub front or back, hub 3/4, walking), a far shot from
# 30 studs beside two plain players, a match frame with class gear and the LOD rule (you and the nearest wearer at the quiet
# tier, a third wearer off), and with --clips 1 a 3.5 s MP4 (12 fps, VSE image strip to FFMPEG H.264, no audio).
# Frames: art/kit/fx/mythic/board/frames/<effect>/; strips and records: art/kit/fx/mythic/board/; JPEG and MP4:
# <board>/img/ (default reports/v1/wardrobe-art/mythic-board).
# The simulation adds to F0's what a Mythic row needs: an attachment on a part that moves with the pose (the hat on the
# head's seat, a cape row on its hinge: make_wear's hinge() law, rows read from the host's drape), an orbit (the client
# loop moving the attachment round a circle), LockedToPart (the particle rides the attachment's frame), VelocityInheritance
# (the character's velocity at the spawn) and VelocityParallel (the card's up along the velocity across the view). A host
# that is not in hosts/ yet (W1_Hat_PrismHalo before the wearables run) is skipped and recorded as pending.
# Round 2: spawns come at a steady interval (one random phase per emitter), as Roblox emits; a Rotation range with RotSpeed keeps
# its range; the far shot is a phone's own frame (PHONE at PHONE_FOV from 30 studs) plus its middle enlarged pixel for pixel.

MYTHIC_FX = os.path.join(FX_DIR, "mythic")
HOSTS_DIR = os.path.join(MYTHIC_FX, "hosts")
MYTHIC_OUT = os.path.join(MYTHIC_FX, "board")
MYTHIC_BOARD = os.path.join(GAME, "reports", "v1", "wardrobe-art", "mythic-board")
MYTHIC_CLASS = {"Mythic_FlameHalo": "Brawler", "Mythic_PrismHalo": "Medic", "Mythic_Starfall": "Scout", "Mythic_Void": "Knight"}
# Legendary mode (... -- --legendary all|<keys>): the same machinery on fx.LEGENDARY, hosts from art/kit/fx/legendary/hosts/,
# frames to art/kit/fx/legendary/board/, JPEG and MP4 to reports/v1/wardrobe-art/legendary-board/img/, plus the tier row and
# the approved Mythic counterparts' media copied (not redrawn) from the Mythic board.
LEGENDARY_FX = os.path.join(FX_DIR, "legendary")
LEGENDARY_OUT = os.path.join(LEGENDARY_FX, "board")
LEGENDARY_BOARD = os.path.join(GAME, "reports", "v1", "wardrobe-art", "legendary-board")
LEGENDARY_CLASS = {"Legendary_Crown": "Knight", "Legendary_EmberLantern": "Miner", "Legendary_Phoenix": "Forager", "Legendary_Thunder": "Tank"}
LEGENDARY_PAIRS = {"Legendary_Crown": "Mythic_PrismHalo", "Legendary_EmberLantern": "Mythic_FlameHalo",
                   "Legendary_Phoenix": "Mythic_Starfall", "Legendary_Thunder": "Mythic_Void"}
LOOP_TIMES = [0.0, 0.4, 0.8, 1.2, 1.6, 2.0]
WALK = {"clip": "Walk", "speed": 10.0, "amp": 20.0}  # w0-spec: the cape swings about 20 degrees walking
MATCH_RUN = {"clip": "Run", "speed": 16.0, "amp": 60.0}  # Config WalkSpeed 16, the running swing
CLIP_FPS, CLIP_SECONDS = 12, 3.5
PHONE, PHONE_FOV = (844, 390), 70  # a landscape phone screen and Roblox's default 70 degree vertical view
PHONE_CROP, PHONE_ZOOM = (266, 133), 3  # the middle of the phone frame, enlarged pixel for pixel
WARM = 8.0  # seconds of spawns before t = 0, so a loop is at its steady state


def np4(M):
    return np.array([list(r) for r in M], dtype=float)


BM_N = np4(Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1))))  # Roblox (X, Y, Z) -> Blender (X, -Z, Y)
BM_INV_N = np.linalg.inv(BM_N)


def m4(R=None, p=(0, 0, 0)):
    M = np.eye(4)
    if R is not None:
        M[:3, :3] = R
    M[:3, 3] = p
    return M


def rx_turn(a):
    """make_wear's _turn as a matrix: +a swings a point below the pivot back, toward +Z (away from the body)."""
    c, s = math.cos(a), math.sin(a)
    return np.array([[1, 0, 0], [0, c, s], [0, -s, c]], dtype=float)


def emission_material(name, img, strength=1.05):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    em = nt.nodes.new("ShaderNodeEmission")
    em.inputs[1].default_value = strength
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = img
    tex.interpolation = "Linear"
    tex.extension = "EXTEND"
    nt.links.new(tex.outputs["Color"], em.inputs[0])
    nt.links.new(em.outputs[0], out.inputs[0])
    return m


class Hosts:
    """The Mythic hosts from art/kit/fx/mythic/hosts: each a base mesh and its _Glow mesh in the seat frame (Blender axes),
    placed on a pose like the gear; capes hinged by rows (make_wear.hinge's law) and cached per swing."""

    def __init__(self, scene, log, hosts_dir=HOSTS_DIR):
        self.scene, self.rows, self.objs, self.bent, self.spin = scene, {}, {}, {}, set()
        man = json.load(open(os.path.join(hosts_dir, "hosts-manifest.json"), encoding="utf-8"))
        by_fbx = {}
        for key, h in man["hosts"].items():
            if os.path.exists(os.path.join(hosts_dir, h["fbx"])):
                by_fbx.setdefault(h["fbx"], []).append(key)
                self.rows[key] = dict(h["piece"], sheetFile=h["sheetFile"])
        mats = {}
        for fbx, keys in by_fbx.items():
            before = set(bpy.data.objects)
            bpy.ops.import_scene.fbx(filepath=os.path.join(hosts_dir, fbx))
            new = [o for o in bpy.data.objects if o not in before]
            bpy.context.view_layer.update()
            for ob in new:
                base = ob.name.split(".")[0]
                key = base[:-5] if base.endswith(("_Glow", "_Spin")) else base
                if ob.type == "MESH" and key in keys:
                    row = self.rows[key]
                    sheet = row["sheetFile"]
                    if sheet not in mats:
                        img = bpy.data.images.load(os.path.join(hosts_dir, sheet), check_existing=True)
                        img.colorspace_settings.name = "sRGB"
                        mats[sheet] = (lit_material("Host_" + sheet, img, rough=0.6), emission_material("HostGlow_" + sheet, img))
                    me = ob.data.copy()
                    me.transform(ob.matrix_world)
                    me.materials.clear()
                    glow = base.endswith("_Glow")
                    me.materials.append(mats[sheet][1] if glow else mats[sheet][0])
                    cp = bpy.data.objects.new("Host_" + base, me)
                    scene.collection.objects.link(cp)
                    cp.hide_render = True
                    self.objs.setdefault(key, []).append(cp)
                    if base.endswith("_Spin"):
                        self.spin.add(cp.name)  # the Prism Halo's crystals: turned about the seat's up axis by time
            for ob in new:
                me = ob.data if ob.type == "MESH" else None
                bpy.data.objects.remove(ob)
                if me is not None and me.users == 0:
                    bpy.data.meshes.remove(me)
        for key, obs in self.objs.items():
            row = self.rows[key]
            pts = np.concatenate([self.rb_verts(o) for o in obs])
            lo, hi = pts.min(axis=0), pts.max(axis=0)
            dsize = float(np.abs((hi - lo) - np.array(row["size"])).max())
            dcen = float(np.abs((hi + lo) / 2 - np.array(row["centre"])).max())
            log("  host %s: %d meshes, size off %.3f, centre off %.3f (the manifest's box)" % (key, len(obs), dsize, dcen))
            if dsize > 0.02 or dcen > 0.03:
                raise RuntimeError("host %s does not match its manifest row (size %.3f, centre %.3f)" % (key, dsize, dcen))
            if row["kind"] == "Cape":
                self.prepare_cape(key, pts)

    @staticmethod
    def rb_verts(ob):
        co = np.empty(len(ob.data.vertices) * 3)
        ob.data.vertices.foreach_get("co", co)
        co = co.reshape(-1, 3)
        return np.stack([co[:, 0], co[:, 2], -co[:, 1]], axis=1)

    def prepare_cape(self, key, pts):
        row = self.rows[key]
        off = np.array(row["offset"])
        piv = [np.array(d["pivot"]) - off for d in row["drape"]]
        row["_piv"], row["_len"] = piv, [d["length"] for d in row["drape"]]
        row["_length"] = max(1e-6, -float(pts[:, 1].min()))
        row["_vrow"] = {}
        for ob in self.objs[key]:
            me = ob.data
            n = len(me.vertices)
            parent = list(range(n))

            def find(i):
                while parent[i] != i:
                    parent[i] = parent[parent[i]]
                    i = parent[i]
                return i
            for poly in me.polygons:
                vs = list(poly.vertices)
                for v in vs[1:]:
                    a_, b_ = find(vs[0]), find(v)
                    if a_ != b_:
                        parent[b_] = a_
            rb = self.rb_verts(ob)
            roots = np.array([find(i) for i in range(n)])
            vrow = np.zeros(n, dtype=int)
            for r in np.unique(roots):
                sel = roots == r
                cy = float(rb[sel, 1].mean())
                k = -1
                if cy <= piv[0][1] - 0.12:
                    k = 0
                    for kk in range(len(piv) - 1, -1, -1):
                        if cy <= piv[kk][1]:
                            k = kk
                            break
                vrow[sel] = k
            row["_vrow"][ob.name] = vrow

    def hinge(self, key, amp):
        """(ang, moved) per row for a swing of amp degrees at the hem (make_wear.hinge)."""
        row = self.rows[key]
        piv, L, length = row["_piv"], row["_len"], row["_length"]
        ang = [math.radians(amp) * min(1.0, (-piv[k][1] + L[k] / 2) / length) ** 1.6 for k in range(len(piv))]
        moved = [piv[0].copy()]
        for k in range(1, len(piv)):
            moved.append(rx_turn(ang[k - 1]) @ (piv[k] - piv[k - 1]) + moved[k - 1])
        return ang, moved

    def row_matrix(self, key, k, amp):
        """Row k's frame (origin its hinge pivot at rest) in the cape's seat frame, swung by amp."""
        ang, moved = self.hinge(key, amp)
        return m4(rx_turn(ang[k]), moved[k])

    def objects(self, key, amp=0.0):
        row = self.rows[key]
        if row["kind"] != "Cape" or abs(amp) < 1e-6:
            return self.objs[key]
        tag = (key, round(amp, 2))
        if tag in self.bent:
            return self.bent[tag]
        ang, moved = self.hinge(key, amp)
        piv = row["_piv"]
        out = []
        for ob in self.objs[key]:
            rb = self.rb_verts(ob)
            vrow = row["_vrow"][ob.name]
            for k in range(len(piv)):
                sel = vrow == k
                rb[sel] = (rx_turn(ang[k]) @ (rb[sel] - piv[k]).T).T + moved[k]
            me = ob.data.copy()
            me.vertices.foreach_set("co", np.stack([rb[:, 0], -rb[:, 2], rb[:, 1]], axis=1).reshape(-1))
            me.update()
            cp = bpy.data.objects.new("%s_%+d" % (ob.name, int(amp)), me)
            self.scene.collection.objects.link(cp)
            cp.hide_render = True
            out.append(cp)
        self.bent[tag] = out
        return out

    def hide(self):
        for obs in list(self.objs.values()) + list(self.bent.values()):
            for ob in obs:
                ob.hide_render = True


class MythicCast(Cast):
    """Cast with the hosts: a hat replaces the class's Head gear; a cape hangs from the cape joint, swung by amp."""

    def __init__(self, scene, stage, poser, gear, hosts):
        super().__init__(scene, stage, poser, gear)
        self.hosts = hosts
        self.extra = []

    def pose_with(self, cid, pos_rb, face_dir, clip=None, frame=0, gear=False, keys=(), amp=0.0, t=0.0):
        st = self.stage
        for ob, row in self.gear.values():
            ob.hide_render = True
        self.hosts.hide()
        pose = st.dress(cid, clip=clip, frame=frame, gear=False)
        hat_on = any(self.hosts.rows[k]["kind"] == "Hat" for k in keys)
        if gear:
            for ob, row in self.gear.values():
                if row["class"] == cid and not (hat_on and row["slot"] == "Head"):
                    self.poser.place(ob, row["part"], CF(p=tuple(row["offset"])), pose)
                    ob.hide_render = False
        self.extra = []
        for k in keys:
            row = self.hosts.rows[k]
            for ob in self.hosts.objects(k, amp if row["kind"] == "Cape" else 0.0):
                cf = CF(p=tuple(row["offset"]))
                if ob.name in self.hosts.spin:
                    a_ = 2 * math.pi * t / row.get("spin", {}).get("secondsPerTurn", 18.0)
                    cf = cf * CF(R=[[math.cos(a_), 0, math.sin(a_)], [0, 1, 0], [-math.sin(a_), 0, math.cos(a_)]])
                self.poser.place(ob, row["part"], cf, pose)
                ob.hide_render = False
                self.extra.append(ob)
        bpy.context.view_layer.update()
        self.freeze(yaw_matrix(pos_rb, yaw_to_face(face_dir)), cid)
        st.hide_all()
        self.hosts.hide()
        for ob, row in self.gear.values():
            ob.hide_render = True

    def freeze(self, X, tag):
        dg = bpy.context.evaluated_depsgraph_get()
        rig = self.poser.rig
        skin = None
        cands = list(rig.parts.values()) + [ob for ob, _r in self.gear.values()] + list(self.stage.vox.values()) + list(self.extra)
        for ob in cands:
            if ob.hide_render:
                continue
            ev = ob.evaluated_get(dg)
            me = bpy.data.meshes.new_from_object(ev, preserve_all_data_layers=True, depsgraph=dg)
            if ob in rig.parts.values():
                if skin is None:
                    img = rig.img.copy()
                    buf = np.empty(len(rig.img.pixels), np.float32)
                    rig.img.pixels.foreach_get(buf)
                    img.pixels.foreach_set(buf)
                    skin = ob.data.materials[0].copy()
                    for n in skin.node_tree.nodes:
                        if n.type == "TEX_IMAGE":
                            n.image = img
                me.materials.clear()
                me.materials.append(skin)
            cp = bpy.data.objects.new("Frz_%s_%s" % (tag, ob.name), me)
            cp.matrix_world = X @ ob.matrix_world
            self.scene.collection.objects.link(cp)
            self.made.append(cp)


class Wearer:
    """A character wearing a host: where it stands and moves, its clip and swing; frames of its parts at any time."""

    def __init__(self, board, cid, key, pos=(0, 0, 0), face=(0, 0, -1), clip="Idle", speed=0.0, amp=0.0, gear=False, tier="full"):
        self.b, self.cid, self.key = board, cid, key
        self.pos0, self.face = np.array(pos, float), np.array(face, float)
        self.clip, self.speed, self.amp, self.gear, self.tier = clip, speed, amp, gear, tier
        self.n_frames = max(1, board.poser.length(clip))
        f = self.face / max(np.linalg.norm(self.face), 1e-6)
        self.vel = f * speed

    def pos(self, t):
        return self.pos0 + self.vel * t

    def frame_no(self, t):
        return int(math.floor(t * 30)) % self.n_frames

    def X(self, t):
        return BM_INV_N @ np4(yaw_matrix(self.pos(t), yaw_to_face(self.face))) @ BM_N

    def parent(self, t, name):
        """The 4x4 (Roblox world) of an attachment parent: "Hat" (the hat seat on the head) or "RowN" (cape row N-1)."""
        row = self.b.hosts.rows[self.key]
        pose = self.b.poser.pose(self.clip, self.frame_no(t))
        M = self.X(t) @ pose[row["part"]] @ m4(None, row["offset"])
        if name.startswith("Row"):
            M = M @ self.b.hosts.row_matrix(self.key, int(name[3:]) - 1, self.amp)
        return M

    def show(self, t):
        self.b.cast.pose_with(self.cid, self.pos(t), self.face, clip=self.clip, frame=self.frame_no(t), gear=self.gear, keys=(self.key,),
                              amp=self.amp, t=t)


def spread_dir(d, spread, rng):
    sx, sy = spread if isinstance(spread, (tuple, list)) else (spread, spread)
    if not sx and not sy:
        return d
    e1 = np.cross(d, [0.0, 0.0, 1.0])
    if np.linalg.norm(e1) < 1e-3:
        e1 = np.cross(d, [1.0, 0.0, 0.0])
    e1 /= np.linalg.norm(e1)
    e2 = np.cross(d, e1)
    a, b = math.radians(sx) * (2 * rng.random() - 1), math.radians(sy) * (2 * rng.random() - 1)
    out = d + math.tan(a) * e1 + math.tan(b) * e2
    return out / np.linalg.norm(out)


class MythicEmitter:
    """One Mythic emitter on a wearer: spawns from -WARM to t1 at the tier's rate, each particle drawn once, placed at any t."""

    def __init__(self, em, att, wearer, seed, t1, grid_n, tier="full", low=False):
        self.tex, rate, self.life, _burst, self.look = em
        lk = self.look
        r = rate if tier == "full" else lk.get("quiet", 0.0)
        if low:
            r *= 0.5
        self.att, self.w, self.grid_n = att, wearer, grid_n
        self.fps = lk.get("fps", 8)
        self.lock = bool(lk.get("lock"))
        rng = np.random.default_rng(seed)
        phase = rng.random()  # Roblox emits at a steady interval (1 / Rate); one random phase per emitter
        times = [-WARM + (k + phase) / r for k in range(int((t1 + WARM) * r))] if r > 0 else []
        lo, hi = self.life if isinstance(self.life, (tuple, list)) else (self.life, self.life)
        sp = lk.get("speed", (0, 0))
        self.parts = []
        orbit = att.get("orbit")
        for ts in times:
            pos_l = np.array(att["pos"], float)
            radial = None
            if orbit:
                th = math.radians(orbit["degs"]) * ts + orbit.get("phase", 0.0)
                radial = np.array([math.cos(th), 0.0, math.sin(th)]) if orbit["plane"] == "xz" else np.array([math.cos(th), math.sin(th), 0.0])
                pos_l = pos_l + radial * orbit["r"]
            d = self.direction(lk, radial, orbit, rng)
            d = spread_dir(d, lk.get("spread", 0), rng) if np.linalg.norm(d) > 0 and lk.get("dir") != "sphere" else d
            speed = sp[0] + (sp[1] - sp[0]) * rng.random()
            spin = lk.get("spin")
            rot = lk.get("rot")
            p = {"ts": ts, "life": lo + (hi - lo) * rng.random(), "phase": rng.random(),
                 "rot0": (rot[0] + (rot[1] - rot[0]) * rng.random()) if rot else (rng.random() * 360 if spin else 0.0),
                 "spin": (spin[0] + (spin[1] - spin[0]) * rng.random()) if spin else 0.0}
            if self.lock:
                p["p0"], p["v0"] = pos_l, d * speed
            else:
                P = wearer.parent(ts, att["parent"])
                p["p0"] = (P @ np.append(pos_l, 1.0))[:3]
                p["v0"] = P[:3, :3] @ (d * speed) + lk.get("inherit", 0.0) * wearer.vel
            self.parts.append(p)

    @staticmethod
    def direction(lk, radial, orbit, rng):
        kind, tilt = lk.get("dir", "none"), math.radians(lk.get("tilt", 0.0))
        if kind == "up":
            return np.array([0.0, 1.0, 0.0])
        if kind == "down":
            return np.array([0.0, -math.cos(tilt), math.sin(tilt)])
        if kind == "back":
            return np.array([0.0, math.sin(tilt), math.cos(tilt)])
        if kind in ("out", "in"):
            up = np.array([0.0, 1.0, 0.0]) if orbit["plane"] == "xz" else np.array([0.0, 0.0, 1.0])
            d = radial * math.cos(tilt) + up * math.sin(tilt)
            return d if kind == "out" else -radial * math.cos(tilt) + up * math.sin(tilt)
        if kind == "sphere":
            return rand_unit(rng)
        return np.zeros(3)

    def at(self, t):
        lk = self.look
        g = np.array([0.0, lk.get("accel", 0.0), 0.0])
        k = lk.get("drag", 0.0)
        n_frames = self.grid_n * self.grid_n
        out = []
        P_now = self.w.parent(t, self.att["parent"]) if self.lock else None
        for p in self.parts:
            a = t - p["ts"]
            if a < 0 or a >= p["life"]:
                continue
            f = a / p["life"]
            if k > 0:
                disp = g / k * a + (p["v0"] - g / k) * (1 - math.exp(-k * a)) / k
                vel = g / k + (p["v0"] - g / k) * math.exp(-k * a)
            else:
                disp = p["v0"] * a + 0.5 * g * a * a
                vel = p["v0"] + g * a
            if self.lock:
                pos = (P_now @ np.append(p["p0"] + disp, 1.0))[:3]
                vel = P_now[:3, :3] @ vel
            else:
                pos = p["p0"] + disp
            fb = lk.get("fb")
            if n_frames == 1 or not fb:
                idx = 0
            elif fb == "oneshot":
                idx = min(int(f * n_frames), n_frames - 1)
            else:
                idx = int(a * self.fps + p["phase"] * n_frames) % n_frames
            out.append({"pos": pos, "size": interp(lk.get("size"), f, 1.0), "alpha": 1.0 - interp(lk.get("alpha"), f, 0.0),
                        "col": colour_at(lk.get("colour", "#FFFFFF"), f), "idx": idx, "rot": p["rot0"] + p["spin"] * a,
                        "le": lk.get("le", 0.0), "flat": lk.get("orient") == "flat", "zoff": lk.get("zoff", 0.0), "aspect": 1.0,
                        "vel": vel, "vpar": lk.get("orient") == "vpar"})
        return out


class MythicDraw(FxDraw):
    """FxDraw with the Mythic textures and VelocityParallel cards (the card's up along the velocity, across the view)."""

    def __init__(self, scene, manifest, mythic_manifest):
        super().__init__(scene, manifest)
        for r in mythic_manifest["textures"]:
            self.tex[(r["style"], r["key"])] = r

    def cards(self, style, key, parts, cam):
        if not parts:
            return
        n = self.grid_n(style, key)
        cm = cam.matrix_world
        right, up, cpos = cm.col[0].to_3d().normalized(), cm.col[1].to_3d().normalized(), cm.col[3].to_3d()
        parts = sorted(parts, key=lambda q: -(bl(q["pos"]) - cpos).length)
        verts, faces, uvs, tints, les = [], [], [], [], []
        for q in parts:
            c = bl(q["pos"])
            view = (c - cpos).normalized()
            if q["zoff"]:
                c = c - view * q["zoff"]  # ZOffset: toward the camera (+) or away (-)
            R, U = right, up
            if q.get("vpar"):
                v = bl(q["vel"])
                u = v - view * v.dot(view)
                if u.length > 1e-5:
                    U = u.normalized()
                    R = view.cross(U).normalized()
            ph = 0.0 if q.get("vpar") else math.radians(q["rot"])
            R2 = R * math.cos(ph) + U * math.sin(ph)
            U2 = -R * math.sin(ph) + U * math.cos(ph)
            h = q["size"] / 2
            i0 = len(verts)
            verts += [c - R2 * h - U2 * h, c + R2 * h - U2 * h, c + R2 * h + U2 * h, c - R2 * h + U2 * h]
            faces.append((i0, i0 + 1, i0 + 2, i0 + 3))
            col, row = q["idx"] % n, q["idx"] // n
            u0, u1 = col / n, (col + 1) / n
            v1, v0 = 1 - row / n, 1 - (row + 1) / n
            uvs += [(u0, v0), (u1, v0), (u1, v1), (u0, v1)]
            tints += [(*q["col"], max(0.0, min(1.0, q["alpha"])))] * 4
            les += [q["le"]] * 4
        self.mesh("%s_%s" % (style, key), verts, faces, uvs, tints, les, self.material(style, key))


class MythicBoard(Board):
    def __init__(self, a, log, tier="mythic"):
        super().__init__(a, log)
        self.tier = tier
        self.mman = json.load(open(os.path.join(MYTHIC_FX, "mythic-manifest.json"), encoding="utf-8"))
        if tier == "legendary":
            lman = json.load(open(os.path.join(LEGENDARY_FX, "legendary-manifest.json"), encoding="utf-8"))
            self.draw = MythicDraw(self.scene, self.manifest, {"textures": self.mman["textures"] + lman["textures"]})
            self.hosts = Hosts(self.scene, log, os.path.join(LEGENDARY_FX, "hosts"))
            self.out, self.prefix, self.classes = LEGENDARY_OUT, "legendary", LEGENDARY_CLASS
        else:
            self.draw = MythicDraw(self.scene, self.manifest, self.mman)
            self.hosts = Hosts(self.scene, log)
            self.out, self.prefix, self.classes = MYTHIC_OUT, "mythic", MYTHIC_CLASS
        if fx.frozen_tiers().get(tier):  # approved: a rerun's working frames go beside its own board, never over the approved ones
            self.out = os.path.join(a["board"], "frames-work")
        self.cast =MythicCast(self.scene, self.stage, self.poser, self.gear, self.hosts)
        self.style = STYLE_OF[a.get("dir", "B")[0]] if a.get("dir", "AB") in ("A", "B") else "soft"
        self.records = []

    def emitters(self, row, wearer, t1, tier="full", low=False):
        key, host, item, kind, name, what, att, ems = row
        out = []
        for i, em in enumerate(ems):
            if tier != "full" and not em[4].get("quiet"):
                continue
            out.append(MythicEmitter(em, att[em[4]["at"]], wearer, seed_of(key, i, wearer.cid, tuple(wearer.pos0)), t1,
                                     self.draw.grid_n(self.style, em[0]), tier=tier, low=low))
        return out

    def shot(self, row, folder, name, wearers, t, cam, look, fov, setname="hub", extras=()):
        """Render the wearers (each with its emitters, or none when its tier is off) at time t; extras: plain characters."""
        self.cast.clear()
        self.draw.clear()
        show_set(self.sets, setname, self.stage)
        for w, _ems in wearers:
            w.show(t)
        for cid, pos, face, clip in extras:
            self.cast.pose(cid, pos, face, clip=clip, frame=int(t * 30) % max(1, self.poser.length(clip)), gear=False)
        self.stage.aim(cam, look, fov_deg=fov)
        bpy.context.view_layer.update()
        n = 0
        for _w, ems in wearers:
            n += draw_particles(self.draw, self.style, ems, t, self.stage.cam)
        self.visible = self.count_visible([e for _w, ems in wearers for e in ems], t)
        p = os.path.join(self.out, "frames", folder, name + ".png")
        os.makedirs(os.path.dirname(p), exist_ok=True)
        self.drawn = n
        return self.render(p), self.visible  # the count each record keeps: effect particles visible in the frame

    def effect(self, row, clips=False):
        key, host, item, kind, name, what, att, ems = row
        cid = self.classes[key]
        hat = kind == "Hat"
        log = self.log
        rec = {"effect": key, "host": host, "name": name, "style": self.style, "images": {}}
        if host not in self.hosts.rows:
            rec["pending"] = "host %s is not in art/kit/fx/%s/hosts yet" % (host, self.tier)
            self.records.append(rec)
            log("  %s: pending (%s)" % (key, rec["pending"]))
            return
        # cameras round a character at the origin facing -Z (its front)
        if hat:
            cams = {"front": ((0.0, 7.4, -11.0), (0, 6.9, 0), 36), "q": ((-6.4, 8.0, -8.4), (0, 6.9, 0), 36),
                    "walk": ((-7.8, 7.0, -6.5), (0, 6.2, 1.0), 42)}
            far = ((-11.0, 9.0, -28.0), (0, 4.6, 0), 40)
        else:
            # a cape wearer faces the hall's wall (+Z), so its back and the cameras are on the open side (-Z)
            cams = {"front": ((0.0, 4.8, -10.5), (0, 3.5, 0), 36), "q": ((-6.5, 5.4, -8.0), (0, 3.6, 0), 36),
                    "walk": ((-8.0, 5.0, -6.5), (0, 3.4, -1.2), 42)}
            far = ((-11.0, 8.0, -28.0), (0, 3.8, 0), 40)
        face = (0, 0, -1) if hat else (0, 0, 1)
        t_end = max(LOOP_TIMES) + CLIP_SECONDS + 0.5
        # 1 the loop strip (hub idle, 3/4)
        w = Wearer(self, cid, host, face=face)
        ems_ = self.emitters(row, w, t_end)
        frames, labels, counts = [], [], []
        for t in LOOP_TIMES:
            img, n = self.shot(row, key, "loop-%04d" % int(t * 1000), [(w, ems_)], t, *cams["q"], setname="hub")
            frames.append(img)
            labels.append("LOOP " + time_label(t))
            counts.append(n)
        self.finish(rec, key, "loop", frames, labels, counts)
        # 1b the same loop in F0's other look (the Mythic textures follow Aiden's F0 pick), three frames
        if self.a.get("alt", "1") == "1":
            main_style = self.style
            self.style = "crisp" if main_style == "soft" else "soft"
            ems_alt = self.emitters(row, w, t_end)
            frames, labels, counts = [], [], []
            for t in LOOP_TIMES[::2]:
                img, n = self.shot(row, key, "alt-%04d" % int(t * 1000), [(w, ems_alt)], t, *cams["q"], setname="hub")
                frames.append(img)
                labels.append("%s LOOK %s" % ({"crisp": "A", "soft": "B"}[self.style], time_label(t)))
                counts.append(n)
            self.finish(rec, key, "loopAlt", frames, labels, counts)
            self.style = main_style
        # 2 views: no effect, hub front (or back), hub 3/4, walking
        frames, labels, counts = [], [], []
        img, n = self.shot(row, key, "alone", [(w, [])], 1.0, *cams["q"], setname="hub")
        frames.append(img), labels.append("NO EFFECT"), counts.append(n)
        img, n = self.shot(row, key, "front", [(w, ems_)], 1.0, *cams["front"], setname="hub")
        frames.append(img), labels.append("HUB FRONT" if hat else "HUB BACK"), counts.append(n)
        img, n = self.shot(row, key, "q", [(w, ems_)], 1.0, *cams["q"], setname="hub")
        frames.append(img), labels.append("HUB 3/4" if hat else "HUB 3/4 BACK"), counts.append(n)
        ww = Wearer(self, cid, host, pos=tuple(-np.array(face, float) * WALK["speed"] * 2.0), face=face, clip=WALK["clip"],
                    speed=WALK["speed"], amp=WALK["amp"])
        img, n = self.shot(row, key, "walk", [(ww, self.emitters(row, ww, 2.0))], 2.0, *cams["walk"], setname="hub")
        frames.append(img), labels.append("WALKING"), counts.append(n)
        self.finish(rec, key, "views", frames, labels, counts)
        # 3 far: a phone's own view from 30 studs (844 x 390, the 70 degree view), beside two plain players, then the middle
        # of that same frame enlarged 3x, pixel for pixel (nearest), so the board can be read without inventing detail
        fz = face[2]
        extras = [("Forager", (-5.5, 0, -1.5 * fz), (0.3, 0, fz), "Idle"), ("Builder", (5.0, 0, 1.0 * fz), (-0.3, 0, fz), "Idle")]
        r_ = self.scene.render
        r_.resolution_x, r_.resolution_y = PHONE
        try:
            img, n = self.shot(row, key, "far-phone", [(w, ems_)], 1.2, far[0], far[1], PHONE_FOV, setname="hub", extras=extras)
            cx, cy = self.project((0.0, 3.6, 0.0))
        finally:
            r_.resolution_x, r_.resolution_y = W, H
        self.finish_phone(rec, key, img, n, cx, cy)
        # 4 match: you running (class gear, quiet), the nearest wearer (quiet), a third wearer (off: not drawn)
        you = Wearer(self, cid, host, pos=(0, 0, MATCH_RUN["speed"] * 2.0), clip=MATCH_RUN["clip"], speed=MATCH_RUN["speed"],
                     amp=MATCH_RUN["amp"], gear=True, tier="quiet")
        near = Wearer(self, "Tank", host, pos=(-6.5, 0, -15.0), face=(-0.8, 0, -0.6) if not hat else (0.4, 0, 1), clip="Idle", gear=True,
                      tier="quiet")
        third = Wearer(self, "Miner", host, pos=(8.0, 0, -32.0), face=(-0.3, 0, 1), clip="Idle", gear=True, tier="off")
        wl = [(you, self.emitters(row, you, 2.0, tier="quiet")), (near, self.emitters(row, near, 2.0, tier="quiet")), (third, [])]
        img, n = self.shot(row, key, "match", wl, 2.0, (2.2, 9.0, 13.5), (0.0, 4.0, -8.0), 50, setname="arena")
        self.finish(rec, key, "match", [img], ["MATCH, QUIET TIER"], [n])
        # 5 the clip (hub idle 3/4), 12 fps
        if clips:
            fdir = os.path.join(self.out, "frames", key, "clip")
            os.makedirs(fdir, exist_ok=True)
            nfr = int(CLIP_SECONDS * CLIP_FPS)
            for i in range(nfr):
                t = 0.5 + i / CLIP_FPS
                self.shot(row, key + "/clip", "c%04d" % i, [(w, ems_)], t, *cams["q"], setname="hub")
            mp4 = os.path.join(self.a["board"], "img", "%s-%s.mp4" % (self.prefix, key))
            rec["images"]["clip"] = {"file": "img/" + os.path.basename(mp4), "bytes": make_mp4(fdir, nfr, mp4, log)}
        self.records.append(rec)

    def count_visible(self, emitters, t, min_alpha=0.2):
        """Effect particles in the frame at least min_alpha opaque (behind-geometry occlusion is not counted)."""
        from bpy_extras.object_utils import world_to_camera_view
        n = 0
        for e in emitters:
            for q in e.at(t):
                if q["alpha"] < min_alpha:
                    continue
                v = world_to_camera_view(self.scene, self.stage.cam, bl(q["pos"]))
                if v.z > 0 and 0.0 <= v.x <= 1.0 and 0.0 <= v.y <= 1.0:
                    n += 1
        return n

    def project(self, p_rb):
        """Pixel (x, y from the top) of a Roblox world point in the current camera and resolution."""
        from bpy_extras.object_utils import world_to_camera_view
        r_ = self.scene.render
        v = world_to_camera_view(self.scene, self.stage.cam, bl(p_rb))
        return v.x * r_.resolution_x, (1 - v.y) * r_.resolution_y

    def finish_phone(self, rec, key, img, n, cx, cy):
        rgb = img[..., :3]
        ph, pw = rgb.shape[:2]
        cw, ch = PHONE_CROP
        x0 = int(min(max(cx - cw / 2, 0), pw - cw))
        y0 = int(min(max(cy - ch * 0.6, 0), ph - ch))
        crop = rgb[y0 : y0 + ch, x0 : x0 + cw]
        zoom = np.repeat(np.repeat(crop, PHONE_ZOOM, axis=0), PHONE_ZOOM, axis=1)
        for kind, pic, lab in (("farPhone", rgb, "PHONE 844 X 390, 30 STUDS"), ("farZoom", zoom, "SAME PIXELS X%d" % PHONE_ZOOM)):
            bar = 30
            canvas = np.ones((pic.shape[0] + bar, pic.shape[1], 3)) * np.array([0.09, 0.09, 0.11])
            paste(canvas, pic, 0, 0)
            paste(canvas, text_px(lab, 2, (1.0, 0.86, 0.55)), 8, pic.shape[0] + 5)
            if kind == "farPhone":
                x1, y1 = x0 + cw, y0 + ch
                canvas[y0 : y0 + 2, x0:x1] = canvas[y1 - 2 : y1, x0:x1] = (1.0, 0.86, 0.35)
                canvas[y0:y1, x0 : x0 + 2] = canvas[y0:y1, x1 - 2 : x1] = (1.0, 0.86, 0.35)
            png = os.path.join(self.out, "%s-%s.png" % (key, kind))
            save_png(canvas, png)
            jpg = os.path.join(self.a["board"], "img", "%s-%s-%s.jpg" % (self.prefix, key, kind))
            size = save_jpeg(canvas, jpg)
            rec["images"][kind] = {"file": "img/" + os.path.basename(jpg), "bytes": size, "labels": [lab], "visible": [n],
                                   "crop": [x0, y0, cw, ch], "pxPerStud": round(PHONE[1] / (2 * 30 * math.tan(math.radians(PHONE_FOV / 2))), 2)}
            self.log("  %s %s: %d KB, visible %d" % (key, kind, size // 1024, n))

    def tier_row(self, epic_key, leg_key, mythic_key, cid):
        """Epic (glow only), Legendary and Mythic on the same character, camera and moment: the Epic and Legendary frames are
        rendered here; the Mythic frame is the approved one (art/kit/fx/mythic/board/frames/<key>/q.png), read, never redrawn."""
        cams_q = ((-6.5, 5.4, -8.0), (0, 3.6, 0), 36)  # effect()'s cape 3/4-back camera; the wearer faces the wall (+Z)
        frames, labels = [], []
        we = Wearer(self, cid, epic_key, face=(0, 0, 1))
        img, _n = self.shot(None, "tier", "epic", [(we, [])], 1.0, *cams_q, setname="hub")
        frames.append(img), labels.append("EPIC: GLOW ONLY")
        lrow = next(r for r in fx.LEGENDARY if r[1] == leg_key)
        wl = Wearer(self, cid, leg_key, face=(0, 0, 1))
        img, n_leg = self.shot(None, "tier", "legendary", [(wl, self.emitters(lrow, wl, 3.0))], 1.0, *cams_q, setname="hub")
        frames.append(img), labels.append("LEGENDARY")
        mframe = os.path.join(MYTHIC_OUT, "frames", mythic_key, "q.png")
        frames.append(load_png(mframe)), labels.append("MYTHIC (APPROVED)")
        rec = {"effect": "tierRow", "epic": epic_key, "legendary": leg_key, "mythicFrame": os.path.relpath(mframe, GAME).replace("\\", "/"),
               "class": cid, "images": {}}
        self.finish(rec, "TierRow", "row", frames, labels, [0, n_leg, "approved frame"])
        self.records.append(rec)

    def finish(self, rec, key, kind, frames, labels, counts):
        os.makedirs(self.out, exist_ok=True)
        png = os.path.join(self.out, "%s-%s.png" % (key, kind))
        canvas = strip(frames, labels, png)
        jpg = os.path.join(self.a["board"], "img", "%s-%s-%s.jpg" % (self.prefix, key, kind))
        os.makedirs(os.path.dirname(jpg), exist_ok=True)
        size = save_jpeg(canvas, jpg)
        rec["images"][kind] = {"file": "img/" + os.path.basename(jpg), "bytes": size, "labels": labels, "visible": counts}
        self.log("  %s %s: %d frames, %d KB, visible %s" % (key, kind, len(frames), size // 1024, counts))


def make_mp4(fdir, nfr, out, log):
    """The clip frames as an MP4 (VSE image strip, FFMPEG H.264, no audio) in a scene of its own; size checked."""
    sc = bpy.data.scenes.new("MythicClip")
    sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage = W, H, 100
    sc.render.fps = CLIP_FPS
    se = sc.sequence_editor_create()
    coll = se.strips if hasattr(se, "strips") else se.sequences
    st = coll.new_image("frames", os.path.join(fdir, "c%04d.png" % 0), 1, 1)
    for i in range(1, nfr):
        st.elements.append("c%04d.png" % i)
    sc.frame_start, sc.frame_end = 1, nfr
    ims = sc.render.image_settings
    if hasattr(ims, "media_type"):
        ims.media_type = "VIDEO"
    ims.file_format = "FFMPEG"
    ff = sc.render.ffmpeg
    ff.format, ff.codec, ff.audio_codec = "MPEG4", "H264", "NONE"
    ff.constant_rate_factor = "MEDIUM"
    sc.render.use_sequencer = True
    os.makedirs(os.path.dirname(out), exist_ok=True)
    if os.path.exists(out):
        os.remove(out)
    sc.render.filepath = out
    bpy.ops.render.render(animation=True, scene=sc.name)
    got = [f for f in os.listdir(os.path.dirname(out)) if f.startswith(os.path.basename(out)[:-4]) and f.endswith(".mp4")]
    if not os.path.exists(out) and got:
        os.replace(os.path.join(os.path.dirname(out), got[0]), out)
    size = os.path.getsize(out) if os.path.exists(out) else 0
    bpy.data.scenes.remove(sc)
    log("  clip %s: %d KB" % (os.path.basename(out), size // 1024))
    if size > 1_000_000:
        raise RuntimeError("%s is %d bytes, over 1 MB" % (out, size))
    return size


def guard_board(tier, board, default, log):
    """A frozen tier's board (art/kit/fx/frozen.json, see make_fx_tex.py) is never redrawn in place: a rerun names --board <folder>,
    and its working frames go to <folder>/frames-work."""
    t = fx.frozen_tiers().get(tier)
    if t and os.path.normcase(os.path.abspath(board)) == os.path.normcase(os.path.abspath(default)):
        log("FROZEN: the %s board was approved by Aiden on %s (%s) and is pinned in %s. Redraw it only with --board <folder>; a "
            "change needs his approval and a new frozen record." % (tier, t["approved"], t["board"], fx.FROZEN_PATH))
        raise SystemExit(3)


def mythic_main(a, log):
    t0 = time.time()
    if a.get("board") == BOARD:
        a["board"] = MYTHIC_BOARD
    guard_board("mythic", a["board"], MYTHIC_BOARD, log)
    want = [s for s in a["mythic"].split(",") if s and s != "all"]
    B = MythicBoard(a, log)
    log("stage ready in %.1f s (style %s, hosts %s)" % (time.time() - t0, B.style, sorted(B.hosts.rows)))
    for row in fx.MYTHIC:
        if want and row[0] not in want:
            continue
        B.effect(row, clips=a.get("clips", "1") == "1")
    tag = "-".join(want) if want else "all"
    os.makedirs(B.out, exist_ok=True)
    with open(os.path.join(B.out, "board-mythic-%s.json" % tag), "w", encoding="utf-8", newline="\n") as f:
        json.dump({"version": 1, "size": [W, H], "records": B.records, "seconds": round(time.time() - t0, 1)}, f, indent=1)
    log("MYTHIC BOARD %s: %d effects in %.0f s" % (tag, len(B.records), time.time() - t0))


def legendary_main(a, log):
    import shutil
    t0 = time.time()
    if a.get("board") == BOARD:
        a["board"] = LEGENDARY_BOARD
    guard_board("legendary", a["board"], LEGENDARY_BOARD, log)
    want = [s_ for s_ in a["legendary"].split(",") if s_ and s_ != "all"]
    B = MythicBoard(a, log, tier="legendary")
    log("stage ready in %.1f s (style %s, hosts %s)" % (time.time() - t0, B.style, sorted(B.hosts.rows)))
    for row in fx.LEGENDARY:
        if want and row[0] not in want:
            continue
        B.effect(row, clips=a.get("clips", "1") == "1")
    if not want or "tier" in want:
        B.tier_row("W0_Cape_Emerald", "W0_Cape_Phoenix", "Mythic_Starfall", "Scout")
    # the approved Mythic counterparts: their clip, loop strip and phone zoom, copied byte for byte from the Mythic board
    src = os.path.join(MYTHIC_BOARD, "img")
    copied = {}
    for mkey in sorted(set(LEGENDARY_PAIRS.values())):
        for name in ("mythic-%s.mp4" % mkey, "mythic-%s-loop.jpg" % mkey, "mythic-%s-farZoom.jpg" % mkey):
            dst = os.path.join(a["board"], "img", name)
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            shutil.copyfile(os.path.join(src, name), dst)
            copied[name] = zlib.crc32(open(dst, "rb").read()) == zlib.crc32(open(os.path.join(src, name), "rb").read())
    tag = "-".join(want) if want else "all"
    os.makedirs(B.out, exist_ok=True)
    with open(os.path.join(B.out, "board-legendary-%s.json" % tag), "w", encoding="utf-8", newline="\n") as f:
        json.dump({"version": 1, "size": [W, H], "records": B.records, "mythicCopies": copied, "seconds": round(time.time() - t0, 1)}, f, indent=1)
    log("LEGENDARY BOARD %s: %d records, %d Mythic files copied, in %.0f s" % (tag, len(B.records), len(copied), time.time() - t0))


def main():
    a = args()
    t0 = time.time()
    log = lambda *x: print(*x, flush=True)  # noqa: E731
    if a.get("mythic"):
        return mythic_main(a, log)
    if a.get("legendary"):
        return legendary_main(a, log)
    only = [s for s in a["only"].split(",") if s]
    guard_board("f0", a["board"], BOARD, log)  # F0 approved 2026-11-15 (frozen.json tier "f0"): redraw only with --board <folder>
    if only == ["hero"]:
        return hero(a["board"], log)
    dirs = [x for x in a["dir"] if x in "AB"]
    B = Board(a, log)
    log("stage ready in %.1f s" % (time.time() - t0))

    def want(group, key):
        return not only or group in only or key in only

    for d in dirs:
        rows = fx.effect_rows(d)
        if want("swatch", "textures"):
            B.swatch(d)
        for key, name, rarity, crates, c1, c2, mode, studs, life, le, status, set_, fn in fx.TRAILS:
            if not want("trails", key):
                continue
            trow = fx.TRAIL_ROWS[key]
            prow = rows[key] if rows[key][8] else None
            frames, labels, counts = B.trail(d, trow, prow)
            B.finish_strip(d, key, frames, labels, {"effect": key, "slot": "DropTrail", "direction": d, "times": ["running", "stopped 0.3 s"],
                                                     "drawn": counts})
        for row in fx.effects_for(d):
            key, slot = row[0], row[1]
            if slot == "KillFx" and want("kill", key):
                B.kill(d, row)
            elif slot == "Aura" and want("aura", key):
                B.aura(d, row)
            elif slot == "WinFx" and want("win", key):
                B.win(d, row)
    if "A" in dirs and want("today", "today"):
        frames, labels = [], []
        for key in ("Trail_Leaves", "Trail_Sparks", "Trail_Emerald", "Trail_Ember", "Trail_Void"):
            fr, lb, _c = B.trail("today", fx.TRAIL_ROWS[key], None)
            frames.append(fr[0])
            labels.append(key.replace("Trail_", "") + " TODAY")
        B.finish_strip("today", "trails", frames, labels, {"effect": "today", "direction": "today", "times": ["running"]})
    tag = a["dir"] + ("-" + "-".join(only) if only else "")
    with open(os.path.join(OUT, "board-frames-%s.json" % tag), "w", encoding="utf-8", newline="\n") as f:
        json.dump({"version": 1, "size": [W, H], "records": B.records, "seconds": round(time.time() - t0, 1)}, f, indent=1)
    log("BOARD %s: %d strips in %.0f s" % (tag, len(B.records), time.time() - t0))


if __name__ == "__main__":
    main()
