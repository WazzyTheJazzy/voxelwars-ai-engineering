"""VoxelWars reward chest: a chunky cartoon chest built in code and rendered to 2D sprites.

Run headless (no Blender MCP, no Meshy):
  "C:\\Program Files\\Blender Foundation\\Blender 5.1\\blender.exe" --factory-startup --background --python make_chest.py

Output: art/ui/Chest_<Wood|Gem>_<Closed|Open>.png, 512 px, transparent background.

Same camera and same body for all four, so swapping Closed for Open only moves the lid. The inside glows a
neutral warm white in both colourways: it never shows items or hints at a rarity, so nothing on the sprite can
contradict what the server rolled (the run-time beams carry the rarity colour).

Look: toon shading is a Diffuse BSDF through Shader to RGB into a constant colour ramp, so each part lands on
three exact palette colours. Lines are Freestyle where parts meet; the thick outer outline is added afterwards by
dilating the alpha, the same "sticker" outline the icon pack has, so it never thins out at the silhouette.
"""
import math
import os
import tempfile

import bpy
import numpy as np
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.environ.get("VW_CHEST_OUT") or os.path.normpath(os.path.join(HERE, "..", "..", "art", "ui"))

FINAL = 512
RENDER = FINAL * 2
OUTER_OUTLINE_PX = 11  # at FINAL size; heavy like the pack, but a chest has more drawing inside it
OUTLINE = (14, 14, 22)  # same near-black as the icons
LINE_PX = 7.0  # Freestyle line at RENDER size

# Chest proportions, in Blender units.
W, D, H = 2.70, 1.84, 1.18
LID_RISE = 0.86
WALL = 0.13
OPEN_DEGREES = -106.0

COLOURWAYS = {
    "Wood": {
        "plank": ("#8A4A1C", "#C4742A", "#EB9C44"),
        "plank_alt": ("#7A4017", "#B5682A", "#DD8D3A"),
        "gap": ("#2B1408", "#2B1408", "#2B1408"),
        "trim": ("#C8740E", "#FFBE2A", "#FFE670"),
        "liner": ("#34190A", "#4A2711", "#5E3316"),
        "lock": ("#C8740E", "#FFBE2A", "#FFE670"),
        "gem": None,
        "gem_alt": None,
        "under": ("#5A3114", "#6E3D18", "#8F5020", "#B5682A"),
    },
    "Gem": {
        "plank": ("#4A1A9E", "#7A35E0", "#AB6CFF"),
        "plank_alt": ("#421890", "#6C2DCC", "#9A5CF2"),
        "gap": ("#170A33", "#170A33", "#170A33"),
        "trim": ("#C8740E", "#FFBE2A", "#FFE670"),
        "liner": ("#28105A", "#3B1A80", "#4D2699"),
        "lock": ("#C8740E", "#FFBE2A", "#FFE670"),
        "gem": ("#B216D2", "#F04BF6", "#FFB6FF"),
        "gem_alt": ("#0E78C8", "#2BC4FF", "#B4F0FF"),
        "under": ("#32156F", "#43208F", "#5B2CB8", "#7E46E6"),
    },
}


def linear(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def rgba(hex_string):
    h = hex_string.lstrip("#")
    return tuple(linear(int(h[i : i + 2], 16) / 255) for i in (0, 2, 4)) + (1.0,)


# ─── Scene ───────────────────────────────────────────────────────────────────


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    engines = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
    for name in ("BLENDER_EEVEE", "BLENDER_EEVEE_NEXT"):
        if name in engines:
            scene.render.engine = name
            break
    print("engine:", scene.render.engine, "of", engines)
    scene.render.resolution_x = scene.render.resolution_y = RENDER
    scene.render.resolution_percentage = 100
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    scene.view_settings.exposure = 0
    scene.view_settings.gamma = 1
    if hasattr(scene, "eevee") and hasattr(scene.eevee, "taa_render_samples"):
        scene.eevee.taa_render_samples = 16
    world = bpy.data.worlds.new("World")
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs[0].default_value = (0, 0, 0, 1)
        bg.inputs[1].default_value = 0
    scene.world = world
    return scene


def toon_material(name, tones):
    """Diffuse -> Shader to RGB -> three-stop constant ramp -> Emission: exact palette colours, light picks the stop."""
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    diff = nt.nodes.new("ShaderNodeBsdfDiffuse")
    diff.inputs["Color"].default_value = (1, 1, 1, 1)
    to_rgb = nt.nodes.new("ShaderNodeShaderToRGB")
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.interpolation = "CONSTANT"
    cr = ramp.color_ramp
    cr.elements[0].position = 0.0
    cr.elements[0].color = rgba(tones[0])
    cr.elements[1].position = 0.30
    cr.elements[1].color = rgba(tones[1])
    e = cr.elements.new(0.72)
    e.color = rgba(tones[2])
    emit = nt.nodes.new("ShaderNodeEmission")
    nt.links.new(diff.outputs[0], to_rgb.inputs[0])
    nt.links.new(to_rgb.outputs[0], ramp.inputs[0])
    nt.links.new(ramp.outputs[0], emit.inputs[0])
    nt.links.new(emit.outputs[0], out.inputs[0])
    return mat


def flat_material(name, hex_string):
    """Unlit: one exact colour, for the stepped light on the lid's underside."""
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    emit = nt.nodes.new("ShaderNodeEmission")
    emit.inputs[0].default_value = rgba(hex_string)
    nt.links.new(emit.outputs[0], out.inputs[0])
    return mat


def glow_material(name):
    """The neutral light pool inside the open chest: white centre to warm edge, unlit."""
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    emit = nt.nodes.new("ShaderNodeEmission")
    tex = nt.nodes.new("ShaderNodeTexCoord")
    mapping = nt.nodes.new("ShaderNodeMapping")
    mapping.inputs["Scale"].default_value = (1 / (W * 0.50), 1 / (D * 0.50), 0)
    grad = nt.nodes.new("ShaderNodeTexGradient")
    grad.gradient_type = "SPHERICAL"
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.interpolation = "CONSTANT"
    cr = ramp.color_ramp
    cr.elements[0].position = 0.0
    cr.elements[0].color = rgba("#FFA226")
    cr.elements[1].position = 0.22
    cr.elements[1].color = rgba("#FFD24A")
    a = cr.elements.new(0.48)
    a.color = rgba("#FFF2A6")
    b = cr.elements.new(0.72)
    b.color = rgba("#FFFFFF")
    nt.links.new(tex.outputs["Object"], mapping.inputs["Vector"])
    nt.links.new(mapping.outputs[0], grad.inputs["Vector"])
    nt.links.new(grad.outputs["Fac"], ramp.inputs["Fac"])
    nt.links.new(ramp.outputs[0], emit.inputs[0])
    nt.links.new(emit.outputs[0], out.inputs[0])
    return mat


class Builder:
    def __init__(self, mats, scene):
        self.mats = mats
        self.scene = scene
        self.coll = scene.collection
        self.lid_parts = []

    def mesh(self, name, verts, faces, mat, bevel=0.03, flare=False, lid=False):
        if flare:
            verts = [flared(v) for v in verts]
        me = bpy.data.meshes.new(name)
        me.from_pydata(verts, [], faces)
        me.update()
        ob = bpy.data.objects.new(name, me)
        self.coll.objects.link(ob)
        me.materials.append(self.mats[mat])
        if bevel > 0:
            mod = ob.modifiers.new("Bevel", "BEVEL")
            mod.width = bevel
            mod.segments = 2
            mod.limit_method = "ANGLE"
            mod.angle_limit = math.radians(30)
            mod.harden_normals = False
        if lid:
            self.lid_parts.append(ob)
        return ob

    def box(self, name, xr, yr, zr, mat, **kw):
        x0, x1 = xr
        y0, y1 = yr
        z0, z1 = zr
        verts = [
            (x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0),
            (x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1),
        ]
        faces = [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]
        return self.mesh(name, verts, faces, mat, **kw)

    def arc_prism(self, name, x0, x1, a0, a1, ry_out, rz_out, ry_in, rz_in, mat, steps=1, z=None, **kw):
        """A strip of the lid: elliptical arc between angles a0..a1 (0 = front edge, pi = back edge), extruded in X."""
        z = H if z is None else z
        n = steps
        pts_out = [(-ry_out * math.cos(a0 + (a1 - a0) * i / n), z + rz_out * math.sin(a0 + (a1 - a0) * i / n)) for i in range(n + 1)]
        pts_in = [(-ry_in * math.cos(a0 + (a1 - a0) * i / n), z + rz_in * math.sin(a0 + (a1 - a0) * i / n)) for i in range(n + 1)]
        ring = pts_out + list(reversed(pts_in))
        m = len(ring)
        verts = [(x0, y, zz) for y, zz in ring] + [(x1, y, zz) for y, zz in ring]
        faces = [tuple(reversed(range(m))), tuple(range(m, 2 * m))]
        for i in range(m):
            j = (i + 1) % m
            faces.append((i, j, j + m, i + m))
        return self.mesh(name, verts, faces, mat, **kw)

    def gem(self, name, center, radius, mat, normal=(0, -1, 0), lid=False, depth=0.55):
        """A chunky faceted stud: an eight-sided cut standing out along the normal."""
        n = Vector(normal).normalized()
        u = n.cross(Vector((1, 0, 0)))
        if u.length < 1e-3:
            u = n.cross(Vector((0, 0, 1)))
        u.normalize()
        v = n.cross(u).normalized()
        c = Vector(center)
        ring = 8
        verts = []
        for i in range(ring):
            a = 2 * math.pi * (i + 0.5) / ring
            verts.append(tuple(c + u * (radius * math.cos(a)) + v * (radius * math.sin(a))))
        for i in range(ring):
            a = 2 * math.pi * (i + 0.5) / ring
            verts.append(tuple(c + n * (radius * depth) + u * (0.55 * radius * math.cos(a)) + v * (0.55 * radius * math.sin(a))))
        faces = [tuple(range(ring)), tuple(range(ring, 2 * ring))]
        for i in range(ring):
            j = (i + 1) % ring
            faces.append((i, j, j + ring, i + ring))
        me = self.mesh(name, verts, faces, mat, bevel=0, lid=lid)
        # from_pydata winding is arbitrary here, so point every face away from the centre of the stud.
        import bmesh

        bm = bmesh.new()
        bm.from_mesh(me.data)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(me.data)
        bm.free()
        return me


def flared(v):
    """Chunky flare: the base is narrower than the rim."""
    x, y, z = v
    f = max(0.0, min(1.0, 1 - z / H))
    return (x * (1 - 0.13 * f), y * (1 - 0.11 * f), z)


def build_body(b):
    hw, hd = W / 2, D / 2
    # Dark lining behind the planks: the gaps between planks read as drawn lines.
    t = WALL
    lining = 0.02
    b.box("BodyLiningFront", (-hw + t, hw - t), (-hd + t - lining, -hd + t + 0.05), (0.04, H), "gap", bevel=0, flare=True)
    b.box("BodyLiningBack", (-hw + t, hw - t), (hd - t - 0.05, hd - t + lining), (0.04, H), "liner", bevel=0, flare=True)
    b.box("BodyLiningLeft", (-hw + t - lining, -hw + t + 0.05), (-hd + t, hd - t), (0.04, H), "liner", bevel=0, flare=True)
    b.box("BodyLiningRight", (hw - t - 0.05, hw - t + lining), (-hd + t, hd - t), (0.04, H), "liner", bevel=0, flare=True)
    b.box("BodyFloor", (-hw + t, hw - t), (-hd + t, hd - t), (0.02, 0.12), "gap", bevel=0, flare=True)

    # Three stacked plank rings.
    rows = [(0.14, 0.46), (0.48, 0.80), (0.82, H - 0.08)]
    for i, (z0, z1) in enumerate(rows):
        mat = "plank" if i % 2 == 0 else "plank_alt"
        b.box(f"PlankFront{i}", (-hw, hw), (-hd, -hd + t), (z0, z1), mat, flare=True)
        b.box(f"PlankBack{i}", (-hw, hw), (hd - t, hd), (z0, z1), mat, flare=True)
        b.box(f"PlankLeft{i}", (-hw, -hw + t), (-hd + t, hd - t), (z0, z1), mat, flare=True)
        b.box(f"PlankRight{i}", (hw - t, hw), (-hd + t, hd - t), (z0, z1), mat, flare=True)

    # Rim, base band, corner posts, feet.
    o = 0.045
    rim_z = (H - 0.11, H + 0.02)
    b.box("RimFront", (-hw - o, hw + o), (-hd - o, -hd + t), rim_z, "trim", flare=True)
    b.box("RimBack", (-hw - o, hw + o), (hd - t, hd + o), rim_z, "trim", flare=True)
    b.box("RimLeft", (-hw - o, -hw + t), (-hd + t, hd - t), rim_z, "trim", flare=True)
    b.box("RimRight", (hw - t, hw + o), (-hd + t, hd - t), rim_z, "trim", flare=True)

    base_z = (0.0, 0.15)
    b.box("BaseBand", (-hw - o, hw + o), (-hd - o, hd + o), base_z, "trim", flare=True)

    # Corner posts are L-shaped: wide on both faces, but only as deep as the wall, so nothing shows inside.
    c = 0.27
    p = 0.07
    z = (0.04, H - 0.08)
    for sx, sy, name in ((-1, -1, "FL"), (1, -1, "FR"), (-1, 1, "BL"), (1, 1, "BR")):
        out_x, out_y = sx * (hw + p), sy * (hd + p)
        wide_x = tuple(sorted((out_x, sx * (hw - c))))
        wall_y = tuple(sorted((out_y, sy * (hd - t))))
        wall_x = tuple(sorted((out_x, sx * (hw - t))))
        wide_y = tuple(sorted((out_y, sy * (hd - c))))
        b.box("Corner" + name + "A", wide_x, wall_y, z, "trim", flare=True, bevel=0.035)
        b.box("Corner" + name + "B", wall_x, wide_y, z, "trim", flare=True, bevel=0.035)


def build_lid(b, gems):
    hw, hd = W / 2, D / 2
    ry, rz = hd + 0.01, LID_RISE
    t = 0.16
    # A solid dark core closes the underside; its flat bottom is what the open lid shows.
    n = 24
    prof = [(-(ry - 0.05) * math.cos(math.pi * i / n), H + 0.03 + (rz - 0.09) * math.sin(math.pi * i / n)) for i in range(n + 1)]
    m = len(prof)
    verts = [(-hw + 0.03, y, z) for y, z in prof] + [(hw - 0.03, y, z) for y, z in prof]
    faces = [tuple(reversed(range(m))), tuple(range(m, 2 * m))]
    for i in range(m):
        j = (i + 1) % m
        faces.append((i, j, j + m, i + m))
    b.mesh("LidCore", verts, faces, "liner", bevel=0, lid=True)

    # Dark line across the core just under the planks, so plank gaps read dark rather than liner brown.
    b.arc_prism("LidCoreSkin", -hw + 0.04, hw - 0.04, 0.0, math.pi, ry - 0.06, rz - 0.06, ry - 0.11, rz - 0.11, "gap", steps=24, bevel=0, lid=True)

    # Five planks over the arc.
    planks = 5
    gap = 0.018
    for i in range(planks):
        a0 = math.pi * i / planks + gap
        a1 = math.pi * (i + 1) / planks - gap
        mat = "plank" if i % 2 == 0 else "plank_alt"
        b.arc_prism(f"LidPlank{i}", -hw + 0.02, hw - 0.02, a0, a1, ry, rz, ry - t, rz - t, mat, steps=6, lid=True)

    # End caps close the barrel. Each is a half ellipse in the plank colour with a gold band along its arc.
    for sx, name in ((-1, "Left"), (1, "Right")):
        cap = 0.13
        x0, x1 = sorted((sx * hw, sx * (hw - cap)))
        n = 16
        prof = [(-(ry - 0.02) * math.cos(math.pi * i / n), H + 0.03 + (rz - 0.05) * math.sin(math.pi * i / n)) for i in range(n + 1)]
        m = len(prof)
        verts = [(x0, y, z) for y, z in prof] + [(x1, y, z) for y, z in prof]
        faces = [tuple(reversed(range(m))), tuple(range(m, 2 * m))]
        for i in range(m):
            j = (i + 1) % m
            faces.append((i, j, j + m, i + m))
        b.mesh("LidCap" + name, verts, faces, "plank_alt", bevel=0.02, lid=True)

    # Gold straps: two across the arc plus one at each end.
    straps = [(-hw - 0.05, -hw + 0.20), (hw - 0.20, hw + 0.05), (-0.70, -0.40), (0.40, 0.70)]
    for i, (x0, x1) in enumerate(straps):
        b.arc_prism(f"LidStrap{i}", x0, x1, 0.0, math.pi, ry + 0.05, rz + 0.01, ry - 0.08, rz - 0.12, "trim", steps=18, z=H + 0.05, bevel=0.025, lid=True)

    # Lid rim along the front, back and the two sides.
    o = 0.045
    z = (H + 0.02, H + 0.13)
    b.box("LidRimFront", (-hw - o, hw + o), (-hd - o, -hd + 0.13), z, "trim", lid=True)
    b.box("LidRimBack", (-hw - o, hw + o), (hd - 0.13, hd + o), z, "trim", lid=True)
    b.box("LidRimLeft", (-hw - o, -hw + 0.13), (-hd + 0.13, hd - 0.13), z, "trim", lid=True)
    b.box("LidRimRight", (hw - 0.13, hw + o), (-hd + 0.13, hd - 0.13), z, "trim", lid=True)

    # The hasp hangs off the lid over the lock plate, and leaves with the lid.
    b.box("LidHasp", (-0.17, 0.17), (-hd - 0.10, -hd - 0.01), (H - 0.17, H + 0.30), "lock", bevel=0.03, lid=True)

    # The underside: four planks stepped in tone, brightest beside the hinge, as if lit from inside the chest.
    y0, y1 = -hd + 0.15, hd - 0.15
    count = 4
    for i in range(count):
        ya = y0 + (y1 - y0) * i / count + 0.018
        yb = y0 + (y1 - y0) * (i + 1) / count - 0.018
        b.box(f"LidUnder{i}", (-hw + 0.15, hw - 0.15), (ya, yb), (H + 0.015, H + 0.05), f"under{i}", bevel=0, lid=True)
    b.box("LidUnderLines", (-hw + 0.14, hw - 0.14), (y0 - 0.01, y1 + 0.01), (H + 0.022, H + 0.05), "gap", bevel=0, lid=True)

    if gems:
        # A stud on each middle strap, standing out along the arc's normal.
        for i, sx in enumerate((-0.55, 0.55)):
            for k, a in enumerate((math.pi * 0.20, math.pi * 0.46)):
                y = -(ry + 0.05) * math.cos(a)
                z_ = H + 0.05 + (rz + 0.01) * math.sin(a)
                nrm = (0, -math.cos(a) / (ry + 0.05), math.sin(a) / (rz + 0.01))
                b.gem(f"LidGem{i}{k}", (sx, y, z_), 0.125, "gem_alt", normal=nrm, lid=True)


def build_lock(b, gems):
    hd = D / 2
    y = -hd - 0.085
    # The plate on the body.
    b.box("LockPlate", (-0.29, 0.29), (y, -hd + 0.02), (0.36, 0.98), "lock", bevel=0.04, flare=True)
    if gems:
        b.gem("LockGem", (0, y - 0.005, 0.67), 0.20, "gem", depth=0.45)
    else:
        # A keyhole: round top, narrow foot.
        n = 16
        cx, cz, r = 0.0, 0.74, 0.085
        yk = y - 0.012
        ring = [(cx + r * math.cos(2 * math.pi * i / n), yk, cz + r * math.sin(2 * math.pi * i / n)) for i in range(n)]
        verts = ring + [(cx + r * math.cos(2 * math.pi * i / n), yk + 0.02, cz + r * math.sin(2 * math.pi * i / n)) for i in range(n)]
        faces = [tuple(range(n)), tuple(reversed(range(n, 2 * n)))]
        for i in range(n):
            j = (i + 1) % n
            faces.append((j, i, i + n, j + n))
        b.mesh("KeyholeRound", verts, faces, "gap", bevel=0)
        b.box("KeyholeFoot", (-0.05, 0.05), (yk, yk + 0.02), (0.50, 0.74), "gap", bevel=0)


def build_glow(b, scene, mats):
    """The light pool: a flat disc just under the rim, seen only when the lid is open."""
    hw, hd = W / 2 - WALL - 0.02, D / 2 - WALL - 0.02
    z = H - 0.14
    me = bpy.data.meshes.new("Glow")
    me.from_pydata([(-hw, -hd, z), (hw, -hd, z), (hw, hd, z), (-hw, hd, z)], [], [(0, 1, 2, 3)])
    me.update()
    ob = bpy.data.objects.new("Glow", me)
    scene.collection.objects.link(ob)
    me.materials.append(mats["glow"])
    return ob


def add_camera_and_light(scene):
    cam = bpy.data.cameras.new("Cam")
    cam.type = "ORTHO"
    cam.ortho_scale = 4.65
    obj = bpy.data.objects.new("Cam", cam)
    scene.collection.objects.link(obj)
    target = Vector((0.159, 0.152, 1.62))
    az, el = math.radians(23), math.radians(23)
    d = Vector((math.sin(az) * math.cos(el), -math.cos(az) * math.cos(el), math.sin(el)))
    obj.location = target + d * 12
    obj.rotation_euler = d.to_track_quat("Z", "Y").to_euler()
    scene.camera = obj

    sun = bpy.data.lights.new("Sun", "SUN")
    sun.energy = math.pi
    sun.angle = math.radians(2)
    sun.use_shadow = True
    if hasattr(sun, "shadow_buffer_bias"):
        sun.shadow_buffer_bias = 0.02
    s = bpy.data.objects.new("Sun", sun)
    scene.collection.objects.link(s)
    L = Vector((-0.42, -0.50, 0.76)).normalized()
    s.rotation_euler = L.to_track_quat("Z", "Y").to_euler()


def setup_freestyle(scene):
    scene.render.use_freestyle = True
    scene.render.line_thickness_mode = "ABSOLUTE"
    scene.render.line_thickness = 1.0
    vl = scene.view_layers[0]
    vl.use_freestyle = True
    fs = vl.freestyle_settings
    fs.mode = "EDITOR"
    fs.crease_angle = math.radians(120)
    fs.as_render_pass = False
    ls = fs.linesets.new("Lines") if len(fs.linesets) == 0 else fs.linesets[0]
    ls.select_silhouette = True
    ls.select_border = True
    ls.select_contour = True
    ls.select_external_contour = True
    ls.select_crease = True
    ls.select_edge_mark = False
    ls.select_material_boundary = False
    ls.select_by_visibility = True
    ls.visibility = "VISIBLE"
    style = ls.linestyle or bpy.data.linestyles.new("Style")
    ls.linestyle = style
    style.color = tuple(linear(c / 255) for c in OUTLINE)
    style.alpha = 1.0
    style.thickness = LINE_PX
    style.caps = "ROUND"
    style.chaining = "PLAIN"
    return ls


# ─── Post: thick sticker outline, 2x shrink, written with numpy only ─────────


def load_pixels(path):
    img = bpy.data.images.load(path, check_existing=False)
    img.alpha_mode = "STRAIGHT"
    w, h = img.size
    buf = np.empty(w * h * 4, dtype=np.float32)
    img.pixels.foreach_get(buf)
    bpy.data.images.remove(img)
    return buf.reshape(h, w, 4)  # row 0 is the bottom


def save_pixels(arr, path):
    h, w = arr.shape[:2]
    img = bpy.data.images.new("out", w, h, alpha=True, float_buffer=False)
    img.alpha_mode = "STRAIGHT"
    img.colorspace_settings.name = "sRGB"
    img.pixels.foreach_set(arr.reshape(-1).astype(np.float32))
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    bpy.data.images.remove(img)


def dilate(mask, r):
    """Round dilation; padded first so the FFT's wrap-around cannot paint the far edge of the frame."""
    pad = int(r) + 4
    m = np.pad(mask, pad)
    h, w = m.shape
    ys, xs = np.ogrid[: h, : w]
    dx = np.minimum(xs, w - xs)
    dy = np.minimum(ys, h - ys)
    disc = (dx * dx + dy * dy <= r * r).astype(np.float32)
    conv = np.fft.irfft2(np.fft.rfft2(m) * np.fft.rfft2(disc), s=m.shape)
    return np.clip(conv[pad:-pad, pad:-pad], 0, 1)


def finish(raw_path, final_path):
    p = load_pixels(raw_path)
    h, w = p.shape[:2]
    a = p[..., 3]
    # Grow the alpha into the sticker outline, a little anti-aliased by the shrink below.
    r = OUTER_OUTLINE_PX * (w // FINAL)
    grown = dilate((a > 0.5).astype(np.float32), r)
    grown = (grown > 0.5).astype(np.float32)
    # Composite the render over the outline, premultiplied.
    col = np.asarray(OUTLINE, dtype=np.float32) / 255.0
    pm_rgb = p[..., :3] * a[..., None] + col * (grown * (1 - a))[..., None]
    pm_a = a + grown * (1 - a)
    # 2x box shrink.
    f = w // FINAL
    def shrink(c):
        return c.reshape(h // f, f, w // f, f).mean(axis=(1, 3))
    out_rgb = np.dstack([shrink(pm_rgb[..., i]) for i in range(3)])
    out_a = shrink(pm_a)
    safe = np.maximum(out_a, 1e-4)[..., None]
    straight = np.clip(out_rgb / safe, 0, 1)
    straight = np.where((out_a < 1 / 255)[..., None], col, straight)
    save_pixels(np.dstack([straight, out_a]), final_path)
    # Report the opaque bounding box, top-left origin, so the UI can crop icons with ImageRect.
    ys, xs = np.where(out_a > 0.02)
    top = FINAL - 1 - ys.max()
    bottom = FINAL - 1 - ys.min()
    return (int(xs.min()), int(top), int(xs.max()), int(bottom))


def render_one(colourway, state, raw_dir):
    scene = reset()
    tones = COLOURWAYS[colourway]
    mats = {k: toon_material(k, v) for k, v in tones.items() if v and k != "under"}
    for i, hex_string in enumerate(tones["under"]):
        mats[f"under{i}"] = flat_material(f"under{i}", hex_string)
    mats["glow"] = glow_material("glow")
    b = Builder(mats, scene)
    gems = tones["gem"] is not None
    build_body(b)
    build_lid(b, gems)
    build_lock(b, gems)
    glow = build_glow(b, scene, mats)

    # The hinge sits on the back edge of the rim; the lid swings about it.
    hinge = bpy.data.objects.new("LidHinge", None)
    hinge.location = (0, D / 2, H + 0.02)
    scene.collection.objects.link(hinge)
    bpy.context.view_layer.update()
    inverse = hinge.matrix_world.inverted()
    for part in b.lid_parts:
        part.parent = hinge
        part.matrix_parent_inverse = inverse
    hinge.rotation_euler = (math.radians(OPEN_DEGREES if state == "Open" else 0.0), 0, 0)
    glow.hide_render = state != "Open"

    add_camera_and_light(scene)
    setup_freestyle(scene)
    raw = os.path.join(raw_dir, f"raw_{colourway}_{state}.png")
    scene.render.filepath = raw
    bpy.ops.render.render(write_still=True)
    final = os.path.join(OUT, f"Chest_{colourway}_{state}.png")
    box = finish(raw, final)
    print(f"Chest_{colourway}_{state}: bbox(left,top,right,bottom)={box}")
    return box


def main():
    os.makedirs(OUT, exist_ok=True)
    raw_dir = os.environ.get("VW_CHEST_RAW") or tempfile.mkdtemp(prefix="vw_chest_")
    os.makedirs(raw_dir, exist_ok=True)
    only = os.environ.get("VW_CHEST_ONLY")
    for colourway in COLOURWAYS:
        for state in ("Closed", "Open"):
            if only and only != f"{colourway}_{state}":
                continue
            render_one(colourway, state, raw_dir)


main()
