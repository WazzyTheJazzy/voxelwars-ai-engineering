"""kitlib.rig: The Roblox R6 rig and its clips: game paths, the mirror parsers (rig sizes, CFrames, MetaConfig/Config tables), the
Poser (make_atlas.Rig with every vw_anim.blend clip and the card clips), part halves and the frame helpers.
The roster (CLASS_ORDER, GEAR) is the recipe's: kitlib.configure sets it.

Moved verbatim from tools/models/make_gear.py (Slice 8a); the byte-identical proof is tools/kit/proof_gear.py."""
import json
import math
import os
import re

import bpy
import numpy as np
from mathutils import Matrix, Quaternion, Vector

KIT = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.normpath(os.path.join(KIT, "..", "..", ".."))
ART = os.path.join(GAME, "art")
CLASS_ORDER = []  # the recipe's roster: kitlib.configure sets it
GEAR = []  # the recipe's roster: kitlib.configure sets it


SHARED = os.path.join(GAME, "src-mirror", "ReplicatedStorage", "Shared")
CONFIG = os.path.join(SHARED, "Config.luau")
THEME = os.path.join(SHARED, "Theme.luau")
META = os.path.join(SHARED, "MetaConfig.luau")
ANIMDATA = os.path.join(SHARED, "AnimationData.luau")
AUTHOR_CLIPS = os.path.join(GAME, "tools", "anim", "author_clips.py")
CARD_CLIPS_JSON = os.path.join(ART, "anim", "card-clips.json")
CLASSSVC = os.path.join(GAME, "src-mirror", "ServerScriptService", "Server", "Services", "ClassService.luau")
MODELS_MANIFEST = os.path.join(ART, "models", "manifest.json")
ANIM_BLEND = os.path.join(ART, "blender", "vw_anim.blend")
SKINS = os.path.join(ART, "skins", "upload")
CARD_CLIPS = {"Knight": "Class_Knight_Card"}  # R2 Config row; the run compares it with MetaConfig when the row is there
CARD_LA = {0: (0.22, 0.42, -0.88), 7: (0.20, 0.50, -0.84), 13: (0.18, 0.55, -0.82), 31: (0.20, 0.48, -0.85), 38: (0.22, 0.42, -0.88)}
ANIMDATA_CARD = os.path.join(ART, "anim", "AnimationDataCard.luau")


# Check 15, the file clip against the recipe bake (part frames, studs and matrix entries): frame 0 is a key on every
# track, so only the file's 4-decimal rounding is left; between keys the export thins at 0.6 deg and 0.012 stud a joint,
# which a part two joints down the chain (an arm under the torso) turns into a few hundredths
CARD_FRAME0_TOL, CARD_FILE_TOL = 1e-3, 0.05
STUDS_PER_BLOCK = 3.0  # export_clips.py: Blender armature units are blocks, Roblox positions studs
RB_AXES = Matrix(((-1, 0, 0), (0, 0, 1), (0, 1, 0)))  # export_clips.py's (x, y, z)_B -> (-x, z, y)_R; its own inverse
CARD_JOINT_OF = {"Torso": "RootJoint", "Head": "Neck", "RightArm": "Right Shoulder", "LeftArm": "Left Shoulder",
                 "RightLeg": "Right Hip", "LeftLeg": "Left Hip"}


# ─── Inputs, parsed from the mirror (read-only) ──────────────────────────────


def _v3(text):
    return tuple(float(v) for v in text.split(","))


def parse_rig():
    t = open(CONFIG, encoding="utf-8").read()
    px = float(re.search(r"PxStuds = ([\d.]+)", t).group(1))
    parts = {}
    for name, size, centre in re.findall(r'\[?"?([A-Za-z ]+?)"?\]? = \{ Size = Vector3\.new\(([^)]*)\), Center = Vector3\.new\(([^)]*)\) \}', t):
        parts[name.strip()] = (tuple(v * px for v in _v3(size)), tuple(v * px for v in _v3(centre)))
    need = {"Torso", "Head", "Right Arm", "Left Arm", "Right Leg", "Left Leg"}
    if set(parts) != need:
        raise RuntimeError("Config.Character.Rig parts: %s" % sorted(parts))
    return px, parts


class CF:
    """A CFrame: R (3x3) and p, composed as Roblox does."""

    def __init__(self, R=None, p=(0, 0, 0)):
        self.R = np.eye(3) if R is None else np.array(R, dtype=float)
        self.p = np.array(p, dtype=float)

    def __mul__(self, o):
        return CF(self.R @ o.R, self.R @ o.p + self.p)

    def inv(self):
        return CF(self.R.T, -self.R.T @ self.p)

    def apply(self, pts):
        return np.asarray(pts) @ self.R.T + self.p

    def m4(self):
        m = np.eye(4)
        m[:3, :3] = self.R
        m[:3, 3] = self.p
        return m


def cf_angles(rx, ry, rz):
    """CFrame.Angles: R = Rx * Ry * Rz."""
    def rot(axis, a):
        c, s = math.cos(a), math.sin(a)
        if axis == 0:
            return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])
        if axis == 1:
            return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])
        return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])
    return CF(rot(0, rx) @ rot(1, ry) @ rot(2, rz))


def eval_cframe(expr):
    """The CFrame expressions Config and Theme use: products of CFrame.new, CFrame.Angles(math.rad(..)) and
    CFrame.fromMatrix(Vector3.zero, <axis>, <axis>, <axis>)."""
    expr = " ".join(expr.split())
    axes = {"Vector3.xAxis": (1, 0, 0), "Vector3.yAxis": (0, 1, 0), "Vector3.zAxis": (0, 0, 1), "Vector3.zero": (0, 0, 0)}

    def num(s):
        s = s.strip()
        m = re.fullmatch(r"(-?)math\.rad\((-?[\d.]+)\)", s)
        if m:
            return math.radians(float(m.group(2))) * (-1 if m.group(1) else 1)
        return float(s)

    def vec(s):
        s = s.strip()
        neg = s.startswith("-")
        v = np.array(axes[s.lstrip("-")], dtype=float)
        return -v if neg else v

    out = CF()
    for term in [x.strip() for x in re.split(r"\s\*\s", expr)]:
        m = re.fullmatch(r"CFrame\.new\(([^()]*)\)", term)
        if m:
            out = out * CF(p=[num(v) for v in m.group(1).split(",")] if m.group(1).strip() else (0, 0, 0))
            continue
        m = re.fullmatch(r"CFrame\.Angles\((.*)\)", term)
        if m:
            out = out * cf_angles(*[num(v) for v in re.split(r",(?![^(]*\))", m.group(1))])
            continue
        m = re.fullmatch(r"CFrame\.fromMatrix\((.*)\)", term)
        if m:
            a = [vec(v) for v in m.group(1).split(",")]
            out = out * CF(np.column_stack([a[1], a[2], a[3]]), a[0])
            continue
        if term == "CFrame.identity":
            continue
        raise RuntimeError("eval_cframe: cannot read " + term)
    return out


def _table(text, start):
    """The text of the Lua table that opens at the first '{' after start."""
    i = text.index("{", start)
    depth = 0
    for j in range(i, len(text)):
        if text[j] == "{":
            depth += 1
        elif text[j] == "}":
            depth -= 1
            if depth == 0:
                return text[i + 1 : j]
    raise RuntimeError("unclosed table")


def _rows(body):
    """name = expr rows of a flat Lua table (expressions may span lines; comments dropped)."""
    body = re.sub(r"--[^\n]*", "", body)
    out, depth, cur = [], 0, ""
    for ch in body:
        if ch in "({":
            depth += 1
        elif ch in ")}":
            depth -= 1
        if ch == "," and depth == 0:
            out.append(cur)
            cur = ""
        else:
            cur += ch
    out.append(cur)
    rows = {}
    for r in out:
        if "=" in r:
            k, v = r.split("=", 1)
            rows[k.strip().strip("[]\"")] = v.strip()
    return rows


def parse_inputs():
    cfg = open(CONFIG, encoding="utf-8").read()
    theme = open(THEME, encoding="utf-8").read()
    meta = open(META, encoding="utf-8").read()
    inv = {
        "grips": {k: eval_cframe(v.split("::")[0]) for k, v in _rows(_table(cfg, cfg.index("HeldGripsVoxel = {"))).items()},
        "forward": float(re.search(r"HeldGripForward = ([\d.]+)", cfg).group(1)),
        "block": float(re.search(r"HeldBlockSize = ([\d.]+)", cfg).group(1)),
        "stave_centre": float(re.search(r"StaveCentre = ([\d.]+)", cfg).group(1)),
    }
    scale = _rows(_table(theme, theme.index("HeldScale = {")))
    inv["scale"] = {k: float(v.split("::")[0]) for k, v in scale.items()}
    prop = _rows(_table(theme, theme.index("ClassProp = {")))
    inv["prop"] = {
        "forward": float(prop["Forward"]), "flat_depth": float(prop["FlatDepth"]), "flat_scale": float(prop["FlatScale"]),
        "block_scale": float(prop["BlockScale"]), "flat": eval_cframe(prop["FlatGrip"]), "block": eval_cframe(prop["BlockGrip"]),
    }
    cam = _rows(_table(theme, theme.index("PortraitCamera = {")))
    inv["portrait"] = {k: float(v) for k, v in cam.items()}
    inv["fov"] = float(re.search(r"CameraFov = ([\d.]+)", theme).group(1))
    worn = _table(theme, theme.index("Worn = {"))
    heads = {k: eval_cframe(v.split("::")[0]) for k, v in _rows(_table(worn, worn.index("Head = {"))).items()}
    capes = {k: eval_cframe(v.split("::")[0]) for k, v in _rows(_table(worn, worn.index("Cape = {"))).items()}
    inv["heads"], inv["capes"] = heads, capes
    cj = re.search(r"CapeJointC0 = (CFrame\.new\([^)]*\))", meta)
    inv["cape_c0"] = eval_cframe(cj.group(1))
    cs = open(CLASSSVC, encoding="utf-8").read()
    st = re.search(r'prop\.Name = "ClassProp"\s*prop\.Size = Vector3\.new\(([^)]*)\)[\s\S]{0,400}?local grip = ([^\n]*)', cs)
    if not st:
        raise RuntimeError("parse: the mannequin stick in ClassService")
    inv["stick"] = (_v3(st.group(1)), eval_cframe(st.group(2).replace("-hand.Size.Y / 2", "-1.125")))
    classes = {}
    block = "Classes = {" + _table(meta, meta.index("Classes = {")) + "}"
    for cid in re.findall(r'^\t\t\t(\w+) = \{\n\t\t\t\tId = "(\w+)"', block, re.M):
        name = cid[1]
        i = block.index('Id = "%s"' % name)
        row = block[i : i + 1500]
        unlock = re.search(r'Unlock = \{ Kind = "(\w+)", Amount = (\d+) \}', row)
        kit = re.search(r"Kit = \{([^}]*)\}", row).group(1)
        skin = re.search(r'Skin = "(\w+)"', row).group(1)
        torso = re.search(r'Torso = hex\("#([0-9A-Fa-f]{6})"\)', row).group(1)
        classes[name] = {"unlock": unlock.group(1), "amount": int(unlock.group(2)), "kit": re.findall(r'"(\w+)"', kit),
                         "skin": skin, "torso": "#" + torso.upper()}
    order = re.findall(r'"(\w+)"', re.search(r"Order = \{([^}]*)\}", block).group(1))
    rar = {}
    for name, rank, colour in re.findall(r'(\w+) = \{ Rank = (\d+), Color = hex\("#([0-9A-Fa-f]{6})"\) \}', meta):
        rar[name] = (int(rank), "#" + colour.upper())
    paid = {}
    for key in ("Head_KnightHelm", "Cape_Knight"):
        i = re.search(r'\n\s*Id = "%s",' % key, meta).start()
        paid[key] = "#" + re.search(r'Color = hex\("#([0-9A-Fa-f]{6})"\)', meta[i : i + 800]).group(1).upper()
    if len(classes) != 8 or order != CLASS_ORDER or len(rar) != 6 or len(heads) != 5:
        raise RuntimeError("parse: %d classes %s, %d rarities, %d Head rows" % (len(classes), order, len(rar), len(heads)))
    inv["classes"], inv["rarities"], inv["paid"] = classes, rar, paid
    # CardClips: MetaConfig's row when the scripter has added it, else R2's Config row (written either way)
    m = re.search(r"CardClips = \{([^}]*)\}", meta)
    if m:
        got = dict(re.findall(r'(\w+) = "(\w+)"', m.group(1)))
        inv["card_clips"], inv["card_clips_source"] = got, "MetaConfig.luau"
    else:
        inv["card_clips"], inv["card_clips_source"] = dict(CARD_CLIPS), "architecture-gear.md R2 Config (not in the mirror yet)"
    ad = open(ANIMDATA, encoding="utf-8").read()
    inv["clips"] = re.findall(r"^\t\t([A-Za-z_][A-Za-z0-9_]*) = \{", ad[ad.index("Clips = {") :], re.M)
    for cid, clip in inv["card_clips"].items():
        if cid not in classes:
            raise RuntimeError("parse: CardClips names %s, not a Classes row" % cid)
    inv["card_file"] = load_card_file(inv["card_clips"])
    masks = {}
    for name, body in re.findall(r"rows\.(\w+) = clipRow\(\"\w+\", [\d.]+, [\d.]+, \w+, ([^)]*)\)", cfg):
        masks[name] = [m_.strip() for m_ in body.strip("{} ").split(",")]
    inv["masks"] = masks
    mm = json.load(open(MODELS_MANIFEST, encoding="utf-8"))
    inv["models"] = {r["key"]: r for r in mm["meshes"]}
    return inv


def card_clip(inv, cid):
    return inv["card_clips"].get(cid) or "Class_" + cid


def load_card_file(card_clips):
    """art/anim/card-clips.json (vw-anim-1, Build Order step 2). The run stops if it is missing or misses a CardClips clip."""
    if not os.path.exists(CARD_CLIPS_JSON):
        raise RuntimeError("parse: art/anim/card-clips.json is missing (Build Order step 2: author_clips.py + export_clips.py, VW_ANIM_CARD=1)")
    doc = json.load(open(CARD_CLIPS_JSON, encoding="utf-8"))
    if doc.get("format") != "vw-anim-1" or not isinstance(doc.get("clips"), dict):
        raise RuntimeError("parse: art/anim/card-clips.json is not a vw-anim-1 clip file")
    missing = sorted(set(card_clips.values()) - set(doc["clips"]))
    if missing:
        raise RuntimeError("parse: art/anim/card-clips.json misses the CardClips clip(s) %s" % missing)
    return doc


def track_at(tr, t):
    """AnimationPlayer.trackAt on one vw-anim-1 track: clamped at the ends, else CFrame:Lerp between the keys around t
    (slerp Q, lerp P). Returns ((w, x, y, z), (x, y, z)) in Roblox space."""
    ts = tr["t"]
    ps = tr.get("p") or [[0.0, 0.0, 0.0]] * len(ts)
    if t <= ts[0]:
        return tuple(tr["q"][0]), tuple(ps[0])
    if t >= ts[-1]:
        return tuple(tr["q"][-1]), tuple(ps[-1])
    hi = next(i for i in range(1, len(ts)) if ts[i] > t)
    lo = hi - 1
    a = (t - ts[lo]) / (ts[hi] - ts[lo])
    q = tuple(Quaternion(tr["q"][lo]).slerp(Quaternion(tr["q"][hi]), a))
    return q, tuple(ps[lo][c] + (ps[hi][c] - ps[lo][c]) * a for c in range(3))


def file_clip_basis(arm, clip, frame, fps):
    """One frame of a vw-anim-1 clip back on the bones: {bone: matrix_basis}. export_clips.py wrote each joint as
    X = T(-p) G F T(p) (F the bone's delta about its head p, G = Root's delta for the HRP's children Torso and the legs);
    the game plays X on Motor6Ds whose frame is the HRP for those three and the Torso for the Head and arms. So Root
    stands at rest, D_torso = T(p) X T(-p) and the legs alike, D_head = D_torso T(p) X T(-p) and the arms alike, and each
    bone's basis is B^-1 D_parent^-1 D B (B its rest matrix)."""
    bones = arm.data.bones

    def x_of(joint):
        tr = clip["tracks"].get(joint)
        if tr is None:
            return Matrix.Identity(4)
        q, p = track_at(tr, frame / fps)
        R = RB_AXES @ Quaternion(q).normalized().to_matrix() @ RB_AXES  # CFrame.new(x, y, z, qx, qy, qz, qw) normalizes too
        return Matrix.Translation(RB_AXES @ Vector(p) / STUDS_PER_BLOCK) @ R.to_4x4()

    D = {"Root": Matrix.Identity(4)}
    for bone in ("Torso", "RightLeg", "LeftLeg", "Head", "RightArm", "LeftArm"):
        h = bones[bone].head_local
        local = Matrix.Translation(h) @ x_of(CARD_JOINT_OF[bone]) @ Matrix.Translation(-h)
        D[bone] = (D["Torso"] if bone in ("Head", "RightArm", "LeftArm") else D["Root"]) @ local
    out = {}
    for bone, d in D.items():
        b = bones[bone]
        parent = D[b.parent.name] if b.parent else Matrix.Identity(4)
        out[bone] = b.matrix_local.inverted() @ parent.inverted() @ d @ b.matrix_local
    return out


# ─── The Knight's card clip, baked by author_clips.py's own functions ────────


def author_namespace():
    """author_clips.py's definitions up to main(): its module-level `made = main()` would rebuild and save vw_anim.blend."""
    src = open(AUTHOR_CLIPS, encoding="utf-8").read()
    cut = src.index("\ndef main():")
    ns = {"__name__": "author_clips_lib", "__file__": AUTHOR_CLIPS}
    exec(compile(src[:cut], AUTHOR_CLIPS, "exec"), ns)
    return ns


def class_tables(ns):
    """The Class_ and Cut_ key tables, captured instead of baked."""
    real = ns["bake_pose_clip"]
    ns["bake_pose_clip"] = lambda rig, keys, frames, loop, lag=None: (keys, frames, loop, lag)
    try:
        made = ns["voxel3d_clips"](None)
    finally:
        ns["bake_pose_clip"] = real
    return {name: tbl for name, tbl, _f, _l in made}


def card_table(ns, tables):
    """Class_Knight_Card: Class_Knight with only the five la keys of R2 section 3 changed."""
    keys, frames, loop, lag = tables["Class_Knight"]
    out, changed = [], []
    for fr, ease, pose in keys:
        if "la" in pose and fr in CARD_LA:
            pose = dict(pose)
            old = pose["la"]
            pose["la"] = ns["D"](*CARD_LA[fr])
            changed.append({"frame": fr, "from": list(old[1:]), "to": list(CARD_LA[fr])})
        out.append((fr, ease, pose))
    if sorted(c["frame"] for c in changed) != sorted(CARD_LA):
        raise RuntimeError("Class_Knight_Card: changed la keys at %s, expected %s" % ([c["frame"] for c in changed], sorted(CARD_LA)))
    return (out, frames, loop, lag), changed


def bake_card_clips(ns, arm, tables):
    """Bakes VW_Class_Knight_Card (and a rebake of Class_Knight, to prove the recipe) on the Poser's armature."""
    made = {}
    (keys, frames, loop, lag), changed = card_table(ns, tables)
    baked = ns["bake_pose_clip"](arm, keys, frames, loop, lag)
    act = ns["make_action"](arm, "Class_Knight_Card", frames, baked, loop, interp="LINEAR")
    act.use_fake_user = True
    made["Class_Knight_Card"] = act
    k2, f2, l2, g2 = tables["Class_Knight"]
    baked2 = ns["bake_pose_clip"](arm, k2, f2, l2, g2)
    made["Class_Knight__rebake"] = ns["make_action"](arm, "Class_Knight__rebake", f2, baked2, l2, interp="LINEAR")
    arm.animation_data.action = None
    return made, changed


def cape_cut(arm):
    """The inner-back cut of R2 section 1 (cape envelope): within 0.19 of the arm's inner face nothing stands behind
    z +0.37, a 45 degree plane through (inner 0.185, z 0.37)."""
    s = 1.0 if arm == "Left Arm" else -1.0
    n = Vector((s, 0.0, 1.0)).normalized()
    return n, n.dot(Vector((s * 0.185, 0.0, 0.37)))


def side_of(arm):
    return 1.0 if arm == "Left Arm" else -1.0  # the inner face's sign of x


# ─── Rings round a part ──────────────────────────────────────────────────────

TORSO_H = (0.75, 1.125, 0.375)
ARM_H = (0.375, 1.125, 0.375)
HEAD_H = (0.75, 0.75, 0.75)
SIDE_N = {"front": Vector((0, 0, -1)), "back": Vector((0, 0, 1)), "left": Vector((-1, 0, 0)), "right": Vector((1, 0, 0))}
SIDE_NEXT = {"front": ("left", "right"), "back": ("left", "right"), "left": ("front", "back"), "right": ("front", "back")}
HALVES = {"Torso": TORSO_H, "Head": HEAD_H, "Left Arm": ARM_H, "Right Arm": ARM_H, "Left Leg": ARM_H, "Right Leg": ARM_H}


def class_of(key):
    return key.split("_")[1]


BM = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))  # Roblox (X, Y, Z) -> Blender (X, -Z, Y)
BM_INV = BM.inverted()


def rb_to_bl(p):
    return (p[0], -p[2], p[1])


# ─── The rig, its poses, and every body the checks test ──────────────────────

PART_BONE = {"Torso": "Torso", "Head": "Head", "Right Arm": "RightArm", "Left Arm": "LeftArm", "Right Leg": "RightLeg", "Left Leg": "LeftLeg"}
JOINT_BONE = {"Right Shoulder": "RightArm", "Left Shoulder": "LeftArm", "Neck": "Head", "RootJoint": "Torso", "Right Hip": "RightLeg", "Left Hip": "LeftLeg"}


def import_module(name, path):
    import importlib.util
    spec = importlib.util.spec_from_file_location(name, path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


class Poser:
    """make_atlas.Rig's armature in this scene (turned half about Z, scale 3: Blender world is the export pose of the rig
    frame in studs, feet at 0), with every clip of vw_anim.blend and the card clips. pose() gives each body part's frame
    in the Roblox rig frame. The card clips are card-clips.json's (VW_<name>, the clip the game plays); the recipe bake
    of each is VW_<name>__bake, check 15's reference."""

    def __init__(self, atlas_mod, scene, rig_parts):
        self.rig = atlas_mod.Rig(scene)
        with bpy.data.libraries.load(ANIM_BLEND, link=False) as (src, dst):
            have = {a.name for a in bpy.data.actions}
            dst.actions = [n for n in src.actions if n.startswith("VW_") and n not in have]
        self.arm = self.rig.rig
        self.arm.location, self.arm.rotation_euler, self.arm.scale = (0, 0, 0), (0, 0, math.pi), (3, 3, 3)
        bpy.context.view_layer.update()
        self.parts = rig_parts
        tz = [v.co.z for v in self.rig.parts["Torso"].data.vertices]
        self.k = rig_parts["Torso"][0][1] / (max(tz) - min(tz))
        if abs(self.k - 3.0) > 1e-3:
            raise RuntimeError("rig scale: torso says %.4f studs a unit, the rig object is scaled 3" % self.k)
        self.cache = {}
        ns = author_namespace()
        self.tables = class_tables(ns)
        self.card_actions, self.card_changed = bake_card_clips(ns, self.arm, self.tables)
        for name, act in self.card_actions.items():
            if not name.endswith("__rebake"):
                act.name = "VW_" + name + "__bake"
        # the clips the game plays: card-clips.json. Building them keys the bones, so the pose bones are put back to what
        # the bake left them at, and nothing evaluated after sees a trace of the file clips
        self._saved = None
        held = self._snapshot()
        self.card_file = load_card_file({})
        self.file_clips = {}
        for name, clip in sorted(self.card_file["clips"].items()):
            self.file_clips[name] = self._file_action(name, clip, self.card_file.get("fps", 30), ns["action_fcurves"])
        self.arm.animation_data.action = None
        self._restore(held)

    def _snapshot(self):
        return {pb.name: (pb.location.copy(), pb.rotation_euler.copy()) for pb in self.arm.pose.bones}

    def _restore(self, held):
        for name, (loc, rot) in held.items():
            pb = self.arm.pose.bones[name]
            pb.location, pb.rotation_euler = loc, rot

    def _file_action(self, name, clip, fps, fcurves_of):
        """VW_<name> keyed on every frame 0..N from the file's keys (file_clip_basis), location and rotation of every bone,
        LINEAR: the pose at a whole frame is exactly the file's at t = frame / fps."""
        n = int(round(clip["length"] * fps))
        if name in [a.name[3:] for a in bpy.data.actions if a.name.startswith("VW_")]:
            raise RuntimeError("card clip %s: an action of that name is already loaded" % name)
        act = bpy.data.actions.new("VW_" + name)
        ad = self.arm.animation_data or self.arm.animation_data_create()
        ad.action = act
        prev = {}
        for f in range(n + 1):
            basis = file_clip_basis(self.arm, clip, f, fps)
            for bone, m in basis.items():
                pb = self.arm.pose.bones[bone]
                if pb.rotation_mode != "XYZ":
                    raise RuntimeError("card clip %s: bone %s rotates in %s, not XYZ" % (name, bone, pb.rotation_mode))
                loc, rot, _scale = m.decompose()
                e = rot.to_euler("XYZ", prev[bone]) if bone in prev else rot.to_euler("XYZ")
                prev[bone] = e
                pb.location, pb.rotation_euler = loc, e
                pb.keyframe_insert("location", frame=f)
                pb.keyframe_insert("rotation_euler", frame=f)
        for fc in fcurves_of(act):
            for kp in fc.keyframe_points:
                kp.interpolation = "LINEAR"
        act.frame_range = (0, n)
        act.use_frame_range = True
        act.use_fake_user = True
        act["vw_loop"] = bool(clip.get("loop"))
        act["vw_card_file"] = True
        return act

    def _read(self):
        bpy.context.view_layer.update()
        mw = self.arm.matrix_world
        out = {}
        for part, bone in PART_BONE.items():
            pb = self.arm.pose.bones[bone]
            W = mw @ pb.matrix @ self.arm.data.bones[bone].matrix_local.inverted() @ mw.inverted()
            c = Vector(self.parts[part][1])
            out[part] = np.array(BM_INV @ W @ BM @ Matrix.Translation(c))
        return out

    def set_action(self, clip):
        ad = self.arm.animation_data or self.arm.animation_data_create()
        if self._saved is not None and ad.action is not None and ad.action.get("vw_card_file"):
            # a file clip keys every channel (Root at rest, the Torso and legs carry the HRP's motion): leaving it puts
            # back what the bones held before it, so the next clip sees what it would have seen without it
            self._restore(self._saved)
        self._saved = None
        act = bpy.data.actions["VW_" + clip] if clip else None
        if act is not None and act.get("vw_card_file"):
            self._saved = self._snapshot()
        ad.action = act
        if act is not None and hasattr(ad, "action_slot") and getattr(act, "slots", None) and ad.action_slot is None:
            ad.action_slot = act.slots[0]

    def length(self, clip):
        return int(round(bpy.data.actions["VW_" + clip].frame_range[1]))

    def basis(self, clip, frame):
        self.set_action(clip)
        bpy.context.scene.frame_set(int(frame))
        return {b.name: b.matrix_basis.copy() for b in self.arm.pose.bones}

    def pose(self, clip, frame=0, over=None, mask=None):
        key = (clip, frame, over, tuple(mask) if mask else None)
        if key in self.cache:
            return self.cache[key]
        if clip is None:
            self.set_action(None)
            for pb in self.arm.pose.bones:
                pb.matrix_basis = Matrix.Identity(4)
            out = self._read()
        elif over is None:
            self.set_action(clip)
            bpy.context.scene.frame_set(int(frame))
            out = self._read()
        else:
            base = self.basis(over[0], over[1])
            top = self.basis(clip, frame)
            bones = {JOINT_BONE[j] for j in mask if j in JOINT_BONE} if mask else set(JOINT_BONE.values())
            self.set_action(None)
            for pb in self.arm.pose.bones:
                pb.matrix_basis = top[pb.name] if pb.name in bones else base[pb.name]
            out = self._read()
        if len(self.cache) > 20000:
            self.cache.clear()
        self.cache[key] = out
        return out

    def place(self, ob, part, local_cf, pose):
        ob.matrix_world = BM @ Matrix(pose[part].tolist()) @ Matrix(local_cf.m4().tolist()) @ BM_INV
