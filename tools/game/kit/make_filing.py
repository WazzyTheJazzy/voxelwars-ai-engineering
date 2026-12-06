"""VoxelWars kit filing chunks (architecture-kit.md sections 6 and 8; Release 2 "Wardrobe", Slices 8a and 10).

Plain Python 3, no Blender. Run it isolated from the game folder:
  python -I tools/kit/make_filing.py --family wear --standins         world/46a_wear_standins.luau (stand-ins v2)
  python -I tools/kit/make_filing.py --family wear --file             world/46_file_wear.luau, the real-art chunk
  python -I tools/kit/make_filing.py --family wear --file --preview   46 with every ITEM_IDS entry 0 (errors in Studio)
  python -I tools/kit/make_filing.py --family wear --check            exit 1 if 46a, 46 or world/48's WEAR KEYS block
                                                                      on disk differs from a fresh render (or 48 does
                                                                      not hold the block's markers exactly once), or if
                                                                      the mirrored WearHarnessMarks' MANIFEST_MESHES is
                                                                      missing or is not 48's EXPECTED_MESHES; writes
                                                                      nothing
Every writing mode also rewrites world/48's WEAR KEYS block (between its markers; the rest of 48 is hand-written).
The block is a pure function of the manifests and the uploaded-wear.json entries that pass, so a preview never puts
a 0 where an uploaded id is recorded. Each written chunk's bytes and djb2 are printed; one over 44,000 bytes goes by
the 49 route, and the run prints its parts (whole lines, at most 40,000 bytes each) with their bytes and djb2.

It reads only art/kit/<family>/<group>/<family>-<group>-manifest.json (never round1/),
art/kit/wear/uploaded-wear.json and Theme's source text, and writes only world/4N_*.luau: LF line endings, UTF-8 with
no BOM, deterministic (rows sorted by key). It never touches make_wear.py, kitlib, art, uploads or the mirror.

Exit 2 lists every problem and writes nothing: a Cosmetics id over Remote.IdMaxLength (32), two groups that give one
id, a voxel that disagrees with the id (a hat's voxel is its id, a cape's is CapeMesh_<rest>), a piece offset that is
not its seat (outfits (0, 0, 0)), an outfit group missing one of its five slots, a group the key map does not take,
or a hidesHair that is not a boolean. Slice 10 adds (roblox-architect-wardrobe-s10.md decisions 5-8 and 10):
  - a mesh with no meshBoxes row (or one that is not a positive size and a centre), a meshBoxes row no piece lists;
  - a piece whose mesh boxes' union is not its piece box within 0.001;
  - a mesh name listed twice, in one manifest or across them;
  - a mesh whose name is not its group plus a decision-6 suffix (hat "", _Glow, _Spin; cape "", _Glow, _RowN,
    _RowN_Glow; outfit _<Slot>, _<Slot>_Glow), or two meshes that give one part name;
  - cape hinged rows that are not Row1..Row5 of the cape's own meshes, or a RowN pivot farther than
    Theme.KitArt.HingeTolerance from RowN's top face or outside its Z extent grown by it (the worst gap is always
    printed);
  - a _Spin mesh with no spin row (unit axis, pivot, seconds > 0, parts = that mesh), or a spin row with no _Spin
    mesh;
  - a piece with no 40-hex digest, or no readable hinge tolerance;
  - a hinged row listed twice;
  - a number that is not finite (NaN or Infinity in a manifest, or one too large for a double) anywhere a chunk
    or a refusal reads it, and a piece box (size, centre) that is not two 3-vectors of finite numbers;
  - a group or a mesh name that is not a Luau name (46 and 48 key their tables by them), or an items[group].meshes
    list that is not the group's pieces' meshes (the item FBX holds items[].meshes);
  - a manifest or record that is not readable JSON (NaN, Infinity, or nested too deeply to read), or input so
    malformed that it cannot be read (a missing field, a wrong type, a value nested too deeply to walk): "refused:
    malformed input", still exit 2 and nothing written;
  - a control character (a newline, say) in any string a chunk would carry.
--file (without --preview) also needs, for every group, a top-level art/kit/wear/uploaded-wear.json entry whose id is
a positive integer up to 2^53 that no other group's entry names, whose sha1 is the manifest's items[group].pixelSha1
and whose fileSha1 is its pngSha1, each a 40-hex sha1 (decision 3). --preview skips only those upload refusals (and
prints them).

The hinge tolerance is Theme.KitArt.HingeTolerance read from Theme's source text: --theme <Theme.luau>, else the
mirror's src-mirror/ReplicatedStorage/Shared/Theme.luau (exactly one HingeTolerance row, or exit 2). The run prints
which file. --art, --world and --marks point the tool at copies (tests); the defaults are the game's own folders. A
writing run with --art or --theme also needs --world, so test inputs never reach the game's own world/.

8a builds the common emitter and the wear family. Slices 8b, 9 and 8c each add one family function here (items,
chests, armor) in the same shape, never a new generator.
"""

import argparse
import glob
import hashlib
import json
import math
import os
import re
import sys
import textwrap

sys.dont_write_bytecode = True
KIT = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.normpath(os.path.join(KIT, "..", ".."))
WORLD = os.path.join(GAME, "world")
ART_KIT = os.path.join(GAME, "art", "kit")
THEME_MIRROR = os.path.join(GAME, "src-mirror", "ReplicatedStorage", "Shared", "Theme.luau")
MARKS_MIRROR = os.path.join(GAME, "src-mirror", "ServerStorage", "VoxelTest", "WearHarnessMarks.luau")
UPLOADED_WEAR = "uploaded-wear.json"

PLACE_GUARD = (
    "assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704, \"46a runs in the VoxelWars place only\")"
)
FILE_PLACE_GUARD = (
    "assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704, \"46 runs in the VoxelWars place only\")"
)
ID_MAX_LENGTH = 32  # MetaConfig Remote.IdMaxLength
ASSET_ID_MAX = 2 ** 53  # Luau numbers are doubles: a larger item image id does not survive the chunk
TOLERANCE = 0.001
TRANSPORT_LIMIT = 44000  # bytes one execute_luau carries safely; a larger chunk goes by the 49 route
ROUTE_PART_LIMIT = 40000  # a 49-route part, leaving room for the call that appends it to the temporary ModuleScript
SHA1_HEX = re.compile(r"^[0-9a-f]{40}\Z")  # \Z, not $: $ also matches before a final newline
LUAU_NAME = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*\Z")  # 46 and 48 key their tables by bare group and id names

# The kit frame, the same numbers as Theme.KitArt (Seats, HandleName, HandleSize, Attributes, Parts, SourceFolder) and
# MetaConfig Cosmetics.CapeJointC1. world/48 and C130 Templates read the result against Theme in Studio.
SEATS = {"Head": (0.0, 0.75, 0.0), "Cape": (0.0, 1.125, 0.47), "Outfit": (0.0, 0.0, 0.0)}
CAPE_JOINT_C1 = (0.0, 1.5, 0.0)
HANDLE_NAME = "Handle"
HANDLE_SIZE = 0.2
SOURCE_FOLDER = "KitArt"
WEAR_FAMILY = "Wearables"
ATTRIBUTES = {
    "Key": "KitKey",
    "Family": "KitFamily",
    "Slot": "KitSlot",
    "StandIn": "KitStandIn",
    "Digest": "KitDigest",
    "HidesHair": "KitHidesHair",
    "Part": "KitPart",
    "Offset": "KitOffset",
    "Hinge": "KitHinge",
    "Mesh": "KitMesh",
    "SpinAxis": "KitSpinAxis",
    "SpinPivot": "KitSpinPivot",
    "SpinSeconds": "KitSpinSeconds",
}

# Theme RARITY_ROWS Bottom, and Mythic's Reveal.Rarities.Mythic.Glow.
RARITY_COLOURS = {
    "Common": "#B8B8B8",
    "Uncommon": "#7FDC6A",
    "Rare": "#5AA9FF",
    "Epic": "#C07BFF",
    "Legendary": "#FFB02E",
    "Mythic": "#FF5A8A",
}

# Config.Character.Rig (PxStuds 0.1875): each part's rest centre from the Torso's centre, studs.
REST = {
    "Torso": (0.0, 0.0, 0.0),
    "Left Arm": (-1.125, 0.0, 0.0),
    "Right Arm": (1.125, 0.0, 0.0),
    "Left Leg": (-0.375, -2.25, 0.0),
    "Right Leg": (0.375, -2.25, 0.0),
}
OUTFIT_SLOTS = ("Torso", "ArmL", "ArmR", "LegL", "LegR")  # make_wear.py class_outfit
# Theme.KitArt.Parts (decision 6): the template part names. A glow part is its piece's name plus GLOW_SUFFIX.
HAT_PART = "Shell"
CAPE_PART = "Collar"
SPIN_PART = "Spin"
ROW_PREFIX = "Row"
ROW_COUNT = 5
GLOW_SUFFIX = "_Glow"
ROW_SUFFIX = re.compile(r"^_Row([0-9]+)$")

# Manifest group -> Cosmetics id (section 6). Slice 10's Cosmetics rows use these ids; a different id is a renamed
# manifest group, never a lookup table.
KEY_MAP = (
    (re.compile(r"^W\d+[AB]?_Hat_(.+)$"), "Head", "Head_"),
    (re.compile(r"^W\d+_Cape_(.+)$"), "Cape", "Cape_"),
    (re.compile(r"^W\d+_Outfit_(.+)$"), "Outfit", "Outfit_"),
)

STANDINS_CHUNK = "46a_wear_standins.luau"
FILE_CHUNK = "46_file_wear.luau"
VERIFY_CHUNK = "48_kit_verify.luau"
KEY_BLOCK_BEGIN = "-- BEGIN WEAR KEYS (GENERATED by tools/kit/make_filing.py --family wear; --check compares it)"
KEY_BLOCK_END = "-- END WEAR KEYS"
MARKS_BLOCK_START = "local MANIFEST_MESHES = {"


class Problems(Exception):
    def __init__(self, problems):
        super().__init__("\n".join(problems))
        self.problems = problems


class Where:
    """The folders a run reads and writes: the game's own unless a test points it at copies."""

    def __init__(self, args):
        self.art = os.path.abspath(args.art) if args.art else ART_KIT
        self.world = os.path.abspath(args.world) if args.world else WORLD
        self.theme = os.path.abspath(args.theme) if args.theme else None
        self.marks = os.path.abspath(args.marks) if args.marks else MARKS_MIRROR

    def uploaded(self):
        return os.path.join(self.art, "wear", UPLOADED_WEAR)


# ─── The common emitter ──────────────────────────────────────────────────────


def lua_number(value):
    """A short, exact-enough Luau number: 4 decimals, no trailing zeros, no negative zero. A NaN or an infinity would
    reach the chunk as a bare nan or inf (an undefined global, nil in Luau), so it stops the run before any write."""
    value = float(value)
    if not math.isfinite(value):
        raise Problems(["%r is not a finite number: no chunk can carry it" % value])
    text = ("%.4f" % value).rstrip("0").rstrip(".")
    return "0" if text in ("-0", "") else text


def lua_vec(values):
    return "{ " + ", ".join(lua_number(v) for v in values) + " }"


def lua_string(text):
    """A Luau string literal. A control character (a newline, say) would break the chunk's string, so any one stops the
    run before any write, as lua_number stops a number that is not finite."""
    if any(ord(ch) < 32 or ord(ch) == 127 for ch in text):
        raise Problems(["%r has a control character, which no chunk string may carry" % (text,)])
    return '"' + text.replace("\\", "\\\\").replace('"', '\\"') + '"'


def manifest_line(path):
    """A chunk header's comment line for one manifest path. A control character (a newline, say) would end the
    comment and put the rest of the path in the chunk as code, so any one stops the run, as lua_string does."""
    if any(ord(ch) < 32 or ord(ch) == 127 for ch in path):
        raise Problems(["%r has a control character, which no chunk comment may carry" % (path,)])
    return "--   " + path


def printable(text):
    """A name as a refusal shows it: as it is, or quoted with its escapes when it holds a character that does not show
    (a final newline would otherwise split the refusal over two lines and hide what is refused)."""
    return text if text.isprintable() else repr(text)


def lua_bool(value):
    return "true" if value else "false"


def lua_args(values):
    return ", ".join(lua_number(v) for v in values)


def comment(text, width=110):
    """A Luau comment paragraph, wrapped (deterministically) to `width` columns."""
    return ["-- " + line for line in textwrap.wrap(text, width - 3, break_long_words=False, break_on_hyphens=False)]


def rel(path):
    return os.path.relpath(path, GAME).replace("\\", "/")


def is_retired(group):
    """make_wear.py is_retired: the round-1 A hats and the round-1 outfit sets no longer build."""
    return group.startswith("W0A_") or group.startswith("W0B_Outfit_")


def write_lf(path, text):
    with open(path, "w", encoding="utf-8", newline="\n") as handle:
        handle.write(text)


def read_text(path):
    with open(path, encoding="utf-8", newline="") as handle:
        return handle.read()


def is_number(value):
    """A finite JSON number (not a bool). An integer too large for a double is not one either."""
    if isinstance(value, bool) or not isinstance(value, (int, float)):
        return False
    try:
        return math.isfinite(value)
    except OverflowError:
        return False


def is_vec3(value):
    return isinstance(value, (list, tuple)) and len(value) == 3 and all(is_number(v) for v in value)


def near(a, b):
    """Both are 3-vectors of finite numbers and every component is within TOLERANCE; a malformed one is never near."""
    return is_vec3(a) and is_vec3(b) and all(abs(float(x) - float(y)) <= TOLERANCE for x, y in zip(a, b))


def add(a, b):
    return tuple(float(x) + float(y) for x, y in zip(a, b))


def djb2(data):
    """The studio's chunk hash: h = 5381, then h = (h * 33 + byte) mod 2^32 over the file's bytes."""
    h = 5381
    for byte in data:
        h = (h * 33 + byte) % 4294967296
    return h


def route_parts(text):
    """The 49 route's parts: whole lines, each part at most ROUTE_PART_LIMIT bytes; they join back to text."""
    parts, current, first = [], [], 1
    for number, line in enumerate(text.encode("utf-8").splitlines(keepends=True), 1):
        if current and sum(len(x) for x in current) + len(line) > ROUTE_PART_LIMIT:
            parts.append((first, number - 1, b"".join(current)))
            current, first = [], number
        current.append(line)
    if current:
        parts.append((first, first + len(current) - 1, b"".join(current)))
    return parts


def chunk_line(path, text):
    """A written chunk's bytes and djb2; over the transport limit, its 49-route parts too."""
    data = text.encode("utf-8")
    line = "%s: %d bytes, djb2 %d" % (rel(path), len(data), djb2(data))
    if len(data) <= TRANSPORT_LIMIT:
        return line
    parts = route_parts(text)
    lines = [line + " (over %d bytes: send it by the 49 route, %d parts)" % (TRANSPORT_LIMIT, len(parts))]
    for index, (first, last, part) in enumerate(parts, 1):
        lines.append("  part %d: lines %d-%d, %d bytes, djb2 %d" % (index, first, last, len(part), djb2(part)))
    return "\n".join(lines)


def replace_block(text, block, path):
    """48 with its WEAR KEYS block replaced; the markers must each appear once."""
    if text.count(KEY_BLOCK_BEGIN) != 1 or text.count(KEY_BLOCK_END) != 1:
        raise Problems(["%s: the WEAR KEYS markers are not there exactly once each" % rel(path)])
    start = text.index(KEY_BLOCK_BEGIN)
    end = text.index(KEY_BLOCK_END) + len(KEY_BLOCK_END)
    if end < start:
        raise Problems(["%s: the WEAR KEYS END marker comes before BEGIN" % rel(path)])
    return text[:start] + block + text[end:]


def current_block(text):
    start, end = text.find(KEY_BLOCK_BEGIN), text.find(KEY_BLOCK_END)
    if start < 0 or end < start:
        return None
    return text[start:end + len(KEY_BLOCK_END)]


# ─── The hinge tolerance (Theme.KitArt.HingeTolerance) ────────────────────────


def hinge_tolerance(where):
    """(tolerance or None, where it came from, problems): Theme.KitArt.HingeTolerance from Theme's source text."""
    theme = where.theme or THEME_MIRROR
    if not os.path.exists(theme):
        return None, None, ["no hinge tolerance: %s does not exist (pass --theme <Theme.luau>)" % rel(theme)]
    found = re.findall(r"^\s*HingeTolerance\s*=\s*([0-9]*\.?[0-9]+)\s*,", read_text(theme), re.M)
    if len(found) != 1 or not 0 < float(found[0]) < 1:
        return None, None, ["no hinge tolerance: %s has %d HingeTolerance rows (want one, between 0 and 1)"
                            % (rel(theme), len(found))]
    return float(found[0]), "Theme.KitArt.HingeTolerance in " + rel(theme), []


# ─── The wear family ─────────────────────────────────────────────────────────


def load_json(path):
    """JSON as the manifests and the upload record are read: NaN and Infinity (json.dump writes them by default) are
    refused, never passed on as numbers."""

    def refuse(name):
        raise ValueError("%s is not a JSON number" % name)

    with open(path, encoding="utf-8") as handle:
        try:
            return json.load(handle, parse_constant=refuse)
        except RecursionError:
            raise ValueError("nested too deeply to read") from None


def wear_manifests(where):
    """art/kit/wear/<group>/wear-<group>-manifest.json, one level deep (round1/ is two levels and never read)."""
    paths = sorted(glob.glob(os.path.join(where.art, "wear", "*", "wear-*-manifest.json")))
    if not paths:
        raise Problems(["no wear manifests under " + rel(os.path.join(where.art, "wear"))])
    manifests, problems = [], []
    for path in paths:
        try:
            manifest = load_json(path)
        except (OSError, ValueError) as error:
            problems.append("%s is not readable JSON (%s)" % (rel(path), error))
            continue
        if not isinstance(manifest, dict) or not isinstance(manifest.get("pieces"), list):
            problems.append("%s is not a manifest object with a pieces list" % rel(path))
            continue
        manifests.append((path, manifest))
    if problems:
        raise Problems(problems)
    return manifests


def family_fbx(path):
    """wear-hats-manifest.json -> wear-hats: the family FBX's name, which world/46 never files (decision 2)."""
    return os.path.basename(path)[:-len("-manifest.json")]


def map_group(group):
    for pattern, slot, prefix in KEY_MAP:
        match = pattern.match(group)
        if match:
            return slot, prefix + match.group(1)
    return None, None


def part_name(slot, group, mesh, piece_slot):
    """Decision 6: the template part a mesh becomes, from its name (group plus a suffix), or None."""
    if not mesh.startswith(group):
        return None
    suffix = mesh[len(group):]
    glow = suffix.endswith(GLOW_SUFFIX)
    base = suffix[:-len(GLOW_SUFFIX)] if glow else suffix
    name = None
    if slot == "Head":
        if base == "":
            name = HAT_PART
        elif base == "_" + SPIN_PART and not glow:
            name = SPIN_PART  # Theme.KitArt.Parts has no Spin glow
    elif slot == "Cape":
        row = ROW_SUFFIX.match(base)
        if base == "":
            name = CAPE_PART
        elif row and 1 <= int(row.group(1)) <= ROW_COUNT and row.group(1) == str(int(row.group(1))):
            name = ROW_PREFIX + row.group(1)
    elif base == "_" + piece_slot:
        name = piece_slot
    if name is None:
        return None
    return name + GLOW_SUFFIX if glow else name


def box_problem(box):
    if not isinstance(box, dict) or not is_vec3(box.get("size")) or not is_vec3(box.get("centre")):
        return "is not { size, centre }"
    if any(v <= 0 for v in box["size"]):
        return "has a size that is not positive"
    return None


def union(boxes):
    lo = [min(b["centre"][i] - b["size"][i] / 2 for b in boxes) for i in range(3)]
    hi = [max(b["centre"][i] + b["size"][i] / 2 for b in boxes) for i in range(3)]
    return [hi[i] - lo[i] for i in range(3)], [(hi[i] + lo[i]) / 2 for i in range(3)]


def cape_hinges(group, piece, boxes, by_name, tolerance, problems, gaps):
    """Decision 10: Row1..Row5 hinged on their own top faces, in the cape frame the boxes share."""
    hinged = piece.get("hinged")
    has_rows = any(name.startswith(ROW_PREFIX) for name in by_name)
    if hinged is None and not has_rows:
        return {}
    rows = hinged.get("rows") if isinstance(hinged, dict) else None
    if not isinstance(rows, list):
        problems.append("%s: no hinged.rows for its Row meshes" % group)
        return {}
    pivots = {}
    seen = set()
    for entry in rows:
        index = entry.get("row") if isinstance(entry, dict) else None
        if not isinstance(index, int) or isinstance(index, bool) or not 1 <= index <= ROW_COUNT or index in seen:
            problems.append("%s: hinged row %r is not one of Row1..Row%d once" % (group, index, ROW_COUNT))
            continue
        seen.add(index)
        name = ROW_PREFIX + str(index)
        mesh, glow, pivot = entry.get("mesh"), entry.get("glow"), entry.get("pivot")
        if by_name.get(name) != mesh:
            problems.append("%s: hinged row %d names %r, not its %s mesh %r" % (group, index, mesh, name,
                                                                              by_name.get(name)))
        want_glow = by_name.get(name + GLOW_SUFFIX)
        if glow != want_glow:
            problems.append("%s: hinged row %d glow %r, its meshes give %r" % (group, index, glow, want_glow))
        if not is_vec3(pivot):
            problems.append("%s: hinged row %d pivot %r is not a 3-vector" % (group, index, pivot))
            continue
        pivots[name] = tuple(float(v) for v in pivot)
        box = boxes.get(mesh) if isinstance(mesh, str) else None
        if box is None or box_problem(box):
            continue  # reported with the boxes
        top = box["centre"][1] + box["size"][1] / 2
        gap_top = abs(pivot[1] - top)
        gap_z = max(0.0, abs(pivot[2] - box["centre"][2]) - box["size"][2] / 2)
        gaps.append((max(gap_top, gap_z), mesh, group))
        if tolerance is not None and (gap_top > tolerance or gap_z > tolerance):
            problems.append("%s: %s pivot is %.4f from its top face and %.4f outside its Z extent (tolerance %s)"
                            % (group, mesh, gap_top, gap_z, lua_number(tolerance)))
    for index in range(1, ROW_COUNT + 1):
        name = ROW_PREFIX + str(index)
        if name not in pivots and name in by_name:
            problems.append("%s: %s has no hinged row" % (group, by_name[name]))
        if name not in by_name:
            problems.append("%s: no %s mesh (a cape hinges Row1..Row%d or none)" % (group, name, ROW_COUNT))
    return pivots


def hat_spin(group, piece, by_name, problems):
    """Decision 11: a Spin part turns about the manifest's spin row; (axis, pivot, seconds) or None."""
    spin = piece.get("spin")
    mesh = by_name.get(SPIN_PART)
    if spin is None and mesh is None:
        return None
    if mesh is None:
        problems.append("%s: a spin row but no %s_%s mesh" % (group, group, SPIN_PART))
        return None
    if not isinstance(spin, dict):
        problems.append("%s: %s has no spin row" % (group, mesh))
        return None
    axis, pivot, seconds, parts = spin.get("axis"), spin.get("pivot"), spin.get("secondsPerTurn"), spin.get("parts")
    bad = []
    if not is_vec3(axis) or abs(sum(float(v) * float(v) for v in axis) ** 0.5 - 1) > TOLERANCE:
        bad.append("axis %r is not a unit vector" % (axis,))
    if not is_vec3(pivot):
        bad.append("pivot %r is not a 3-vector" % (pivot,))
    if not is_number(seconds) or seconds <= 0:
        bad.append("secondsPerTurn %r is not a time" % (seconds,))
    if parts != [mesh]:
        bad.append("parts %r are not [%s]" % (parts, mesh))
    if bad:
        problems.append("%s spin row: %s" % (group, "; ".join(bad)))
        return None
    return tuple(float(v) for v in axis), tuple(float(v) for v in pivot), float(seconds)


def wear_rows(manifests, tolerance):
    """(templates sorted by key, hinge gaps, problems). A template is one live wear group: its Cosmetics id, slot,
    rarity colour, hidesHair, KitDigest, item hashes and one part per mesh (name, mesh, KitPart, KitOffset, size, its
    centre in the template frame, KitHinge, spin row, piece digest)."""
    problems = []
    gaps = []
    groups = {}
    where_listed = {}
    for path, manifest in manifests:
        family = os.path.basename(os.path.dirname(path))
        boxes = manifest.get("meshBoxes")
        if not isinstance(boxes, dict):
            problems.append("%s: no meshBoxes" % rel(path))
            boxes = {}
        listed = set()
        for piece in manifest.get("pieces", []):
            for mesh in piece.get("meshes", []):
                if not isinstance(mesh, str):
                    continue  # refused below with its group's meshes: not a Luau name
                listed.add(mesh)
                where_listed.setdefault(mesh, []).append("%s/%s" % (family, piece.get("group")))
            group = piece["group"]
            if is_retired(group):
                continue
            groups.setdefault(group, []).append((path, manifest, piece))
        for mesh in sorted(set(boxes) - listed):
            problems.append("%s: meshBoxes row %s is no piece's mesh" % (rel(path), mesh))
    for mesh in sorted(where_listed):
        if len(where_listed[mesh]) > 1:
            problems.append("mesh %s is listed %d times (%s)" % (mesh, len(where_listed[mesh]),
                                                                 ", ".join(where_listed[mesh])))
    templates = {}
    owner = {}
    for group in sorted(groups):
        entries = groups[group]
        pieces = [piece for _, _, piece in entries]
        path, manifest = entries[0][0], entries[0][1]
        boxes = manifest.get("meshBoxes") if isinstance(manifest.get("meshBoxes"), dict) else {}
        slot, cosmetic_id = map_group(group)
        if not slot:
            problems.append("%s: no key map row takes this group" % printable(group))
            continue
        if not LUAU_NAME.match(group):
            problems.append("%s: the group is not a Luau name (a letter or _, then letters, digits or _)"
                            % printable(group))
            continue
        if len(cosmetic_id) > ID_MAX_LENGTH:
            problems.append("%s: id %s is over %d characters (%d)" % (group, cosmetic_id, ID_MAX_LENGTH,
                                                                       len(cosmetic_id)))
        if cosmetic_id in owner:
            problems.append("%s: id %s is also %s's" % (group, cosmetic_id, owner[cosmetic_id]))
            continue
        owner[cosmetic_id] = group
        first = pieces[0]
        rarity = first.get("rarity")
        if rarity not in RARITY_COLOURS:
            problems.append("%s: rarity %r has no colour" % (group, rarity))
            continue
        if not isinstance(first.get("hidesHair"), bool):
            problems.append("%s: hidesHair %r is not a boolean" % (group, first.get("hidesHair")))
        voxel = first.get("voxel")
        if slot == "Head" and voxel is not None and voxel != cosmetic_id:
            problems.append("%s: voxel %s is not the id %s" % (group, voxel, cosmetic_id))
        if slot == "Cape" and voxel is not None and voxel != "CapeMesh_" + cosmetic_id[len("Cape_"):]:
            problems.append("%s: voxel %s is not CapeMesh_%s" % (group, voxel, cosmetic_id[len("Cape_"):]))
        # (piece, rig part, KitOffset, frame origin in the template) in part order
        ordered = []
        if slot in ("Head", "Cape"):
            if len(pieces) != 1:
                problems.append("%s: %d pieces, a hat or cape has one" % (group, len(pieces)))
                continue
            piece = pieces[0]
            if not near(piece.get("offset"), SEATS[slot]):
                problems.append("%s: offset %s is not the %s seat" % (group, piece.get("offset"), slot))
            ordered.append((piece, piece["part"], SEATS[slot], (0.0, 0.0, 0.0)))
        else:
            by_slot = {}
            for piece in pieces:
                if piece["slot"] in by_slot:
                    problems.append("%s: slot %s twice" % (group, piece["slot"]))
                by_slot[piece["slot"]] = piece
            missing = [s for s in OUTFIT_SLOTS if s not in by_slot]
            if missing:
                problems.append("%s: lacks %s" % (group, ", ".join(missing)))
                continue
            for outfit_slot in OUTFIT_SLOTS:
                piece = by_slot[outfit_slot]
                if piece["part"] not in REST:
                    problems.append("%s: part %s is not a rig part" % (group, piece["part"]))
                    continue
                if not near(piece.get("offset"), SEATS["Outfit"]):
                    problems.append("%s %s: offset %s is not (0, 0, 0)" % (group, outfit_slot, piece.get("offset")))
                    continue
                ordered.append((piece, piece["part"], piece["offset"], REST[piece["part"]]))
        parts = []
        by_name = {}
        digests = {}
        for piece, rig_part, kit_offset, origin in ordered:
            digest = piece.get("digest")
            if not isinstance(digest, str) or not SHA1_HEX.match(digest):
                problems.append("%s %s: digest %r is not a sha1" % (group, piece.get("slot"), digest))
            digests[piece.get("slot")] = digest
            meshes = piece.get("meshes")
            if not isinstance(meshes, list) or not meshes:
                problems.append("%s %s: no meshes" % (group, piece.get("slot")))
                continue
            piece_boxes = []
            for mesh in meshes:
                if not isinstance(mesh, str) or not LUAU_NAME.match(mesh):
                    problems.append("%s: mesh %r is not a Luau name (Import 3D, 46 and 48 match it by name)"
                                    % (group, mesh))
                    continue
                box = boxes.get(mesh)
                fault = "has no meshBoxes row" if box is None else box_problem(box)
                if fault:
                    problems.append("%s: mesh %s %s" % (rel(path), mesh, fault))
                    continue
                piece_boxes.append(box)
                name = part_name(slot, group, mesh, piece.get("slot"))
                if name is None:
                    problems.append("%s: mesh %s is not %s plus a %s part suffix (decision 6)" % (group, mesh, group,
                                                                                                    slot))
                    continue
                if name in by_name:
                    problems.append("%s: meshes %s and %s both give part %s" % (group, by_name[name], mesh, name))
                    continue
                by_name[name] = mesh
                parts.append({
                    "name": name,
                    "mesh": mesh,
                    "kit_part": rig_part,
                    "kit_offset": tuple(kit_offset),
                    "size": tuple(box["size"]),
                    "at": add(origin, box["centre"]),
                    "glow": name.endswith(GLOW_SUFFIX),
                    "hinge": None,
                    "spin": None,
                    "digest": digest,
                })
            if not (is_vec3(piece.get("size")) and is_vec3(piece.get("centre"))):
                problems.append("%s %s: piece box size %r centre %r is not two 3-vectors of finite numbers, so its "
                                "mesh boxes' union is unchecked" % (group, piece.get("slot"), piece.get("size"),
                                                                    piece.get("centre")))
            elif len(piece_boxes) == len(meshes):
                size, centre = union(piece_boxes)
                if not (near(size, piece["size"]) and near(centre, piece["centre"])):
                    problems.append("%s %s: mesh boxes' union size %s centre %s is not the piece box size %s centre %s"
                                    % (group, piece.get("slot"), lua_vec(size), lua_vec(centre),
                                       lua_vec(piece["size"]), lua_vec(piece["centre"])))
        if slot == "Cape":
            pivots = cape_hinges(group, pieces[0], boxes, by_name, tolerance, problems, gaps)
            for part in parts:
                part["hinge"] = pivots.get(part["name"])
        elif slot == "Head":
            spin = hat_spin(group, pieces[0], by_name, problems)
            for part in parts:
                if part["name"] == SPIN_PART:
                    part["spin"] = spin
        if slot == "Outfit":
            model_digest = hashlib.sha1("|".join("%s:%s" % (s, digests.get(s)) for s in OUTFIT_SLOTS)
                                        .encode("utf-8")).hexdigest()
        else:
            model_digest = digests.get(first.get("slot"))
        item = manifest.get("items", {}).get(group) if isinstance(manifest.get("items"), dict) else None
        item = item if isinstance(item, dict) else {}
        piece_meshes = sorted(str(m) for piece in pieces for m in (piece.get("meshes") or []))
        item_meshes = item.get("meshes")
        if not isinstance(item_meshes, list) or sorted(str(m) for m in item_meshes) != piece_meshes:
            problems.append("%s: items[%s].meshes is not its pieces' meshes (the item FBX holds items[].meshes)"
                            % (group, group))
        templates[cosmetic_id] = {
            "key": cosmetic_id,
            "group": group,
            "slot": slot,
            "colour": RARITY_COLOURS[rarity],
            "hides": first.get("hidesHair") is True,
            "digest": model_digest,
            "parts": parts,
            "pixel_sha1": item.get("pixelSha1"),
            "png_sha1": item.get("pngSha1"),
        }
    return [templates[k] for k in sorted(templates)], gaps, problems


def part_count(templates):
    return sum(1 + len(t["parts"]) for t in templates)


def mesh_count(templates):
    return sum(len(t["parts"]) for t in templates)


def hinge_summary(gaps, tolerance):
    if not gaps:
        return "hinge faces: no cape rows"
    worst = max(gap for gap, _, _ in gaps)
    at = sorted(mesh for gap, mesh, _ in gaps if gap >= worst - 1e-6)
    shown = ", ".join(at[:3]) + (", +%d more" % (len(at) - 3) if len(at) > 3 else "")
    capes = len(set(group for _, _, group in gaps))
    return "hinge faces: %d capes, %d rows, worst gap %.4f at %d row%s (%s), tolerance %s" % (
        capes, len(gaps), worst, len(at), "" if len(at) == 1 else "s", shown,
        lua_number(tolerance) if tolerance is not None else "unread")


def uploaded_ids(where, templates):
    """(id by group for every entry that passes, problems, whether the file exists). Only top-level entries whose key is
    a manifest group are read (decision 3); "retired", "note" and IconAtlasV6 are never ids here."""
    path = where.uploaded()
    if not os.path.exists(path):
        return {}, ["%s is missing (decision 3's upload record; the uploads are step C2)" % rel(path)], False
    try:
        record = load_json(path)
    except (OSError, ValueError) as error:
        return {}, ["%s is not readable JSON (%s)" % (rel(path), error)], True
    if not isinstance(record, dict):
        return {}, ["%s is not a JSON object" % rel(path)], True
    # Every group that names an integer id, whatever else is wrong with its entry: a shared id is refused for each
    # group that uses it, so it never hides behind another fault of the other entry.
    users = {}
    for template in templates:
        entry = record.get(template["group"])
        if isinstance(entry, dict) and isinstance(entry.get("id"), int) and not isinstance(entry.get("id"), bool):
            users.setdefault(entry["id"], []).append(template["group"])
    ids, problems = {}, []
    for template in templates:
        group = template["group"]
        entry = record.get(group)
        if not isinstance(entry, dict):
            problems.append("%s: %s has no top-level entry" % (rel(path), group))
            continue
        bad = []
        item_id = entry.get("id")
        if not isinstance(item_id, int) or isinstance(item_id, bool) or not 0 < item_id <= ASSET_ID_MAX:
            bad.append("id %r is not a positive integer up to 2^53" % (item_id,))
        elif len(users[item_id]) > 1:
            bad.append("id %d is also %s's" % (item_id, ", ".join(g for g in users[item_id] if g != group)))
        for field, want, label in (("sha1", template["pixel_sha1"], "pixelSha1"),
                                   ("fileSha1", template["png_sha1"], "pngSha1")):
            if not isinstance(want, str) or not SHA1_HEX.match(want):
                bad.append("the manifest's items[%s].%s %r is not a sha1" % (group, label, want))
            elif entry.get(field) != want:
                bad.append("%s %r is not the manifest's items[%s].%s %r" % (field, entry.get(field), group, label,
                                                                             want))
        if bad:
            problems.append("%s: %s %s" % (rel(path), group, "; ".join(bad)))
            continue
        ids[group] = item_id
    return ids, problems, True


def part_row(part):
    """46a's row: name, KitPart, KitOffset, size, centre, KitMesh, KitHinge or false, spin { axis, pivot, s } or
    false."""
    hinge = lua_vec(part["hinge"]) if part["hinge"] else "false"
    if part["spin"]:
        axis, pivot, seconds = part["spin"]
        spin = "{ %s, %s, %s }" % (lua_vec(axis), lua_vec(pivot), lua_number(seconds))
    else:
        spin = "false"
    return "{ %s, %s, %s, %s, %s, %s, %s, %s }" % (
        lua_string(part["name"]), lua_string(part["kit_part"]), lua_vec(part["kit_offset"]), lua_vec(part["size"]),
        lua_vec(part["at"]), lua_string(part["mesh"]), hinge, spin)


def render_standins(paths, templates):
    parts = part_count(templates)
    lines = [
        "-- 46a_wear_standins.luau: GENERATED by tools/kit/make_filing.py from <manifests>: do not edit by hand.",
        "-- <manifests>:",
    ]
    lines += [manifest_line(p) for p in paths]
    lines += comment(
        "VoxelWars Release 2 kit art, stand-ins v2 (Slice 10: roblox-architect-wardrobe-s10.md decisions 5-7 and its "
        "Template frames). execute_luau, Edit. One stand-in per live wear group under "
        "ServerStorage.KitArt.Wearables.<Id>, in the template shape world/46 gives the real art: a Model whose "
        "PrimaryPart is an invisible Handle (a 0.2-stud cube) and one rarity-coloured box per manifest mesh (its "
        "meshBoxes row), at the box centre with 41's half turn. Part names (decision 6): Shell, Shell_Glow, Spin "
        "(hat); Collar, Collar_Glow, Row1..Row5, RowN_Glow (cape); Torso, ArmL, ArmR, LegL, LegR (outfit). A *_Glow "
        "box is Neon, the rest SmoothPlastic. Every part is Anchored, CanCollide/CanQuery/CanTouch off, Massless and "
        "CastShadow off, and carries KitPart, KitOffset and KitMesh; a cape's RowN carries KitHinge (its hinged row's "
        "pivot, cape frame) and a hat's Spin carries KitSpinAxis, KitSpinPivot and KitSpinSeconds (the manifest's spin "
        "row). The Model carries KitKey, KitFamily, KitSlot, KitHidesHair and KitStandIn = true; no TextureID and no "
        "KitDigest (real art only). Idempotent: it rebuilds every template that has KitStandIn, never touches one "
        "without it (real art), and removes stand-ins whose key left the manifests. Writes only ServerStorage; "
        "Services.KitArt copies the folder to ReplicatedStorage.Assets at run time.")
    lines += [
        "-- Expected on a fresh place: made %d refreshed 0 real 0 orphans 0 templates %d parts %d."
        % (len(templates), len(templates), parts),
        "-- Expected over earlier stand-ins: made 0 refreshed %d real 0 orphans 0 templates %d parts %d."
        % (len(templates), len(templates), parts),
        PLACE_GUARD,
        'local RunService = game:GetService("RunService")',
        'assert(RunService:IsStudio() and not RunService:IsRunning(), "46a runs in Studio, in Edit mode")',
        'local ServerStorage = game:GetService("ServerStorage")',
        "",
        "local SOURCE_FOLDER = %s -- Theme.KitArt.SourceFolder" % lua_string(SOURCE_FOLDER),
        "local FAMILY = %s -- the Wearables family row's Source" % lua_string(WEAR_FAMILY),
        "local HANDLE_NAME = %s -- Theme.KitArt.HandleName" % lua_string(HANDLE_NAME),
        "local HANDLE_SIZE = %s -- Theme.KitArt.HandleSize" % lua_number(HANDLE_SIZE),
        "local ATTACH_OFFSET = \"AttachOffset\" -- CosmeticService.attachModel reads it on a hat's Handle",
        "local SEAT_HEAD = Vector3.new(%s) -- Theme.KitArt.Seats.Head" % lua_args(SEATS["Head"]),
        "local CAPE_JOINT_C1 = CFrame.new(%s) -- Meta.Cosmetics.CapeJointC1" % lua_args(CAPE_JOINT_C1),
        "local HALF_TURN = CFrame.Angles(0, math.pi, 0) -- 41's half turn: world/46 files every mesh the same way",
        "local GLOW_SUFFIX = %s -- Theme.KitArt.Parts.GlowSuffix" % lua_string(GLOW_SUFFIX),
        "-- Theme.KitArt.Attributes",
        "local ATTR = {",
    ]
    for key in sorted(ATTRIBUTES):
        lines.append("\t%s = %s," % (key, lua_string(ATTRIBUTES[key])))
    lines += ["}"] + comment(
        "id, KitSlot, rarity colour, KitHidesHair, then each part: name, KitPart, KitOffset, size, its centre in the "
        "template frame (the seat for a hat or cape, the Torso's rest centre for an outfit), KitMesh, KitHinge or "
        "false, and the spin row { KitSpinAxis, KitSpinPivot, KitSpinSeconds } or false.")
    lines += ["local TEMPLATES = {"]
    for template in templates:
        lines.append("\t{ %s, %s, %s, %s, {" % (lua_string(template["key"]), lua_string(template["slot"]),
                                              lua_string(template["colour"]), lua_bool(template["hides"])))
        for part in template["parts"]:
            lines.append("\t\t%s," % part_row(part))
        lines.append("\t} },")
    lines += [
        "}",
        "",
        "local function folderUnder(parent: Instance, name: string): Instance",
        "\tlocal existing = parent:FindFirstChild(name)",
        "\tif existing then",
        "\t\treturn existing",
        "\tend",
        '\tlocal folder = Instance.new("Folder")',
        "\tfolder.Name = name",
        "\tfolder.Parent = parent",
        "\treturn folder",
        "end",
        "",
        "local function box(",
        "\tname: string,",
        "\tsize: Vector3,",
        "\tcframe: CFrame,",
        "\tcolour: Color3,",
        "\tmaterial: Enum.Material,",
        "\tparent: Instance",
        "): Part",
        '\tlocal part = Instance.new("Part")',
        "\tpart.Name = name",
        "\tpart.Size = size",
        "\tpart.CFrame = cframe",
        "\tpart.Color = colour",
        "\tpart.Material = material",
        "\tpart.TopSurface = Enum.SurfaceType.Smooth",
        "\tpart.BottomSurface = Enum.SurfaceType.Smooth",
        "\tpart.Transparency = 0",
        "\tpart.Anchored = true",
        "\tpart.CanCollide = false",
        "\tpart.CanQuery = false",
        "\tpart.CanTouch = false",
        "\tpart.Massless = true",
        "\tpart.CastShadow = false",
        "\tpart.Parent = parent",
        "\treturn part",
        "end",
        "",
        "local function vec(values: { number }): Vector3",
        "\treturn Vector3.new(values[1], values[2], values[3])",
        "end",
        "",
        "local function build(row: { any }): Model",
        "\tlocal id, slot, colour, hidesHair, pieces = row[1], row[2], Color3.fromHex(row[3]), row[4], row[5]",
        '\tlocal model = Instance.new("Model")',
        "\tmodel.Name = id",
        "\tlocal handle =",
        "\t\tbox(HANDLE_NAME, Vector3.one * HANDLE_SIZE, CFrame.new(), colour, Enum.Material.SmoothPlastic, model)",
        "\thandle.Transparency = 1",
        '\tif slot == "Head" then',
        "\t\thandle:SetAttribute(ATTACH_OFFSET, CFrame.new(SEAT_HEAD))",
        '\telseif slot == "Cape" then',
        "\t\thandle.CFrame = CAPE_JOINT_C1:Inverse()",
        "\t\thandle.PivotOffset = CAPE_JOINT_C1",
        "\tend",
        "\tfor _, piece in pieces do",
        "\t\tlocal glow = string.sub(piece[1], -#GLOW_SUFFIX) == GLOW_SUFFIX",
        "\t\tlocal material = if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic",
        "\t\tlocal part = box(piece[1], vec(piece[4]), CFrame.new(vec(piece[5])) * HALF_TURN, colour, material, model)",
        "\t\tpart:SetAttribute(ATTR.Part, piece[2])",
        "\t\tpart:SetAttribute(ATTR.Offset, vec(piece[3]))",
        "\t\tpart:SetAttribute(ATTR.Mesh, piece[6])",
        "\t\tif piece[7] then",
        "\t\t\tpart:SetAttribute(ATTR.Hinge, vec(piece[7]))",
        "\t\tend",
        "\t\tlocal spin = piece[8]",
        "\t\tif spin then",
        "\t\t\tpart:SetAttribute(ATTR.SpinAxis, vec(spin[1]))",
        "\t\t\tpart:SetAttribute(ATTR.SpinPivot, vec(spin[2]))",
        "\t\t\tpart:SetAttribute(ATTR.SpinSeconds, spin[3])",
        "\t\tend",
        "\tend",
        "\tmodel.PrimaryPart = handle",
        "\tmodel:SetAttribute(ATTR.Key, id)",
        "\tmodel:SetAttribute(ATTR.Family, FAMILY)",
        "\tmodel:SetAttribute(ATTR.Slot, slot)",
        "\tmodel:SetAttribute(ATTR.HidesHair, hidesHair)",
        "\tmodel:SetAttribute(ATTR.StandIn, true)",
        "\treturn model",
        "end",
        "",
        "local source = folderUnder(ServerStorage, SOURCE_FOLDER)",
        "local wearables = folderUnder(source, FAMILY)",
        "local wanted: { [string]: boolean } = {}",
        "local made, refreshed, real, orphans = 0, 0, 0, 0",
        "for _, row in TEMPLATES do",
        "\tlocal id = row[1]",
        "\twanted[id] = true",
        "\tlocal existing = wearables:FindFirstChild(id)",
        "\tif existing and existing:GetAttribute(ATTR.StandIn) ~= true then",
        "\t\treal += 1",
        "\t\tcontinue",
        "\tend",
        "\tif existing then",
        "\t\texisting:Destroy()",
        "\t\trefreshed += 1",
        "\telse",
        "\t\tmade += 1",
        "\tend",
        "\tbuild(row).Parent = wearables",
        "end",
        "for _, template in wearables:GetChildren() do",
        "\tif not wanted[template.Name] and template:GetAttribute(ATTR.StandIn) == true then",
        "\t\ttemplate:Destroy()",
        "\t\torphans += 1",
        "\tend",
        "end",
        "local parts = 0",
        "for _, inst in wearables:GetDescendants() do",
        '\tif inst:IsA("BasePart") then',
        "\t\tparts += 1",
        "\tend",
        "end",
        "return string.format(",
        '\t"made %d refreshed %d real %d orphans %d templates %d parts %d",',
        "\tmade,",
        "\trefreshed,",
        "\treal,",
        "\torphans,",
        "\t#wearables:GetChildren(),",
        "\tparts",
        ")",
        "",
    ]
    return "\n".join(lines)


def mesh_row(template, part):
    """46's MESHES row (the spec's contract): { mesh, key, part, group, size, centre, glow, kitPart, kitOffset, hinge?,
    spin?, digest }."""
    fields = [
        "mesh = %s" % lua_string(part["mesh"]),
        "key = %s" % lua_string(template["key"]),
        "part = %s" % lua_string(part["name"]),
        "group = %s" % lua_string(template["group"]),
        "size = %s" % lua_vec(part["size"]),
        "centre = %s" % lua_vec(part["at"]),
        "glow = %s" % lua_bool(part["glow"]),
        "kitPart = %s" % lua_string(part["kit_part"]),
        "kitOffset = %s" % lua_vec(part["kit_offset"]),
    ]
    if part["hinge"]:
        fields.append("hinge = %s" % lua_vec(part["hinge"]))
    if part["spin"]:
        axis, pivot, seconds = part["spin"]
        fields.append("spin = { axis = %s, pivot = %s, seconds = %s }" % (lua_vec(axis), lua_vec(pivot),
                                                                          lua_number(seconds)))
    fields.append("digest = %s" % lua_string(part["digest"]))
    return "{ " + ", ".join(fields) + " }"


def render_file(paths, templates, ids, preview):
    """world/46_file_wear.luau (the spec's contract, Tools and chunks). preview: every ITEM_IDS entry 0."""
    groups = sorted(t["group"] for t in templates)
    lines = [
        "-- 46_file_wear.luau: GENERATED by tools/kit/make_filing.py --family wear --file%s from <manifests> and"
        % (" --preview" if preview else ""),
        "-- art/kit/wear/%s: do not edit by hand." % UPLOADED_WEAR,
        "-- <manifests>:",
    ]
    lines += [manifest_line(p) for p in paths]
    if preview:
        lines += comment(
            "PREVIEW: every ITEM_IDS entry is 0 (no upload is recorded yet), so this chunk errors \"46: preview "
            "only\" before it touches anything. It is for review; make_filing --file writes the real one after the "
            "uploads.")
    lines += comment(
        "VoxelWars Release 2 kit art, Slice 10 (roblox-architect-wardrobe-s10.md decisions 2, 3, 5-8 and its Template "
        "frames). execute_luau, Edit, after File > Import 3D of art/kit/wear/<family>/items/<group>.fbx only (never "
        "wear-<family>.fbx): Import Queue, Studio Default: Stud, factor 1, Merge Meshes off, No Rig, Front/Top.")
    lines += comment(
        "Over 44,000 bytes it goes by the 49 route: parts into a temporary ModuleScript, each part and the whole "
        "checked by djb2, the module required once and removed after (its last line returns the report).")
    lines += comment(
        "Finds each imported MeshPart (decision 8) by its exact mesh name, else a Model holding exactly one MeshPart "
        "by the Model's name, else the longest mesh name its name starts with followed by a character that is not a "
        "letter, digit or \"_\", in Workspace, ReplicatedStorage, ServerStorage (never KitArt), ReplicatedFirst, "
        "StarterPack, Lighting and ServerScriptService. Meshes inside a family FBX import (any ancestor named "
        "wear-<family>, or an import container holding more than one group's meshes) are never filed. A key whose "
        "every mesh is found exactly once is filed as a fresh Model "
        "under ServerStorage.KitArt.Wearables.<Id> and its stand-in (or older real Model) is destroyed: an invisible "
        "Handle and one MeshPart per mesh named by decision 6, at its box centre with 41's half turn, Size = its box, "
        "TextureID = its item image, SmoothPlastic (Neon for *_Glow), Color white, the template flags, the Kit "
        "attributes, and no SurfaceAppearance, Attachment or joint from the import; a child of an imported MeshPart "
        "that holds a BasePart or a script goes back to its import instead (a script is never destroyed). A mesh "
        "found twice is a duplicate and its key keeps what it has. A real template with no new import is refreshed "
        "in place by KitMesh (idempotent). Then the import containers left with no BasePart and no script are "
        "removed, and so is every container outside KitArt whose BaseParts are all MeshParts named after a manifest "
        "mesh (leftovers); one that holds any other BasePart or a script, an import container the filing could not "
        "remove, and a script holder the filing moved home are kept and listed. After a clean-up, re-import each "
        "duplicated key's item FBX and run this again.")
    lines += comment(
        "Returns \"filed <n>, refreshed <n>, missing <n> (<keys>), duplicates <n> (<mesh names>), stand-ins left "
        "<n>, containers removed <n>, leftovers removed <n>, leftovers kept <n> (<paths>), warnings: <list or "
        "none>\". Expected after the 4-file pilot (C5): filed 4, refreshed 0, missing %d (...), duplicates 0, "
        "stand-ins left %d; after the other %d (D5): filed %d, refreshed 4, missing 0, duplicates 0, stand-ins left "
        "0, leftovers kept 0." % ((len(templates) - 4,) * 4))
    lines += [
        FILE_PLACE_GUARD,
        'local RunService = game:GetService("RunService")',
        'assert(RunService:IsStudio() and not RunService:IsRunning(), "46 runs in Studio, in Edit mode")',
        "",
        "-- art/kit/wear/%s: each group's item image id (decision 3). 0 = not uploaded: it refuses." % UPLOADED_WEAR,
        "local ITEM_IDS = {",
    ]
    for group in groups:
        lines.append("\t%s = %d," % (group, 0 if preview else ids[group]))
    lines += [
        "}",
        "local unset = 0",
        "for _, id in ITEM_IDS do",
        "\tif id == 0 then",
        "\t\tunset += 1",
        "\tend",
        "end",
        "if unset > 0 then",
        '\terror(string.format("46: preview only; %d item ids are 0 (art/kit/wear/' + UPLOADED_WEAR + ')", unset))',
        "end",
        "",
        'local ServerStorage = game:GetService("ServerStorage")',
        "",
        "local SOURCE_FOLDER = %s -- Theme.KitArt.SourceFolder" % lua_string(SOURCE_FOLDER),
        "local FAMILY = %s -- the Wearables family row's Source" % lua_string(WEAR_FAMILY),
        "local HANDLE_NAME = %s -- Theme.KitArt.HandleName" % lua_string(HANDLE_NAME),
        "local HANDLE_SIZE = %s -- Theme.KitArt.HandleSize" % lua_number(HANDLE_SIZE),
        "local ATTACH_OFFSET = \"AttachOffset\" -- CosmeticService.attachModel reads it on a hat's Handle",
        "local SEAT_HEAD = Vector3.new(%s) -- Theme.KitArt.Seats.Head" % lua_args(SEATS["Head"]),
        "local CAPE_JOINT_C1 = CFrame.new(%s) -- Meta.Cosmetics.CapeJointC1" % lua_args(CAPE_JOINT_C1),
        "local HALF_TURN = CFrame.Angles(0, math.pi, 0) -- 41's half turn (42_file_gear.luau:100): imports face +Z",
        "local AXIS_WARN = 0.05 -- 42's axis-ratio warning",
        "local LISTED_MAX = 20 -- warnings shown in the return line",
        "local SEARCH = {",
        '\t"Workspace",',
        '\t"ReplicatedStorage",',
        '\t"ServerStorage",',
        '\t"ReplicatedFirst",',
        '\t"StarterPack",',
        '\t"Lighting",',
        '\t"ServerScriptService",',
        "}",
        "-- The family FBX (decision 2: never imported, its UVs are on the sheets): nothing under these is filed.",
        "local FAMILY_FBX = {",
    ]
    for name in sorted(family_fbx(p) for p in paths):
        lines.append("\t[%s] = true," % lua_string(name))
    lines += [
        "}",
        "-- Theme.KitArt.Attributes",
        "local ATTR = {",
    ]
    for key in sorted(ATTRIBUTES):
        lines.append("\t%s = %s," % (key, lua_string(ATTRIBUTES[key])))
    lines += [
        "}",
        "-- Each key's template: KitSlot, KitHidesHair, KitDigest (decision 7) and its group (its ITEM_IDS row).",
        "local TEMPLATES = {",
    ]
    for template in templates:
        lines.append("\t{ key = %s, slot = %s, group = %s, hidesHair = %s, digest = %s }," % (
            lua_string(template["key"]), lua_string(template["slot"]), lua_string(template["group"]),
            lua_bool(template["hides"]), lua_string(template["digest"])))
    lines += ["}"] + comment(
        "One row per mesh: its template part (decision 6), Size and centre in the template frame (the seat for a hat "
        "or cape, the Torso's rest centre for an outfit: the rig part's rest centre plus the box centre), KitPart, "
        "KitOffset, KitHinge (cape rows), the spin row (KitSpinAxis, KitSpinPivot, KitSpinSeconds) and the piece "
        "digest (an outfit part's own KitDigest).")
    lines += ["local MESHES = {"]
    for template in templates:
        for part in template["parts"]:
            lines.append("\t%s," % mesh_row(template, part))
    lines += [
        "}",
        "",
        "local function vec(values: { number }): Vector3",
        "\treturn Vector3.new(values[1], values[2], values[3])",
        "end",
        "",
        "local function folderUnder(parent: Instance, name: string): Instance",
        "\tlocal existing = parent:FindFirstChild(name)",
        "\tif existing then",
        "\t\treturn existing",
        "\tend",
        '\tlocal folder = Instance.new("Folder")',
        "\tfolder.Name = name",
        "\tfolder.Parent = parent",
        "\treturn folder",
        "end",
        "",
        "local source = folderUnder(ServerStorage, SOURCE_FOLDER)",
        "local wearables = folderUnder(source, FAMILY)",
        "",
        "local byMesh: { [string]: any } = {}",
        "local rowsByKey: { [string]: { any } } = {}",
        "local longestFirst: { string } = {}",
        "for _, row in MESHES do",
        "\tbyMesh[row.mesh] = row",
        "\ttable.insert(longestFirst, row.mesh)",
        "\tlocal rows = rowsByKey[row.key]",
        "\tif not rows then",
        "\t\trows = {}",
        "\t\trowsByKey[row.key] = rows",
        "\tend",
        "\ttable.insert(rows, row)",
        "end",
        "table.sort(longestFirst, function(a: string, b: string): boolean",
        "\treturn #a > #b",
        "end)",
        "",
        "-- Decision 8: the exact mesh name; else a Model holding exactly one MeshPart, by the Model's name; else",
        "-- the longest mesh name the part's name starts with, then a character that is not a letter, digit or \"_\".",
        "local function meshOf(part: Instance): string?",
        "\tif byMesh[part.Name] then",
        "\t\treturn part.Name",
        "\tend",
        "\tlocal parent = part.Parent",
        '\tif parent and parent:IsA("Model") and byMesh[parent.Name] then',
        "\t\tlocal meshParts = 0",
        "\t\tfor _, child in parent:GetChildren() do",
        '\t\t\tif child:IsA("MeshPart") then',
        "\t\t\t\tmeshParts += 1",
        "\t\t\tend",
        "\t\tend",
        "\t\tif meshParts == 1 then",
        "\t\t\treturn parent.Name",
        "\t\tend",
        "\tend",
        "\tfor _, mesh in longestFirst do",
        "\t\tif",
        "\t\t\tstring.sub(part.Name, 1, #mesh) == mesh",
        '\t\t\tand string.match(string.sub(part.Name, #mesh + 1, #mesh + 1), "^[^%w_]$")',
        "\t\tthen",
        "\t\t\treturn mesh",
        "\t\tend",
        "\tend",
        "\treturn nil",
        "end",
        "",
        "-- The outermost Model holding inst below its service (Workspace is a Model too, so it stops there), or nil.",
        "local function outerModel(inst: Instance): Instance?",
        "\tlocal top: Instance? = nil",
        "\tlocal parent = inst.Parent",
        '\twhile parent and parent:IsA("Model") and not parent:IsA("WorldRoot") and parent.Parent ~= game do',
        "\t\ttop = parent",
        "\t\tparent = parent.Parent",
        "\tend",
        "\treturn top",
        "end",
        "",
        "local function hasBasePart(container: Instance): boolean",
        '\tif container:IsA("BasePart") then',
        "\t\treturn true",
        "\tend",
        "\tfor _, inst in container:GetDescendants() do",
        '\t\tif inst:IsA("BasePart") then',
        "\t\t\treturn true",
        "\t\tend",
        "\tend",
        "\treturn false",
        "end",
        "",
        "-- Every MeshPart outside KitArt in the search roots that names a manifest mesh.",
        "local function scan(visit: (Instance, string) -> ())",
        "\tfor _, serviceName in SEARCH do",
        "\t\tlocal ok, service = pcall(game.GetService, game, serviceName)",
        "\t\tif ok and service then",
        "\t\t\tfor _, inst in service:GetDescendants() do",
        '\t\t\t\tif inst:IsA("MeshPart") and not inst:IsDescendantOf(source) then',
        "\t\t\t\t\tlocal mesh = meshOf(inst)",
        "\t\t\t\t\tif mesh then",
        "\t\t\t\t\t\tvisit(inst, mesh)",
        "\t\t\t\t\tend",
        "\t\t\t\tend",
        "\t\t\tend",
        "\t\tend",
        "\tend",
        "end",
        "",
        "local warnings: { string } = {}",
        "local found: { [string]: { Instance } } = {}",
        "local familyImports: { [Instance]: number } = {}",
        "-- A family FBX import (decision 2): any ancestor below its service is named wear-<family>, or its import",
        "-- container holds meshes of more than one group (an item FBX holds one group's meshes only).",
        "local function familyAncestor(inst: Instance): Instance?",
        "\tlocal parent = inst.Parent",
        "\twhile parent and parent.Parent ~= game do",
        "\t\tif FAMILY_FBX[parent.Name] then",
        "\t\t\treturn parent",
        "\t\tend",
        "\t\tparent = parent.Parent",
        "\tend",
        "\treturn nil",
        "end",
        "local candidates: { { part: Instance, mesh: string, top: Instance? } } = {}",
        "local groupCount: { [Instance]: number } = {}",
        "local groupsIn: { [Instance]: { [string]: boolean } } = {}",
        "scan(function(part: Instance, mesh: string)",
        "\tlocal top = outerModel(part)",
        "\ttable.insert(candidates, { part = part, mesh = mesh, top = top })",
        "\tif top then",
        "\t\tlocal set = groupsIn[top] or {}",
        "\t\tgroupsIn[top] = set",
        "\t\tif not set[byMesh[mesh].group] then",
        "\t\t\tset[byMesh[mesh].group] = true",
        "\t\t\tgroupCount[top] = (groupCount[top] or 0) + 1",
        "\t\tend",
        "\tend",
        "end)",
        "for _, candidate in candidates do",
        "\tlocal family = familyAncestor(candidate.part)",
        "\tif not family and candidate.top and groupCount[candidate.top] > 1 then",
        "\t\tfamily = candidate.top",
        "\tend",
        "\tif family then",
        "\t\tfamilyImports[family] = (familyImports[family] or 0) + 1",
        "\telse",
        "\t\tlocal list = found[candidate.mesh] or {}",
        "\t\tfound[candidate.mesh] = list",
        "\t\ttable.insert(list, candidate.part)",
        "\tend",
        "end",
        "for container, count in familyImports do",
        "\ttable.insert(",
        "\t\twarnings,",
        "\t\tstring.format(",
        '\t\t\t"%s is a family FBX import (%d meshes): never filed, cleaned up as a leftover",',
        "\t\t\tcontainer:GetFullName(),",
        "\t\t\tcount",
        "\t\t)",
        "\t)",
        "end",
        "",
        "local function handleProps(handle: BasePart, template: any)",
        "\thandle.Name = HANDLE_NAME",
        "\thandle.Size = Vector3.one * HANDLE_SIZE",
        '\thandle.CFrame = if template.slot == "Cape" then CAPE_JOINT_C1:Inverse() else CFrame.new()',
        '\thandle.PivotOffset = if template.slot == "Cape" then CAPE_JOINT_C1 else CFrame.new()',
        "\thandle.Material = Enum.Material.SmoothPlastic",
        "\thandle.Transparency = 1",
        "\thandle.Anchored = true",
        "\thandle.CanCollide = false",
        "\thandle.CanQuery = false",
        "\thandle.CanTouch = false",
        "\thandle.Massless = true",
        "\thandle.CastShadow = false",
        '\thandle:SetAttribute(ATTACH_OFFSET, if template.slot == "Head" then CFrame.new(SEAT_HEAD) else nil)',
        "end",
        "",
        "-- A rotation other than identity or a half turn about Y came from the importer (41's warning).",
        "local function oddRotation(cframe: CFrame): boolean",
        "\tlocal _, _, _, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cframe:GetComponents()",
        "\tlocal off = math.abs(math.abs(r00) - 1) + math.abs(r11 - 1) + math.abs(r22 - r00)",
        "\t\t+ math.abs(r01) + math.abs(r02) + math.abs(r10) + math.abs(r12) + math.abs(r20) + math.abs(r21)",
        "\treturn off > 1e-3",
        "end",
        "",
        "-- One template part from its row: geometry, flags, texture and the Kit attributes (Template frames).",
        "local function apply(part: BasePart, row: any, template: any, fresh: boolean)",
        "\tlocal want = vec(row.size)",
        "\tif fresh then",
        "\t\tlocal had = part.Size",
        "\t\tif had.Y > 0 and want.Y > 0 then",
        "\t\t\tlocal rx = (had.X / had.Y) / (want.X / want.Y)",
        "\t\t\tlocal rz = (had.Z / had.Y) / (want.Z / want.Y)",
        "\t\t\tif math.abs(rx - 1) > AXIS_WARN or math.abs(rz - 1) > AXIS_WARN then",
        '\t\t\t\ttable.insert(warnings, row.mesh .. ": mesh axes look swapped, imported Size " .. tostring(had))',
        "\t\t\tend",
        "\t\tend",
        "\t\tif oddRotation(part.CFrame) then",
        '\t\t\ttable.insert(warnings, row.mesh .. ": imported with a rotation; check the pilot stills")',
        "\t\tend",
        "\tend",
        "\tpart.Name = row.part",
        "\tpart.Anchored = true",
        "\tpart.Size = want",
        "\tpart.CFrame = CFrame.new(vec(row.centre)) * HALF_TURN",
        "\tpart.PivotOffset = CFrame.new()",
        "\tpart.CanCollide = false",
        "\tpart.CanQuery = false",
        "\tpart.CanTouch = false",
        "\tpart.Massless = true",
        "\tpart.CastShadow = false",
        "\tpart.Transparency = 0",
        "\tpart.Material = if row.glow then Enum.Material.Neon else Enum.Material.SmoothPlastic",
        '\tpart.MaterialVariant = ""',
        "\tpart.Color = Color3.new(1, 1, 1)",
        '\tif part:IsA("MeshPart") then',
        '\t\tpart.TextureID = "rbxassetid://" .. tostring(ITEM_IDS[row.group])',
        "\t\tpcall(function()",
        "\t\t\tpart.RenderFidelity = Enum.RenderFidelity.Automatic",
        "\t\tend)",
        "\t\tpcall(function()",
        "\t\t\tpart.CollisionFidelity = Enum.CollisionFidelity.Box",
        "\t\tend)",
        "\tend",
        "\tpart:SetAttribute(ATTR.Part, row.kitPart)",
        "\tpart:SetAttribute(ATTR.Offset, vec(row.kitOffset))",
        "\tpart:SetAttribute(ATTR.Mesh, row.mesh)",
        "\tpart:SetAttribute(ATTR.Hinge, if row.hinge then vec(row.hinge) else nil)",
        "\tpart:SetAttribute(ATTR.SpinAxis, if row.spin then vec(row.spin.axis) else nil)",
        "\tpart:SetAttribute(ATTR.SpinPivot, if row.spin then vec(row.spin.pivot) else nil)",
        "\tpart:SetAttribute(ATTR.SpinSeconds, if row.spin then row.spin.seconds else nil)",
        '\tpart:SetAttribute(ATTR.Digest, if template.slot == "Outfit" then row.digest else nil)',
        "\tpart:SetAttribute(ATTR.StandIn, nil)",
        "end",
        "",
        "local function stamp(model: Instance, template: any)",
        "\tmodel:SetAttribute(ATTR.Key, template.key)",
        "\tmodel:SetAttribute(ATTR.Family, FAMILY)",
        "\tmodel:SetAttribute(ATTR.Slot, template.slot)",
        "\tmodel:SetAttribute(ATTR.HidesHair, template.hidesHair)",
        "\tmodel:SetAttribute(ATTR.Digest, template.digest)",
        "\tmodel:SetAttribute(ATTR.StandIn, nil)",
        "end",
        "",
        "-- A real template with no new import: every part found by KitMesh takes its row again.",
        "local function refresh(model: Instance, template: any, rows: { any })",
        "\tlocal byKitMesh: { [string]: BasePart } = {}",
        "\tfor _, inst in model:GetDescendants() do",
        '\t\tif inst:IsA("BasePart") then',
        "\t\t\tlocal mesh = inst:GetAttribute(ATTR.Mesh)",
        '\t\t\tif type(mesh) == "string" then',
        "\t\t\t\tbyKitMesh[mesh] = inst",
        "\t\t\tend",
        "\t\tend",
        "\tend",
        "\tfor _, row in rows do",
        "\t\tlocal part = byKitMesh[row.mesh]",
        "\t\tif part then",
        "\t\t\tapply(part, row, template, false)",
        "\t\telse",
        '\t\t\ttable.insert(warnings, template.key .. ": the real template has no part for " .. row.mesh)',
        "\t\tend",
        "\tend",
        '\tlocal handle = if model:IsA("Model") then model.PrimaryPart else nil',
        "\tif handle then",
        "\t\thandleProps(handle, template)",
        "\tend",
        "\tstamp(model, template)",
        "end",
        "",
        "local function holdsScript(container: Instance): boolean",
        '\tif container:IsA("LuaSourceContainer") then',
        "\t\treturn true",
        "\tend",
        "\tfor _, inst in container:GetDescendants() do",
        '\t\tif inst:IsA("LuaSourceContainer") then',
        "\t\t\treturn true",
        "\t\tend",
        "\tend",
        "\treturn false",
        "end",
        "",
        "local touched: { [Instance]: boolean } = {}",
        "-- What the filing strip finds holding a script under a filed MeshPart: moved home, never destroyed, listed.",
        "local scriptHolders: { Instance } = {}",
        "local filed, refreshed = 0, 0",
        "local missing: { string } = {}",
        "local duplicates: { string } = {}",
        "for _, template in TEMPLATES do",
        "\tlocal rows = rowsByKey[template.key]",
        "\tlocal complete, doubled = true, false",
        "\tfor _, row in rows do",
        "\t\tlocal list = found[row.mesh]",
        "\t\tif not list then",
        "\t\t\tcomplete = false",
        "\t\telseif #list > 1 then",
        "\t\t\tdoubled = true",
        "\t\t\ttable.insert(duplicates, row.mesh)",
        "\t\tend",
        "\tend",
        "\tlocal existing = wearables:FindFirstChild(template.key)",
        "\tif complete and not doubled then",
        '\t\tlocal model = Instance.new("Model")',
        "\t\tmodel.Name = template.key",
        '\t\tlocal handle = Instance.new("Part")',
        "\t\thandleProps(handle, template)",
        "\t\thandle.Parent = model",
        "\t\t-- Every part moves first, so a mesh the importer nested under another of the key's meshes is lifted",
        "\t\t-- out before its old parent is stripped. A part's home is its import container, else its nearest",
        "\t\t-- ancestor that is none of the key's parts, so nothing moves into a service it did not come from.",
        "\t\tlocal keyParts: { [Instance]: boolean } = {}",
        "\t\tfor _, row in rows do",
        "\t\t\tkeyParts[found[row.mesh][1]] = true",
        "\t\tend",
        "\t\tlocal homes: { [Instance]: Instance } = {}",
        "\t\tfor _, row in rows do",
        "\t\t\tlocal part = found[row.mesh][1]",
        "\t\t\tlocal top = outerModel(part)",
        "\t\t\tif top then",
        "\t\t\t\ttouched[top] = true",
        "\t\t\tend",
        "\t\t\tlocal home = part.Parent",
        "\t\t\twhile home and keyParts[home] do",
        "\t\t\t\thome = home.Parent",
        "\t\t\tend",
        "\t\t\thomes[part] = top or home or workspace",
        "\t\tend",
        "\t\tfor _, row in rows do",
        "\t\t\tfound[row.mesh][1].Parent = model",
        "\t\tend",
        "\t\tfor _, row in rows do",
        "\t\t\tlocal part = found[row.mesh][1] :: BasePart",
        "\t\t\tfor _, child in part:GetChildren() do",
        "\t\t\t\tlocal heldScript = holdsScript(child)",
        "\t\t\t\tif heldScript or hasBasePart(child) then",
        "\t\t\t\t\t-- none of this key's meshes (a part, a container of parts, or a script): back to its",
        "\t\t\t\t\t-- import, where the leftover pass judges it; a later key's mesh inside it stays where",
        "\t\t\t\t\t-- that key can file it",
        "\t\t\t\t\tlocal home = homes[part]",
        "\t\t\t\t\tchild.Parent = home",
        '\t\t\t\t\ttable.insert(warnings, row.mesh .. ": held " .. child.Name .. ", moved to " .. home:GetFullName())',
        "\t\t\t\t\tif heldScript then",
        "\t\t\t\t\t\ttable.insert(scriptHolders, child)",
        "\t\t\t\t\tend",
        "\t\t\t\telse",
        "\t\t\t\t\tchild:Destroy() -- SurfaceAppearance, Attachment, joints: the template contract allows none",
        "\t\t\t\tend",
        "\t\t\tend",
        "\t\t\tapply(part, row, template, true)",
        "\t\tend",
        "\t\tmodel.PrimaryPart = handle",
        "\t\tstamp(model, template)",
        "\t\tfor _, child in wearables:GetChildren() do",
        "\t\t\tif child.Name == template.key then",
        "\t\t\t\tchild:Destroy()",
        "\t\t\tend",
        "\t\tend",
        "\t\tmodel.Parent = wearables",
        "\t\tfiled += 1",
        "\telseif existing and existing:GetAttribute(ATTR.StandIn) ~= true then",
        "\t\trefresh(existing, template, rows)",
        "\t\trefreshed += 1",
        "\telseif not doubled then",
        "\t\ttable.insert(missing, template.key)",
        "\tend",
        "end",
        "",
        "-- The import containers the filing emptied (one left holding a script is never destroyed).",
        "local containersRemoved = 0",
        "for container in touched do",
        "\tif container.Parent and not hasBasePart(container) and not holdsScript(container) then",
        "\t\tcontainer:Destroy()",
        "\t\tcontainersRemoved += 1",
        "\tend",
        "end",
        "",
        "-- Leftovers (decision 8): what still names a manifest mesh outside KitArt. A container whose BaseParts are",
        "-- all such MeshParts goes; one that holds any other BasePart, or a script, stays and is listed for a delete",
        "-- by exact name. A family FBX import is judged as one container, wherever it sits.",
        "local holders: { Instance } = {}",
        "local seen: { [Instance]: boolean } = {}",
        "scan(function(part: Instance)",
        "\tlocal holder = familyAncestor(part) or outerModel(part) or part",
        "\tif not seen[holder] then",
        "\t\tseen[holder] = true",
        "\t\ttable.insert(holders, holder)",
        "\tend",
        "end)",
        "local leftoversRemoved = 0",
        "local kept: { string } = {}",
        "local keptSeen: { [Instance]: boolean } = {}",
        "local function keep(container: Instance)",
        "\tif not keptSeen[container] then",
        "\t\tkeptSeen[container] = true",
        "\t\ttable.insert(kept, container:GetFullName())",
        "\tend",
        "end",
        "for _, holder in holders do",
        "\tlocal pure = true",
        "\tlocal all = holder:GetDescendants()",
        "\ttable.insert(all, holder)",
        "\tfor _, inst in all do",
        "\t\tif",
        '\t\t\tinst:IsA("LuaSourceContainer")',
        '\t\t\tor (inst:IsA("BasePart") and not (inst:IsA("MeshPart") and meshOf(inst) ~= nil))',
        "\t\tthen",
        "\t\t\tpure = false -- another BasePart, or a script: kept and listed, never destroyed",
        "\t\t\tbreak",
        "\t\tend",
        "\tend",
        "\tif not pure then",
        "\t\tkeep(holder)",
        "\telseif holder.Parent then",
        "\t\tholder:Destroy()",
        "\t\tleftoversRemoved += 1",
        "\tend",
        "end",
        "-- An import container the filing touched and could not remove (it still holds another BasePart or a script)",
        "-- is listed too, after the leftover pass, so a container that pass removed is never listed as kept.",
        "for container in touched do",
        "\tif container.Parent then",
        "\t\tkeep(container)",
        "\tend",
        "end",
        "-- So is every script holder the filing strip moved home, by its path once every pass is done. One that a",
        "-- later key filed into KitArt is that key's template part now: its script went home and is listed itself.",
        "for _, holder in scriptHolders do",
        "\tif not holder:IsDescendantOf(source) then",
        "\t\tkeep(holder)",
        "\tend",
        "end",
        "",
        "local standIns = 0",
        "for _, child in wearables:GetChildren() do",
        "\tif child:GetAttribute(ATTR.StandIn) == true then",
        "\t\tstandIns += 1",
        "\tend",
        "end",
        "local function counted(items: { string }): string",
        "\ttable.sort(items)",
        '\treturn if #items > 0 then string.format("%d (%s)", #items, table.concat(items, ", ")) else "0"',
        "end",
        "local shown = table.move(warnings, 1, math.min(#warnings, LISTED_MAX), 1, {})",
        "local warningText = if #warnings == 0",
        '\tthen "none"',
        '\telse table.concat(shown, "; ")',
        '\t\t.. if #warnings > LISTED_MAX then string.format(" (+%d more)", #warnings - LISTED_MAX) else ""',
        "return string.format(",
        '\t"filed %d, refreshed %d, missing %s, duplicates %s, stand-ins left %d, containers removed %d, "',
        '\t\t.. "leftovers removed %d, leftovers kept %s, warnings: %s",',
        "\tfiled,",
        "\trefreshed,",
        "\tcounted(missing),",
        "\tcounted(duplicates),",
        "\tstandIns,",
        "\tcontainersRemoved,",
        "\tleftoversRemoved,",
        "\tcounted(kept),",
        "\twarningText",
        ")",
        "",
    ]
    return "\n".join(lines)


def render_key_block(templates, ids):
    """world/48's generated block: the keys, the part count, each key's group, the mesh names, the item image ids
    (uploaded-wear.json's passing entries, else 0) and the KitDigests."""
    lines = [KEY_BLOCK_BEGIN, "local EXPECTED_KEYS = {"]
    for template in templates:
        lines.append("\t%s," % lua_string(template["key"]))
    lines += [
        "}",
        "local EXPECTED_PARTS = %d -- a %s and one part per mesh" % (part_count(templates), HANDLE_NAME),
        "-- Each key's manifest group: its item FBX, the Model Import 3D makes of it, its uploaded-wear.json entry.",
        "local EXPECTED_GROUPS = {",
    ]
    for template in templates:
        lines.append("\t%s = %s," % (template["key"], lua_string(template["group"])))
    lines += [
        "}",
        "-- The %d mesh names of the wear manifests (pieces[].meshes, by key): Import 3D names each MeshPart after one."
        % mesh_count(templates),
        "local EXPECTED_MESHES = {",
    ]
    for template in templates:
        for part in template["parts"]:
            lines.append("\t%s," % lua_string(part["mesh"]))
    lines += [
        "}",
        "-- Each key's item image id (art/kit/wear/%s; 0 = no passing upload entry yet)." % UPLOADED_WEAR,
        "local EXPECTED_TEXTURE = {",
    ]
    for template in templates:
        lines.append("\t%s = %d," % (template["key"], ids.get(template["group"], 0)))
    lines += [
        "}",
        "-- Each key's Model KitDigest (decision 7: a hat's or cape's piece digest; an outfit's sha1 of its five).",
        "local EXPECTED_DIGEST = {",
    ]
    for template in templates:
        lines.append("\t%s = %s," % (template["key"], lua_string(template["digest"])))
    lines += ["}", KEY_BLOCK_END]
    return "\n".join(lines)


MARKS_ROW = re.compile(r'^\s*"([^"\\]+)",\s*$')
LONG_BRACKET = re.compile(r"\[(=*)\[")  # a long string or, after --, a block comment: [[ ]], [=[ ]=], ...
LUAU_SPACE = " \t\r\n\f\v"


def luau_code(text):
    """(text with every Luau comment blanked, None), or (None, fault) when a comment or a string never ends. A line
    comment and a block comment (--[[ ... ]], --[=[ ... ]=]) become the newlines they held (a space if none), so the
    lines still line up; quoted, long and interpolated strings are copied as they are, so a "--" inside one is not a
    comment."""
    out, i, n = [], 0, len(text)
    stack = []  # open interpolated strings, innermost last: [where it opened, None in its text or the brace depth]

    def fault(kind, at):
        return None, "unterminated %s at line %d" % (kind, text.count("\n", 0, at) + 1)

    def escape_end(j):
        """The index after the escape at text[j] (a backslash): \\z also skips the white space after it."""
        if text.startswith("\\z", j):
            j += 2
            while j < n and text[j] in LUAU_SPACE:
                j += 1
            return j
        return j + (3 if text.startswith("\\\r\n", j) else 2)

    while i < n:
        ch = text[i]
        if stack and stack[-1][1] is None:  # the text of an interpolated string
            if ch == "\\":
                end = escape_end(i)
                out.append(text[i:end])
                i = end
                continue
            if ch == "\n":
                return fault("interpolated string", stack[-1][0])
            if ch == "`":
                stack.pop()
            elif ch == "{":
                stack[-1][1] = 0
            out.append(ch)
            i += 1
            continue
        if text.startswith("--", i):
            block = LONG_BRACKET.match(text, i + 2)
            if block:
                close = "]" + block.group(1) + "]"
                end = text.find(close, block.end())
                if end < 0:
                    return fault("block comment", i)
                held = text.count("\n", i, end)
                out.append("\n" * held if held else " ")
                i = end + len(close)
            else:
                end = text.find("\n", i)
                i = n if end < 0 else end
            continue
        long_string = LONG_BRACKET.match(text, i) if ch == "[" else None
        if long_string:
            close = "]" + long_string.group(1) + "]"
            end = text.find(close, long_string.end())
            if end < 0:
                return fault("long string", i)
            out.append(text[i:end + len(close)])
            i = end + len(close)
            continue
        if ch in "\"'":
            j = i + 1
            while j < n and text[j] != ch and text[j] != "\n":
                j = escape_end(j) if text[j] == "\\" else j + 1
            if j >= n or text[j] != ch:
                return fault("string", i)
            out.append(text[i:j + 1])
            i = j + 1
            continue
        if ch == "`":
            stack.append([i, None])
        elif ch == "{" and stack:
            stack[-1][1] += 1
        elif ch == "}" and stack:
            if stack[-1][1] == 0:
                stack[-1][1] = None  # the expression ends: back in the interpolated string's text
            else:
                stack[-1][1] -= 1
        out.append(ch)
        i += 1
    if stack:
        return fault("interpolated string", stack[-1][0])
    return "".join(out), None


def marks_meshes(path):
    """WearHarnessMarks' MANIFEST_MESHES (the C152 Leftovers list): its rows' names once every comment (line or
    block) is stripped, or None when the file is not there. A second table, a row that is not one quoted name, a
    missing closing brace, or a comment or string that never ends comes back as a "<...>" entry, so the list
    differs."""
    if not os.path.exists(path):
        return None
    code, fault = luau_code(read_text(path))
    if fault:
        return ["<%s>" % fault]
    lines = code.split("\n")
    starts = [i for i, line in enumerate(lines) if line.strip() == MARKS_BLOCK_START]
    if len(starts) != 1:
        return ["<%d MANIFEST_MESHES tables>" % len(starts)]
    names = []
    for line in lines[starts[0] + 1:]:
        if line.strip() == "}":
            return names
        if line.strip():
            row = MARKS_ROW.match(line)
            names.append(row.group(1) if row else "<unparsed: %s>" % line.strip())
    return names + ["<no closing brace>"]


def compare_meshes(expected, got):
    """Lines describing how two mesh lists differ as multisets (order is not compared)."""
    lines = []
    if len(got) != len(expected):
        lines.append("%d names, 48 has %d" % (len(got), len(expected)))
    want, have = set(expected), set(got)
    if have - want:
        lines.append("not in 48: " + ", ".join(sorted(have - want)))
    if want - have:
        lines.append("missing: " + ", ".join(sorted(want - have)))
    repeats = sorted(name for name in have if got.count(name) > 1)
    if repeats:
        lines.append("listed twice: " + ", ".join(repeats))
    return lines


def check(where, paths, templates, ids, upload_problems, upload_present):
    differs = []
    standins_path = os.path.join(where.world, STANDINS_CHUNK)
    if not os.path.exists(standins_path):
        differs.append(rel(standins_path) + " is not written")
    elif read_text(standins_path) != render_standins(paths, templates):
        differs.append(rel(standins_path) + " differs from a fresh render")
    else:
        print("check: %s matches the manifests (%d templates, %d parts)" % (STANDINS_CHUNK, len(templates),
                                                                             part_count(templates)))
    verify_path = os.path.join(where.world, VERIFY_CHUNK)
    block = render_key_block(templates, ids)
    verify_text = read_text(verify_path) if os.path.exists(verify_path) else None
    if verify_text is None:
        differs.append(rel(verify_path) + " is not written")
    elif verify_text.count(KEY_BLOCK_BEGIN) != 1 or verify_text.count(KEY_BLOCK_END) != 1:
        differs.append(rel(verify_path) + ": the WEAR KEYS markers are not there exactly once each")
    elif current_block(verify_text) != block:
        differs.append(rel(verify_path) + "'s WEAR KEYS block differs from the manifests and " + UPLOADED_WEAR)
    else:
        print("check: %s's WEAR KEYS block matches (%d keys, %d meshes, %d of %d textures uploaded, EXPECTED_PARTS %d)"
              % (VERIFY_CHUNK, len(templates), mesh_count(templates), len(ids), len(templates), part_count(templates)))
    file_path = os.path.join(where.world, FILE_CHUNK)
    preview = render_file(paths, templates, ids, True)
    on_disk = read_text(file_path) if os.path.exists(file_path) else None
    if not upload_present:
        print("check: %s is missing, so %s is compared as the preview (ITEM_IDS 0)"
              % (rel(where.uploaded()), FILE_CHUNK))
        want = preview
    elif upload_problems:
        differs += ["%s: %s" % (UPLOADED_WEAR, line) for line in upload_problems]
        want = None
    else:
        want = render_file(paths, templates, ids, False)
    if on_disk is None:
        differs.append(rel(file_path) + " is not written")
    elif want is not None and on_disk != want:
        differs.append(rel(file_path) + " differs from a fresh render"
                       + (" (it is the preview; run --file)" if on_disk == preview else ""))
    elif want is not None:
        print("check: %s matches (%s)" % (FILE_CHUNK, "the preview" if want == preview else "the uploaded ids"))
    marks = marks_meshes(where.marks)
    expected = [part["mesh"] for t in templates for part in t["parts"]]
    if marks is None:
        differs.append("%s is missing: MANIFEST_MESHES cannot be compared (mirror it, or pass --marks)"
                       % rel(where.marks))
    else:
        problems = compare_meshes(expected, marks)
        if problems:
            differs.append("%s MANIFEST_MESHES is not 48's EXPECTED_MESHES: %s" % (rel(where.marks),
                                                                                    "; ".join(problems)))
        else:
            print("check: %s MANIFEST_MESHES equals 48's EXPECTED_MESHES (%d names)" % (rel(where.marks),
                                                                                         len(marks)))
    for line in differs:
        print(line)
    if differs:
        return 1
    print("check ok")
    return 0


def wear(args):
    where = Where(args)
    manifests = wear_manifests(where)
    # the manifests as the chunk headers name them: art/kit/..., wherever --art points
    paths = ["art/kit/" + os.path.relpath(path, where.art).replace(os.sep, "/") for path, _ in manifests]
    tolerance, source, problems = hinge_tolerance(where)
    templates, gaps, row_problems = wear_rows(manifests, tolerance)
    if source:
        print("hinge tolerance %s from %s" % (lua_number(tolerance), source))
    print(hinge_summary(gaps, tolerance))
    problems += row_problems
    ids, upload_problems, upload_present = uploaded_ids(where, templates)
    if args.check:
        if problems:
            raise Problems(["--check refused (the manifests)"] + problems)
        return check(where, paths, templates, ids, upload_problems, upload_present)
    if args.file and not args.preview:
        problems += upload_problems
    if problems:
        raise Problems(["--%s refused" % ("standins" if args.standins else "file")] + problems)
    verify_path = os.path.join(where.world, VERIFY_CHUNK)
    if not os.path.exists(verify_path):
        raise Problems(["%s is missing: its WEAR KEYS block has nowhere to go" % rel(verify_path)])
    block = render_key_block(templates, ids)
    verify_old = read_text(verify_path)
    verify_new = replace_block(verify_old, block, verify_path)
    if args.standins:
        chunk_path = os.path.join(where.world, STANDINS_CHUNK)
        text = render_standins(paths, templates)
    else:
        chunk_path = os.path.join(where.world, FILE_CHUNK)
        text = render_file(paths, templates, ids, args.preview)
        if args.preview:
            for line in upload_problems:
                print("skipped (preview): " + line)
    old = read_text(chunk_path) if os.path.exists(chunk_path) else None
    write_lf(chunk_path, text)
    if verify_new != verify_old:
        write_lf(verify_path, verify_new)
    if args.standins:
        print("wrote %s: %d templates, %d parts (%d meshes + %d %ss)%s" % (
            rel(chunk_path), len(templates), part_count(templates), mesh_count(templates), len(templates),
            HANDLE_NAME, "" if old != text else ", unchanged"))
    else:
        print("wrote %s%s: %d templates, %d meshes, ITEM_IDS %s%s" % (
            rel(chunk_path), " (PREVIEW: it errors in Studio with \"46: preview only\")" if args.preview else "",
            len(templates), mesh_count(templates),
            "all 0" if args.preview else "%d of %d uploaded" % (len(ids), len(templates)),
            "" if old != text else ", unchanged"))
    print(chunk_line(chunk_path, text))
    print("%s %s's WEAR KEYS block: %d keys, %d meshes, %d of %d textures uploaded, EXPECTED_PARTS %d" % (
        "rewrote" if verify_new != verify_old else "unchanged:", rel(verify_path), len(templates),
        mesh_count(templates), len(ids), len(templates), part_count(templates)))
    print(chunk_line(verify_path, verify_new))
    return 0


FAMILIES = {"wear": wear}


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--family", required=True, choices=sorted(FAMILIES))
    parser.add_argument("--standins", action="store_true", help="the stand-in chunk 4Na, and 48's key block")
    parser.add_argument("--file", action="store_true", help="the real-art chunk 4N, and 48's key block")
    parser.add_argument("--preview", action="store_true", help="with --file: item ids 0, upload refusals skipped")
    parser.add_argument("--check", action="store_true", help="exit 1 if a chunk on disk differs; writes nothing")
    parser.add_argument("--art", help="tests: the art/kit folder to read (default the game's)")
    parser.add_argument("--world", help="tests: the world folder to write (default the game's)")
    parser.add_argument("--theme", help="the Theme.luau whose KitArt.HingeTolerance applies (default: the mirror's)")
    parser.add_argument("--marks", help="the WearHarnessMarks.luau --check compares (default: the mirror's)")
    args = parser.parse_args()
    if not (args.standins or args.file or args.check):
        parser.error("one of --standins, --file or --check is required")
    if args.standins and args.file:
        parser.error("--standins and --file are separate runs")
    if args.preview and not args.file:
        parser.error("--preview goes with --file")
    if not args.check and (args.art or args.theme) and not args.world:
        parser.error("--art and --theme are test hooks: a writing run with them also needs --world <a copy>")
    try:
        return FAMILIES[args.family](args)
    except Problems as stop:
        for line in stop.problems:
            print(line)
        return 2
    except (KeyError, IndexError, TypeError, AttributeError, ValueError, OverflowError, RecursionError) as error:
        # every write comes after the last read and check, so a malformed input stops the run with nothing written
        print("refused: malformed input (%s: %s); nothing written" % (type(error).__name__, error))
        return 2


if __name__ == "__main__":
    sys.exit(main())
