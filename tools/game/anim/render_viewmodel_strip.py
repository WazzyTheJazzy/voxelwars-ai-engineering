"""First-person strips of ViewModelClips, drawn from the camera (FOV 70) with the real Item_IronSword and a stand-in arm at SuggestedRest. Run after make_viewmodel_clips.py:
  "C:\\Program Files\\Blender Foundation\\Blender 5.1\\blender.exe" --factory-startup --background --python tools/anim/render_viewmodel_strip.py

Output: art/anim/strip-polish-viewmodel.png. Also prints where the sword's tip falls on screen per 1/30 s through the swing, in fractions of the screen, as numbers to check its arc by.
"""
import importlib.util
import math
import os
import sys

import bpy
from mathutils import Matrix, Vector

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("render_strips", os.path.join(HERE, "render_strips.py"))
rs = importlib.util.module_from_spec(spec)
spec.loader.exec_module(rs)
spec = importlib.util.spec_from_file_location("make_viewmodel_clips", os.path.join(HERE, "make_viewmodel_clips.py"))
vm = importlib.util.module_from_spec(spec)
spec.loader.exec_module(vm)

OUT = os.path.join(rs.GAME, "art", "anim", "strip-polish-viewmodel.png")
EASES = {"Linear": lambda a: a, "In": lambda a: a * a, "Out": lambda a: 1 - (1 - a) ** 2, "Sine": lambda a: 0.5 - 0.5 * math.cos(a * math.pi)}
TO_SCENE = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))  # camera-space studs (x right, y up, z toward him) to this scene (y away, z up)
HELD_SCALE = 0.75


def at(motion, t):
    keys = motion["Keys"]
    if t <= 0:
        return keys[0]["P"], keys[0]["R"]
    for i in range(len(keys) - 1):
        a, b = keys[i], keys[i + 1]
        if t < b["T"]:
            e = EASES[a["E"]]((t - a["T"]) / (b["T"] - a["T"]))
            return tuple(x + (y - x) * e for x, y in zip(a["P"], b["P"])), tuple(x + (y - x) * e for x, y in zip(a["R"], b["R"]))
    return keys[-1]["P"], keys[-1]["R"]


def basis(up, facing):
    """A rotation in camera space whose Y is up and whose Z is as near facing as can be."""
    y = Vector(up).normalized()
    z = Vector(facing)
    z = (z - y * z.dot(y)).normalized()
    x = y.cross(z)
    return Matrix(((x[0], y[0], z[0], 0), (x[1], y[1], z[1], 0), (x[2], y[2], z[2], 0), (0, 0, 0, 1)))


def main():
    for ob in list(bpy.data.objects):
        bpy.data.objects.remove(ob, do_unlink=True)
    scene = bpy.context.scene
    vox = rs.vox
    models, _, _ = vox.build_models()
    pal = vox.Palette(models)
    mat = vox.render_material(os.path.join(vox.OUT, "voxel_palette.png"))
    vox.build_mesh(models["Item_IronSword"], pal, mat, scene)
    sword = models["Item_IronSword"].obj
    arm = rs.box_mesh("VmArm", (-0.375, 0.375), (0, 5.0), (-0.375, 0.375), rs.flat_material("Skin", (0.78, 0.59, 0.5, 1)))

    rest = vm.SUGGESTED_REST
    fist0 = Vector(rest["FistPosition"])
    export_to_filed = Matrix(((1, 0, 0, 0), (0, 0, 1, 0), (0, -1, 0, 0), (0, 0, 0, 1)))
    # In the filed model art's up-right is the blade: (-1, 1, 0) from the grip pixels at (0.63, -0.63, 0), flat in Z, as Config's grips say.
    blade_filed = Vector((-1, 1, 0)).normalized()
    rest_sword = basis(rest["ItemTip"], rest["ItemFlatFacing"]) @ basis(blade_filed, (0, 0, 1)).inverted()
    shoulder = Vector(rest["Shoulder"])
    grip = Matrix.Translation((-0.63, 0.63, 0))
    scale = Matrix.Diagonal((HELD_SCALE, HELD_SCALE, HELD_SCALE, 1))
    tip_scaled = Vector((-0.85, 1.0, 0))  # the blade's end in the scaled model, which is 1.8 x 2.1 studs

    def pose(p, r):
        return Matrix.Translation(fist0 + Vector(p)) @ Matrix.Rotation(math.radians(r[0]), 4, "X") @ Matrix.Rotation(math.radians(r[1]), 4, "Y") @ Matrix.Rotation(math.radians(r[2]), 4, "Z")

    def place(p, r):
        base = TO_SCENE @ pose(p, r)
        sword.matrix_world = base @ rest_sword @ grip @ scale @ export_to_filed  # as InventoryService welds it: scaled, then the grip pixels at the fist
        fist = fist0 + Vector(p)
        arm.matrix_world = TO_SCENE @ Matrix.Translation(fist) @ basis(shoulder - fist, (0, 1, 0))  # aimed at the shoulder, taking no R

    def cell(name, t, label=None):
        motion = motions[name]

        def setup():
            p, r = at(motion, t)
            place(p, r)
            ob = rs.look_cam("VmCam", (0, 0, 0), (0, 1, 0), fov_vertical=70)
            q = ob.rotation_euler.to_quaternion()
            rs.lights(scene, q @ Vector((0, 0, 1)), q @ Vector((1, 0, 0)), q @ Vector((0, 1, 0)))
            return ob

        return {"setup": setup, "label": label or f"{name} {t:.2f}", "cap_dist": 2.0, "cap_up": -1.27, "cap_size": 0.1}

    motions = vm.build()
    rows = [
        [cell("Swing", t) for t in (0, 0.0167, 0.033, 0.05, 0.067, 0.083, 0.1, 0.133, 0.167, 0.2, 0.233, 0.25)],
        [cell("Mine", t) for t in (0, 0.033, 0.067, 0.1, 0.133, 0.167, 0.2, 0.233, 0.267, 0.3, 0.367, 0.4)],
        [cell("Place", t) for t in (0, 0.017, 0.033, 0.05, 0.067, 0.083, 0.1, 0.117, 0.14)] + [cell("Equip", t) for t in (0, 0.05, 0.1)],
        [cell("Equip", t) for t in (0.15, 0.2)] + [cell("Eat", t) for t in (0, 0.07, 0.13, 0.21, 0.29, 0.37, 0.53, 0.61, 0.7, 0.8)],
        [cell("Bow", t) for t in (0, 0.1, 0.25, 0.8, 1.4, 2.2, 2.31, 2.53)] + [cell("Idle", t) for t in (0, 1.6)] + [cell("Walk", t) for t in (0, 0.1667)],
    ]
    rs.render_rows(rows, OUT, 12, 320, 180)

    # The swing's arc, as numbers: where the tip lands on screen each 1/30 s. Fractions: 0 is the left or bottom edge, 1 the right or top.
    aspect = 16 / 9
    half = math.tan(math.radians(35))
    print("SWING TIP on screen (x, y) in fractions of the screen, and the distance it moved since the last 1/30 s:")
    last = None
    for f in range(0, 9):
        t = f / 30
        p, r = at(motions["Swing"], t)
        tip = pose(p, r) @ rest_sword @ grip @ tip_scaled
        x, y = 0.5 + 0.5 * tip.x / (-tip.z * half * aspect), 0.5 + 0.5 * tip.y / (-tip.z * half)
        step = 0.0 if last is None else math.hypot(x - last[0], y - last[1])
        last = (x, y)
        print(f"  {t:.3f} s  {x:+.2f} {y:+.2f}  moved {step:.2f}")


if __name__ == "__main__":
    main()
