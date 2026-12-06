"""The crouch before/after strip, for Aiden's look gate on the crouch fix (Release 1 "Controls", step 1c). Run after author_clips.py:
  set VW_CROUCH_BEFORE=<a vw_anim.blend saved before the change>
  "C:\\Program Files\\Blender Foundation\\Blender 5.1\\blender.exe" --factory-startup --background --python tools/anim/render_crouch_strip.py

Writes art/anim/strip-crouch-before-after.png. Three views (his right side, his face, the 28 degree three-quarter the other strips use), each as a BEFORE row
from VW_CROUCH_BEFORE and an AFTER row from art/blender/vw_anim.blend, so the same view sits one above the other. Each row: standing Idle for scale,
Crouch_Idle at its start and at the top of its breath, then nine frames through one Crouch_Walk cycle. The red tick on the floor is the rig's origin,
where the HumanoidRootPart stands. Without VW_CROUCH_BEFORE it renders the AFTER rows only.
"""
import importlib.util
import math
import os
import sys
import tempfile

import bpy
import numpy as np
from mathutils import Vector

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("render_strips", os.path.join(HERE, "render_strips.py"))
rs = importlib.util.module_from_spec(spec)
spec.loader.exec_module(rs)

FPS = 30
OUT = os.path.join(rs.GAME, "art", "anim", "strip-crouch-before-after.png")
VIEWS = (("side", 90.0), ("front", 0.0), ("3/4", 28.0))
COLS, CW, CH = 12, 170, 190
ORTHO, UP = 8.0, 3.0


def clip_frames(name):
    return int(bpy.data.actions["VW_" + name].frame_range[1])


def open_scene(path):
    bpy.ops.wm.open_mainfile(filepath=path)
    rig = bpy.data.objects["VW_MC_Rig"]
    for name in ("Ground", "PreviewCam", "CamTarget", "Sun"):
        if name in bpy.data.objects:
            bpy.data.objects.remove(bpy.data.objects[name])
    rs.add_face(rig)
    rs.box_mesh("Floor", (-60, 60), (-60, 60), (-0.05, 0), rs.flat_material("Floor", (0.26, 0.27, 0.3, 1)))
    rs.box_mesh("OriginTick", (-1.6, 1.6), (-0.06, 0.06), (0, 0.025), rs.flat_material("OriginTick", (0.85, 0.12, 0.1, 1)))
    return rig


def cells(rig, tag, az):
    walk_n = clip_frames("Crouch_Walk")
    idle_n = clip_frames("Crouch_Idle")
    picks = [("Idle", 0, "Idle")] + [("Crouch_Idle", 0, "Crouch_Idle"), ("Crouch_Idle", idle_n // 2, "Crouch_Idle")]
    picks += [("Crouch_Walk", round(walk_n * i / 9), "Crouch_Walk") for i in range(9)]

    def make(clip, frame, label):
        def setup():
            rs.place_rig(rig, False, 0.0)
            for pb in rig.pose.bones:  # a clip that leaves a bone unkeyed (Idle's legs) must not inherit the last cell's pose
                pb.rotation_euler = (0, 0, 0)
                pb.location = (0, 0, 0)
            rs.set_rig(rig, clip, frame)
            bpy.context.view_layer.update()
            target = (0, 0, UP)
            ob = rs.look_cam("StripCam", Vector(target) + Vector((math.sin(math.radians(az)) * 30, 30 * math.cos(math.radians(az)), 7)), target, ortho=ORTHO)
            q = ob.rotation_euler.to_quaternion()
            rs.lights(bpy.context.scene, q @ Vector((0, 0, 1)), q @ Vector((1, 0, 0)), q @ Vector((0, 1, 0)))
            return ob

        return {"setup": setup, "label": f"{tag} {label} {frame / FPS:.2f}", "cap_dist": 2.0, "cap_up": -ORTHO * 0.45, "cap_size": ORTHO * 0.04}

    return [make(*p) for p in picks]


def render_row(row):
    scene = bpy.context.scene
    out = np.zeros((CH, CW * COLS, 4), dtype=np.float32)
    out[..., :3], out[..., 3] = 0.5, 1
    tmp = tempfile.mkdtemp(prefix="vw_crouch_")
    for c, cell in enumerate(row):
        rs.setup_cell(scene, CW, CH)
        cam_ob = cell["setup"]()
        cap = rs.caption(cell["label"], cam_ob, cell["cap_dist"], cell["cap_up"], cell["cap_size"], f"c{c}")
        path = os.path.join(tmp, f"{c}.png")
        scene.render.filepath = path
        bpy.ops.render.render(write_still=True)
        rs.drop_caption(cap)
        out[:, c * CW : (c + 1) * CW] = rs.load_rgba(path)
    return out


def rows_for(path, tag):
    rig = open_scene(path)
    print("CROUCH", tag, path, "Crouch_Walk frames", clip_frames("Crouch_Walk"), "Crouch_Idle frames", clip_frames("Crouch_Idle"))
    return {view: render_row(cells(rig, tag, az)) for view, az in VIEWS}


def main():
    before = os.environ.get("VW_CROUCH_BEFORE")
    got = {}
    if before:
        got["BEFORE"] = rows_for(before, "BEFORE")
    got["AFTER"] = rows_for(rs.BLEND, "AFTER")
    stack = []
    for view, _ in VIEWS:
        for tag in ("BEFORE", "AFTER"):
            if tag in got:
                stack.append(got[tag][view])
        stack.append(np.full((8, CW * COLS, 4), (0.12, 0.12, 0.14, 1), dtype=np.float32))
    sheet = np.concatenate(stack[:-1], axis=0)
    rs.vox.save_png(sheet[::-1], OUT)
    print("wrote", OUT)


if __name__ == "__main__":
    main()
