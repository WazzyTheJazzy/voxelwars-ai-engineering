"""VoxelWars slice 3: the animation pack (ui/CONTRACT-voxel3d.md section 9). Loaded by author_clips.py, which bakes these keys.

Same pose keys as the Cut_ and Class_ clips: (frame, ease, {channel: value}) in character space, baked to one key per frame:
  hip (r, f, u) px, yaw deg, rf and lf (r, f, lift) px, T and H (forward, turn left, lean right) deg, ra and la D(out, fwd, up) or AIM(r, f, u).
Two additions for this pack:
  TW(out, fwd, up, deg)    an arm direction plus a twist about the arm: hold poses that have one, and pointing what the hand holds
  body (pitch, turn, roll) deg, about the hips: the whole body, feet included. A spin or a dive; yaw turns the hips over planted feet
Added for the polish round:
  to (r, f, u) px          the torso on the hips, legs left where they are, so a crouch's drop stays the same whatever the rigid legs are doing
  PLANE, HINGE             arm keys that are one hinge between them, so the arm cannot roll. tools/anim/check_pack.py holds every clip to a limit on turn and roll

The last argument of add() names the joints a clip owns. The others are left out of the data, so the layer below keeps them: UPPER clips never
touch the legs and work while walking and running. Real timings sit next to each clip; tools/anim/check_pack.py checks them.

The old 45 degree sword grip (Config.Inventory.HeldGrips.Sword) keeps the blade forward and up from the fist. Under it the tip stays about 10 px
from the shoulder, roughly at right angles to the arm, which is why these swings go by where the arm and the chest go.
"""
import math

RS, LS, NECK, ROOT, RH, LH = "Right Shoulder", "Left Shoulder", "Neck", "RootJoint", "Right Hip", "Left Hip"
ALL = (ROOT, NECK, RS, LS, RH, LH)
UPPER = (ROOT, NECK, RS, LS)
RIGHT_UP = (ROOT, NECK, RS)
LEFT_UP = (ROOT, NECK, LS)
BOW = (ROOT, NECK, RS, LS)


def D(out, fwd, up):
    return ("dir", out, fwd, up)


def TW(out, fwd, up, deg):
    return ("dir", out, fwd, up, deg)


def AIM(r, f, u):
    return ("aim", r, f, u)


def BLADE(out, fwd, up, p_out, p_fwd, p_up):
    """The right arm along (out, fwd, up), twisted so the side of the hand that faces forward on a hanging arm faces (p_out, p_fwd, p_up) as nearly as it can.
    Under the sword's grip the blade runs 45 degrees between that side and the shoulder, so this says where the blade goes."""
    n = math.sqrt(out * out + fwd * fwd + up * up)
    a = (out / n, fwd / n, up / n)
    d = (p_out, p_fwd, p_up)
    k = sum(x * y for x, y in zip(a, d))
    p = [x - k * y for x, y in zip(d, a)]
    m = math.sqrt(sum(x * x for x in p))
    p = [x / m for x in p]
    s = (a[0], a[1], a[2] - 1)  # the arm's direction plus "down"
    t = sum(x * y for x, y in zip(p, s)) / (1 - a[2])
    v = [x - t * y for x, y in zip(p, s)]
    return TW(out, fwd, up, math.degrees(math.atan2(v[0], v[1])))


def _unit(v):
    n = math.sqrt(sum(c * c for c in v))
    return tuple(c / n for c in v)


def _cross(a, b):
    return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


def _dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def _turn(v, axis, deg):
    """v turned about the unit axis, in (out, fwd, up), the right arm's own space."""
    c, s = math.cos(math.radians(deg)), math.sin(math.radians(deg))
    k, d = _cross(axis, v), _dot(axis, v)
    return tuple(v[i] * c + k[i] * s + axis[i] * d * (1 - c) for i in range(3))


def PLANE(psi, elev, twist=None):
    """The right arm elev degrees above level, in the upright plane psi degrees from straight ahead toward his outside. D's shortest arc from a hanging arm turns about a level axis at right
    angles to that plane, so every key on one psi is the same hinge and the arm cannot roll between them, however high it goes. Change psi near straight up and it spins: that was the keeper fault."""
    a = (math.sin(math.radians(psi)) * math.cos(math.radians(elev)), math.cos(math.radians(psi)) * math.cos(math.radians(elev)), math.sin(math.radians(elev)))
    return D(*a) if twist is None else TW(a[0], a[1], a[2], twist)


def HINGE(a0, a1, frac, lead=None):
    """A key on the one rotation that takes the arm from a0 to a1: frac 0 at a0, 1 at a1, and past either end. With lead, the side of the hand that faces forward on a hanging arm starts out facing
    lead (made square to the arm). Without it, it starts where D would leave it. Either way it never rolls about the arm along the way."""
    a0, a1 = _unit(a0), _unit(a1)
    n = _unit(_cross(a0, a1))
    total = math.degrees(math.atan2(_dot(_cross(a0, a1), n), _dot(a0, a1)))
    if lead is None:
        down = (0, 0, -1)
        k = _unit(_cross(down, a0))
        p0 = _turn((0, 1, 0), k, math.degrees(math.acos(_dot(down, a0))))
    else:
        k = _dot(lead, a0)
        p0 = _unit(tuple(lead[i] - k * a0[i] for i in range(3)))
    a, p = _turn(a0, n, total * frac), _turn(p0, n, total * frac)
    return BLADE(a[0], a[1], a[2], p[0], p[1], p[2])


def legs_at(right, left, z, hr=0.0, hf=0.0, yaw=0.0):
    """Keys for two rigid legs in one line. right and left are (out, forward, lift) px, where that foot should point to from under its own hip, with the hips z px off their standing height. A rigid
    leg can't reach both a foot and a hip height, so the legs aim at their feet from the hips as given: a foot that is too near goes a little through the floor and one too far hangs off it."""
    cy, sy = math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
    h = 12.0 + z
    hips = ((hr + 2 * cy, hf + 2 * sy, 1), (hr - 2 * cy, hf - 2 * sy, -1))
    rays = []
    for foot in (right, left):
        rad = math.hypot(foot[0], foot[1])
        rays.append((foot, rad, math.atan2(rad, h - foot[2])))
    high = 12.0 * math.cos(max(r[2] for r in rays))
    out = []
    for (foot, rad, th), (hip_r, hip_f, side) in zip(rays, hips):
        reach = 12.0 * math.sin(th)
        kr, kf = (foot[0] / rad, foot[1] / rad) if rad > 1e-6 else (0.0, 0.0)
        out.append((hip_r + side * reach * kr, hip_f + reach * kf, high - 12.0 * math.cos(th)))
    return {"rf": out[0], "lf": out[1], "hip": (hr, hf, h - high), "yaw": yaw}


# The hammer's grip, Prop_Hammer on the Right Arm, for MetaConfig.KeeperProps: prop.CFrame = Arm.CFrame * C0. With the old grip the handle lay along the shoulder's hinge, so raising the arm spun the
# hammer about its own handle and only a big twist of the arm could stand it up. Here the handle runs in the plane the arm swings in, tilted HAMMER_TILT degrees from square to the arm toward the fist
# and HAMMER_ACROSS degrees in across his body, striking face leading. Raising the arm is enough to stand the head up, and no key twists anything to do it.
HAMMER_TILT = 62.0
HAMMER_ACROSS = 10.0
HAMMER_FIST = (0.0, -0.8437, 0.0)  # where the handle goes through the hand, as the old grip had it
HAMMER_TO_CENTRE = 0.75  # studs along the handle from there to the prop's centre, the same mesh and the same pivot


def hammer_c0():
    t, g = math.radians(HAMMER_TILT), math.radians(HAMMER_ACROSS)
    y = (-math.sin(g), -math.cos(g) * math.sin(t), -math.cos(g) * math.cos(t))
    k = y[0]
    x = _unit((1 - k * y[0], -k * y[1], -k * y[2]))
    z = _cross(x, y)
    p = tuple(HAMMER_FIST[i] + HAMMER_TO_CENTRE * y[i] for i in range(3))
    return tuple(round(c, 4) for c in (p[0], p[1], p[2], x[0], y[0], z[0], x[1], y[1], z[1], x[2], y[2], z[2]))


# The poses other clips hand over from, as the old clips hold them.
IDLE = D(0.0523, 0, -0.9986)  # Idle frame 0: both arms 3 degrees out
HOLD_SWORD = D(0.126, 0.423, -0.897)
HOLD_ITEM = D(0, 0.342, -0.94)
HOLD_BLOCK = D(0, 0.5, -0.866)
HOLD_BOW_R = TW(0.0049, 0.9994, -0.0346, -8)
HOLD_BOW_L = TW(0, 1, 0, 28)
HOLD_BOW_H = (0, 0, -6)
FEET = {"rf": (2, 0, 0), "lf": (-2, 0, 0)}
STILL = {"hip": (0, 0, 0), "yaw": 0, "T": (0, 0, 0), "H": (0, 0, 0)}
IDLE_POSE = dict(STILL, ra=IDLE, la=IDLE, **FEET)

# The crouch (Crouch_Idle, Crouch_Walk). author_clips.py's Sneak table repeats these numbers and check_pack.check_crouch holds the two clips to it. It is Minecraft's sneak, which
# a voxel player knows: the chest leans from the neck, not from the hips, so the head stays over his feet's origin and only sinks; the head stays level; the arms lie along the
# chest; the legs stand straight and together behind him. (Minecraft: 0.5 rad of lean about the neck, legs 4 px back, arms 0.1 rad off the chest, the top half about 3 px down.)
CROUCH_TILT = 24.0  # degrees the chest leans forward
CROUCH_DROP = 3.0  # px the neck sinks, and the head and shoulders with it
CROUCH_BACK = 4.5  # px the legs stand behind the neck, straight and together
CROUCH_ARM = 4.0  # degrees the arms hang forward of the chest's own line. 0 is along it; in the world they point down and back, as the chest's lower end does
CROUCH_ARM_OUT = 0.04
NECK_PX = 24.0  # px, the top of the torso standing


def torso_top(t):
    """Where the top of the torso (the neck) sits from its bottom, (r, f, u) px, under a T key (x, y, z) degrees: Blender's XYZ Euler on the Torso bone, whose own axes are X = his left,
    Y = up, Z = forward. The RootJoint turns the torso about its bottom."""
    x, y, z = (math.radians(a) for a in t)
    v = (0.0, 12.0 * math.cos(x), 12.0 * math.sin(x))
    v = (v[0] * math.cos(y) + v[2] * math.sin(y), v[1], -v[0] * math.sin(y) + v[2] * math.cos(y))
    v = (v[0] * math.cos(z) - v[1] * math.sin(z), v[0] * math.sin(z) + v[1] * math.cos(z), v[2])
    return (-v[0], v[2], v[1])


def crouch_to(t, neck, root):
    """The "to" key that puts the top of a torso turned by t at neck, (r, f, u) px in his own space, when Root stands at root (hip r and f, and its height): a turn about the neck,
    on the one joint a rigid torso has, at its bottom. Root must not be yawed."""
    top = torso_top(t)
    return tuple(neck[i] - top[i] - root[i] - (12.0 if i == 2 else 0.0) for i in range(3))


def arm_at(deg, out):
    """An arm deg degrees forward of the chest's line, out to the side by out."""
    return D(out, math.sin(math.radians(deg)), -math.cos(math.radians(deg)))


def pack_clips(bake):
    made = []

    def add(name, frames, loop, keys, lag=None, joints=ALL):
        if not loop and lag:
            # A lagging channel has to land early, or the clip ends short of the pose it hands over to.
            shifted = []
            for fr, ease, pose in keys:
                if fr != frames:
                    shifted.append((fr, ease, pose))
                    continue
                for c, val in pose.items():
                    shifted.append((frames - math.ceil(lag.get(c, 0)), ease, {c: val}))
            keys = shifted
        made.append((name, bake(keys, frames, loop, lag), frames, loop, joints))

    # ─── Combat ──────────────────────────────────────────────────────────
    # Swords have no cooldown of their own: Items gives them Damage only, Interact fires on every click, the server allows 12 attacks a second, a victim
    # ignores melee for 0.45 s after a hit and bots swing every 0.6 s. Damage lands on the click, so the hit frame is early: 0.13 to 0.17 s, about
    # when the hit comes back from the server. 0.4 s is what the old Swing takes. All three start and end on HoldSword's arm with the chest square.
    guard = {"T": (0, 0, 0), "H": (0, 0, 0), "ra": HOLD_SWORD, "la": IDLE}

    # ---- Swing_1, 0.4 s, hit 0.13 s: down and to his right. Coils left with the hand high across him, then the chest drives through ----
    add("Swing_1", 12, False, [
        (0, "in", guard),
        (2, "in", {"T": (-5, 24, -5), "H": (-3, -18, 3), "ra": D(-0.3, 0.6, 0.74), "la": D(0.4, -0.3, -0.87)}),
        (4, "out", {"T": (11, -24, 6), "H": (5, 14, -2), "ra": BLADE(0.52, 0.38, -0.76, 1, 0.2, -0.1), "la": D(0.12, 0.62, -0.78)}),
        (6, "io", {"T": (14, -30, 7), "H": (6, 18, -3), "ra": BLADE(0.62, 0.22, -0.75, 1, 0.1, -0.2), "la": D(0.05, 0.72, -0.68)}),
        (9, "io", {"T": (6, -9, 2), "H": (3, 6, -1), "ra": BLADE(0.3, 0.4, -0.86, 0.7, 0.7, 0), "la": D(0.1, 0.25, -0.96)}),
        (12, "lin", guard),
    ], lag={"H": 1, "la": 1}, joints=UPPER)

    # ---- Swing_2, 0.4 s, hit 0.13 s: up and to his left, the cut coming back. Drops low on his right, then the chest turns and opens and the hand rises out to the side, so the
    # blade sweeps up and left over his right shoulder ahead of the hand. In front of him the body hides it from behind; across his face this grip points it at his own head ----
    add("Swing_2", 12, False, [
        (0, "in", guard),
        (2, "in", {"T": (9, -26, 5), "H": (3, 19, -1), "ra": D(0.66, -0.2, -0.72), "la": D(0.22, 0.5, -0.83)}),
        (4, "out", {"T": (-7, 24, -2), "H": (-3, -15, 3), "ra": BLADE(0.96, -0.21, 0.12, -0.16, -0.13, 0.98), "la": D(0.42, -0.35, -0.84)}),
        (6, "io", {"T": (-10, 31, -3), "H": (-4, -19, 4), "ra": BLADE(0.93, -0.25, 0.24, -0.22, -0.13, 0.97), "la": D(0.48, -0.45, -0.75)}),
        (9, "io", {"T": (-3, 9, -2), "H": (-3, -6, 1), "ra": BLADE(0.52, 0.5, -0.5, -0.1, 0.8, 0.5), "la": D(0.15, -0.05, -0.98)}),
        (12, "lin", guard),
    ], lag={"H": 1, "la": 1}, joints=UPPER)

    # ---- Swing_3, 0.4 s, hit 0.17 s: overhead. Rises tall, the whole top half folds over the chop, and it jars ----
    add("Swing_3", 12, False, [
        (0, "in", guard),
        (2, "lin", {"ra": BLADE(0.4, 0.82, 0.4, 1, -0.2, 0.3)}),
        (3, "in", {"T": (-18, 7, 0), "H": (-12, -5, 0), "ra": TW(0.24, -0.15, 0.96, -116), "la": D(0.2, 0.6, -0.15)}),
        (5, "out", {"T": (21, 0, 0), "H": (8, 0, 0), "ra": D(0.05, 0.55, -0.83), "la": D(0.25, -0.45, -0.85)}),
        (7, "io", {"T": (26, -2, 0), "H": (10, 1, 0), "ra": D(0.04, 0.42, -0.9), "la": D(0.28, -0.55, -0.78)}),
        (9, "io", {"T": (10, -1, 0), "H": (4, 0, 0), "ra": D(0.08, 0.45, -0.89), "la": D(0.12, -0.1, -0.98)}),
        (12, "lin", guard),
    ], lag={"H": 1, "la": 1}, joints=UPPER)

    # ---- Swing_Heavy, 0.43 s (inside the 0.45 s a victim is protected), hit 0.2 s: bare fist or a heavy tool. Winds right with the fist behind him, the
    # shoulder drives the punch through, the left hand snaps back ----
    add("Swing_Heavy", 13, False, [
        (0, "in", {"T": (0, 0, 0), "H": (0, 0, 0), "ra": D(0.08, 0.2, -0.97), "la": IDLE}),
        (3, "in", {"T": (-7, -38, 7), "H": (-2, 28, -2), "ra": D(0.8, -0.52, 0.12), "la": D(0.15, 0.78, 0.2)}),
        (6, "out", {"T": (9, 30, -2), "H": (3, -18, 0), "ra": D(-0.05, 0.98, 0.18), "la": D(0.5, -0.3, -0.8)}),
        (8, "io", {"T": (11, 36, -3), "H": (4, -22, 0), "ra": D(-0.14, 0.97, 0.1), "la": D(0.55, -0.42, -0.72)}),
        (10, "io", {"T": (7, 12, -2), "H": (2, -7, 0), "ra": D(0.08, 0.65, -0.55), "la": D(0.2, -0.05, -0.98)}),
        (13, "lin", {"T": (0, 0, 0), "H": (0, 0, 0), "ra": D(0.08, 0.2, -0.97), "la": IDLE}),
    ], lag={"H": 1, "la": 1}, joints=UPPER)

    # ─── Movement ────────────────────────────────────────────────────────
    # ---- Land_Soft, 0.27 s: a dip through the chest with the arms out for balance. Leaves the legs alone, so a run carries straight on ----
    add("Land_Soft", 8, False, [
        (0, "snap", {"hip": (0, 0, 0), "T": (2, 0, 0), "H": (0, 0, 0), "ra": D(0.42, 0.15, -0.88), "la": D(0.42, 0.15, -0.88)}),
        (2, "out", {"hip": (0, 0, -1.0), "T": (13, 0, 0), "H": (-7, 0, 0), "ra": D(0.58, 0.15, -0.72), "la": D(0.58, 0.15, -0.72)}),
        (5, "io", {"hip": (0, 0, 0.1), "T": (-2, 0, 0), "H": (2, 0, 0), "ra": D(0.18, 0.05, -0.97), "la": D(0.18, 0.05, -0.97)}),
        (8, "lin", {"hip": (0, 0, 0), "T": (0, 0, 0), "H": (0, 0, 0), "ra": IDLE, "la": IDLE}),
    ], lag={"H": 1, "ra": 0.5, "la": 1}, joints=UPPER)

    # ---- Land_Hard, 0.6 s: feet slam apart, folds deep with the arms driven down, stays there a beat, gets up with a small step ----
    add("Land_Hard", 18, False, [
        (0, "snap", {"hip": (0, 0, 0), "T": (6, 0, 0), "H": (0, 0, 0), "ra": D(0.55, 0.2, 0.3), "la": D(0.55, 0.2, 0.3), "rf": (2.2, 0, 0), "lf": (-2.2, 0, 0)}),
        (2, "out", {"hip": (0, -0.5, -0.4), "T": (43, 0, 4), "H": (-29, 0, 0), "ra": D(0.55, 0.56, -0.6), "la": D(0.55, 0.56, -0.6), "rf": (6.5, 4, 0), "lf": (-6.5, -3.5, 0)}),
        (5, "io", {"T": (39, 2, 3), "H": (-24, 2, 0), "ra": D(0.5, 0.5, -0.7), "la": D(0.5, 0.5, -0.7)}),
        (9, "out", {"hip": (0, -0.2, 0), "T": (24, 0, 2), "H": (-11, 0, 0), "ra": D(0.36, 0.25, -0.9), "la": D(0.36, 0.25, -0.9)}),
        (9, "lin", {"rf": (6.5, 4, 0)}),
        (11, "lin", {"rf": (4.5, 2.2, 1.5)}),
        (13, "in", {"rf": (3, 0.8, 0)}),
        (12, "lin", {"lf": (-6.5, -3.5, 0)}),
        (14, "lin", {"lf": (-4.2, -1.5, 1.2)}),
        (16, "in", {"lf": (-2.2, 0, 0)}),
        (14, "io", {"hip": (0, 0, 0), "T": (5, 0, 0), "H": (0, 0, 0), "ra": D(0.15, 0.1, -0.98), "la": D(0.15, 0.1, -0.98)}),
        (16, "lin", {"rf": (3, 0.8, 0)}),
        (18, "lin", dict(IDLE_POSE)),
    ], lag={"H": 1, "ra": 0.5, "la": 1})

    # ---- Stumble_Back, 0.6 s: the blow rocks his chest back and his arms fly forward, one foot reaches back, the other follows, and he comes back over them.
    # The knockback itself moves him (38 studs/s), so the hips only stray 2.5 px and come home ----
    add("Stumble_Back", 18, False, [
        (0, "snap", {"hip": (0, 0, 0), "T": (0, 0, 0), "H": (0, 0, 0), "ra": D(0.05, 0.1, -1), "la": D(0.05, 0.1, -1)}),
        (2, "out", {"hip": (0, -1.5, 0.3), "T": (-25, 7, 4), "H": (-19, -7, 0), "ra": D(0.35, 0.8, 0.35), "la": D(0.35, 0.86, 0.25)}),
        (5, "io", {"hip": (0, -2.5, 0), "T": (-15, 4, 2), "H": (-11, -2, 0), "ra": D(0.55, 0.62, 0.1), "la": D(0.6, 0.55, 0)}),
        (9, "io", {"hip": (0, -2.2, 0), "T": (3, -2, -1), "H": (1, 1, 0), "ra": D(0.42, 0.38, -0.6), "la": D(0.4, 0.34, -0.62)}),
        (12, "io", {"hip": (0, -1, 0), "T": (9, 0, 0), "H": (5, 0, 0), "ra": D(0.2, 0.25, -0.9), "la": D(0.2, 0.25, -0.9)}),
        (15, "io", {"hip": (0, -0.2, 0), "T": (-1, 0, 0), "H": (-1, 0, 0), "ra": D(0.08, 0.08, -0.99), "la": D(0.08, 0.08, -0.99)}),
        (18, "lin", {"hip": (0, 0, 0), "T": (0, 0, 0), "H": (0, 0, 0), "ra": IDLE, "la": IDLE}),
        (1, "lin", {"rf": (2, 0, 0)}),
        (3, "lin", {"rf": (2.5, -3.5, 2.5)}),
        (5, "snap", {"rf": (3, -7, 0)}),
        (11, "lin", {"rf": (3, -7, 0)}),
        (13, "lin", {"rf": (2.6, -3.5, 1.5)}),
        (15, "in", {"rf": (2, 0, 0)}),
        (5, "lin", {"lf": (-2, 0, 0)}),
        (7, "lin", {"lf": (-2.4, -2, 2)}),
        (9, "in", {"lf": (-2.8, -3.8, 0)}),
        (14, "lin", {"lf": (-2.8, -3.8, 0)}),
        (16, "lin", {"lf": (-2.3, -1.5, 1.2)}),
        (18, "in", {"lf": (-2, 0, 0)}),
    ], lag={"H": 1, "ra": 0.5, "la": 1})

    # ---- Tumble_Air, 0.8 s loop: thrown on his back in the air, limbs flung and paddling. It rocks instead of flipping: a knockback on flat ground only lasts about
    # 0.27 s (26 studs/s up against gravity 196), so a full flip would almost never finish ----
    add("Tumble_Air", 24, True, [
        (0, "io", {"body": (-50, 8, 6), "hip": (0, 0, 1.5), "T": (-14, 6, 4), "H": (20, -8, 0), "ra": D(0.75, 0.35, 0.45), "la": D(0.8, 0.2, 0.25), "rf": (3, 5, 2), "lf": (-3.5, -4, 0)}),
        (6, "io", {"body": (-62, 2, -3), "T": (-8, -2, -2), "H": (26, 2, 2), "ra": D(0.9, 0.05, 0.35), "la": D(0.6, 0.55, 0.55), "rf": (3.5, 1, 0), "lf": (-3, 2, 3)}),
        (12, "io", {"body": (-70, -8, -8), "T": (-16, -6, -4), "H": (22, 8, 0), "ra": D(0.62, 0.55, 0.55), "la": D(0.85, -0.05, 0.4), "rf": (3.5, -4, 0), "lf": (-3, 5, 2)}),
        (18, "io", {"body": (-58, -2, 2), "T": (-9, 2, 2), "H": (28, -2, -2), "ra": D(0.82, 0.2, 0.5), "la": D(0.72, 0.45, 0.42), "rf": (3, 2, 3), "lf": (-3.5, 1, 0)}),
    ], lag={"H": 1, "ra": 1, "la": 2, "rf": 1})

    # ---- Void_Flail, 0.6 s loop: falling off the map. Arms windmill out of step, legs pedal, the head looks down into it and jerks back up.
    # VoidDepth is 45 studs, so from an edge he has about 0.7 s of this, more from higher up ----
    n = 18
    keys = [
        (0, "io", {"body": (16, 0, -4), "hip": (0, 0, 1), "T": (10, 6, 3), "H": (24, -6, 0)}),
        (9, "io", {"body": (11, 0, 4), "T": (6, -6, -3), "H": (-6, 6, 0)}),
    ]
    for f in range(0, n):
        a = 2 * math.pi * f / n
        keys.append((f, "lin", {
            "ra": D(0.72 + 0.28 * math.cos(2 * a), 0.55 * math.sin(2 * a), 0.3 + 0.62 * math.cos(2 * a + 1.2)),
            "la": D(0.72 - 0.28 * math.cos(2 * a), -0.55 * math.sin(2 * a), 0.3 - 0.62 * math.cos(2 * a + 1.2)),
            "rf": (2.8, 4.5 * math.sin(a), 2.5 + 2.5 * math.cos(a)),
            "lf": (-2.8, -4.5 * math.sin(a), 2.5 - 2.5 * math.cos(a)),
        }))
    add("Void_Flail", n, True, keys, lag={"H": 1})

    # ─── Actions ─────────────────────────────────────────────────────────
    # ---- Mine_New, 0.4 s loop, first hit 0.13 s: starts high, so the first strike lands fast. Stops the moment the break does (fade 0.06 s). Break times: hand 0.2 to
    # 3.0 s by block, tools divide by Speed 2 to 6: stone with an iron pick 0.4 s ----
    add("Mine_New", 12, True, [
        (0, "in", {"T": (-6, -7, 0), "H": (-6, 5, 0), "ra": D(0.22, 0.62, 0.75)}),
        (2, "in", {"T": (-9, -9, 1), "H": (-8, 6, 0), "ra": D(0.26, 0.45, 0.85)}),
        (4, "out", {"T": (15, 8, -2), "H": (8, -2, 0), "ra": D(0.05, 0.62, -0.78)}),
        (6, "io", {"T": (18, 9, -2), "H": (9, -3, 0), "ra": D(0.03, 0.5, -0.86)}),
        (9, "io", {"T": (7, 2, -1), "H": (3, 1, 0), "ra": D(0.12, 0.88, -0.05)}),
    ], lag={"H": 1}, joints=RIGHT_UP)

    # ---- Place_Right, Place_Left, 0.13 s: hold-to-place repeats every 0.16 s, so these fit inside it. A quick draw back and a push, block set on frame 2 (0.07 s). Alternate
    # them while bridging ----
    add("Place_Right", 4, False, [
        (0, "in", {"T": (0, 0, 0), "H": (0, 0, 0), "ra": HOLD_BLOCK}),
        (1, "out", {"T": (-2, -4, 0), "ra": D(0.03, 0.34, -0.94)}),
        (2, "out", {"T": (9, 9, -1), "H": (6, -5, 0), "ra": D(-0.05, 0.93, -0.28)}),
        (4, "lin", {"T": (0, 0, 0), "H": (0, 0, 0), "ra": HOLD_BLOCK}),
    ], joints=RIGHT_UP)
    add("Place_Left", 4, False, [
        (0, "in", {"T": (0, 0, 0), "H": (0, 0, 0), "la": IDLE}),
        (1, "out", {"T": (-2, 4, 0), "la": D(0.12, -0.12, -0.98)}),
        (2, "out", {"T": (9, -9, 1), "H": (6, 5, 0), "la": D(-0.05, 0.93, -0.28)}),
        (4, "lin", {"T": (0, 0, 0), "H": (0, 0, 0), "la": IDLE}),
    ], joints=LEFT_UP)

    # ---- Eat_Steak, 0.8 s (the server allows one meal per 0.8 s, and heals on the request): up to the mouth, bites and tears with the head, chews, a second tear ----
    bite = D(-0.32, 0.82, 0.25)
    add("Eat_Steak", 24, False, [
        (0, "in", {"T": (0, 0, 0), "H": (0, 0, 0), "ra": HOLD_ITEM}),
        (4, "out", {"T": (4, 6, 0), "H": (6, -4, 0), "ra": bite}),
        (6, "snap", {"T": (7, 8, 0), "H": (17, -8, 0)}),
        (8, "back", {"T": (2, 4, 0), "H": (-7, 13, -6), "ra": D(-0.22, 0.85, 0.02)}),
        (11, "io", {"H": (1, 8, -2), "ra": D(-0.3, 0.82, 0.18)}),
        (13, "io", {"H": (5, 8, -2)}),
        (15, "io", {"H": (-1, 6, -2), "ra": bite}),
        (17, "snap", {"T": (6, 6, 0), "H": (14, -6, 0)}),
        (19, "back", {"T": (2, 3, 0), "H": (-5, 9, -4), "ra": D(-0.2, 0.8, 0.02)}),
        (24, "lin", {"T": (0, 0, 0), "H": (0, 0, 0), "ra": HOLD_ITEM}),
    ], lag={"H": 0.5}, joints=RIGHT_UP)

    # ---- Eat_Apple, 0.8 s: quick and crisp. Two clean crunches with the chin coming down, a tilted swallow, the hand drops first ----
    crunch = D(-0.38, 0.8, 0.2)
    add("Eat_Apple", 24, False, [
        (0, "in", {"T": (0, 0, 0), "H": (0, 0, 0), "ra": HOLD_ITEM}),
        (3, "out", {"T": (-3, 4, 0), "H": (-5, -2, 0), "ra": crunch}),
        (5, "snap", {"T": (5, 4, 0), "H": (14, -4, 2)}),
        (8, "io", {"H": (0, -2, 0), "ra": D(-0.3, 0.78, 0.0)}),
        (10, "io", {"H": (3, 0, 0)}),
        (12, "io", {"T": (-2, 4, 0), "H": (-4, 0, 0), "ra": crunch}),
        (14, "snap", {"T": (5, 4, 0), "H": (14, -4, -2)}),
        (17, "io", {"T": (-4, 2, 0), "H": (-8, 6, 5), "ra": D(-0.1, 0.6, -0.45)}),
        (24, "lin", {"T": (0, 0, 0), "H": (0, 0, 0), "ra": HOLD_ITEM}),
    ], lag={"H": 0.5}, joints=RIGHT_UP)

    # ---- Bow: Cooldown 3 s, so Bow_Release_New 0.3 s + Bow_Draw_New 2.53 s = 2.83 s, inside Cooldown minus BowDrawSlack (2.85 s), then it holds. A rigid arm can't bend, so the
    # pull comes from turning the chest: the right shoulder comes forward and takes the bow out, the left goes back and takes the string hand to the cheek ----
    drawn_T, drawn_H = (0, 24, 0), (2, -26, -4)
    drawn_r, drawn_l = AIM(5.5, 14, 22.4), AIM(1.2, 7, 25)
    add("Bow_Draw_New", 76, False, [
        (0, "io", {"T": (0, 0, 0), "H": HOLD_BOW_H, "ra": HOLD_BOW_R, "la": HOLD_BOW_L}),
        (6, "io", {"T": (2, 6, 0), "H": (-1, -6, -5), "ra": AIM(6, 12.6, 22), "la": AIM(4.5, 11, 23)}),
        (12, "io", {"T": (3, 8, 0), "H": (0, -8, -5), "la": AIM(4.2, 10.5, 23)}),
        (66, "io", {"T": drawn_T, "H": drawn_H, "ra": drawn_r, "la": drawn_l}),
        (70, "io", {"T": (0, 24.5, 0), "H": (2.5, -26, -4), "la": AIM(1.0, 6.8, 25)}),
        (73, "io", {"T": (0, 23.8, 0), "H": (1.8, -26, -4), "la": AIM(1.3, 7.1, 25)}),
        (76, "lin", {"T": drawn_T, "H": drawn_H, "la": drawn_l}),
    ], lag={"H": 1}, joints=BOW)
    add("Bow_Release_New", 9, False, [
        (0, "snap", {"T": drawn_T, "H": drawn_H, "ra": drawn_r, "la": drawn_l}),
        (1, "out", {"T": (-4, 28, 0), "H": (-1, -28, -4), "ra": AIM(5.5, 14, 24), "la": D(0.62, 0.72, 0.18)}),
        (3, "io", {"T": (-5, 26, 0), "H": (-2, -26, -4), "ra": AIM(5.8, 14, 23.6), "la": D(0.72, 0.62, 0.12)}),
        (9, "lin", {"T": (0, 0, 0), "H": HOLD_BOW_H, "ra": HOLD_BOW_R, "la": HOLD_BOW_L}),
    ], lag={"H": 0.5}, joints=BOW)

    # ---- Respawn_Pop, 0.5 s: he arrives folded up, springs open with his arms wide, lands and settles on Idle. SpawnLift drops him 3 studs, so it starts before his feet touch ----
    add("Respawn_Pop", 15, False, [
        (0, "out", {"hip": (0, 0, -0.8), "T": (34, 0, 0), "H": (-20, 0, 0), "ra": D(0.2, 0.3, -0.9), "la": D(0.2, 0.3, -0.9), "rf": (4, 2, 0), "lf": (-4, -2, 0)}),
        (4, "out", {"hip": (0, 0, 3.5), "T": (-8, 0, 0), "H": (-10, 0, 0), "ra": D(0.75, 0.2, 0.62), "la": D(0.75, 0.2, 0.62), "rf": (3, 0, 0), "lf": (-3, 0, 0)}),
        (8, "snap", {"hip": (0, 0, -0.3), "T": (11, 0, 0), "H": (4, 0, 0), "ra": D(0.55, 0.1, -0.4), "la": D(0.55, 0.1, -0.4)}),
        (11, "io", {"hip": (0, 0, 0), "T": (-2, 0, 0), "H": (-3, 0, 0), "ra": D(0.2, 0.05, -0.95), "la": D(0.2, 0.05, -0.95), "rf": (2.6, 0, 0), "lf": (-2.6, 0, 0)}),
        (15, "lin", dict(IDLE_POSE)),
    ], lag={"H": 1, "ra": 0.5, "la": 1})

    # ─── Wins and losses ─────────────────────────────────────────────────
    # ---- Win_Dance1, 2.0 s loop: the fist-pump strut. A slow cocky walk on the spot, chest out and chin up, hips rolling. Two pumps with the right fist, two with the left ----
    keys = []
    low_arm = D(0.42, 0.1, -0.9)
    cocked, pumped = D(0.3, 0.76, -0.02), D(0.42, 0.12, 0.9)
    for i in range(4):
        b = i * 15
        s = 1 if i % 2 == 0 else -1  # which foot is forward
        pump, rest = ("ra", "la") if i < 2 else ("la", "ra")
        keys += [
            (b, "out", {"hip": (1.4 * s, 0, 0), "yaw": -9 * s, "T": (-5, 12 * s, -3 * s), "H": (-9, -7 * s, 2 * s)}),
            (b + 7, "io", {"hip": (0, 0, 0.5), "yaw": 0, "T": (-8, 0, 0), "H": (-3, 0, 0)}),
            (b, "in", {pump: cocked, rest: low_arm}),
            (b + 3, "out", {pump: pumped, rest: D(0.46, 0.2, -0.86)}),
            (b + 9, "in", {pump: D(0.38, 0.5, 0.62)}),
        ]
        front, back = ("rf", "lf") if s > 0 else ("lf", "rf")
        side_f, side_b = (3.2, -3.2) if s > 0 else (-3.2, 3.2)
        keys += [
            (b, "lin", {front: (side_f, 2.6, 0), back: (side_b, -2.6, 0)}),
            (b + 7, "lin", {back: (side_b, 0, 3)}),
            (b + 13, "in", {back: (side_b, 2.6, 0)}),
            (b + 13, "lin", {front: (side_f, -2.6, 0)}),
        ]
    add("Win_Dance1", 60, True, keys, lag={"H": 2, "T": 0.5})

    # ---- Win_Dance2, 2.0 s loop: the silly one. The ground is too hot: foot to foot with his elbows flapping and his head checking each sole. Then he shakes it off,
    # hips wagging, arms up and wobbling out of step like wet noodles ----
    keys = []
    for i, b in enumerate((0, 7, 15, 22)):
        s = 1 if i % 2 == 0 else -1  # s > 0 lifts the right foot
        lifted, planted = ("rf", "lf") if s > 0 else ("lf", "rf")
        side_l, side_p = (2.6, -2.6) if s > 0 else (-2.6, 2.6)
        keys += [
            (b, "lin", {lifted: (side_l, 2.5, 0), planted: (side_p, -0.5, 0)}),
            (b + 3, "out", {lifted: (side_l + 0.8 * s, 3, 7)}),
            (b + 6, "in", {lifted: (side_l, 0, 0)}),
            (b, "out", {"hip": (-1.4 * s, 0, 0.3), "T": (7, 0, -6 * s), "H": (13, -20 * s, 7 * s), "ra": D(0.9, 0.08, -0.42 + 0.3 * s), "la": D(0.9, 0.08, -0.42 - 0.3 * s)}),
            (b + 3, "io", {"hip": (-1.4 * s, 0, 1.2), "ra": D(0.92, 0.08, -0.1 - 0.22 * s), "la": D(0.92, 0.08, -0.1 + 0.22 * s)}),
        ]
    wide = {"rf": (4.2, 0, 0), "lf": (-4.2, 0, 0)}
    keys.append((30, "lin", wide))
    for i, b in enumerate(range(30, 60, 5)):
        s = 1 if i % 2 == 0 else -1
        a = i * 1.6
        keys.append((b, "io", {
            "hip": (2.6 * s, 0, 0), "yaw": 14 * s, "T": (6, -10 * s, 7 * s), "H": (-6, 10 * s, -13 * s),
            "ra": D(0.5 + 0.28 * math.sin(a), 0.2, 0.84), "la": D(0.5 + 0.28 * math.sin(a + 2.2), 0.2, 0.84),
        }))
    keys.append((58, "lin", wide))
    add("Win_Dance2", 60, True, keys, lag={"H": 1.5, "ra": 1.5, "la": 2.5})

    # ---- Win_Dance3, 2.4 s loop: flex and spin. Hunched in a wide stance with the arms bearing down and shaking with effort, pops up into a double arm flex, gathers,
    # a hop and a full turn on the spot with the arms flung out, and stamps back into the hunch ----
    crab = D(0.74, 0.34, -0.58)
    flex = D(0.78, 0.08, 0.62)
    wide = (5.5, 0, 0), (-5.5, 0, 0)
    add("Win_Dance3", 72, True, [
        (0, "io", {"hip": (0, 0, -0.3), "body": (0, 0, 0), "rf": wide[0], "lf": wide[1], "T": (24, 0, 0), "H": (-16, 0, 0), "ra": crab, "la": crab}),
        (7, "io", {"T": (27, 2, 2), "H": (-18, 0, 2), "ra": D(0.7, 0.4, -0.6), "la": D(0.78, 0.3, -0.55)}),
        (10, "io", {"T": (27, -2, -2), "H": (-18, 0, -2), "ra": D(0.78, 0.3, -0.55), "la": D(0.7, 0.4, -0.6)}),
        (13, "io", {"T": (28, 2, 2), "H": (-19, 0, 2), "ra": D(0.7, 0.4, -0.6), "la": D(0.78, 0.3, -0.55)}),
        (16, "in", {"hip": (0, 0, -0.5), "T": (31, 0, 0), "H": (-20, 0, 0), "ra": D(0.68, 0.45, -0.62), "la": D(0.68, 0.45, -0.62)}),
        (20, "back2", {"hip": (0, 0, 0.4), "T": (-12, 0, 0), "H": (-12, 0, 0), "ra": flex, "la": flex}),
        (26, "io", {"hip": (0, 0, 0), "T": (-9, 8, -2), "H": (-9, 12, 0), "ra": D(0.8, 0.05, 0.6), "la": D(0.76, 0.1, 0.65)}),
        (32, "io", {"T": (-9, -8, 2), "H": (-9, -12, 0), "ra": D(0.76, 0.1, 0.65), "la": D(0.8, 0.05, 0.6)}),
        (38, "in", {"hip": (0, 0, -0.3), "T": (10, -26, 3), "H": (0, 18, 0), "ra": D(0.5, 0.65, -0.4), "la": D(0.3, -0.5, -0.8)}),
        (41, "out", {"hip": (0, 0, 4), "body": (0, 10, 0), "rf": (2.6, 0, 0), "lf": (-2.6, 0, 0), "T": (-4, 12, 0), "H": (-6, -6, 0), "ra": D(0.95, 0.05, 0.25), "la": D(0.95, 0.05, 0.25)}),
        (52, "in", {"hip": (0, 0, 2.4), "body": (0, 340, 0), "T": (-4, -6, 0), "H": (-6, 4, 0), "ra": D(0.9, 0.2, 0.3), "la": D(0.9, 0.2, 0.3)}),
        (55, "snap", {"hip": (0, 0, -0.4), "body": (0, 360, 0), "rf": wide[0], "lf": wide[1], "T": (30, 0, 0), "H": (-14, 0, 0), "ra": D(0.7, 0.45, -0.58), "la": D(0.7, 0.45, -0.58)}),
        (62, "io", {"hip": (0, 0, -0.2), "T": (22, 0, 0), "H": (-15, 0, 0), "ra": crab, "la": crab}),
        (72, "lin", {"hip": (0, 0, -0.3), "body": (0, 360, 0), "rf": wide[0], "lf": wide[1], "T": (24, 0, 0), "H": (-16, 0, 0), "ra": crab, "la": crab}),
    ], lag={"H": 1, "ra": 1, "la": 1})

    # ---- Lose_Slump, 1.6 s, holds the last frame: a breath in, a long breath out, the head goes down and gives one small shake. Tired, not humiliated ----
    hang = D(0.04, 0.12, -0.99)
    add("Lose_Slump", 48, False, [
        (0, "io", dict(IDLE_POSE)),
        (9, "io", {"hip": (0, 0, 0.2), "T": (-5, 0, 0), "H": (-7, 0, 0), "ra": D(0.1, 0, -0.99), "la": D(0.1, 0, -0.99)}),
        (22, "io", {"hip": (0.6, -0.5, 0), "T": (17, 0, 2), "H": (19, 2, -2), "ra": hang, "la": hang}),
        (29, "io", {"H": (21, 9, -2)}),
        (35, "io", {"H": (21, -6, -2)}),
        (41, "io", {"hip": (0.8, -0.5, 0), "T": (15, 0, 3), "H": (23, 1, -3)}),
        (48, "lin", {"T": (15, 0, 3), "H": (24, 1, -3)}),
    ], lag={"H": 3, "ra": 2, "la": 2})

    # ---- Kill_Flex, 0.8 s: chin up, the free left fist punches up once and gives a small second pump. Right arm and legs stay in the fight ----
    add("Kill_Flex", 24, False, [
        (0, "in", {"T": (0, 0, 0), "H": (0, 0, 0), "la": IDLE}),
        (3, "in", {"T": (5, -8, 2), "H": (3, 4, 0), "la": D(0.34, 0.72, -0.1)}),
        (7, "back2", {"T": (-9, 9, -3), "H": (-14, -5, -3), "la": D(0.46, 0.12, 0.88)}),
        (12, "io", {"T": (-5, 5, -1), "H": (-10, -3, -2), "la": D(0.5, 0.25, 0.68)}),
        (15, "back", {"T": (-8, 7, -2), "H": (-13, -4, -3), "la": D(0.46, 0.12, 0.88)}),
        (20, "io", {"T": (-1, 1, 0), "H": (-3, 0, 0), "la": D(0.3, 0.2, -0.75)}),
        (24, "lin", {"T": (0, 0, 0), "H": (0, 0, 0), "la": IDLE}),
    ], lag={"H": 1, "la": 0.5}, joints=LEFT_UP)

    # ─── Idles: start and end on Idle's first frame. Base layer, then Idle. Moving cancels them ───────────────
    # ---- Idle_LookAround, 2.6 s: shifts onto one leg, looks off to his left, pauses, looks right over the shoulder, then up at nothing, shifts back ----
    add("Idle_LookAround", 78, False, [
        (0, "io", dict(IDLE_POSE)),
        (10, "io", {"hip": (1.2, 0, 0), "T": (0, 3, 2), "H": (0, 8, 0), "ra": D(0.05, 0.02, -1), "la": D(0.1, 0.03, -0.99)}),
        (18, "io", {"H": (2, 42, 0)}),
        (30, "io", {"H": (0, 40, 2)}),
        (38, "io", {"hip": (-1, 0, 0), "T": (0, -8, -2), "H": (-2, -36, 0), "ra": D(0.1, 0.03, -0.99), "la": D(0.05, 0.02, -1)}),
        (50, "io", {"T": (0, -9, -2), "H": (0, -44, -2)}),
        (58, "io", {"hip": (-0.3, 0, 0), "T": (-3, 0, 0), "H": (-20, 8, 3)}),
        (66, "io", {"H": (-18, 6, 2)}),
        (78, "lin", dict(IDLE_POSE)),
    ], lag={"H": 2, "T": 1})

    # ---- Idle_Stretch, 3.0 s: both arms up, up on his toes with a long lean back, tips to one side and the other, then the arms drop heavily and give a shake ----
    overhead = D(0.34, 0.12, 0.94)
    add("Idle_Stretch", 90, False, [
        (0, "io", dict(IDLE_POSE)),
        (6, "in", {"T": (4, 0, 0), "H": (5, 0, 0), "ra": D(0.1, 0.25, -0.95), "la": D(0.1, 0.25, -0.95)}),
        (22, "io", {"hip": (0, 0, 0.7), "T": (-11, 0, 0), "H": (-15, 0, 0), "ra": overhead, "la": overhead}),
        (34, "io", {"T": (-13, 0, -5), "H": (-14, 0, -6), "ra": D(0.24, 0.12, 0.97), "la": D(0.46, 0.12, 0.88)}),
        (48, "io", {"hip": (0, 0, 0.5), "T": (-12, 0, 6), "H": (-13, 0, 7), "ra": D(0.46, 0.12, 0.88), "la": D(0.24, 0.12, 0.97)}),
        (58, "io", {"hip": (0, 0, 0.6), "T": (-10, 0, 0), "H": (-12, 0, 0), "ra": overhead, "la": overhead}),
        (63, "in", {"hip": (0, 0, 0.1), "T": (-2, 0, 0), "H": (-3, 0, 0), "ra": D(0.45, 0.2, 0.2), "la": D(0.45, 0.2, 0.2)}),
        (68, "out", {"hip": (0, 0, 0), "T": (6, 0, 0), "H": (7, 0, 0), "ra": D(0.1, 0.1, -0.99), "la": D(0.1, 0.1, -0.99)}),
        (73, "io", {"T": (1, 3, 0), "H": (0, 3, 0), "ra": D(0.22, 0, -0.97), "la": D(0.04, 0.05, -1)}),
        (78, "io", {"T": (1, -3, 0), "H": (0, -3, 0), "ra": D(0.04, 0.05, -1), "la": D(0.22, 0, -0.97)}),
        (90, "lin", dict(IDLE_POSE)),
    ], lag={"H": 2, "ra": 1, "la": 1.5})

    # ---- Idle_TapFoot, 2.4 s: hands behind his back, weight back, the right toe taps three times while he looks about, waiting ----
    behind = D(0.14, -0.42, -0.9)
    keys = [
        (0, "io", dict(IDLE_POSE)),
        (9, "io", {"hip": (-0.6, -0.3, 0), "T": (-3, 0, 0), "H": (-2, 12, 0), "ra": behind, "la": behind}),
        (28, "io", {"H": (-2, -14, 0)}),
        (46, "io", {"H": (-4, 8, 2)}),
        (62, "io", {"hip": (-0.6, -0.3, 0), "T": (-3, 0, 0), "H": (-2, 2, 0), "ra": behind, "la": behind}),
        (72, "lin", dict(IDLE_POSE)),
    ]
    for start in (12, 26, 40):
        keys += [
            (start, "lin", {"rf": (2.2, 1.6, 0)}),
            (start + 3, "out", {"rf": (2.2, 3.4, 3.8)}),
            (start + 5, "in", {"rf": (2.2, 2.0, 0)}),
        ]
    keys.append((54, "lin", {"rf": (2.2, 2.0, 0)}))
    add("Idle_TapFoot", 72, False, keys, lag={"H": 2, "ra": 1, "la": 2})

    # ---- Idle_Scratch, 2.2 s: the left hand goes up to the back of his head, which tilts into it, three lazy scratches, a glance away, and it drops ----
    scr_a, scr_b = D(0.42, -0.5, 0.76), D(0.32, -0.42, 0.85)
    keys = [
        (0, "io", dict(IDLE_POSE)),
        (9, "out", {"T": (0, 2, -3), "H": (7, -6, -12), "la": D(0.42, -0.42, 0.8)}),
        (46, "io", {"T": (0, 2, -3), "H": (2, 12, -10), "la": scr_a}),
        (56, "in", {"T": (1, 0, -1), "H": (3, 4, -3), "la": D(0.25, -0.05, -0.97)}),
        (66, "lin", dict(IDLE_POSE)),
    ]
    for i, b in enumerate((12, 20, 28, 36)):
        keys.append((b, "io", {"la": scr_b if i % 2 == 0 else scr_a, "H": (7 - i, -6 + i * 3, -13 if i % 2 == 0 else -11)}))
    add("Idle_Scratch", 66, False, keys, lag={"H": 1.5, "la": 1})

    # ---- Portal_Dive, 0.9 s, holds the last frame: drops and swings his arms back, launches, arms come through and overhead, and he goes in head first, flat out ----
    add("Portal_Dive", 27, False, [
        (0, "in", dict(IDLE_POSE, body=(0, 0, 0))),
        (4, "snap", {"hip": (0, -1, -0.2), "T": (31, 0, 0), "H": (-23, 0, 0), "ra": D(0.25, -0.75, -0.6), "la": D(0.25, -0.75, -0.6), "rf": (3.5, 1.5, 0), "lf": (-3.5, -2, 0)}),
        (9, "out", {"body": (22, 0, 0), "hip": (0, 5, 4.5), "T": (10, 0, 0), "H": (-18, 0, 0), "ra": D(0.12, 0.66, 0.74), "la": D(0.12, 0.66, 0.74), "rf": (3, 5, 0), "lf": (-3, 3.5, 0)}),
        (15, "io", {"body": (62, 0, 0), "hip": (0, 11, 8), "T": (8, 0, 0), "H": (-40, 0, 0), "ra": D(0.06, 0.25, 0.97), "la": D(0.06, 0.25, 0.97), "rf": (1.8, 11, 0), "lf": (-1.8, 10, 0)}),
        (21, "io", {"body": (80, 0, 0), "hip": (0, 15, 9), "T": (5, 0, 0), "H": (-44, 0, 0), "ra": D(0.03, 0.1, 1), "la": D(0.03, 0.1, 1), "rf": (1.2, 15, 0), "lf": (-1.2, 15, 0)}),
        (27, "lin", {"body": (87, 0, 0), "hip": (0, 18, 8.5), "T": (3, 0, 0), "H": (-46, 0, 0), "ra": D(0.02, 0.05, 1), "la": D(0.02, 0.05, 1), "rf": (0.8, 18, 0), "lf": (-0.8, 18, 0)}),
    ], lag={"H": 1, "ra": 1, "la": 1})

    # ─── Hub shopkeepers: behind a counter (Maple's and Bram's, measured: near edge 2.3 studs ahead of the feet, top 3.2 studs), so these read from the waist up and never touch the
    # legs. The hands stay above that top, 18 px or higher, where a customer can see them and what they hold ──────
    # ---- Keeper_Wave, 1.2 s: played as a player walks up. A dip, the arm comes up, three easy waves with a lean into it, and down ----
    # The waves rock on one hinge from the raised arm. As plain D keys beside straight up they rolled the arm and what it holds about 30 degrees each way.
    wave_mid, wave_in, wave_out = (0.55, 0.25, 0.8), (0.32, 0.25, 0.92), (0.72, 0.25, 0.65)
    wave_span = math.degrees(math.acos(_dot(_unit(wave_mid), _unit(wave_out))))

    def wave(a):
        return HINGE(wave_mid, wave_out, a / wave_span)

    wave_in_deg = -math.degrees(math.acos(_dot(_unit(wave_mid), _unit(wave_in))))
    add("Keeper_Wave", 36, False, [
        (0, "in", {"T": (0, 0, 0), "H": (0, 0, 0), "ra": IDLE}),
        (3, "out", {"T": (3, 0, 2), "H": (3, 0, 0), "ra": D(0.15, 0.1, -0.98)}),
        (9, "back", {"T": (-3, 4, -4), "H": (-5, -4, 5), "ra": wave(0)}),
        (13, "io", {"ra": wave(wave_in_deg), "T": (-3, 4, -3)}),
        (17, "io", {"ra": wave(wave_span), "T": (-3, 4, -5)}),
        (21, "io", {"ra": wave(wave_in_deg), "T": (-3, 4, -3)}),
        (25, "io", {"ra": wave(wave_span * 0.85), "T": (-3, 4, -4)}),
        (31, "in", {"T": (1, 1, 0), "H": (0, 0, 0), "ra": D(0.3, 0.2, -0.75)}),
        (36, "lin", {"T": (0, 0, 0), "H": (0, 0, 0), "ra": IDLE}),
    ], lag={"H": 2, "ra": 1}, joints=RIGHT_UP)

    # ---- Keeper_Beckon, 1.2 s: come here. The arm rises out to the side, never low and forward, where anything in the hand looks offered. It rocks back toward him twice, with a tilt of the head ----
    # One upright plane the whole way, so it is one hinge and the arm can't whirl. The small twist is held from the first key and turned in slowly while the arm still hangs: it stands what's in the hand up.
    bk_psi, bk_twist = 48, 50
    bk_low, bk_out, bk_in = PLANE(bk_psi, -4, bk_twist), PLANE(bk_psi, 26, bk_twist), PLANE(bk_psi, 64, bk_twist)
    add("Keeper_Beckon", 36, False, [
        (0, "io", {"T": (0, 0, 0), "H": (0, 0, 0), "ra": IDLE}),
        (7, "out", {"T": (3, 0, -2), "H": (-2, 4, 4), "ra": bk_low}),
        (11, "out", {"T": (5, 0, -3), "H": (-5, 6, 7), "ra": bk_out}),
        (13, "in", {"ra": PLANE(bk_psi, 22, bk_twist)}),
        (17, "out", {"T": (2, -2, -2), "H": (-6, 6, 8), "ra": bk_in}),
        (20, "in", {"T": (5, 0, -3), "ra": bk_out}),
        (24, "out", {"T": (2, -2, -2), "H": (-6, 6, 8), "ra": bk_in}),
        (29, "io", {"T": (1, 0, 0), "H": (0, 0, 0), "ra": bk_low}),
        (36, "lin", {"T": (0, 0, 0), "H": (0, 0, 0), "ra": IDLE}),
    ], lag={"H": 2, "ra": 1}, joints=RIGHT_UP)

    # ---- Keeper_Nod, 0.7 s: two nods, the second smaller ----
    add("Keeper_Nod", 21, False, [
        (0, "in", {"T": (0, 0, 0), "H": (0, 0, 0)}),
        (2, "out", {"H": (-5, 0, 0)}),
        (6, "io", {"T": (3, 0, 0), "H": (17, 0, 0)}),
        (10, "io", {"T": (0, 0, 0), "H": (-2, 0, 0)}),
        (14, "io", {"T": (2, 0, 0), "H": (10, 0, 0)}),
        (21, "lin", {"T": (0, 0, 0), "H": (0, 0, 0)}),
    ], lag={"H": 0.5}, joints=(ROOT, NECK))

    # ---- Keeper_Shrug, 1.1 s: "out of stock". Hands open to the sides, head tips, a soft fall back ----
    add("Keeper_Shrug", 33, False, [
        (0, "in", {"T": (0, 0, 0), "H": (0, 0, 0), "ra": IDLE, "la": IDLE}),
        (4, "back2", {"T": (5, 0, 0), "H": (7, 0, 0), "ra": D(0.02, 0.1, -1), "la": D(0.02, 0.1, -1)}),
        (10, "out", {"T": (-5, 3, -5), "H": (-5, -8, 13), "ra": D(0.75, 0.45, -0.48), "la": D(0.78, 0.45, -0.45)}),
        (18, "io", {"T": (-4, 2, -6), "H": (-2, -10, 15), "ra": D(0.8, 0.45, -0.4), "la": D(0.82, 0.45, -0.38)}),
        (25, "out", {"T": (3, 0, 0), "H": (5, 2, 0), "ra": D(0, 0, -1), "la": D(0, 0, -1)}),
        (33, "lin", {"T": (0, 0, 0), "H": (0, 0, 0), "ra": IDLE, "la": IDLE}),
    ], lag={"H": 1.5, "ra": 1, "la": 1.5}, joints=UPPER)

    # ---- Keeper_CountCoins, 3.0 s loop: bent over the counter, the left hand holds the pile, the right slides coins across, one every 0.4 s with a little nod,
    # then he looks up to check nobody's watching ----
    pile = D(-0.28, 0.94, -0.1)
    pick, drop = D(-0.32, 0.93, -0.12), D(0.26, 0.94, -0.16)
    add("Keeper_CountCoins", 90, True, [
        (0, "io", {"T": (9, 0, 0), "H": (8, 0, 0), "ra": pick, "la": pile}),
        (7, "io", {"T": (9, -4, 1), "H": (12, -3, 0), "ra": drop}),
        (12, "io", {"T": (9, 2, 0), "H": (8, 1, 0), "ra": pick}),
        (19, "io", {"T": (9, -4, 1), "H": (12, -3, 0), "ra": drop}),
        (24, "io", {"T": (9, 2, 0), "H": (8, 1, 0), "ra": pick}),
        (31, "io", {"T": (9, -4, 1), "H": (12, -3, 0), "ra": drop}),
        (36, "io", {"T": (9, 2, 0), "H": (8, 1, 0), "ra": pick}),
        (43, "io", {"T": (9, -4, 1), "H": (12, -3, 0), "ra": drop}),
        (48, "io", {"T": (9, 0, 0), "H": (8, 0, 0), "ra": pick}),
        (56, "io", {"H": (13, -2, 0), "ra": drop, "la": D(-0.24, 0.93, -0.16)}),
        (64, "io", {"T": (5, 3, 0), "H": (-10, 22, 0), "ra": D(0.15, 0.95, -0.2), "la": pile}),
        (74, "io", {"T": (5, -2, 0), "H": (-10, -14, 0)}),
        (84, "io", {"T": (8, 0, 0), "H": (6, 0, 0), "ra": D(-0.1, 0.95, -0.14)}),
    ], lag={"H": 1.5, "la": 1}, joints=UPPER)

    # ---- Keeper_Polish, 3.0 s loop: holds something up in the left hand, the right rubs it in circles, he lifts it, breathes on it, and goes back to it ----
    n = 90
    hold_p = D(-0.42, 0.9, 0.0)
    keys = [
        (0, "io", {"T": (6, 0, 0), "H": (10, 0, 0), "la": hold_p}),
        (44, "io", {"T": (6, 0, 0), "H": (10, 0, 0), "la": hold_p}),
        (54, "io", {"T": (7, 2, 0), "H": (4, 6, 0), "la": D(-0.42, 0.74, 0.46)}),
        (58, "snap", {"T": (10, 2, 0), "H": (10, 8, 0)}),
        (66, "io", {"T": (6, 0, -2), "H": (-2, 10, 6), "la": D(-0.36, 0.8, 0.3)}),
        (78, "io", {"T": (6, 0, 0), "H": (10, 0, 0), "la": hold_p}),
    ]
    for f in range(0, 42):
        a = 2 * math.pi * f / 14
        keys.append((f, "lin", {"ra": D(-0.34 + 0.14 * math.cos(a), 0.9, 0.04 + 0.14 * math.sin(a))}))
    keys += [
        (50, "io", {"ra": D(0.2, 0.8, -0.45)}),
        (74, "io", {"ra": D(0.2, 0.8, -0.45)}),
        (82, "io", {"ra": D(-0.2, 0.9, 0.04)}),
    ]
    add("Keeper_Polish", n, True, keys, lag={"H": 1.5, "la": 1}, joints=UPPER)

    # ---- Keeper_Hammer, 2.4 s loop: the left hand steadies the work on the counter, two light taps, a big one that jars him, then he lifts the piece and turns it to the light ----
    # The hammer arm stays on one upright plane from the first tap to the end of the blow, so the arm is one hinge and it can't roll. Needs hammer_c0(), the grip at the top of this file.
    # The blow takes 3 frames on an "in" ease: 8, 25, then 42 degrees, under check_pack's limit of 45. It stops dead with the head on the counter (Bram's and Maple's, top 3.2 studs), and the chest and head carry on into it.
    work = D(-0.34, 0.9, -0.22)
    hm_psi = -10
    tap_up, tap_down = PLANE(hm_psi, 2), PLANE(hm_psi, -11)
    add("Keeper_Hammer", 72, True, [
        (0, "in", {"T": (7, 0, 0), "H": (9, 0, 0), "ra": tap_up, "la": work}),
        (4, "out", {"T": (9, 2, 0), "H": (11, 0, 0), "ra": tap_down}),
        (8, "in", {"T": (7, 0, 0), "H": (9, 0, 0), "ra": tap_up}),
        (12, "out", {"T": (9, 2, 0), "H": (11, 0, 0), "ra": tap_down}),
        (17, "io", {"T": (3, -8, 2), "H": (8, 5, 0), "ra": PLANE(hm_psi, 46)}),
        (22, "in", {"T": (-2, -14, 4), "H": (6, 8, 0), "ra": PLANE(hm_psi, 66)}),
        (25, "spring", {"T": (12, 8, -2), "H": (14, -3, 0), "ra": PLANE(hm_psi, -9)}),
        (33, "io", {"T": (8, 2, 0), "H": (10, 0, 0), "ra": PLANE(hm_psi, 0), "la": work}),
        (42, "io", {"T": (2, 0, 0), "H": (-4, -8, 0), "ra": D(0.35, 0.9, -0.12), "la": D(-0.3, 0.8, 0.5)}),
        (50, "io", {"H": (-6, 6, 5), "la": D(-0.2, 0.8, 0.56)}),
        (58, "io", {"H": (-4, -6, -3), "la": D(-0.36, 0.8, 0.46)}),
        (66, "io", {"T": (6, 0, 0), "H": (8, 0, 0), "ra": PLANE(hm_psi, 0), "la": work}),
    ], lag={"H": 1, "la": 1}, joints=UPPER)

    # ─── Polish round (ui/CONTRACT-polish.md): one sword swing, and the movement a player asked for ──────
    # ---- Swing_Single, 0.43 s, hit 0.17 s, ends on HoldSword: one big chop, from behind his head to low in front of him, with the chest folding into it. Swing_1 and Swing_3 get there in a jump of one frame;
    # this sweeps over 4 (12, 37, 37, 12 degrees), so at any frame rate there is an arc to see. The plane stands 36 degrees out from straight ahead, on one hinge the whole way, so the arm can't roll, the
    # blade's flat shows from the front, the side and behind, and it clears the body from behind. At the 0.2 s a fast clicker can restart it the sweep is 7/8 done and the arm is near HoldSword already,
    # so a restart lifts straight back up the same plane instead of whirling ----
    cut_psi = 36
    add("Swing_Single", 13, False, [
        (0, "io", guard),
        (3, "in", {"T": (-8, -16, -4), "H": (3, 12, 2), "ra": PLANE(cut_psi, 50), "la": D(0.22, 0.66, -0.72)}),
        (5, "out", {"T": (8, 2, 2), "H": (-2, 0, 0), "ra": PLANE(cut_psi, 0), "la": D(0.3, 0.1, -0.95)}),
        (7, "out", {"T": (18, 14, 4), "H": (-9, -10, -2), "ra": PLANE(cut_psi, -50), "la": D(0.3, -0.45, -0.84)}),
        (9, "io", {"T": (15, 12, 3), "H": (-7, -8, -2), "ra": PLANE(cut_psi, -56)}),
        (13, "lin", guard),
    ], lag={"H": 1, "la": 1}, joints=UPPER)

    # ---- Sprint, 0.4 s loop, RefSpeed 21: the chest well over his feet, arms pumping hard against the legs, a thigh driving high out front and a real moment off the ground each step. 21 studs/s is
    # 3.73 px a frame, so a foot on the floor moves back 3.73 px a frame. The feet land nearly under him and push off far behind, which is what puts the weight forward. The hips are lowest as he passes
    # over the foot and highest in the air, as in a real run; the rigid leg only touches near upright, so contact is about 2 frames of the 6 in a step. The head stays near level and square ----
    sprint_n = 12
    per_frame = 21.0 / (3.0 / 16.0) / 30.0
    land = 6.2
    # One leg's whole cycle, degrees from straight down (forward positive), frame 0 is landing: on the floor for 4 frames, then it trails, then the thigh whips through and comes back to meet the floor.
    sprint_leg = [math.degrees(math.asin((land - per_frame * i) / 12.0)) for i in range(5)] + [-57, -52, -17, 21, 52, 62, 49]
    keys = []
    for f in range(sprint_n):
        ph = 2 * math.pi * f / sprint_n
        z = 0.35 - 0.65 * math.cos(2 * math.pi * (f - 1.7) / 6)

        # Foot targets for the stance frames, so they run in a straight line along the floor; the swinging frames only need a direction.
        def foot(i):
            th = math.radians(sprint_leg[i % sprint_n])
            return (0.0, 12.0 * math.sin(th), z + 12.0 - 12.0 * math.cos(th))

        pose = legs_at(foot(f), foot(f + sprint_n // 2), z, hr=0.45 * math.sin(ph), hf=1.0, yaw=5.0 * math.cos(ph + 2 * math.pi * 2 / sprint_n))
        arm = 2 * math.pi * (f - 5) / sprint_n  # right arm furthest forward on frame 5, as the right leg is furthest back
        ra, la = 25 + 54 * math.cos(arm), 25 - 54 * math.cos(arm)
        chest = 9.0 * math.cos(arm) - pose["yaw"]  # the shoulders turn against the hips: world turn plus the hips' own, undone
        keys.append((f, "lin", dict(pose, **{
            "T": (23 + 1.6 * math.cos(2 * math.pi * (f - 2) / 6), chest, 2.2 * math.sin(ph)),
            "H": (-19 - 1.2 * math.cos(2 * math.pi * (f - 2) / 6), -0.85 * 9.0 * math.cos(arm), -2.2 * math.sin(ph)),
            "ra": D(0.13 - 0.08 * math.cos(arm), math.sin(math.radians(ra)), -math.cos(math.radians(ra))),
            "la": D(0.13 + 0.08 * math.cos(arm), math.sin(math.radians(la)), -math.cos(math.radians(la))),
        })))
    add("Sprint", sprint_n, True, keys, lag={"H": 0.5})

    # ---- Crouch_Idle, 3.0 s loop: the crouch (CROUCH_* at the top of this file), Sneak's pose exactly, and a slow breath: the chest straightens 0.8 degrees and the neck rises 0.22 px, the arms drift
    # forward a little after it. The legs stand straight and together, so nothing below the hips moves. The chest is keyed on the hips, so its drop stays the same whatever the legs do, and a change to
    # or from Sneak or Crouch_Walk doesn't pop ----
    ci_root = (0.0, -CROUCH_BACK, 0.0)

    def ci_pose(tilt, rise, arm, out):
        t = (tilt, 0.0, 0.0)
        return {"T": t, "H": (-tilt, 0, 0), "to": crouch_to(t, (0.0, 0.0, NECK_PX - CROUCH_DROP + rise), ci_root), "ra": arm_at(arm, out), "la": arm_at(arm, out)}

    add("Crouch_Idle", 90, True, [
        (0, "io", dict(legs_at((0, 0, 0), (0, 0, 0), 0.0, hf=-CROUCH_BACK), **ci_pose(CROUCH_TILT, 0.0, CROUCH_ARM, CROUCH_ARM_OUT))),
        (45, "io", ci_pose(CROUCH_TILT - 0.8, 0.22, CROUCH_ARM + 1.5, CROUCH_ARM_OUT + 0.02)),
    ], lag={"H": 3, "ra": 3, "la": 4})

    # ---- Crouch_Walk, 0.533 s loop, RefSpeed 7: the crouch carried low and steady on short steps. 7 studs/s is 1.24 px a frame. Each foot is down for 9 of the 16 frames and covers 11.2 px, from 5.6 px
    # ahead of its hip to 5.6 behind (28 degrees each way; the old clip's 14 px went to 38), so a foot is always on the floor. The legs swing under the hips, which stand CROUCH_BACK behind the neck.
    # The hips rise over each planted foot and drift 0.25 px toward it, and the chest takes neither: the neck stays where the crouch puts it, dipping 0.2 px with a half-degree nod at each plant. The
    # shoulders turn 1.8 degrees against the legs and the arms swing 5 degrees about the chest's line, the right arm forward as the left foot lands. The head stays level and looking ahead ----
    cw_n = 16
    cw_speed = 7.0 / (3.0 / 16.0) / 30.0
    cw_half = 5.6
    cw_down = 2.0 * cw_half / cw_speed

    def cw_foot(p):
        p %= cw_n
        if p < cw_down:
            return cw_half - cw_speed * p, 0.0, True
        u = (p - cw_down) / (cw_n - cw_down)
        return -cw_half + 2.0 * cw_half * (u * u * (3 - 2 * u)), 2.2 * math.sin(math.pi * u) ** 1.3, False

    keys = []
    for f in range(cw_n):
        fr, lr, on_r = cw_foot(f)
        fl, ll, on_l = cw_foot(f + cw_n / 2)
        ph = 2 * math.pi * f / cw_n
        arm = 2 * math.pi * (f - cw_n / 2) / cw_n
        sway = 0.25 * math.sin(ph)
        # Each foot stays on its own line, 2 px out, while the hips drift over it, so a planted foot doesn't slide sideways.
        right, left = (-sway, fr, lr), (sway, fl, ll)
        on_floor = [math.hypot(foot[0], foot[1]) for foot, on in ((right, on_r), (left, on_l)) if on]
        z = math.sqrt(144.0 - min(on_floor) ** 2) - 12.0
        t = (CROUCH_TILT + 0.5 * math.cos(2 * ph), 1.8 * math.cos(arm), 0.0)
        neck = (sway, 0.0, NECK_PX - CROUCH_DROP - 0.2 * math.cos(2 * ph))
        keys.append((f, "lin", dict(legs_at(right, left, z, hr=sway, hf=-CROUCH_BACK), **{
            "to": crouch_to(t, neck, (sway, -CROUCH_BACK, z)),
            "T": t,
            "H": (-t[0], -0.85 * t[1], 0.0),
            "ra": arm_at(CROUCH_ARM + 5.0 * math.cos(arm), 0.05),
            "la": arm_at(CROUCH_ARM - 5.0 * math.cos(arm), 0.05),
        })))
    add("Crouch_Walk", cw_n, True, keys, lag={"H": 1})

    # ---- Jump_New, 0.3 s, Next Fall_New: the jump has already started, so there is no crouch to see. The arms drive from behind him straight through and up, the chest opens, the lead thigh comes up and
    # the other leg folds under. Each arm stays on one upright plane, so it can't roll on the way past level ----
    jump_psi = 38
    add("Jump_New", 9, False, [
        (0, "lin", {"hip": (0, 0, 0), "T": (5, 0, 0), "H": (2, 0, 0), "ra": PLANE(jump_psi, -112), "la": PLANE(jump_psi, -112), "rf": (2, 0.5, 0), "lf": (-2, -1, 0)}),
        (3, "out", {"hip": (0, 0, 1.0), "T": (-7, 2, 0), "H": (-9, 0, 0), "ra": PLANE(jump_psi, 2), "la": PLANE(jump_psi, 2), "rf": (2.2, 5.5, 4.5), "lf": (-2.2, -2.5, 2)}),
        (6, "io", {"hip": (0, 0, 2.0), "T": (-5, 3, -1), "H": (-8, -2, 0), "ra": PLANE(jump_psi, 46), "la": PLANE(jump_psi, 46), "rf": (2.4, 8, 8), "lf": (-2.4, -4.5, 5)}),
        (9, "lin", {"hip": (0, 0, 2.2), "T": (0, 2, 0), "H": (-3, -1, 0), "ra": PLANE(jump_psi, 42), "la": PLANE(jump_psi, 42), "rf": (2.6, 6.5, 7.5), "lf": (-2.6, -5, 5)}),
    ], lag={"H": 1, "la": 0.5})

    # ---- Fall_New, 0.8 s loop: arms up and out above his shoulders, flapping slowly out of step, the legs trailing behind, head tipped down at what's coming. Well above level, or it's a T-pose ----
    fall_psi = 68
    add("Fall_New", 24, True, [
        (0, "io", {"body": (7, 0, -1.5), "hip": (0, 0, 1.6), "T": (-5, 1, 0), "H": (11, 0, 0), "ra": PLANE(fall_psi, 36), "la": D(0.74, 0.28, 0.58), "rf": (2.4, -1.5, 3.2), "lf": (-2.4, -5.5, 3.8)}),
        (12, "io", {"body": (9, 0, 1.5), "T": (-3, -1, 0), "H": (13, 0, 0), "ra": PLANE(fall_psi, 52), "la": D(0.62, 0.26, 0.74), "rf": (2.4, -4, 3.2), "lf": (-2.4, -3, 3.8)}),
    ], lag={"H": 2, "la": 3, "lf": 2})

    return made
