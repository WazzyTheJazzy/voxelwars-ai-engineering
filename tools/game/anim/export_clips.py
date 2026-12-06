"""VoxelWars clip exporter (run inside Blender through the Blender MCP, after author_clips.py).

Implements architecture-fidelity.md section 7 step 3. For every VW_<Clip> action and every frame f in 0..N at 30 fps:
  F_b = B_b @ basis_b @ B_b^-1        (bone delta in armature space, about its head; B_b = bone.matrix_local)
  X_b = T(-p_b) @ G @ F_b @ T(p_b)    (Motor6D Transform about the pivot p_b = bone head; G = F_Root for the
                                       HRP children Torso/RightLeg/LeftLeg, identity for children of Torso)
Mapped to Roblox: vectors (x, y, z)_B -> (-x, z, y)_R with positions x 3 studs per block;
quaternions (w, x, y, z)_B -> (w, -x, z, y)_R. Keys whose linear interpolation stays within 0.25 deg and
0.005 stud are dropped (first and last kept). Writes art/anim/clips.json and per-clip contact sheets.
"""
import bpy, json, math, os, datetime
from mathutils import Matrix, Vector

GAME = r"C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars"
OUT_JSON = os.path.join(GAME, "art", "anim", "clips.json")
PREVIEW_DIR = os.path.join(GAME, "art", "anim", "previews")
STUDS_PER_BLOCK = 3.0
FPS = 30
JOINT = {"Torso": "RootJoint", "Head": "Neck", "RightArm": "Right Shoulder", "LeftArm": "Left Shoulder",
         "RightLeg": "Right Hip", "LeftLeg": "Left Hip"}
HRP_CHILDREN = ("Torso", "RightLeg", "LeftLeg")
ROT_TOL = math.radians(0.25)
POS_TOL = 0.005
NEW_CLIP_PREFIXES = ("Cut_", "Class_", "Swing_", "Land_", "Stumble_", "Tumble_", "Void_", "Mine_", "Place_", "Eat_", "Bow_", "Respawn_", "Win_", "Lose_", "Kill_", "Idle_", "Portal_", "Keeper_", "Sprint", "Crouch_", "Jump_New", "Fall_New")
NEW_ROT_TOL = math.radians(0.6)
NEW_POS_TOL = 0.012


def to_roblox_quat(q):
    return (q.w, -q.x, q.z, q.y)


def to_roblox_vec(v):
    return (-v.x * STUDS_PER_BLOCK, v.z * STUDS_PER_BLOCK, v.y * STUDS_PER_BLOCK)


def sample(rig, frame):
    scn = bpy.context.scene
    scn.frame_set(frame)
    bpy.context.view_layer.update()
    deltas = {}
    for pb in rig.pose.bones:
        B = pb.bone.matrix_local
        deltas[pb.name] = B @ pb.matrix_basis @ B.inverted()
    out = {}
    for bone, joint in JOINT.items():
        p = rig.data.bones[bone].head_local
        G = deltas["Root"] if bone in HRP_CHILDREN else Matrix.Identity(4)
        X = Matrix.Translation(-p) @ G @ deltas[bone] @ Matrix.Translation(p)
        loc, rot, _ = X.decompose()
        out[joint] = (rot, loc)
    return out


def quat_angle(a, b):
    # 2*atan2(|a x b|, |a . b|) stays accurate near 0, unlike acos of a dot product
    d = abs(sum(x * y for x, y in zip(a, b)))
    s = math.sqrt(max(0.0, sum(x * x for x in a) * sum(y * y for y in b) - d * d))
    return 2 * math.atan2(s, d)


def slerp(a, b, t):
    from mathutils import Quaternion
    return tuple(Quaternion(a).slerp(Quaternion(b), t))


def reduce_track(times, quats, poss):
    keep = [0]
    for i in range(1, len(times) - 1):
        j = keep[-1]
        k = i + 1
        t = (times[i] - times[j]) / (times[k] - times[j])
        q_lin = slerp(quats[j], quats[k], t)
        p_lin = tuple(poss[j][c] + (poss[k][c] - poss[j][c]) * t for c in range(3))
        if quat_angle(q_lin, quats[i]) > ROT_TOL or max(abs(p_lin[c] - poss[i][c]) for c in range(3)) > POS_TOL:
            keep.append(i)
    keep.append(len(times) - 1)
    return keep


def reduce_strict(times, quats, poss, rot_tol, pos_tol):
    """For the Cut_ and Class_ clips: a key goes only if the line it would leave fits every frame it spans. reduce_track
    checks one frame at a time, so a slow curve can melt away under it; the older clips keep it so they stay as they are."""
    n = len(times)
    keep = [0]
    j = 0
    while j < n - 1:
        best = j + 1
        for k in range(j + 2, n):
            fits = True
            for i in range(j + 1, k):
                t = (times[i] - times[j]) / (times[k] - times[j])
                q_lin = slerp(quats[j], quats[k], t)
                p_lin = tuple(poss[j][c] + (poss[k][c] - poss[j][c]) * t for c in range(3))
                if quat_angle(q_lin, quats[i]) > rot_tol or max(abs(p_lin[c] - poss[i][c]) for c in range(3)) > pos_tol:
                    fits = False
                    break
            if not fits:
                break
            best = k
        keep.append(best)
        j = best
    return keep


def export():
    rig = bpy.data.objects["VW_MC_Rig"]
    clips = {}
    warnings = []
    for act in sorted((a for a in bpy.data.actions if a.name.startswith("VW_")), key=lambda a: a.name):
        name = act.name[3:]
        for pb in rig.pose.bones:
            pb.rotation_euler = (0, 0, 0)
            pb.location = (0, 0, 0)
        rig.animation_data.action = act
        n = int(act.frame_range[1])
        loop = bool(act.get("vw_loop", False))
        owned = act.get("vw_joints")  # the pack's clips name their joints, so the layer below keeps the others
        owned = owned.split(",") if owned else None
        frames = [sample(rig, f) for f in range(0, n + 1)]
        tracks = {}
        for joint in JOINT.values():
            if owned and joint not in owned:
                continue
            times = [round(f / FPS, 4) for f in range(0, n + 1)]
            quats = [tuple(to_roblox_quat(fr[joint][0])) for fr in frames]
            poss = [tuple(to_roblox_vec(fr[joint][1])) for fr in frames]
            if all(quat_angle(q, (1, 0, 0, 0)) < ROT_TOL for q in quats) and all(max(map(abs, p)) < POS_TOL for p in poss):
                continue  # joint untouched by this clip
            if name.startswith(NEW_CLIP_PREFIXES):
                keep = reduce_strict(times, quats, poss, NEW_ROT_TOL, NEW_POS_TOL)
            else:
                keep = reduce_track(times, quats, poss)
            tr = {"t": [times[i] for i in keep], "q": [[round(c, 4) for c in quats[i]] for i in keep]}
            if any(max(map(abs, poss[i])) >= POS_TOL for i in keep):
                tr["p"] = [[round(c, 4) for c in poss[i]] for i in keep]
            if loop and quat_angle(quats[0], quats[-1]) > math.radians(0.5):
                warnings.append(f"{name}/{joint}: loop ends differ by {math.degrees(quat_angle(quats[0], quats[-1])):.2f} deg")
            tracks[joint] = tr
        clips[name] = {"length": round(n / FPS, 4), "loop": loop, "tracks": tracks, "events": []}
    doc = {"format": "vw-anim-1", "fps": FPS, "source": "vw_anim.blend (tools/anim/author_clips.py)",
           "exported": datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds"), "clips": clips}
    os.makedirs(os.path.dirname(OUT_JSON), exist_ok=True)
    with open(OUT_JSON, "w", encoding="utf-8") as f:
        json.dump(doc, f, separators=(",", ":"))
    return {"clips": len(clips), "bytes": os.path.getsize(OUT_JSON), "warnings": warnings}


def previews():
    """6-frame contact strip per clip for the look pass (needs PIL inside Blender; skipped if missing)."""
    scn = bpy.context.scene
    rig = bpy.data.objects["VW_MC_Rig"]
    os.makedirs(PREVIEW_DIR, exist_ok=True)
    scn.render.resolution_x = scn.render.resolution_y = 256
    made = []
    for act in (a for a in bpy.data.actions if a.name.startswith("VW_")):
        rig.animation_data.action = act
        n = int(act.frame_range[1])
        for i in range(6):
            for pb in rig.pose.bones:
                pb.rotation_euler = (0, 0, 0)
                pb.location = (0, 0, 0)
            scn.frame_set(round(n * i / 5))
            scn.render.filepath = os.path.join(PREVIEW_DIR, f"{act.name[3:]}_{i}.png")
            bpy.ops.render.render(write_still=True)
        made.append(act.name[3:])
    return made


# ─── VW_ANIM_CARD=1: the card clips to art/anim/card-clips.json (architecture-gear.md REVISION 2 section 3) ─────────
# Runs after author_clips.py in the same mode, which baked the card clips (act["vw_card"] = their base clip) and a rebake
# of each base (act["vw_card_proof"]) in memory. export() above never runs in this mode, so clips.json is never written.
# Each clip goes through export()'s own sampling, axes and key thinning, so AnimationDataCard holds the same format and
# the same tolerances as AnimationData. The proof (printed as one JSON line, CARD EXPORT {...}):
#   rebake: the base clip rebaked here exports to exactly the tracks clips.json holds for it (the recipe is the author's);
#   untouched: every track of the card clip but the Left Shoulder equals that base clip's track in clips.json;
#   thinning: the card clip's kept keys, interpolated as AnimationPlayer does (CFrame:Lerp: slerp Q, lerp P), stay within
#             the export tolerance of the dense bake at every frame.
CARD_JSON = os.path.join(GAME, "art", "anim", "card-clips.json")
CARD_ARM = "Left Shoulder"


def export_action(rig, act):
    """export()'s per-clip body for one action: (clip entry, dense samples per joint)."""
    name = act.name[3:]
    for pb in rig.pose.bones:
        pb.rotation_euler = (0, 0, 0)
        pb.location = (0, 0, 0)
    ad = rig.animation_data
    ad.action = act
    if hasattr(ad, "action_slot") and getattr(act, "slots", None) and ad.action_slot is None:
        ad.action_slot = act.slots[0]
    n = int(act.frame_range[1])
    loop = bool(act.get("vw_loop", False))
    frames = [sample(rig, f) for f in range(0, n + 1)]
    tracks, dense, warnings = {}, {}, []
    for joint in JOINT.values():
        times = [round(f / FPS, 4) for f in range(0, n + 1)]
        quats = [tuple(to_roblox_quat(fr[joint][0])) for fr in frames]
        poss = [tuple(to_roblox_vec(fr[joint][1])) for fr in frames]
        dense[joint] = (times, quats, poss)
        if all(quat_angle(q, (1, 0, 0, 0)) < ROT_TOL for q in quats) and all(max(map(abs, p)) < POS_TOL for p in poss):
            continue
        if name.startswith(NEW_CLIP_PREFIXES):
            keep = reduce_strict(times, quats, poss, NEW_ROT_TOL, NEW_POS_TOL)
        else:
            keep = reduce_track(times, quats, poss)
        tr = {"t": [times[i] for i in keep], "q": [[round(c, 4) for c in quats[i]] for i in keep]}
        if any(max(map(abs, poss[i])) >= POS_TOL for i in keep):
            tr["p"] = [[round(c, 4) for c in poss[i]] for i in keep]
        if loop and quat_angle(quats[0], quats[-1]) > math.radians(0.5):
            warnings.append(f"{name}/{joint}: loop ends differ by {math.degrees(quat_angle(quats[0], quats[-1])):.2f} deg")
        tracks[joint] = tr
    return {"length": round(n / FPS, 4), "loop": loop, "tracks": tracks, "events": []}, dense, warnings


def track_at(tr, t):
    """AnimationPlayer.trackAt: clamped at the ends, else CFrame:Lerp between the two keys around t."""
    from mathutils import Quaternion
    ts = tr["t"]
    ps = tr.get("p") or [[0, 0, 0]] * len(ts)
    if t <= ts[0]:
        return tuple(tr["q"][0]), tuple(ps[0])
    if t >= ts[-1]:
        return tuple(tr["q"][-1]), tuple(ps[-1])
    hi = next(i for i in range(1, len(ts)) if ts[i] > t)
    lo = hi - 1
    a = (t - ts[lo]) / (ts[hi] - ts[lo])
    q = tuple(Quaternion(tr["q"][lo]).slerp(Quaternion(tr["q"][hi]), a))
    return q, tuple(ps[lo][c] + (ps[hi][c] - ps[lo][c]) * a for c in range(3))


def export_card():
    if bpy.data.filepath:
        raise RuntimeError("VW_ANIM_CARD: a .blend is open (%s); run author_clips.py with VW_ANIM_CARD=1 first" % bpy.data.filepath)
    rig = bpy.data.objects["VW_MC_Rig"]
    cards = sorted((a for a in bpy.data.actions if a.get("vw_card")), key=lambda a: a.name)
    if not cards:
        raise RuntimeError("VW_ANIM_CARD: no card clip baked (run author_clips.py with VW_ANIM_CARD=1 first)")
    stored = json.load(open(OUT_JSON, encoding="utf-8"))["clips"]
    clips, proof, warnings = {}, {}, []
    for act in cards:
        name, base = act.name[3:], act["vw_card"]
        entry, dense, warn = export_action(rig, act)
        warnings += warn
        rebake, _d, _w = export_action(rig, bpy.data.actions["VW_" + base + "__rebake"])
        row = {"base": base, "changedKeys": act.get("vw_card_changed")}
        row["rebakeEqualsClipsJson"] = rebake == stored[base]
        row["untouchedJoints"] = {j: entry["tracks"].get(j) == stored[base]["tracks"].get(j) for j in JOINT.values() if j != CARD_ARM}
        row["armDiffers"] = entry["tracks"].get(CARD_ARM) != stored[base]["tracks"].get(CARD_ARM)
        worst_deg = worst_pos = 0.0
        for joint, (times, quats, poss) in dense.items():
            tr = entry["tracks"].get(joint) or {"t": [0.0], "q": [[1, 0, 0, 0]]}
            for t, q, p in zip(times, quats, poss):
                q2, p2 = track_at(tr, t)
                worst_deg = max(worst_deg, math.degrees(quat_angle(q, q2)))
                worst_pos = max(worst_pos, max(abs(p[c] - p2[c]) for c in range(3)))
        row["thinning"] = {"maxDeg": round(worst_deg, 4), "maxStud": round(worst_pos, 4), "tolDeg": round(math.degrees(NEW_ROT_TOL), 3),
                           "tolStud": NEW_POS_TOL, "keys": {j: len(tr["t"]) for j, tr in entry["tracks"].items()}}
        row["pass"] = (row["rebakeEqualsClipsJson"] and all(row["untouchedJoints"].values()) and row["armDiffers"]
                       and worst_deg <= math.degrees(NEW_ROT_TOL) + 0.02 and worst_pos <= NEW_POS_TOL + 0.0002)
        clips[name] = entry
        proof[name] = row
    if not all(r["pass"] for r in proof.values()):
        raise RuntimeError("VW_ANIM_CARD: proof failed, card-clips.json not written: %s" % json.dumps(proof))
    doc = {"format": "vw-anim-1", "fps": FPS, "source": "tools/anim/author_clips.py VW_ANIM_CARD=1 (in memory; vw_anim.blend is never written)",
           "clips": clips}
    with open(CARD_JSON, "w", encoding="utf-8") as f:
        json.dump(doc, f, separators=(",", ":"))
    out = {"clips": sorted(clips), "bytes": os.path.getsize(CARD_JSON), "warnings": warnings, "proof": proof}
    print("CARD EXPORT " + json.dumps(out), flush=True)
    return out


summary = export_card() if os.environ.get("VW_ANIM_CARD") else export()
