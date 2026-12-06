"""VoxelWars Slice 11 effect templates: the filing chunk world/43f_file_fx.luau and world/48's FX KEYS block.

Plain Python 3, no Blender. Run it isolated from the game folder (T-Interactive/games/voxelwars):
  python -I tools/kit/make_fx_filing.py --file     writes world/43f_file_fx.luau and world/48_kit_verify.luau's FX KEYS
                                                   block (between its markers; the rest of 48, E6 included, is hand-written)
  python -I tools/kit/make_fx_filing.py --check    exit 1 if 43f or 48's FX KEYS block on disk differs from a fresh render
                                                   (or 48 does not hold the markers exactly once); writes nothing
Spec: reports/v1/roblox-architect-slice11-vfx.md decisions 1-3, 10-13 and 17-18, Feature Design (the Template contract)
and Build Order step 2. The templates are the 34 Folders ServerStorage.KitArt.Fx.Fx_<Id> (decision 2): 10 DropTrail, 6
KillFx, 5 Aura, 5 WinFx and 8 ItemFx (4 Mythic, 4 Legendary). Services.KitArt copies the folder to
ReplicatedStorage.Assets.Fx.Cos at server start while KitAssets.Enabled(); this tool and its chunk never write
ReplicatedStorage.

It reads, and never writes, art/kit/fx/:
  fx-manifest.json        the F0 rows: trails, the emitter plans by key and direction, the beam, the soft textures
  fx-checks.json          capsMix: Aiden's mix (look B soft, KillFx B, Aura A, ribbon-only trails with Trail_Void's A star
                          stream, WinFx AB), the rows it selects and their budgets
  mythic/mythic-manifest.json with mythic/hosts-r2/hosts-manifest.json (the attachment frames on the Slice 10 parts)
  legendary/legendary-manifest.json with legendary/hosts-r2/hosts-manifest.json
  uploaded-fx.json        textures[<texture key>] = { id, tier, file, fileSha1, pixelSha1, size }
and tools/kit/make_fx_tex.py's source text: roblox_props() (the one source of the ParticleEmitter properties; it runs here
on the F0 rows exactly as it ran for the Mythic and Legendary manifests) and the tables it needs, found by ast, without
importing the tool (that needs Blender's numpy).

Each template is a Folder with the contract's attributes (KitKey, KitFamily "Fx", KitSlot, KitStandIn, KitDigest, FxSource,
FxLive, FxQuiet, FxLow, FxLowQuiet, FxSeconds, FxAnchor, plus FxFlashes) holding only Attachments, ParticleEmitters (under an
Attachment, Enabled false), one Trail (DropTrail) or one Beam (Win_Beam). An emitter, trail or beam is named after its
texture key, so world/48 E6 reads its expected id by name. Positions are in the anchor's frame: Spot the ground point, Feet
the feet (the client puts them at the root minus Theme.Fx.Cos.RootAboveFeet), Trail the HumanoidRootPart, Item the host's
Slice 10 part (hosts-r2 partLocalPos; Orientation (0, 180, 0), then the spec's Bottom tilt on a fixed attachment; an orbit
attachment carries OrbitR, OrbitDegs, OrbitPlane and its Right tilt as Tilt).

Exit 2 lists every problem and writes nothing: a manifest that disagrees with capsMix, the spec's 34 rows or the uploads
(id, tier, file, fileSha1, pixelSha1, size), a texture with no uploaded id (unless --allow-standins: that template is then
a stand-in with Theme.Fx.Cos.StandInTexture), an uploaded texture no template uses, a look key the tool does not map, a
budget its emitters do not add up to (within 0.011), a burst or an effect over 40, a flash rate over 3, a Card count that
is not one on KillFx, Aura and WinFx (none elsewhere), a Mythic without exactly one Animated emitter (none below Mythic), a
trail whose TextureLength is not 4 x its rarity width or whose Lifetime is not its rarity's, or a malformed input.
Every run (--file and --check) then reads the rendered chunk's rows back the way its Luau builder reads them (the
defaults, the ids, each Folder attribute, Attachment, ParticleEmitter property and attribute, the trails and the beam) and
refuses (exit 2) on any value that is not the plan's.
F2, the F review redos (Aiden, 2026-11-18; art/kit/fx/f2/f2-manifest.json, written by make_fx_tex.py -- --f2):
  python -I tools/kit/make_fx_filing.py --f2 --file    writes world/43g_redo_fx.luau (builds only the redone templates and
                                                      replaces them in KitArt.Fx, and their Assets.Fx.Cos mirrors if any) and
                                                      world/48g_redo_verify.luau (its read-only check); once every new texture
                                                      has its id in uploaded-fx.json it also rewrites 48's FX KEYS block for the
                                                      redone plan
  python -I tools/kit/make_fx_filing.py --f2 --check   exit 1 if 43g, 48g (or, uploads done, 48's block) differ from a render
The F2 plan is the frozen plan with f2-manifest.json's rows put in by key: its F0 rows replace (or add to) the mix's rows of
the same key, its items replace the item effects, and its trails give a ribbon its new texture. Every template whose KitDigest
is unchanged must also have the same canonical text (every value the builder sets; world/48g and 43g's guard compute the same
text in Studio): that is the proof the untouched templates stay byte-identical, and 43g refuses to write unless Studio's
untouched templates hash as 43f built them. A new texture with no uploaded id yet is "pending": 43g is written with id 0 for
it and refuses to run until a rerun after the uploads; the retired ribbons stay uploaded (43f still uses them). The base run
ignores F2 uploads (43f keeps its 37 ids) and accepts 48's block as either plan's.
Output: LF, UTF-8 without BOM, deterministic (templates sorted by key, emitters in manifest order), laid out as StyLua
(stylua.toml) would, so stylua --check passes on 43f and on 48's block. The chunk's rows are name=value words (see its
legend) to keep it under the 44,000 bytes one execute_luau carries; the run prints each written file's bytes and djb2, and
a chunk over that limit would go by the 49 route (its parts are printed).
"""

import argparse
import ast
import hashlib
import json
import os
import re
import sys

sys.dont_write_bytecode = True
KIT = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, KIT)
import make_filing as mf  # noqa: E402  (the shared chunk helpers: numbers, strings, djb2, the 49 route, LF writes)

GAME = mf.GAME
FX_ART = os.path.join(GAME, "art", "kit", "fx")
WORLD = os.path.join(GAME, "world")
FX_TEX_TOOL = os.path.join(KIT, "make_fx_tex.py")
CHUNK = "43f_file_fx.luau"
VERIFY = "48_kit_verify.luau"
F2_CHUNK = "43g_redo_fx.luau"  # the F review redos: builds and swaps only the redone templates
F2_VERIFY = "48g_redo_verify.luau"  # its read-only check
F2_MANIFEST = os.path.join("f2", "f2-manifest.json")
BLOCK_BEGIN = "-- BEGIN FX KEYS (GENERATED by tools/kit/make_fx_filing.py; --check compares it)"
BLOCK_END = "-- END FX KEYS"
PLAN_VERSION = 1
COLUMNS = 100  # stylua.toml column_width; a tab counts 4
BATCH = 6  # templates built between two task.wait()
PLACE_GUARD = ["assert(", "	game.GameId == 10773531246 and game.PlaceId == 102398406188704,",
               '	"43f runs in the VoxelWars place only"', ")"]  # as StyLua lays it out

# The spec's rows (Feature Design "Rows", decision 3): row Id -> rarity. The 5 upgraded trails keep their rows.
SPEC_ROWS = {
    "Trail_Leaves": "Uncommon", "Trail_Sparks": "Rare", "Trail_Emerald": "Epic", "Trail_Ember": "Legendary",
    "Trail_Void": "Mythic", "Trail_Bubbles": "Common", "Trail_Snow": "Uncommon", "Trail_Petals": "Rare",
    "Trail_Starlight": "Epic", "Trail_Storm": "Legendary",
    "KillFx_Poof": "Common", "KillFx_Confetti": "Uncommon", "KillFx_Leaves": "Rare", "KillFx_Pumpkin": "Epic",
    "KillFx_Thunder": "Legendary", "KillFx_Star": "Mythic",
    "Aura_Fireflies": "Uncommon", "Aura_Leaves": "Rare", "Aura_Frost": "Epic", "Aura_Ember": "Legendary",
    "Aura_Void": "Mythic",
    "WinFx_Confetti": "Uncommon", "WinFx_Fireworks": "Rare", "WinFx_Gold": "Epic", "WinFx_Beam": "Legendary",
    "WinFx_Starfall": "Mythic",
}
# Meta.Cosmetics.ItemFx: the 8 item effects (template Fx_<effect key>).
SPEC_ITEMS = {
    "Mythic_FlameHalo": "Mythic", "Mythic_PrismHalo": "Mythic", "Mythic_Starfall": "Mythic", "Mythic_Void": "Mythic",
    "Legendary_Crown": "Legendary", "Legendary_EmberLantern": "Legendary", "Legendary_Phoenix": "Legendary",
    "Legendary_Thunder": "Legendary",
}
SOURCE_PREFIX = {"Kill_": "KillFx_", "Win_": "WinFx_", "Aura_": "Aura_", "Trail_": "Trail_"}  # manifest key -> row Id
ANCHOR = {"DropTrail": "Trail", "KillFx": "Spot", "Aura": "Feet", "WinFx": "Feet", "ItemFx": "Item"}
AT = {"KillFx": "spot", "Aura": "feet", "WinFx": "feet", "DropTrail": "trail"}  # the manifests' "at" per slot
ONE_SHOT = ("KillFx", "WinFx")
CARD_SLOTS = ("KillFx", "Aura", "WinFx")
# Theme.Fx.Cos rows the templates must agree with (the spec's Config table).
LIFETIME_BY_RARITY = {"Common": 0.5, "Uncommon": 0.5, "Rare": 0.6, "Epic": 0.7, "Legendary": 0.8, "Mythic": 0.8}
LENGTH_PER_WIDTH = 4
TRAIL_MIN_LENGTH = 0.1
TRAIL_Z = 0.5  # Theme.Wardrobe.Wear.Trail.Top/Bottom z: the ribbon's attachments sit 0.5 behind the root's centre
STAND_IN_TEXTURE = "rbxasset://textures/particles/sparkles_main.dds"  # Theme.Fx.Cos.StandInTexture
ITEM_LOW_END = 0.5  # Theme.Fx.Cos.Item.LowEndRate (the manifests' LowEndFactor)
ITEM_PARENTS = ("Shell", "Row1", "Row2", "Row3", "Row4", "Row5")
TOLERANCE = 0.011  # budgets: the manifests round to 0.01
# Decision 13: the emitter whose frame 0 is the card art (texture key, its nth use in the row). Loop books and sprites show
# the whole object on frame 0; a OneShot spark starts as a faint dot (8.5% alpha cover against 31% at its peak), so it is
# the card only where the row has nothing else (Fireworks: its first burst, the pink one).
CARD = {
    "Kill_Poof": ("Fx_Puff", 1), "Kill_Confetti": ("Fx_Confetti", 1), "Kill_Leaves": ("Fx_Leaf", 1),
    "Kill_Pumpkin": ("Fx_Puff", 1), "Kill_Thunder": ("Fx_Bolt", 1), "Kill_Star": ("Fx_Star", 1),
    "Aura_Fireflies": ("Fx_Mote", 1), "Aura_Leaves": ("Fx_Leaf", 1), "Aura_Frost": ("Fx_Snow", 1),
    "Aura_Ember": ("Fx_AuraRing", 1), "Aura_Void": ("Fx_AuraRing", 1),
    "Win_Confetti": ("Fx_Confetti", 1), "Win_Fireworks": ("Fx_Spark", 4), "Win_Gold": ("Fx_Coin", 1),
    "Win_Beam": ("Fx_Star", 1), "Win_Starfall": ("Fx_StarRing", 1),
}
# The F0 look keys this tool reads or maps (roblox_props reads the emitter's look itself).
F0_LOOK = {"at", "shape", "x", "y", "z", "dir", "spread", "speed", "accel", "drag", "size", "alpha", "colour", "le", "lock",
           "inherit", "orient", "zoff", "rot", "spin", "fb", "fps", "low", "quiet", "emit_at", "flash", "animated", "aspect"}
ROBLOX_KEYS = ("Texture", "Rate", "Lifetime", "Speed", "SpreadAngle", "EmissionDirection", "Acceleration", "Drag", "Size",
               "Transparency", "Color", "LightEmission", "LockedToPart", "VelocityInheritance", "Orientation", "ZOffset",
               "Rotation", "RotSpeed", "FlipbookLayout", "FlipbookMode", "FlipbookFramerate", "FlipbookStartRandom",
               "Enabled")
ITEM_EXTRA = {"RateQuiet", "LowEndFactor", "Tilt", "role", "attachment"}
SHAPES = {"sphere": "Sphere", "disc": "Disc", "ring": "Ring", "cyl": "Cylinder"}
ROLES = (("(the body)", "Body"), ("(the accent)", "Accent"), ("(the signature)", "Signature"))
HEX = re.compile(r"^#[0-9A-Fa-f]{6}\Z")
WORD = re.compile(r"^[A-Za-z0-9_#:.;,\-]+\Z")  # a row value: no space, "=" or "|"
# An emitter row's fields, in order. The DEFAULTABLE ones are left out where they equal the chunk's DEFAULTS, which
# hold each one's commonest value over the 80 emitters (ties: the smaller text), so most rows stay short.
FIELDS = ("T", "Rate", "Life", "Speed", "Spread", "Dir", "Accel", "Drag", "Size", "Alpha", "Color", "LE", "Lock",
          "Inherit", "Orient", "ZOffset", "Rot", "Spin", "Book", "Mode", "Fps", "Random")
DEFAULTABLE = ("Rate", "Speed", "Spread", "Dir", "Accel", "Drag", "Alpha", "Color", "LE", "Lock", "Inherit", "Orient",
               "ZOffset", "Rot", "Spin", "Book", "Random")
ATTRIBUTE_ORDER = ("Parent", "Stream", "OrbitR", "OrbitDegs", "OrbitPlane", "Tilt", "EmitCount", "EmitAt", "LowCount",
                   "Rate", "LowRate", "RateFull", "RateQuiet", "Role", "Card", "Animated", "Flash", "Shape", "ShapeSize",
                   "Aspect")
STRING_ATTRIBUTES = ("EmitAt", "Role", "Shape", "OrbitPlane", "Parent")
VECTOR_ATTRIBUTES = ("ShapeSize",)

Problems = mf.Problems
num = mf.lua_number
string = mf.lua_string


# ─── Inputs ──────────────────────────────────────────────────────────────────────


def refuse_constant(name):
    raise ValueError("%s in JSON" % name)


def load_json(path, problems):
    try:
        with open(path, encoding="utf-8") as handle:
            return json.load(handle, parse_constant=refuse_constant)
    except (OSError, ValueError, RecursionError) as error:
        problems.append("%s: not readable JSON (%s)" % (mf.rel(path), error))
        return None


def tool_tables(path, problems):
    """make_fx_tex.py's roblox_props and the tables this tool needs, from its source text (ast; nothing is imported)."""
    wanted = {"ORIENT", "EMIT_DIR", "MYTHIC_LOW_END", "TRAIL_WIDTH", "TRAIL_WIDTH_SCALE", "TRAIL_ALPHA", "MYTHIC_TWINKLE",
              "LEGENDARY_FLASH", "GLOW_STEP", "F0_MIX", "MAX_BURST", "MAX_FLASH_HZ"}
    source = mf.read_text(path)
    tables, function = {}, None
    for node in ast.parse(source).body:
        if isinstance(node, ast.Assign) and len(node.targets) == 1 and isinstance(node.targets[0], ast.Name):
            if node.targets[0].id in wanted:
                tables[node.targets[0].id] = ast.literal_eval(node.value)
        elif isinstance(node, ast.FunctionDef) and node.name == "roblox_props":
            function = ast.get_source_segment(source, node)
    missing = sorted(wanted - set(tables))
    if missing or function is None:
        problems.append("%s: no %s" % (mf.rel(path), ", ".join(missing + ([] if function else ["roblox_props"]))))
        return None, None, None
    return tables, function, hashlib.sha1(function.encode("utf-8")).hexdigest()


def roblox_props_from(function, tables, layouts):
    """The tool's roblox_props, run in a namespace holding the tables it reads (each texture's grid from the manifests)."""
    namespace = {
        "EMIT_DIR": tables["EMIT_DIR"], "ORIENT": tables["ORIENT"], "MYTHIC_LOW_END": tables["MYTHIC_LOW_END"],
        "PARTICLE_ROWS": {k: (k, "sprite" if n == 1 else "flipbook") for k, (tier, n) in layouts.items() if tier == "f0"},
        "MYTHIC_TEX": {k: (k, "flipbook", n) for k, (tier, n) in layouts.items() if tier == "mythic"},
        "LEGENDARY_TEX": {k: (k, "flipbook", n) for k, (tier, n) in layouts.items() if tier == "legendary"},
        "F2_TEX": {k: (k, "flipbook", n) for k, (tier, n) in layouts.items() if tier == "f2"},
    }
    exec(compile(function, FX_TEX_TOOL, "exec"), namespace)  # the repo's own tool text, found by ast above
    return namespace["roblox_props"]


def grid_of(layout):
    if layout in (None, "None"):
        return 1
    match = re.match(r"^Grid(\d)x\1\Z", layout)
    if not match:
        raise Problems(["unknown flipbook layout %r" % (layout,)])
    return int(match.group(1))


def soft_textures(manifest, tier, problems):
    """{texture key: its soft-style entry} of one tier's manifest."""
    out = {}
    for entry in manifest["textures"]:
        if entry["style"] != "soft":
            continue
        if entry["key"] in out:
            problems.append("%s: soft texture %s listed twice" % (tier, entry["key"]))
        out[entry["key"]] = dict(entry, tier=tier)
    return out


def uploaded_ids(record, textures, problems):
    """{texture key: id} of the uploads that match the frozen textures; problems for the rest (an id 0 is no upload)."""
    ids, seen = {}, {}
    entries = record.get("textures")
    if not isinstance(entries, dict):
        problems.append("uploaded-fx.json: no textures table")
        return ids
    for key in sorted(entries):
        entry = entries[key]
        texture = textures.get(key)
        if texture is None:
            problems.append("uploaded-fx.json: %s is not a soft texture of the three tiers" % key)
            continue
        identifier = entry.get("id")
        if identifier == 0 and not isinstance(identifier, bool):
            continue
        if isinstance(identifier, bool) or not isinstance(identifier, int) or not 0 < identifier < 2 ** 53:
            problems.append("uploaded-fx.json: %s id %r is not a positive integer under 2^53" % (key, identifier))
            continue
        for field, want in (("tier", texture["tier"]), ("file", texture["file"]), ("fileSha1", texture["fileSha1"]),
                            ("pixelSha1", texture["pixelSha1"]), ("size", texture["size"])):
            if entry.get(field) != want:
                problems.append("uploaded-fx.json: %s %s %r is not the manifest's %r" % (key, field, entry.get(field), want))
        if identifier in seen:
            problems.append("uploaded-fx.json: %s and %s share id %d" % (seen[identifier], key, identifier))
        seen[identifier] = key
        ids[key] = identifier
    return ids


# ─── Row values ──────────────────────────────────────────────────────────────────


def word(text, what):
    if not isinstance(text, str) or not WORD.match(text):
        raise Problems(["%s: %r cannot be a row value (a space, = or | in it)" % (what, text)])
    return text


def seq_text(keys, what):
    """A NumberSequence as "t:v,t:v" (first t 0, last t 1, rising, 2 to 20 keys)."""
    if not isinstance(keys, (list, tuple)) or not 2 <= len(keys) <= 20:
        raise Problems(["%s: %r is not a sequence of 2 to 20 keys" % (what, keys)])
    times = [float(k[0]) for k in keys]
    if times[0] != 0 or times[-1] != 1 or any(b <= a for a, b in zip(times, times[1:])):
        raise Problems(["%s: key times %r do not rise from 0 to 1" % (what, times)])
    return ",".join("%s:%s" % (num(t), num(v)) for t, v in keys)


def colour_text(keys, what):
    if isinstance(keys, str):
        keys = [(0, keys), (1, keys)]
    seq_text([(k[0], 0) for k in keys], what)
    for _, hexcode in keys:
        if not isinstance(hexcode, str) or not HEX.match(hexcode):
            raise Problems(["%s: %r is not a #RRGGBB colour" % (what, hexcode)])
    if len(keys) == 2 and keys[0][1].upper() == keys[1][1].upper():
        return keys[0][1].upper()  # one colour throughout
    return ",".join("%s:%s" % (num(t), h.upper()) for t, h in keys)


def pair(values, what):
    if not isinstance(values, (list, tuple)) or len(values) != 2 or float(values[1]) < float(values[0]):
        raise Problems(["%s: %r is not a (low, high) pair" % (what, values)])
    if num(values[0]) == num(values[1]):
        return num(values[0])  # a,a
    return "%s,%s" % (num(values[0]), num(values[1]))


def vec2_text(values, what):
    """A Vector2 as "x,y", or "x" for x,x (SpreadAngle: x and y keep their order)."""
    if not isinstance(values, (list, tuple)) or len(values) != 2:
        raise Problems(["%s: %r is not two numbers" % (what, values)])
    return num(values[0]) if num(values[0]) == num(values[1]) else "%s,%s" % (num(values[0]), num(values[1]))


def vec_text(values):
    return ",".join(num(v) for v in values)


def value_text(value, what):
    if isinstance(value, bool):
        return mf.lua_bool(value)
    if isinstance(value, (int, float)):
        return num(value)
    return word(value, what)


def row_text(fields, attributes, what):
    """ "a=b c=d | e=f": the fields, then the attributes in ATTRIBUTE_ORDER."""
    order = {name: i for i, name in enumerate(ATTRIBUTE_ORDER)}
    unknown = sorted(set(attributes) - set(order))
    if unknown:
        raise Problems(["%s: attributes %s are not in ATTRIBUTE_ORDER" % (what, unknown)])
    text = " ".join("%s=%s" % (k, word(v, what)) for k, v in fields)
    if attributes:
        text += " | " + " ".join("%s=%s" % (k, value_text(attributes[k], what))
                                 for k in sorted(attributes, key=lambda n: order[n]))
    return text


def emitter_values(props, what, layouts):
    """An emitter's row values (FIELDS) from roblox_props' properties, every one; render() leaves the defaults out."""
    if sorted(props) != sorted(ROBLOX_KEYS):
        raise Problems(["%s: properties %s are not roblox_props' %s" % (what, sorted(props), sorted(ROBLOX_KEYS))])
    if props["Enabled"] is not False:
        raise Problems(["%s: Enabled is not false" % what])
    texture = props["Texture"]
    if texture not in layouts:
        raise Problems(["%s: %s is not a soft texture" % (what, texture)])
    if grid_of(props["FlipbookLayout"]) != layouts[texture][1]:
        raise Problems(["%s: FlipbookLayout %s is not %s's grid" % (what, props["FlipbookLayout"], texture)])
    if props["FlipbookLayout"] != "None" and props["FlipbookMode"] not in ("Loop", "OneShot"):
        raise Problems(["%s: a flipbook with no FlipbookMode" % what])
    if props["FlipbookMode"] == "Loop" and not props["FlipbookFramerate"]:
        raise Problems(["%s: a Loop flipbook with no FlipbookFramerate" % what])
    life = props["Lifetime"]
    if not 0 < float(life[0]) <= float(life[1]) <= 20:
        raise Problems(["%s: Lifetime %r is not within (0, 20]" % (what, life)])
    if not 0 <= float(props["LightEmission"]) <= 1 or not 0 <= float(props["Rate"]) <= 400:
        raise Problems(["%s: LightEmission or Rate out of range" % what])
    for field in ("EmissionDirection", "Orientation", "FlipbookLayout"):
        if not re.match(r"^[A-Za-z0-9]+\Z", props[field]):
            raise Problems(["%s: %s %r is not an enum item name" % (what, field, props[field])])
    values = {
        "T": texture, "Rate": num(props["Rate"]), "Life": pair(life, what),
        "Speed": pair(props["Speed"], what), "Spread": vec2_text(props["SpreadAngle"], what),
        "Dir": props["EmissionDirection"], "Accel": vec_text(props["Acceleration"]), "Drag": num(props["Drag"]),
        "Size": seq_text(props["Size"], what + " Size"), "Alpha": seq_text(props["Transparency"], what + " Transparency"),
        "Color": colour_text(props["Color"], what + " Color"), "LE": num(props["LightEmission"]),
        "Lock": mf.lua_bool(props["LockedToPart"]), "Inherit": num(props["VelocityInheritance"]),
        "Orient": props["Orientation"], "ZOffset": num(props["ZOffset"]), "Rot": pair(props["Rotation"], what),
        "Spin": pair(props["RotSpeed"], what), "Book": props["FlipbookLayout"], "Random": mf.lua_bool(
            props["FlipbookStartRandom"]),
    }
    if props["FlipbookMode"]:
        values["Mode"] = props["FlipbookMode"]
    if props["FlipbookFramerate"]:
        values["Fps"] = num(props["FlipbookFramerate"])
    return values


# ─── Plans ───────────────────────────────────────────────────────────────────────


def life_max(props):
    return float(props["Lifetime"][1])


def f0_emitter(effect, index, look_row, roblox_props, layouts, limits):
    """One F0 emitter: (its attachment name and position, its plan); a trail's goes on Stream."""
    key, slot = effect["key"], effect["slot"]
    what = "%s emitter %d" % (key, index)
    texture, rate, life, burst = look_row["texture"], look_row["rate"], look_row["lifetime"], look_row["burst"]
    look = {k: v for k, v in look_row.items() if k not in ("texture", "rate", "lifetime", "burst")}
    unknown = sorted(set(look) - F0_LOOK)
    if unknown:
        raise Problems(["%s: look keys %s are not mapped (a full-only tier is not in the mix)" % (what, unknown)])
    if look.get("at") != AT[slot]:
        raise Problems(["%s: at %r, the %s anchor is %r" % (what, look.get("at"), slot, AT[slot])])
    props = roblox_props(texture, rate, life, burst, look)
    if set(props) - set(ROBLOX_KEYS) - {"RateQuiet", "LowEndFactor"}:
        raise Problems(["%s: roblox_props gave %s (an F0 emitter has no tilt)" % (what, sorted(set(props) - set(ROBLOX_KEYS)))])
    props = {k: props[k] for k in ROBLOX_KEYS}  # RateQuiet and LowEndFactor are the item tiers' (attributes below)
    attributes = {}
    low = look.get("low", (rate * 0.5, burst // 2))
    if slot in ONE_SHOT:
        times = look.get("emit_at", [0.0])
        if rate != 0 or burst < 1 or low[0] != 0 or not times or any(float(t) < 0 for t in times):
            raise Problems(["%s: a one-shot needs Rate 0, a burst, low rate 0 and emit times >= 0" % what])
        attributes.update(EmitCount=burst, EmitAt=";".join(num(t) for t in times), LowCount=int(low[1]))
        plan = {"kind": "oneshot", "count": burst, "low": int(low[1]), "times": [float(t) for t in times]}
    else:
        if burst != 0 or not rate > 0:
            raise Problems(["%s: a loop needs a Rate and no burst" % what])
        quiet = float(look.get("quiet", rate))
        low_rate = min(quiet, float(low[0]))
        attributes.update(Rate=rate, LowRate=low_rate)
        plan = {"kind": "loop", "rate": float(rate), "quiet": quiet, "lowRate": low_rate}
    if burst > limits["maxBurst"]:
        raise Problems(["%s: a burst of %d over %d" % (what, burst, limits["maxBurst"])])
    if look.get("animated"):
        attributes["Animated"] = True
    if look.get("flash"):
        attributes["Flash"] = look["flash"]
    if look.get("aspect"):
        attributes["Aspect"] = look["aspect"]
    shape = look.get("shape", ["point"])
    if shape[0] != "point":
        r = float(shape[1])
        size = {"sphere": (2 * r, 2 * r, 2 * r), "disc": (2 * r, 0, 2 * r), "ring": (2 * r, 0, 2 * r),
                "cyl": (2 * r, float(shape[2]) if len(shape) > 2 else 0.0, 2 * r)}.get(shape[0])
        if size is None:
            raise Problems(["%s: shape %r is not mapped" % (what, shape)])
        attributes["Shape"] = SHAPES[shape[0]]
        attributes["ShapeSize"] = vec_text(size)
    short = texture[3:] if texture.startswith("Fx_") else texture
    if slot == "DropTrail":
        if any(k in look for k in ("x", "y", "z")):
            raise Problems(["%s: a trail stream sits on Stream (0, 0, %s), not at an offset" % (what, num(TRAIL_Z))])
        name, position = "Stream", (0.0, 0.0, TRAIL_Z)
    else:
        name, position = "%s_%d" % (short, index), tuple(float(look.get(a, 0)) for a in ("x", "y", "z"))
    plan.update(texture=texture, props=props, attributes=attributes, life=life_max(props),
                flash=float(look.get("flash", 0)), attachment=name)
    plan["values"] = emitter_values(props, what, layouts)
    return name, position, plan


def f0_parts(effect, roblox_props, layouts, limits):
    """A KillFx, Aura or WinFx row's (or a trail's stream) attachments and emitter plans; marks its Card."""
    parts, plans, uses = [], [], {}
    for index, look_row in enumerate(effect["emitters"], 1):
        name, position, plan = f0_emitter(effect, index, look_row, roblox_props, layouts, limits)
        uses[plan["texture"]] = uses.get(plan["texture"], 0) + 1
        if CARD.get(effect["key"]) == (plan["texture"], uses[plan["texture"]]):
            plan["attributes"]["Card"] = True
        plans.append(plan)
        if not parts or parts[-1]["name"] != name:
            parts.append({"name": name, "position": position, "orientation": None,
                          "attributes": {"Stream": True} if name == "Stream" else {}})
    return parts, plans


def budget_of(plans):
    """CosFx.TemplateLive's sums (full, quiet, low, low quiet) from the emitter plans, rounded to 0.01."""
    full = quiet = low = low_quiet = 0.0
    for p in plans:
        if p["kind"] == "oneshot":
            n = len(p["times"])
            full += p["count"] * n
            quiet += p["count"] * n
            low += p["low"] * n
            low_quiet += p["low"] * n
        elif p["kind"] == "loop":
            full += p["rate"] * p["life"]
            quiet += p["quiet"] * p["life"]
            low += p["lowRate"] * p["life"]
            low_quiet += p["lowRate"] * p["life"]
        else:
            full += p["rateFull"] * p["life"]
            quiet += p["rateQuiet"] * p["life"]
            low += p["rateFull"] * ITEM_LOW_END * p["life"]
            low_quiet += p["rateQuiet"] * ITEM_LOW_END * p["life"]
    return [round(x + 1e-9, 2) for x in (full, quiet, low, low_quiet)]


def flashes_of(plans):
    """The most flashes in any one second of one play at full: a one-shot's Flash x EmitCount inside a 1 s window, an item
    or loop emitter's Flash x its full rate (each particle flares once)."""
    events = sorted((t, p["flash"] * p["count"]) for p in plans if p["kind"] == "oneshot" and p["flash"]
                    for t in p["times"])
    worst = max((sum(n for t, n in events if t0 <= t < t0 + 1) for t0, _ in events), default=0.0)
    worst += sum(p["rateFull"] * p["flash"] for p in plans if p["kind"] == "item")
    worst += sum(p["rate"] * p["flash"] for p in plans if p["kind"] == "loop")
    return round(worst + 1e-9, 2)


def finish(template, plans, want_budget, problems, limits):
    """The checks every template passes: budget, burst and live caps, flashes, Card, Animated and the glow step."""
    key = template["key"]
    if any(v is None for v in want_budget):
        problems.append("%s: no budget in the manifests" % key)
        want_budget = [0, 0, 0, 0]
    got = budget_of(plans)
    if not all(abs(a - float(b)) <= TOLERANCE for a, b in zip(got, want_budget)):
        problems.append("%s: its emitters add up to %s, the manifests say %s" % (key, got, want_budget))
    template["budget"] = [float(b) for b in want_budget]
    template["plans"] = plans
    if template["budget"][0] > limits["maxLive"]:
        problems.append("%s: %s live, over %d" % (key, template["budget"][0], limits["maxLive"]))
    template["flashes"] = flashes_of(plans)
    if template["flashes"] > limits["maxFlash"]:
        problems.append("%s: %s flashes a second, over %d" % (key, template["flashes"], limits["maxFlash"]))
    cards = sum(1 for p in plans if p["attributes"].get("Card"))
    if cards != (1 if template["slot"] in CARD_SLOTS else 0):
        problems.append("%s: %d Card emitters" % (key, cards))
    animated = sum(1 for p in plans if p["attributes"].get("Animated"))
    if animated != (1 if template["rarity"] == "Mythic" else 0):
        problems.append("%s: %d Animated emitters (Mythic needs exactly 1, below Mythic none)" % (key, animated))
    template["animated"] = animated
    if template["slot"] != "ItemFx":
        for p in plans:
            if float(p["props"]["LightEmission"]) > limits["glow"][template["rarity"]] + 1e-9:
                problems.append("%s: %s LightEmission %s over the %s step" % (key, p["texture"],
                                                                            p["props"]["LightEmission"],
                                                                            template["rarity"]))
    template["textures"] = sorted({p["texture"] for p in plans} | set(template.get("ownTextures", [])))


def trail_common(tables, key):
    """The fields every DropTrail ribbon shares (the chunk's TRAIL_COMMON): the attachments, the F0 WidthScale and
    Transparency keys, MinLength and Color white (the texture carries the colour)."""
    return [("A0", "TrailA"), ("A1", "TrailB"), ("Width", seq_text(tables["TRAIL_WIDTH_SCALE"], key + " WidthScale")),
            ("Alpha", seq_text(tables["TRAIL_ALPHA"], key + " Transparency")), ("MinLength", num(TRAIL_MIN_LENGTH)),
            ("Color", "#FFFFFF")]


def row_id(source):
    for prefix, to in SOURCE_PREFIX.items():
        if source.startswith(prefix):
            return to + source[len(prefix):]
    raise Problems(["%s: no row prefix" % source])


def item_template(tier, effect, host, layouts, tables, limits, problems):
    key = effect["key"]
    if host is None or host.get("effect") != key:
        raise Problems(["%s: hosts-r2 has no host %s for it" % (key, effect.get("host"))])
    spec, frames = effect["attachments"], host["attachments"]
    if list(spec) != list(frames):
        raise Problems(["%s: attachments %s are not hosts-r2's %s" % (key, list(spec), list(frames))])
    flash_set = set(tables["MYTHIC_TWINKLE"] if tier == "Mythic" else tables["LEGENDARY_FLASH"])
    parts, plans, roles = [], [], []
    for name, a in spec.items():
        frame = frames[name]
        if frame["specPos"] != a["pos"] or frame["partLocalOrientationFirst"] != [0, 180, 0]:
            raise Problems(["%s.%s: hosts-r2's frame is not the manifest's (pos or the half turn)" % (key, name)])
        if frame["part"] not in ITEM_PARENTS:
            raise Problems(["%s.%s: part %r is not Shell or Row1..Row5" % (key, name, frame["part"])])
        attributes = {"Parent": frame["part"]}
        orientation = (0.0, 180.0, 0.0)
        ems = [em for em in effect["emitters"] if em.get("attachment") == name]
        if not ems:
            problems.append("%s.%s: an attachment with no emitter" % (key, name))
        tilts = {float(em["Tilt"]) for em in ems if "Tilt" in em}
        if len(tilts) > 1:
            raise Problems(["%s.%s: emitters with different tilts %s" % (key, name, sorted(tilts))])
        tilt = tilts.pop() if tilts else 0.0
        if "orbit" in a:
            orbit = a["orbit"]
            if orbit.get("plane") not in ("xz", "xy"):
                raise Problems(["%s.%s: orbit plane %r" % (key, name, orbit.get("plane"))])
            if any("Tilt" in em and em["EmissionDirection"] != "Right" for em in ems):
                raise Problems(["%s.%s: an orbit's tilt is the spec's Right tilt" % (key, name)])
            attributes.update(OrbitR=float(orbit["r"]), OrbitDegs=float(orbit["degs"]),
                              OrbitPlane=orbit["plane"].upper(), Tilt=tilt)
        elif tilt:
            if any("Tilt" in em and em["EmissionDirection"] != "Bottom" for em in ems):
                raise Problems(["%s.%s: a fixed attachment's tilt is the spec's Bottom tilt" % (key, name)])
            orientation = (-tilt, 180.0, 0.0)
        for em in ems:
            what = "%s %s %s" % (key, name, em.get("Texture"))
            extra = set(em) - set(ROBLOX_KEYS)
            if extra - ITEM_EXTRA:
                raise Problems(["%s: keys %s are not mapped" % (what, sorted(extra - ITEM_EXTRA))])
            if em.get("LowEndFactor") != ITEM_LOW_END:
                raise Problems(["%s: LowEndFactor %r is not %s" % (what, em.get("LowEndFactor"), ITEM_LOW_END)])
            props = {k: em[k] for k in ROBLOX_KEYS}
            role = next((r for text, r in ROLES if text in em.get("role", "")), "Detail")
            roles.append(role)
            rate_full, rate_quiet = float(em["Rate"]), float(em["RateQuiet"])
            if not 0 <= rate_quiet <= rate_full:
                raise Problems(["%s: RateQuiet %s is not within 0..Rate %s" % (what, rate_quiet, rate_full)])
            attrs = {"RateFull": rate_full, "RateQuiet": rate_quiet, "Role": role}
            flash = 1.0 if em["Texture"] in flash_set else 0.0
            if flash:
                attrs["Flash"] = 1
            if tier == "Mythic" and role == "Signature":
                attrs["Animated"] = True
            plans.append({"kind": "item", "rateFull": rate_full, "rateQuiet": rate_quiet, "life": life_max(props),
                          "texture": em["Texture"], "props": props, "attributes": attrs, "flash": flash,
                          "attachment": name, "values": emitter_values(props, what, layouts)})
        parts.append({"name": name, "position": tuple(float(v) for v in frame["partLocalPos"]),
                      "orientation": orientation, "attributes": attributes})
    if any(em.get("attachment") not in spec for em in effect["emitters"]):
        raise Problems(["%s: an emitter on an attachment the effect does not list" % key])
    lead = "Body" if tier == "Mythic" else "Accent"
    if roles.count("Signature") != 1 or roles.count(lead) != 1:
        problems.append("%s: roles %s need one %s and one Signature" % (key, roles, lead))
    live = effect["live"]
    template = {"key": "Fx_" + key, "slot": "ItemFx", "source": key, "anchor": ANCHOR["ItemFx"], "rarity": tier,
                "width": 0.0, "parts": parts, "trail": None, "beam": None,
                "seconds": round(max(p["life"] for p in plans) + 1e-9, 2)}
    finish(template, plans, [live["full"], live["quiet"], live["lowFull"], live["lowQuiet"]], problems, limits)
    want_flashes = live.get("twinklesPerSecond", live.get("flashesPerSecond"))
    if want_flashes is None or abs(template["flashes"] - float(want_flashes)) > TOLERANCE:
        problems.append("%s: Flash emitters' RateFull %s is not the manifest's %s a second" % (key, template["flashes"],
                                                                                              want_flashes))
    return template


def build_plans(where, allow_standins, f2=False):
    """Every template's plan, the upload ids, the plan digest, roblox_props' sha1 and the texture keys used, and the F2 facts
    (pending uploads). f2: the F review redos put in by key (f2-manifest.json)."""
    problems = []
    fx = load_json(os.path.join(where.art, "fx-manifest.json"), problems)
    checks = load_json(os.path.join(where.art, "fx-checks.json"), problems)
    mythic = load_json(os.path.join(where.art, "mythic", "mythic-manifest.json"), problems)
    mythic_hosts = load_json(os.path.join(where.art, "mythic", "hosts-r2", "hosts-manifest.json"), problems)
    legendary = load_json(os.path.join(where.art, "legendary", "legendary-manifest.json"), problems)
    legendary_hosts = load_json(os.path.join(where.art, "legendary", "hosts-r2", "hosts-manifest.json"), problems)
    uploads = load_json(where.uploaded, problems)
    tables, function, function_sha1 = tool_tables(where.tool, problems)
    f2_path = os.path.join(where.art, F2_MANIFEST)
    redo = load_json(f2_path, problems) if os.path.exists(f2_path) else None
    if f2 and redo is None and not problems:
        problems.append("%s: no F2 manifest (run make_fx_tex.py -- --f2 first)" % mf.rel(f2_path))
    if problems:
        raise Problems(problems)

    textures = {}
    for manifest, tier in ((fx, "f0"), (mythic, "mythic"), (legendary, "legendary")) + (((redo, "f2"),) if redo else ()):
        for k, v in soft_textures(manifest, tier, problems).items():
            if k in textures:
                problems.append("texture key %s is in two tiers" % k)
            textures[k] = v
    layouts = {k: (v["tier"], grid_of(v.get("layout"))) for k, v in textures.items()}
    roblox_props = roblox_props_from(function, tables, layouts)
    limits = {"maxBurst": tables["MAX_BURST"], "maxLive": tables["MAX_BURST"], "maxFlash": tables["MAX_FLASH_HZ"],
              "glow": tables["GLOW_STEP"]}

    caps = checks["capsMix"]
    mix = caps["mix"]
    if mix != tables["F0_MIX"] or caps.get("pass") is not True or caps.get("look") != "soft":
        problems.append("capsMix: mix %s (pass %s, look %s) is not the tool's F0_MIX %s" % (
            mix, caps.get("pass"), caps.get("look"), tables["F0_MIX"]))
    budgets = caps["f0"]["effects"]
    chosen = [e for e in fx["effects"] if e["slot"] in mix and mix[e["slot"]] in e["directions"]]
    added_streams, ribbon_texture, redo_items = [], {}, {}
    if f2:
        budgets = dict(budgets)
        for e in redo["effects"]:
            if e["slot"] not in mix or mix[e["slot"]] not in e["directions"]:
                problems.append("f2: %s %s is not in the mix's %s direction" % (e["key"], e["directions"], e["slot"]))
                continue
            budgets[e["key"]] = {"slot": e["slot"], "rarity": e["rarity"], "live": e["live"], "quiet": e["quiet"], "low": e["low"]}
            hit = [i for i, c in enumerate(chosen) if c["key"] == e["key"]]
            if hit:
                chosen[hit[0]] = e
            elif e["slot"] == "DropTrail":
                chosen.append(e)
                added_streams.append(e["key"])
            else:
                problems.append("f2: %s replaces no row of the mix" % e["key"])
        ribbon_texture = {t["key"]: t["texture"] for t in redo["trails"]}
        redo_items = {e["key"]: e for e in redo["items"]}
    by_key = {}
    for e in chosen:
        if e["key"] in by_key:
            problems.append("%s: two rows in the mix" % e["key"])
        by_key[e["key"]] = e
    rows = caps["rows"]
    for slot in CARD_SLOTS:
        got = [e["key"] for e in chosen if e["slot"] == slot]
        if got != rows[slot]:
            problems.append("capsMix rows %s %s are not the manifest's mix %s" % (slot, rows[slot], got))
    if [e["key"] for e in chosen if e["slot"] == "DropTrail"] != rows["DropTrail"]["particles"] + added_streams:
        problems.append("capsMix DropTrail particles %s are not the mix's" % rows["DropTrail"]["particles"])
    if list(fx["beams"]) != rows["beams"]:
        problems.append("capsMix beams %s are not fx-manifest's %s" % (rows["beams"], list(fx["beams"])))

    templates = []
    # DropTrail: the ribbon, and Trail_Void's star stream.
    if [t["key"] for t in fx["trails"]] != rows["DropTrail"]["ribbons"]:
        problems.append("capsMix ribbons %s are not fx-manifest's trails" % rows["DropTrail"]["ribbons"])
    for t in fx["trails"]:
        key, rarity = t["key"], t["rarity"]
        width = float(tables["TRAIL_WIDTH"][rarity])
        if abs(float(t["textureLength"]) - LENGTH_PER_WIDTH * width) > 1e-6:
            problems.append("%s: TextureLength %s is not %d x width %s" % (key, t["textureLength"], LENGTH_PER_WIDTH,
                                                                           width))
        if abs(float(t["lifetime"]) - LIFETIME_BY_RARITY[rarity]) > 1e-6 or t["mode"] != "Wrap":
            problems.append("%s: Lifetime %s or mode %s is not the %s row's" % (key, t["lifetime"], t["mode"], rarity))
        if float(t["lightEmission"]) > tables["GLOW_STEP"][rarity] + 1e-9:
            problems.append("%s: LightEmission %s over the %s step" % (key, t["lightEmission"], rarity))
        parts = [{"name": "TrailA", "position": (0.0, width / 2, TRAIL_Z), "orientation": None, "attributes": {}},
                 {"name": "TrailB", "position": (0.0, -width / 2, TRAIL_Z), "orientation": None, "attributes": {}}]
        plans = []
        if key in by_key:
            stream_parts, plans = f0_parts(by_key[key], roblox_props, layouts, limits)
            parts += stream_parts
        texture = ribbon_texture.get(key, key)
        ribbon = [("T", texture), ("Length", num(t["textureLength"])), ("Life", num(t["lifetime"])),
                  ("LE", num(t["lightEmission"])), ("StandInColor", colour_text([(0, t["color"]), (1, t["color2"])], key))]
        ribbon += trail_common(tables, key)
        template = {"key": "Fx_" + row_id(key), "slot": "DropTrail", "source": key, "anchor": ANCHOR["DropTrail"],
                    "rarity": rarity, "width": width, "parts": parts, "trail": ribbon, "beam": None,
                    "seconds": round(max([float(t["lifetime"])] + [p["life"] for p in plans]) + 1e-9, 2),
                    "ownTextures": [texture]}
        b = budgets.get(key, {})
        finish(template, plans, [b.get("live"), b.get("quiet"), b.get("low"), b.get("low")], problems, limits)
        templates.append(template)
    # KillFx, Aura and WinFx.
    for e in chosen:
        if e["slot"] == "DropTrail":
            continue
        key = e["key"]
        parts, plans = f0_parts(e, roblox_props, layouts, limits)
        template = {"key": "Fx_" + row_id(key), "slot": e["slot"], "source": key, "anchor": ANCHOR[e["slot"]],
                    "rarity": e["rarity"], "width": 0.0, "parts": parts, "trail": None, "beam": None}
        if e["slot"] in ONE_SHOT:
            seconds = max(max(p["times"]) + p["life"] for p in plans)
        else:
            seconds = max(p["life"] for p in plans)
        use = fx["beams"].get(key)
        if use:
            parts += [{"name": "BeamBase", "position": (0.0, 0.0, 0.0), "orientation": None, "attributes": {}},
                      {"name": "BeamTop", "position": (0.0, float(use["height"]), 0.0), "orientation": None,
                       "attributes": {}}]
            template["beam"] = [("T", use["texture"]), ("A0", "BeamBase"), ("A1", "BeamTop"),
                                ("Width0", num(use["width0"])), ("Width1", num(use["width1"])), ("LE", num(use["le"])),
                                ("Length", num(textures[use["texture"]]["studs"])),
                                ("Fade", seq_text(use["alpha"], key + " beam fade")),
                                ("FadeSeconds", num(use["seconds"]))]
            template["ownTextures"] = [use["texture"]]
            seconds = max(seconds, float(use["seconds"]))
        template["seconds"] = round(seconds + 1e-9, 2)
        b = budgets.get(key, {})
        want = [b.get("live"), b.get("quiet"), b.get("low"), b.get("low")]
        if [e["live"], e["quiet"], e["low"]] != want[:3]:
            problems.append("%s: fx-manifest budget %s is not capsMix's %s" % (key, [e["live"], e["quiet"], e["low"]],
                                                                             want))
        finish(template, plans, want, problems, limits)
        templates.append(template)
    # The Mythic and Legendary item effects.
    for manifest, hosts, tier in ((mythic, mythic_hosts, "Mythic"), (legendary, legendary_hosts, "Legendary")):
        for effect in manifest["effects"]:
            effect = redo_items.get(effect["key"], effect)
            if effect.get("tier", tier) != tier:
                problems.append("f2: %s is tier %s, not %s" % (effect["key"], effect.get("tier"), tier))
            templates.append(item_template(tier, effect, hosts["hosts"].get(effect["host"]), layouts, tables, limits,
                                           problems))

    # The spec's 34.
    got_rows = {t["key"][3:]: t["rarity"] for t in templates if t["slot"] != "ItemFx"}
    got_items = {t["source"]: t["rarity"] for t in templates if t["slot"] == "ItemFx"}
    if got_rows != SPEC_ROWS:
        problems.append("rows %s are not the spec's %s" % (sorted(got_rows.items()), sorted(SPEC_ROWS.items())))
    if got_items != SPEC_ITEMS:
        problems.append("items %s are not the spec's %s" % (sorted(got_items.items()), sorted(SPEC_ITEMS.items())))
    names = [t["key"] for t in templates]
    if len(set(names)) != len(names):
        problems.append("two templates share a key")
    for t in templates:
        seen = set()
        for part in t["parts"]:
            if part["name"] in seen:
                problems.append("%s: attachment %s twice" % (t["key"], part["name"]))
            seen.add(part["name"])
        for p in t["plans"]:
            if (p["attachment"], p["texture"]) in seen:
                problems.append("%s: two %s emitters on %s" % (t["key"], p["texture"], p["attachment"]))
            seen.add((p["attachment"], p["texture"]))

    # Uploads: every used texture uploaded (or a stand-in when allowed), every upload used.
    ids = uploaded_ids(uploads, textures, problems)
    used, pending = set(), set()
    for t in templates:
        used.update(t["textures"])
        missing = [k for k in t["textures"] if k not in ids]
        t["pending"] = [k for k in missing if f2 and textures[k]["tier"] == "f2"]  # a new texture not uploaded yet
        pending.update(t["pending"])
        missing = [k for k in missing if k not in t["pending"]]
        t["standIn"] = bool(missing)
        if missing and not allow_standins:
            problems.append("%s: no uploaded id for %s (a stand-in needs --allow-standins)" % (t["key"],
                                                                                             ", ".join(missing)))
    # F2's uploads belong to the redone plan (43g), the retired ribbons' to the frozen one (43f): each plan ignores the other's
    other = set(redo.get("retired", [])) if f2 else {k for k, v in textures.items() if v["tier"] == "f2"}
    if not f2:
        ids = {k: v for k, v in ids.items() if textures[k]["tier"] != "f2"}
    unused = sorted(set(ids) - used - other)
    if unused:
        problems.append("uploaded but used by no template: %s" % ", ".join(unused))
    if problems:
        raise Problems(problems)

    templates.sort(key=lambda t: t["key"])
    for t in templates:
        t["digest"] = digest_of(t)
    plan_digest = hashlib.sha1("".join(t["digest"] for t in templates).encode("utf-8")).hexdigest()
    return templates, ids, plan_digest, function_sha1, used, trail_common(tables, "trail"), sorted(pending)


def digest_of(template):
    """KitDigest: the sha1 of the template's plan, as the chunk builds it (texture keys, not ids, so a re-upload keeps
    it; stand-in or not aside)."""
    plan = {"version": PLAN_VERSION}
    for field in ("key", "slot", "source", "anchor", "budget", "seconds", "flashes", "trail", "beam"):
        plan[field] = template[field]
    plan["parts"] = [part_text(p) for p in template["parts"]]
    plan["emitters"] = [[p["attachment"], p["values"], p["attributes"]] for p in template["plans"]]
    return hashlib.sha1(json.dumps(plan, sort_keys=True, separators=(",", ":")).encode("utf-8")).hexdigest()


# ─── Rendering ───────────────────────────────────────────────────────────────────


class T:
    """A Luau table: items are (key or None, value), a value being Luau text or a T."""

    def __init__(self, items):
        self.items = items


def one_line(value):
    if isinstance(value, T):
        if not value.items:
            return "{}"
        return "{ " + ", ".join((k + " = " if k else "") + one_line(v) for k, v in value.items) + " }"
    return value


def render(value, indent, head="", tail=",", expand=False):
    """StyLua's layout: a table on one line when it fits in COLUMNS (a tab counts 4, the trailing comma does not), else
    one item a line. StyLua never joins an expanded table, so expand=True is stable too."""
    line = head + one_line(value)
    if not isinstance(value, T) or not value.items or (not expand and indent * 4 + len(line) <= COLUMNS):
        return ["\t" * indent + line + tail]
    out = ["\t" * indent + head + "{"]
    for k, v in value.items:
        out += render(v, indent + 1, k + " = " if k else "")
    out.append("\t" * indent + "}" + tail)
    return out


def part_text(part):
    fields = [("N", part["name"]), ("P", vec_text(part["position"]))]
    if part["orientation"]:
        fields.append(("O", vec_text(part["orientation"])))
    return row_text(fields, part["attributes"], part["name"])


def choose_defaults(templates):
    """Each DEFAULTABLE field's commonest value over every emitter (ties: the smaller text)."""
    out = []
    for field in DEFAULTABLE:
        counts = {}
        for t in templates:
            for p in t["plans"]:
                counts[p["values"][field]] = counts.get(p["values"][field], 0) + 1
        out.append((field, sorted(counts.items(), key=lambda kv: (-kv[1], kv[0]))[0][0]))
    return out


def emitter_text(plan, key, defaults):
    values = plan["values"]
    fields = [(f, values[f]) for f in FIELDS if f in values and (f not in defaults or values[f] != defaults[f])]
    return row_text(fields, plan["attributes"], "%s %s" % (key, plan["texture"]))


def template_table(t, defaults, trail_common):
    head = [("Key", t["key"]), ("Slot", t["slot"]), ("Source", t["source"]), ("Anchor", t["anchor"])]
    if t["standIn"]:
        head.append(("StandIn", "true"))
    head.append(("Seconds", num(t["seconds"])))
    if t["flashes"]:
        head.append(("Flashes", num(t["flashes"])))
    head += [("Budget", vec_text(t["budget"])), ("Digest", t["digest"])]
    rows = []
    for part in t["parts"]:
        rows.append((None, string(part_text(part))))
        rows += [(None, string(emitter_text(p, t["key"], defaults))) for p in t["plans"]
                 if p["attachment"] == part["name"]]
    items = [("H", string(row_text(head, {}, t["key"]))), ("Rows", T(rows))]
    if t["trail"]:
        own = [(k, v) for k, v in t["trail"] if (k, v) not in trail_common]
        items.append(("Trail", string(row_text(own, {}, t["key"] + " trail"))))
    if t["beam"]:
        items.append(("Beam", string(row_text(t["beam"], {}, t["key"] + " beam"))))
    return T(items)


def summary(templates):
    slots = {}
    for t in templates:
        slots[t["slot"]] = slots.get(t["slot"], 0) + 1
    attachments = sum(len(t["parts"]) for t in templates)
    emitters = sum(len(t["plans"]) for t in templates)
    return slots, attachments, emitters


def expected_line(templates, ids, plan_digest, used, replaced):
    slots, attachments, emitters = summary(templates)
    return ("filed %d (DropTrail %d, KillFx %d, Aura %d, WinFx %d, ItemFx %d), stand-ins %d, attachments %d, emitters %d, "
            "trails %d, beams %d, baseparts 0, textures %d of %d ids, replaced %s, kept 0 (none), ReplicatedStorage "
            "copies 0, plan %s" % (
                len(templates), slots.get("DropTrail", 0), slots.get("KillFx", 0), slots.get("Aura", 0),
                slots.get("WinFx", 0), slots.get("ItemFx", 0), sum(1 for t in templates if t["standIn"]), attachments,
                emitters, sum(1 for t in templates if t["trail"]), sum(1 for t in templates if t["beam"]),
                len(used & set(ids)), len(ids), replaced, plan_digest))


def render_chunk(templates, ids, plan_digest, used, inputs, common):
    lines = ["-- 43f_file_fx.luau: GENERATED by tools/kit/make_fx_filing.py --file from <inputs>: do not edit by hand.",
             "-- <inputs>:"]
    lines += [mf.manifest_line(path) for path in inputs]
    lines += mf.comment(
        "VoxelWars Release 2, Slice 11 effect templates (reports/v1/roblox-architect-slice11-vfx.md decisions 1-3 and "
        "10-13, the Template contract). execute_luau, Edit; then world/48 (E6). It builds the %d templates "
        "ServerStorage.KitArt.Fx.Fx_<Id> outside the DataModel (%d between two task.wait()) and replaces KitArt.Fx in one "
        "parent write (idempotent; a foreign child is kept and listed, and E6 flags it). It writes only ServerStorage, "
        "which never replicates: Services.KitArt copies it to ReplicatedStorage.Assets.Fx.Cos at run time while "
        "KitAssets.Enabled(). Positions are in the anchor's frame (Spot the ground point, Feet the feet, Trail the root, "
        "Item the host's Slice 10 part)." % (len(templates), BATCH))
    lines += mf.comment("Returns, the first time: \"" + expected_line(templates, ids, plan_digest, used, "0")
                        + "\". On a rerun: the same with replaced %d." % len(templates))
    lines += ["-- Rollback: ServerStorage.KitArt.Fx:Destroy() (nothing reads it while Theme.KitArt is off).",
              *PLACE_GUARD,
              'local RunService = game:GetService("RunService")',
              'assert(RunService:IsStudio() and not RunService:IsRunning(), "43f runs in Studio, in Edit mode")',
              'local ReplicatedStorage = game:GetService("ReplicatedStorage")',
              'local ServerStorage = game:GetService("ServerStorage")',
              "",
              'local SOURCE_FOLDER = "KitArt" -- Theme.KitArt.SourceFolder',
              'local FAMILY = "Fx" -- the Fx family row\'s Source',
              'local TEXTURE_PREFIX = "rbxassetid://"',
              "local STAND_IN_TEXTURE = %s -- Theme.Fx.Cos.StandInTexture" % string(STAND_IN_TEXTURE),
              "local BATCH = %d -- templates built between two task.wait()" % BATCH,
              "local PLAN_DIGEST = %s -- the sha1 of the KitDigests in key order" % string(plan_digest),
              "-- Every DropTrail ribbon's shared fields (its own row follows them).",
              "local TRAIL_COMMON =",
              "	" + string(row_text(common, {}, "trail"))]
    lines += render(T([(k, "true") for k in STRING_ATTRIBUTES]), 0, "local STRING_ATTRIBUTES = ", "")
    lines += render(T([(k, "true") for k in VECTOR_ATTRIBUTES]), 0, "local VECTOR_ATTRIBUTES = ", "")
    lines += ["", "-- art/kit/fx/uploaded-fx.json: each texture key's asset id (%d)." % len(ids)]
    lines += render(T([(k, str(ids[k])) for k in sorted(ids)]), 0, "local IDS = ", "", expand=True)
    lines += ["", "-- An emitter row leaves out a field equal to its default here (each field's commonest value); every",
              "-- property is still set on every emitter."]
    defaults = choose_defaults(templates)
    lines += render(T([(k, string(v)) for k, v in defaults]), 0, "local DEFAULTS = ", "", expand=True)
    lines += ["",
              "-- The templates, sorted by key. A row is name=value words, then | and its attributes. H: the Folder's",
              "-- attributes (Budget: FxLive,FxQuiet,FxLow,FxLowQuiet). Rows: an Attachment (N Name, P Position, O",
              "-- Orientation), then its emitters (T texture key and Name, Life Lifetime, Spread SpreadAngle, Dir",
              "-- EmissionDirection, Accel Acceleration, Alpha Transparency, LE LightEmission, Lock LockedToPart, Inherit",
              "-- VelocityInheritance, Orient Orientation, Rot Rotation, Spin RotSpeed, Book FlipbookLayout, Mode",
              "-- FlipbookMode, Fps FlipbookFramerate, Random FlipbookStartRandom). Lists are comma-separated (one",
              "-- number for a,a), a sequence key is time:value and one #RRGGBB is a colour throughout."]
    lines += render(T([(None, template_table(t, dict(defaults), common)) for t in templates]), 0, "local TEMPLATES = ",
                    "", expand=True)
    lines += [""]
    return "\n".join(lines) + "\n" + BUILDER


def render_block(templates, ids):
    lines = [BLOCK_BEGIN,
             '-- Each template: "<KitSlot> <FxAnchor> <emitters> <Animated emitters> <trail width or 0> <the first',
             '-- 12 of its KitDigest>".']
    lines += render(T([(t["key"], string("%s %s %d %d %s %s" % (t["slot"], t["anchor"], len(t["plans"]), t["animated"],
                                                                  num(t["width"]), t["digest"][:12])))
                       for t in templates]), 0, "local EXPECTED_FX = ", "", expand=True)
    lines += ["-- art/kit/fx/uploaded-fx.json: each texture key's asset id (an emitter, trail or beam is named after its",
              "-- key)."]
    lines += render(T([(k, str(ids[k])) for k in sorted(ids)]), 0, "local EXPECTED_FX_TEXTURE = ", "", expand=True)
    lines += [BLOCK_END]
    return "\n".join(lines)


def replace_block(text, block, path):
    if text.count(BLOCK_BEGIN) != 1 or text.count(BLOCK_END) != 1:
        raise Problems(["%s: the FX KEYS markers are not there exactly once each" % mf.rel(path)])
    start, end = text.index(BLOCK_BEGIN), text.index(BLOCK_END) + len(BLOCK_END)
    if end < start:
        raise Problems(["%s: the FX KEYS END marker comes before BEGIN" % mf.rel(path)])
    return text[:start] + block + text[end:]


# ─── Round trip: the chunk's rows read back the way its builder reads them ───────


def chunk_tables(text):
    """The chunk's IDS, DEFAULTS, STRING_ATTRIBUTES, VECTOR_ATTRIBUTES, TRAIL_COMMON and TEMPLATES, read from its text
    (the generated layout: one value a line; no string holds a quote or a backslash)."""
    lines = text.split("\n")

    def block(name):
        head = "local %s = {" % name
        if head in lines:
            out = []
            for line in lines[lines.index(head) + 1:]:
                if line == "}":
                    return out
                out.append(line)
            raise Problems(["round trip: %s never closes" % name])
        single = [line for line in lines if line.startswith(head + " ")]
        if not single:
            raise Problems(["round trip: no %s" % name])
        return [single[0][len(head) + 1:-2]]

    def pairs(rows):
        out = {}
        for row in rows:
            for item in row.split(", "):
                k, v = item.strip().rstrip(",").split(" = ", 1)
                out[k] = v
        return out

    ids = {k: int(v) for k, v in pairs(block("IDS")).items()}
    defaults = {k: v.strip('"') for k, v in pairs(block("DEFAULTS")).items()}
    strings = set(pairs(block("STRING_ATTRIBUTES")))
    vectors = set(pairs(block("VECTOR_ATTRIBUTES")))
    common = lines[lines.index("local TRAIL_COMMON =") + 1].strip().strip('"')
    templates, current, in_rows = [], None, False
    for line in block("TEMPLATES"):
        body = line.strip()
        if body == "{":
            current = {"Rows": []}
        elif body == "},":
            if in_rows:
                in_rows = False
            else:
                templates.append(current)
        elif body == "Rows = {":
            in_rows = True
        elif body.startswith("Rows = { "):
            current["Rows"] = [r.strip('"') for r in body[len("Rows = { "):-3].split('", "')]
        elif in_rows:
            current["Rows"].append(body.rstrip(",").strip('"'))
        else:
            k, v = body.rstrip(",").split(" = ", 1)
            current[k] = v.strip('"')
    return ids, defaults, strings, vectors, common, templates


def read_row(text):
    """The builder's row(): the name=value words before the bar, and those after it."""
    before, bar, after = text.partition(" | ")

    def words(part):
        out = {}
        for w in part.split():
            k, v = w.split("=", 1)
            out[k] = v
        return out

    return words(before), words(after) if bar else {}


def as_numbers(text):
    return [float(v) for v in text.split(",")]


def as_range(text):
    n = as_numbers(text)
    return [n[0], n[1] if len(n) > 1 else n[0]]


def as_sequence(text):
    return [[float(k.split(":")[0]), float(k.split(":")[1])] for k in text.split(",")]


def as_colours(text):
    if HEX.match(text):
        return [[0.0, text.upper()], [1.0, text.upper()]]
    return [[float(k.split(":")[0]), k.split(":")[1].upper()] for k in text.split(",")]


def as_attribute(name, text, strings, vectors):
    if text in ("true", "false"):
        return text == "true"
    if name in vectors:
        return as_numbers(text)
    if name in strings:
        return text
    return float(text)


def same(a, b):
    """Numbers within the chunk's 4 decimals; lists item by item; anything else exactly."""
    if isinstance(a, bool) or isinstance(b, bool):
        return a is b
    if isinstance(a, (int, float)) and isinstance(b, (int, float)):
        return abs(float(a) - float(b)) <= 5e-5
    if isinstance(a, (list, tuple)) and isinstance(b, (list, tuple)):
        return len(a) == len(b) and all(same(x, y) for x, y in zip(a, b))
    return a == b


def expected_props(props, ids):
    colour = props["Color"]
    if isinstance(colour, str):
        colour = [[0.0, colour.upper()], [1.0, colour.upper()]]
    else:
        colour = [[t, h.upper()] for t, h in colour]
    fps = props["FlipbookFramerate"]
    return {"Texture": "rbxassetid://%d" % ids.get(props["Texture"], 0), "Rate": props["Rate"],
            "Lifetime": list(props["Lifetime"]), "Speed": list(props["Speed"]), "SpreadAngle": list(props["SpreadAngle"]),
            "EmissionDirection": props["EmissionDirection"], "Acceleration": list(props["Acceleration"]),
            "Drag": props["Drag"], "Size": props["Size"], "Transparency": props["Transparency"], "Color": colour,
            "LightEmission": props["LightEmission"], "LockedToPart": props["LockedToPart"],
            "VelocityInheritance": props["VelocityInheritance"], "Orientation": props["Orientation"],
            "ZOffset": props["ZOffset"], "Rotation": list(props["Rotation"]), "RotSpeed": list(props["RotSpeed"]),
            "FlipbookLayout": props["FlipbookLayout"], "FlipbookMode": props["FlipbookMode"],
            "FlipbookFramerate": [fps, fps] if fps else None, "FlipbookStartRandom": props["FlipbookStartRandom"],
            "Enabled": False}


def built_props(f, defaults, ids):
    """What the builder's emitter() sets from one row (a real template; a stand-in only swaps the texture)."""
    def get(field):
        return f[field] if field in f else defaults[field]

    spread = as_numbers(get("Spread"))
    return {"Texture": "rbxassetid://%d" % ids.get(f["T"], 0), "Rate": float(get("Rate")), "Lifetime": as_range(f["Life"]),
            "Speed": as_range(get("Speed")), "SpreadAngle": [spread[0], spread[1] if len(spread) > 1 else spread[0]],
            "EmissionDirection": get("Dir"), "Acceleration": as_numbers(get("Accel")), "Drag": float(get("Drag")),
            "Size": as_sequence(f["Size"]), "Transparency": as_sequence(get("Alpha")), "Color": as_colours(get("Color")),
            "LightEmission": float(get("LE")), "LockedToPart": get("Lock") == "true",
            "VelocityInheritance": float(get("Inherit")), "Orientation": get("Orient"), "ZOffset": float(get("ZOffset")),
            "Rotation": as_range(get("Rot")), "RotSpeed": as_range(get("Spin")), "FlipbookLayout": get("Book"),
            "FlipbookMode": f.get("Mode"), "FlipbookFramerate": as_range(f["Fps"]) if "Fps" in f else None,
            "FlipbookStartRandom": get("Random") == "true", "Enabled": False}


def roundtrip(chunk, templates, ids):
    """Every Folder attribute, Attachment, ParticleEmitter property and attribute, Trail and Beam field the chunk's rows
    give, read the way its builder reads them and compared with the plan. Returns (counts, problems)."""
    got_ids, defaults, strings, vectors, common, rows = chunk_tables(chunk)
    problems = []
    if got_ids != ids:
        problems.append("round trip: IDS is not uploaded-fx.json's ids")
    if len(rows) != len(templates):
        return {}, problems + ["round trip: %d templates in the chunk, %d planned" % (len(rows), len(templates))]
    counts = {"templates": 0, "attachments": 0, "emitters": 0, "trails": 0, "beams": 0, "values": 0}
    for row, t in zip(rows, templates):
        key = t["key"]
        counts["templates"] += 1
        h, _ = read_row(row["H"])
        want_h = {"Key": key, "Slot": t["slot"], "Source": t["source"], "Anchor": t["anchor"],
                  "StandIn": "true" if t["standIn"] else None, "Seconds": t["seconds"], "Flashes": t["flashes"],
                  "Budget": t["budget"], "Digest": t["digest"]}
        got_h = {"Key": h.get("Key"), "Slot": h.get("Slot"), "Source": h.get("Source"), "Anchor": h.get("Anchor"),
                 "StandIn": h.get("StandIn"), "Seconds": float(h["Seconds"]), "Flashes": float(h.get("Flashes", "0")),
                 "Budget": as_numbers(h["Budget"]), "Digest": h.get("Digest")}
        for k in want_h:
            counts["values"] += 1
            if not same(got_h[k], want_h[k]):
                problems.append("round trip: %s H %s is %r, planned %r" % (key, k, got_h[k], want_h[k]))
        holder, emitters, parts = None, [], []
        for text in row["Rows"]:
            f, attributes = read_row(text)
            if "N" in f:
                holder = f["N"]
                parts.append((f, attributes))
            else:
                emitters.append((holder, f, attributes))
        if len(parts) != len(t["parts"]):
            problems.append("round trip: %s has %d attachments, planned %d" % (key, len(parts), len(t["parts"])))
        for (f, attributes), part in zip(parts, t["parts"]):
            counts["attachments"] += 1
            got = [f["N"], as_numbers(f["P"]), as_numbers(f["O"]) if "O" in f else None,
                   {k: as_attribute(k, v, strings, vectors) for k, v in attributes.items()}]
            want = [part["name"], list(part["position"]), list(part["orientation"]) if part["orientation"] else None,
                    dict(part["attributes"])]
            counts["values"] += 3 + len(want[3])
            if not (got[0] == want[0] and same(got[1], want[1]) and same(got[2], want[2])
                    and got[3].keys() == want[3].keys() and all(same(got[3][k], want[3][k]) for k in want[3])):
                problems.append("round trip: %s attachment %s reads %r, planned %r" % (key, part["name"], got, want))
        if len(emitters) != len(t["plans"]):
            problems.append("round trip: %s has %d emitters, planned %d" % (key, len(emitters), len(t["plans"])))
        for (holder, f, attributes), plan in zip(emitters, t["plans"]):
            counts["emitters"] += 1
            if holder != plan["attachment"]:
                problems.append("round trip: %s %s is under %s, planned %s" % (key, plan["texture"], holder,
                                                                             plan["attachment"]))
            got, want = built_props(f, defaults, ids), expected_props(plan["props"], ids)
            for k in want:
                counts["values"] += 1
                if not same(got[k], want[k]):
                    problems.append("round trip: %s %s %s is %r, planned %r" % (key, plan["texture"], k, got[k], want[k]))
            got_a = {k: as_attribute(k, v, strings, vectors) for k, v in attributes.items()}
            want_a = {k: (as_numbers(v) if k in vectors else v) for k, v in plan["attributes"].items()}
            counts["values"] += len(want_a)
            if got_a.keys() != want_a.keys() or not all(same(got_a[k], want_a[k]) for k in want_a):
                problems.append("round trip: %s %s attributes %r, planned %r" % (key, plan["texture"], got_a, want_a))
        for kind, plan_row in (("Trail", t["trail"]), ("Beam", t["beam"])):
            if (kind in row) != bool(plan_row):
                problems.append("round trip: %s %s row present %s, planned %s" % (key, kind, kind in row, bool(plan_row)))
                continue
            if not plan_row:
                continue
            counts["trails" if kind == "Trail" else "beams"] += 1
            f, _ = read_row((common + " " + row[kind]) if kind == "Trail" else row[kind])
            for k, v in plan_row:
                counts["values"] += 1
                if f.get(k) != v:
                    problems.append("round trip: %s %s %s is %r, planned %r" % (key, kind, k, f.get(k), v))
    return counts, problems


# ─── Main ────────────────────────────────────────────────────────────────────────


class Where:
    def __init__(self, args):
        self.art = os.path.abspath(args.art) if args.art else FX_ART
        self.world = os.path.abspath(args.world) if args.world else WORLD
        self.uploaded = os.path.abspath(args.uploaded) if args.uploaded else os.path.join(self.art, "uploaded-fx.json")
        self.tool = FX_TEX_TOOL


def run(args):
    where = Where(args)
    if args.f2:
        return run_f2(args, where)
    templates, ids, plan_digest, function_sha1, used, common, _pending = build_plans(where, args.allow_standins)
    inputs = [mf.rel(os.path.join(where.art, p)) for p in (
        "fx-manifest.json", "fx-checks.json", "mythic/mythic-manifest.json", "mythic/hosts-r2/hosts-manifest.json",
        "legendary/legendary-manifest.json", "legendary/hosts-r2/hosts-manifest.json")]
    inputs += [mf.rel(where.uploaded), mf.rel(where.tool) + " (roblox_props)"]
    chunk = render_chunk(templates, ids, plan_digest, used, inputs, common)
    chunk_path = os.path.join(where.world, CHUNK)
    verify_path = os.path.join(where.world, VERIFY)
    verify_text = mf.read_text(verify_path)
    new_verify = replace_block(verify_text, render_block(templates, ids), verify_path)
    slots, attachments, emitters = summary(templates)
    counts, trip = roundtrip(chunk, templates, ids)
    if trip:
        raise Problems(trip)
    print("roblox_props from %s: sha1 %s" % (mf.rel(where.tool), function_sha1))
    print("templates %d (%s); attachments %d, emitters %d; stand-ins %d; textures used %d, uploaded ids %d; plan %s" % (
        len(templates), ", ".join("%s %d" % (k, slots[k]) for k in sorted(slots)), attachments, emitters,
        sum(1 for t in templates if t["standIn"]), len(used), len(ids), plan_digest))
    print("round trip: the chunk's rows read back as planned (%s)" % ", ".join("%s %d" % kv for kv in counts.items()))
    if args.check:
        ok = True
        on_disk = mf.read_text(chunk_path) if os.path.exists(chunk_path) else None
        if on_disk != chunk:
            print("check: %s differs from a fresh render" % mf.rel(chunk_path))
            ok = False
        else:
            print("check: %s matches" % mf.rel(chunk_path))
        f2_block = f2_verify_block(where) if new_verify != verify_text else None
        if new_verify != verify_text and f2_block is not None and replace_block(verify_text, f2_block, verify_path) == verify_text:
            print("check: %s's FX KEYS block is the F2 plan's (43g applied; --f2 --check compares it)" % mf.rel(verify_path))
        elif new_verify != verify_text:
            print("check: %s's FX KEYS block differs from a fresh render" % mf.rel(verify_path))
            ok = False
        else:
            print("check: %s's FX KEYS block matches (%d templates, %d texture ids)" % (
                mf.rel(verify_path), len(templates), len(ids)))
        print("check ok" if ok else "check FAILED")
        return 0 if ok else 1
    mf.write_lf(chunk_path, chunk)
    mf.write_lf(verify_path, new_verify)
    print(mf.chunk_line(chunk_path, chunk))
    print(mf.chunk_line(verify_path, new_verify))
    return 0


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--file", action="store_true", help="write 43f and 48's FX KEYS block")
    parser.add_argument("--check", action="store_true", help="exit 1 if 43f or 48's block differs; writes nothing")
    parser.add_argument("--f2", action="store_true",
                        help="the F review redos: 43g and 48g (and 48's block once every new texture is uploaded)")
    parser.add_argument("--allow-standins", action="store_true",
                        help="a template whose texture has no uploaded id becomes a stand-in instead of a refusal")
    parser.add_argument("--art", help="tests: the art/kit/fx folder to read (default the game's)")
    parser.add_argument("--uploaded", help="tests: the uploaded-fx.json to read (default <art>/uploaded-fx.json)")
    parser.add_argument("--world", help="tests: the world folder to write or check (default the game's)")
    args = parser.parse_args()
    if args.file == args.check:
        parser.error("one of --file or --check is required")
    if args.f2 and args.allow_standins:
        parser.error("--f2 never files a stand-in: a texture with no id is pending and 43g waits for it")
    if args.file and (args.art or args.uploaded or args.allow_standins) and not args.world:
        parser.error("--art, --uploaded and --allow-standins are test hooks: a --file run with them also needs --world")
    try:
        return run(args)
    except Problems as stop:
        for line in stop.problems:
            print(line)
        return 2
    except (KeyError, IndexError, TypeError, AttributeError, ValueError, OverflowError, RecursionError, OSError) as error:
        print("refused: malformed input (%s: %s); nothing written" % (type(error).__name__, error))
        return 2



# ─── F2: canonical text, world/43g and world/48g ────────────────────────────────


def c4(value):
    value = float(value)
    if abs(value) < 0.00005:
        value = 0.0
    return "%.4f" % value


def c_numbers(text):
    return [float(v) for v in text.split(",") if v != ""]


def c_range(text):
    n = c_numbers(text)
    return c4(n[0]) + "," + c4(n[1] if len(n) == 2 else n[0])


def c_vec(text):
    return ",".join(c4(v) for v in c_numbers(text))


def c_angles(text):
    return ",".join("180.0000" if c4(v) == "-180.0000" else c4(v) for v in c_numbers(text))


def c_sequence(text):
    return ";".join("%s:%s:%s" % (c4(k.split(":")[0]), c4(k.split(":")[1]), c4(0)) for k in text.split(","))


def c_colours(text):
    if HEX.match(text):
        h = text[1:].lower()
        return "%s:%s;%s:%s" % (c4(0), h, c4(1), h)
    return ";".join("%s:%s" % (c4(k.split(":")[0]), k.split(":")[1][1:].lower()) for k in text.split(","))


def c_attributes(attributes, strings, vectors):
    out = []
    for name, text in attributes.items():
        if text in ("true", "false") or (name in strings and name not in vectors):
            value = text
        elif name in vectors:
            value = c_vec(text)
        else:
            value = c4(text)
        out.append(name + "=" + value)
    return " ".join(sorted(out))


def canon_texts(chunk):
    """{template key: its canonical text} for a 43f-style chunk: every Folder attribute, Attachment, ParticleEmitter
    property and attribute, Trail and Beam value its builder sets, one sorted line each, written the way CANON (the Luau in
    43g and 48g) writes what Studio holds. Equal text means equal templates; the step-2 Studio proof (all 34, djb2
    1297601952 over 225 lines) is this function's output for the committed 43f."""
    ids, defaults, strings, vectors, common, rows = chunk_tables(chunk)

    def texture(key):
        return "rbxassetid://%d" % ids[key]

    out = {}
    for t in rows:
        h, _ = read_row(t["H"])
        budget = c_numbers(h["Budget"])
        folder = {"KitKey": h["Key"], "KitFamily": "Fx", "KitSlot": h["Slot"],
                  "KitStandIn": "true" if h.get("StandIn") == "true" else "false", "KitDigest": h["Digest"],
                  "FxSource": h["Source"], "FxAnchor": h["Anchor"], "FxLive": c4(budget[0]), "FxQuiet": c4(budget[1]),
                  "FxLow": c4(budget[2]), "FxLowQuiet": c4(budget[3]), "FxSeconds": c4(h["Seconds"]),
                  "FxFlashes": c4(h.get("Flashes", "0"))}
        lines = ["F|" + h["Key"] + "|" + " ".join(sorted(k + "=" + v for k, v in folder.items()))]
        holder = None
        for text in t["Rows"]:
            f, a = read_row(text)
            if "N" in f:
                holder = f["N"]
                lines.append("A|%s|%s|%s|%s" % (holder, c_vec(f["P"]), c_angles(f.get("O", "0,0,0")),
                                                c_attributes(a, strings, vectors)))
                continue

            def get(field, f=f):
                return f[field] if field in f else defaults[field]

            spread = c_numbers(get("Spread"))
            fields = [texture(f["T"]), c4(get("Rate")), c_range(f["Life"]), c_range(get("Speed")),
                      c4(spread[0]) + "," + c4(spread[1] if len(spread) > 1 else spread[0]), get("Dir"), c_vec(get("Accel")),
                      c4(get("Drag")), c_sequence(f["Size"]), c_sequence(get("Alpha")), c_colours(get("Color")),
                      c4(get("LE")), get("Lock"), c4(get("Inherit")), get("Orient"), c4(get("ZOffset")), c_range(get("Rot")),
                      c_range(get("Spin")), get("Book"), f.get("Mode", "Loop"), c_range(f.get("Fps", "1")), get("Random"),
                      "false"]
            lines.append("E|%s/%s|%s|%s" % (holder, f["T"], "|".join(fields), c_attributes(a, strings, vectors)))
        if t.get("Trail"):
            f, _ = read_row(common + " " + t["Trail"])
            lines.append("|".join(["T", f["T"], texture(f["T"]), f["A0"], f["A1"], "Wrap", c4(f["Length"]), c4(f["Life"]),
                                   c_sequence(f["Width"]), c_sequence(f["Alpha"]), c_colours(f["Color"]), c4(f["LE"]), "true",
                                   c4(f["MinLength"]), "true", ""]))
        if t.get("Beam"):
            f, _ = read_row(t["Beam"])
            lines.append("|".join(["B", f["T"], texture(f["T"]), f["A0"], f["A1"], "Wrap", c4(f["Length"]), c4(0),
                                   c4(f["Width0"]), c4(f["Width1"]), c4(f["LE"]), "true", c_colours("#FFFFFF"),
                                   c_sequence("0:1,1:1"), "false",
                                   "Fade=" + c_sequence(f["Fade"]) + " FadeSeconds=" + c4(f["FadeSeconds"])]))
        out[h["Key"]] = "\n".join(sorted(lines))
    return out


def canon_hash(text):
    """ "<djb2> <lines>", as CANON's canonHash returns it."""
    return "%d %d" % (mf.djb2(text.encode("utf-8")), text.count("\n") + 1)


def canon_all(texts):
    """djb2 of every template's canonical text in key order, joined by newlines (the step-2 proof's ALL)."""
    return mf.djb2("\n".join(texts[k] for k in sorted(texts)).encode("utf-8"))


def string_table(name, mapping):
    return render(T([(k, string(mapping[k])) for k in sorted(mapping)]), 0, "local %s = " % name, "", expand=True)


def f2_expected_line(redone, untouched, plan_digest, all_hash, replaced):
    return ("redone %d (%s), untouched %d as 43f built them, replaced %s, Cos mirrors 0, templates %d, as planned %d, all %d, "
            "plan %s" % (len(redone), ", ".join(t["key"] for t in redone), len(untouched), replaced,
                         len(redone) + len(untouched), len(redone) + len(untouched), all_hash, plan_digest))


def f2_head(name, purpose, inputs):
    lines = ["-- %s: GENERATED by tools/kit/make_fx_filing.py --f2 --file from <inputs>: do not edit by hand." % name,
             "-- <inputs>:"]
    lines += [mf.manifest_line(path) for path in inputs]
    lines += mf.comment(purpose)
    return lines


def render_f2_chunk(redone, untouched, ids, pending, plan_digest, all_hash, keep, old, want, inputs, common):
    keys = ", ".join(t["key"] for t in redone)
    lines = f2_head(F2_CHUNK, (
        "VoxelWars Release 2, Slice 11 F round 2 (R2-S11-F2): the F review redos Aiden marked on 2026-11-18 "
        "(art/kit/fx/f2/f2-manifest.json, its review block). execute_luau, Edit, after 43f; then 48g, then 48. It rebuilds "
        "only the %d redone templates (%s) and swaps each into ServerStorage.KitArt.Fx, and into "
        "ReplicatedStorage.Assets.Fx.Cos when a copy is there. The guard comes first, and nothing is written unless it holds: "
        "KitArt.Fx holds the %d templates, each of the %d untouched ones exactly as 43f built it (KEEP: the canonical djb2 "
        "and line count of every value its builder sets) and each redone one as 43f (OLD) or this chunk (WANT) built it; no "
        "play-session lock; no pending upload; and each rebuilt template hashes as planned before it goes in."
        % (len(redone), keys, len(redone) + len(untouched), len(untouched))), inputs)
    lines += mf.comment("Returns, over 43f's templates: \"" + f2_expected_line(redone, untouched, plan_digest, all_hash, str(len(redone)))
                        + "\". A rerun gives the same line (the redone templates are replaced again).")
    lines += ["-- Rollback: 43f (rebuilds all 34 as approved on the F0 board), then 48.",
              *[line.replace("43f runs", "43g runs") for line in PLACE_GUARD],
              'local RunService = game:GetService("RunService")',
              'assert(RunService:IsStudio() and not RunService:IsRunning(), "43g runs in Studio, in Edit mode")',
              'local ReplicatedStorage = game:GetService("ReplicatedStorage")',
              'local ServerStorage = game:GetService("ServerStorage")',
              "assert(",
              '	ServerStorage:GetAttribute("DevPlayLock") == nil,',
              '	"43g: ServerStorage.DevPlayLock is set (a play session holds the place); nothing written"',
              ")",
              "-- The new textures with no uploaded id yet: record their ids in art/kit/fx/uploaded-fx.json and rerun",
              "-- python -I tools/kit/make_fx_filing.py --f2 --file."]
    lines += render(T([(None, string(k)) for k in pending]), 0, "local PENDING = ", "")
    lines += ["assert(",
              "\t#PENDING == 0,",
              '\t"43g waits for "', "\t\t.. #PENDING", '\t\t.. " texture uploads ("', '\t\t.. table.concat(PENDING, ", ")',
              '\t\t.. "); nothing written"',
              ")",
              "",
              'local SOURCE_FOLDER = "KitArt" -- Theme.KitArt.SourceFolder',
              'local FAMILY = "Fx" -- the Fx family row\'s Source',
              'local TEXTURE_PREFIX = "rbxassetid://"',
              "local STAND_IN_TEXTURE = %s -- Theme.Fx.Cos.StandInTexture" % string(STAND_IN_TEXTURE),
              "local BATCH = %d -- templates built between two task.wait()" % BATCH,
              "local PLAN_DIGEST = %s -- the sha1 of the redone plan's KitDigests in key order" % string(plan_digest),
              "local TOTAL = %d -- templates in KitArt.Fx" % (len(redone) + len(untouched)),
              "-- Every DropTrail ribbon's shared fields (its own row follows them).",
              "local TRAIL_COMMON =",
              "	" + string(row_text(common, {}, "trail"))]
    lines += render(T([(k, "true") for k in STRING_ATTRIBUTES]), 0, "local STRING_ATTRIBUTES = ", "")
    lines += render(T([(k, "true") for k in VECTOR_ATTRIBUTES]), 0, "local VECTOR_ATTRIBUTES = ", "")
    lines += ["", "-- art/kit/fx/uploaded-fx.json: the ids the redone templates use (0: pending)."]
    lines += render(T([(k, str(ids[k])) for k in sorted(ids)]), 0, "local IDS = ", "", expand=True)
    lines += ["", "-- An emitter row leaves out a field equal to its default here (each field's commonest value over these",
              "-- templates); every property is still set on every emitter."]
    defaults = choose_defaults(redone)
    lines += render(T([(k, string(v)) for k, v in defaults]), 0, "local DEFAULTS = ", "", expand=True)
    lines += ["", "-- The redone templates, sorted by key, in 43f's row format (see 43f's legend)."]
    lines += render(T([(None, template_table(t, dict(defaults), common)) for t in redone]), 0, "local TEMPLATES = ", "",
                    expand=True)
    lines += ["", "-- Canonical \"<djb2> <lines>\" of each template: KEEP the untouched as 43f built them, OLD the redone as 43f",
              "-- built them, WANT the redone as this chunk builds them."]
    lines += string_table("KEEP", keep)
    lines += string_table("OLD", old)
    lines += string_table("WANT", want)
    lines += [""]
    builder = BUILDER[:BUILDER.index(BUILD_LOOP_MARK)].replace('"43f: ', '"43g: ')
    return "\n".join(lines) + "\n" + builder + CANON_LUAU + F2_TAIL


def render_f2_verify(redone, untouched, pending, all_hash, expect, old, inputs):
    lines = f2_head(F2_VERIFY, (
        "VoxelWars Release 2, Slice 11 F round 2: the read-only check after 43g (execute_luau, Edit; writes nothing; its "
        "controls are detached clones, destroyed). ServerStorage.KitArt.Fx must hold exactly the %d templates, each "
        "hashing as EXPECT (the canonical djb2 and line count of every value 43f's builder sets: the %d untouched as 43f "
        "built them, the %d redone as 43g builds them), with no template name under ReplicatedStorage and no pending upload. "
        "A redone template still at its OLD hash means 43g has not run. Returns JSON { pass, templates, untouched, redone, "
        "foreign, missing, copies, pending, all, wantAll, controls }; pass needs every control flagged."
        % (len(redone) + len(untouched), len(untouched), len(redone))), inputs)
    lines += [*[line.replace("43f runs", "48g runs") for line in PLACE_GUARD],
              'local RunService = game:GetService("RunService")',
              'assert(RunService:IsStudio() and not RunService:IsRunning(), "48g runs in Studio, in Edit mode")',
              'local HttpService = game:GetService("HttpService")',
              'local ReplicatedStorage = game:GetService("ReplicatedStorage")',
              'local ServerStorage = game:GetService("ServerStorage")',
              "",
              'local SOURCE_FOLDER = "KitArt" -- Theme.KitArt.SourceFolder',
              'local FAMILY = "Fx" -- the Fx family row\'s Source',
              "local TOTAL = %d -- templates in KitArt.Fx" % (len(redone) + len(untouched)),
              "local ALL = %d -- djb2 of every canonical text in key order, after 43g" % all_hash,
              'local CONTROL_REDONE = %s -- a redone template the controls clone' % string(redone[0]["key"]),
              'local CONTROL_UNTOUCHED = "Fx_KillFx_Thunder" -- an untouched template the controls clone']
    lines += render(T([(None, string(k)) for k in pending]), 0, "local PENDING = ", "")
    lines += ["", "-- Canonical \"<djb2> <lines>\" of every template after 43g; OLD: the redone ones as 43f built them."]
    lines += string_table("EXPECT", expect)
    lines += string_table("OLD", old)
    lines += [""]
    return "\n".join(lines) + "\n" + CANON_LUAU + VERIFY_TAIL


def f2_plans(where):
    """The frozen plan, the F2 plan, and the proof that every template whose KitDigest did not change has the same
    canonical text in both (with each plan's own ids)."""
    base, base_ids, base_digest, _sha, base_used, common, _p = build_plans(where, False)
    plan, ids, digest, function_sha1, used, common2, pending = build_plans(where, False, f2=True)
    if common2 != common:
        raise Problems(["f2: the ribbons' shared fields changed"])
    base_by = {t["key"]: t for t in base}
    if sorted(base_by) != sorted(t["key"] for t in plan):
        raise Problems(["f2: the redone plan does not hold the frozen plan's 34 template keys"])
    redone = [t for t in plan if t["digest"] != base_by[t["key"]]["digest"]]
    untouched = [t for t in plan if t["digest"] == base_by[t["key"]]["digest"]]
    full_ids = dict(ids, **{k: 0 for k in pending})
    base_text = canon_texts(render_chunk(base, base_ids, base_digest, base_used, [], common))
    f2_text = canon_texts(render_chunk(plan, full_ids, digest, used, [], common))
    same = [t["key"] for t in untouched if base_text[t["key"]] == f2_text[t["key"]]]
    if len(same) != len(untouched):
        raise Problems(["f2: %s keep their KitDigest but not their canonical text" % sorted(
            set(t["key"] for t in untouched) - set(same))])
    return {"base": base, "plan": plan, "redone": redone, "untouched": untouched, "ids": full_ids, "pending": pending,
            "digest": digest, "used": used, "common": common, "baseText": base_text, "f2Text": f2_text,
            "function_sha1": function_sha1, "baseIds": base_ids}


def f2_verify_block(where):
    """48's FX KEYS block for the F2 plan, or None (no F2 manifest, a pending upload, or a refusal)."""
    try:
        p = f2_plans(where)
    except Problems:
        return None
    if p["pending"]:
        return None
    return render_block(p["plan"], {k: p["ids"][k] for k in sorted(p["used"])})


def run_f2(args, where):
    p = f2_plans(where)
    redone, untouched, pending = p["redone"], p["untouched"], p["pending"]
    chunk_path, f2v_path = os.path.join(where.world, F2_CHUNK), os.path.join(where.world, F2_VERIFY)
    on_disk_43f = os.path.join(where.world, CHUNK)
    problems = []
    if os.path.exists(on_disk_43f):
        disk = canon_texts(mf.read_text(on_disk_43f))
        if disk != p["baseText"]:
            problems.append("f2: %s on disk is not the frozen plan's render (run --check first)" % mf.rel(on_disk_43f))
    keep = {t["key"]: canon_hash(p["baseText"][t["key"]]) for t in untouched}
    old = {t["key"]: canon_hash(p["baseText"][t["key"]]) for t in redone}
    want = {t["key"]: canon_hash(p["f2Text"][t["key"]]) for t in redone}
    all_hash = canon_all(p["f2Text"])
    redo_ids = {k: p["ids"][k] for k in sorted({k for t in redone for k in t["textures"]})}
    inputs = [mf.rel(os.path.join(where.art, x)) for x in (
        "fx-manifest.json", "fx-checks.json", "mythic/mythic-manifest.json", "mythic/hosts-r2/hosts-manifest.json",
        "legendary/legendary-manifest.json", "legendary/hosts-r2/hosts-manifest.json", F2_MANIFEST.replace("\\", "/"))]
    inputs += [mf.rel(where.uploaded), mf.rel(where.tool) + " (roblox_props)"]
    chunk = render_f2_chunk(redone, untouched, redo_ids, pending, p["digest"], all_hash, keep, old, want, inputs, p["common"])
    counts, trip = roundtrip(chunk, redone, redo_ids)
    problems += trip
    built = canon_texts(chunk)
    for t in redone:
        if canon_hash(built[t["key"]]) != want[t["key"]]:
            problems.append("f2: 43g's %s reads back as %s, planned %s" % (t["key"], canon_hash(built[t["key"]]), want[t["key"]]))
    expect = dict(keep, **want)
    verify = render_f2_verify(redone, untouched, pending, all_hash, expect, old, inputs)
    for name, text in ((F2_CHUNK, chunk), (F2_VERIFY, verify)):
        if len(text.encode("utf-8")) > mf.TRANSPORT_LIMIT:
            problems.append("f2: %s is %d bytes, over one execute_luau's %d" % (name, len(text.encode("utf-8")), mf.TRANSPORT_LIMIT))
    if problems:
        raise Problems(problems)
    verify_path = os.path.join(where.world, VERIFY)
    verify_text = mf.read_text(verify_path)
    block48 = None if pending else replace_block(verify_text, render_block(
        p["plan"], {k: p["ids"][k] for k in sorted(p["used"])}), verify_path)
    print("roblox_props from %s: sha1 %s" % (mf.rel(where.tool), p["function_sha1"]))
    print("f2: redone %d (%s); untouched %d, each with the frozen plan's KitDigest and canonical text" % (
        len(redone), ", ".join(t["key"] for t in redone), len(untouched)))
    print("f2: pending uploads %d%s" % (len(pending), (" (" + ", ".join(pending) + ")") if pending else ""))
    print("f2: plan %s; all %d (frozen plan's all %d)" % (p["digest"], all_hash, canon_all(p["baseText"])))
    for t in untouched:
        print("  same   %-28s %s" % (t["key"], keep[t["key"]]))
    for t in redone:
        print("  redone %-28s %s -> %s" % (t["key"], old[t["key"]], want[t["key"]]))
    print("round trip: 43g's rows read back as planned (%s)" % ", ".join("%s %d" % kv for kv in counts.items()))
    if args.check:
        ok = True
        for path, text in ((chunk_path, chunk), (f2v_path, verify)):
            same = os.path.exists(path) and mf.read_text(path) == text
            print("check: %s %s" % (mf.rel(path), "matches" if same else "differs from a fresh render"))
            ok = ok and same
        if pending:
            print("check: %s's FX KEYS block stays the frozen plan's until the %d uploads are recorded" % (
                mf.rel(verify_path), len(pending)))
        elif block48 != verify_text:
            print("check: %s's FX KEYS block is not the F2 plan's (rerun --f2 --file)" % mf.rel(verify_path))
            ok = False
        else:
            print("check: %s's FX KEYS block is the F2 plan's" % mf.rel(verify_path))
        print("check ok" if ok else "check FAILED")
        return 0 if ok else 1
    mf.write_lf(chunk_path, chunk)
    mf.write_lf(f2v_path, verify)
    print(mf.chunk_line(chunk_path, chunk))
    print(mf.chunk_line(f2v_path, verify))
    if block48 is not None:
        mf.write_lf(verify_path, block48)
        print(mf.chunk_line(verify_path, block48))
    else:
        print("%s: FX KEYS block left as the frozen plan's (rerun --f2 --file after the %d uploads)" % (
            mf.rel(verify_path), len(pending)))
    return 0


BUILD_LOOP_MARK = "-- Build every template outside the DataModel"

# The canonical text of a built template, as tools/kit/make_fx_filing.py canon_texts writes it from a chunk's rows (the
# step-2 Studio proof's canon_dump, unchanged in what it writes).
CANON_LUAU = r'''-- The canonical text of a built template: one line per instance, every value 43f's builder sets, attributes sorted, the
-- lines sorted (make_fx_filing.py canon_texts writes the same text offline). canonHash is "<djb2> <lines>".
local function djb2(s: string): number
	local h = 5381
	local n = #s
	local i = 1
	while i <= n do
		local j = math.min(i + 4095, n)
		local bytes = { string.byte(s, i, j) }
		for k = 1, #bytes do
			h = (h * 33 + bytes[k]) % 4294967296
		end
		i = j + 1
	end
	return h
end

local function f4(v: number): string
	if math.abs(v) < 0.00005 then
		v = 0
	end
	return string.format("%.4f", v)
end

local function rng(r: NumberRange): string
	return f4(r.Min) .. "," .. f4(r.Max)
end

local function v3(v: Vector3): string
	return f4(v.X) .. "," .. f4(v.Y) .. "," .. f4(v.Z)
end

local function ang(v: Vector3): string
	local function a(x: number): string
		local s = f4(x)
		if s == "-180.0000" then
			s = "180.0000"
		end
		return s
	end
	return a(v.X) .. "," .. a(v.Y) .. "," .. a(v.Z)
end

local function ns(s: NumberSequence): string
	local t = {}
	for _, k in s.Keypoints do
		table.insert(t, f4(k.Time) .. ":" .. f4(k.Value) .. ":" .. f4(k.Envelope))
	end
	return table.concat(t, ";")
end

local function cs(s: ColorSequence): string
	local t = {}
	for _, k in s.Keypoints do
		table.insert(t, f4(k.Time) .. ":" .. string.lower(k.Value:ToHex()))
	end
	return table.concat(t, ";")
end

local function attrs(inst: Instance): string
	local t = {}
	for k, v in inst:GetAttributes() do
		local s
		if typeof(v) == "number" then
			s = f4(v)
		elseif typeof(v) == "boolean" or typeof(v) == "string" then
			s = tostring(v)
		elseif typeof(v) == "Vector3" then
			s = v3(v)
		elseif typeof(v) == "NumberSequence" then
			s = ns(v)
		else
			s = typeof(v) .. ":" .. tostring(v)
		end
		table.insert(t, k .. "=" .. s)
	end
	table.sort(t)
	return table.concat(t, " ")
end

local function aname(a: Attachment?): string
	return if a then a.Name else "nil"
end

local function canonText(folder: Instance): (string, number)
	local lines = { "F|" .. folder.Name .. "|" .. attrs(folder) }
	for _, inst in folder:GetDescendants() do
		if inst:IsA("Attachment") then
			table.insert(
				lines,
				"A|"
					.. inst.Name
					.. "|"
					.. v3(inst.Position)
					.. "|"
					.. ang(inst.Orientation)
					.. "|"
					.. attrs(inst)
			)
		elseif inst:IsA("ParticleEmitter") then
			local e = inst
			local fields = {
				e.Texture,
				f4(e.Rate),
				rng(e.Lifetime),
				rng(e.Speed),
				f4(e.SpreadAngle.X) .. "," .. f4(e.SpreadAngle.Y),
				e.EmissionDirection.Name,
				v3(e.Acceleration),
				f4(e.Drag),
				ns(e.Size),
				ns(e.Transparency),
				cs(e.Color),
				f4(e.LightEmission),
				tostring(e.LockedToPart),
				f4(e.VelocityInheritance),
				e.Orientation.Name,
				f4(e.ZOffset),
				rng(e.Rotation),
				rng(e.RotSpeed),
				e.FlipbookLayout.Name,
				e.FlipbookMode.Name,
				rng(e.FlipbookFramerate),
				tostring(e.FlipbookStartRandom),
				tostring(e.Enabled),
			}
			local parent = e.Parent :: Instance
			table.insert(
				lines,
				"E|"
					.. parent.Name
					.. "/"
					.. e.Name
					.. "|"
					.. table.concat(fields, "|")
					.. "|"
					.. attrs(e)
			)
		elseif inst:IsA("Trail") then
			local t = inst
			table.insert(
				lines,
				table.concat({
					"T",
					t.Name,
					t.Texture,
					aname(t.Attachment0),
					aname(t.Attachment1),
					t.TextureMode.Name,
					f4(t.TextureLength),
					f4(t.Lifetime),
					ns(t.WidthScale),
					ns(t.Transparency),
					cs(t.Color),
					f4(t.LightEmission),
					tostring(t.FaceCamera),
					f4(t.MinLength),
					tostring(t.Enabled),
					attrs(t),
				}, "|")
			)
		elseif inst:IsA("Beam") then
			local b = inst
			table.insert(
				lines,
				table.concat({
					"B",
					b.Name,
					b.Texture,
					aname(b.Attachment0),
					aname(b.Attachment1),
					b.TextureMode.Name,
					f4(b.TextureLength),
					f4(b.TextureSpeed),
					f4(b.Width0),
					f4(b.Width1),
					f4(b.LightEmission),
					tostring(b.FaceCamera),
					cs(b.Color),
					ns(b.Transparency),
					tostring(b.Enabled),
					attrs(b),
				}, "|")
			)
		else
			table.insert(lines, "X|" .. inst.ClassName .. "|" .. inst:GetFullName())
		end
	end
	table.sort(lines)
	return table.concat(lines, "\n"), #lines
end

local function canonHash(folder: Instance): string
	local text, n = canonText(folder)
	return tostring(djb2(text)) .. " " .. tostring(n)
end
'''

# 43g after the builder's functions and CANON: the guard, the build, the swap and the read-back.
F2_TAIL = r'''
-- The guard: KitArt.Fx holds the TOTAL templates, the untouched ones exactly as 43f built them and each redone one as 43f
-- or this chunk built it. Anything else, and 43g refuses before it writes.
local kitArt = ServerStorage:FindFirstChild(SOURCE_FOLDER)
local fx = if kitArt then kitArt:FindFirstChild(FAMILY) else nil
assert(
	fx,
	"43g: no ServerStorage." .. SOURCE_FOLDER .. "." .. FAMILY .. ": run 43f first; nothing written"
)
local fxFolder = fx :: Instance
local faults: { string } = {}
local seen = 0
for _, child in fxFolder:GetChildren() do
	seen += 1
	local got = canonHash(child)
	local keep, old, want = KEEP[child.Name], OLD[child.Name], WANT[child.Name]
	if keep then
		if got ~= keep then
			table.insert(faults, child.Name .. " is " .. got .. ", not 43f's " .. keep)
		end
	elseif want then
		if got ~= old and got ~= want then
			table.insert(
				faults,
				child.Name .. " is " .. got .. ", neither 43f's " .. old .. " nor 43g's " .. want
			)
		end
	else
		table.insert(faults, child.Name .. " is not one of the " .. TOTAL .. " templates")
	end
end
for _, list in { KEEP, WANT } do
	for key in list do
		if not fxFolder:FindFirstChild(key) then
			table.insert(faults, "no " .. key)
		end
	end
end
if seen ~= TOTAL then
	table.insert(faults, string.format("%d templates, expected %d", seen, TOTAL))
end
table.sort(faults)
assert(#faults == 0, "43g refused, nothing written: " .. table.concat(faults, "; "))

-- Build the redone templates outside the DataModel; each must hash as planned before anything is written.
local built: { Instance } = {}
for index, t in TEMPLATES do
	local folder = template(t)
	local got = canonHash(folder)
	assert(
		got == WANT[folder.Name],
		"43g: built "
			.. folder.Name
			.. " as "
			.. got
			.. ", planned "
			.. tostring(WANT[folder.Name])
			.. "; nothing written"
	)
	table.insert(built, folder)
	if index % BATCH == 0 then
		task.wait()
	end
end

-- Swap each redone template into KitArt.Fx, and into ReplicatedStorage.Assets.Fx.Cos where a copy of it is.
local assets = ReplicatedStorage:FindFirstChild("Assets")
local assetFx = if assets then assets:FindFirstChild(FAMILY) else nil
local cos = if assetFx then assetFx:FindFirstChild("Cos") else nil
local replaced, mirrors = 0, 0
for _, folder in built do
	local old = fxFolder:FindFirstChild(folder.Name)
	if old then
		old:Destroy()
		replaced += 1
	end
	folder.Parent = fxFolder
	local copy = if cos then cos:FindFirstChild(folder.Name) else nil
	if copy then
		copy:Destroy()
		folder:Clone().Parent = cos
		mirrors += 1
	end
end

-- Read back every template and the whole folder's canonical text.
local keys: { string } = {}
for _, child in fxFolder:GetChildren() do
	table.insert(keys, child.Name)
end
table.sort(keys)
local texts: { string } = {}
local planned = 0
for _, key in keys do
	local child = fxFolder:FindFirstChild(key) :: Instance
	local text, n = canonText(child)
	table.insert(texts, text)
	if tostring(djb2(text)) .. " " .. tostring(n) == (KEEP[key] or WANT[key]) then
		planned += 1
	end
end
local redoneKeys: { string } = {}
for _, t in TEMPLATES do
	table.insert(redoneKeys, (row(t.H)).Key)
end
local untouched = 0
for _ in KEEP do
	untouched += 1
end
return string.format(
	"redone %d (%s), untouched %d as 43f built them, replaced %d, Cos mirrors %d, templates %d, as planned %d, all %d, plan %s",
	#built,
	table.concat(redoneKeys, ", "),
	untouched,
	replaced,
	mirrors,
	#keys,
	planned,
	djb2(table.concat(texts, "\n")),
	PLAN_DIGEST
)
'''

# 48g after CANON: read-only readings, the controls and the JSON.
VERIFY_TAIL = r'''
local kitArt = ServerStorage:FindFirstChild(SOURCE_FOLDER)
local fx = if kitArt then kitArt:FindFirstChild(FAMILY) else nil
local result: { [string]: any } = {
	templates = 0,
	untouched = { ok = 0, bad = {} },
	redone = { ok = 0, old = {}, bad = {} },
	foreign = {},
	missing = {},
	copies = 0,
	pending = #PENDING,
	all = 0,
	wantAll = ALL,
	controls = {},
}

-- One template's reading: "ok", "old" (a redone one still as 43f built it), "bad" or "foreign".
local function judge(child: Instance): string
	local want = EXPECT[child.Name]
	if not want then
		return "foreign"
	end
	local got = canonHash(child)
	if got == want then
		return "ok"
	end
	return if OLD[child.Name] and got == OLD[child.Name] then "old" else "bad"
end

if fx then
	local keys: { string } = {}
	for _, child in fx:GetChildren() do
		table.insert(keys, child.Name)
	end
	table.sort(keys)
	local texts: { string } = {}
	for _, key in keys do
		local child = fx:FindFirstChild(key) :: Instance
		result.templates += 1
		local verdict = judge(child)
		local group = if OLD[key] then result.redone else result.untouched
		if verdict == "ok" then
			group.ok += 1
		elseif verdict == "old" then
			table.insert(result.redone.old, key)
		elseif verdict == "bad" then
			table.insert(group.bad, key .. " " .. canonHash(child))
		else
			table.insert(result.foreign, key)
		end
		table.insert(texts, (canonText(child)))
	end
	result.all = djb2(table.concat(texts, "\n"))
	for key in EXPECT do
		if not fx:FindFirstChild(key) then
			table.insert(result.missing, key)
		end
	end
	table.sort(result.missing)
else
	table.insert(result.missing, SOURCE_FOLDER .. "." .. FAMILY)
end
for _, inst in ReplicatedStorage:GetDescendants() do
	if EXPECT[inst.Name] then
		result.copies += 1
	end
end

-- Controls: a clone broken one way must not read "ok"; a stray name must read "foreign".
local function firstEmitter(t: Instance): ParticleEmitter?
	for _, x in t:GetDescendants() do
		if x:IsA("ParticleEmitter") then
			return x
		end
	end
	return nil
end
local function control(key: string, breakIt: (Instance) -> ()): boolean
	local real = if fx then fx:FindFirstChild(key) else nil
	if not real then
		return false
	end
	local clone = real:Clone()
	local ok = pcall(breakIt, clone) and judge(clone) ~= "ok"
	clone:Destroy()
	return ok
end
result.controls.RedoneRate = control(CONTROL_REDONE, function(t)
	local e = firstEmitter(t) :: ParticleEmitter
	e.Rate += 1
end)
result.controls.UntouchedTexture = control(CONTROL_UNTOUCHED, function(t)
	local e = firstEmitter(t) :: ParticleEmitter
	e.Texture = "rbxassetid://1"
end)
local stray = Instance.new("Folder")
stray.Name = "Fx_NotATemplate"
result.controls.Foreign = judge(stray) == "foreign"
stray:Destroy()

local controlsPass = true
for _, flagged in result.controls do
	controlsPass = controlsPass and flagged
end
result.pass = result.templates == TOTAL
	and #result.untouched.bad == 0
	and #result.redone.bad == 0
	and #result.redone.old == 0
	and #result.foreign == 0
	and #result.missing == 0
	and result.copies == 0
	and result.pending == 0
	and result.all == ALL
	and controlsPass
return HttpService:JSONEncode(result)
'''


# The chunk's builder: hand-written Luau, laid out by StyLua; the data above it in the chunk is generated.
BUILDER = r'''-- "a=b c=d | e=f": a row's fields before the bar, its attributes after it (no value holds a space).
local function words(text: string): { [string]: string }
	local out: { [string]: string } = {}
	for word in string.gmatch(text, "%S+") do
		local name, value = string.match(word, "^([%w_]+)=(%S+)$")
		assert(name and value, "43f: not a name=value word: " .. word)
		out[name] = value
	end
	return out
end

local function row(text: string): ({ [string]: string }, { [string]: string })
	local before, after = string.match(text, "^(.-)%s*|%s*(.*)$")
	if before == nil then
		return words(text), {}
	end
	return words(before), words(after :: string)
end

local function numbers(text: string): { number }
	local out: { number } = {}
	for word in string.gmatch(text, "[^,]+") do
		local value = tonumber(word)
		assert(value, "43f: not a number: " .. word)
		table.insert(out, value)
	end
	return out
end

local function number(text: string): number
	local n = numbers(text)
	assert(#n == 1, "43f: not one number: " .. text)
	return n[1]
end

local function vec3(text: string): Vector3
	local n = numbers(text)
	assert(#n == 3, "43f: not three numbers: " .. text)
	return Vector3.new(n[1], n[2], n[3])
end

-- "a,b", or "a" for a,a.
local function range(text: string): NumberRange
	local n = numbers(text)
	assert(#n == 1 or #n == 2, "43f: not one or two numbers: " .. text)
	return NumberRange.new(n[1], n[2] or n[1])
end

local function numberSequence(text: string): NumberSequence
	local keys: { NumberSequenceKeypoint } = {}
	for word in string.gmatch(text, "[^,]+") do
		local t, v = string.match(word, "^([^:]+):([^:]+)$")
		assert(t and v, "43f: not a time:value key: " .. word)
		table.insert(keys, NumberSequenceKeypoint.new(number(t), number(v)))
	end
	return NumberSequence.new(keys)
end

-- "t:#RRGGBB,t:#RRGGBB", or "#RRGGBB" for one colour throughout.
local function colorSequence(text: string): ColorSequence
	if string.match(text, "^#%x%x%x%x%x%x$") then
		return ColorSequence.new(Color3.fromHex(text))
	end
	local keys: { ColorSequenceKeypoint } = {}
	for word in string.gmatch(text, "[^,]+") do
		local t, hex = string.match(word, "^([^:]+):(#%x%x%x%x%x%x)$")
		assert(t and hex, "43f: not a time:#colour key: " .. word)
		table.insert(keys, ColorSequenceKeypoint.new(number(t), Color3.fromHex(hex)))
	end
	return ColorSequence.new(keys)
end

local function bool(text: string): boolean
	assert(text == "true" or text == "false", "43f: not a boolean: " .. text)
	return text == "true"
end

local function enumItem(enum: any, name: string): any
	local item = enum[name]
	assert(item, "43f: no enum item " .. name)
	return item
end

local function texture(key: string, standIn: boolean): string
	if standIn then
		return STAND_IN_TEXTURE
	end
	local id = IDS[key]
	assert(id, "43f: no uploaded id for " .. key)
	return TEXTURE_PREFIX .. tostring(id)
end

local function setAttributes(inst: Instance, attributes: { [string]: string })
	for name, text in attributes do
		local value: any
		if text == "true" or text == "false" then
			value = text == "true"
		elseif VECTOR_ATTRIBUTES[name] then
			value = vec3(text)
		elseif STRING_ATTRIBUTES[name] then
			value = text
		else
			value = number(text)
		end
		inst:SetAttribute(name, value)
	end
end

-- One ParticleEmitter on the attachment its row follows: every property is set, from the row or DEFAULTS, and
-- Enabled is always false.
local function emitter(text: string, standIn: boolean, holder: Attachment)
	local f, attributes = row(text)
	local function get(field: string): string
		local value = f[field] or DEFAULTS[field]
		assert(value, "43f: no " .. field .. " in " .. text)
		return value
	end
	local spread = numbers(get("Spread")) -- SpreadAngle x,y (one number for x,x)
	local e = Instance.new("ParticleEmitter")
	e.Name = get("T")
	e.Enabled = false
	e.Texture = texture(get("T"), standIn)
	e.Rate = number(get("Rate"))
	e.Lifetime = range(get("Life"))
	e.Speed = range(get("Speed"))
	e.SpreadAngle = Vector2.new(spread[1], spread[2] or spread[1])
	e.EmissionDirection = enumItem(Enum.NormalId, get("Dir"))
	e.Acceleration = vec3(get("Accel"))
	e.Drag = number(get("Drag"))
	e.Size = numberSequence(get("Size"))
	e.Transparency = numberSequence(get("Alpha"))
	e.Color = colorSequence(get("Color"))
	e.LightEmission = number(get("LE"))
	e.LockedToPart = bool(get("Lock"))
	e.VelocityInheritance = number(get("Inherit"))
	e.Orientation = enumItem(Enum.ParticleOrientation, get("Orient"))
	e.ZOffset = number(get("ZOffset"))
	e.Rotation = range(get("Rot"))
	e.RotSpeed = range(get("Spin"))
	e.FlipbookLayout = enumItem(Enum.ParticleFlipbookLayout, get("Book"))
	if f.Mode then
		e.FlipbookMode = enumItem(Enum.ParticleFlipbookMode, f.Mode)
	end
	if f.Fps then
		e.FlipbookFramerate = range(f.Fps)
	end
	e.FlipbookStartRandom = bool(get("Random"))
	setAttributes(e, attributes)
	e.Parent = holder
end

local function attachment(text: string, parent: Instance): Attachment
	local f, attributes = row(text)
	local a = Instance.new("Attachment")
	a.Name = f.N
	a.Position = vec3(f.P)
	if f.O then
		a.Orientation = vec3(f.O)
	end
	setAttributes(a, attributes)
	a.Parent = parent
	return a
end

-- The DropTrail ribbon between TrailA and TrailB (TRAIL_COMMON, then its row); a stand-in has no texture and
-- the row's two colours.
local function trail(text: string, standIn: boolean, parent: Instance)
	local f = row(TRAIL_COMMON .. " " .. text)
	local t = Instance.new("Trail")
	t.Name = f.T
	t.Attachment0 = parent:FindFirstChild(f.A0) :: Attachment
	t.Attachment1 = parent:FindFirstChild(f.A1) :: Attachment
	t.Texture = if standIn then "" else texture(f.T, false)
	t.TextureMode = Enum.TextureMode.Wrap
	t.TextureLength = number(f.Length)
	t.Lifetime = number(f.Life)
	t.WidthScale = numberSequence(f.Width)
	t.Transparency = numberSequence(f.Alpha)
	t.Color = colorSequence(if standIn then f.StandInColor else f.Color)
	t.LightEmission = number(f.LE)
	t.FaceCamera = true
	t.MinLength = number(f.MinLength)
	t.Parent = parent
end

-- Win_Beam's light: hidden at rest (Transparency 1, Enabled false). Its Transparency over time is the Fade
-- attribute (a NumberSequence over FadeSeconds), the same along its length: the client plays it.
local function beam(text: string, standIn: boolean, parent: Instance)
	local f = row(text)
	local b = Instance.new("Beam")
	b.Name = f.T
	b.Attachment0 = parent:FindFirstChild(f.A0) :: Attachment
	b.Attachment1 = parent:FindFirstChild(f.A1) :: Attachment
	b.Texture = texture(f.T, standIn)
	b.TextureMode = Enum.TextureMode.Wrap
	b.TextureLength = number(f.Length)
	b.TextureSpeed = 0
	b.Width0 = number(f.Width0)
	b.Width1 = number(f.Width1)
	b.LightEmission = number(f.LE)
	b.FaceCamera = true
	b.Color = ColorSequence.new(Color3.new(1, 1, 1))
	b.Transparency = NumberSequence.new(1)
	b.Enabled = false
	b:SetAttribute("Fade", numberSequence(f.Fade))
	b:SetAttribute("FadeSeconds", number(f.FadeSeconds))
	b.Parent = parent
end

-- One template: its header row H (Key, Slot, Source, Anchor, StandIn when true, Seconds, Flashes when not 0,
-- Budget = FxLive,FxQuiet,FxLow,FxLowQuiet, Digest), its Rows (an Attachment row N=..., then that attachment's
-- emitter rows T=...), and its Trail or Beam row.
local function template(t: { [string]: any }): Folder
	local h = row(t.H)
	local standIn = h.StandIn == "true"
	local budget = numbers(h.Budget)
	assert(#budget == 4, "43f: Budget is not 4 numbers in " .. t.H)
	local folder = Instance.new("Folder")
	folder.Name = h.Key
	folder:SetAttribute("KitKey", h.Key)
	folder:SetAttribute("KitFamily", FAMILY)
	folder:SetAttribute("KitSlot", h.Slot)
	folder:SetAttribute("KitStandIn", standIn)
	folder:SetAttribute("KitDigest", h.Digest)
	folder:SetAttribute("FxSource", h.Source)
	folder:SetAttribute("FxAnchor", h.Anchor)
	folder:SetAttribute("FxLive", budget[1])
	folder:SetAttribute("FxQuiet", budget[2])
	folder:SetAttribute("FxLow", budget[3])
	folder:SetAttribute("FxLowQuiet", budget[4])
	folder:SetAttribute("FxSeconds", number(h.Seconds))
	folder:SetAttribute("FxFlashes", number(h.Flashes or "0"))
	local holder: Attachment? = nil
	for _, text in t.Rows do
		if string.sub(text, 1, 2) == "N=" then
			holder = attachment(text, folder)
		else
			assert(holder, "43f: an emitter row before any attachment in " .. h.Key)
			emitter(text, standIn, holder :: Attachment)
		end
	end
	if t.Trail then
		trail(t.Trail, standIn, folder)
	end
	if t.Beam then
		beam(t.Beam, standIn, folder)
	end
	return folder
end

-- Build every template outside the DataModel, a few between two task.wait().
local keys: { [string]: boolean } = {}
local made = 0
local fresh = Instance.new("Folder")
fresh.Name = FAMILY
for index, t in TEMPLATES do
	local folder = template(t)
	keys[folder.Name] = true
	folder.Parent = fresh
	made += 1
	if index % BATCH == 0 then
		task.wait()
	end
end

-- Count what was built (before the folder goes in).
local slots: { [string]: number } = {}
local counts = { standIns = 0, attachments = 0, emitters = 0, trails = 0, beams = 0, parts = 0 }
local textures: { [string]: boolean } = {}
local textureCount = 0
for _, folder in fresh:GetChildren() do
	local slot = folder:GetAttribute("KitSlot") :: string
	slots[slot] = (slots[slot] or 0) + 1
	if folder:GetAttribute("KitStandIn") == true then
		counts.standIns += 1
	end
	for _, inst in folder:GetDescendants() do
		local image: string? = nil
		if inst:IsA("Attachment") then
			counts.attachments += 1
		elseif inst:IsA("ParticleEmitter") then
			counts.emitters += 1
			image = inst.Texture
		elseif inst:IsA("Trail") then
			counts.trails += 1
			image = inst.Texture
		elseif inst:IsA("Beam") then
			counts.beams += 1
			image = inst.Texture
		elseif inst:IsA("BasePart") then
			counts.parts += 1
		end
		if
			image
			and string.sub(image, 1, #TEXTURE_PREFIX) == TEXTURE_PREFIX
			and not textures[image]
		then
			textures[image] = true
			textureCount += 1
		end
	end
end
local idCount = 0
for _ in IDS do
	idCount += 1
end

-- Replace ServerStorage.KitArt.Fx in one parent write. A child of the old folder that is not one of these
-- templates is kept (moved into the new folder) and listed: world/48 E6 then flags it.
local kitArt = ServerStorage:FindFirstChild(SOURCE_FOLDER)
if not kitArt then
	kitArt = Instance.new("Folder")
	kitArt.Name = SOURCE_FOLDER
	kitArt.Parent = ServerStorage
end
local replaced = 0
local kept: { string } = {}
local old = (kitArt :: Instance):FindFirstChild(FAMILY)
if old then
	for _, child in old:GetChildren() do
		if keys[child.Name] then
			replaced += 1
		else
			table.insert(kept, child.Name)
			child.Parent = fresh
		end
	end
	old:Destroy()
end
fresh.Parent = kitArt

-- Read-only: a template name under ReplicatedStorage would be a saved copy live clients download.
local copies = 0
for _, inst in ReplicatedStorage:GetDescendants() do
	if keys[inst.Name] then
		copies += 1
	end
end

return string.format(
	"filed %d (DropTrail %d, KillFx %d, Aura %d, WinFx %d, ItemFx %d), stand-ins %d, attachments %d, emitters %d, "
		.. "trails %d, beams %d, baseparts %d, textures %d of %d ids, replaced %d, kept %d (%s), "
		.. "ReplicatedStorage copies %d, plan %s",
	made,
	slots.DropTrail or 0,
	slots.KillFx or 0,
	slots.Aura or 0,
	slots.WinFx or 0,
	slots.ItemFx or 0,
	counts.standIns,
	counts.attachments,
	counts.emitters,
	counts.trails,
	counts.beams,
	counts.parts,
	textureCount,
	idCount,
	replaced,
	#kept,
	if #kept > 0 then table.concat(kept, ", ") else "none",
	copies,
	PLAN_DIGEST
)
'''


if __name__ == "__main__":
    sys.exit(main())
