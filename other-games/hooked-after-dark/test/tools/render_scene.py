"""Render the game's actual environment layout in Blender (a 'see what the code builds' check).

  luau test/tools/dump_scene.luau > /tmp/scene.txt          (mock engine dumps parts/assets/terrain)
  blender -b -P test/tools/render_scene.py -- /tmp/scene.txt art/env [views...]

Coordinates: Roblox (x, y-up, z) -> Blender (x, -z, y). Assets come from assets/HookedAssets.glb,
recentred to their bounding box like Roblox MeshParts, and scaled to the Size the game gave them.
This is not Roblox's renderer — it shows layout, scale, water coverage and clipping."""
import sys, os, math
sys.path.insert(0, "/tmp/blender_py312")
import bpy, bmesh
from mathutils import Matrix, Vector

argv = sys.argv[sys.argv.index("--") + 1:]
SCENE, OUTDIR = argv[0], argv[1]
ONLY = set(argv[2:])
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
PACK = os.path.join(ROOT, "assets", "HookedAssets.glb")
os.makedirs(OUTDIR, exist_ok=True)

C = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))  # roblox -> blender
CI = C.inverted()

def rb(x, y, z):
    return Vector((x, -z, y))

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene

# ---------------------------------------------------------------- materials
_mats = {}
def mat(name, rgb, alpha=1.0, emit=0.0, rough=0.7, transmission=0.0):
    key = (name, tuple(round(c, 3) for c in rgb), alpha, emit)
    if key in _mats:
        return _mats[key]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Roughness"].default_value = rough
    if alpha < 1:
        b.inputs["Alpha"].default_value = alpha
        m.blend_method = "BLEND"
    if emit > 0:
        b.inputs["Emission Color"].default_value = (*rgb, 1)
        b.inputs["Emission Strength"].default_value = emit
    if transmission > 0:
        b.inputs["Transmission Weight"].default_value = transmission
    _mats[key] = m
    return m

def srgb(c):
    return ((c / 255) ** 2.2)

TERRAIN_COLORS = {
    "Grass": (95, 165, 70), "Sand": (225, 205, 150), "Mud": (70, 58, 45), "Ground": (120, 90, 60),
    "Rock": (150, 148, 145), "Basalt": (55, 55, 60), "Slate": (100, 100, 105), "Air": (40, 40, 45),
    "Cobblestone": (150, 140, 130), "LeafyGrass": (80, 150, 60),
}

# ---------------------------------------------------------------- parse
parts, assets, cols = [], [], {}
for line in open(SCENE):
    f = line.rstrip("\n").split("|")
    if f[0] in ("P", "M"):
        rec = {"name": f[1], "shape": f[2], "size": tuple(map(float, f[3:6])), "cf": list(map(float, f[6:18])),
               "color": tuple(map(float, f[18:21])), "transparency": float(f[21]), "material": f[22]}
        (assets if f[0] == "M" else parts).append(rec)
    elif f[0] == "T":
        cols[(int(f[1]), int(f[2]))] = (float(f[3]), f[4], f[5] == "1")

def world_matrix(cf, scale_rb=(1, 1, 1)):
    px, py, pz = cf[0:3]
    R = Matrix((cf[3:6], cf[6:9], cf[9:12]))
    Rb = C @ R @ CI
    S = Matrix.Diagonal((scale_rb[0], scale_rb[2], scale_rb[1]))  # local roblox (x,y,z) -> blender (x,z,y)
    M = (Rb @ S).to_4x4()
    M.translation = rb(px, py, pz)
    return M

# ---------------------------------------------------------------- terrain + water
def build_terrain():
    xs = sorted({k[0] for k in cols}); zs = sorted({k[1] for k in cols})
    mesh = bpy.data.meshes.new("Terrain"); bm = bmesh.new()
    verts = {}
    for x in xs:
        for z in zs:
            top, m, _ = cols[(x, z)]
            if top < -900:
                top = -60
            verts[(x, z)] = bm.verts.new(rb(x, top, z))
    bm.verts.ensure_lookup_table()
    color_layer = bm.loops.layers.color.new("col")
    for i in range(len(xs) - 1):
        for j in range(len(zs) - 1):
            ks = [(xs[i], zs[j]), (xs[i + 1], zs[j]), (xs[i + 1], zs[j + 1]), (xs[i], zs[j + 1])]
            face = bm.faces.new([verts[k] for k in ks])
            # colour each quad by its highest corner (so cliff faces take the cliff's material)
            hi = max(ks, key=lambda k: cols[k][0])
            c = TERRAIN_COLORS.get(cols[hi][1], (200, 0, 200))
            for loop in face.loops:
                loop[color_layer] = (srgb(c[0]), srgb(c[1]), srgb(c[2]), 1)
    bm.to_mesh(mesh); bm.free()
    obj = bpy.data.objects.new("Terrain", mesh); scene.collection.objects.link(obj)
    m = bpy.data.materials.new("TerrainMat"); m.use_nodes = True
    attr = m.node_tree.nodes.new("ShaderNodeVertexColor"); attr.layer_name = "col"
    m.node_tree.links.new(attr.outputs["Color"], m.node_tree.nodes["Principled BSDF"].inputs["Base Color"])
    m.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.95
    obj.data.materials.append(m)
    for p in obj.data.polygons:
        p.use_smooth = True
    # water surface where the terrain really has water
    wm = bpy.data.meshes.new("Water"); bm = bmesh.new()
    for (x, z), (_, _, water) in cols.items():
        if water:
            q = [bm.verts.new(rb(x + dx, 0, z + dz)) for dx, dz in ((-2, -2), (2, -2), (2, 2), (-2, 2))]
            bm.faces.new(q)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.01)
    bm.to_mesh(wm); bm.free()
    wo = bpy.data.objects.new("Water", wm); scene.collection.objects.link(wo)
    wo.data.materials.append(mat("Water", (srgb(30), srgb(120), srgb(140)), alpha=0.78, rough=0.05))

# ---------------------------------------------------------------- parts
def prim(shape):
    if shape == "Ball":
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.5, segments=16, ring_count=8)
    elif shape == "Cylinder":  # roblox cylinder axis = X
        bpy.ops.mesh.primitive_cylinder_add(radius=0.5, depth=1, vertices=16, rotation=(0, math.pi / 2, 0))
        bpy.ops.object.transform_apply(rotation=True)
    elif shape == "Wedge":  # low edge at the front (-Z), high edge at the back (+Z) in roblox axes
        mesh = bpy.data.meshes.new("wedge")
        v = [rb(-.5, -.5, -.5), rb(.5, -.5, -.5), rb(.5, -.5, .5), rb(-.5, -.5, .5), rb(-.5, .5, .5), rb(.5, .5, .5)]
        mesh.from_pydata([tuple(x) for x in v], [], [(0, 1, 2, 3), (3, 2, 5, 4), (0, 4, 5, 1), (0, 3, 4), (1, 5, 2)])
        o = bpy.data.objects.new("Wedge", mesh); scene.collection.objects.link(o)
        return o
    else:
        bpy.ops.mesh.primitive_cube_add(size=1)
    return bpy.context.active_object

def build_parts():
    for p in parts:
        if p["shape"] == "MeshPart":
            continue
        o = prim(p["shape"])
        o.name = p["name"]
        o.matrix_world = world_matrix(p["cf"], p["size"])
        neon = p["material"] == "Neon"
        o.data.materials.append(mat(p["name"], tuple(srgb(c * 255) for c in p["color"]), alpha=1 - p["transparency"], emit=3 if neon else 0, rough=0.1 if p["material"] in ("Glass", "SmoothPlastic") else 0.7))

# ---------------------------------------------------------------- assets
def build_assets():
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=PACK)
    lib = {}
    for o in list(bpy.data.objects):
        if o in before or o.type != "MESH":
            continue
        # recentre to the bounding box, like a Roblox MeshPart
        bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active = o
        bpy.ops.object.origin_set(type="ORIGIN_GEOMETRY", center="BOUNDS")
        o.location = (0, 0, 0)
        o.hide_render = True; o.hide_viewport = True
        lib[o.name] = o
    missing = set()
    for a in assets:
        src = lib.get(a["name"])
        if not src:
            missing.add(a["name"]); continue
        d = src.dimensions  # blender (x, y, z) == roblox (x, z, y)
        base_rb = (d.x, d.z, d.y)
        s = tuple(a["size"][i] / max(base_rb[i], 1e-4) for i in range(3))
        inst = src.copy(); inst.hide_render = False; inst.hide_viewport = False
        scene.collection.objects.link(inst)
        inst.matrix_world = world_matrix(a["cf"], s)
        if a["name"] == "Aquarium_Glass":
            inst.data = src.data.copy(); inst.data.materials.clear()
            inst.data.materials.append(mat("TankGlass", (0.75, 0.9, 1.0), alpha=0.25, rough=0.05))
    if missing:
        print("missing assets:", sorted(missing))

# ---------------------------------------------------------------- lights, sky, cameras
def setup_world():
    w = bpy.data.worlds.new("Sky"); scene.world = w; w.use_nodes = True
    bg = w.node_tree.nodes["Background"]
    bg.inputs["Color"].default_value = (0.45, 0.65, 0.95, 1); bg.inputs["Strength"].default_value = 0.9
    sun = bpy.data.lights.new("Sun", "SUN"); sun.energy = 3.2; sun.angle = 0.1
    so = bpy.data.objects.new("Sun", sun); so.rotation_euler = (math.radians(50), 0, math.radians(35)); scene.collection.objects.link(so)
    scene.render.engine = "CYCLES"; scene.cycles.device = "CPU"; scene.cycles.samples = 24
    scene.cycles.use_denoising = False; scene.cycles.max_bounces = 3
    scene.render.resolution_x, scene.render.resolution_y = 1280, 720
    scene.view_settings.view_transform = "Standard"

VIEWS = {
    "overview": ((60, 150, -190), (0, 0, 70), 35),
    "dock": ((34, 22, -26), (0, 3, 40), 45),
    "sinkhole": ((70, 70, 10), (0, -8, 84), 40),
    "plaza": ((0, 22, -78), (0, 6, -24), 50),
    "waterfall": ((90, 120, -110), (178, 150, 40), 40),
    "waterfall_base": ((120, 26, -30), (170, 20, 60), 40),
    "plot": ((-95, 34, -45), (-95, 6, -92), 50),
    "ramp": ((16, 9, -30), (0, 4.5, -12), 40),
    "shore": ((-60, 14, -24), (0, 0, 10), 32),
}

def render(name):
    (cx, cy, cz), (tx, ty, tz), lens = VIEWS[name]
    cam_data = bpy.data.cameras.new(name); cam_data.lens = lens; cam_data.clip_end = 5000
    cam = bpy.data.objects.new(name, cam_data); scene.collection.objects.link(cam)
    cam.location = rb(cx, cy, cz)
    cam.rotation_euler = (rb(tx, ty, tz) - cam.location).to_track_quat("-Z", "Y").to_euler()
    scene.camera = cam
    scene.render.filepath = os.path.join(OUTDIR, f"env_{name}.png")
    bpy.ops.render.render(write_still=True)
    print("rendered", name)

setup_world()
build_terrain()
build_parts()
build_assets()
for v in VIEWS:
    if not ONLY or v in ONLY:
        render(v)
