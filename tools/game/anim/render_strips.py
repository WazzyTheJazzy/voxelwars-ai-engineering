"""VoxelWars clip strips: frames of the Cut_ and Class_ clips, for reading them without opening Blender.

Run after author_clips.py (it opens art/blender/vw_anim.blend):
  "C:\\Program Files\\Blender Foundation\\Blender 5.1\\blender.exe" --factory-startup --background --python tools/anim/render_strips.py

Output:
  art/anim/strip-cut.png     the cutscene clips. The first three rows stand in the vault's real staging beside the real chest,
                             playing its real clip at the same storyboard time, seen from the shot that plays then
  art/anim/strip-class.png   the class clips. Each row starts with the card's own camera on the held first frame

Also prints where the hands are during Cut_HoldAloft (Theme.Cutscene Item.HandsHeight needs it) and how close they stay to the lid in Cut_LidHeave.
"""
import importlib.util
import math
import os
import sys
import tempfile

import bpy
import numpy as np
from mathutils import Matrix, Vector

sys.dont_write_bytecode = True  # importing the sibling scripts must not leave a __pycache__ in the repo

HERE = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.normpath(os.path.join(HERE, "..", ".."))
BLEND = os.path.join(GAME, "art", "blender", "vw_anim.blend")
OUT_CUT = os.path.join(GAME, "art", "anim", "strip-cut.png")
OUT_CLASS = os.path.join(GAME, "art", "anim", "strip-class.png")
FPS = 30
STUDS = 3.0  # studs per Blender unit on the rig


def load_module(name, rel):
    spec = importlib.util.spec_from_file_location(name, os.path.join(GAME, rel))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


vox = load_module("make_voxels", os.path.join("tools", "models", "make_voxels.py"))
prop = load_module("export_prop_clips", os.path.join("tools", "anim", "export_prop_clips.py"))

# The vault, in Roblox studs (reports/v1/world-builder-vault.md).
ANCHOR_CHEST = (0.0, 0.6, 3.0)
ANCHOR_RIG = (6.5, 0.0, -0.8)
RIG_YAW = 45.0  # Roblox yaw of Anchor_Character: LookVector (-1, 0, -1)
CAMS = {
    "Wide": ((0, 7.5, -15.4), (0, 9.0, 3)),
    "Medium": ((2.4, 4.6, -8.8), (3.2, 3.0, 3)),
    "Close": ((0, 3.0, -5.4), (2.5, 4.5, 3)),
    "Crane": ((2.6, 1.0, -9.5), (3.0, 5.6, 3)),
    "End": ((3.0, 3.0, -14.2), (3.0, 4.5, 3)),
}
PEDESTAL_STEPS = (((-5, 5), (-1, 7), 0.3, (0.42, 0.4, 0.36, 1)), ((-4, 4), (0, 6), 0.6, (0.62, 0.56, 0.45, 1)))


def r_to_scene(p):
    """Roblox studs to this scene's axes (the export pose: x same, y = -z, z = y)."""
    return Vector((p[0], -p[2], p[1]))


def flat_material(name, rgba):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    o = nt.nodes.new("ShaderNodeOutputMaterial")
    d = nt.nodes.new("ShaderNodeBsdfDiffuse")
    d.inputs[0].default_value = rgba
    nt.links.new(d.outputs[0], o.inputs[0])
    return mat


def box_mesh(name, x, y, z, mat):
    (x0, x1), (y0, y1), (z0, z1) = x, y, z
    verts = [(x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0), (x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)]
    faces = [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    me.materials.append(mat)
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    return ob


def add_face(rig):
    """Eyes and hair on the rig, so which way the head faces can be read in a strip. Bound to the Head bone."""
    px = 1 / 16
    head = bpy.data.objects["Head"]
    pieces = [
        ("Eye_R", (-2.8, -1.2), (-4.08, -3.9), (27.6, 29), (0.08, 0.08, 0.12, 1)),
        ("Eye_L", (1.2, 2.8), (-4.08, -3.9), (27.6, 29), (0.08, 0.08, 0.12, 1)),
        ("Hair", (-4.1, 4.1), (-4.1, 4.1), (30.4, 32.15), (0.25, 0.14, 0.07, 1)),
    ]
    for name, x, y, z, col in pieces:
        ob = box_mesh(name, tuple(v * px for v in x), tuple(v * px for v in y), tuple(v * px for v in z), flat_material(name, col))
        ob.parent = rig
        ob.vertex_groups.new(name="Head").add(list(range(8)), 1.0, "REPLACE")
        ob.modifiers.new("Armature", "ARMATURE").object = rig


def tips(rig):
    """Where each hand's tip is, in rig blocks, armature axes."""
    out = {}
    for b in ("RightArm", "LeftArm"):
        out[b] = rig.pose.bones[b].tail.copy()
    return out


def hands_report(rig):
    act = bpy.data.actions["VW_Cut_HoldAloft"]
    rig.animation_data.action = act
    n = int(act.frame_range[1])
    heights, forwards, spreads, tops = [], [], [], []
    for f in range(0, n + 1):
        bpy.context.scene.frame_set(f)
        bpy.context.view_layer.update()
        t = tips(rig)
        for b in t:
            heights.append(t[b].z * STUDS)
            forwards.append(-t[b].y * STUDS)  # the character faces -Y
        spreads.append(abs(t["RightArm"].x - t["LeftArm"].x) * STUDS)
        tops.append(rig.pose.bones["Head"].tail.z * STUDS)
    return {
        "height_min": min(heights), "height_max": max(heights), "height_mean": sum(heights) / len(heights),
        "forward_mean": sum(forwards) / len(forwards), "spread_mean": sum(spreads) / len(spreads), "head_top_max": max(tops),
    }


def lid_contact(rig):
    """Distance from each hand tip to the rim point it grips, at the grab and the yanks, in studs. The arm is rigid, so
    below about 0.4 reads as holding on; the lid's rim rises on the yanks and is not counted here."""
    act = bpy.data.actions["VW_Cut_LidHeave"]
    rig.animation_data.action = act
    grab = {"RightArm": (2.95, 3.4, 1.0), "LeftArm": (3.0, 3.4, 2.2)}
    yaw = Matrix.Rotation(math.radians(RIG_YAW + 180.0), 3, "Z")
    origin = r_to_scene(ANCHOR_RIG)
    rows = []
    for f in (8, 9, 11, 14, 17, 20, 23, 26, 29, 32, 34):
        bpy.context.scene.frame_set(f)
        bpy.context.view_layer.update()
        t = tips(rig)
        row = [f]
        for b in ("RightArm", "LeftArm"):
            world = origin + yaw @ (t[b] * STUDS)
            row.append(round((world - r_to_scene(grab[b])).length, 2))
        rows.append(row)
    return rows


def setup_cell(scene, w, h):
    engines = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
    for name in ("BLENDER_EEVEE", "BLENDER_EEVEE_NEXT"):
        if name in engines:
            scene.render.engine = name
            break
    scene.render.resolution_x, scene.render.resolution_y = w, h
    scene.render.resolution_percentage = 100
    scene.render.film_transparent = False
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGB"
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    if hasattr(scene.eevee, "taa_render_samples"):
        scene.eevee.taa_render_samples = 8
    world = scene.world or bpy.data.worlds.new("World")
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    bg.inputs[0].default_value = (0.216, 0.216, 0.216, 1)
    bg.inputs[1].default_value = 1.0
    scene.world = world


def look_cam(name, pos, target, fov_vertical=None, ortho=None):
    cam = bpy.data.cameras.get(name) or bpy.data.cameras.new(name)
    ob = bpy.data.objects.get(name)
    if not ob:
        ob = bpy.data.objects.new(name, cam)
        bpy.context.scene.collection.objects.link(ob)
    ob.location = pos
    d = (Vector(target) - Vector(pos)).normalized()
    ob.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()
    if ortho:
        cam.type = "ORTHO"
        cam.ortho_scale = ortho
    else:
        cam.type = "PERSP"
        cam.sensor_fit = "VERTICAL"
        cam.angle_y = math.radians(fov_vertical)
    cam.clip_end = 1000
    bpy.context.scene.camera = ob
    return ob


def lights(scene, d, right, up):
    vox.add_sun(scene, "Key", d + right * -0.9 + up * 0.9, 2.8, angle=16, colour=(1.0, 0.96, 0.88))
    vox.add_sun(scene, "Fill", d + right * 1.2 + up * -0.1, 0.6, angle=40, colour=(0.85, 0.9, 1.0), shadow=False)


def caption(text, cam_ob, dist, offset_up, size, tag):
    q = cam_ob.rotation_euler.to_quaternion()
    forward = q @ Vector((0, 0, -1))
    upv = q @ Vector((0, 1, 0))
    loc = cam_ob.location + forward * dist + upv * offset_up
    cu = bpy.data.curves.new("Cap" + tag, "FONT")
    cu.body = text
    cu.size = size
    cu.align_x = "CENTER"
    cu.materials.append(vox.label_material())
    ob = bpy.data.objects.new("Cap" + tag, cu)
    bpy.context.scene.collection.objects.link(ob)
    ob.location = loc
    ob.rotation_euler = cam_ob.rotation_euler
    return ob


def drop_caption(ob):
    data = ob.data
    bpy.data.objects.remove(ob)
    bpy.data.curves.remove(data)


def load_rgba(path):
    img = bpy.data.images.load(path, check_existing=False)
    w, h = img.size
    buf = np.empty(w * h * 4, dtype=np.float32)
    img.pixels.foreach_get(buf)
    bpy.data.images.remove(img)
    return buf.reshape(h, w, 4)[::-1]


def set_rig(rig, clip, frame):
    rig.animation_data.action = bpy.data.actions["VW_" + clip]
    bpy.context.scene.frame_set(frame)


def place_rig(rig, staged, yaw_extra=0.0):
    """Stands the rig in stud scale. Staged = at Anchor_Character in the vault; else at the origin."""
    if staged:
        rig.location = r_to_scene(ANCHOR_RIG)
        rig.rotation_euler = (0, 0, math.radians(RIG_YAW + yaw_extra + 180.0))
    else:
        rig.location = (0, 0, 0)
        rig.rotation_euler = (0, 0, math.radians(yaw_extra + 180.0))
    rig.scale = (STUDS, STUDS, STUDS)


def render_rows(rows, out_path, cols, cw, ch):
    scene = bpy.context.scene
    sheet = np.zeros((ch * len(rows), cw * cols, 4), dtype=np.float32)
    sheet[..., :3] = 0.5
    sheet[..., 3] = 1
    tmp = tempfile.mkdtemp(prefix="vw_strip_")
    for r, row in enumerate(rows):
        for c, cell in enumerate(row):
            setup_cell(scene, cw, ch)
            cam_ob = cell["setup"]()
            cap = caption(cell["label"], cam_ob, cell.get("cap_dist", 8.0), cell.get("cap_up", 0.0), cell.get("cap_size", 0.5), f"{r}_{c}")
            path = os.path.join(tmp, f"{r}_{c}.png")
            scene.render.filepath = path
            bpy.ops.render.render(write_still=True)
            drop_caption(cap)
            sheet[r * ch : (r + 1) * ch, c * cw : (c + 1) * cw] = load_rgba(path)
    vox.save_png(sheet[::-1], out_path)
    print("wrote", out_path)


def main():
    bpy.ops.wm.open_mainfile(filepath=BLEND)
    scene = bpy.context.scene
    rig = bpy.data.objects["VW_MC_Rig"]
    for name in ("Ground", "PreviewCam", "CamTarget", "Sun"):
        if name in bpy.data.objects:
            bpy.data.objects.remove(bpy.data.objects[name])
    add_face(rig)

    print("HANDS HoldAloft:", hands_report(rig))
    print("LID CONTACT frame, right hand gap, left hand gap (studs):", lid_contact(rig))

    parts, models, pal, mat = prop.build_chest(vox)
    centres = prop.rest_centres(parts)
    clips = {name: fn() for name, fn in prop.CLIPS.items()}
    chest_at = r_to_scene(ANCHOR_CHEST)
    for (x, y, height, col) in PEDESTAL_STEPS:
        box_mesh("Step", (x[0], x[1]), (-y[1], -y[0]), (0, height), flat_material("Step", col))
    me = box_mesh("VaultFloor", (-60, 60), (-60, 60), (-0.05, 0), flat_material("VaultFloor", (0.22, 0.22, 0.22, 1)))

    def show_chest(visible, clip=None, seconds=0.0):
        for part, (_, ob) in parts.items():
            ob.animation_data_clear()
            ob.hide_render = not visible
            if not visible:
                continue
            ob.rotation_mode = "QUATERNION"
            p = clips[clip]["fn"](seconds) if clip else prop.pose()
            ob.matrix_world = Matrix.Translation(chest_at) @ prop.object_matrix(part, prop.part_trs(part, p, centres[part]), centres[part])

    def stage_visibility(on):
        for ob in bpy.data.objects:
            if ob.name.startswith("Step") or ob.name.startswith("VaultFloor"):
                ob.hide_render = not on

    def cut_cell(clip, frame, t, cam, chest_clip=None, chest_t=0.0, staged=True, yaw_extra=0.0, ortho=None, target=None, chest=True):
        def setup():
            place_rig(rig, staged, yaw_extra)
            set_rig(rig, clip, frame)
            show_chest(chest, chest_clip, chest_t)
            stage_visibility(staged)
            if ortho:
                ob = look_cam("StripCam", Vector(target) + Vector((math.sin(math.radians(25)) * 30, 30 * math.cos(math.radians(25)), 8)), target, ortho=ortho)
            else:
                # The direction of the shot that plays then, but wide enough to hold both the chest and the character in a cell.
                pos, at = CAMS[cam]
                d = (r_to_scene(at) - r_to_scene(pos)).normalized()
                centre = r_to_scene((3.4, 3.2, 1.2))
                ob = look_cam("StripCam", centre - d * 40, centre, ortho=14.5)
            q = ob.rotation_euler.to_quaternion()
            d = q @ Vector((0, 0, 1))
            lights(scene, d, q @ Vector((1, 0, 0)), q @ Vector((0, 1, 0)))
            return ob

        return {"setup": setup, "label": f"{clip}  {t:.2f}", "cap_dist": 2.0, "cap_up": -6.6 if not ortho else -5.0, "cap_size": 0.72 if not ortho else 0.55}

    def row_times(frames, n):
        return [round(frames * i / (n - 1)) for i in range(n)]

    # ---- strip-cut.png ----
    cols = 12
    rows = []
    # Staged, beside the real chest. Clip time 0 falls on its storyboard time: WalkIn 0, Recoil at the landing 0.65, LidHeave 1.0.
    walk = [cut_cell("Cut_WalkIn", f, f / FPS, "Medium", chest=False) for f in (0, 2, 3, 5, 6, 8, 9, 10, 11, 12, 14, 16)]
    rec = []
    for f in (0, 1, 2, 3, 4, 5, 6, 8, 10, 12, 14, 18):
        rec.append(cut_cell("Cut_Recoil", f, f / FPS, "Medium", "Chest_Drop", prop.LAND + f / FPS))
    heave = []
    for f in (0, 3, 5, 8, 11, 14, 20, 23, 29, 32, 34, 36):
        heave.append(cut_cell("Cut_LidHeave", f, f / FPS, "Medium", "Chest_Rattle", f / FPS))
    stagger = []
    for f in (0, 2, 4, 6, 8, 10, 13, 16, 20, 25, 30, 36):
        stagger.append(cut_cell("Cut_Stagger", f, f / FPS, "Medium", "Chest_Burst", f / FPS))
    rows += [walk, rec, heave, stagger]

    def free(clip, frame, t):
        return cut_cell(clip, frame, t, None, staged=False, ortho=11.0, target=(0, 0, 3.6), chest=False)

    for clip, frames in (("Cut_HoldAloft", 48), ("Cut_CheerSmall", 30), ("Cut_CheerBig", 27), ("Cut_Shrug", 33)):
        rows.append([free(clip, f, f / FPS) for f in row_times(frames, cols)])

    render_rows(rows, OUT_CUT, cols, 190, 200)

    # ---- strip-class.png ----
    stage_visibility(False)
    show_chest(False)
    class_rows = []
    names = [("Class_Brawler", 42), ("Class_Builder", 48), ("Class_Miner", 42), ("Class_Scout", 36), ("Class_Knight", 48), ("Class_Forager", 48), ("Class_Medic", 54), ("Class_Tank", 54)]

    def card_cell(clip):
        # Theme.Voxel3D PortraitCamera: { Height 1.5, Distance 14, LookY -0.1 } with FOV 28, root at the origin, front at -Z.
        def setup():
            root_y = 3.0
            place_rig(rig, False)
            rig.location = (0, 0, -root_y)
            set_rig(rig, clip, 0)
            ob = look_cam("StripCam", r_to_scene((0, 1.5, -14)), r_to_scene((0, -0.1, 0)), fov_vertical=28)
            q = ob.rotation_euler.to_quaternion()
            lights(scene, q @ Vector((0, 0, 1)), q @ Vector((1, 0, 0)), q @ Vector((0, 1, 0)))
            return ob

        return {"setup": setup, "label": clip + " CARD", "cap_dist": 2.0, "cap_up": -0.42, "cap_size": 0.06}

    def class_cell(clip, frame):
        def setup():
            place_rig(rig, False)
            set_rig(rig, clip, frame)
            target = (0, 0, 3.4)
            ob = look_cam("StripCam", Vector(target) + Vector((math.sin(math.radians(30)) * 30, 30 * math.cos(math.radians(30)), 6)), target, ortho=10.0)
            q = ob.rotation_euler.to_quaternion()
            lights(scene, q @ Vector((0, 0, 1)), q @ Vector((1, 0, 0)), q @ Vector((0, 1, 0)))
            return ob

        return {"setup": setup, "label": f"{frame / FPS:.2f}", "cap_dist": 2.0, "cap_up": -4.5, "cap_size": 0.55}

    for clip, frames in names:
        row = [card_cell(clip)]
        row += [class_cell(clip, f) for f in row_times(frames, 11)]
        class_rows.append(row)
    render_rows(class_rows, OUT_CLASS, 12, 180, 190)


if __name__ == "__main__":
    main()
