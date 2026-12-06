"""VoxelWars chest clips: authored on Body, Lid and Lock in Blender, written to art/anim/PropClipData.luau.

Run headless (no Blender MCP):
  "C:\\Program Files\\Blender Foundation\\Blender 5.1\\blender.exe" --factory-startup --background --python tools/anim/export_prop_clips.py

Output:
  art/anim/PropClipData.luau     the data ReplicatedStorage.Shared.PropClipData holds (format at the top of Controllers/PropClips)
  art/anim/strip-chest.png       frame strips of every clip, for reading
  art/blender/vw_chest_clips.blend   Chest_Wood's Body, Lid and Lock, each clip an Action per part, to scrub by hand

How a clip is made. Each clip is a function of time returning a chest pose:
  root  pos, rot and scale of the whole chest about its base centre
  lid   degrees about the hinge (positive lifts the front edge), riding on the root
  lock  pos, rot and scale about the lock's own centre, riding on the root
Those poses are keyed onto the three Blender objects at 60 fps. The exporter then reads each object's matrix back at
every frame, turns it into the format's Pos, Rot and Scale about the part's pivot, and drops any key a straight line
between its neighbours already gives. So keys are dense and Linear, the ease curves live here, and nothing depends on
how the game's CFrame:Lerp treats an overshoot. What the strip shows is what the file holds.

Nothing here reads or knows a rarity: the same clips play for every roll.

Space. Blender holds the chest in make_voxels.py's export pose, E = (R.x, -R.z, R.y) for a Roblox point R. Roblox-space keys
are model space: +Y up, front toward -Z, origin at the base centre.
"""
import hashlib
import importlib.util
import math
import os
import sys
import tempfile

import bpy
import numpy as np
from mathutils import Matrix, Vector

sys.dont_write_bytecode = True  # importing make_voxels.py must not leave a __pycache__ in the repo

HERE = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.normpath(os.path.join(HERE, "..", ".."))
OUT_LUAU = os.path.join(GAME, "art", "anim", "PropClipData.luau")
OUT_STRIP = os.path.join(GAME, "art", "anim", "strip-chest.png")
OUT_BLEND = os.path.join(GAME, "art", "blender", "vw_chest_clips.blend")
PALETTE = os.path.join(GAME, "art", "models", "voxel_palette.png")

FPS = 60
HINGE = Vector((0, 2.6, 2.0))  # Roblox model space, the manifest's Hinge point
BASE = Vector((0, 0, 0))
LOCK_REST = Vector((0, 1.9, -2.0))  # the manifest's Lock centre

# The Cut_LidHeave yanks in tools/anim/author_clips.py peak on frames 11, 20 and 29 at 30 fps.
RATTLE_TICKS = (11 / 30, 20 / 30, 29 / 30)


def load_voxels():
    spec = importlib.util.spec_from_file_location("make_voxels", os.path.join(GAME, "tools", "models", "make_voxels.py"))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


# ─── Curves ──────────────────────────────────────────────────────────────────


def _back(s):
    return lambda t: 1 + (s + 1) * (t - 1) ** 3 + s * (t - 1) ** 2


EASES = {
    "lin": lambda t: t,
    "in": lambda t: t * t,
    "in3": lambda t: t * t * t,
    "out": lambda t: 1 - (1 - t) ** 2,
    "snap": lambda t: 1 - (1 - t) ** 4,
    "io": lambda t: t * t * (3 - 2 * t),
    "back": _back(1.70158),
}


def curve(keys):
    """keys: (time, value, ease to the next key). Value is a number or a tuple. Holds before the first and after the last."""

    def at(t):
        if t <= keys[0][0]:
            return keys[0][1]
        for i in range(len(keys) - 1):
            t0, v0, e = keys[i]
            t1, v1, _ = keys[i + 1]
            if t < t1:
                a = EASES[e]((t - t0) / (t1 - t0))
                if isinstance(v0, tuple):
                    return tuple(x + (y - x) * a for x, y in zip(v0, v1))
                return v0 + (v1 - v0) * a
        return keys[-1][1]

    return at


def damp(tau, amp, hz, decay):
    """A ring: starts at once on tau = 0 and dies away."""
    if tau < 0:
        return 0.0
    return amp * math.exp(-decay * tau) * math.sin(2 * math.pi * hz * tau)


def pose(pos=(0, 0, 0), rot=(0, 0, 0), scale=(1, 1, 1), lid=0.0, lock_pos=(0, 0, 0), lock_rot=(0, 0, 0), lock_scale=(1, 1, 1)):
    return {"pos": pos, "rot": rot, "scale": scale, "lid": lid, "lock_pos": lock_pos, "lock_rot": lock_rot, "lock_scale": lock_scale}


# ─── The clips ───────────────────────────────────────────────────────────────

DROP_HEIGHT = 21.0
LAND = 0.35


def chest_drop():
    """Starts at 0.30 on the storyboard, in the rest state nothing, ends fully at rest by 0.70."""
    fall_y = curve([
        (0, DROP_HEIGHT, "in"), (LAND, 0.0, "out"),
        (0.47, 1.05, "in"), (0.56, 0.0, "out"),
        (0.605, 0.16, "in"), (0.645, 0.0, "lin"),
    ])
    stretch = curve([
        (0, (0.93, 1.1, 0.93), "in"), (LAND, (0.84, 1.3, 0.84), "snap"),
        (0.39, (1.34, 0.6, 1.34), "out"),
        (0.47, (0.92, 1.13, 0.92), "in"),
        (0.56, (0.97, 1.05, 0.97), "snap"),
        (0.585, (1.13, 0.85, 1.13), "out"),
        (0.63, (0.97, 1.04, 0.97), "io"),
        (0.70, (1, 1, 1), "lin"),
    ])
    tilt = curve([
        (0, (5, 0, -9), "lin"), (LAND, (2, 0, -3), "snap"),
        (0.39, (0, 0, 0), "out"),
        (0.47, (-2.5, 0, 3.5), "in"),
        (0.56, (0, 0, 0), "out"),
        (0.60, (0.8, 0, -1.2), "in"),
        (0.645, (0, 0, 0), "lin"),
    ])
    # The lid keeps falling when the body stops: it jumps open on each landing and slaps shut.
    lid = curve([
        (LAND, 0.0, "out"), (0.42, 13.0, "in"), (0.49, 0.0, "lin"),
        (0.56, 0.0, "out"), (0.60, 5.0, "in"), (0.645, 0.0, "lin"),
    ])

    def at(t):
        spin = damp(t - LAND, 20.0, 7.0, 9.0) + damp(t - 0.56, 8.0, 8.0, 12.0)
        hop = 0.14 * math.exp(-11 * max(0.0, t - LAND)) * (1 if t >= LAND else 0)
        return pose(
            pos=(0, fall_y(t), 0), rot=tilt(t), scale=stretch(t), lid=lid(t),
            lock_pos=(0, hop if t < 0.68 else 0.0, 0), lock_rot=(0, 0, spin if t < 0.69 else 0.0),
        )

    return {"length": 0.70, "fn": at, "events": [(LAND, "Land")], "pivots": {"Body": BASE, "Lid": HINGE, "Lock": LOCK_REST}, "parts": ("Body", "Lid", "Lock")}


LIFT = (5.0, 9.0, 14.0)  # how far each yank strains the lid, degrees
ROCK = (2.4, 3.8, 5.6)  # how hard each slam rocks the chest
JITTER = (9.0, 15.0, 24.0)  # how hard the lock rattles
SQUASH = (0.05, 0.085, 0.13)
RATTLE_END_SCALE = (0.97, 1.07, 0.97)
RATTLE_END_LID = 6.0


def chest_rattle():
    """Starts at 1.00, length exactly 1.2. Yank, slam, ring. The last 0.2 s strains and shakes, ending exactly where Chest_Burst starts."""
    SLAM = 0.1  # seconds from a tick to the lid slamming back

    def at(t):
        lid = 0.0
        rock = 0.0
        pitch = 0.0
        jit = 0.0
        hop = 0.0
        sq = 0.0
        for i, tick in enumerate(RATTLE_TICKS):
            tau = t - tick
            if -0.075 <= tau < 0:
                lid = LIFT[i] * EASES["out"]((tau + 0.075) / 0.075)
            elif 0 <= tau < 0.025:
                lid = LIFT[i]
            elif 0.025 <= tau < SLAM:
                lid = LIFT[i] * (1 - EASES["in"]((tau - 0.025) / (SLAM - 0.025)))
            elif SLAM <= tau < SLAM + 0.11:
                lid = LIFT[i] * 0.2 * math.sin(math.pi * (tau - SLAM) / 0.11)
            rock += damp(tau - SLAM, -ROCK[i], 7.5, 8.0)
            pitch += damp(tau - SLAM, ROCK[i] * 0.45, 6.0, 9.0)
            jit += damp(tau + 0.05, JITTER[i], 11.0, 7.0)
            if -0.075 <= tau < SLAM:
                hop = max(hop, 0.1 * (i + 1) * math.sin(math.pi * (tau + 0.075) / (SLAM + 0.075)))
            sq += SQUASH[i] * math.exp(-14 * (tau - SLAM)) if tau >= SLAM else 0.0
        # Before the first yank the lock only trembles.
        jit += damp(t - 0.12, 4.0, 10.0, 8.0)
        # The final build: swelling, shaking faster, the lid forcing up.
        build = max(0.0, (t - 1.02) / 0.18)
        shake = math.sin(2 * math.pi * 15 * (t - 1.2)) if build > 0 else 0.0
        rock += 2.6 * build * shake
        pitch += 1.1 * build * math.sin(2 * math.pi * 12.5 * (t - 1.2))
        jit += 12 * build * math.sin(2 * math.pi * 20 * (t - 1.2))
        ease_b = build * build * (3 - 2 * build)
        lid = lid + (RATTLE_END_LID + 1.4 * shake * (1 - build)) * ease_b if build > 0 else lid
        scale = tuple(a + (b - a) * ease_b for a, b in zip((1, 1, 1), RATTLE_END_SCALE))
        scale = (scale[0] * (1 + sq * 0.55), scale[1] * (1 - sq), scale[2] * (1 + sq * 0.55))
        return pose(
            pos=(0, hop, 0), rot=(pitch, 0, rock), scale=scale, lid=lid,
            lock_pos=(0.012 * jit, 0, 0), lock_rot=(0, 0, jit),
        )

    return {"length": 1.2, "fn": at, "events": [(t, "RattleTick") for t in RATTLE_TICKS], "pivots": {"Body": BASE, "Lid": HINGE, "Lock": LOCK_REST}, "parts": ("Body", "Lid", "Lock")}


LID_OPEN = 112.0
LOCK_POP = 0.0
LID_POP = 0.03


def chest_burst():
    """Starts at 2.20. The lock goes first, the lid a beat later, past 112 and back, and the body kicks and rebounds."""
    lid = curve([
        (0, RATTLE_END_LID, "lin"), (LID_POP, RATTLE_END_LID + 2, "snap"),
        (0.15, 128.0, "io"),
        (0.26, 106.5, "io"),
        (0.35, 114.0, "io"),
        (0.43, LID_OPEN, "lin"),
    ])
    scale = curve([
        (0, RATTLE_END_SCALE, "lin"), (LID_POP, (0.95, 1.1, 0.95), "snap"),
        (0.095, (1.22, 0.7, 1.22), "out"),
        (0.2, (0.94, 1.09, 0.94), "io"),
        (0.31, (1.035, 0.965, 1.035), "io"),
        (0.42, (0.99, 1.012, 0.99), "io"),
        (0.52, (1, 1, 1), "lin"),
    ])
    hop = curve([
        (LID_POP, 0.0, "lin"), (0.095, 0.0, "out"),
        (0.2, 0.42, "in"), (0.3, 0.0, "lin"),
    ])
    rock = curve([
        (LID_POP, (0, 0, 0), "snap"), (0.095, (6.5, 0, 0), "io"),
        (0.21, (-3.2, 0, 0), "io"), (0.32, (1.2, 0, 0), "io"), (0.43, (0, 0, 0), "lin"),
    ])
    g = 46.0
    v = Vector((-5.0, 15.5, -10.0))
    end_flight = 0.47

    def at(t):
        flight = min(t, end_flight)
        p = v * flight + Vector((0, -0.5 * g * flight * flight, 0))
        shrink = EASES["in"](max(0.0, min(1.0, (t - 0.38) / (end_flight - 0.38))))
        s = max(0.0, 1 - shrink)
        return pose(
            pos=(0, hop(t), 0), rot=rock(t), scale=scale(t), lid=lid(t),
            lock_pos=tuple(p), lock_rot=(-760 * flight, 260 * flight, 430 * flight), lock_scale=(s, s, s),
        )

    return {"length": 0.6, "fn": at, "events": [(LOCK_POP, "LockPop"), (LID_POP, "LidOpen")], "pivots": {"Body": BASE, "Lid": HINGE, "Lock": LOCK_REST}, "parts": ("Body", "Lid", "Lock")}


def chest_idle():
    """Loops on the cards and at the end frame. Only the body moves, so it works with the lid shut or open."""
    length = 2.4

    def at(t):
        s = math.sin(math.pi * t / length) ** 2  # breathes in and out once per loop, smooth at the seam
        return pose(scale=(1 + 0.016 * s, 1 - 0.011 * s, 1 + 0.016 * s))

    return {"length": length, "fn": at, "loop": True, "events": [], "pivots": {"Body": BASE}, "parts": ("Body",), "rate": 15, "scale_tol": 0.0004}


CLIPS = {"Chest_Drop": chest_drop, "Chest_Rattle": chest_rattle, "Chest_Burst": chest_burst, "Chest_IdleBreath": chest_idle}


# ─── From a chest pose to one part's transform, in Roblox model space ────────


def r_euler(rot):
    """CFrame.Angles(x, y, z) = Rx @ Ry @ Rz."""
    return (
        Matrix.Rotation(math.radians(rot[0]), 3, "X")
        @ Matrix.Rotation(math.radians(rot[1]), 3, "Y")
        @ Matrix.Rotation(math.radians(rot[2]), 3, "Z")
    )


def euler_of(m):
    """Inverse of r_euler."""
    y = math.asin(max(-1.0, min(1.0, m[0][2])))
    x = math.atan2(-m[1][2], m[2][2])
    z = math.atan2(-m[0][1], m[0][0])
    return (math.degrees(x), math.degrees(y), math.degrees(z))


def scale_m(s):
    return Matrix(((s[0], 0, 0), (0, s[1], 0), (0, 0, s[2])))


def part_trs(part, p, centre):
    """(pos, rot3x3, scale) of a part in the format's terms about the part's own natural pivot, from a chest pose."""
    root_r = r_euler(p["rot"])
    root_p = Vector(p["pos"])
    root_s = p["scale"]

    def rooted(point):
        return root_p + root_r @ Vector((point[0] * root_s[0], point[1] * root_s[1], point[2] * root_s[2]))

    if part == "Body":
        return rooted(centre) - centre, root_r, root_s
    if part == "Lid":
        r = root_r @ Matrix.Rotation(math.radians(p["lid"]), 3, "X")
        h = rooted(HINGE)
        off = r @ Vector((centre - HINGE)[i] * root_s[i] for i in range(3))
        return h + off - centre, r, root_s
    # Lock: its own flight, on top of the root.
    r = root_r @ r_euler(p["lock_rot"])
    c = rooted(centre) + Vector(p["lock_pos"])
    ls = p["lock_scale"]
    return c - centre, r, tuple(root_s[i] * ls[i] for i in range(3))


# ─── Blender: the chest, and keying the poses onto it ────────────────────────


def to_e(v):
    """Roblox model space to the export pose."""
    return Vector((v[0], -v[2], v[1]))


R_TO_E = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))


def object_matrix(part, trs, centre):
    """World matrix for the Blender object, whose mesh sits at model position in export pose."""
    pos, r, s = trs
    s_safe = tuple(max(v, 1e-4) for v in s)
    linear = R_TO_E @ r @ scale_m(s_safe) @ R_TO_E.inverted()
    posed_centre = to_e(centre + pos)
    m = linear.to_4x4()
    m.translation = posed_centre - linear @ to_e(centre)
    return m


def build_chest(vox, way="Wood"):
    """The real chest meshes on the real palette, under the part names the game uses."""
    models, keys, kit = vox.build_models()
    pal = vox.Palette(models)
    mat = vox.render_material(PALETTE)
    scene = bpy.context.scene
    parts = {}
    for part in ("Body", "Lid", "Lock"):
        m = models[f"Chest_{way}_{part}"]
        ob = vox.build_mesh(m, pal, mat, scene)
        parts[part] = (m, ob)
    return parts, models, pal, mat


def rest_centres(parts):
    out = {}
    for part, (m, _) in parts.items():
        c = m.roblox_centre()
        out[part] = Vector((c[0], c[1], c[2]))
    return out


def key_onto_objects(name, clip, parts, centres):
    """Keys every frame of a clip onto the objects as an Action per part. Reading back happens in sample_clip."""
    frames = int(round(clip["length"] * FPS))
    scene = bpy.context.scene
    scene.render.fps = FPS
    for part in clip["parts"]:
        ob = parts[part][1]
        ob.rotation_mode = "QUATERNION"
        act = bpy.data.actions.new(f"{name}_{part}")
        act.use_fake_user = True
        ob.animation_data_create()
        ob.animation_data.action = act
        for f in range(frames + 1):
            p = clip["fn"](f / FPS)
            ob.matrix_world = object_matrix(part, part_trs(part, p, centres[part]), centres[part])
            ob.keyframe_insert("location", frame=f)
            ob.keyframe_insert("rotation_quaternion", frame=f)
            ob.keyframe_insert("scale", frame=f)
        ob.animation_data.action = None
        ob.matrix_world = Matrix.Identity(4)


def show_pose(p, parts, centres):
    """Poses the objects directly, for the strip. The same transforms the Actions hold."""
    for part, (m, ob) in parts.items():
        ob.animation_data_clear()
        ob.rotation_mode = "QUATERNION"
        ob.matrix_world = object_matrix(part, part_trs(part, p, centres[part]), centres[part])
    bpy.context.view_layer.update()


# ─── Export ──────────────────────────────────────────────────────────────────


def format_key(t, pos, rot, scale, zero_scale):
    k = {"Time": round(t, 4)}
    if max(abs(v) for v in pos) > 5e-4:
        k["Pos"] = [round(v, 4) for v in pos]
    if max(abs(v) for v in rot) > 0.01:
        k["Rot"] = [round(v, 3) for v in rot]
    if zero_scale:
        k["Scale"] = [0, 0, 0]
    elif max(abs(v - 1) for v in scale) > 2e-4:
        k["Scale"] = [round(v, 4) for v in scale]
    return k


def sample_clip(name, clip, parts, centres):
    """Reads each part back from its object at every frame, then thins. Returns the format's Tracks, Pivots."""
    rate = clip.get("rate", FPS)
    frames = int(round(clip["length"] * rate))
    tracks = {}
    pivots = {}
    for part in clip["parts"]:
        ob = parts[part][1]
        centre = centres[part]
        pivot = clip["pivots"].get(part, centre)
        rows = []
        for f in range(frames + 1):
            t = f / rate
            p = clip["fn"](t)
            ob.matrix_world = object_matrix(part, part_trs(part, p, centre), centre)
            bpy.context.view_layer.update()
            m = R_TO_E.inverted().to_4x4() @ ob.matrix_world @ R_TO_E.to_4x4()
            loc, q, sc = m.decompose()
            r = q.to_matrix()
            posed = m @ centre
            offset = r @ Vector((centre - pivot)[i] * sc[i] for i in range(3))
            pos = posed - pivot - offset
            rows.append({"t": t, "pos": pos, "q": q, "scale": sc, "zero": sc[0] < 2e-3})
        ob.matrix_world = Matrix.Identity(4)
        keep = thin(rows, scale_tol=clip.get("scale_tol", 0.0025))
        tracks[part] = [format_key(rows[i]["t"], rows[i]["pos"], euler_of(rows[i]["q"].to_matrix()), rows[i]["scale"], rows[i]["zero"]) for i in keep]
        for a, b in zip(keep, keep[1:]):
            angle = math.degrees(rows[a]["q"].rotation_difference(rows[b]["q"]).angle)
            assert angle < 170, f"{name}/{part}: a key step of {angle:.0f} degrees would lerp the wrong way"
        if part in clip["pivots"] and clip["pivots"][part] != centre:
            pivots[part] = [round(v, 4) for v in pivot]
    return tracks, pivots


def thin(rows, pos_tol=0.004, rot_tol=0.15, scale_tol=0.0025):
    """Keeps the fewest keys whose straight lines stay within tolerance of every frame they span."""
    n = len(rows)
    keep = [0]
    j = 0
    while j < n - 1:
        best = j + 1
        for k in range(j + 2, n):
            a, c = rows[j], rows[k]
            fits = True
            for i in range(j + 1, k):
                b = rows[i]
                u = (b["t"] - a["t"]) / (c["t"] - a["t"])
                if (
                    (a["pos"].lerp(c["pos"], u) - b["pos"]).length > pos_tol
                    or math.degrees(a["q"].slerp(c["q"], u).rotation_difference(b["q"]).angle) > rot_tol
                    or max(abs(a["scale"].lerp(c["scale"], u)[m] - b["scale"][m]) for m in range(3)) > scale_tol
                ):
                    fits = False
                    break
            if not fits:
                break
            best = k
        keep.append(best)
        j = best
    return keep


def num(v):
    s = ("%.4f" % v).rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s


def vec(v):
    return "{ " + ", ".join(num(x) for x in v) + " }"


def write_luau(data):
    body = []
    for name in sorted(data):
        c = data[name]
        body.append(f"\t\t{name} = {{")
        body.append(f"\t\t\tLength = {num(c['length'])},")
        if c["loop"]:
            body.append("\t\t\tLoop = true,")
        if c["events"]:
            body.append("\t\t\tEvents = {")
            for t, ev in sorted(c["events"]):
                body.append(f'\t\t\t\t{{ Time = {num(t)}, Name = "{ev}" }},')
            body.append("\t\t\t},")
        if c["pivots"]:
            body.append("\t\t\tPivots = {")
            for part in sorted(c["pivots"]):
                body.append(f"\t\t\t\t{part} = {vec(c['pivots'][part])},")
            body.append("\t\t\t},")
        body.append("\t\t\tTracks = {")
        for part in sorted(c["tracks"]):
            body.append(f"\t\t\t\t{part} = {{")
            for k in c["tracks"][part]:
                fields = [f"Time = {num(k['Time'])}"]
                for f in ("Pos", "Rot", "Scale"):
                    if f in k:
                        fields.append(f"{f} = {vec(k[f])}")
                body.append("\t\t\t\t\t{ " + ", ".join(fields) + " },")
            body.append("\t\t\t\t},")
        body.append("\t\t\t},")
        body.append("\t\t},")
    text = "\n".join(body)
    version = hashlib.sha256(text.encode("utf-8")).hexdigest()[:12]
    out = [
        "--!strict",
        "-- GENERATED by tools/anim/export_prop_clips.py. Do not edit by hand: re-author there and re-export.",
        "-- Chest clips on Body, Lid and Lock. Format: the top of Controllers/PropClips. Nothing here depends on a rarity.",
        "return {",
        f'\tVersion = "{version}",',
        "\tClips = {",
        text,
        "\t},",
        "}",
        "",
    ]
    with open(OUT_LUAU, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out))
    return version


def verify(data, clips, centres):
    """Runs PropClips' sampling formula on the exported keys and measures how far each part lands from the authored pose."""
    worst = {}
    for name, c in data.items():
        clip = clips[name]
        for part, keys in c["tracks"].items():
            centre = centres[part]
            pivot = Vector(c["pivots"].get(part, centre))
            size = 0.0

            def fields(k):
                return (
                    Vector(k.get("Pos", (0, 0, 0))),
                    r_euler(k.get("Rot", (0, 0, 0))).to_quaternion(),
                    Vector(k.get("Scale", (1, 1, 1))),
                )

            frames = int(round(clip["length"] * FPS))
            for f in range(frames + 1):
                t = f / FPS
                pos, rot, scale = fields(keys[-1])
                if t <= keys[0]["Time"]:
                    pos, rot, scale = fields(keys[0])
                else:
                    for i in range(1, len(keys)):
                        if t < keys[i]["Time"]:
                            a = (t - keys[i - 1]["Time"]) / (keys[i]["Time"] - keys[i - 1]["Time"])
                            p0, r0, s0 = fields(keys[i - 1])
                            p1, r1, s1 = fields(keys[i])
                            pos, rot, scale = p0.lerp(p1, a), r0.slerp(r1, a), s0.lerp(s1, a)
                            break
                offset = Vector((centre - pivot)[m] * scale[m] for m in range(3))
                got = pivot + pos + rot.to_matrix() @ offset
                want_pos, want_r, want_s = part_trs(part, clip["fn"](t), centre)
                want = centre + want_pos
                err = (got - want).length
                # A vanishing lock has no position worth measuring.
                if min(want_s) > 0.02:
                    size = max(size, err)
            worst[f"{name}/{part}"] = round(size, 4)
    return worst


# ─── Strip ───────────────────────────────────────────────────────────────────


def load_rgba(path):
    img = bpy.data.images.load(path, check_existing=False)
    w, h = img.size
    buf = np.empty(w * h * 4, dtype=np.float32)
    img.pixels.foreach_get(buf)
    bpy.data.images.remove(img)
    return buf.reshape(h, w, 4)[::-1]


def add_stage_floor(scene):
    """The pedestal the chest sits on: its top is the chest's base, the floor is 0.6 below."""
    me = bpy.data.meshes.new("StripFloor")
    s = 40
    me.from_pydata([(-s, -s, -0.6), (s, -s, -0.6), (s, s, -0.6), (-s, s, -0.6)], [], [(0, 1, 2, 3)])
    me.update()
    mat = bpy.data.materials.new("StripFloor")
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    o = nt.nodes.new("ShaderNodeOutputMaterial")
    d = nt.nodes.new("ShaderNodeBsdfDiffuse")
    d.inputs[0].default_value = (0.22, 0.22, 0.22, 1)
    nt.links.new(d.outputs[0], o.inputs[0])
    me.materials.append(mat)
    floor = bpy.data.objects.new("StripFloor", me)
    scene.collection.objects.link(floor)
    ped = bpy.data.meshes.new("StripPedestal")
    x, y = 4.0, 3.0
    verts = [(-x, -y, -0.6), (x, -y, -0.6), (x, y, -0.6), (-x, y, -0.6), (-x, -y, -0.001), (x, -y, -0.001), (x, y, -0.001), (-x, y, -0.001)]
    faces = [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]
    ped.from_pydata(verts, [], faces)
    ped.update()
    pm = bpy.data.materials.new("StripPedestal")
    pm.use_nodes = True
    nt = pm.node_tree
    nt.nodes.clear()
    o = nt.nodes.new("ShaderNodeOutputMaterial")
    d = nt.nodes.new("ShaderNodeBsdfDiffuse")
    d.inputs[0].default_value = (0.55, 0.5, 0.42, 1)
    nt.links.new(d.outputs[0], o.inputs[0])
    ped.materials.append(pm)
    pedestal = bpy.data.objects.new("StripPedestal", ped)
    scene.collection.objects.link(pedestal)
    return floor, pedestal


def strip_camera(vox, scene, ortho, target, az=24, el=16):
    d, q, right, up = vox.view_axes(az, el)
    return vox.get_camera(scene, ortho, d, q, Vector(target)), d, q, right, up


def label(vox, scene, text, loc, q, size, tag):
    return vox.make_label(scene, text, loc, q, size, tag)


def render_strip(vox, parts, centres, clips):
    scene = bpy.context.scene
    add_stage_floor(scene)
    rows = {
        "Chest_Drop": [0.22, 0.27, 0.31, 0.34, 0.355, 0.375, 0.39, 0.42, 0.47, 0.52, 0.56, 0.585, 0.63, 0.70],
        "Chest_Rattle": [0.0, 0.29, 0.33, 0.367, 0.40, 0.467, 0.59, 0.667, 0.73, 0.89, 0.967, 1.02, 1.1, 1.2],
        "Chest_Burst": [0.0, 0.03, 0.06, 0.095, 0.12, 0.15, 0.2, 0.26, 0.31, 0.35, 0.40, 0.43, 0.47, 0.6],
        "Chest_IdleBreath": [0.0, 0.3, 0.6, 0.9, 1.2, 1.5, 1.8, 2.1],
    }
    cols = 14
    cw, ch = 180, 190
    names = list(rows)
    sheet = np.zeros((ch * len(names), cw * cols, 4), dtype=np.float32)
    sheet[..., :3] = 0.5
    sheet[..., 3] = 1
    tmp = tempfile.mkdtemp(prefix="vw_chest_strip_")
    for r, name in enumerate(names):
        clip = clips[name]
        for c, t in enumerate(rows[name]):
            vox.setup_render(scene, cw, ch)
            scene.render.film_transparent = False
            scene.render.image_settings.color_mode = "RGB"
            if hasattr(scene.eevee, "taa_render_samples"):
                scene.eevee.taa_render_samples = 8
            show_pose(clip["fn"](t), parts, centres)
            for part, (_, ob) in parts.items():
                ob.hide_render = part not in ("Body", "Lid", "Lock")
            _, d, q, right, up = strip_camera(vox, scene, 13.0, (-0.6, 0, 4.0), az=24, el=14)
            vox.add_sun(scene, "Key", d + right * -0.9 + up * 0.9, 2.8, angle=14, colour=(1.0, 0.96, 0.88))
            vox.add_sun(scene, "Fill", d + right * 1.2 + up * -0.1, 0.5, angle=40, colour=(0.85, 0.9, 1.0), shadow=False)
            text = f"{t:.3f}".rstrip("0").rstrip(".") if t else "0"
            lab = label(vox, scene, f"{name if c == 0 else ''}  {text} s".strip(), Vector((-0.6, 0, 4.0)) - up * 5.6 + d * 40, q, 0.62, f"{r}_{c}")
            raw = os.path.join(tmp, f"{r}_{c}.png")
            scene.render.filepath = raw
            bpy.ops.render.render(write_still=True)
            data = lab.data
            bpy.data.objects.remove(lab)
            bpy.data.curves.remove(data)
            sheet[r * ch : (r + 1) * ch, c * cw : (c + 1) * cw] = load_rgba(raw)
    vox.save_png(sheet[::-1], OUT_STRIP)
    print("wrote", OUT_STRIP)


# ─── Main ────────────────────────────────────────────────────────────────────


def main():
    vox = load_voxels()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    parts, models, pal, mat = build_chest(vox)
    centres = rest_centres(parts)
    clips = {name: fn() for name, fn in CLIPS.items()}
    data = {}
    for name, clip in clips.items():
        key_onto_objects(name, clip, parts, centres)
        tracks, pivots = sample_clip(name, clip, parts, centres)
        events = [(round(t, 4), ev) for t, ev in clip["events"]]
        data[name] = {"length": clip["length"], "loop": clip.get("loop", False), "events": events, "pivots": pivots, "tracks": tracks}
        counts = {p: len(k) for p, k in tracks.items()}
        print(f"{name}: {clip['length']} s, keys {counts}, events {events}")
    print("VERIFY worst part-centre error, studs, through the game's formula:", verify(data, clips, centres))
    version = write_luau(data)
    print("PropClipData version", version, "bytes", os.path.getsize(OUT_LUAU))
    os.makedirs(os.path.dirname(OUT_BLEND), exist_ok=True)
    bpy.context.preferences.filepaths.save_version = 0  # no .blend1 beside this cache
    bpy.ops.wm.save_as_mainfile(filepath=OUT_BLEND)
    render_strip(vox, parts, centres, clips)


if __name__ == "__main__":
    main()
