"""frames.py: the target rig frames (studs, rig space: +X the rig's right, +Y up, -Z its front, y = 0 at the soles).

Direction A ("today's frame"): the R15 Blocky joints read from Hub.People.Fairgoer2 (2026-10-21, read-only), exactly.
The parts tile today's body on the 0.25-stud grid without overlapping (today's MeshParts overlap at the joints, so a
part cannot keep its MeshPart's own box): the body's outline within about a quarter stud of today's (the torsos 2.0
wide against 1.94-1.99 and 1.0 deep like today's), the foot 1.0 long. frame_a2 grows the head to 2 studs (the shipped
"A"). A character may add voxels outside a box where its Meshy model has them (character.py's overflow: hair, a chest,
a skirt, a prop).
Direction B ("chibi"): a 2-stud head, a short round body, short limbs; its own joints (not shipped).

Each part: the box it fills at rest (lo, hi), and its bone: the proximal joint (pivot), the axis it runs along
(down for limbs, up for the head and torso), its parent part, and the joint's R15 name.
"""
SOLE = 3.19  # Fairgoer2's root above its soles (report 141: PivotAboveFeet 3.19)


def _y(v):
    return round(v + SOLE, 3)


# R15 Blocky joints, root-relative (Fairgoer2's attachments), as heights above the soles
R15 = {
    "Neck": (0.0, _y(1.099)),
    "RightShoulder": (0.972, _y(0.847)), "LeftShoulder": (-0.972, _y(0.847)),
    "RightElbow": (1.472, _y(0.073)), "LeftElbow": (-1.472, _y(0.073)),
    "RightWrist": (1.472, _y(-0.734)), "LeftWrist": (-1.472, _y(-0.734)),
    "Waist": (0.0, _y(-0.599)), "Root": (0.0, _y(-1.0)),
    "RightHip": (0.498, _y(-1.0)), "LeftHip": (-0.498, _y(-1.0)),
    "RightKnee": (0.498, _y(-1.921)), "LeftKnee": (-0.498, _y(-1.921)),
    "RightAnkle": (0.498, _y(-2.930)), "LeftAnkle": (-0.498, _y(-2.930)),
}


def _limbs(side, sx, shoulder, elbow, wrist, hip, knee, ankle, arm, leg, yb):
    """The arm and leg parts of one side. sx = +1 right, -1 left. yb: the box heights."""
    s = "Right" if sx > 0 else "Left"
    ax0, ax1 = sorted((sx * arm[0], sx * arm[1]))
    lx0, lx1 = sorted((sx * leg[0], sx * leg[1]))
    return {
        s + "UpperArm": dict(lo=(ax0, yb["ua"][0], -arm[2]), hi=(ax1, yb["ua"][1], arm[2]), pivot=shoulder, axis="down",
                             parent="UpperTorso", joint=s + "Shoulder"),
        s + "LowerArm": dict(lo=(ax0, yb["la"][0], -arm[2]), hi=(ax1, yb["la"][1], arm[2]), pivot=elbow, axis="down",
                             parent=s + "UpperArm", joint=s + "Elbow"),
        s + "Hand": dict(lo=(ax0, yb["h"][0], -arm[2]), hi=(ax1, yb["h"][1], arm[2]), pivot=wrist, axis="down",
                         parent=s + "LowerArm", joint=s + "Wrist"),
        s + "UpperLeg": dict(lo=(lx0, yb["ul"][0], -leg[2]), hi=(lx1, yb["ul"][1], leg[2]), pivot=hip, axis="down",
                             parent="LowerTorso", joint=s + "Hip"),
        s + "LowerLeg": dict(lo=(lx0, yb["ll"][0], -leg[2]), hi=(lx1, yb["ll"][1], leg[2]), pivot=knee, axis="down",
                             parent=s + "UpperLeg", joint=s + "Knee"),
        s + "Foot": dict(lo=(lx0, yb["f"][0], -leg[2] - yb["toe"]), hi=(lx1, yb["f"][1], leg[2]), pivot=ankle,
                         axis="down", parent=s + "LowerLeg", joint=s + "Ankle"),
    }


def frame_a():
    j = R15
    # toe 0 (report 203): the foot is 1.0 long, 4 voxels, like today's MeshPart (1.001). The 1.25-long foot of report
    # 198 dipped 0.19 stud into the ground in the walk's stride (report 199: -0.186 against today's -0.036).
    yb = dict(ua=(3.25, 4.25), la=(2.5, 3.25), h=(2.0, 2.5), ul=(1.25, 2.25), ll=(0.5, 1.25), f=(0.0, 0.5), toe=0.0)
    parts = {
        "Head": dict(lo=(-0.75, 4.25, -0.75), hi=(0.75, 5.75, 0.75), pivot=j["Neck"], axis="up", parent="UpperTorso",
                     joint="Neck"),
        "UpperTorso": dict(lo=(-1.0, 2.75, -0.5), hi=(1.0, 4.25, 0.5), pivot=j["Waist"], axis="up",
                           parent="LowerTorso", joint="Waist"),
        "LowerTorso": dict(lo=(-1.0, 2.25, -0.5), hi=(1.0, 2.75, 0.5), pivot=j["Root"], axis="up", parent=None,
                           joint="Root"),
    }
    for sx in (1, -1):
        s = "Right" if sx > 0 else "Left"
        parts.update(_limbs(s, sx, j[s + "Shoulder"], j[s + "Elbow"], j[s + "Wrist"], j[s + "Hip"], j[s + "Knee"],
                            j[s + "Ankle"], arm=(1.0, 2.0, 0.5), leg=(0.0, 1.0, 0.5), yb=yb))
    return dict(name="A", parts=parts, hat_base=5.75, height=5.75, pivot_above_feet=SOLE, grid=0.25)


def frame_b():
    yb = dict(ua=(2.0, 2.5), la=(1.5, 2.0), h=(1.25, 1.5), ul=(1.0, 1.5), ll=(0.5, 1.0), f=(0.0, 0.5), toe=0.25)
    j = {
        "Neck": (0.0, 2.75), "Waist": (0.0, 1.75), "Root": (0.0, 1.5),
        "RightShoulder": (0.75, 2.6), "LeftShoulder": (-0.75, 2.6),
        "RightElbow": (1.125, 2.0), "LeftElbow": (-1.125, 2.0),
        "RightWrist": (1.125, 1.5), "LeftWrist": (-1.125, 1.5),
        "RightHip": (0.375, 1.5), "LeftHip": (-0.375, 1.5),
        "RightKnee": (0.375, 1.0), "LeftKnee": (-0.375, 1.0),
        "RightAnkle": (0.375, 0.5), "LeftAnkle": (-0.375, 0.5),
    }
    parts = {
        "Head": dict(lo=(-1.0, 2.75, -1.0), hi=(1.0, 4.75, 1.0), pivot=j["Neck"], axis="up", parent="UpperTorso",
                     joint="Neck"),
        "UpperTorso": dict(lo=(-0.75, 1.75, -0.5), hi=(0.75, 2.75, 0.5), pivot=j["Waist"], axis="up",
                           parent="LowerTorso", joint="Waist"),
        "LowerTorso": dict(lo=(-0.75, 1.5, -0.5), hi=(0.75, 1.75, 0.5), pivot=j["Root"], axis="up",
                           parent=None, joint="Root"),
    }
    for sx in (1, -1):
        s = "Right" if sx > 0 else "Left"
        parts.update(_limbs(s, sx, j[s + "Shoulder"], j[s + "Elbow"], j[s + "Wrist"], j[s + "Hip"], j[s + "Knee"],
                            j[s + "Ankle"], arm=(0.75, 1.5, 0.25), leg=(0.0, 0.75, 0.5), yb=yb))
    return dict(name="B", parts=parts, hat_base=4.75, height=4.75, pivot_above_feet=None, grid=0.25)


def frame_a2():
    """Frame A with a 2-stud head (8 x 8 face): today's joints, only the head grows (the neck joint stays)."""
    f = frame_a()
    f["name"] = "A2"
    f["parts"]["Head"] = dict(lo=(-1.0, 4.25, -1.0), hi=(1.0, 6.25, 1.0), pivot=R15["Neck"], axis="up",
                              parent="UpperTorso", joint="Neck")
    f["hat_base"] = 6.25
    f["height"] = 6.25
    f["face_from"] = "B"
    # report 203: the head's lowest rows step in from the shoulders (character.py jaw_rule): the outer column of the
    # lowest 2 rows, and any voxel outside the head box sideways in the lowest 4
    f["jaw"] = {"rows": 2, "side_rows": 4}
    return f


FRAMES = {"A": frame_a, "B": frame_b, "A2": frame_a2}
