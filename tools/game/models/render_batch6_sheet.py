"""art/models/contact-sheet-6.png: batch 6. Each prop and the rebuilt apple at the sheets' three-quarter angle and from the front, the apple's old and new atlas cells at icon size,
and each prop in its grip on the rig. strip-keepers.png shows the same grips through the clips.

Run after make_voxels.py:
  "C:\\Program Files\\Blender Foundation\\Blender 5.1\\blender.exe" --factory-startup --background --python tools/models/render_batch6_sheet.py
"""
import importlib.util
import math
import os
import sys
import tempfile

import bpy
import numpy as np
from mathutils import Matrix, Vector

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))


def load(name):
    spec = importlib.util.spec_from_file_location(name, os.path.join(HERE, name + ".py"))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


atlas = load("make_atlas")
vox = atlas.vox
OUT = os.path.join(vox.OUT, "contact-sheet-6.png")
KEYS = ("Prop_Hammer", "Prop_Rag", "Prop_Coin", "Item_GoldenApple")
CELL_PX = 400


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    models, keys, kit = vox.build_models()
    pal = vox.Palette(models)
    mat = vox.render_material(os.path.join(vox.OUT, "voxel_palette.png"))
    for k in KEYS:
        vox.build_mesh(models[k], pal, mat, scene)
    tmp = tempfile.mkdtemp(prefix="vw_batch6_")
    cols = len(KEYS)
    sheet = np.zeros((2 * CELL_PX, cols * CELL_PX, 4), dtype=np.float32)
    for r, (view, az0, el0) in enumerate((("three-quarter", 32, 26), ("front", 0, 6))):
        for c, key in enumerate(KEYS):
            az, el = (0, 62) if key == "Prop_Coin" and r == 1 else (az0, el0)  # the coin's face is its top
            for k in KEYS:
                models[k].obj.hide_render = k != key
            vox.setup_render(scene, CELL_PX, CELL_PX)
            d, q, right, up = vox.view_axes(az, el)
            lo, hi = vox.group_bounds([models[key]])
            centre = (lo + hi) / 2
            corners = [Vector((x, y, z)) for x in (lo.x, hi.x) for y in (lo.y, hi.y) for z in (lo.z, hi.z)]
            scale = max(max(abs((p - centre).dot(right)), abs((p - centre).dot(up))) for p in corners) * 2.9
            vox.get_camera(scene, scale, d, q, centre)
            vox.add_sun(scene, "Key", d + right * -0.7 + up * 0.8, 2.6, angle=24)
            vox.add_sun(scene, "Fill", d + right * 1.1 + up * -0.2, 0.55, angle=40, shadow=False)
            size = models[key].roblox_size()
            label = vox.make_label(scene, f"{key}  {view}  {size[0]} x {size[1]} x {size[2]}", centre - up * (scale * 0.45) + d * 20, q, scale * 0.04, f"{r}{c}")
            path = os.path.join(tmp, f"{r}_{c}.png")
            scene.render.filepath = path
            bpy.context.view_layer.update()
            bpy.ops.render.render(write_still=True)
            data = label.data
            bpy.data.objects.remove(label)
            bpy.data.curves.remove(data)
            sheet[r * CELL_PX : (r + 1) * CELL_PX, c * CELL_PX : (c + 1) * CELL_PX] = vox.load_image(path).astype(np.float32) / 255
    sheet[..., 3] = 1
    vox.save_png(sheet[::-1], OUT)
    print("wrote", OUT)


if __name__ == "__main__":
    main()
