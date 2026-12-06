"""kitlib: the shared parts of the VoxelWars kit tools (Part B Slice 8a), taken out of tools/models/make_gear.py.

Modules, in import order (each imports only the ones before it):
  rig     game paths, mirror parsers, the R6 rig and its clips (Poser), part halves, frame helpers
  geom    Piece / comp, weld-safe convex solids and the primitives, body rings, trims, normals
  uv      edge-unfolded charts, the per-cell layout and packing (CLASS_SHEET: cell key -> (sheet, x, y))
  paint   materials and styles, raster, edge maps, AO, emblems, dilation, PNG write/read and the pixel hash
  export  piece digest, Blender objects in the export pose, FBX, atlas material, FBX read-back, frozen hashes
  stage   the render stage, id passes, mannequin, contact-sheet compositing
  checks  sweep (check 5), static checks, clean geometry (check 16), card clip (check 15)

Every function was moved verbatim; tools/kit/proof_gear.py shows the refactored make_gear.py still produces every gear
piece digest and both uploaded sheets byte for byte. The defaults of every constant are the class gear's (architecture-gear.md
R2): the studio's kit-quality bar. A recipe that needs other values, or its own roster, calls configure() once, before it
builds anything:

    import kitlib
    kitlib.configure(CLASS_ORDER=[...], CLASS_SHEET={key: (sheet, x, y)}, GEAR=[...], CELL=256, MAX_...=...)

configure() rebinds the name in every kitlib module that holds it (a module that imported it holds its own binding), so
every function reads the new value at call time. A name no module holds is an error. TIER_LOW follows PX_STUD_MIN /
PX_STUD_CARD unless it is given.
"""
from . import rig, geom, uv, paint, export, stage, checks  # noqa: F401

MODULES = (rig, geom, uv, paint, export, stage, checks)


def configure(**kw):
    if ("PX_STUD_MIN" in kw or "PX_STUD_CARD" in kw) and "TIER_LOW" not in kw:
        kw["TIER_LOW"] = kw.get("PX_STUD_MIN", uv.PX_STUD_MIN) / kw.get("PX_STUD_CARD", uv.PX_STUD_CARD)
    for name, value in kw.items():
        holders = [m for m in MODULES if name in vars(m)]
        if not holders:
            raise KeyError("kitlib.configure: no kitlib module holds %s" % name)
        for m in holders:
            setattr(m, name, value)


def value(name):
    """The value every module holds for name (they agree after configure; a disagreement is a bug)."""
    vals = [vars(m)[name] for m in MODULES if name in vars(m)]
    if not vals:
        raise KeyError(name)
    if any(v is not vals[0] and v != vals[0] for v in vals[1:]):
        raise RuntimeError("kitlib: modules disagree on %s" % name)
    return vals[0]
