"""Frame strips of the slice 3 pack, for reading the clips without opening Blender. Run after author_clips.py:
  "C:\\Program Files\\Blender Foundation\\Blender 5.1\\blender.exe" --factory-startup --background --python tools/anim/render_pack_strips.py

Output, in art/anim/: strip-combat.png, strip-actions.png, strip-wins.png, strip-keepers.png, and for the polish round strip-polish-swing.png (Swing_1, Swing_3 and Swing_Single from the front, his right side
and behind), strip-polish-moves.png (the five new movement clips from the front and side, and under the Hold layer) and strip-polish-keepers.png (front and side, hammer at pack_clips.hammer_c0()). The swings show each clip from the front and from behind, which is the
third-person view, straight on and from both sides. The swings hold the real voxel Item_IronSword at Config.Inventory.HeldGripsVoxel and Theme.Voxel3D.HeldScale, as InventoryService welds it.
The mine and eat props are stand-ins bound to the arm at the saved grips. The keeper props are the real batch 6 meshes at their real grips
(make_voxels.PROPS), and the counter is Maple's and Bram's as measured. VW_PACK_ONLY=combat,wins renders just those.
"""
import importlib.util
import math
import os
import re
import sys

import bpy
from mathutils import Euler, Matrix, Vector

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("render_strips", os.path.join(HERE, "render_strips.py"))
rs = importlib.util.module_from_spec(spec)
spec.loader.exec_module(rs)

FPS = 30
OUT = os.path.join(rs.GAME, "art", "anim")
FIST = Vector((-6, -1.33, 12))
BLADE = Vector((0, -0.7071, 0.7071))
ACROSS = Vector((0, 0.7071, 0.7071))
HIT = {"Swing_1": 4, "Swing_2": 4, "Swing_3": 5, "Swing_Heavy": 6, "Swing_Single": 5, "Mine_New": 4, "Place_Right": 2, "Place_Left": 2}
OLD_HAMMER_C0 = (-0.6144, -1.2739, 0, -0.5736, -0.8192, 0, 0.8192, -0.5736, 0, 0, 0, 1)  # the grip the mesh is filed with; the new one is pack_clips.hammer_c0()
spec = importlib.util.spec_from_file_location("pack_clips", os.path.join(HERE, "pack_clips.py"))
pack = importlib.util.module_from_spec(spec)
spec.loader.exec_module(pack)


def c0_matrix(c):
    """A CFrame's 12 numbers as a matrix, in studs on Roblox axes."""
    return Matrix(((c[3], c[4], c[5], c[0]), (c[6], c[7], c[8], c[1]), (c[9], c[10], c[11], c[2]), (0, 0, 0, 1)))


def action_curves(act):
    out = []
    for layer in act.layers:
        for strip in layer.strips:
            for bag in strip.channelbags:
                out.extend(bag.fcurves)
    return out


def under_hold(clip, hold, weight=0.6):
    """A copy of a clip with the Right Shoulder as AnimationPlayer's compose leaves it under a Hold clip while he moves: Base lerped toward Hold by HoldWeightMoving. Both are bone-local rotations, and
    a lerp of two rotations is the same in any frame."""
    src = bpy.data.actions["VW_" + clip]
    act = src.copy()
    act.name = f"VW_{clip}_{hold}"
    held = {}
    for fc in action_curves(bpy.data.actions["VW_" + hold]):
        if fc.data_path == 'pose.bones["RightArm"].rotation_euler':
            held[fc.array_index] = fc.evaluate(0)
    q_hold = Euler((held[0], held[1], held[2]), "XYZ").to_quaternion()
    curves = {fc.array_index: fc for fc in action_curves(act) if fc.data_path == 'pose.bones["RightArm"].rotation_euler'}
    prev = None
    for i in range(len(curves[0].keyframe_points)):
        e = Euler(tuple(curves[k].keyframe_points[i].co[1] for k in range(3)), "XYZ")
        mixed = e.to_quaternion().slerp(q_hold, weight)
        e2 = mixed.to_euler("XYZ", prev) if prev else mixed.to_euler("XYZ")
        prev = e2
        for k in range(3):
            curves[k].keyframe_points[i].co[1] = e2[k]
    return act.name[3:]


def bar(name, a, b, w, col, rig):
    """A box between two points in rest px on the right arm, for a stand-in prop."""
    a, b = Vector(a), Vector(b)
    axis = (b - a).normalized()
    u = axis.cross(Vector((1, 0, 0)))
    if u.length < 0.1:
        u = axis.cross(Vector((0, 1, 0)))
    u = u.normalized() * w / 2
    v = axis.cross(u).normalized() * w / 2
    verts = [p + du + dv for p in (a, b) for du in (u, -u) for dv in (v, -v)]
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(c / 16 for c in p) for p in verts], [], [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)])
    me.update()
    me.materials.append(rs.flat_material(name, col))
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    ob.parent = rig
    ob.vertex_groups.new(name="RightArm").add(list(range(8)), 1.0, "REPLACE")
    ob.modifiers.new("Armature", "ARMATURE").object = rig
    ob.hide_render = True
    return ob


def make_props(rig):
    steel, dark, wood = (0.35, 0.75, 1.0, 1), (0.1, 0.1, 0.14, 1), (0.42, 0.26, 0.12, 1)  # the steel is loud so the blade reads against skin
    head = FIST + BLADE * 12
    return {
        "sword": [
            bar("SwordBlade", FIST + BLADE * 2, FIST + BLADE * 14, 1.2, steel, rig),
            bar("SwordHilt", FIST - BLADE * 1.6, FIST + BLADE * 2, 0.9, dark, rig),
            bar("SwordGuard", FIST + BLADE * 2 - ACROSS * 2.2, FIST + BLADE * 2 + ACROSS * 2.2, 0.9, dark, rig),
        ],
        "pick": [
            bar("PickHandle", FIST - BLADE * 1.6, FIST + BLADE * 12, 0.9, wood, rig),
            bar("PickHead", head - ACROSS * 5, head + ACROSS * 5, 1.2, steel, rig),
        ],
        "bow": [bar("BowStave", FIST + Vector((0, 8, 0)), FIST + Vector((0, -8, 0)), 0.9, wood, rig)],
        "block": [bar("HeldBlock", FIST, FIST + Vector((0, -4, 0)), 4, (0.5, 0.6, 0.3, 1), rig)],
        "steak": [bar("Steak", FIST, FIST + Vector((0, -3.5, 0)), 3.2, (0.55, 0.22, 0.14, 1), rig)],
        "apple": [bar("Apple", FIST, FIST + Vector((0, -3, 0)), 3, (0.95, 0.72, 0.15, 1), rig)],
    }


def row_times(frames, n):
    return [round(frames * i / (n - 1)) for i in range(n)]


def main():
    only = [k for k in os.environ.get("VW_PACK_ONLY", "").split(",") if k]
    bpy.ops.wm.open_mainfile(filepath=rs.BLEND)
    scene = bpy.context.scene
    rig = bpy.data.objects["VW_MC_Rig"]
    for name in ("Ground", "PreviewCam", "CamTarget", "Sun"):
        if name in bpy.data.objects:
            bpy.data.objects.remove(bpy.data.objects[name])
    rs.add_face(rig)
    props = make_props(rig)
    rs.box_mesh("Floor", (-60, 60), (-60, 60), (-0.05, 0), rs.flat_material("Floor", (0.26, 0.27, 0.3, 1)))
    # The character faces +Y in this scene. The counter as Maple's and Bram's are: near edge 2.3 studs ahead of his feet, far edge 5.7, top 3.2.
    counter = rs.box_mesh("Counter", (-9, 9), (2.3, 5.7), (0, 3.2), rs.flat_material("Counter", (0.45, 0.3, 0.17, 1)))

    # The real keeper props, each placed from the grip the scripter gets: authored voxels to the rig's px, on the arm as it is posed in this frame.
    vox = rs.vox
    models, _, _ = vox.build_models()
    pal = vox.Palette(models)
    prop_mat = vox.render_material(os.path.join(vox.OUT, "voxel_palette.png"))
    real = {}
    for key in vox.PROPS:
        vox.build_mesh(models[key], pal, prop_mat, scene)
        real[key] = models[key].obj
        real[key].hide_render = True
    # A second coin for the left hand, on Keeper_Polish.
    left_coin = real["Prop_Coin"].copy()
    scene.collection.objects.link(left_coin)
    left_coin.hide_render = True

    def place_real(ob, grip, bone, regrip=None):
        pb = rig.pose.bones[bone]
        to_px = Matrix.Diagonal((1 / 16, 1 / 16, 1 / 16, 1)) @ Matrix.Diagonal((-1, -1, 1, 1)) @ Matrix.Diagonal((1 / vox.RIG, 1 / vox.RIG, 1 / vox.RIG, 1))
        turn = Matrix.Rotation(math.radians(grip.get("ry", 0)), 4, "Y") @ Matrix.Rotation(math.radians(grip["rx"]), 4, "X")
        rest = Matrix.Translation(Vector(grip["at"]) / 16) @ turn @ to_px
        if regrip:
            rest = studs_to_rig @ c0_matrix(regrip) @ c0_matrix(OLD_HAMMER_C0).inverted() @ studs_to_rig.inverted() @ rest
        ob.matrix_world = rig.matrix_world @ pb.matrix @ pb.bone.matrix_local.inverted() @ rest
        ob.hide_render = False

    # The real voxel sword, placed exactly as InventoryService welds it: C0 = CFrame.new(0, -hand.Size.Y / 2, -HeldGripForward) * grip, C1 = the filed pivot, Size * HeldScale.
    config = open(os.path.join(rs.GAME, "src-mirror", "ReplicatedStorage", "Shared", "Config.luau"), encoding="utf-8").read()
    theme = open(os.path.join(rs.GAME, "src-mirror", "ReplicatedStorage", "Shared", "Theme.luau"), encoding="utf-8").read()
    row = re.search(r"HeldGripsVoxel = \{\s*Sword = CFrame\.Angles\(0, math\.rad\((-?\d+)\), 0\) \* CFrame\.new\((-?[\d.]+), (-?[\d.]+), (-?[\d.]+)\)", config)
    grip_yaw, grip_pos = float(row.group(1)), Vector(tuple(float(row.group(i)) for i in (2, 3, 4)))
    forward = float(re.search(r"HeldGripForward = ([\d.]+)", config).group(1))
    held_scale = float(re.search(r"HeldScale = \{\s*Default = ([\d.]+)", theme).group(1))
    print("SWORD GRIP", grip_yaw, tuple(grip_pos), "forward", forward, "scale", held_scale)
    vox.build_mesh(models["Item_IronSword"], pal, prop_mat, scene)
    sword = models["Item_IronSword"].obj
    sword.hide_render = True
    studs_to_rig = Matrix.Translation(Vector((-6, 0, 18)) / 16) @ Matrix.Diagonal((1 / 3, 1 / 3, 1 / 3, 1)) @ Matrix(((-1, 0, 0, 0), (0, 0, 1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
    weld = Matrix.Translation((0, -1.125, -forward)) @ Matrix.Rotation(math.radians(grip_yaw), 4, "Y") @ Matrix.Translation(grip_pos)
    export_to_filed = Matrix(((1, 0, 0, 0), (0, 0, 1, 0), (0, -1, 0, 0), (0, 0, 0, 1)))
    sword_rest = studs_to_rig @ weld @ Matrix.Diagonal((held_scale, held_scale, held_scale, 1)) @ export_to_filed

    def place_sword():
        pb = rig.pose.bones["RightArm"]
        sword.matrix_world = rig.matrix_world @ pb.matrix @ pb.bone.matrix_local.inverted() @ sword_rest
        sword.hide_render = False

    def cell(clip, frame, prop=None, yaw=0.0, ortho=10.0, up=3.4, with_counter=False, held=(), real_sword=False, cam_az=28.0):
        def setup():
            rs.place_rig(rig, False, yaw)
            for pb in rig.pose.bones:  # an old clip leaves bones unkeyed (Idle's legs); they must not keep the last cell's pose
                pb.rotation_euler = (0, 0, 0)
                pb.location = (0, 0, 0)
            rs.set_rig(rig, clip, frame)
            bpy.context.view_layer.update()
            sword.hide_render = True
            if real_sword:
                place_sword()
            for ob in list(real.values()) + [left_coin]:
                ob.hide_render = True
            for key, side in held:
                grip = dict(vox.PROPS[key][2])
                if side == "L":
                    grip["at"] = (6, grip["at"][1], grip["at"][2])
                place_real(left_coin if side == "L" else real[key], grip, "LeftArm" if side == "L" else "RightArm", pack.hammer_c0() if key == "Prop_Hammer" else None)
            for name, parts in props.items():
                for ob in parts:
                    ob.hide_render = name != prop
            counter.hide_render = not with_counter
            target = (0, 0, up)
            ob = rs.look_cam("StripCam", Vector(target) + Vector((math.sin(math.radians(cam_az)) * 30, 30 * math.cos(math.radians(cam_az)), 7)), target, ortho=ortho)
            q = ob.rotation_euler.to_quaternion()
            rs.lights(scene, q @ Vector((0, 0, 1)), q @ Vector((1, 0, 0)), q @ Vector((0, 1, 0)))
            return ob

        mark = " HIT" if HIT.get(clip) == frame else ""
        return {"setup": setup, "label": f"{clip} {frame / FPS:.2f}{mark}", "cap_dist": 2.0, "cap_up": -ortho * 0.45, "cap_size": ortho * 0.042}

    def row(clip, frames, cols=12, picks=None, **kw):
        return [cell(clip, f, **kw) for f in (picks or row_times(frames, cols))]

    # (clip, frames, prop) for one row each. Short clips show their real frames.
    groups = {}
    combat = []
    for clip in ("Swing_1", "Swing_2", "Swing_3"):
        picks = list(range(0, 12))
        combat.append(row(clip, 12, picks=picks, real_sword=True, ortho=8.0))
        combat.append(row(clip, 12, picks=picks, real_sword=True, yaw=180.0, ortho=8.0, cam_az=0.0))
        combat.append(row(clip, 12, picks=picks, real_sword=True, yaw=180.0, ortho=8.0))
        combat.append(row(clip, 12, picks=picks, real_sword=True, yaw=180.0, ortho=8.0, cam_az=-28.0))
    combat.append(row("Swing_Heavy", 12, picks=[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 13], ortho=8.0))
    combat.append(row("Swing_Heavy", 12, picks=[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 13], yaw=180.0, ortho=8.0))
    combat.append(row("Land_Soft", 8, picks=[0, 1, 2, 3, 4, 5, 6, 7, 8, 8, 8, 8], ortho=8.0))
    combat.append(row("Land_Hard", 18, ortho=8.0))
    combat.append(row("Stumble_Back", 18, picks=[0, 1, 2, 3, 5, 7, 9, 11, 12, 14, 16, 18], ortho=8.0))
    combat.append(row("Tumble_Air", 24, ortho=12.0))
    combat.append(row("Void_Flail", 18, picks=[0, 2, 3, 5, 6, 8, 9, 11, 12, 14, 15, 17]))
    groups["combat"] = ("strip-combat.png", combat, 12, 170, 180)

    actions = []
    actions.append(row("Mine_New", 12, picks=list(range(0, 12)), prop="pick", ortho=8.0))
    actions.append(row("Mine_New", 12, picks=list(range(0, 12)), prop="pick", yaw=180.0, ortho=8.0))
    actions.append(row("Place_Right", 4, picks=[0, 1, 2, 3, 4], cols=5, prop="block") + row("Place_Left", 4, picks=[0, 1, 2, 3, 4], cols=5, prop="block") + [cell("Place_Left", 4, prop="block"), cell("Place_Left", 4, prop="block")])
    actions.append(row("Eat_Steak", 24, picks=[0, 2, 4, 6, 8, 10, 13, 15, 17, 19, 21, 24], prop="steak"))
    actions.append(row("Eat_Apple", 24, picks=[0, 3, 5, 7, 8, 10, 12, 14, 16, 17, 20, 24], prop="apple"))
    actions.append(row("Bow_Draw_New", 76, picks=[0, 3, 6, 12, 22, 32, 42, 52, 62, 66, 70, 76], prop="bow"))
    actions.append(row("Bow_Release_New", 9, picks=[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 9, 9], prop="bow"))
    actions.append(row("Respawn_Pop", 15, picks=[0, 1, 2, 3, 4, 5, 6, 8, 9, 11, 13, 15]))
    groups["actions"] = ("strip-actions.png", actions, 12, 170, 180)

    wins = [
        row("Win_Dance1", 60, picks=[0, 3, 7, 10, 15, 18, 22, 30, 33, 37, 45, 52], ortho=11.0),
        row("Win_Dance2", 60, picks=[0, 3, 7, 10, 15, 18, 22, 30, 35, 40, 45, 50], ortho=11.0),
        row("Win_Dance3", 72, picks=[0, 8, 16, 20, 26, 32, 38, 41, 45, 49, 55, 62], ortho=11.0),
        row("Lose_Slump", 48, ortho=11.0),
        row("Kill_Flex", 24, picks=[0, 2, 3, 5, 7, 9, 12, 15, 17, 20, 22, 24], ortho=11.0),
        row("Idle_LookAround", 78, ortho=11.0),
        row("Idle_Stretch", 90, ortho=11.0),
        row("Idle_TapFoot", 72, picks=[0, 9, 12, 15, 17, 26, 29, 31, 40, 43, 62, 72], ortho=11.0),
        row("Idle_Scratch", 66, ortho=11.0),
        row("Portal_Dive", 27, picks=[0, 2, 4, 6, 8, 9, 11, 13, 15, 18, 21, 27], ortho=13.0, up=4.5),
    ]
    groups["wins"] = ("strip-wins.png", wins, 12, 170, 180)

    keepers = []
    hammer, rag, coin = ("Prop_Hammer", "R"), ("Prop_Rag", "R"), ("Prop_Coin", "R")
    for clip, frames, held in (
        ("Keeper_Wave", 36, ()),
        ("Keeper_Beckon", 36, ()),
        ("Keeper_Nod", 21, ()),
        ("Keeper_Shrug", 33, ()),
        ("Keeper_CountCoins", 90, (coin,)),
        ("Keeper_Polish", 90, (rag,)),
        ("Keeper_Polish", 90, (rag, ("Prop_Coin", "L"))),
        ("Keeper_Hammer", 72, (hammer,)),
        ("Keeper_Wave", 36, (hammer,)),
        ("Keeper_Beckon", 36, (hammer,)),
        ("Keeper_Beckon", 36, (coin,)),
        ("Keeper_Shrug", 33, (rag,)),
    ):
        keepers.append(row(clip, frames, with_counter=True, ortho=8.5, up=3.9, held=held))
    groups["keepers"] = ("strip-keepers.png", keepers, 12, 170, 180)

    # ---- The polish round. cam_az 0 looks at his face, 90 at his right side, 180 at his back ----
    def angles(clip, frames, picks, azs, **kw):
        return [[cell(clip, f, cam_az=az, **kw) for f in picks] for az in azs]

    swing = []
    swing_picks = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 12]
    for clip in ("Swing_1", "Swing_3", "Swing_Single"):
        swing += angles(clip, 12, swing_picks, (28.0, 90.0, 180.0), real_sword=True, ortho=8.0)
    groups["polish_swing"] = ("strip-polish-swing.png", swing, 12, 170, 180)

    move = []
    want = bool(not only or "polish_moves" in only)
    if want:
        sprint_sword = under_hold("Sprint", "HoldSword")
        crouch_sword = under_hold("Crouch_Walk", "HoldSword")
    else:
        sprint_sword = crouch_sword = None
    every = list(range(0, 12))
    move += angles("Sprint", 12, every, (28.0, 90.0), ortho=9.0)
    move += angles(sprint_sword or "Sprint", 12, every, (90.0,), ortho=9.0, real_sword=True)
    move += angles("Run", 14, row_times(14, 12), (90.0,), ortho=9.0)
    move += angles("Crouch_Walk", 16, row_times(16, 12), (28.0, 90.0), ortho=9.0)
    move += angles(crouch_sword or "Crouch_Walk", 16, row_times(16, 12), (90.0,), ortho=9.0, real_sword=True)
    move += angles("Crouch_Idle", 90, [0, 22, 45, 67, 90, 0, 22, 45, 67, 90, 0, 45], (28.0,), ortho=9.0)
    move.append([cell("Sneak", 0, ortho=9.0, cam_az=90.0), cell("Crouch_Idle", 0, ortho=9.0, cam_az=90.0), cell("Crouch_Walk", 0, ortho=9.0, cam_az=90.0), cell("Sneak", 0, ortho=9.0, cam_az=28.0), cell("Crouch_Idle", 0, ortho=9.0, cam_az=28.0), cell("Crouch_Walk", 0, ortho=9.0, cam_az=28.0)] + [cell("Idle", 0, ortho=9.0, cam_az=90.0)] * 6)
    move += angles("Jump_New", 9, [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 9, 9], (28.0, 90.0), ortho=10.0, up=4.0)
    move += angles("Fall_New", 24, row_times(24, 12), (28.0, 90.0), ortho=10.0, up=4.0)
    groups["polish_moves"] = ("strip-polish-moves.png", move, 12, 170, 180)

    pk = []
    kw = dict(with_counter=True, ortho=8.5, up=3.9)
    pk += angles("Keeper_Hammer", 72, [0, 4, 8, 12, 17, 20, 22, 23, 24, 25, 27, 33], (28.0, 90.0), held=(hammer,), **kw)
    pk += angles("Keeper_Hammer", 72, [36, 42, 46, 50, 54, 58, 62, 66, 69, 71, 72, 72], (28.0,), held=(hammer,), **kw)
    pk += angles("Keeper_Beckon", 36, row_times(36, 12), (28.0, 90.0), held=(hammer,), **kw)
    pk += angles("Keeper_Beckon", 36, row_times(36, 12), (28.0,), held=(coin,), **kw)
    pk += angles("Keeper_Beckon", 36, row_times(36, 12), (28.0,), held=(rag,), **kw)
    pk += angles("Keeper_Wave", 36, row_times(36, 12), (28.0, 90.0), held=(hammer,), **kw)
    pk += angles("Keeper_Wave", 36, row_times(36, 12), (28.0,), held=(coin,), **kw)
    groups["polish_keepers"] = ("strip-polish-keepers.png", pk, 12, 170, 180)

    for key, (fname, rows, cols, cw, ch) in groups.items():
        if only and key not in only:
            continue
        rs.render_rows(rows, os.path.join(OUT, fname), cols, cw, ch)


if __name__ == "__main__":
    main()
