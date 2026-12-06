"""Checks the pack in art/anim/clips.json against the real timings and against a saved clips.json. Plain Python:
  python tools/anim/check_pack.py <saved clips.json>

Prints: every old clip byte-identical or not; each new clip's length against the action it decorates; joints it owns; where it starts and ends against the pose it hands over from.
Polish round (ui/CONTRACT-polish.md): the rotation limit on every clip, and that it catches what it must in the saved file; feet against RefSpeed; the crouch clips against Sneak; arms under the Hold layer.
"""
import json
import math
import os
import sys

GAME = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
NEW = json.load(open(os.path.join(GAME, "art", "anim", "clips.json"), encoding="utf-8"))["clips"]
OLD = json.load(open(sys.argv[1], encoding="utf-8"))["clips"] if len(sys.argv) > 1 else None

RS, LS, NECK, ROOT, RH, LH = "Right Shoulder", "Left Shoulder", "Neck", "RootJoint", "Right Hip", "Left Hip"
# clip: (budget seconds or None, what the budget is, joints it must own, joints it must leave alone)
UPPER = {RH, LH}
ROWS = {
    "Swing_1": (0.45, "HitInvulnerability", UPPER),
    "Swing_2": (0.45, "HitInvulnerability", UPPER),
    "Swing_3": (0.45, "HitInvulnerability", UPPER),
    "Swing_Heavy": (0.45, "HitInvulnerability", UPPER),
    "Swing_Single": (0.45, "HitInvulnerability", UPPER),
    "Land_Soft": (None, "", UPPER),
    "Mine_New": (None, "", UPPER | {LS}),
    "Place_Right": (0.16, "Input.PlaceRepeat", UPPER | {LS}),
    "Place_Left": (0.16, "Input.PlaceRepeat", UPPER | {RS}),
    "Eat_Steak": (0.8, "Remote.EatGap", UPPER | {LS}),
    "Eat_Apple": (0.8, "Remote.EatGap", UPPER | {LS}),
    "Bow_Draw_New": (2.55, "Cooldown 3 - slack 0.15 - release 0.3", UPPER),
    "Bow_Release_New": (0.3, "its share of the cooldown", UPPER),
    "Kill_Flex": (None, "", UPPER | {RS}),
    "Keeper_Wave": (None, "", UPPER | {LS}),
    "Keeper_Beckon": (None, "", UPPER | {LS}),
    "Keeper_Nod": (None, "", UPPER | {LS, RS}),
    "Keeper_Shrug": (None, "", UPPER),
    "Keeper_CountCoins": (None, "", UPPER),
    "Keeper_Polish": (None, "", UPPER),
    "Keeper_Hammer": (None, "", UPPER),
    "Jump_New": (0.3, "the old Jump", set()),
}
HAND_OVER = {  # clip: (pose clip, its joints) both ends should land on
    "Swing_1": ("HoldSword", {RS}),
    "Swing_2": ("HoldSword", {RS}),
    "Swing_3": ("HoldSword", {RS}),
    "Swing_Single": ("HoldSword", {RS}),
    "Place_Right": ("HoldBlock", {RS}),
    "Eat_Steak": ("HoldItem", {RS}),
    "Eat_Apple": ("HoldItem", {RS}),
    "Idle_LookAround": ("Idle", {ROOT, NECK, RS, LS}),
    "Idle_Stretch": ("Idle", {ROOT, NECK, RS, LS}),
    "Idle_TapFoot": ("Idle", {ROOT, NECK, RS, LS}),
    "Idle_Scratch": ("Idle", {ROOT, NECK, RS, LS}),
}

# ─── The rotation limit, degrees per frame at 30 fps ─────────────────────────
# TURN_LIMIT: any joint. 45 a frame is 1350 a second: at 30 fps a turn bigger than that isn't seen as a motion, only as a jump from one pose to the next. Run peaks at 21, Sprint at 38.
# ROLL_LIMIT: the shoulders, about the arm's own axis. 15 a frame is a wrist turning over. Beyond it, whatever is in the hand visibly spins; a square arm hides the roll but its prop can't.
TURN_LIMIT = 45.0
ROLL_LIMIT = 15.0
# Only these may differ from the saved file. The keepers play only with Theme.Voxel3D on; Sneak only with Theme.Polish off, where it stands in for Crouch_Idle and Crouch_Walk.
CHANGED_OK = {
    "Keeper_Hammer": "Aiden: the arm spins. It rolled 57 degrees in a frame",
    "Keeper_Beckon": "Aiden: the arm spins. It rolled 65 degrees in a frame",
    "Keeper_Wave": "the same fault, smaller: 21 degrees of roll in a frame, past ROLL_LIMIT, about 30 degrees each way with a hammer in the hand",
    "Sneak": "Aiden 2026-11-10: crouching looks weird. Re-authored with the crouch (pack_clips.py CROUCH_*), so check_crouch keeps holding Crouch_Idle and Crouch_Walk to it",
}
MUST_FAIL_IN_SAVED = ("Keeper_Hammer", "Keeper_Beckon")  # if the saved versions pass, the limit has lost its teeth
# Clips the limit never excuses: the ones this round made to fit it.
NEVER_EXEMPT = ("Keeper_", "Sprint", "Crouch_", "Jump_New", "Fall_New")
_LOCKED = "old clip, byte-identical by contract. "
FAST_TURN = {
    # A strike has to land in the frames the game gives it.
    "Swing": _LOCKED + "the old swing, hit at 0.17 s",
    "Swing_1": _LOCKED + "hit at 0.13 s, because damage lands on the click",
    "Swing_2": _LOCKED + "hit at 0.13 s, because damage lands on the click",
    "Swing_3": _LOCKED + "hit at 0.17 s, because damage lands on the click",
    "Swing_Heavy": _LOCKED + "hit at 0.2 s, a cross thrown from the hips",
    "Swing_Single": "the wind-up: 115 degrees in the 3 frames before a hit at 0.17 s. The cut itself stays under the limit",
    "Mine_New": _LOCKED + "first strike at 0.13 s",
    "Place_Right": _LOCKED + "4 frames, inside PlaceRepeat 0.16 s",
    "Place_Left": _LOCKED + "4 frames, inside PlaceRepeat 0.16 s",
    "Eat_Steak": _LOCKED + "a tearing bite with the hand already at the mouth",
    "Eat_Apple": _LOCKED + "a snap up to the mouth, to fit EatGap 0.8 s",
    "Bow_Release_New": _LOCKED + "the string hand lets go in one frame, empty",
    # Landings, flinches, stumbles: the blow did it, and fast is what it reads as.
    "Land_Hard": _LOCKED + "feet slam, arms driven down in 2 frames",
    "Stumble_Back": _LOCKED + "a blow rocks him back in 2 frames",
    "Void_Flail": _LOCKED + "windmilling arms are a flail",
    "Respawn_Pop": _LOCKED + "arrives folded and springs open",
    "Portal_Dive": _LOCKED + "the launch",
    "Kill_Flex": _LOCKED + "a fist punched up, the free hand",
    # Cutscene and class-card performances, locked, each read on its own strips. They are fast, and some are the keeper fault too: see FAST_ROLL.
    "Cut_LidHeave": _LOCKED + "the lid blows: he's flung back on the burst frame",
    "Cut_Recoil": _LOCKED + "the chest slams down and throws him",
    "Cut_CheerSmall": _LOCKED + "fist pump, cutscene only",
    "Cut_CheerBig": _LOCKED + "launch from a crouch, cutscene only",
    "Class_Forager": _LOCKED + "axe swing on a class card",
    "Class_Tank": _LOCKED + "chest thump on a class card",
    "Class_Miner": _LOCKED + "pick strike on a class card",
    "Class_Knight": _LOCKED + "lunge on a class card",
    "Win_Dance1": _LOCKED + "fist pump, end screen",
    "Win_Dance3": _LOCKED + "hop and spin, end screen",
}
FAST_ROLL = {
    "Swing_1": _LOCKED + "the blade's flat turned to the camera",
    "Swing_2": _LOCKED + "the blade's flat turned to the camera",
    "Swing_3": _LOCKED + "out of the way of his face on the rise. Stays as ToolSwing",
    "Swing_Heavy": _LOCKED + "a cross thrown with the shoulder",
    "Mine_New": _LOCKED + "the strike",
    "Bow_Draw_New": _LOCKED + "the first reach, then none",
    "Bow_Release_New": _LOCKED + "the string hand lets go, empty",
    "Land_Hard": _LOCKED + "arms driven down",
    "Stumble_Back": _LOCKED + "arms thrown forward, one frame",
    "Tumble_Air": _LOCKED + "limbs flung",
    "Void_Flail": _LOCKED + "windmilling arms are a flail",
    "Portal_Dive": _LOCKED + "arms through and overhead on the launch",
    "Kill_Flex": _LOCKED + "the free hand, empty",
    # The keeper fault, not earned, but with nothing in the hand and only in a cutscene, a card or an end screen. Locked. Named so the next pass can find them.
    "Cut_LidHeave": _LOCKED + "NOT EARNED: near straight up, empty hands, one frame of the burst",
    "Cut_Stagger": _LOCKED + "NOT EARNED: arms wheeling, empty hands",
    "Cut_CheerSmall": _LOCKED + "NOT EARNED: the fist pump rolls near straight up, empty hand",
    "Cut_CheerBig": _LOCKED + "NOT EARNED: the star jump rolls near straight up, empty hands",
    "Class_Forager": _LOCKED + "NOT EARNED: class card",
    "Class_Tank": _LOCKED + "NOT EARNED: class card",
    "Class_Miner": _LOCKED + "NOT EARNED: class card",
    "Class_Knight": _LOCKED + "NOT EARNED: class card",
    "Class_Brawler": _LOCKED + "NOT EARNED: class card",
    "Win_Dance1": _LOCKED + "NOT EARNED: fist pumps rolling near straight up, empty hands",
    "Win_Dance3": _LOCKED + "NOT EARNED: empty hands",
}
FOOT_FIT = {"Sprint": 21.0, "Crouch_Walk": 7.0}  # studs a second a foot on the floor must go back
FOOT_TOUCH = 0.12  # studs: a foot this near the floor counts as on it
FOOT_SLACK = 0.2  # how far off that speed a foot on the floor may be, as a fraction
LEG_STUDS = 2.25
CROUCH_LIKE_SNEAK = ("Crouch_Idle", "Crouch_Walk")
UNDER_HOLD = ("Sprint", "Crouch_Walk")
HOLD_POSES = ("HoldSword", "HoldItem", "HoldBlock")
HOLD_WEIGHT = 0.6  # Config.Anim.HoldWeightMoving


def angle(a, b):
    d = abs(sum(x * y for x, y in zip(a, b)))
    s = math.sqrt(max(0.0, sum(x * x for x in a) * sum(y * y for y in b) - d * d))
    return math.degrees(2 * math.atan2(s, d))  # stays accurate on keys rounded to 4 places, unlike acos


def _norm(q):
    n = math.sqrt(sum(c * c for c in q))
    return tuple(c / n for c in q)


def _mul(a, b):
    w1, x1, y1, z1 = a
    w2, x2, y2, z2 = b
    return (w1 * w2 - x1 * x2 - y1 * y2 - z1 * z2, w1 * x2 + x1 * w2 + y1 * z2 - z1 * y2, w1 * y2 - x1 * z2 + y1 * w2 + z1 * x2, w1 * z2 + x1 * y2 - y1 * x2 + z1 * w2)


def _conj(q):
    return (q[0], -q[1], -q[2], -q[3])


def _rot(q, v):
    return _mul(_mul(q, (0.0, v[0], v[1], v[2])), _conj(q))[1:]


def _slerp(a, b, t):
    d = sum(x * y for x, y in zip(a, b))
    if d < 0:
        b, d = tuple(-c for c in b), -d
    if d > 0.9995:
        return _norm(tuple(x + (y - x) * t for x, y in zip(a, b)))
    th = math.acos(d)
    s = math.sin(th)
    return _norm(tuple((math.sin((1 - t) * th) * x + math.sin(t * th) * y) / s for x, y in zip(a, b)))


def frames_of(clip):
    return round(clip["length"] * 30)


def sample(track, n):
    """The track once per 30 fps frame, as AnimationPlayer lerps it: (quaternion, position)."""
    times, quats, poss = track["t"], track["q"], track.get("p")
    out = []
    j = 0
    for f in range(n + 1):
        t = f / 30
        while j < len(times) - 2 and t > times[j + 1] + 1e-6:
            j += 1
        if len(times) == 1 or t <= times[0]:
            a = 0.0
        elif t >= times[-1]:
            j, a = len(times) - 2, 1.0
        else:
            a = (t - times[j]) / (times[j + 1] - times[j])
        if len(times) == 1:
            q, p = tuple(quats[0]), tuple(poss[0]) if poss else (0.0, 0.0, 0.0)
        else:
            q = _slerp(tuple(quats[j]), tuple(quats[j + 1]), a)
            p = tuple(x + (y - x) * a for x, y in zip(poss[j], poss[j + 1])) if poss else (0.0, 0.0, 0.0)
        out.append((_norm(q), p))
    return out


def turn_roll(q0, q1):
    """Degrees between two rotations, and how much of it is roll about the arm: the arm hangs down its own -Y."""
    d = _mul(_conj(q0), q1)
    if d[0] < 0:
        d = tuple(-c for c in d)
    total = math.degrees(2 * math.atan2(math.sqrt(d[1] ** 2 + d[2] ** 2 + d[3] ** 2), d[0]))
    twist = math.degrees(2 * math.atan2(-d[2], d[0]))
    if twist > 180:
        twist -= 360
    elif twist < -180:
        twist += 360
    return total, abs(twist)


def rates(clip):
    """Worst turn of any joint and worst roll of a shoulder, in degrees per frame: (turn, joint, frame), (roll, joint, frame)."""
    n = frames_of(clip)
    worst_t, worst_r = (0.0, "-", 0), (0.0, "-", 0)
    for joint, track in clip["tracks"].items():
        s = sample(track, n)
        for f in range(n):
            t, r = turn_roll(s[f][0], s[f + 1][0])
            if t > worst_t[0]:
                worst_t = (t, joint, f)
            if joint in (RS, LS) and r > worst_r[0]:
                worst_r = (r, joint, f)
    return worst_t, worst_r


def check_rates():
    bad = 0
    print(f"ROTATION LIMIT: turn {TURN_LIMIT:.0f} degrees a frame on any joint, roll {ROLL_LIMIT:.0f} degrees a frame about the arm. {len(NEW)} clips")
    used_t, used_r = set(), set()
    for name, clip in sorted(NEW.items()):
        (t, tj, tf), (r, rj, rf) = rates(clip)
        over_t, over_r = t > TURN_LIMIT, r > ROLL_LIMIT
        never = name.startswith(NEVER_EXEMPT)
        if over_t and name in FAST_TURN and not never:
            used_t.add(name)
        elif over_t:
            print(f"   OVER {name}: turns {t:.1f} a frame, {tj} frame {tf}")
            bad += 1
        if over_r and name in FAST_ROLL and not never:
            used_r.add(name)
        elif over_r:
            print(f"   OVER {name}: rolls {r:.1f} a frame, {rj} frame {rf}")
            bad += 1
    for label, table, used in (("turn", FAST_TURN, used_t), ("roll", FAST_ROLL, used_r)):
        idle = sorted(set(table) - used)
        print(f"   {len(used)} clips excused on {label} by name, each with its reason in this file. Excuses not needed: {idle if idle else 'none'}")
    if OLD:
        for name in sorted(set(MUST_FAIL_IN_SAVED) | set(CHANGED_OK)):
            (t0, _, tf0), (r0, _, rf0) = rates(OLD[name])
            (t1, _, tf1), (r1, _, rf1) = rates(NEW[name])
            old_fails = t0 > TURN_LIMIT or r0 > ROLL_LIMIT
            new_passes = t1 <= TURN_LIMIT and r1 <= ROLL_LIMIT
            print(f"   PROOF {name:14s} saved turn {t0:5.1f} (frame {tf0}) roll {r0:5.1f} (frame {rf0}) {'fails' if old_fails else 'PASSES'}; now turn {t1:5.1f} (frame {tf1}) roll {r1:5.1f} (frame {rf1}) {'passes' if new_passes else 'FAILS'}")
            bad += not new_passes
            bad += name in MUST_FAIL_IN_SAVED and not old_fails
    return bad


def check_feet():
    bad = 0
    for name, speed in FOOT_FIT.items():
        clip = NEW[name]
        n = frames_of(clip)
        tips = {}
        for joint in (RH, LH):
            tips[joint] = []
            for q, p in sample(clip["tracks"][joint], n):
                d = _rot(q, (0.0, -LEG_STUDS, 0.0))
                tips[joint].append((LEG_STUDS + p[1] + d[1], -(p[2] + d[2])))
        speeds, touching, passing = [], 0, 0
        low = min(h for joint in tips for h, _ in tips[joint])
        for f in range(n):
            on = [joint for joint in tips if tips[joint][f][0] <= FOOT_TOUCH]
            touching += bool(on)
            for joint in on:
                if tips[joint][f + 1][0] <= FOOT_TOUCH:
                    v = (tips[joint][f][1] - tips[joint][f + 1][1]) * 30
                    if v > 0:
                        speeds.append(v)
                    else:
                        passing += 1  # the other leg swinging through: a rigid leg has no knee to lift it clear
        flight = n - touching
        if speeds:
            fast, slow = max(speeds), min(speeds)
            ok = slow >= speed * (1 - FOOT_SLACK) and fast <= speed * (1 + FOOT_SLACK)
        else:
            fast = slow = 0.0
            ok = False
        print(f"FEET {name}: a foot near the floor on {touching} of {n} frames, none on {flight}. Planted, it goes back at {slow:.1f} to {fast:.1f} studs/s, against {speed:.0f}. A swinging foot brushes past it on {passing} frames. Deepest through the floor {max(0.0, -low):.2f} studs{'' if ok else ' <-- check'}")
        bad += not ok
    return bad


def check_crouch():
    bad = 0
    ref = NEW["Sneak"]["tracks"]
    for name in CROUCH_LIKE_SNEAK:
        tracks = NEW[name]["tracks"]
        a = angle(tracks[ROOT]["q"][0], ref[ROOT]["q"][0])
        b = angle(tracks[NECK]["q"][0], ref[NECK]["q"][0])
        d = max(abs(x - y) for x, y in zip(tracks[ROOT]["p"][0], ref[ROOT]["p"][0]))
        flag = a > 2.5 or b > 2.5 or d > 0.06
        print(f"SNEAK {name}: chest {a:.1f} deg and {d:.3f} studs off Sneak's, head {b:.1f} deg{' <-- check' if flag else ''}")
        bad += flag
    return bad


def check_under_hold():
    bad = 0
    for name in UNDER_HOLD:
        clip = NEW[name]
        n = frames_of(clip)
        base = sample(clip["tracks"][RS], n)
        for pose in HOLD_POSES:
            q_hold = _norm(tuple(NEW[pose]["tracks"][RS]["q"][0]))
            mix = [_slerp(q, q_hold, HOLD_WEIGHT) for q, _ in base]
            t = max(turn_roll(mix[f], mix[f + 1])[0] for f in range(n))
            r = max(turn_roll(mix[f], mix[f + 1])[1] for f in range(n))
            pitches = []
            for q in mix:
                d = _rot(q, (0.0, -1.0, 0.0))
                pitches.append(math.degrees(math.atan2(-d[2], -d[1])))
            flag = t > TURN_LIMIT or r > ROLL_LIMIT
            print(f"HOLD {name} under {pose} at {HOLD_WEIGHT}: right arm {min(pitches):+.0f} to {max(pitches):+.0f} degrees forward of hanging, turn {t:.1f} a frame, roll {r:.1f}{' <-- check' if flag else ''}")
            bad += flag
    return bad


def main():
    bad = 0
    if OLD:
        same = [k for k in OLD if json.dumps(OLD[k], sort_keys=True) == json.dumps(NEW.get(k), sort_keys=True)]
        diff = [k for k in OLD if k not in same]
        print(f"OLD CLIPS: {len(OLD)}, identical {len(same)}, differ {diff}")
        for k in diff:
            if k in CHANGED_OK:
                print(f"   allowed {k}: {CHANGED_OK[k]}")
            else:
                print(f"   NOT ALLOWED {k}")
                bad += 1
    added = [k for k in NEW if not OLD or k not in OLD]
    print(f"NEW CLIPS: {len(added)}")
    total = 0
    changed = [k for k in CHANGED_OK if OLD and json.dumps(OLD[k], sort_keys=True) != json.dumps(NEW.get(k), sort_keys=True)]
    for k in sorted(added) + sorted(changed):
        c = NEW[k]
        size = len(json.dumps(c, separators=(",", ":")))
        total += size if k in added else 0
        row = ROWS.get(k)
        note = "" if k in added else " (changed)"
        if row:
            budget, what, forbidden = row
            if budget is not None:
                ok = c["length"] <= budget + 1e-6
                note += f" budget {budget} ({what}) {'ok' if ok else 'OVER'}"
                bad += not ok
            touched = forbidden & set(c["tracks"])
            if touched:
                note += f" TOUCHES {sorted(touched)}"
                bad += 1
        print(f"{k:18s} {c['length']:6.3f}s loop={str(c['loop']):5s} joints={len(c['tracks'])} keys={sum(len(t['t']) for t in c['tracks'].values()):4d} bytes={size:6d}{note}")
        if c["loop"]:
            for j, t in c["tracks"].items():
                a = angle(t["q"][0], t["q"][-1])
                if a > 1.0:
                    print(f"   LOOP {k}/{j} ends differ {a:.1f} deg")
                    bad += 1
    print("new clip json bytes:", total)
    for k, (pose, joints) in HAND_OVER.items():
        for j in sorted(joints):
            ref = NEW[pose]["tracks"].get(j)
            t = NEW[k]["tracks"].get(j)
            q0 = ref["q"][0] if ref else [1, 0, 0, 0]
            if not t:
                continue
            a, b = angle(t["q"][0], q0), angle(t["q"][-1], q0)
            flag = " <-- check" if a > 2.5 or b > 2.5 else ""
            print(f"HAND OVER {k}/{j} vs {pose}: start {a:.1f} deg, end {b:.1f} deg{flag}")
            bad += bool(flag)
    bad += check_rates()
    bad += check_feet()
    bad += check_crouch()
    bad += check_under_hold()
    print("PROBLEMS:", bad)


main()
