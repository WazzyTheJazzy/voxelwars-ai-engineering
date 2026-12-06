# Crouch clips: Release 1 "Controls", step 1c (the animation part)

2026-11-10. Offline work only: Blender 5.1.1 headless, node, StyLua, Python. Nothing in Studio, `src-mirror/`, any game script or Config was touched. Nothing is committed.

**Status: ready for Aiden's look gate.** `check_pack` passes. The before/after strip is `art/anim/strip-crouch-before-after.png`, and `art/anim/AnimationData.rbxmx` is written for Insert from File.

## What was wrong (measured in Blender, Crouch_Idle frame 0)

- The chest leaned 28 degrees about the **hips**, so the neck went 7.1 px (1.34 studs) forward of his feet's origin and 2.9 px down.
- The head followed the neck out front, still pitched 4 degrees forward.
- The arms were 20 degrees forward of the chest's line, which in the world is 8 degrees behind vertical, so they hung straight down off a leaning body.
- The straight legs stood scissored: one foot 4.1 px forward (20 degrees), the other 5.0 px back (25 degrees).
- Crouch_Walk swung those straight legs from +33 to -38 degrees.

## The new pose: Minecraft's sneak

The numbers live in one place, `tools/anim/pack_clips.py` CROUCH_*:

| | before | after |
|---|---|---|
| Chest lean | 28 deg about the hips | **24 deg about the neck**: a RootJoint turn plus a `to` key (`crouch_to`), a top-pivot tilt on the existing hip joint |
| Neck (r, f, u) | (0, +7.1, 21.1) px | **(0, 0, 21) px**: over his feet's origin, 3 px (0.56 studs) down |
| Head | 4 deg forward | **level** (Neck -24 deg against the chest's 24) |
| Arms | 20 deg forward of the chest line (8 deg behind vertical) | **4 deg forward of the chest line, 2.3 deg out**: along the chest, 20 deg behind vertical in the world, hands beside the thighs |
| Legs | scissored +20 / -25 deg, hips 1.1 px down | **straight and together, 4.5 px (0.84 studs) behind the neck**; hips at full height |
| Torso bottom | 1.5 px ahead of the origin, 10.5 px up | 4.88 px behind the origin, 10.04 px up |
| RootJoint at rest (studs, Roblox axes) | (0, -0.281, -0.281) | (0, -0.368, +0.915) |
| Idle breath (3 s loop) | lean 28 to 26.8 deg, chest up 0.25 px | lean 24 to 23.2 deg, neck up 0.22 px, arms 4 to 5.5 deg (lag 3-4 frames) |

The legs are 4.5 px back, not the brief's "about 4": at 4.5 they sit under the chest's lower edge instead of poking out in front of it. Minecraft uses 4 px with a 28.6 degree lean.

## Crouch_Walk stride

| | before | after |
|---|---|---|
| Loop | 20 frames, 0.667 s | **16 frames, 0.533 s** |
| RefSpeed | 7 | 7 (unchanged; FOOT_FIT still 7.0) |
| A foot on the floor | 11.25 of 20 frames | 9 of 16 frames (a foot is always down) |
| Distance a planted foot travels | 14 px (2.63 studs), +6.6 to -7.4 px from the hip | **11.2 px (2.1 studs), +5.6 to -5.6 px** |
| Leg swing | +33 / -38 deg | **+/-27.8 deg** |
| Distance per cycle | 4.67 studs | 3.73 studs |
| Upper body | lean 28 +/-0.8, turn +/-3.5, side lean +/-1.4, arms 20 +/-15 deg | lean 24 +/-0.5 (a nod at each plant), neck dips 0.2 px at each plant, shoulders turn +/-1.8, arms 4 +/-5 deg (the right arm forward as the left foot lands), head level |
| Hips | bob, sway 0.35 px | bob up to 0.82 px, sway 0.25 px toward the planted foot; the chest takes neither |

The feet stay on their own lines (2 px out) while the hips sway, so a planted foot doesn't slide sideways.

## Sneak

`author_clips.py`'s Sneak table is the same pose. Root carries the legs back, and the Torso key puts the neck back over the origin. Sneak plays only with Theme.Polish off; `check_crouch` holds both crouch clips to it.

Sneak was an old, byte-locked clip, so `check_pack.py` names it in CHANGED_OK, with its reason.

## Checks

**Pipeline, in order:**

1. Blender `author_clips.py` + `export_clips.py` (exit 0).
2. `node tools/anim/clips_to_luau.mjs` (exit 0).
3. StyLua with the game's stylua.toml: exit 0, `--check` clean.
4. `python tools/anim/check_pack.py art/anim/clips.before-polish.json`: exit 0.

**Other checks:**

- `AnimationData.luau` uses LF line endings only.
- New Version: `1a6839b341ed`.
- Baseline: rerunning the unchanged pipeline first reproduced the committed `clips.json` exactly; only the `exported` stamp differed.
- After the change, against the committed `clips.json`, only Crouch_Idle, Crouch_Walk and Sneak differ. All 73 other clips are byte-identical.

**check_pack.** `before` is the committed clips run through the same check.

| line | before | after |
|---|---|---|
| FEET Crouch_Walk: a foot near the floor | 20 of 20 frames | 16 of 16 frames |
| Planted foot speed, against 7 (+/-20%) | 5.8 to 7.0 studs/s | 5.7 to 7.0 studs/s |
| Swinging foot brushes past | 4 frames | 6 frames |
| Deepest through the floor | 0.00 studs | 0.00 studs |
| SNEAK Crouch_Idle (chest / position / head) | 0.0 deg / 0.000 / 0.0 | 0.0 deg / 0.000 / 0.0 |
| SNEAK Crouch_Walk (limits 2.5 deg, 0.06 studs) | 1.3 deg / 0.047 / 1.2 | 1.9 deg / 0.029 / 1.5 |
| HOLD Crouch_Walk under HoldSword at 0.6 | +17 to +29 deg, turn 1.8 a frame | +15 to +19 deg, turn 0.7, roll 0.0 |
| HOLD Crouch_Walk under HoldItem / HoldBlock | +14..+26 / +20..+32 deg | +12..+15 / +18..+21 deg |
| OLD CLIPS vs before-polish | Keeper_Beckon, Keeper_Hammer, Keeper_Wave differ (allowed) | the same three, plus Sneak (allowed, reason filed) |
| Rotation limit | 0 over | 0 over; Crouch_ stays never-exempt |
| PROBLEMS | 0 | **0** |

The slowest planted foot is the landing frame, when the new front foot comes down while the back one is still on the floor. A rigid leg can't touch at both reaches, so one foot hovers about 0.08 studs for a frame. The old clip shows the same pattern (5.8).

The HOLD pitches are measured against the chest. Under HoldSword, the crouched right arm now hangs 5-9 degrees behind vertical in the world, with the sword at the thigh. The old crouch held it 1 degree forward to 11 degrees back.

## What the main session needs to change (not changed here)

- **`Config.luau` 2020, `StrideStuds.Crouch = 2.33` → `1.87`.**
  - The row is "half a cycle of each clip at its RefSpeed": 0.5333 s × 7 / 2 = 1.867.
  - Left at 2.33, crouch footsteps land every 1.25 Crouch_Walk steps instead of on each plant.
  - AudioProbe's expected step count reads the same row, so it follows on its own.
- **`StepScale.Crouch = 0.5`: no change.** AudioCharacters uses it only as the crouch step's volume scale.
- **C60 (`CutsceneProbe.luau` 1182-1187): no tolerance change.**
  - Crouch_Idle's own breath now moves the RootJoint 0.023 studs in Y; it was 0.044.
  - Crouch_Walk's RootJoint Y range is 0.059 studs; it was 0.082.
  - `C60_LIVE_TOLERANCE = 0.08` keeps its margin.
  - Only the comment on 1187 ("Crouch_Idle's own breath is 0.044 of this") is now stale: 0.023.
  - C60's path checks compare compose with and without the action, so they do not depend on the crouch pose.
- **RootMaxDeg:** the crouch lean is 24 degrees now (it was 28), so a RootAdd action over a crouch has 14 degrees left under RootMaxDeg 38 (it was 10). The plan's lower crouch RootMaxDeg is still the main session's call.
- **CameraOffset:** the head sinks 3 px = 0.56 studs, which matches the plan's 0.6-stud CameraOffset drop.

## Installing (Aiden's one manual step, after the look gate)

- **File:** `art/anim/AnimationData.rbxmx`, 392,026 bytes. It wraps a ModuleScript named `AnimationData_New`, in the same layout as the 2026-11-03 install.
- **Source:** 391,814 characters (LF), 15,653 lines.
  - djb2 `1710091370` (the mirror's variant: 5381, ×33 + byte, mod 2^32).
  - sha256 `dddcf3a52941f1c3…`.
  - Version `1a6839b341ed`.
  - The Source is over Studio's 200,000-character write limit, so it goes in by File > Insert from File (Import Roblox Model). It lands in Workspace.
- **Then the main session:**
  1. Checks bytes and djb2.
  2. Replaces `ReplicatedStorage.Shared.AnimationData`.
  3. Renames the new module.
  4. Runs the mirror.

## Look gate: the strip

`art/anim/strip-crouch-before-after.png` shows three views: his right side, his face, and the 28-degree three-quarter the other strips use. Each view has a BEFORE row with an AFTER row under it.

Each row holds:
- standing Idle, for scale;
- Crouch_Idle at its start and at the top of its breath;
- nine frames through one Crouch_Walk cycle.

The red tick on the floor is the rig's origin, where the HumanoidRootPart stands: in the AFTER side row the head sits right over it.

To re-render: `tools/anim/render_crouch_strip.py` with `VW_CROUCH_BEFORE=<an older vw_anim.blend>`. The BEFORE rows came from the committed `.blend` saved at the start of this session.

**First person is not in this strip.** The first-person camera follows the HumanoidRootPart plus `Humanoid.CameraOffset`, not the animated head, so what first person shows changes only with the main session's CameraOffset work. Its in-play stills (C162) cover that.

`strip-polish-moves.png` was re-rendered too: Crouch_Walk at 16 frames, and the Sneak / Crouch_Idle / Crouch_Walk comparison row.

## For the in-play checks (C161, C162)

- **The legs draw 0.84 studs behind the HumanoidRootPart.** Backing up to an edge to bridge, the drawn feet hang that much further over the drop than the root does. Minecraft does the same.
- **`CharacterRig` makes the Torso collidable.**
  - Crouched, its lower back edge now reaches 0.76 studs past the root's back face (the root is 1 stud deep).
  - The old crouch pushed the chest 1.17 studs past the root's front face instead, so facing a wall it pushed you back.
  - Watch for a nudge forward when crouching with your back to a wall. The Hitbox is welded, so hits are unaffected.
- **Under a Hold the crouched right arm hangs nearly straight** (above). Judge it in the stills.

## Files

**Changed:**
- `tools/anim/pack_clips.py`: CROUCH_*, `torso_top`, `crouch_to`, `arm_at`; Crouch_Idle and Crouch_Walk re-authored.
- `tools/anim/author_clips.py`: the Sneak table and the header note.
- `tools/anim/check_pack.py`: Sneak in CHANGED_OK.
- `tools/anim/render_pack_strips.py`: Crouch_Walk rows at 16 frames, and a pose reset per cell. The standing Idle reference cells had been drawn with the previous clip's legs.
- `art/blender/README.md`.

**Regenerated:**
- `art/anim/clips.json`
- `art/anim/AnimationData.luau`
- `art/anim/AnimationData.rbxmx`
- `art/anim/strip-polish-moves.png`
- `art/blender/vw_anim.blend` and `.blend1` (tracked caches the pipeline rewrites)

**New:**
- `tools/anim/render_crouch_strip.py`
- `art/anim/strip-crouch-before-after.png`
- this report

**Rollback:**
1. Run `git restore` on the changed and regenerated files above.
2. Delete the three new files.
3. Studio needs nothing; it was never touched.
