"""VoxelWars rendered icon atlas: the flat pixel atlas's exact grid, every cell a three-quarter render. One id swap replaces the pixel art.

Run after make_voxels.py and author_clips.py:
  "C:\\Program Files\\Blender Foundation\\Blender 5.1\\blender.exe" --factory-startup --background --python-exit-code 1 --python tools/models/make_atlas.py
  python tools/models/atlas_proof.py
(--python-exit-code 1 before --python: without it Blender exits 0 on a Python traceback. The tool also turns any unexpected
error, in every mode, into exit 3 itself.)

Output (under art/icons/):
  atlas-v4.png       1024 x 1024, 64 px cells. The top half is atlas-v3.png's grid, the positions in Shared/IconRects.luau, and no cell there ever moves.
                     EXTRA keys, which v3 never had, fill its free cells and carry on below. Transparent background
  icons-v4.json      as icons-v3.json, plus what filled each cell
  atlas-v4-proof.png the labelled proof sheet (atlas_proof.py)

Each cell is one of:
  model   the voxel model named by the key (Cos_Head_X is Head_X, Cos_Cape_X is CapeMesh_X, seen from its back)
  rig     Skin, Hair, Eyes and Class keys have no voxel model: the existing rig from art/blender/vw_anim.blend, in the
          game's own skin, hair and eye art, through the same camera. A Class key is the upper body on the first frame of
          its Class_ clip, wearing the class's chest band, as the Classes cards do
  kept    a key with a glossy Theme.Icons row (UIKit shows that image, this cell is only its fallback), or a particle sprite
          with no model: Fx_Leaf, Fx_Confetti, Glow. The v3 pixels stay, byte for byte
  cube    a block with no voxel mesh: a plain cube with the world's own colour map on its faces, the block's top face and tint, as Shared/BlockCube.BuildTextured draws it

Same light and the same camera angle as the contact sheets. Rendered at 4x and box-filtered down.

VW_ATLAS_ONLY=<key,key> re-renders just those cells into the existing atlas-v4.png and proves no other cell moved.

VW_ATLAS_GEAR=1 (class gear, architecture-gear.md section 3) writes art/icons/atlas-v5.png, icons-v5.json and
atlas-v5-proof.png. It starts from atlas-v4.png and re-renders only the 8 Class_ cells: the same rig on frame 0 of its
Class_ clip, now wearing the class's pieces from art/gear/gear.blend at the gear manifest's offsets (the studs-to-units
factor measured from the rig's Torso, 2.25 studs tall), head piece on, no held item. atlas-v4.png is never written, and
the run stops if any other cell of v5 differs from v4 by a byte.
R2 (kit-quality gear): each piece takes its own sheet (gear_atlas_1.png or _2, the manifest's `sheet`), and a class with a
CardClips row (the Knight: Class_Knight_Card) is posed on frame 0 of that clip, baked on this rig by make_gear.py's recipe
(author_clips.py's own functions, never its main()).

VW_ATLAS_WEAR=1 (Release 2 Slice 10, decision 17 of reports/v1/roblox-architect-wardrobe-s10.md) writes atlas-v6.png,
icons-v6.json and atlas-v6-proof.png into art/icons/ (VW_ATLAS_OUT=<folder> writes them there instead, for a test). It
starts from atlas-v5.png, which it never writes, and changes exactly 46 named cells:
  - the 12 live Cos_Head_ and Cos_Cape_ cells, re-rendered at their v5 positions from the kit models;
  - 26 new wear cells (Cos_<Cosmetics id> of every other wear group, by the key map of architecture-kit.md section 8);
  - the 8 Kit title cells (Cos_Title_Scrapper .. Cos_Title_Bulwark).
A wear cell renders art/kit/wear/<family>/items/<group>.fbx with its own items/<group>.png (each checked against the
manifest's pngSha1), the _Glow meshes as an emission (Neon), in the cells' own light and angle. A hat is seen alone from the
front; a cape alone from its back (its outside, as the CapeMesh_ cells); an outfit on the rig in rest pose, in its class's
skin, as a bust: head, torso and arms wearing the outfit's Torso, ArmL and ArmR pieces, as the Class_ and Cos_Skin_ cells
(head to feet left the outfit a third of the cell wide at 64 px). A Kit title is the Starter title's ribbon
(make_voxels.banner, the same palette cell shading, from an in-memory palette: make_voxels' frozen.json is never touched)
in the class's colour (its MetaConfig Look band) with the
class's own glyph (KIT_GLYPHS) in the Starter's gold, or in the ribbon's deep shade where gold would not read on it
(contrast below KIT_GOLD_CONTRAST). Cos_Title_Starter is drawn the same way as a control and must match its v5 cell.
The new cells take the free cells after v5's last used one, in reading order: the wear keys in manifest order (hats,
capes, outfits), then the titles in class order. A later key goes after them; these never move.
The run stops, writing nothing, if: the 46 are not 12 + 26 + 8; a new cell is not empty in v5 or overlaps another; an item
file is not the manifest's; any pixel outside the 46 cells differs from v5 (checked before writing, and again on the file
read back); or atlas-v5.png changed (its sha1 is checked again before the first write).
The mode runs only with VW_ATLAS_WEAR=1 exactly (empty is unset); any other value stops (exit 2), and so do VW_ATLAS_KEYS
or VW_ATLAS_OUT without it, since the other modes would ignore them and write into art/icons.
VW_ATLAS_KEYS=<key,...> (Build Order E4 step 10, "that key only"): as VW_ATLAS_ONLY does for v4, it starts from the
atlas-v6.png and icons-v6.json already at the target, renders only the named cells (each one of the 46) into them, and stops
unless every named cell changed and every other pixel is the existing file's (and, outside the 46, v5's). The other cells are
never re-rendered, so a renderer update between runs cannot move them.
The freeze (decision 3; uploaded-wear.json in art/kit/wear): writing into art/icons, a top-level IconAtlasV6 entry freezes
atlas-v6.png by its pixel sha1 ("sha1": the sha1 of the RGBA pixels top down, the "pixel sha1" this run prints, as
IconAtlasV5's in art/gear/uploaded-gear.json). A run whose pixels differ stops (exit 2), as does an entry with no sha1 or
whose file is not art/icons/atlas-v6.png. A VW_ATLAS_KEYS redo therefore needs the Game Master to move the entry under
"retired" first ({"retired": {"IconAtlasV6": [...]}}, id and sha1 kept); the redo then starts only from the file whose
pixels are the newest retired sha1, the uploaded one. Once IconAtlasV6 is retired (no top-level entry, a retired history),
a run into art/icons without VW_ATLAS_KEYS stops (exit 2): every cell not named keeps the uploaded pixels. VW_ATLAS_ONLY or
VW_ATLAS_GEAR set with VW_ATLAS_WEAR=1 stops too (exit 2), since the wear mode would ignore them. An output elsewhere
(VW_ATLAS_OUT, a test) is not frozen.
The three files are staged as sibling .part files and replace the targets only after every check passed, in this order:
the proof, icons-v6.json, then atlas-v6.png last, so a replace that fails (a viewer holding the proof open) leaves the
atlas the run started from and the same run can simply be repeated.
Exit codes (VW_ATLAS_WEAR): 0 written, 2 a stop (nothing written), 3 an unexpected error (nothing written unless it came
during the final three replaces; atlas-v6.png is replaced only if the other two were).

FX mode (Release 2 Slice 12, decision 10 and Build Order step 2 of reports/v1/roblox-architect-slice12-loot.md): run by
plain Python, not Blender, with one flag. The work is in tools/models/atlas_fx.py (its docstring has the contract):
  python tools/models/make_atlas.py --fx      atlas-v7.png and icons-v7.json (atlas-v6 plus the 21 Slice 11 effect
                                              cells), the contact sheet in reports/v1/wardrobe-art/s12-atlas-v7/,
                                              then --check
  python tools/models/make_atlas.py --check   proves v7 = v6 outside the 21 cells, icons-v7.json keeps every v6 entry,
                                              and the 21 cells are distinct (read only)
  python tools/models/make_atlas.py --sheet   the contact sheet only, from the written atlas-v7.png
Exit codes: 0 done / PASS, 1 a check failed, 2 a stop (nothing written), 3 an unexpected error. atlas-v6.png and
icons-v6.json are never written. Under Blender (bpy loaded) these flags are not read and the modes above run as before.
"""
import json
import math
import os
import re
import sys
import tempfile

if __name__ == "__main__" and "bpy" not in sys.modules:  # plain Python: the FX mode (no Blender needed)
    sys.dont_write_bytecode = True
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import atlas_fx

    raise SystemExit(atlas_fx.main(sys.argv[1:]))

import bpy
import numpy as np
from mathutils import Matrix, Vector

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.normpath(os.path.join(HERE, "..", ".."))
ICONS = os.path.join(GAME, "art", "icons")
ATLAS_V3 = os.path.join(ICONS, "atlas-v3.png")
ATLAS_V4 = os.path.join(ICONS, "atlas-v4.png")
JSON_V4 = os.path.join(ICONS, "icons-v4.json")
SHARED = os.path.join(GAME, "src-mirror", "ReplicatedStorage", "Shared")
BLEND = os.path.join(GAME, "art", "blender", "vw_anim.blend")
SKINS = os.path.join(GAME, "art", "skins", "upload")
META = os.path.join(SHARED, "MetaConfig.luau")

CELL = 64
SS = 4  # render at 4x
AZ, EL = 32, 26  # the contact sheets' angle
MARGIN = 0.9  # share of the cell the render may fill
PARTS = ["Torso", "Head", "RightArm", "LeftArm", "RightLeg", "LeftLeg"]
BFACES = ["+X", "-X", "+Y", "-Y", "+Z", "-Z"]
KEPT_SPRITES = {"Fx_Leaf", "Fx_Confetti", "Glow"}
ATLAS_HEIGHT = 1024
TEX_V2 = os.path.join(GAME, "art", "textures", "v2", "512")
BLOCKS = os.path.join(SHARED, "Blocks.luau")
# Keys with no cell in atlas-v3: the 15 with a pixel row in Theme.Icons (these get their cell from the model), then the blocks with no voxel mesh.
EXTRA_MODELS = [
    "Item_Clay", "Item_Glass", "Item_EndStone", "Item_Obsidian", "Item_Cobble", "Item_IronSword", "Item_DiamondSword", "Item_IronPickaxe",
    "Item_DiamondPickaxe", "Item_DiamondShovel", "Item_DiamondArmor", "Item_Knife", "Item_Gun", "Cos_Cape_Starter", "Cos_Title_Starter",
]
CUBE_BLOCKS = ["Grass", "Dirt", "Stone", "Sand", "Gravel", "Snow", "Planks", "Brick", "Quartz", "Leaves", "Log", "Bed", "Chest", "Bedrock", "TNT", "Barrier"]
EXTRA_KEYS = EXTRA_MODELS + ["Item_" + b for b in CUBE_BLOCKS]
EXTRA_FROM = (704, 448)  # v3's first free cell; everything before it is taken
STRIP_ORDER = ["Left", "Right", "Back", "Front", "Top", "Bottom"]  # the hair strip's cells: BFACES in Roblox names
FACE_NAMES = dict(zip(BFACES, STRIP_ORDER))


def load_voxels():
    import importlib.util

    spec = importlib.util.spec_from_file_location("make_voxels", os.path.join(HERE, "make_voxels.py"))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


vox = load_voxels()


# ─── What goes where ─────────────────────────────────────────────────────────


def read_rects():
    """IconRects.luau is the grid. Checked against icons-v3.json, which atlas-v3.png was laid out from."""
    text = open(os.path.join(SHARED, "IconRects.luau"), encoding="utf-8").read()
    rects = {k: (int(x), int(y)) for k, x, y in re.findall(r"([A-Za-z_][A-Za-z0-9_]*) = \{ (\d+), (\d+) \}", text)}
    v3 = json.load(open(os.path.join(ICONS, "icons-v3.json"), encoding="utf-8"))
    for k, (x, y) in rects.items():
        if k in EXTRA_KEYS:
            continue
        a = v3["icons"][k]["atlas"]
        if (a["x"], a["y"]) != (x, y):
            raise RuntimeError(f"{k}: IconRects {x},{y} but icons-v3.json {a['x']},{a['y']}")
    return rects, v3


def extra_rects(rects):
    """EXTRA_KEYS in reading order from EXTRA_FROM. Fixed: once a row is in IconRects it has to stay where it is."""
    out = {}
    x, y = EXTRA_FROM
    taken = {p for k, p in rects.items() if k not in EXTRA_KEYS}
    for key in EXTRA_KEYS:
        if (x, y) in taken:
            raise RuntimeError(f"{key}: cell {x},{y} is taken")
        if key in rects and rects[key] != (x, y):
            raise RuntimeError(f"{key}: IconRects {rects[key]} but the atlas has it at {x},{y}")
        out[key] = (x, y)
        x += CELL
        if x >= 1024:
            x, y = 0, y + CELL
    if y + CELL > ATLAS_HEIGHT:
        raise RuntimeError("atlas full")
    return out


def block_faces(block):
    """(colour map path or None, top face path or None, tint or None), as Blocks.luau and BlockCube.BuildTextured give them."""
    text = open(BLOCKS, encoding="utf-8").read()
    if block == "Barrier":
        return None, None, None  # no variant: BuildTextured draws it in its plain Color, as a ghost
    side = os.path.join(TEX_V2, f"VW_{block}.png")
    m = re.search(r'Blocks\.' + block + r'\.TopFace = "(\w+)"', text)
    top = os.path.join(TEX_V2, m.group(1) + ".png") if m else None
    tint = None
    if block == "Leaves":
        h = re.search(r'Leaves = Color3\.fromHex\("#([0-9A-Fa-f]{6})"\)', text).group(1)
        tint = tuple(int(h[i : i + 2], 16) for i in (0, 2, 4))
    elif block == "Bed":
        tint = tuple(int(v) for v in re.search(r'"Bed",\s*\{ Color = Color3\.fromRGB\((\d+), (\d+), (\d+)\)', text).groups())
    return side, top, tint


def srgb_to_linear(v):
    v /= 255
    return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4


def cube_material(name, path, tint):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    d = nt.nodes.new("ShaderNodeBsdfDiffuse")
    d.inputs["Roughness"].default_value = 1.0
    if path is None:
        d.inputs["Color"].default_value = (0.8, 0.8, 0.82, 1)
    else:
        tex = nt.nodes.new("ShaderNodeTexImage")
        tex.image = bpy.data.images.load(path, check_existing=True)
        tex.image.colorspace_settings.name = "sRGB"
        tex.interpolation = "Linear"
        tex.extension = "EXTEND"
        if tint:
            m = nt.nodes.new("ShaderNodeMix")
            m.data_type = "RGBA"
            m.blend_type = "MULTIPLY"
            m.inputs[0].default_value = 1.0
            nt.links.new(tex.outputs["Color"], m.inputs[6])
            m.inputs[7].default_value = (*[srgb_to_linear(c) for c in tint], 1)  # a straight multiply on screen, as Texture.Color3
            nt.links.new(m.outputs[2], d.inputs["Color"])
        else:
            nt.links.new(tex.outputs["Color"], d.inputs["Color"])
    nt.links.new(d.outputs[0], out.inputs[0])
    return mat


def make_cube(scene, block):
    """A unit cube with its whole art on each face, image up on the sides. The sheets look at +Y and -X from above, so those and the top are what show."""
    side, top, tint = block_faces(block)
    s = 1.0
    verts = [(-s, -s, -s), (s, -s, -s), (s, s, -s), (-s, s, -s), (-s, -s, s), (s, -s, s), (s, s, s), (-s, s, s)]
    # Each face: corners from image bottom left, anticlockwise from outside.
    faces = [(0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7), (4, 5, 6, 7), (3, 2, 1, 0)]
    me = bpy.data.meshes.new("Cube_" + block)
    me.from_pydata(verts, [], faces)
    me.update()
    layer = me.uv_layers.new(name="UV")
    for poly in me.polygons:
        for corner, loop in zip(((0, 0), (1, 0), (1, 1), (0, 1)), poly.loop_indices):
            layer.data[loop].uv = corner
    me.materials.append(cube_material("CubeSide_" + block, side, tint))
    me.materials.append(cube_material("CubeTop_" + block, top or side, None if top else tint))
    for i, poly in enumerate(me.polygons):
        poly.material_index = 1 if i == 4 else 0
    ob = bpy.data.objects.new("Cube_" + block, me)
    scene.collection.objects.link(ob)
    return ob, top


def read_glossy():
    text = open(os.path.join(SHARED, "Theme.luau"), encoding="utf-8").read()
    block = text[text.index("local ICONS") : text.index("\n}", text.index("local ICONS"))]
    return set(re.findall(r'^\s*([A-Za-z_][A-Za-z0-9_]*) = "rbxassetid', block, re.M))


def class_rows():
    """Class id -> (skin id, chest band colour), as RigPreview.Clone dresses a class."""
    meta = open(META, encoding="utf-8").read()
    rows = {}
    for cid, skin, torso in re.findall(r'Id = "(\w+)",\s*Name = "\w+",\s*Desc = "[^"]*",.*?Look = \{\s*Skin = "(\w+)",\s*Torso = hex\("#([0-9A-Fa-f]{6})"\)', meta, re.S):
        rows[cid] = (skin, tuple(int(torso[i : i + 2], 16) for i in (0, 2, 4)))
    return rows


def model_for(key, models):
    if key in models:
        return [models[key]]
    if key.startswith("Cos_Head_"):
        return [models[key[4:]]]
    if key.startswith("Cos_Cape_"):
        return [models["CapeMesh_" + key[len("Cos_Cape_") :]]]
    return None


# ─── Cameras and light ───────────────────────────────────────────────────────


def setup_cell(scene):
    engines = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
    for name in ("BLENDER_EEVEE", "BLENDER_EEVEE_NEXT"):
        if name in engines:
            scene.render.engine = name
            break
    size = CELL * SS
    scene.render.resolution_x = scene.render.resolution_y = size
    scene.render.resolution_percentage = 100
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    if hasattr(scene.eevee, "taa_render_samples"):
        scene.eevee.taa_render_samples = 16
    world = scene.world or bpy.data.worlds.new("World")
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    bg.inputs[0].default_value = (0.3, 0.3, 0.3, 1)
    bg.inputs[1].default_value = 1.0
    scene.world = world


def frame_points(scene, points, zoom=1.0):
    """Places the camera at the sheets' angle so these points fill the cell."""
    d, q, right, up = vox.view_axes(AZ, EL)
    us = [p.dot(right) for p in points]
    vs = [p.dot(up) for p in points]
    span = max(max(us) - min(us), max(vs) - min(vs))
    target = right * ((max(us) + min(us)) / 2) + up * ((max(vs) + min(vs)) / 2)
    vox.get_camera(scene, span / MARGIN / zoom, d, q, target)
    vox.add_sun(scene, "Key", d + right * -0.7 + up * 0.8, 2.6, angle=24)
    vox.add_sun(scene, "Fill", d + right * 1.1 + up * -0.2, 0.55, angle=40, shadow=False)


def render_to(scene, path):
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    img = bpy.data.images.load(path, check_existing=False)
    img.alpha_mode = "STRAIGHT"
    w, h = img.size
    buf = np.empty(w * h * 4, dtype=np.float32)
    img.pixels.foreach_get(buf)
    bpy.data.images.remove(img)
    a = buf.reshape(h, w, 4)[::-1]  # top down
    # Box filter in premultiplied alpha, so no dark fringe.
    rgb = a[..., :3] * a[..., 3:4]
    k = SS
    rgb = rgb.reshape(CELL, k, CELL, k, 3).mean(axis=(1, 3))
    al = a[..., 3].reshape(CELL, k, CELL, k).mean(axis=(1, 3))
    safe = np.maximum(al, 1e-4)[..., None]
    out = np.dstack([np.clip(rgb / safe, 0, 1), al])
    out[al < 1 / 255] = 0
    return out


# ─── The rig, in the game's own art ──────────────────────────────────────────


def load_rgba(path):
    img = bpy.data.images.load(path, check_existing=False)
    img.alpha_mode = "STRAIGHT"
    w, h = img.size
    buf = np.empty(w * h * 4, dtype=np.float32)
    img.pixels.foreach_get(buf)
    bpy.data.images.remove(img)
    return buf.reshape(h, w, 4)[::-1].copy()  # top down


def cell_of(part, face):
    idx = PARTS.index(part) * 6 + BFACES.index(face)
    return idx % 8, idx // 8


def composed_skin(skin, hair=None, eyes=None, band=None):
    """The 512 px skin atlas with the hair, eye and chest-band layers painted on, the way CharacterSkin stacks them."""
    atlas = load_rgba(os.path.join(SKINS, skin + ".png"))
    c = atlas.shape[0] // 8

    def over(cell_x, cell_y, layer):
        ly = layer
        if ly.shape[0] != c:
            step = ly.shape[0] / c
            idx = (np.arange(c) * step).astype(int)
            ly = ly[idx][:, idx]
        region = atlas[cell_y * c : (cell_y + 1) * c, cell_x * c : (cell_x + 1) * c]
        al = ly[..., 3:4]
        region[..., :3] = region[..., :3] * (1 - al) + ly[..., :3] * al

    if hair:
        strip = load_rgba(os.path.join(SKINS, hair + ".png"))
        w = strip.shape[1] // 6
        for i, face in enumerate(BFACES):
            if face == "-Z":
                continue  # the game paints no hair on a head's underside
            cx, cy = cell_of("Head", face)
            over(cx, cy, strip[:, i * w : (i + 1) * w])
    if eyes:
        cx, cy = cell_of("Head", "-Y")
        over(cx, cy, load_rgba(os.path.join(SKINS, eyes + ".png")))
    if band:
        tint = np.array(band, dtype=np.float32) / 255
        lay = load_rgba(os.path.join(SKINS, "TeamBand.png"))
        lay[..., :3] = lay[..., :3] * vox_srgb(tint)
        for face in ("+X", "-X", "+Y", "-Y"):
            cx, cy = cell_of("Torso", face)
            over(cx, cy, lay)
    return atlas


def vox_srgb(tint):
    return tint  # both are sRGB-encoded values; a straight multiply is what Texture.Color3 does on screen


class Rig:
    """The armature and boxes from vw_anim.blend, brought into this scene with UVs onto the skin atlas."""

    def __init__(self, scene):
        names = ["VW_MC_Rig"] + PARTS
        with bpy.data.libraries.load(BLEND, link=False) as (src, dst):
            dst.objects = [n for n in src.objects if n in names]
            dst.actions = [n for n in src.actions if n.startswith("VW_Class_")]
        self.rig = bpy.data.objects["VW_MC_Rig"]
        scene.collection.objects.link(self.rig)
        self.parts = {}
        for name in PARTS:
            ob = bpy.data.objects[name]
            scene.collection.objects.link(ob)
            self.parts[name] = ob
        self.img = bpy.data.images.new("RigSkin", 512, 512, alpha=True, float_buffer=False)
        self.img.colorspace_settings.name = "sRGB"
        self.img.alpha_mode = "STRAIGHT"
        mat = bpy.data.materials.new("RigSkin")
        mat.use_nodes = True
        nt = mat.node_tree
        nt.nodes.clear()
        out = nt.nodes.new("ShaderNodeOutputMaterial")
        d = nt.nodes.new("ShaderNodeBsdfDiffuse")
        tex = nt.nodes.new("ShaderNodeTexImage")
        tex.image = self.img
        tex.interpolation = "Closest"
        nt.links.new(tex.outputs["Color"], d.inputs["Color"])
        nt.links.new(d.outputs[0], out.inputs[0])
        for name, ob in self.parts.items():
            self.bind_uvs(ob, name)
            ob.data.materials.clear()
            ob.data.materials.append(mat)
        self.hide()

    def bind_uvs(self, ob, part):
        me = ob.data
        centre = sum((v.co for v in me.vertices), Vector()) / len(me.vertices)
        layer = me.uv_layers.new(name="Skin")
        for poly in me.polygons:
            pts = [me.vertices[i].co for i in poly.vertices]
            mid = sum(pts, Vector()) / len(pts)
            n = mid - centre
            axis = max(range(3), key=lambda a: abs(n[a]))
            face = ("+" if n[axis] > 0 else "-") + "XYZ"[axis]
            # The art is unmirrored seen from outside, image up = +Z on the sides. Top: image up toward the front (-Y). Bottom: toward the back.
            normal = Vector((0, 0, 0))
            normal[axis] = 1 if n[axis] > 0 else -1
            if face == "+Z":
                up = Vector((0, -1, 0))
            elif face == "-Z":
                up = Vector((0, 1, 0))
            else:
                up = Vector((0, 0, 1))
            right = up.cross(normal)
            us = [p.dot(right) for p in pts]
            vs = [p.dot(up) for p in pts]
            u0, u1, v0, v1 = min(us), max(us), min(vs), max(vs)
            cx, cy = cell_of(part, face)
            eps = 0.002
            for loop in poly.loop_indices:
                p = me.vertices[me.loops[loop].vertex_index].co
                su = (p.dot(right) - u0) / (u1 - u0)
                sv = (p.dot(up) - v0) / (v1 - v0)
                su = eps + su * (1 - 2 * eps)
                sv = eps + sv * (1 - 2 * eps)
                layer.data[loop].uv = ((cx + su) / 8, 1 - (cy + 1 - sv) / 8)

    def wear(self, atlas):
        self.img.pixels.foreach_set(atlas[::-1].reshape(-1).astype(np.float32))
        self.img.update()

    def hide(self):
        for ob in self.parts.values():
            ob.hide_render = True
        self.rig.hide_render = True

    def show(self, parts, clip=None):
        self.rig.hide_render = False
        self.rig.location = (0, 0, 0)
        self.rig.rotation_euler = (0, 0, math.pi)  # the sheets look at a front on +Y
        self.rig.scale = (3, 3, 3)
        if clip:
            self.rig.animation_data_create()
            self.rig.animation_data.action = bpy.data.actions["VW_" + clip]
            bpy.context.scene.frame_set(0)
        else:
            if self.rig.animation_data:
                self.rig.animation_data.action = None
            for pb in self.rig.pose.bones:
                pb.rotation_mode = "XYZ"
                pb.rotation_euler = (0, 0, 0)
                pb.location = (0, 0, 0)
        for name, ob in self.parts.items():
            ob.hide_render = name not in parts
        bpy.context.view_layer.update()

    def world_points(self, parts):
        """The posed corners of these boxes."""
        dg = bpy.context.evaluated_depsgraph_get()
        pts = []
        for name in parts:
            ob = self.parts[name].evaluated_get(dg)
            me = ob.to_mesh()
            pts += [ob.matrix_world @ v.co for v in me.vertices]
            ob.to_mesh_clear()
        return pts


# ─── Main ────────────────────────────────────────────────────────────────────


GEAR_DIR = os.path.join(GAME, "art", "gear")
ATLAS_V5 = os.path.join(ICONS, "atlas-v5.png")
JSON_V5 = os.path.join(ICONS, "icons-v5.json")
PROOF_V5 = os.path.join(ICONS, "atlas-v5-proof.png")
RIG_PART_NAMES = {"Torso": "Torso", "Head": "Head", "Right Arm": "RightArm", "Left Arm": "LeftArm"}


def main_gear():
    """atlas-v5.png: atlas-v4.png with only the Class_ cells re-rendered in their class gear."""
    import hashlib

    v4_sha_before = hashlib.sha1(open(ATLAS_V4, "rb").read()).hexdigest()
    manifest = json.load(open(os.path.join(GEAR_DIR, "gear-manifest.json"), encoding="utf-8"))
    rects, _v3 = read_rects()
    rects.update(extra_rects(rects))
    classes = class_rows()
    cls_keys = sorted(k for k in rects if k.startswith("Class_"))
    if len(cls_keys) != 8:
        raise RuntimeError("expected 8 Class_ cells, found %d" % len(cls_keys))
    v4 = vox.load_image(ATLAS_V4)
    atlas = v4.astype(np.float32) / 255
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    rig = Rig(scene)
    setup_cell(scene)
    # the gear objects, each at its seat in the export pose, with the gear sheet on a plain diffuse (as the rig's skin)
    with bpy.data.libraries.load(os.path.join(GEAR_DIR, "gear.blend"), link=False) as (src, dst):
        dst.objects = [r["key"] for r in manifest["pieces"]]
    # R2: two sheets (the manifest names each piece's), and the Knight's card clip baked on this rig by make_gear's recipe
    mats = {}
    for sheet in sorted({int(r.get("sheet", 1)) for r in manifest["pieces"]}):
        img = bpy.data.images.load(os.path.join(GEAR_DIR, "gear_atlas_%d.png" % sheet), check_existing=True)
        img.colorspace_settings.name = "sRGB"
        mat = bpy.data.materials.new("GearCell%d" % sheet)
        mat.use_nodes = True
        nt = mat.node_tree
        nt.nodes.clear()
        out = nt.nodes.new("ShaderNodeOutputMaterial")
        d = nt.nodes.new("ShaderNodeBsdfDiffuse")
        tex = nt.nodes.new("ShaderNodeTexImage")
        tex.image = img
        tex.interpolation = "Linear"
        tex.extension = "EXTEND"
        nt.links.new(tex.outputs["Color"], d.inputs["Color"])
        nt.links.new(d.outputs[0], out.inputs[0])
        mats[sheet] = mat
    import importlib.util

    spec = importlib.util.spec_from_file_location("make_gear_card", os.path.join(HERE, "make_gear.py"))
    mg = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mg)
    ns = mg.author_namespace()
    _acts, changed = mg.bake_card_clips(ns, rig.rig, mg.class_tables(ns))
    card_clips = manifest.get("cardClips") or {}
    print("card clips %s, la keys changed at frames %s" % (card_clips, [c["frame"] for c in changed]))
    gear = {}
    for row in manifest["pieces"]:
        ob = bpy.data.objects[row["key"]]
        ob.data.materials.clear()
        ob.data.materials.append(mats[int(row.get("sheet", 1))])
        scene.collection.objects.link(ob)
        ob.hide_render = True
        gear[row["key"]] = (ob, row)
    # studs to scene units, measured: the torso box is 2.25 studs tall in Config.Character.Rig
    rig.show(["Torso"])
    tz = [p.z for p in rig.world_points(["Torso"])]
    k = (max(tz) - min(tz)) / 2.25
    centres = {"Torso": (0, 3.375, 0), "Head": (0, 5.25, 0), "Right Arm": (1.125, 3.375, 0), "Left Arm": (-1.125, 3.375, 0)}
    to_bl = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))  # Roblox (X, Y, Z) -> the scene's (X, -Z, Y)
    tmp = tempfile.mkdtemp(prefix="vw_atlas_v5_")
    sources = {k_: r["source"] for k_, r in json.load(open(JSON_V4, encoding="utf-8"))["icons"].items()}
    for key in cls_keys:
        cid = key[len("Class_"):]
        skin, band = classes[cid]
        rig.wear(composed_skin(skin, band=band))
        shown = ["Head", "Torso", "RightArm", "LeftArm"]
        clip = card_clips.get(cid) or key
        rig.show(shown, clip=clip)
        ad = rig.rig.animation_data
        if ad and hasattr(ad, "action_slot") and ad.action_slot is None and getattr(ad.action, "slots", None):
            ad.action_slot = ad.action.slots[0]
            bpy.context.scene.frame_set(0)
            bpy.context.view_layer.update()
        mw = rig.rig.matrix_world
        pts = rig.world_points(shown)
        worn = []
        for gkey, (ob, row) in gear.items():
            if row["class"] != cid:
                continue
            bone = RIG_PART_NAMES[row["part"]]
            pb = rig.rig.pose.bones[bone]
            W = mw @ pb.matrix @ rig.rig.data.bones[bone].matrix_local.inverted() @ mw.inverted()
            seat = Vector(centres[row["part"]]) + Vector(row["offset"])
            ob.matrix_world = W @ Matrix.Translation(to_bl @ (seat * k)) @ Matrix.Scale(k, 4)
            ob.hide_render = False
            worn.append(gkey)
        bpy.context.view_layer.update()
        dg = bpy.context.evaluated_depsgraph_get()
        gpts = []
        for gkey in worn:
            ob = gear[gkey][0].evaluated_get(dg)
            me = ob.to_mesh()
            gpts += [ob.matrix_world @ v.co for v in me.vertices]
            ob.to_mesh_clear()
        floor = min(p.z for p in pts) - 0.6 * k  # the cell frames the upper body as v4 does; a hip piece may run off its foot
        frame_points(scene, pts + [p for p in gpts if p.z >= floor])
        cell = render_to(scene, os.path.join(tmp, key + ".png"))
        x, y = rects[key]
        atlas[y : y + CELL, x : x + CELL] = cell
        for gkey in worn:
            gear[gkey][0].hide_render = True
        rig.hide()
        sources[key] = "rig: first frame of %s, %s, chest band, class gear R2 (%s)" % (clip, skin, ", ".join(sorted(worn)))
    vox.save_png(atlas[::-1], ATLAS_V5)
    saved = vox.load_image(ATLAS_V5)
    mask = np.ones(saved.shape[:2], dtype=bool)
    for key in cls_keys:
        x, y = rects[key]
        mask[y : y + CELL, x : x + CELL] = False
    other = int((saved[mask] != v4[mask]).any(axis=1).sum())
    v4_sha_after = hashlib.sha1(open(ATLAS_V4, "rb").read()).hexdigest()
    if other or v4_sha_after != v4_sha_before:
        raise RuntimeError("atlas-v5: %d pixels outside the Class_ cells differ from v4; atlas-v4.png %s" % (other, "unchanged" if v4_sha_after == v4_sha_before else "CHANGED"))
    meta = json.load(open(JSON_V4, encoding="utf-8"))
    meta["atlas"], meta["version"] = "atlas-v5.png", 5
    for k_ in meta["icons"]:
        meta["icons"][k_]["source"] = sources[k_]
    with open(JSON_V5, "w", encoding="utf-8", newline="\n") as f:
        json.dump(meta, f, indent=1)
    write_v5_proof(v4, saved, rects, cls_keys)
    pix = hashlib.sha1(saved[..., :4].astype(np.uint8).tobytes()).hexdigest()
    print("ATLAS V5 written: file sha1 %s, pixel sha1 %s, cells changed %s, other pixels changed %d, atlas-v4.png sha1 %s (unchanged)" % (
        hashlib.sha1(open(ATLAS_V5, "rb").read()).hexdigest(), pix, cls_keys, other, v4_sha_after))


def write_v5_proof(v4, v5, rects, keys):
    """Each class's v4 cell beside its v5 cell, at 64 px and at 4x, labelled (the gear generator's bitmap font)."""
    import importlib.util

    spec = importlib.util.spec_from_file_location("make_gear_font", os.path.join(HERE, "make_gear.py"))
    mg = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mg)
    bg = np.array([0.36, 0.36, 0.38])
    rw, rh = 64 + 16 + 64 + 24 + 256 + 16 + 256 + 24, 256 + 50
    canvas = np.ones((60 + 4 * rh, 2 * rw, 3)) * 0.16
    mg.label(canvas, "ATLAS V4 (LEFT OF EACH PAIR) AND V5 WITH CLASS GEAR - 64 PX AND 4X", 12, 16, scale=3, colour=(1.0, 0.86, 0.55))

    def cell(img, key):
        x, y = rects[key]
        c = img[y : y + CELL, x : x + CELL].astype(np.float64) / 255
        return c[..., :3] * c[..., 3:4] + bg * (1 - c[..., 3:4])

    for i, key in enumerate(keys):
        ox, oy = (i % 2) * rw + 12, 60 + (i // 2) * rh
        a, b = cell(v4, key), cell(v5, key)
        mg.paste(canvas, a, ox, oy + 96)
        mg.paste(canvas, b, ox + 80, oy + 96)
        mg.paste(canvas, np.kron(a, np.ones((4, 4, 1))), ox + 168, oy)
        mg.paste(canvas, np.kron(b, np.ones((4, 4, 1))), ox + 440, oy)
        mg.label(canvas, key.replace("Class_", "").upper() + "  V4 / V5", ox, oy + 262, scale=2)
    vox.save_png(np.dstack([canvas, np.ones(canvas.shape[:2])])[::-1], PROOF_V5)


# ─── atlas-v6: the kit wearables and the Kit titles (VW_ATLAS_WEAR=1) ─────────


WEAR_DIR = os.path.join(GAME, "art", "kit", "wear")
WEAR_FAMILIES = ("hats", "capes", "outfits")
ATLAS_V6_NAME, JSON_V6_NAME, PROOF_V6_NAME = "atlas-v6.png", "icons-v6.json", "atlas-v6-proof.png"
# The Kit titles in class order (MetaConfig Packs.<Class>Kit.Owns), each with its class glyph: rows top down, # = emblem voxel.
KIT_TITLES = [("Brawler", "Cos_Title_Scrapper"), ("Builder", "Cos_Title_SiteBoss"), ("Miner", "Cos_Title_Lamplighter"),
              ("Scout", "Cos_Title_Trailblazer"), ("Knight", "Cos_Title_Squire"), ("Forager", "Cos_Title_Hedgewalker"),
              ("Medic", "Cos_Title_Lifeline"), ("Tank", "Cos_Title_Bulwark")]
KIT_GLYPHS = {
    "Brawler": [".####.", "######", "######", "#####.", ".###.."],  # a fist
    "Builder": ["######", "######", "..##..", "..##..", "..##.."],  # a hammer
    "Miner": ["..#...", "..##..", ".####.", ".####.", "..##.."],  # a lamp flame
    "Scout": ["...#..", "...##.", "######", "...##.", "...#.."],  # an arrow on the trail
    "Knight": ["..##..", "..##..", "..##..", ".####.", "..##..", "..##.."],  # a sword, point up: long blade, short guard
    "Forager": ["...###", "..####", ".####.", "####..", "#....."],  # a leaf
    "Medic": ["..##..", "######", "######", "..##.."],  # a plus (never a red cross on white)
    "Tank": ["######", "#.##.#", "######", ".####.", "..##.."],  # a tower shield
}
KIT_GOLD = "#ffd24a"  # the Starter title's emblem: a title that comes in a pack or a Kit
KIT_GOLD_CONTRAST = 2.0  # below this luminance contrast with the ribbon, the glyph takes the ribbon's deep shade instead
KIT_DEEP = 0.38
OUTFIT_PARTS = {"Torso": "Torso", "ArmL": "LeftArm", "ArmR": "RightArm", "LegL": "LeftLeg", "LegR": "RightLeg"}
OUTFIT_BUST = ["Head", "Torso", "RightArm", "LeftArm"]  # an outfit cell's rig parts: the Class_ and Cos_Skin_ cells' bust


def wear_id(group):
    """architecture-kit.md section 8's key map: a manifest group -> its Cosmetics id."""
    for pat, pre in ((r"^W\d+[AB]?_Hat_(.+)$", "Head_"), (r"^W\d+_Cape_(.+)$", "Cape_"), (r"^W\d+_Outfit_(.+)$", "Outfit_")):
        m = re.match(pat, group)
        if m:
            return pre + m.group(1)
    raise RuntimeError("%s: no Cosmetics id in the key map" % group)


def _lum(c):
    v = [x / 255 for x in c]
    v = [x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in v]
    return 0.2126 * v[0] + 0.7152 * v[1] + 0.0722 * v[2]


def kit_glyph_colour(base):
    gold = vox.hx(KIT_GOLD)
    a, b = sorted((_lum(base), _lum(gold)))
    ratio = (b + 0.05) / (a + 0.05)
    return (KIT_GOLD, round(ratio, 2)) if ratio >= KIT_GOLD_CONTRAST else ("#%02x%02x%02x" % vox.shade(base, KIT_DEEP), round(ratio, 2))


def glow_mat(name, image, strength=1.05):
    """Neon, as the wear stills draw it: the item image as an emission."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    em = nt.nodes.new("ShaderNodeEmission")
    em.inputs[1].default_value = strength
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = image
    tex.interpolation = "Linear"
    tex.extension = "EXTEND"
    nt.links.new(tex.outputs["Color"], em.inputs[0])
    nt.links.new(em.outputs[0], out.inputs[0])
    return m


def item_mat(name, image):
    """SmoothPlastic with the item image, as the gear cells draw it (a plain diffuse)."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    m.use_backface_culling = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    d = nt.nodes.new("ShaderNodeBsdfDiffuse")
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = image
    tex.interpolation = "Linear"
    tex.extension = "EXTEND"
    nt.links.new(tex.outputs["Color"], d.inputs["Color"])
    nt.links.new(d.outputs[0], out.inputs[0])
    return m


def import_item(scene, fam, group, item):
    """items/<group>.fbx with items/<group>.png on it: [(object, mesh name)]. Each object sits where the FBX put it (the
    seat frame in the export pose; a cape row on its hinge pivot)."""
    import hashlib

    png = os.path.join(WEAR_DIR, fam, item["png"])
    if hashlib.sha1(open(png, "rb").read()).hexdigest() != item["pngSha1"]:
        raise RuntimeError("%s: %s is not the manifest's file (pngSha1)" % (group, png))
    before = set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=os.path.join(WEAR_DIR, fam, item["fbx"]))
    obs = [o for o in bpy.data.objects if o not in before and o.type == "MESH"]
    names = sorted(o.name for o in obs)
    if names != sorted(item["meshes"]):
        raise RuntimeError("%s: the FBX holds %s, the manifest %s" % (group, names, sorted(item["meshes"])))
    img = bpy.data.images.load(png, check_existing=True)
    img.colorspace_settings.name = "sRGB"
    base, glow = item_mat("Wear_" + group, img), glow_mat("WearGlow_" + group, img)
    for o in obs:
        o.data.materials.clear()
        o.data.materials.append(glow if o.name.endswith("_Glow") else base)
        if o.name not in scene.collection.objects:
            for c in list(o.users_collection):
                c.objects.unlink(o)
            scene.collection.objects.link(o)
    return obs


def object_points(obs):
    bpy.context.view_layer.update()
    pts = []
    for o in obs:
        mw = o.matrix_world
        pts += [mw @ v.co for v in o.data.vertices]
    return pts


def drop(obs):
    for o in obs:
        bpy.data.objects.remove(o, do_unlink=True)


def kit_palette(models):
    """make_voxels' palette cells for just these models' colours, in memory (Palette.__init__ would write frozen.json)."""
    pal = vox.Palette.__new__(vox.Palette)
    pal.cells = {}
    for m in models:
        for _c, c, kind in m.faces:
            pal.cells.setdefault((c, "plain" if kind == "flat" else kind), len(pal.cells))
    return pal


def _real(p):
    """A path as the freeze compares it: absolute, links resolved, case folded."""
    return os.path.normcase(os.path.realpath(p))


def pixel_sha(rgba):
    """The pixel sha1 IconAtlasV5/V6 record: sha1 of the RGBA pixels top down as uint8 (vox.load_image gives int32, so its
    array is cast first; atlas-v5.png gives 78eaefce.., IconAtlasV5.sha1)."""
    import hashlib

    return hashlib.sha1(np.ascontiguousarray(rgba, dtype=np.uint8).tobytes()).hexdigest()


def icon_freeze(final, into_icons):
    """uploaded-wear.json's IconAtlasV6 as it concerns this run (the docstring's freeze): (the top-level entry or None, the
    newest retired entry or None). Only an output into art/icons is frozen; there, an entry it cannot verify stops the run."""
    up_path = os.path.join(WEAR_DIR, "uploaded-wear.json")
    if not into_icons or not os.path.exists(up_path):
        return None, None
    with open(up_path, encoding="utf-8") as f:
        up = json.load(f)
    if not isinstance(up, dict):
        raise RuntimeError("%s is not a JSON object: the freeze cannot be read; nothing written" % up_path)
    top = up.get("IconAtlasV6")
    if top is not None:
        if not isinstance(top, dict) or not top.get("file") or _real(os.path.join(WEAR_DIR, top["file"])) != _real(final):
            raise RuntimeError("IconAtlasV6 in %s does not name %s as its file: the freeze cannot be verified; nothing written" % (up_path, final))
        if not top.get("sha1"):
            raise RuntimeError("IconAtlasV6 in %s records no sha1: the freeze cannot be verified; nothing written" % up_path)
    retired = up.get("retired", {})
    hist = retired.get("IconAtlasV6", []) if isinstance(retired, dict) else None
    if not isinstance(hist, list) or any(not isinstance(r, dict) or not r.get("sha1") for r in hist):
        raise RuntimeError("the retired IconAtlasV6 history in %s is not a list of entries with a sha1; nothing written" % up_path)
    return top, (hist[-1] if hist else None)


def main_wear():
    """atlas-v6.png: atlas-v5.png with the 12 live hat and cape cells re-rendered from the kit models, 26 new wear cells and
    the 8 Kit title cells (the docstring). With VW_ATLAS_KEYS only the named cells, into the existing atlas-v6."""
    import hashlib

    out_dir = os.environ.get("VW_ATLAS_OUT") or ICONS  # created only at the first write, after every check
    v5_path = os.path.join(ICONS, "atlas-v5.png")
    v5_sha = hashlib.sha1(open(v5_path, "rb").read()).hexdigest()
    v5 = vox.load_image(v5_path)  # top down, uint8 RGBA
    meta5 = json.load(open(JSON_V5, encoding="utf-8"))
    rects = {k: (r["atlas"]["x"], r["atlas"]["y"]) for k, r in meta5["icons"].items()}
    # what changes
    wear = []  # (key, family, group, item, row of its first piece)
    mans = {}
    for fam in WEAR_FAMILIES:
        man = json.load(open(os.path.join(WEAR_DIR, fam, "wear-%s-manifest.json" % fam), encoding="utf-8"))
        mans[fam] = man
        for g, item in man["items"].items():
            wear.append(("Cos_" + wear_id(g), fam, g, item))
    keys = [w[0] for w in wear]
    if len(set(keys)) != len(keys):
        raise RuntimeError("two wear groups give one key: %s" % sorted(k for k in keys if keys.count(k) > 1))
    live = [k for k in keys if k in rects]
    live_v5 = sorted(k for k in rects if k.startswith(("Cos_Head_", "Cos_Cape_")))
    new_wear = [k for k in keys if k not in rects]
    titles = [t for _c, t in KIT_TITLES]
    clash = [t for t in titles if t in rects]
    if sorted(live) != live_v5 or len(live) != 12 or len(new_wear) != 26 or len(titles) != 8 or clash:
        raise RuntimeError("expected 12 live + 26 new wear + 8 title cells; live %s (v5 has %s), new %d, titles %d, titles already in v5 %s" % (
            sorted(live), live_v5, len(new_wear), len(titles), clash))
    # where the new ones go: the free cells after v5's last used one, in reading order
    cols = 1024 // CELL
    used = {(y // CELL) * cols + x // CELL for x, y in rects.values()}
    if len(used) != len(rects):
        raise RuntimeError("v5 has two keys on one cell")
    nxt = max(used) + 1
    placed = {}
    for k in new_wear + titles:
        while nxt in used:
            nxt += 1
        x, y = (nxt % cols) * CELL, (nxt // cols) * CELL
        if y + CELL > v5.shape[0]:
            raise RuntimeError("atlas-v6: no room for %s" % k)
        if v5[y : y + CELL, x : x + CELL].any():
            raise RuntimeError("atlas-v6: %s's cell %d,%d is not empty in v5" % (k, x, y))
        placed[k] = (x, y)
        used.add(nxt)
    if len(set(placed.values())) != len(placed) or set(placed.values()) & set(rects.values()):
        raise RuntimeError("atlas-v6: a new cell overlaps a used one")
    cells46 = {k: rects[k] for k in live}
    cells46.update(placed)
    print("ATLAS V6 plan: %d live re-rendered, %d new wear, %d titles; new cells from %s to %s" % (
        len(live), len(new_wear), len(titles), placed[new_wear[0]], placed[titles[-1]]))
    final = os.path.join(out_dir, ATLAS_V6_NAME)
    json_final, proof_final = os.path.join(out_dir, JSON_V6_NAME), os.path.join(out_dir, PROOF_V6_NAME)
    mask46 = np.ones(v5.shape[:2], dtype=bool)
    for x, y in cells46.values():
        mask46[y : y + CELL, x : x + CELL] = False
    # E4 step 10: VW_ATLAS_KEYS names the cells to re-render into the existing atlas-v6 (the docstring)
    named = [k for k in (os.environ.get("VW_ATLAS_KEYS") or "").split(",") if k]
    if len(set(named)) != len(named) or set(named) - set(cells46):
        raise RuntimeError("VW_ATLAS_KEYS %s: each must be one of the 46 cells, once (not one: %s); nothing written" % (
            named, sorted(set(named) - set(cells46))))
    up_top, up_retired = icon_freeze(final, _real(out_dir) == _real(ICONS))
    if not named and up_top is None and up_retired is not None:
        raise RuntimeError("IconAtlasV6 is retired for a redo (the newest retired pixel sha1 %s): after an upload only "
                           "VW_ATLAS_KEYS=<key,...> re-renders cells into art/icons (Build Order E4 step 10), so every other "
                           "cell keeps the uploaded pixels; nothing written" % up_retired["sha1"])
    start, meta_start = v5, None
    if named:
        if up_top is not None:
            raise RuntimeError("atlas-v6 is uploaded (IconAtlasV6, pixel sha1 %s) and VW_ATLAS_KEYS changes it: the Game Master moves "
                               "the entry under \"retired\" first; nothing written" % up_top["sha1"])
        if not (os.path.exists(final) and os.path.exists(json_final)):
            raise RuntimeError("VW_ATLAS_KEYS re-renders cells of the atlas-v6.png and icons-v6.json in %s, and they are not there; "
                               "nothing written" % out_dir)
        start = vox.load_image(final)
        if start.shape != v5.shape or (start[mask46] != v5[mask46]).any():
            raise RuntimeError("%s is not an atlas-v6 of this atlas-v5 (outside the 46 cells it differs); nothing written" % final)
        start_pix = pixel_sha(start)
        if up_retired is not None and start_pix != up_retired["sha1"]:
            raise RuntimeError("%s has pixel sha1 %s, not the newest retired IconAtlasV6's %s (the uploaded atlas a redo starts "
                               "from); nothing written" % (final, start_pix, up_retired["sha1"]))
        with open(json_final, encoding="utf-8") as f:
            meta_start = json.load(f)
        want = {k: {"x": x, "y": y, "w": CELL, "h": CELL} for k, (x, y) in list(rects.items()) + list(placed.items())}
        have = {k: r.get("atlas") for k, r in (meta_start.get("icons") or {}).items()}
        if have != want:
            raise RuntimeError("%s's cell table is not this plan's (%d cells, the plan %d); nothing written" % (json_final, len(have), len(want)))
        print("VW_ATLAS_KEYS: re-rendering %s into the existing %s (pixel sha1 %s)" % (named, final, start_pix))

    atlas = start.astype(np.float32) / 255
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    rig = Rig(scene)
    setup_cell(scene)
    tmp = tempfile.mkdtemp(prefix="vw_atlas_v6_")
    sources = {k: r["source"] for k, r in meta5["icons"].items()}
    classes = class_rows()
    rig.show(PARTS)
    tz = [p.z for p in rig.world_points(["Torso"])]
    k_units = (max(tz) - min(tz)) / 2.25  # studs to scene units (the torso is 2.25 studs tall), as VW_ATLAS_GEAR
    part_c, part_dims = {}, {}
    for part in PARTS:
        pts = rig.world_points([part])
        lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
        hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
        part_c[part] = (lo + hi) / 2
        part_dims[part] = [round(v / k_units, 3) for v in (hi - lo)]
    rig.hide()
    print("rig parts (studs, scene axes):", part_dims)
    rz = Matrix.Rotation(math.pi, 4, "Z")
    for key, fam, g, item in wear:
        if named and key not in named:
            continue
        obs = import_item(scene, fam, g, item)
        shown = []
        if fam == "capes":
            for o in obs:
                o.matrix_world = rz @ o.matrix_world  # the cape's outside, as the CapeMesh_ cells
            view = "back"
        elif fam == "outfits":
            cls = (next(r for r in mans[fam]["pieces"] if r["group"] == g)).get("classId")
            skin, _band = classes[cls]
            rig.wear(composed_skin(skin))
            shown = OUTFIT_BUST
            rig.show(shown)
            legs = [o for o in obs if OUTFIT_PARTS[o.name[len(g) + 1 :]] not in shown]
            drop(legs)  # the bust, as the Class_ and Cos_Skin_ cells: the outfit fills the cell at 64 px
            obs = [o for o in obs if o not in legs]
            for o in obs:
                slot = o.name[len(g) + 1 :]
                o.matrix_world = Matrix.Translation(part_c[OUTFIT_PARTS[slot]]) @ Matrix.Scale(k_units, 4) @ o.matrix_world
            view = "on the rig in rest pose, %s, bust" % skin
        else:
            view = "front"
        pts = object_points(obs) + (rig.world_points(shown) if shown else [])
        frame_points(scene, pts)
        bpy.context.view_layer.update()
        cell = render_to(scene, os.path.join(tmp, key + ".png"))
        x, y = cells46[key]
        atlas[y : y + CELL, x : x + CELL] = cell
        drop(obs)
        rig.hide()
        sources[key] = "kit: art/kit/wear/%s/items/%s.fbx + .png (%s)" % (fam, g, view)
    # the Kit titles: the Starter title's ribbon in each class's colour, with its glyph; Cos_Title_Starter as the control
    vox.EMBLEMS.update({"kit_" + c: rows for c, rows in KIT_GLYPHS.items()})
    banners, glyph_cols = [], {}
    starter = vox.Model("Cos_Title_Starter", vox.banner(vox.RAR["Epic"], "star", "#ffd24a")(), "hand")
    banners.append(starter)
    for cls, key in KIT_TITLES:
        _skin, band = classes[cls]
        ec, ratio = kit_glyph_colour(band)
        glyph_cols[key] = (cls, "#%02x%02x%02x" % tuple(band), ec, ratio)
        banners.append(vox.Model(key, vox.banner(tuple(band), "kit_" + cls, ec)(), "hand"))
    pal = kit_palette(banners)
    pal_path = os.path.join(tmp, "kit_palette.png")
    vox.save_png(pal.image(), pal_path)
    pmat = vox.render_material(pal_path)
    control = None
    for m in banners:
        if named and m is not starter and m.key not in named:
            continue  # the control is always drawn
        vox.build_mesh(m, pal, pmat, scene)
        lo, hi = vox.group_bounds([m])
        frame_points(scene, [Vector((x_, y_, z_)) for x_ in (lo.x, hi.x) for y_ in (lo.y, hi.y) for z_ in (lo.z, hi.z)])
        bpy.context.view_layer.update()
        cell = render_to(scene, os.path.join(tmp, m.key + ".png"))
        m.obj.hide_render = True
        if m is starter:
            x, y = rects["Cos_Title_Starter"]
            mine = np.round(np.clip(cell, 0, 1) * 255).astype(np.int16)
            control = int(np.abs(mine - v5[y : y + CELL, x : x + CELL].astype(np.int16)).max())
            continue
        x, y = cells46[m.key]
        atlas[y : y + CELL, x : x + CELL] = cell
        cls, band_hex, ec, ratio = glyph_cols[m.key]
        sources[m.key] = "kit title: the Starter ribbon (make_voxels.banner) in the %s colour %s, its glyph in %s (gold contrast %.2f)" % (
            cls, band_hex, ec, ratio)
    print("control: Cos_Title_Starter drawn by this path differs from its v5 cell by at most %d / 255" % control)
    if control > 8:
        raise RuntimeError("the title path does not reproduce Cos_Title_Starter (%d / 255): the badges would not match the other titles" % control)

    # the proof, before anything is written: only the 46 cells may differ from v5 (with VW_ATLAS_KEYS: only the named cells
    # from the existing atlas-v6)
    q = np.round(np.clip(atlas, 0, 1) * 255).astype(np.uint8)
    other = int((q[mask46] != v5[mask46]).any(axis=1).sum())
    if other:
        raise RuntimeError("atlas-v6: %d pixels outside the 46 cells differ from v5; nothing written" % other)
    if named:
        mask_n = np.ones(q.shape[:2], dtype=bool)
        for k in named:
            x, y = cells46[k]
            mask_n[y : y + CELL, x : x + CELL] = False
        moved = int((q[mask_n] != start[mask_n]).any(axis=1).sum())
        if moved:
            raise RuntimeError("atlas-v6: %d pixels outside the named cells differ from %s; nothing written" % (moved, final))
        same = [k for k in named if (q[cells46[k][1] : cells46[k][1] + CELL, cells46[k][0] : cells46[k][0] + CELL]
                                     == start[cells46[k][1] : cells46[k][1] + CELL, cells46[k][0] : cells46[k][0] + CELL]).all()]
    else:
        same = [k for k, (x, y) in cells46.items() if (q[y : y + CELL, x : x + CELL] == v5[y : y + CELL, x : x + CELL]).all()]
    if same:
        raise RuntimeError("atlas-v6: %s did not change; nothing written" % same)
    pix = pixel_sha(q)  # the pixel sha1: what IconAtlasV6.sha1 records
    if up_top is not None and up_top["sha1"] != pix:
        raise RuntimeError("atlas-v6 is uploaded (IconAtlasV6, pixel sha1 %s) and would become %s: the Game Master moves the entry "
                           "under \"retired\" first; nothing written" % (up_top["sha1"], pix))
    prev = None
    if not named and os.path.exists(final):
        cur = vox.load_image(final)
        prev = sorted(k for k, (x, y) in cells46.items() if cur.shape != q.shape or not (
            cur[y : y + CELL, x : x + CELL] == q[y : y + CELL, x : x + CELL]).all())
    if hashlib.sha1(open(v5_path, "rb").read()).hexdigest() != v5_sha:
        raise RuntimeError("atlas-v5.png changed during the run; nothing written")
    if named:
        meta = json.loads(json.dumps(meta_start))
        for k_ in named:
            meta["icons"][k_]["source"] = sources[k_]
    else:
        meta = json.loads(json.dumps(meta5))
        meta["atlas"], meta["version"] = ATLAS_V6_NAME, 6
        for k_ in meta["icons"]:
            meta["icons"][k_]["source"] = sources[k_]
        for k_, (x, y) in placed.items():
            meta["icons"][k_] = {"atlas": {"x": x, "y": y, "w": CELL, "h": CELL}, "source": sources[k_]}
    # every file is staged beside its target and replaces it only after every check passed; atlas-v6.png goes last, so a
    # replace that fails (a viewer holding the proof) leaves the atlas the run started from and the same run can be repeated
    parts = {proof_final: proof_final + ".part.png", json_final: json_final + ".part", final: final + ".part.png"}
    os.makedirs(out_dir, exist_ok=True)
    try:
        vox.save_png(q[::-1].astype(np.float32) / 255, parts[final])
        back = vox.load_image(parts[final])
        if back.shape != q.shape or not (back == q).all():
            raise RuntimeError("atlas-v6: the file read back is not the proven pixels; nothing written")
        with open(parts[json_final], "w", encoding="utf-8", newline="\n") as f:
            json.dump(meta, f, indent=1)
        if named:
            write_v6_proof(start, q, {k: cells46[k] for k in named}, named, [], [], glyph_cols, parts[proof_final],
                           heading="ATLAS V6: VW_ATLAS_KEYS RE-RENDERED %d CELLS (BEFORE LEFT, AFTER RIGHT)" % len(named),
                           first="CELLS RE-RENDERED BY VW_ATLAS_KEYS (THE ATLAS-V6 BEFORE LEFT, AFTER RIGHT)")
        else:
            write_v6_proof(v5, q, cells46, live, new_wear, titles, glyph_cols, parts[proof_final])
        for dst, src in parts.items():
            os.replace(src, dst)
    finally:
        for src in parts.values():
            if os.path.exists(src):
                os.remove(src)
    if named:
        print("ATLAS V6 (VW_ATLAS_KEYS) written to %s: file sha1 %s, pixel sha1 %s; %d named cells changed %s, other pixels changed 0; "
              "atlas-v5.png sha1 %s (unchanged)" % (out_dir, hashlib.sha1(open(final, "rb").read()).hexdigest(), pix, len(named), named, v5_sha))
        return
    print("ATLAS V6 written to %s: file sha1 %s, pixel sha1 %s; 46 cells changed (%d live, %d new wear, %d titles), other pixels changed %d, "
          "cells used %d of %d; atlas-v5.png sha1 %s (unchanged)%s" % (
              out_dir, hashlib.sha1(open(final, "rb").read()).hexdigest(), pix, len(live), len(new_wear), len(titles), other,
              len(meta["icons"]), cols * cols, v5_sha,
              "" if prev is None else "; against the atlas-v6 that was at the target, %d of the 46 cells differ %s" % (len(prev), prev[:8])))


def write_v6_proof(v5, v6, cells, live, new_wear, titles, glyph_cols, path, heading=None, first=None):
    """The whole v6 atlas with the 46 cells outlined (red: re-rendered live, green: new wear, gold: Kit titles), then each
    cell: v5 (live ones) and v6 at 64 px and at 3x, labelled (the gear generator's bitmap font). VW_ATLAS_KEYS passes the
    atlas before the run as v5, the named cells as live, and its own heading and first group title."""
    import importlib.util

    spec = importlib.util.spec_from_file_location("make_gear_font", os.path.join(HERE, "make_gear.py"))
    mg = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mg)
    bg = np.array([0.36, 0.36, 0.38])
    ew, eh = 64 + 8 + 64 + 12 + 192 + 20, 192 + 52
    ncol = 4
    groups = [(first or "LIVE CELLS RE-RENDERED FROM THE KIT MODELS (V5 LEFT, V6 RIGHT)", live), ("NEW WEAR CELLS", new_wear),
              ("KIT TITLES (THE STARTER RIBBON IN THE CLASS COLOUR, CLASS GLYPH)", titles)]
    groups = [(t, ks) for t, ks in groups if ks]
    rows_total = sum(-(-len(ks) // ncol) for _t, ks in groups)
    W = max(ncol * ew + 24, 1024 + 48)
    H = 60 + 1024 + 40 + rows_total * eh + len(groups) * 44 + 20
    canvas = np.ones((H, W, 3)) * 0.16
    mg.label(canvas, heading or "ATLAS V6: V5 WITH 46 CELLS CHANGED (RED LIVE, GREEN NEW WEAR, GOLD KIT TITLES)", 12, 16, scale=3, colour=(1.0, 0.86, 0.55))

    def over(c):
        c = c.astype(np.float64) / 255
        return c[..., :3] * c[..., 3:4] + bg * (1 - c[..., 3:4])

    mg.paste(canvas, over(v6), 24, 60)
    tone = {k: (0.95, 0.3, 0.3) for k in live}
    tone.update({k: (0.35, 0.9, 0.45) for k in new_wear})
    tone.update({k: (1.0, 0.82, 0.3) for k in titles})
    for k, (x, y) in cells.items():
        x0, y0 = 24 + x, 60 + y
        c = np.array(tone[k])
        canvas[y0 : y0 + 2, x0 : x0 + CELL] = c
        canvas[y0 + CELL - 2 : y0 + CELL, x0 : x0 + CELL] = c
        canvas[y0 : y0 + CELL, x0 : x0 + 2] = c
        canvas[y0 : y0 + CELL, x0 + CELL - 2 : x0 + CELL] = c
    oy = 60 + 1024 + 40
    for title, ks in groups:
        mg.label(canvas, title, 12, oy, scale=2, colour=(1.0, 0.86, 0.55))
        oy += 44
        for i, k in enumerate(ks):
            ox, ry = 12 + (i % ncol) * ew, oy + (i // ncol) * eh
            x, y = cells[k]
            a = over(v6[y : y + CELL, x : x + CELL])
            if k in live:
                mg.paste(canvas, over(v5[y : y + CELL, x : x + CELL]), ox, ry + 64)
            mg.paste(canvas, a, ox + 72, ry + 64)
            mg.paste(canvas, np.kron(a, np.ones((3, 3, 1))), ox + 148, ry)
            name = k.replace("Cos_", "").upper()
            mg.label(canvas, name[:28], ox, ry + 198, scale=2)
            mg.label(canvas, "CELL %d,%d" % (x, y), ox, ry + 222, scale=1, colour=(0.7, 0.7, 0.72))
        oy += -(-len(ks) // ncol) * eh
    vox.save_png(np.dstack([canvas, np.ones(canvas.shape[:2])])[::-1], path)


def main():
    wear = os.environ.get("VW_ATLAS_WEAR") or None  # empty is unset
    if wear not in (None, "1"):
        print("STOPPED: VW_ATLAS_WEAR=%r; the wear mode runs only with VW_ATLAS_WEAR=1, and nothing else runs while it is set; "
              "nothing written" % wear, flush=True)
        raise SystemExit(2)
    stray = [v for v in ("VW_ATLAS_KEYS", "VW_ATLAS_OUT") if os.environ.get(v)]
    if stray and wear != "1":
        print("STOPPED: %s is set without VW_ATLAS_WEAR=1, which alone reads it; the other modes would ignore it and write "
              "into art/icons; nothing written" % " and ".join(stray), flush=True)
        raise SystemExit(2)
    ignored = [v for v in ("VW_ATLAS_ONLY", "VW_ATLAS_GEAR") if os.environ.get(v)]
    if ignored and wear == "1":
        print("STOPPED: %s is set with VW_ATLAS_WEAR=1, which ignores it (the wear mode's key-only switch is VW_ATLAS_KEYS); "
              "nothing written" % " and ".join(ignored), flush=True)
        raise SystemExit(2)
    if wear == "1":
        try:
            return main_wear()
        except RuntimeError as e:  # Blender exits 0 on a traceback: a stop must fail the run
            print("STOPPED (VW_ATLAS_WEAR): %s" % e, flush=True)
            raise SystemExit(2)
    if os.environ.get("VW_ATLAS_GEAR"):
        return main_gear()
    rects, v3 = read_rects()
    rects.update(extra_rects(rects))
    glossy = read_glossy()
    classes = class_rows()
    only = [k for k in os.environ.get("VW_ATLAS_ONLY", "").split(",") if k]
    def tall(a):
        """Grown downward, so every cell above keeps its pixel position."""
        return np.vstack([a, np.zeros((ATLAS_HEIGHT - a.shape[0], a.shape[1], a.shape[2]), dtype=a.dtype)]) if a.shape[0] < ATLAS_HEIGHT else a

    before = tall(vox.load_image(ATLAS_V4)) if only else None
    atlas = tall(vox.load_image(ATLAS_V4 if only else ATLAS_V3).astype(np.float32) / 255)  # top down
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    models, keys, kit = vox.build_models()
    pal = vox.Palette(models)
    if pal.new:
        print("WARNING:", pal.new, "palette cells are not uploaded yet")
    mat = vox.render_material(os.path.join(vox.OUT, "voxel_palette.png"))
    for m in models.values():
        vox.build_mesh(m, pal, mat, scene)
        m.obj.hide_render = True
    rig = Rig(scene)
    setup_cell(scene)
    tmp = tempfile.mkdtemp(prefix="vw_atlas_")
    sources = {}
    if only:
        sources = {k: r["source"] for k, r in json.load(open(JSON_V4, encoding="utf-8"))["icons"].items()}

    def paste(key, cell):
        x, y = rects[key]
        atlas[y : y + CELL, x : x + CELL] = 0
        atlas[y : y + CELL, x : x + CELL] = cell

    for key in only or sorted(rects):
        if key in glossy and key not in EXTRA_KEYS:
            sources[key] = "kept: glossy Theme row"
            continue
        if key in KEPT_SPRITES:
            sources[key] = "kept: particle sprite"
            continue
        path = os.path.join(tmp, key + ".png")
        if key.startswith("Item_") and key[5:] in CUBE_BLOCKS:
            block = key[5:]
            ob, top = make_cube(scene, block)
            frame_points(scene, [Vector((x, y, z)) for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)])
            bpy.context.view_layer.update()
            cell = render_to(scene, path)
            if block == "Barrier":
                cell[..., 3] *= 0.5  # BlockCube's GHOST_TRANSPARENCY
            paste(key, cell)
            ob.hide_render = True
            sources[key] = "cube: " + (f"textures/v2/512/VW_{block}.png" if block != "Barrier" else "plain ghost, no colour map") + (", top " + os.path.basename(top) if top else "")
            continue
        members = model_for(key, models)
        if members:
            for m in members:
                m.obj.hide_render = False
                m.obj.rotation_euler = (0, 0, math.pi if m.back_view else 0)
            lo, hi = vox.group_bounds(members)
            frame_points(scene, [Vector((x, y, z)) for x in (lo.x, hi.x) for y in (lo.y, hi.y) for z in (lo.z, hi.z)])
            bpy.context.view_layer.update()
            paste(key, render_to(scene, path))
            for m in members:
                m.obj.hide_render = True
                m.obj.rotation_euler = (0, 0, 0)
            sources[key] = "model: " + members[0].key
            continue
        if key.startswith("Class_"):
            cid = key[len("Class_") :]
            skin, band = classes[cid]
            rig.wear(composed_skin(skin, band=band))
            shown = ["Head", "Torso", "RightArm", "LeftArm"]
            rig.show(shown, clip=key)
            sources[key] = f"rig: first frame of {key}, {skin}, chest band"
        elif key.startswith("Cos_Skin_"):
            rig.wear(composed_skin("Skin_" + key[len("Cos_Skin_") :]))
            shown = ["Head", "Torso", "RightArm", "LeftArm"]
            rig.show(shown)
            sources[key] = "rig: bust"
        elif key.startswith("Cos_Hair_"):
            name = key[len("Cos_Hair_") :]
            rig.wear(composed_skin("Skin_Default", hair=None if name == "Default" else "Hair_" + name))
            shown = ["Head"]
            rig.show(shown)
            sources[key] = "rig: head"
        elif key.startswith("Cos_Eyes_"):
            name = key[len("Cos_Eyes_") :]
            rig.wear(composed_skin("Skin_Default", eyes=None if name == "Default" else "Eyes_" + name))
            shown = ["Head"]
            rig.show(shown)
            sources[key] = "rig: head, closer on the eyes"
        else:
            raise RuntimeError(f"nothing can fill {key}")
        frame_points(scene, rig.world_points(shown), zoom=1.28 if key.startswith("Cos_Eyes_") else 1.0)
        paste(key, render_to(scene, path))
        rig.hide()
    # The file: untouched where kept, and nothing outside the grid changed.
    vox.save_png(atlas[::-1], ATLAS_V4)
    saved = vox.load_image(ATLAS_V4)
    first = vox.load_image(ATLAS_V3)
    if saved.shape[0] != ATLAS_HEIGHT or saved.shape[1] != first.shape[1]:
        raise RuntimeError("atlas size changed")
    changed = [k for k, (x, y) in rects.items() if sources[k].startswith("kept") and not (saved[y : y + CELL, x : x + CELL] == first[y : y + CELL, x : x + CELL]).all()]
    meta = {
        "atlas": "atlas-v4.png", "cell": CELL, "cols": v3["cols"], "size": [saved.shape[1], saved.shape[0]], "version": 4,
        "icons": {k: {"atlas": {"x": x, "y": y, "w": CELL, "h": CELL}, "source": sources[k]} for k, (x, y) in rects.items()},
    }
    with open(JSON_V4, "w", encoding="utf-8", newline="\n") as f:
        json.dump(meta, f, indent=1)
    if only:
        moved = [k for k, (x, y) in rects.items() if not (saved[y : y + CELL, x : x + CELL] == before[y : y + CELL, x : x + CELL]).all()]
        print("CELLS CHANGED:", moved, "asked for:", only)
    counts = {}
    for s in sources.values():
        counts[s.split(":")[0]] = counts.get(s.split(":")[0], 0) + 1
    print("ATLAS", saved.shape, "cells", len(rects), counts, "kept cells that differ from v3:", changed)


if __name__ == "__main__":
    try:
        main()
    except SystemExit:
        raise
    except BaseException:  # Blender exits 0 on a traceback: an unexpected stop must fail the run, in every mode
        import traceback

        traceback.print_exc()
        print("STOPPED: unexpected error (exit 3); see the traceback", flush=True)
        raise SystemExit(3)
