"""art/models/contact-sheet-5.png: batch 5's one mesh, Head_KnightHelm, from the front, at the sheets' three-quarter angle and from
behind, and on the rig: at the offset CosmeticService uses for a hat today, and lowered over the head. A helm that only reads alone is
not good enough. (The Models it wears today are the saved unions in ServerStorage.Cosmetics; this shows the mesh in their place.)

Run after make_voxels.py and author_clips.py:
  "C:\\Program Files\\Blender Foundation\\Blender 5.1\\blender.exe" --factory-startup --background --python tools/models/render_batch5_sheet.py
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


def load(name):
    spec = importlib.util.spec_from_file_location(name, os.path.join(HERE, name + ".py"))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


atlas = load("make_atlas")
vox = atlas.vox
OUT = os.path.join(vox.OUT, "contact-sheet-5.png")
KEY = "Head_KnightHelm"
HEAD_CENTRE = 5.25  # studs above the feet
HALF_HEIGHT = 0.9375  # the helm is 10 px tall
# CosmeticService reads AttachOffset from the Handle, and the saved hats keep it on the Model, so every hat gets Meta.Cosmetics.HeadOffset
# (0, 0.85, 0): the Handle's centre on the head's axis, 0.85 above the head's centre.
TODAY = (HEAD_CENTRE + 0.85 - HALF_HEIGHT, 0.09375)
OVER_HEAD = (4.5, 0.0)  # the helm's base at the bottom of the head: it is 10 px wide and 10 tall, and the head is an 8 px cube, so it fits over it
CELL_PX = 480


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    models, keys, kit = vox.build_models()
    pal = vox.Palette(models)
    mat = vox.render_material(os.path.join(vox.OUT, "voxel_palette.png"))
    helm = models[KEY]
    vox.build_mesh(helm, pal, mat, scene)
    rig = atlas.Rig(scene)
    rig.wear(atlas.composed_skin("Skin_Default"))
    lo, hi = vox.group_bounds([helm])
    corners = [Vector((x, y, z)) for x in (lo.x, hi.x) for y in (lo.y, hi.y) for z in (lo.z, hi.z)]
    centre = (lo + hi) / 2
    views = [
        ("front", 0, 6, None),
        ("three-quarter", 32, 26, None),
        ("back", 180 + 32, 26, None),
        ("side", 90, 6, None),
        ("at today's hat offset, front", 0, 6, TODAY),
        ("at today's hat offset, three-quarter", 32, 16, TODAY),
        ("if lowered over the head, front", 0, 6, OVER_HEAD),
        ("if lowered over the head, three-quarter", 32, 16, OVER_HEAD),
    ]
    cols = 4
    sheet = np.zeros((2 * CELL_PX, cols * CELL_PX, 4), dtype=np.float32)
    tmp = tempfile.mkdtemp(prefix="vw_batch5_")
    for i, (name, az, el, base) in enumerate(views):
        vox.setup_render(scene, CELL_PX, CELL_PX)
        d, q, right, up = vox.view_axes(az, el)
        if base is not None:
            rig.show(["Head", "Torso", "RightArm", "LeftArm", "RightLeg", "LeftLeg"])
            helm.obj.location = (0, base[1], base[0])
            target = Vector((0, 0, 5.2))
            scale = 6.6
        else:
            rig.hide()
            helm.obj.location = (0, 0, 0)
            target = centre
            scale = 3.6
        vox.get_camera(scene, scale, d, q, target)
        vox.add_sun(scene, "Key", d + right * -0.7 + up * 0.8, 2.6, angle=24)
        vox.add_sun(scene, "Fill", d + right * 1.1 + up * -0.2, 0.55, angle=40, shadow=False)
        label = vox.make_label(scene, name, target - up * (scale * 0.45) + d * 20, q, scale * 0.045, str(i))
        path = os.path.join(tmp, f"{i}.png")
        scene.render.filepath = path
        bpy.context.view_layer.update()
        bpy.ops.render.render(write_still=True)
        data = label.data
        bpy.data.objects.remove(label)
        bpy.data.curves.remove(data)
        c, r = i % cols, i // cols
        sheet[r * CELL_PX : (r + 1) * CELL_PX, c * CELL_PX : (c + 1) * CELL_PX] = vox.load_image(path).astype(np.float32) / 255
    sheet[..., 3] = 1
    vox.save_png(sheet[::-1], OUT)
    print("wrote", OUT)


if __name__ == "__main__":
    main()
