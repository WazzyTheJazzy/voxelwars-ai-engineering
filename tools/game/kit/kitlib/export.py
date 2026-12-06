"""kitlib.export: Export: the piece digest, Blender objects in the export pose, FBX, the atlas material, the FBX read-back check,
and the frozen-file hashes.

Moved verbatim from tools/models/make_gear.py (Slice 8a); the byte-identical proof is tools/kit/proof_gear.py."""
import hashlib
import os
import re

import bpy
import numpy as np
from .rig import GAME, rb_to_bl
from .geom import seat_verts, vertex_normals, weld_normals

CENTRE_TOL = 0.02


# Frozen files (check 1): sha1 before and after, the run stops if one changed.
FROZEN_GLOBS = [
    ("art/world", r"^(world_atlas(_\d)?\.png|batch-\d+\.fbx|fix-[\w-]+\.fbx)$"),
    ("art/models", r"^batch-\d+\.fbx$"),
    ("art/icons", r"^(atlas-v3\.png|atlas-v4\.png|icons-v4\.json)$"),
    ("art/blender", r"^vw_anim\.blend$"),
    ("art/anim", r"^clips\.json$"),
    ("src-mirror/ReplicatedStorage/Shared", r"^AnimationData\.luau$"),
]


def sha1_file(path):
    h = hashlib.sha1()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def frozen_hashes():
    out = {}
    for folder, pat in FROZEN_GLOBS:
        d = os.path.join(GAME, folder)
        for name in sorted(os.listdir(d)):
            if re.match(pat, name):
                out[folder + "/" + name] = sha1_file(os.path.join(d, name))
    return out


def piece_digest(P):
    h = hashlib.sha1()
    for p in seat_verts(P):
        h.update(("%.5f,%.5f,%.5f;" % (p.x, p.y, p.z)).encode())
    for f, corners in zip(P.f, P.uv):
        h.update(str(f).encode())
        for c in corners:
            h.update(("%.6f,%.6f;" % c).encode())
    return h.hexdigest()


def to_object(P, material, weld=False, name=None):
    """The piece in its seat frame, in the export pose."""
    me = bpy.data.meshes.new((name or P.key) + (".weld" if weld else ""))
    me.from_pydata([rb_to_bl(p) for p in seat_verts(P)], [], [list(f) for f in P.f])
    if me.validate(verbose=False):
        raise RuntimeError("%s: the mesh needed repair (a degenerate face)" % P.key)
    me.update()
    layer = me.uv_layers.new(name="UVMap")
    layer.data.foreach_set("uv", [c for corners in P.uv for corner in corners for c in corner])
    me.shade_smooth()
    normals = weld_normals(P) if weld else vertex_normals(P)
    me.normals_split_custom_set_from_vertices([rb_to_bl(n) for n in normals])
    me.materials.append(material)
    return bpy.data.objects.new(name or P.key, me)


def export_fbx(objects, path):
    bpy.ops.object.select_all(action="DESELECT")
    for ob in objects:
        ob.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]
    bpy.ops.export_scene.fbx(
        filepath=path, use_selection=True, object_types={"MESH"},
        apply_unit_scale=True, global_scale=1.0, apply_scale_options="FBX_SCALE_ALL",
        axis_forward="-Z", axis_up="Y", bake_space_transform=True,
        mesh_smooth_type="FACE", use_tspace=False, use_triangles=True, use_mesh_modifiers=False,
        add_leaf_bones=False, bake_anim=False, path_mode="STRIP", embed_textures=False,
    )
    bpy.ops.object.select_all(action="DESELECT")


def atlas_material(name, image, plastic=True):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    m.use_backface_culling = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    if plastic:
        s = nt.nodes.new("ShaderNodeBsdfPrincipled")
        s.inputs["Roughness"].default_value = 0.55
        s.inputs["Specular IOR Level"].default_value = 0.4
        col = s.inputs["Base Color"]
    else:
        s = nt.nodes.new("ShaderNodeBsdfDiffuse")
        col = s.inputs["Color"]
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = image
    tex.interpolation = "Linear"
    tex.extension = "EXTEND"
    nt.links.new(tex.outputs["Color"], col)
    nt.links.new(s.outputs[0], out.inputs[0])
    return m


def lua_vec(v):
    return "{ %s }" % ", ".join(("%.4f" % x).rstrip("0").rstrip(".") if abs(x) > 1e-9 else "0" for x in v)


def reimport_check(path, manifest_rows):
    """Check 4: a clean Blender reads gear-2.fbx back: 23 meshes, names equal keys, sizes equal the manifest +-0.01, box
    centres in the filed frame equal the manifest +-0.02 (a mirrored export fails here)."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=path)
    got = {}
    for ob in bpy.data.objects:
        if ob.type != "MESH":
            continue
        dg = bpy.context.evaluated_depsgraph_get()
        me = ob.evaluated_get(dg).to_mesh()
        pts = np.array([tuple(ob.matrix_world @ v.co) for v in me.vertices])
        tris = sum(len(p.vertices) - 2 for p in me.polygons)
        ob.evaluated_get(dg).to_mesh_clear()
        rb = np.stack([pts[:, 0], pts[:, 2], -pts[:, 1]], axis=1)
        lo, hi = rb.min(axis=0), rb.max(axis=0)
        got[ob.name] = {"size": (hi - lo).tolist(), "centre": ((hi + lo) / 2).tolist(), "tris": tris}
    rows = {r["key"]: r for r in manifest_rows}
    problems = []
    if sorted(got) != sorted(rows):
        problems.append("names: %s" % sorted(set(got) ^ set(rows)))
    for key, g in got.items():
        if key not in rows:
            continue
        r = rows[key]
        ds = max(abs(a - b) for a, b in zip(g["size"], r["size"]))
        dc = max(abs(a - b) for a, b in zip(g["centre"], r["centre"]))
        if ds > 0.01:
            problems.append("%s size %s vs %s" % (key, [round(v, 3) for v in g["size"]], r["size"]))
        if dc > CENTRE_TOL:
            problems.append("%s centre %s vs manifest %s" % (key, [round(v, 3) for v in g["centre"]], r["centre"]))
        if g["tris"] != r["tris"]:
            problems.append("%s tris %d vs %d" % (key, g["tris"], r["tris"]))
        g["sizeDelta"], g["centreDelta"] = round(ds, 4), round(dc, 4)
    for key in ("Gear_Knight_Pauldron", "Gear_Forager_LeafMantle"):
        if key in got and got[key]["centre"][0] < 0.05:
            problems.append("%s centre x %.3f: a mirrored export" % (key, got[key]["centre"][0]))
    return {"meshes": len(got), "problems": problems, "pieces": got}
