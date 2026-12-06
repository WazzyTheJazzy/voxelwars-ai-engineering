"""VoxelWars clip authoring (run inside Blender through the Blender MCP).

Builds the blocky Minecraft-proportion rig (architecture-fidelity.md section 7) and authors the clips as
Actions named VW_<Clip>. It also runs headless:
  "C:\\Program Files\\Blender Foundation\\Blender 5.1\\blender.exe" --factory-startup --background --python tools/anim/author_clips.py --python tools/anim/export_clips.py
The first 20 clips: The five mc_pack clips (Idle, Walk, Run, Attack -> Swing, Sneak) are ported verbatim
from the pack's build_pack.py key tables; the other 15 are new. The pack's .blend is not opened.

Conventions: 1 Blender unit = 1 block, PX = 1/16. 30 fps. Character faces Blender -Y, right arm at -X, feet at z = 0.
Keys are rotation_euler XYZ in degrees in bone-local space. Limbs point down, so negative local X raises a limb
forward; Torso and Head point up, so POSITIVE local X tips them forward and local Y twists them.
Ported pack tables with three sign fixes (the pack leaned its torso backward): Run and Sneak torso lean +X,
Sneak head -X to stay level, and the Swing body twist moved from Z (a sideways tip) to Y (a turn), Bezier AUTO_CLAMPED, Cycles on loops. Only Root and Torso carry location keys (px).
Sneak was re-authored on 2026-11-10 as the crouch in pack_clips.py (CROUCH_*), so it is no longer the pack's table.
"""
import bpy, importlib.util, math, os, sys
from mathutils import Euler, Quaternion, Vector

PX = 1 / 16
FPS = 30
OUT_DIR = r"C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\blender"
BLEND = os.path.join(OUT_DIR, "vw_anim.blend")

PARTS = {  # size xyz px, centre xyz px
    "Torso": ((8, 4, 12), (0, 0, 18)), "Head": ((8, 8, 8), (0, 0, 28)),
    "RightArm": ((4, 4, 12), (-6, 0, 18)), "LeftArm": ((4, 4, 12), (6, 0, 18)),
    "RightLeg": ((4, 4, 12), (-2, 0, 6)), "LeftLeg": ((4, 4, 12), (2, 0, 6)),
}
BONES = {  # head px, tail px, parent
    "Root": ((0, 0, 0), (0, 0, 4), None), "Torso": ((0, 0, 12), (0, 0, 24), "Root"),
    "Head": ((0, 0, 24), (0, 0, 32), "Torso"), "RightArm": ((-6, 0, 22), (-6, 0, 12), "Torso"),
    "LeftArm": ((6, 0, 22), (6, 0, 12), "Torso"), "RightLeg": ((-2, 0, 12), (-2, 0, 0), "Root"),
    "LeftLeg": ((2, 0, 12), (2, 0, 0), "Root"),
}
COLORS = {"Torso": (0.0, 0.66, 0.66, 1), "Head": (0.78, 0.59, 0.5, 1), "RightArm": (0.78, 0.59, 0.5, 1),
          "LeftArm": (0.78, 0.59, 0.5, 1), "RightLeg": (0.23, 0.23, 0.61, 1), "LeftLeg": (0.23, 0.23, 0.61, 1)}


def v(p):
    return tuple(c * PX for c in p)


def build_rig():
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    for a in list(bpy.data.actions):
        bpy.data.actions.remove(a)
    scn = bpy.context.scene
    scn.render.fps = FPS
    arm = bpy.data.armatures.new("VW_MC")
    rig = bpy.data.objects.new("VW_MC_Rig", arm)
    scn.collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.object.mode_set(mode="EDIT")
    for name, (h, t, parent) in BONES.items():
        b = arm.edit_bones.new(name)
        b.head, b.tail, b.roll = v(h), v(t), 0.0
        if parent:
            b.parent = arm.edit_bones[parent]
    bpy.ops.object.mode_set(mode="OBJECT")
    for name, (size, c) in PARTS.items():
        verts = []
        for dx in (-0.5, 0.5):
            for dy in (-0.5, 0.5):
                for dz in (-0.5, 0.5):
                    verts.append(v((c[0] + dx * size[0], c[1] + dy * size[1], c[2] + dz * size[2])))
        faces = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
        me = bpy.data.meshes.new(name)
        me.from_pydata(verts, [], faces)
        m = bpy.data.materials.new(name + "_Mat")
        m.use_nodes = True
        m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = COLORS[name]
        me.materials.append(m)
        o = bpy.data.objects.new(name, me)
        scn.collection.objects.link(o)
        o.vertex_groups.new(name=name).add(list(range(8)), 1.0, "REPLACE")
        o.modifiers.new("Armature", "ARMATURE").object = rig
        o.parent = rig
    for pb in rig.pose.bones:
        pb.rotation_mode = "XYZ"
    # preview camera, light, ground
    bpy.ops.mesh.primitive_plane_add(size=6, location=(0, 0, 0))
    bpy.context.active_object.name = "Ground"
    tgt = bpy.data.objects.new("CamTarget", None)
    scn.collection.objects.link(tgt)
    tgt.location = (0, 0, 1.0)
    cam = bpy.data.objects.new("PreviewCam", bpy.data.cameras.new("PreviewCam"))
    scn.collection.objects.link(cam)
    cam.location = (3.2, -4.2, 2.0)  # front-right three-quarter (character faces -Y)
    tc = cam.constraints.new("TRACK_TO")
    tc.target, tc.track_axis, tc.up_axis = tgt, "TRACK_NEGATIVE_Z", "UP_Y"
    cam.data.lens = 40
    scn.camera = cam
    sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN"))
    scn.collection.objects.link(sun)
    sun.rotation_euler = (0.7, 0.3, 0.8)
    return rig


def action_fcurves(act):
    """F-curves of an Action on both the legacy API and Blender 4.4+/5.x layered actions."""
    if hasattr(act, "fcurves") and not hasattr(act, "layers"):
        return list(act.fcurves)
    out = []
    for layer in act.layers:
        for strip in layer.strips:
            for bag in strip.channelbags:
                out.extend(bag.fcurves)
    return out


def make_action(rig, name, frames, keys, loop=True, interp="BEZIER"):
    """keys: {bone: [(frame, (rx, ry, rz) deg, (lx, ly, lz) px or None), ...]} (the pack's format)."""
    act = bpy.data.actions.new("VW_" + name)
    rig.animation_data_create()
    rig.animation_data.action = act
    for pb in rig.pose.bones:
        pb.rotation_euler = (0, 0, 0)
        pb.location = (0, 0, 0)
    for bone, ks in keys.items():
        pb = rig.pose.bones[bone]
        for fr, rot, loc in ks:
            pb.rotation_euler = tuple(math.radians(a) for a in rot)
            pb.keyframe_insert("rotation_euler", frame=fr)
            if loc is not None:
                assert bone in ("Root", "Torso"), "location keys only on Root/Torso"
                # The tables give armature axes (Z up); pb.location is in bone-local axes.
                pb.location = pb.bone.matrix_local.to_3x3().inverted() @ Vector(tuple(c * PX for c in loc))
                pb.keyframe_insert("location", frame=fr)
    for fc in action_fcurves(act):
        for kp in fc.keyframe_points:
            kp.interpolation = interp
            kp.handle_left_type = kp.handle_right_type = "AUTO_CLAMPED"
        if loop:
            fc.modifiers.new("CYCLES")
    act.frame_range = (0, frames)
    act.use_frame_range = True
    act.use_fake_user = True
    act["vw_loop"] = bool(loop)
    return act


def cyc(period, amp, axis=0, phase=0.0, steps=4):
    out = []
    for i in range(steps + 1):
        t = i / steps
        a = amp * math.sin(2 * math.pi * (t + phase))
        rot = [0, 0, 0]
        rot[axis] = round(a, 3)
        out.append((round(t * period), tuple(rot), None))
    return out


def hold(frames, pose):
    """A static pose as a 2-key loop: pose = {bone: (rx, ry, rz)}."""
    return {b: [(0, r, None), (frames, r, None)] for b, r in pose.items()}


def clips():
    # ---- mc_pack clips, ported verbatim from build_pack.py ----
    W = 20
    walk = {
        "RightLeg": cyc(W, 35, 0, 0.0, 8), "LeftLeg": cyc(W, 35, 0, .5, 8),
        "RightArm": cyc(W, 30, 0, .5, 8), "LeftArm": cyc(W, 30, 0, 0.0, 8),
        "Torso": [(f, (0, 0, 0), (0, 0, .35 * abs(math.sin(2 * math.pi * f / W)))) for f in range(0, W + 1, W // 8)],
        "Head": [(f, (0, 2 * math.sin(2 * math.pi * f / W), 0), None) for f in range(0, W + 1, W // 4)],
    }
    R = 14
    run = {
        "RightLeg": cyc(R, 55, 0, 0.0, 8), "LeftLeg": cyc(R, 55, 0, .5, 8),
        "RightArm": cyc(R, 50, 0, .5, 8), "LeftArm": cyc(R, 50, 0, 0.0, 8),
        "Torso": [(0, (8, 0, 0), (0, 0, 0))] + [(f, (8, 0, 0), (0, 0, .7 * abs(math.sin(2 * math.pi * f / R)))) for f in range(2, R + 1, 2)],
    }
    I = 80
    idle = {
        "RightArm": [(f, (2 * math.sin(2 * math.pi * f / I), 0, 3 + 2.5 * math.sin(2 * math.pi * f / I)), None) for f in range(0, I + 1, 20)],
        "LeftArm": [(f, (-2 * math.sin(2 * math.pi * f / I), 0, -3 - 2.5 * math.sin(2 * math.pi * f / I)), None) for f in range(0, I + 1, 20)],
        "Head": [(0, (0, 0, 0), None), (20, (3, 0, 4), None), (40, (0, 0, 0), None), (60, (-2, 0, -5), None), (80, (0, 0, 0), None)],
        "Torso": [(f, (0, 0, 0), (0, 0, .15 * (1 - math.cos(2 * math.pi * f / I)) / 2)) for f in range(0, I + 1, 20)],
    }
    swing = {
        "RightArm": [(0, (0, 0, 0), None), (2, (60, 0, 15), None), (5, (-110, 0, -20), None), (6, (-100, 0, -18), None), (12, (0, 0, 0), None)],
        "Torso": [(0, (0, 0, 0), None), (2, (0, -12, 0), None), (5, (0, 18, 0), None), (12, (0, 0, 0), None)],
        "Head": [(0, (0, 0, 0), None), (5, (0, 0, -8), None), (12, (0, 0, 0), None)],
    }
    S = 40
    # Sneak is no longer the pack's: re-authored 2026-11-10 (Aiden: crouching looks weird) as the crouch in pack_clips.py, CROUCH_TILT 24, CROUCH_DROP 3, CROUCH_BACK 4.5, CROUCH_ARM 4 and
    # CROUCH_ARM_OUT 0.04. It plays when Theme.Polish is off; check_pack.check_crouch holds Crouch_Idle and Crouch_Walk to it. The chest leans about the neck: Root carries the legs back, the
    # Torso key puts the neck back over his feet's origin, 3 px down. The head is level, the arms lie along the chest, the legs stand straight.
    sn_tilt, sn_drop, sn_back, sn_arm, sn_out = 24.0, 3.0, 4.5, 4.0, math.degrees(math.atan(0.04))
    sn_y = 12 * math.sin(math.radians(sn_tilt)) - sn_back  # armature axes: +Y is back
    sn_z = 12 - sn_drop - 12 * math.cos(math.radians(sn_tilt))
    sneak = {
        "Root": [(0, (0, 0, 0), (0, sn_back, 0)), (S, (0, 0, 0), (0, sn_back, 0))],
        "Torso": [(f, (sn_tilt, 0, 0), (0, sn_y, sn_z + .2 * math.sin(2 * math.pi * f / S))) for f in range(0, S + 1, 10)],
        "Head": [(0, (-sn_tilt, 0, 0), None), (S, (-sn_tilt, 0, 0), None)],
        "RightArm": [(0, (-sn_arm, 0, sn_out), None), (S, (-sn_arm, 0, sn_out), None)], "LeftArm": [(0, (-sn_arm, 0, -sn_out), None), (S, (-sn_arm, 0, -sn_out), None)],
        "RightLeg": [(0, (0, 0, 0), None), (S, (0, 0, 0), None)], "LeftLeg": [(0, (0, 0, 0), None), (S, (0, 0, 0), None)],
    }
    # ---- new clips ----
    jump = {  # 0.3 s: crouch-lift, arms swing up and out
        "RightArm": [(0, (0, 0, 0), None), (4, (-35, 0, 18), None), (9, (-25, 0, 12), None)],
        "LeftArm": [(0, (0, 0, 0), None), (4, (-35, 0, -18), None), (9, (-25, 0, -12), None)],
        "RightLeg": [(0, (0, 0, 0), None), (4, (-18, 0, 0), None), (9, (-10, 0, 0), None)],
        "LeftLeg": [(0, (0, 0, 0), None), (4, (12, 0, 0), None), (9, (8, 0, 0), None)],
        "Torso": [(0, (0, 0, 0), (0, 0, -0.6)), (4, (4, 0, 0), (0, 0, 0)), (9, (2, 0, 0), (0, 0, 0))],
    }
    F = 18
    fall = {  # 0.6 s loop: arms out and flapping slightly, legs split
        "RightArm": [(0, (-20, 0, 35), None), (9, (-28, 0, 42), None), (F, (-20, 0, 35), None)],
        "LeftArm": [(0, (-20, 0, -35), None), (9, (-28, 0, -42), None), (F, (-20, 0, -35), None)],
        "RightLeg": [(0, (-12, 0, 4), None), (9, (-8, 0, 6), None), (F, (-12, 0, 4), None)],
        "LeftLeg": [(0, (10, 0, -4), None), (9, (6, 0, -6), None), (F, (10, 0, -4), None)],
        "Head": [(0, (6, 0, 0), None), (F, (6, 0, 0), None)],
    }
    hold_item = hold(3, {"RightArm": (-20, 0, 0)})
    hold_sword = hold(3, {"RightArm": (-25, 0, 8)})
    hold_block = hold(3, {"RightArm": (-30, 0, 0)})
    hold_bow = hold(3, {"RightArm": (-88, 0, 8), "LeftArm": (-90, 0, -28), "Head": (0, 0, -6)})
    bow_draw = {  # 0.6 s, holds the last frame: right hand pulls back to the cheek
        "RightArm": [(0, (-88, 0, 8), None), (18, (-84, 0, 32), None)],
        "LeftArm": [(0, (-90, 0, -28), None), (18, (-92, 0, -30), None)],
        "Head": [(0, (0, 0, -6), None), (18, (0, 0, -10), None)],
    }
    bow_release = {  # 0.15 s snap
        "RightArm": [(0, (-84, 0, 32), None), (2, (-90, 0, 4), None), (5, (-88, 0, 8), None)],
        "LeftArm": [(0, (-92, 0, -30), None), (2, (-86, 0, -26), None), (5, (-90, 0, -28), None)],
    }
    eat = {  # 0.8 s: hand to mouth twice
        "RightArm": [(0, (0, 0, 0), None), (5, (-75, 0, -28), None), (9, (-68, 0, -24), None), (13, (-78, 0, -28), None),
                     (17, (-68, 0, -24), None), (24, (0, 0, 0), None)],
        "Head": [(0, (0, 0, 0), None), (5, (8, 0, 0), None), (9, (4, 0, 0), None), (13, (8, 0, 0), None), (17, (4, 0, 0), None), (24, (0, 0, 0), None)],
    }
    block_place = {"RightArm": [(0, (0, 0, 0), None), (2, (-50, 0, -6), None), (6, (0, 0, 0), None)]}
    block_mine = {  # 0.3 s loop: short repeated chop
        "RightArm": [(0, (-35, 0, -4), None), (4, (-78, 0, -10), None), (9, (-35, 0, -4), None)],
        "Torso": [(0, (0, 0, 0), None), (4, (0, 0, 6), None), (9, (0, 0, 0), None)],
    }
    hit_flinch = {
        "Torso": [(0, (0, 0, 0), None), (2, (-8, 0, 0), None), (8, (0, 0, 0), None)],
        "Head": [(0, (0, 0, 0), None), (2, (-10, 0, 0), None), (8, (0, 0, 0), None)],
    }
    death = {  # 0.5 s sideways tip-over about the feet, holds the last frame
        "Root": [(0, (0, 0, 0), None), (6, (0, 0, 30), None), (15, (0, 0, 90), None)],
        "RightArm": [(0, (0, 0, 0), None), (15, (0, 0, 20), None)],
        "LeftArm": [(0, (0, 0, 0), None), (15, (0, 0, -20), None)],
    }
    mannequin = hold(3, {"RightArm": (-15, 0, 8), "LeftArm": (0, 0, -8), "Head": (0, 0, 8), "RightLeg": (-4, 0, 3), "LeftLeg": (4, 0, -3)})
    victory = hold(3, {"RightArm": (-170, 0, 6), "LeftArm": (0, 0, -12), "Head": (10, 0, 0)})
    return [
        ("Idle", idle, I, True), ("Walk", walk, W, True), ("Run", run, R, True), ("Jump", jump, 9, False),
        ("Fall", fall, F, True), ("Sneak", sneak, S, True), ("HoldItem", hold_item, 3, True),
        ("HoldSword", hold_sword, 3, True), ("HoldBlock", hold_block, 3, True), ("HoldBow", hold_bow, 3, True),
        ("Swing", swing, 12, False), ("BowDraw", bow_draw, 18, False), ("BowRelease", bow_release, 5, False),
        ("Eat", eat, 24, False), ("BlockPlace", block_place, 6, False), ("BlockMine", block_mine, 9, True),
        ("HitFlinch", hit_flinch, 8, False), ("Death", death, 15, False),
        ("Pose_Mannequin", mannequin, 3, True), ("Pose_Victory", victory, 3, True),
    ]


# ─── Voxel 3D round: the Cut_ and Class_ clips ───────────────────────────────
#
# The 20 clips above keep their tables and their Bezier keys. These 15 are written differently, because a rigid
# six-joint rig only reads as weighty if its feet stay planted and its parts arrive at different times:
#
#   Keys are poses in character space, in px: r = toward the character's right, f = forward, u = up. A key is
#   (frame, ease, {channels}); ease says how that key moves on to the next, and a channel keys only when named.
#   hip (r, f, u)  Root offset; u lifts the whole body off its grounded height (a hop) or sinks it
#   yaw deg        Root turn about the feet, left positive
#   rf, lf         foot targets (r, f, lift). The legs are solved to reach them and the hips drop to fit, so a wide
#                  stance really is lower, feet do not slide, and stepping lifts and plants a foot
#   T, H           Torso and Head rotation_euler in degrees: X forward, Y turns left, Z leans right
#   ra, la         arms: D(out, fwd, up) a direction in the torso's space (out = away from the body on that side),
#                  or AIM(r, f, u) a point in the character's start space, so a hand stays on the lid while the body heaves
#
# Lag per channel gives overlap: the head and arms arrive a frame or two after the torso. Everything is baked to one
# key per frame, so the ease curves survive; export_clips.py thins them as usual.

STANCE_R, STANCE_L = (2, 0, 0), (-2, 0, 0)


def D(out, fwd, up):
    return ("dir", out, fwd, up)


def AIM(r, f, u):
    return ("aim", r, f, u)


REST_R, REST_L = D(0.02, 0, -1), D(0.02, 0, -1)


def stage_px(x, y, z):
    """A point of the vault (Roblox studs) in the character's start space, from Anchor_Character (6.5, 0, -0.8) facing (-1, 0, -1)."""
    dx, dz = x - 6.5, z + 0.8
    k = math.sqrt(0.5)
    fwd, right = -k * dx - k * dz, k * dx - k * dz
    s = 1 / (STUDS_PER_PX)
    return (right * s, fwd * s, y * s)


STUDS_PER_PX = 3 / 16


def _back(s):
    return lambda t: 1 + (s + 1) * (t - 1) ** 3 + s * (t - 1) ** 2


def _spring(t):
    v = 1 - math.exp(-6 * t) * math.cos(3 * math.pi * t)
    return v + (1 - (1 - math.exp(-6) * math.cos(3 * math.pi))) * t


EASES = {
    "lin": lambda t: t,
    "in": lambda t: t * t,  # gathering speed
    "in3": lambda t: t * t * t,  # falling into a hit
    "out": lambda t: 1 - (1 - t) ** 2,
    "snap": lambda t: 1 - (1 - t) ** 4,  # most of the move in the first frames
    "io": lambda t: t * t * (3 - 2 * t),
    "back": _back(1.70158),  # overshoots by about 10%
    "back2": _back(3.0),  # overshoots by about 20%
    "spring": _spring,  # overshoots, comes back, settles
}
CHANNELS = ("hip", "yaw", "rf", "lf", "T", "H", "ra", "la", "body", "to")  # "to" (r, f, u) px moves the torso on the hips and leaves the legs where they are (pack_clips.py)
BODY_PIVOT_PX = 12.0  # the "body" channel (pack_clips.py) turns the whole rig, feet included, about the hips
LEG_PX = 12.0


def _tracks(keys, frames, loop):
    tracks = {c: [] for c in CHANNELS}
    for fr, ease, pose in keys:
        assert ease in EASES, ease
        for c, val in pose.items():
            assert c in tracks, c
            tracks[c].append((fr, ease, val))
    for c, ks in tracks.items():
        ks.sort(key=lambda k: k[0])
        if loop and ks and ks[-1][0] < frames:
            ks.append((frames, "lin", ks[0][2]))
    return tracks


def _span(ks, f):
    """(value a, value b, eased alpha) around frame f."""
    if f <= ks[0][0]:
        return ks[0][2], ks[0][2], 0.0
    for i in range(len(ks) - 1):
        if f < ks[i + 1][0]:
            a = (f - ks[i][0]) / (ks[i + 1][0] - ks[i][0])
            return ks[i][2], ks[i + 1][2], EASES[ks[i][1]](a)
    return ks[-1][2], ks[-1][2], 0.0


def _num(ks, f, default):
    if not ks:
        return default
    a, b, e = _span(ks, f)
    if isinstance(a, tuple):
        return tuple(x + (y - x) * e for x, y in zip(a, b))
    return a + (b - a) * e


def bake_pose_clip(rig, keys, frames, loop, lag=None):
    """Evaluates pose keys once per frame into make_action's table."""
    lag = lag or {}
    tracks = _tracks(keys, frames, loop)
    q_bone = {b.name: b.matrix_local.to_quaternion() for b in rig.data.bones}
    down = Vector((0, 0, -1))

    def at(c, f):
        g = f - lag.get(c, 0)
        if loop:
            g %= frames
        return g

    def leg_or_arm_basis(bone, direction):
        q = down.rotation_difference(direction.normalized())
        return q_bone[bone].inverted() @ q @ q_bone[bone]

    def arm_q(spec, side, m_root_q, root_loc, torso_q, f):
        """The arm's rotation in armature rest axes, from either kind of key, given this frame's body."""
        sx = -1 if side == "R" else 1  # armature X of the shoulder, and of "out"
        if spec[0] == "dir":
            d = Vector((sx * spec[1], -spec[2], spec[3]))
        else:
            pivot = Vector((0, 0, 12.0))
            s = root_loc + m_root_q @ (pivot + torso_q @ (Vector((sx * 6.0, 0, 22.0)) - pivot))
            d = (m_root_q @ torso_q).inverted() @ (Vector((-spec[1], -spec[2], spec[3])) - s)
        q = down.rotation_difference(d.normalized())
        if len(spec) > 4:  # a twist about the arm, from pack_clips.TW
            q = q @ Quaternion(down, math.radians(spec[4]))
        return q

    out = {b: [] for b in ("Root", "Torso", "Head", "RightArm", "LeftArm", "RightLeg", "LeftLeg")}
    prev = {}
    for f in range(0, frames + 1):
        hr, hf, hu = _num(tracks["hip"], at("hip", f), (0, 0, 0))
        yaw = _num(tracks["yaw"], at("yaw", f), 0.0)
        rf = _num(tracks["rf"], at("rf", f), STANCE_R)
        lf = _num(tracks["lf"], at("lf", f), STANCE_L)
        t_rot = _num(tracks["T"], at("T", f), (0, 0, 0))
        h_rot = _num(tracks["H"], at("H", f), (0, 0, 0))
        yq = Quaternion((0, 0, 1), math.radians(yaw))
        xy = Vector((-hr, -hf, 0))

        # The hips sit as low as the most stretched leg needs: a wide stance is a lower stance.
        heights = []
        hip_world = {}
        for name, foot, sx in (("R", rf, -2.0), ("L", lf, 2.0)):
            hw = xy + yq @ Vector((sx, 0, 0))
            hip_world[name] = hw
            d = math.hypot(-foot[0] - hw.x, -foot[1] - hw.y)
            heights.append(foot[2] + math.sqrt(max(LEG_PX ** 2 - d * d, 1.0)))
        z = min(heights) - LEG_PX + hu
        root_loc = Vector((xy.x, xy.y, z))

        def leg(name, foot, bone):
            sx = -2.0 if name == "R" else 2.0
            target = Vector((-foot[0], -foot[1], foot[2] + hu))
            hw = Vector((hip_world[name].x, hip_world[name].y, z + 12.0))
            return leg_or_arm_basis(bone, yq.inverted() @ (target - hw))

        torso_basis = Euler(tuple(math.radians(a) for a in t_rot), "XYZ").to_quaternion()
        torso_q = q_bone["Torso"] @ torso_basis @ q_bone["Torso"].inverted()

        def arm(track, default, side, bone):
            ks = tracks[track]
            if not ks:
                q = arm_q(default, side, yq, root_loc, torso_q, f)
            else:
                a, b, e = _span(ks, at(track, f))
                qa = arm_q(a, side, yq, root_loc, torso_q, f)
                qb = arm_q(b, side, yq, root_loc, torso_q, f)
                delta = qa.rotation_difference(qb)
                axis, angle = delta.to_axis_angle()
                if angle > math.pi:
                    angle -= 2 * math.pi
                q = qa @ Quaternion(axis, angle * e)
            return q_bone[bone].inverted() @ q @ q_bone[bone]

        parts = {
            "RightLeg": leg("R", rf, "RightLeg"),
            "LeftLeg": leg("L", lf, "LeftLeg"),
            "RightArm": arm("ra", REST_R, "R", "RightArm"),
            "LeftArm": arm("la", REST_L, "L", "LeftArm"),
        }
        for bone, q in parts.items():
            e = q.to_euler("XYZ", prev[bone]) if bone in prev else q.to_euler("XYZ")
            prev[bone] = e
            out[bone].append((f, tuple(math.degrees(a) for a in e), None))
        torso_at = _num(tracks["to"], at("to", f), None)  # a location key on the Torso bone alone, as Sneak's table does it
        out["Torso"].append((f, tuple(t_rot), None if torso_at is None else (-torso_at[0], -torso_at[1], torso_at[2])))
        out["Head"].append((f, tuple(h_rot), None))
        if tracks["body"]:
            pitch, turn, roll = _num(tracks["body"], at("body", f), (0, 0, 0))
            bq = Quaternion((0, 0, 1), math.radians(turn)) @ Quaternion((1, 0, 0), math.radians(pitch)) @ Quaternion((0, 1, 0), math.radians(-roll))
            pivot = Vector((0, 0, BODY_PIVOT_PX))
            loc = root_loc + pivot - bq @ pivot
            q = q_bone["Root"].inverted() @ (bq @ yq) @ q_bone["Root"]
            e = q.to_euler("XYZ", prev["Root"]) if "Root" in prev else q.to_euler("XYZ")
            prev["Root"] = e
            out["Root"].append((f, tuple(math.degrees(a) for a in e), (loc.x, loc.y, loc.z)))
        else:
            out["Root"].append((f, (0, yaw, 0), (root_loc.x, root_loc.y, root_loc.z)))
    return out


def voxel3d_clips(rig):
    made = []

    def add(name, frames, loop, keys, lag=None):
        made.append((name, bake_pose_clip(rig, keys, frames, loop, lag), frames, loop))

    # ---- Cut_WalkIn, 0.53 s: two quick steps and a third to plant, rocks on the stop, ends looking at the chest ----
    add("Cut_WalkIn", 16, False, [
        (0, "lin", {"hip": (0, -14, 0), "T": (12, -5, 0), "H": (-6, 6, 0), "ra": D(0.08, 0.6, -0.8), "la": D(0.08, -0.5, -0.85)}),
        (0, "in", {"rf": (2, -19, 0), "lf": (-2, -9, 0)}),
        (5, "lin", {"hip": (0, -7, 0)}),
        (5, "lin", {"T": (10, 6, 0), "ra": D(0.08, -0.5, -0.85), "la": D(0.08, 0.6, -0.8)}),
        (2, "lin", {"rf": (2, -11, 3.5)}),
        (5, "lin", {"rf": (2, -3, 0)}),
        (3, "lin", {"lf": (-2, -9, 0)}),
        (6, "lin", {"lf": (-2, -3, 3.5)}),
        (8, "lin", {"lf": (-2, 2, 0)}),
        (9, "out", {"hip": (0, 0.5, 0), "T": (11, -4, 0), "ra": D(0.08, 0.5, -0.85), "la": D(0.12, -0.2, -0.95)}),
        (9, "lin", {"rf": (2, -3, 0)}),
        (10, "lin", {"rf": (2, -1, 2)}),
        (11, "lin", {"rf": (2, 0, 0)}),
        (11, "out", {"hip": (0, 1.5, 0), "T": (13, 2, 0), "H": (8, 14, 0)}),
        (13, "io", {"hip": (0, -0.6, 0), "T": (-3, 5, 0), "H": (-3, 26, -2), "ra": D(0.12, -0.15, -0.95), "la": D(0.12, 0.2, -0.95)}),
        (16, "io", {"hip": (0, 0, 0), "T": (1, 6, 0), "H": (2, 24, -2), "ra": D(0.05, 0.02, -1), "la": D(0.05, 0.02, -1)}),
    ], lag={"H": 1, "ra": 1, "la": 1})

    # ---- Cut_Recoil, 0.6 s: the slam throws him up and away from the chest (his left), arms up. The first 0.35 s is what plays ----
    add("Cut_Recoil", 18, False, [
        (0, "snap", {"hip": (0, 0, 0), "T": (0, 0, 0), "H": (2, 24, -2), "ra": D(0.05, 0.02, -1), "la": D(0.05, 0.02, -1)}),
        (2, "out", {"hip": (3.5, -2, 3), "T": (-16, -12, 12), "H": (-14, 6, 10), "ra": D(0.25, 0.75, 0.6), "la": D(0.5, 0.75, 0.45)}),
        (0, "in", {"rf": (2, 0, 0), "lf": (-2, 0, 0)}),
        (2, "in", {"rf": (5, -3, 0), "lf": (-1, -1, 0)}),
        (5, "snap", {"hip": (4, -3, 0), "T": (-5, -8, 8), "H": (0, 10, 4), "ra": D(0.22, 0.7, 0.45), "la": D(0.45, 0.75, 0.3)}),
        (5, "lin", {"rf": (7, -4, 0), "lf": (0, 0.5, 0)}),
        (8, "io", {"hip": (3, -2, 0), "T": (-1, -3, 5), "H": (3, 22, 0), "ra": D(0.2, 0.45, -0.25), "la": D(0.3, 0.5, -0.2)}),
        (9, "lin", {"lf": (0, 0.5, 0), "rf": (7, -4, 0)}),
        (11, "lin", {"rf": (4.5, -2, 1.5)}),
        (13, "io", {"hip": (0.5, -0.4, 0), "T": (2, 4, 1), "H": (4, 26, -2), "ra": D(0.06, 0.1, -1), "la": D(0.08, 0.15, -1), "rf": (2, 0, 0), "lf": (-2, 0, 0)}),
        (18, "lin", {"hip": (0, 0, 0), "T": (0, 3, 0), "H": (2, 22, -2), "ra": D(0.03, 0.02, -1), "la": D(0.03, 0.02, -1)}),
    ], lag={"H": 1, "ra": 0.5, "la": 1})

    # ---- Cut_LidHeave, exactly 1.2 s (36 frames). Steps in beside the chest, turns to it, both hands on the lid's corner.
    # Yanks peak on frames 11, 20, 29: the RattleTick events in tools/anim/export_prop_clips.py. Frame 36 is the burst. ----
    grab_r = stage_px(2.95, 3.4, 1.0)  # the lid's rim at the front corner
    grab_l = stage_px(3.0, 3.4, 2.2)  # the rim on its side
    hips = stage_px(5.35, 0, 1.1)
    front = stage_px(4.65, 0, 1.45)
    rear = stage_px(6.1, 0, 0.8)
    step_lift = 0.3 / STUDS_PER_PX  # the front foot stands on the pedestal's lower step

    # Toward the lid, along which the hips rock.
    mid = ((grab_r[0] + grab_l[0]) / 2, (grab_r[1] + grab_l[1]) / 2)
    ax = (mid[0] - hips[0], mid[1] - hips[1])
    al = math.hypot(*ax)
    ax = (ax[0] / al, ax[1] / al)
    YAW = math.degrees(math.atan2(-ax[0], ax[1]))
    BLOWN = {"hip": (0.5, -0.8, 1.0), "T": (-30, -8, 6), "H": (-22, 14, 8), "ra": D(0.8, 0.3, 0.6), "la": D(0.85, 0.25, 0.55)}
    BLOWN_FEET = {"lf": (-3.5, 3.0, 4.5), "rf": (3.0, -3.5, 0)}

    def body(along, u=0.0, side=0.0):
        return (hips[0] + ax[0] * along - ax[1] * side, hips[1] + ax[1] * along + ax[0] * side, u)

    def hands(rise_r=0.0, rise_l=0.0):
        return {"ra": AIM(grab_r[0], grab_r[1], grab_r[2] + rise_r), "la": AIM(grab_l[0], grab_l[1], grab_l[2] + rise_l)}

    # A heave is a deadlift: hips back and chest down, then hips drive in as the chest comes up, so the shoulders rise
    # while the arms stay taut and the hands stay on the rim. Rises follow the lid (LIFT in export_prop_clips.py).
    add("Cut_LidHeave", 36, False, [
        # Reach: a dip, the left foot steps at the chest, the right follows, the body turns into it.
        (0, "in", {"hip": (0, 0, 0), "yaw": 0, "T": (0, 3, 0), "H": (2, 22, -2), "ra": D(0.03, 0.02, -1), "la": D(0.03, 0.02, -1)}),
        (2, "out", {"hip": (-1, 0, 0), "yaw": 8, "T": (9, 14, -5), "H": (6, 30, 0), "ra": D(0.1, 0.2, -0.9), "la": D(0.2, 0.2, -0.9)}),
        (1, "lin", {"lf": STANCE_L}),
        (3, "lin", {"lf": (front[0] * 0.5, front[1] * 0.5, 3.0)}),
        (5, "lin", {"lf": (front[0], front[1], step_lift)}),
        (3, "lin", {"rf": STANCE_R}),
        (5, "lin", {"rf": ((rear[0] + 2) * 0.5, rear[1] * 0.5, 2.5)}),
        (7, "lin", {"rf": (rear[0], rear[1], 0)}),
        (6, "back", {"hip": body(-0.5), "yaw": YAW, "T": (26, 2, 0), "H": (-8, 6, 0), "ra": D(0.1, 0.95, 0.15), "la": D(0.1, 0.95, 0.15)}),
        # Grab: the hands land on the rim and the body sinks onto them.
        (8, "out", {"hip": body(-1.5, -0.2), "T": (36, 0, -2), "H": (-6, 4, 0), **hands()}),
        # First yank, small.
        (9, "snap", {"hip": body(-2.0, -0.2), "T": (39, 0, 0), "H": (-2, 4, 0)}),
        (11, "out", {"hip": body(0.0, 0.2), "T": (24, -3, 3), "H": (-12, 2, 3), **hands(1.5, 1.3)}),
        (14, "in", {"hip": body(-2.0, -0.2), "T": (38, 2, -2), "H": (-3, 6, -2), **hands()}),
        # Second, bigger.
        (17, "snap", {"hip": body(-2.8, -0.3), "T": (43, 2, -3), "H": (0, 6, -3)}),
        (20, "out", {"hip": body(1.0, 0.4), "T": (16, -4, 5), "H": (-16, 2, 5), **hands(2.8, 2.3)}),
        (23, "in", {"hip": body(-2.4, -0.2), "T": (40, 3, -3), "H": (-2, 6, -4), **hands()}),
        # Third, with everything.
        (26, "snap", {"hip": body(-3.4, -0.4), "T": (47, 3, -4), "H": (2, 8, -4)}),
        (29, "out", {"hip": body(1.8, 0.7), "T": (8, -6, 7), "H": (-20, 0, 6), **hands(4.3, 3.6)}),
        (32, "in", {"hip": body(-2.6, -0.2), "T": (42, 3, -3), "H": (-2, 6, -4), **hands(0.6, 0.5)}),
        # Gather: lower and tighter than ever, then the lid goes. Blown back, arms flung, the front foot off the step.
        (34, "snap", {"hip": body(-3.8, -0.4), "T": (51, 0, 0), "H": (4, 2, 0), **hands(1.5, 1.3)}),
        # He lands back over the anchor, so nothing slides when this clip hands over. Cut_Stagger starts on this same pose.
        (36, "lin", dict(BLOWN, yaw=YAW - 18)),
        (34, "lin", {"lf": (front[0], front[1], step_lift), "rf": (rear[0], rear[1], 0)}),
        (36, "lin", BLOWN_FEET),
    ], lag={"H": 0.75})

    # ---- Cut_Stagger, 1.2 s, played at LidOpen. Picks up on the pose LidHeave ends on: still flying back, arms wheeling, plants
    # the rear foot, catches himself, rocks forward over his feet, then follows the item with his head as it rises out of the
    # chest and over him, and his arms come up to meet it. Ends on Cut_HoldAloft's first frame. ----
    add("Cut_Stagger", 36, False, [
        (0, "out", dict(BLOWN, yaw=YAW - 18)),
        (0, "lin", BLOWN_FEET),
        # Momentum carries him on: the rear foot reaches back, arms wheel.
        (3, "lin", {"rf": (3.5, -5.0, 1.5)}),
        (4, "in", {"hip": (1.5, -3.2, 1.6), "yaw": YAW - 24, "T": (-34, -12, 8), "H": (-20, 22, 8), "ra": D(0.75, -0.25, 0.65), "la": D(0.95, 0.1, 0.3)}),
        (5, "snap", {"rf": (3.5, -7.5, 0)}),
        # The rear foot takes his weight; he folds over it and the front foot comes down.
        (7, "out", {"hip": (1.8, -4.6, 0), "yaw": YAW - 26, "T": (-12, -8, 6), "H": (-12, 28, 4), "ra": D(0.9, 0.0, 0.1), "la": D(0.85, -0.3, -0.15)}),
        (5, "lin", {"lf": (-3.5, 3.0, 3.5)}),
        (8, "snap", {"lf": (-3.5, 0.5, 0)}),
        # Over-corrects forward: arms swing through, a little hop step with the rear foot.
        (11, "out", {"hip": (1.2, -1.6, 0), "yaw": YAW - 28, "T": (11, -3, 2), "H": (-6, 30, 0), "ra": D(0.45, 0.45, -0.7), "la": D(0.45, 0.5, -0.7)}),
        (11, "lin", {"rf": (3.5, -7.5, 0)}),
        (13, "lin", {"rf": (3.8, -5.0, 2.0)}),
        (15, "in", {"rf": (4.0, -2.5, 0)}),
        (15, "io", {"hip": (1.0, -2.0, 0), "yaw": YAW - 30, "T": (-3, 0, 1), "H": (-12, 30, 0), "ra": D(0.25, 0.35, -0.85), "la": D(0.25, 0.35, -0.85)}),
        # Watches it come: the head climbs and comes round as the item arcs overhead, arms lifting in wonder.
        (22, "io", {"hip": (0.9, -0.8, 0), "yaw": YAW - 36, "T": (-5, 2, 1), "H": (-24, 26, 0), "ra": D(0.45, 0.65, -0.05), "la": D(0.45, 0.65, -0.05)}),
        (20, "lin", {"rf": (4.0, -2.5, 0)}),
        (23, "lin", {"rf": (4.3, -1.0, 1.5)}),
        (25, "in", {"rf": (4.5, 0, 0)}),
        (24, "lin", {"lf": (-3.5, 0.5, 0)}),
        (27, "lin", {"lf": (-4.2, 0.2, 1.2)}),
        (29, "in", {"lf": (-4.5, 0, 0)}),
        (29, "io", {"hip": (0.9, -0.2, 0.5), "yaw": 12, "T": (-5, 0, 2), "H": (-28, 8, 2), "ra": D(0.38, 0.5, 0.65), "la": D(0.38, 0.5, 0.65)}),
        # Hands up to take it: the start of Cut_HoldAloft.
        (36, "lin", {"hip": (0.9, 0, 0), "yaw": 0, "T": (-3, 0, 2), "H": (-8, 0, 2), "ra": D(0.3, 0.3, 1), "la": D(0.3, 0.3, 1)}),
    ], lag={"H": 1, "ra": 0.5, "la": 1})

    # ---- Cut_HoldAloft, 1.6 s loop: the classic item-get. Arms straight up, chest out, chin up, a proud double bob ----
    # The arm only reaches head-top height from the shoulder, so straight up would just press the hands against the
    # head. A slight V puts the hands clear of it, at the lower corners of whatever is held above.
    up, lo = D(0.3, 0.3, 1), D(0.32, 0.36, 1)
    add("Cut_HoldAloft", 48, True, [
        (0, "io", {"hip": (0.9, 0, 0), "rf": (4.5, 0, 0), "lf": (-4.5, 0, 0), "T": (-3, 0, 2), "H": (-8, 0, 2), "ra": up, "la": up}),
        (12, "io", {"hip": (0, 0, -1.4), "T": (-1, 0, 0), "H": (-4, 0, 0), "ra": lo, "la": lo}),
        (24, "io", {"hip": (-0.9, 0, 0), "T": (-3, 0, -2), "H": (-8, 0, -2), "ra": up, "la": up}),
        (36, "io", {"hip": (0, 0, -1.4), "T": (-1, 0, 0), "H": (-4, 0, 0), "ra": lo, "la": lo}),
    ], lag={"H": 2, "ra": 1, "la": 1})

    # ---- Cut_CheerSmall, 1.0 s loop: two fist pumps, the second with a little hop ----
    cock = D(0.28, 0.72, 0.05)
    add("Cut_CheerSmall", 30, True, [
        (0, "in", {"hip": (0, 0, -0.4), "rf": (3.5, 0, 0), "lf": (-3.5, 0, 0), "T": (8, -10, 3), "H": (4, 6, 2), "ra": cock, "la": D(0.4, 0.2, -0.85)}),
        (2, "back2", {"T": (11, -14, 4), "ra": D(0.3, 0.8, -0.15)}),
        (6, "out", {"hip": (0, 0, 1.2), "T": (-7, 10, -4), "H": (-10, -4, -5), "ra": D(0.5, 0.1, 0.86), "la": D(0.55, 0.05, -0.75)}),
        (11, "in", {"hip": (0, 0, 0), "T": (-2, 6, -1), "H": (-4, 0, -2), "ra": D(0.52, 0.22, 0.82)}),
        (15, "in", {"hip": (0, 0, -0.5), "T": (9, -12, 3), "H": (5, 6, 2), "ra": cock, "la": D(0.4, 0.2, -0.85)}),
        (17, "back2", {"T": (12, -15, 4), "ra": D(0.3, 0.8, -0.15)}),
        (21, "out", {"hip": (0, 0, 3.2), "T": (-10, 12, -5), "H": (-13, -5, -6), "ra": D(0.42, 0.06, 0.9), "la": D(0.65, 0.05, -0.6)}),
        (26, "in", {"hip": (0, 0, 0), "T": (0, 2, 0), "H": (-2, 2, 0), "ra": D(0.2, 0.35, 0.8)}),
    ], lag={"H": 1, "la": 1.5})

    # ---- Cut_CheerBig, 0.9 s loop: crouch, launch, a star at the top, a heavy landing that loads the next jump ----
    wide_r, wide_l = (6.5, 0, 0), (-6.5, 0, 0)
    add("Cut_CheerBig", 27, True, [
        (0, "in", {"hip": (0, 0, -0.3), "T": (20, 0, 0), "H": (-14, 0, 0), "ra": D(0.4, -0.5, -0.75), "la": D(0.4, -0.5, -0.75), "rf": wide_r, "lf": wide_l, "yaw": 0}),
        (3, "snap", {"hip": (0, 0, -0.6), "T": (26, 0, 0), "H": (-18, 0, 0), "ra": D(0.45, -0.7, -0.5), "la": D(0.45, -0.7, -0.5)}),
        (6, "out", {"hip": (0, 0, 7), "T": (-8, 0, 0), "H": (-12, 0, 0), "ra": D(0.45, 0.35, 0.82), "la": D(0.45, 0.35, 0.82), "rf": (3, -1, 0), "lf": (-3, -1, 0), "yaw": 6}),
        (11, "in", {"hip": (0, 0, 11), "T": (-15, 3, 0), "H": (-16, 0, 0), "ra": D(0.68, 0.02, 0.75), "la": D(0.68, 0.02, 0.75), "rf": (7, -5, 0), "lf": (-7, -5, 0), "yaw": 10}),
        (16, "in3", {"hip": (0, 0, 7), "T": (-6, 0, 0), "ra": D(0.7, 0.1, 0.65), "la": D(0.7, 0.1, 0.65), "rf": (5, 1, 0), "lf": (-5, 1, 0), "yaw": 4}),
        (18, "snap", {"hip": (0, 0, -0.4), "T": (24, 0, 0), "H": (6, 0, 0), "ra": D(0.75, 0.25, -0.5), "la": D(0.75, 0.25, -0.5), "rf": wide_r, "lf": wide_l, "yaw": 0}),
        (22, "io", {"hip": (0, 0, 0), "T": (15, 0, 0), "H": (-6, 0, 0), "ra": D(0.5, -0.1, -0.85), "la": D(0.5, -0.1, -0.85)}),
    ], lag={"H": 1, "ra": 1, "la": 1})

    # ---- Cut_Shrug, 1.1 s: a little dip, up and out with the palms, head tilted, a soft sigh back down ----
    add("Cut_Shrug", 33, False, [
        (0, "in", {"hip": (0, 0, 0), "T": (0, 0, 0), "H": (0, 0, 0), "ra": D(0.05, 0.03, -1), "la": D(0.05, 0.03, -1)}),
        (4, "back2", {"hip": (0, 0, -0.5), "T": (5, 0, 0), "H": (7, 0, 0), "ra": D(0.02, 0.1, -1), "la": D(0.02, 0.1, -1)}),
        (10, "out", {"hip": (1.5, 0, 0.6), "T": (-5, 3, -5), "H": (-5, -8, 13), "ra": D(0.75, 0.42, -0.5), "la": D(0.78, 0.42, -0.47)}),
        (17, "io", {"T": (-4, 2, -6), "H": (-2, -10, 15), "ra": D(0.8, 0.42, -0.42), "la": D(0.82, 0.42, -0.4)}),
        (21, "in", {"hip": (1.2, 0, 0.2), "H": (1, 6, 7)}),
        (25, "out", {"hip": (0.3, 0, -0.4), "T": (4, 0, 0), "H": (6, 2, 0), "ra": D(0.0, 0.0, -1), "la": D(0.0, 0.0, -1)}),
        (29, "io", {"hip": (0, 0, 0.1), "T": (-1, 0, 0), "H": (-2, 0, 0), "ra": D(0.07, 0.05, -1), "la": D(0.07, 0.05, -1)}),
        (33, "lin", {"hip": (0, 0, 0), "T": (0, 0, 0), "H": (0, 0, 0), "ra": D(0.04, 0.02, -1), "la": D(0.04, 0.02, -1)}),
    ], lag={"H": 1.5, "ra": 1, "la": 1.5})

    # ---- Class_Brawler, 1.4 s loop: boxer's guard, jab-jab, a big cross from the hips, a slip, back on guard ----
    guard_r, guard_l = D(-0.02, 0.72, 0.6), D(0.08, 0.86, 0.42)
    add("Class_Brawler", 42, True, [
        (0, "io", {"hip": (0, 0, 0), "yaw": -24, "rf": (5, -5, 0), "lf": (-4, 5, 0), "T": (12, -6, 0), "H": (-6, 22, 0), "ra": guard_r, "la": guard_l}),
        (4, "in", {"hip": (0.5, -1, -0.3), "T": (9, -10, 0), "la": D(0.32, 0.65, 0.5)}),
        (6, "snap", {"hip": (0, 2, 0), "T": (15, -22, 0), "H": (-4, 30, 0), "la": D(0.02, 1, 0.14)}),
        (10, "out", {"hip": (0, 0, 0), "T": (12, -8, 0), "H": (-6, 22, 0), "la": guard_l}),
        (12, "snap", {"hip": (0, 2.4, 0), "T": (16, -24, 0), "H": (-4, 32, 0), "la": D(0, 1, 0.16)}),
        (16, "out", {"hip": (0.5, -0.5, 0), "T": (10, -14, 0), "H": (-6, 24, 0), "la": D(0.32, 0.72, 0.42)}),
        (19, "back", {"hip": (1, -1.5, -0.3), "T": (8, -22, 2), "ra": D(0.34, 0.5, 0.6)}),
        (23, "out", {"hip": (-1, 3.5, 0), "yaw": -12, "T": (18, 26, -4), "H": (-2, -4, -2), "ra": D(0.0, 1, 0.12), "la": D(0.34, 0.55, 0.55)}),
        (28, "io", {"hip": (0, 0.5, 0), "yaw": -20, "T": (14, 2, 0), "H": (-6, 14, 0), "ra": guard_r, "la": guard_l}),
        (33, "io", {"hip": (-2.5, 0, 0), "T": (18, -6, -9), "H": (-10, 20, 6)}),
        (38, "io", {"hip": (0.8, -0.3, 0), "T": (10, -6, 3), "H": (-5, 22, -2)}),
    ], lag={"H": 1, "ra": 0.5})

    # ---- Class_Builder, 1.6 s loop: a block held up high on tiptoe, set on the stack, a pleased nod, bends for the next ----
    high = D(0.1, 0.62, 0.78)
    add("Class_Builder", 48, True, [
        (0, "in", {"hip": (0, 0, 0.5), "yaw": -18, "rf": (4.5, -2, 0), "lf": (-4.5, 2, 0), "T": (-4, 0, 0), "H": (-14, 8, 0), "ra": high, "la": high}),
        (3, "snap", {"hip": (0, 0, 0.9), "T": (-6, 0, 0), "ra": D(0.1, 0.52, 0.86), "la": D(0.1, 0.52, 0.86)}),
        (6, "out", {"hip": (0, 1.5, -0.2), "T": (6, 0, 0), "H": (-6, 6, 0), "ra": D(0.1, 0.84, 0.48), "la": D(0.1, 0.84, 0.48)}),
        (10, "io", {"hip": (0, 0.5, 0), "T": (-3, 4, 2), "H": (-8, 10, 8), "ra": D(0.32, 0.35, -0.6), "la": D(0.28, 0.4, -0.6)}),
        (14, "io", {"H": (4, 12, 2)}),
        (18, "io", {"H": (-6, 14, -2)}),
        (25, "in", {"hip": (1, -2, 0), "yaw": -42, "T": (44, -6, 4), "H": (2, -6, 0), "ra": D(0.18, 0.5, -0.85), "la": D(0.1, 0.5, -0.85)}),
        (28, "out", {"hip": (1, -2.5, -0.3), "T": (48, -6, 4), "ra": D(0.02, 0.62, -0.8), "la": D(0.02, 0.62, -0.8)}),
        (36, "io", {"hip": (0, -0.5, 0), "yaw": -22, "T": (10, 0, 0), "H": (6, 8, 0), "ra": D(0.08, 0.95, 0.1), "la": D(0.08, 0.95, 0.1)}),
        (42, "io", {"hip": (0, 0, 0.2), "T": (0, 0, 0), "H": (-8, 8, 0), "ra": D(0.1, 0.75, 0.62), "la": D(0.1, 0.75, 0.62)}),
    ], lag={"H": 1, "ra": 1, "la": 1.5})

    # ---- Class_Miner, 1.4 s loop: pick arm cocked high and back, a heavy overhand strike that jars the whole body, a lighter one, heave back up ----
    cock_r, aim_l = D(0.62, -0.3, 0.72), D(0.62, 0.6, -0.5)
    add("Class_Miner", 42, True, [
        (0, "in", {"hip": (0, -1.5, 0), "yaw": -20, "rf": (5.5, -4, 0), "lf": (-4.5, 5, 0), "T": (-10, -18, 6), "H": (8, 22, 0), "ra": cock_r, "la": aim_l}),
        (3, "in3", {"hip": (0, -2.2, 0.2), "T": (-15, -24, 7), "H": (9, 24, 0), "ra": D(0.55, -0.5, 0.68), "la": D(0.66, 0.62, -0.42)}),
        (6, "spring", {"hip": (0, 2.5, -0.7), "T": (40, 14, -3), "H": (12, 4, 0), "ra": D(-0.05, 0.85, -0.5), "la": D(0.42, -0.35, -0.82)}),
        (13, "io", {"hip": (0, 1.2, 0), "T": (24, 6, -2), "H": (6, 8, 0), "ra": D(0.08, 0.95, 0.2), "la": D(0.38, 0.2, -0.88)}),
        (16, "in3", {"hip": (0, 0.5, 0.1), "T": (8, -8, 2), "H": (6, 14, 0), "ra": D(0.42, 0.35, 0.84), "la": D(0.38, 0.6, -0.65)}),
        (19, "spring", {"hip": (0, 2.2, -0.5), "T": (36, 12, -2), "H": (11, 4, 0), "ra": D(-0.02, 0.88, -0.45), "la": D(0.42, -0.25, -0.86)}),
        (26, "in", {"hip": (0, 0.8, 0), "T": (20, 2, -1), "H": (4, 10, 0), "ra": D(0.12, 0.95, 0.05), "la": D(0.38, 0.3, -0.85)}),
        (34, "out", {"hip": (0, -1, 0.3), "T": (-4, -14, 4), "H": (6, 18, 0), "ra": D(0.56, -0.1, 0.82), "la": D(0.55, 0.65, -0.5)}),
    ], lag={"H": 1, "ra": 0.5, "la": 1})

    # ---- Class_Scout, 1.2 s loop: three strides of a hard run on the spot, scanning the horizon left and right ----
    n_scout = 36
    keys = []
    for f in range(0, n_scout):
        ph = 2 * math.pi * f / 12
        s = -math.cos(ph)  # frame 0 is the biggest split: left foot and right arm forward
        keys.append((f, "lin", {
            "hip": (0, 0, 1.2 + 1.8 * abs(s) ** 2),
            "rf": (2.6, 7.5 * s, 1.2 * max(0.0, s) + 4.5 * max(0.0, -s) + 2.0 * max(0.0, math.sin(ph))),
            "lf": (-2.6, -7.5 * s, 1.2 * max(0.0, -s) + 4.5 * max(0.0, s) + 2.0 * max(0.0, -math.sin(ph))),
            "T": (17, -12 * s, 2.5 * s),
            "ra": D(0.2, -0.78 * s, -0.62 + 0.42 * max(0.0, -s)),
            "la": D(0.2, 0.78 * s, -0.62 + 0.42 * max(0.0, s)),
        }))
    keys += [
        (0, "io", {"yaw": -36, "H": (-10, 30, 0)}),
        (9, "out", {"H": (-10, 30, 0)}),
        (13, "io", {"H": (-8, 62, 3)}),
        (20, "out", {"H": (-8, 62, 3)}),
        (25, "io", {"H": (-8, 4, -3)}),
        (31, "out", {"H": (-8, 4, -3)}),
    ]
    add("Class_Scout", n_scout, True, keys, lag={"H": 1})

    # ---- Class_Knight, 1.6 s loop: guard, shield forward and sword drawn back, gathers, a lunging thrust, recovers ----
    g_r, g_l = D(0.6, -0.25, 0.55), D(-0.12, 0.85, 0.28)
    add("Class_Knight", 48, True, [
        (0, "io", {"hip": (0, 0, 0), "yaw": -24, "rf": (6, -5, 0), "lf": (-5, 5.5, 0), "T": (8, -10, 0), "H": (-6, 24, 0), "ra": g_r, "la": g_l}),
        (7, "io", {"hip": (0, -0.4, -0.2), "T": (9, -8, 1), "ra": D(0.62, -0.22, 0.6), "la": D(-0.1, 0.84, 0.32)}),
        (13, "in", {"hip": (0.5, -2.5, 0), "T": (0, -26, 4), "H": (-2, 32, 0), "ra": D(0.55, -0.72, 0.3), "la": D(-0.08, 0.82, 0.38)}),
        (16, "snap", {"hip": (0, 5, 0), "yaw": -18, "T": (18, 26, -4), "H": (-8, 2, 0), "ra": D(-0.02, 1, 0.12), "la": D(0.55, 0.1, -0.4)}),
        (14, "lin", {"lf": (-5, 5.5, 0)}),
        (16, "lin", {"lf": (-5, 10, 0)}),
        (23, "io", {"hip": (0, 4.2, 0), "T": (15, 22, -3), "H": (-6, 4, 0), "ra": D(0.02, 0.97, 0.18), "la": D(0.58, 0.15, -0.35)}),
        (29, "in", {"lf": (-5, 10, 0)}),
        (33, "out", {"lf": (-5, 5.5, 0)}),
        (31, "io", {"hip": (0, 0.5, 0), "yaw": -24, "T": (6, -8, 0), "H": (-6, 22, 0), "ra": D(0.6, -0.1, 0.4), "la": D(-0.05, 0.8, 0.25)}),
        (38, "back", {"hip": (0, 0, 0), "T": (8, -10, 0), "H": (-6, 24, 0), "ra": g_r, "la": g_l}),
    ], lag={"H": 1, "ra": 0.5, "la": 1})

    # ---- Class_Forager, 1.6 s loop: axe arm cocked back at shoulder height, sweeps across at a trunk, twice, stands, wipes his brow ----
    back_r, point_l = D(0.92, -0.25, 0.28), D(0.8, 0.55, -0.2)
    swing_r, swing_l = D(-0.5, 0.85, 0.0), D(0.85, -0.3, -0.35)
    add("Class_Forager", 48, True, [
        (0, "in", {"hip": (1.2, 0, 0), "yaw": -10, "rf": (5.5, -2, 0), "lf": (-5.5, 3, 0), "T": (-2, -24, 6), "H": (2, 26, -3), "ra": back_r, "la": point_l}),
        (2, "in3", {"hip": (1.8, 0, 0.1), "T": (-3, -32, 7), "ra": D(0.84, -0.5, 0.3)}),
        (5, "spring", {"hip": (-1.8, 1.5, -0.4), "T": (16, 34, -5), "H": (8, -16, 0), "ra": swing_r, "la": swing_l}),
        (11, "io", {"hip": (-0.6, 0.8, 0), "T": (8, 14, -3), "H": (4, 2, 0), "ra": D(-0.1, 0.95, 0.1), "la": D(0.7, 0.2, -0.6)}),
        (16, "in3", {"hip": (1.2, 0, 0), "T": (-2, -24, 6), "H": (2, 26, -3), "ra": D(0.88, -0.3, 0.28), "la": D(0.78, 0.55, -0.2)}),
        (19, "spring", {"hip": (-1.6, 1.4, -0.3), "T": (15, 30, -4), "H": (8, -14, 0), "ra": swing_r, "la": swing_l}),
        (26, "io", {"hip": (0, 0, 0), "T": (-5, 2, 0), "H": (-8, 4, 0), "ra": D(0.25, 0.2, -0.95), "la": D(0.25, 0.3, -0.9)}),
        (31, "out", {"T": (-6, -4, 2), "H": (-4, 8, 6), "la": D(-0.35, 0.62, 0.72)}),
        (35, "io", {"H": (-4, -8, 2), "la": D(0.2, 0.62, 0.76)}),
        (38, "in", {"T": (-2, -6, 3), "H": (0, 8, 2), "la": D(0.3, 0.35, -0.8)}),
    ], lag={"H": 1, "ra": 0.5, "la": 1})

    # ---- Class_Medic, 1.8 s loop: down at a wound, hands circling as they wrap a bandage, two pats, looks up and nods ----
    n_med = 54
    keys = [
        (0, "io", {"hip": (0, -1, 0), "yaw": -14, "rf": (6, -3, 0), "lf": (-6, 3, 0), "T": (30, 0, 0), "H": (-24, 6, 0)}),
        (7, "io", {"T": (38, 0, 0), "H": (2, 4, 0)}),
        (26, "io", {"T": (36, 3, 2), "H": (2, 6, 0)}),
        (34, "io", {"T": (38, 0, 0), "H": (6, 2, 0)}),
        (38, "out", {"H": (9, 2, 0), "T": (39, 0, 0)}),
        (42, "io", {"H": (6, 2, 0), "T": (36, 0, 0)}),
        (48, "back", {"H": (-26, 6, 5), "T": (24, 0, 3), "hip": (0, -1.5, 0)}),
    ]
    centre = (0.04, 0.78, -0.58)
    for f in range(0, 27):
        a = 2 * math.pi * f / 13
        keys.append((f, "lin", {
            "ra": D(centre[0] + 0.3 * math.cos(a), centre[1], centre[2] + 0.3 * math.sin(a)),
            "la": D(centre[0] + 0.1 - 0.3 * math.cos(a), centre[1], centre[2] - 0.3 * math.sin(a)),
        }))
    last_ra = D(centre[0] + 0.3, centre[1], centre[2])
    last_la = D(centre[0] + 0.1 - 0.3, centre[1], centre[2])
    keys += [
        (32, "in", {"ra": D(0.08, 0.72, -0.5), "la": D(0.22, 0.72, -0.72)}),
        (34, "snap", {"ra": D(0.08, 0.72, -0.72)}),
        (37, "in", {"ra": D(0.08, 0.72, -0.5)}),
        (39, "snap", {"ra": D(0.08, 0.72, -0.72)}),
        (46, "io", {"ra": D(0.3, 0.55, -0.68), "la": D(0.3, 0.5, -0.72)}),
    ]
    add("Class_Medic", n_med, True, keys, lag={"H": 1.5})

    # ---- Class_Tank, 1.8 s loop: huge stance, lifts a foot and stomps so the whole body drops, then thumps his chest twice ----
    wide_rt, wide_lt = (8, 0, 0), (-8, 0, 0)
    arms_r, arms_l = D(0.8, 0.28, -0.5), D(0.8, 0.28, -0.5)
    add("Class_Tank", 54, True, [
        (0, "io", {"hip": (0, 0, 0), "rf": wide_rt, "lf": wide_lt, "T": (10, 0, 0), "H": (8, 0, 0), "ra": arms_r, "la": arms_l}),
        (3, "lin", {"rf": wide_rt}),
        (7, "out", {"hip": (-3.5, 0, 0), "T": (-5, -6, -10), "H": (-4, -8, 4), "ra": D(0.85, 0.25, -0.2), "la": D(0.9, 0.2, -0.05)}),
        (8, "in3", {"rf": (8, 2, 7.5)}),
        (12, "spring", {"hip": (0, 0, -1.1), "T": (24, 0, 3), "H": (14, 0, -3), "ra": D(0.7, 0.45, -0.75), "la": D(0.72, 0.45, -0.72), "rf": wide_rt}),
        (20, "io", {"hip": (0, 0, 0), "T": (8, 0, 0), "H": (4, 0, 0), "ra": D(0.8, 0.3, -0.55), "la": D(0.8, 0.3, -0.55)}),
        (25, "in", {"T": (-10, 0, 0), "H": (-10, 0, 0), "ra": D(0.92, -0.25, 0.25), "la": D(0.92, -0.25, 0.25)}),
        (28, "snap", {"T": (-16, 6, 0), "H": (-14, 0, 0), "ra": D(-0.45, 0.9, 0.2)}),
        (33, "in", {"T": (-13, -2, 0), "ra": D(0.9, -0.15, 0.2)}),
        (35, "snap", {"T": (-18, -8, 0), "H": (-17, 0, 0), "la": D(-0.45, 0.9, 0.2)}),
        (40, "out", {"T": (-14, 0, 0), "H": (-16, 0, 0), "la": D(0.9, -0.1, 0.2)}),
        (46, "io", {"hip": (0, 0, 0.3), "T": (0, 0, 0), "H": (0, 0, 0), "ra": D(0.8, 0.2, -0.3), "la": D(0.8, 0.2, -0.3)}),
    ], lag={"H": 1.5, "ra": 0.5, "la": 0.5})
    return made


def main():
    rig = build_rig()
    made = []
    for name, keys, frames, loop in clips():
        make_action(rig, name, frames, keys, loop)
        made.append(name)
    for name, keys, frames, loop in voxel3d_clips(rig):
        make_action(rig, name, frames, keys, loop, interp="LINEAR")
        made.append(name)
    # Slice 3: the pack. vw_joints names the joints a clip owns, so an upper-body clip leaves the legs out of the data.
    sys.dont_write_bytecode = True
    spec = importlib.util.spec_from_file_location("pack_clips", os.path.join(OUT_DIR, "..", "..", "tools", "anim", "pack_clips.py"))
    pack = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(pack)
    for name, keys, frames, loop, joints in pack.pack_clips(lambda k, n, l, lag: bake_pose_clip(rig, k, n, l, lag)):
        act = make_action(rig, name, frames, keys, loop, interp="LINEAR")
        act["vw_joints"] = ",".join(joints)
        made.append(name)
    rig.animation_data.action = bpy.data.actions["VW_Walk"]
    bpy.context.scene.frame_start, bpy.context.scene.frame_end = 0, 20
    os.makedirs(OUT_DIR, exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=BLEND)
    return made


# ─── VW_ANIM_CARD=1: the card clips (architecture-gear.md REVISION 2 section 3, Build Order step 2) ──────────────
#
# A class whose card needs its own pose names a clip in MetaConfig CardClips. Those clips live in their own small
# module (ReplicatedStorage.Shared.AnimationDataCard), so the large AnimationData, clips.json and vw_anim.blend never
# change:
#   VW_ANIM_CARD=1 blender --factory-startup --background --python tools/anim/author_clips.py --python tools/anim/export_clips.py
#   node tools/anim/clips_to_luau.mjs --module AnimationDataCard art/anim/card-clips.json > art/anim/AnimationDataCard.luau
#   T-Interactive/pipeline/vendor/stylua.exe --config-path T-Interactive/games/voxelwars/stylua.toml art/anim/AnimationDataCard.luau
# This mode builds the rig in memory, bakes only the card clips (plus a rebake of each base clip, which export_clips.py
# compares with clips.json) and never saves a .blend. Everything above main() is unchanged, so make_gear.py and
# make_atlas.py, which run that part for their in-memory bake, bake exactly what they baked before.

# Class_Knight_Card: Class_Knight with only the five left-arm keys changed, to a low shield guard (R2 section 3; the
# values make_gear.py's CARD_LA and make_atlas.py VW_ATLAS_GEAR=1 baked for the approved Gate G knight-card-strip).
# Frames 16 and 23 (the lunge), every other track and the lag stay as they are.
CARD_CLIPS = {
    "Class_Knight_Card": ("Class_Knight", {
        0: (0.22, 0.42, -0.88),
        7: (0.20, 0.50, -0.84),
        13: (0.18, 0.55, -0.82),
        31: (0.20, 0.48, -0.85),
        38: (0.22, 0.42, -0.88),
    }),
}


def class_tables():
    """voxel3d_clips' key tables, captured instead of baked (the same trick make_gear.py uses)."""
    global bake_pose_clip
    real = bake_pose_clip
    bake_pose_clip = lambda rig, keys, frames, loop, lag=None: (keys, frames, loop, lag)  # noqa: E731
    try:
        made = voxel3d_clips(None)
    finally:
        bake_pose_clip = real
    return {name: tbl for name, tbl, _f, _l in made}


def card_table(tables, base, la_keys):
    """The base clip's keys with only the named la keys replaced; stops unless exactly those keys changed."""
    keys, frames, loop, lag = tables[base]
    out, changed = [], []
    for fr, ease, pose in keys:
        if "la" in pose and fr in la_keys:
            pose = dict(pose)
            changed.append({"frame": fr, "from": list(pose["la"][1:]), "to": list(la_keys[fr])})
            pose["la"] = D(*la_keys[fr])
        out.append((fr, ease, pose))
    if sorted(c["frame"] for c in changed) != sorted(la_keys):
        raise RuntimeError("%s: changed la keys at %s, expected %s" % (base, [c["frame"] for c in changed], sorted(la_keys)))
    return (out, frames, loop, lag), changed


def card_main():
    if bpy.data.filepath:
        raise RuntimeError("VW_ANIM_CARD: a .blend is open (%s); this mode only runs on --factory-startup" % bpy.data.filepath)
    rig = build_rig()
    tables = class_tables()
    made = []
    for name, (base, la_keys) in CARD_CLIPS.items():
        (keys, frames, loop, lag), changed = card_table(tables, base, la_keys)
        act = make_action(rig, name, frames, bake_pose_clip(rig, keys, frames, loop, lag), loop, interp="LINEAR")
        act["vw_card"] = base
        act["vw_card_changed"] = repr(changed)
        made.append(name)
        k2, f2, l2, g2 = tables[base]
        proof = make_action(rig, base + "__rebake", f2, bake_pose_clip(rig, k2, f2, l2, g2), l2, interp="LINEAR")
        proof["vw_card_proof"] = base
    rig.animation_data.action = None
    return made


made = card_main() if os.environ.get("VW_ANIM_CARD") else main()
