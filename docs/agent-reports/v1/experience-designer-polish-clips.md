=== EXPERIENCE REPORT ===
Run: VoxelWars one-shot, polish round, slice 1, clip authoring (game root T-Interactive/games/voxelwars/)
Studio: none (not opened, not touched)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-polish-clips.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md
Mode: build

SUMMARY: The keeper's arm no longer whirls: Keeper_Hammer's worst roll goes from 57.1 to 4.6 degrees a frame and Keeper_Beckon's from 64.8 to 10.2. Six new clips and the first-person data are built, and check_pack reports PROBLEMS: 0. The hammer needs a new grip, and nobody has seen any of this moving.

SWING CLIP: Swing_Single, authored new, for anim.Voxel.Combo = { "Swing_Single" }.
- **Swing_1 doesn't read as a full swing.** Its strike is a jump of one frame (90 degrees, frame 3 to 4). The hand goes up across his face and the next frame it is low at his side. The blade mostly moves sideways with the arm, so no arc is seen.
- **Swing_3 is closer, but it isn't clean.** It jumps 116 degrees in a frame, rolls 68 degrees a frame on the rise, and hides the blade at the hit from behind. It stays as ToolSwing, as the contract says.
- **Swing_Single is one overhead chop, in one upright plane 36 degrees out from straight ahead.**
  - The cut takes 4 frames: 13, 37, 37, 13 degrees. So there are steps of an arc to see at 30 fps.
  - Hit at 0.17 s, total 0.433 s. It starts and ends 1.8 degrees from HoldSword, like the old three.
  - Worst roll is 5.0 degrees a frame. The wind-up is the fast part, 55 degrees in its worst frame, and it has a named exemption.
- **Restart.** At the 0.2 s a click can restart it, the cut is 7/8 done and the arm has 88 degrees to go back to the top of the wind-up. Swing_1 has 128 and Swing_3 has 162. It lifts back up the same plane, so it should chop rather than flail.
- **A limit from the grip.** The sword grip holds the blade 135 degrees off the arm. In the wind-up the blade is behind his head from the front and hidden by the arm from the side. From behind, it is hard to see after the hit. See issue #2.

CLIPS AND ROWS. Masks: all = every joint; upper = RootJoint, Neck, Right Shoulder, Left Shoulder. A clip's data holds only the joints in its mask.
| Clip | Length s | Loop | Joints | Layer | FadeIn | FadeOut | Mask | Next | RefSpeed | Other |
|---|---|---|---|---|---|---|---|---|---|---|
| Swing_Single | 0.4333 | no | 4 | Action | 0.04 | 0.08 | upper | none | none | RootAdd true, hit 0.17 |
| Sprint | 0.4 | yes | 6 | Base | 0.15 | 0.15 | all | none | 21 | |
| Crouch_Idle | 3.0 | yes | 6 | Base | 0.2 | 0.2 | all | none | none | rate 1 |
| Crouch_Walk | 0.6667 | yes | 6 | Base | 0.15 | 0.15 | all | none | 7 | |
| Jump_New | 0.3 | no | 6 | Base | 0.08 | 0.08 | all | Fall_New | none | |
| Fall_New | 0.8 | yes | 6 | Base | 0.12 | 0.12 | all | none | none | |

Keeper_Hammer, Keeper_Beckon and Keeper_Wave keep their rows, lengths and masks. New rows go behind both switches.

What each new clip does:
- **Sprint:**
  - 23 degree lean (Run has 8), with the head held near level and square.
  - Arms pump opposite the legs, 79 degrees forward to 29 back in the chest's frame. A thigh drives to 62 degrees.
  - Stride fits 21 studs/s: the planted foot goes back at 21.4 studs/s.
  - A foot is near the floor on 4 of 12 frames, none on 8. That is the flight phase.
- **Crouch_Walk:**
  - Sneak's chest (28 degrees, 0.28 studs down, 0.28 forward), carried steady while the legs step at 3 steps a second.
  - A planted foot goes back at 5.8 to 7.0 studs/s against 7.
- **Crouch_Idle:** the same chest, feet set apart, a 3 s breath. It matches Sneak's first frame exactly.
- **Jump_New:** arms drive from behind him to above his shoulders, the lead thigh comes up, the other leg folds. Nothing rolls.
- **Fall_New:** arms 36 to 52 degrees above level, out of step, legs trailing, head tipped down.
- **Under the Hold layer at 0.6:** the right arm still swings, in the same direction, with less travel. It stays smooth with nothing rolling (numbers in CHECK_PACK). With a sword, Sprint's arm runs +4 to +47 degrees forward of hanging. strip-polish-moves.png draws this.

ROTATION LIMIT: check_pack fails any joint turning more than TURN_LIMIT = 45 degrees in a frame, and any arm rolling more than ROLL_LIMIT = 15 degrees a frame about its own axis. The clips are sampled at 30 fps as the player lerps them. Keeper_ and the new movement clips can never be excused. 28 clips are excused on turn and 24 on roll, by name, each with a reason in the file.

BEFORE AND AFTER, degrees per frame, worst frame in brackets:
| Clip | Turn before | Turn after | Roll before | Roll after | Change |
|---|---|---|---|---|---|
| Keeper_Hammer | 74.8 (24) | 41.7 (24) | 57.1 (24) | 4.6 (37) | re-keyed |
| Keeper_Beckon | 69.4 (32) | 24.4 (25) | 64.8 (32) | 10.2 (32) | re-keyed |
| Keeper_Wave | 40.5 (4) | 40.5 (4) | 20.6 (10) | 0.6 (4) | re-keyed |
| Keeper_Shrug | 44.2 | same | 1.8 | same | none, passes |
| Keeper_CountCoins | 13.3 | same | 8.5 | same | none, passes |
| Keeper_Polish | 7.7 | same | 4.1 | same | none, passes |

- **Proof:** the saved Keeper_Beckon and Keeper_Hammer both fail the limit and the new ones pass. check_pack counts a problem if either saved clip ever stops failing.
- **Why Keeper_Wave changed, beyond the contract's two:** it had the same fault, smaller, and is over the roll limit. Its waves rolled the arm and hammer about 30 degrees each way. It plays only with Voxel3D on. The timing is unchanged and the arm's direction stays within 2.6 degrees of the old clip on every frame. The contract's line naming two clips needs a third.
- **The cause in all three:** the arm changed direction near straight up, where the shortest arc from hanging spins. Each arm now stays in one upright plane through the waves and the blow, so it is one hinge.
- **Keeper_Hammer's blow:** 8, 25, then 42 degrees over 3 frames, stopping dead on the counter with the chest and head carrying on. Timing is unchanged: taps, blow at 0.83 s, inspect. Aiden's "keeper looks good" was about the old pose, so check this one. The hammer is no longer held flat across his chest; it now stands in front of him and comes down on the counter.
- **Keeper_Beckon:** the arm holds a 50 degree twist so the hammer stands up. The twist turns in over the first frames, while the arm is still low (peak about 10 degrees a frame). The coin still turns edge on at the top on Maple, as before.

NEW GRIP: required for Keeper_Hammer, and it must ship with these clips. MetaConfig.KeeperProps.Keeper_Hammer, Prop_Hammer, Right Arm:
CFrame.new(-0.1302, -1.4959, -0.3468, 0.9848, -0.1736, 0, -0.1533, -0.8695, 0.4695, -0.0815, -0.4623, -0.8829)
- **Why:** the old handle lay nearly along the shoulder's hinge, so raising the arm spun the hammer about its own handle, and only a huge arm twist could stand it up. This handle runs in the swing plane, 28 degrees off the arm and 10 degrees across his body, striking face leading. No twist is needed in the blow.
- **Head up:** the handle stays 8 to 87 degrees above level through taps and blow.
- **Where it lands, worked out from the clip data and this C0:** at the blow the head's lowest point is 3.11 studs against a counter top of 3.2, so about 0.09 studs in, about 3.5 studs in front of him, with the fist above the top at 3.54. Taps reach 3.17.
- **With the old C0 these clips look wrong.** The strips use this C0 through pack_clips.hammer_c0(). It has not been welded in Studio.

ANIMATION DATA:
- Version 2ef813e2e35a, 76 clips, 393,205 bytes, djb2 3566184731 (the script's own output).
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\anim\AnimationData.luau
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\anim\AnimationData.rbxmx (393,417 bytes on disk, instance name AnimationData_New). It goes in by file.
- Clip text in the module compared with the committed one: 67 of 70 identical; the 3 above differ; 6 added. Baseline: a rebuild before any change reproduced all 70 clips exactly.
- StyLua clean; Selene 0 errors, 0 warnings. PropClipData did not change.

FIRST PERSON: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\anim\ViewModelClips.luau, 9,049 bytes, --!strict, returns a table, format at the top.
| Motion | Length s | Loop | Notes |
|---|---|---|---|
| Idle | 3.2 | yes | breath and sway |
| Walk | 0.6667 | yes | RefSpeed 16, the same length as Walk |
| Swing | 0.25 | no | no wind-up, the cut is over by 0.1 s, then home underneath |
| Mine | 0.4 | yes | bites at 0.13 s, like Mine_New |
| Place | 0.14 | no | inside PlaceRepeat 0.16 s |
| Eat | 0.8 | no | to the mouth by 0.13 s, then 3 bobs |
| Equip | 0.2 | no | up from below the screen |
| Bow | 2.53 | no | HoldLast, on Bow_Draw_New's clock, so play it at that rate |

- **One thing differs from a plain rigid view model, and the scripter must follow it:** R turns only the item and hand, about the fist. The arm is aimed each frame from the fist at a fixed Shoulder point off screen. A rigid arm turned as far as a chop turns stood up in front of the camera (I drew it).
- **The rest pose is a suggestion:** SuggestedRest is what the strip used, and the scripter tunes it.
- **Swing tip on screen, per 1/30 s, in fractions of the screen (x, y):** (0.57, 0.65), (0.41, 0.54), (0.33, 0.37), (0.30, 0.29), then home. The diagonal cut is short of the full width of the screen.

STRIPS (C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\anim\):
- strip-polish-swing.png: Swing_1, Swing_3 and Swing_Single with the real sword, from the front, his right side and behind.
- strip-polish-moves.png: Sprint and Crouch_Walk front and side, each also under HoldSword, Run for comparison, Crouch_Idle, Sneak beside the crouch clips, Jump_New and Fall_New front and side.
- strip-polish-keepers.png: Keeper_Hammer, Keeper_Beckon and Keeper_Wave behind the counter, front and side, hammer at the new grip; Beckon and Wave with the coin, Beckon with the rag.
- strip-polish-viewmodel.png: the motions from the camera, FOV 70. The sword stands in for food and the bow.
- strip-keepers.png: redrawn, because three of its clips and the grip changed.

CHECK_PACK (python tools/anim/check_pack.py art/anim/clips.before-polish.json; the 16 Idle hand-over lines, all 0.0 degrees, are left out):
OLD CLIPS: 70, identical 67, differ ['Keeper_Beckon', 'Keeper_Hammer', 'Keeper_Wave']
   allowed Keeper_Beckon: Aiden: the arm spins. It rolled 65 degrees in a frame
   allowed Keeper_Hammer: Aiden: the arm spins. It rolled 57 degrees in a frame
   allowed Keeper_Wave: the same fault, smaller: 21 degrees of roll in a frame, past ROLL_LIMIT, about 30 degrees each way with a hammer in the hand
NEW CLIPS: 6
Crouch_Idle         3.000s loop=True  joints=6 keys=  16 bytes=   868
Crouch_Walk         0.667s loop=True  joints=6 keys=  80 bytes=  4095
Fall_New            0.800s loop=True  joints=6 keys=  40 bytes=  2105
Jump_New            0.300s loop=False joints=6 keys=  41 bytes=  1963 budget 0.3 (the old Jump) ok
Sprint              0.400s loop=True  joints=6 keys=  72 bytes=  3700
Swing_Single        0.433s loop=False joints=4 keys=  53 bytes=  1962 budget 0.45 (HitInvulnerability) ok
Keeper_Beckon       1.200s loop=False joints=3 keys=  55 bytes=  2076 (changed)
Keeper_Hammer       2.400s loop=True  joints=4 keys= 112 bytes=  4000 (changed)
Keeper_Wave         1.200s loop=False joints=3 keys=  50 bytes=  1811 (changed)
new clip json bytes: 14693
HAND OVER Swing_1/Right Shoulder vs HoldSword: start 1.8 deg, end 1.8 deg
HAND OVER Swing_2/Right Shoulder vs HoldSword: start 1.8 deg, end 1.8 deg
HAND OVER Swing_3/Right Shoulder vs HoldSword: start 1.8 deg, end 1.8 deg
HAND OVER Swing_Single/Right Shoulder vs HoldSword: start 1.8 deg, end 1.8 deg
HAND OVER Place_Right/Right Shoulder vs HoldBlock: start 0.0 deg, end 0.0 deg
HAND OVER Eat_Steak/Right Shoulder vs HoldItem: start 0.0 deg, end 0.0 deg
HAND OVER Eat_Apple/Right Shoulder vs HoldItem: start 0.0 deg, end 0.0 deg
ROTATION LIMIT: turn 45 degrees a frame on any joint, roll 15 degrees a frame about the arm. 76 clips
   28 clips excused on turn by name, each with its reason in this file. Excuses not needed: none
   24 clips excused on roll by name, each with its reason in this file. Excuses not needed: none
   PROOF Keeper_Beckon  saved turn  69.4 (frame 32) roll  64.8 (frame 32) fails; now turn  24.4 (frame 25) roll  10.2 (frame 32) passes
   PROOF Keeper_Hammer  saved turn  74.8 (frame 24) roll  57.1 (frame 24) fails; now turn  41.7 (frame 24) roll   4.6 (frame 37) passes
   PROOF Keeper_Wave    saved turn  40.5 (frame 4) roll  20.6 (frame 10) fails; now turn  40.5 (frame 4) roll   0.6 (frame 4) passes
FEET Sprint: a foot near the floor on 4 of 12 frames, none on 8. Planted, it goes back at 21.4 to 21.4 studs/s, against 21. A swinging foot brushes past it on 2 frames. Deepest through the floor 0.04 studs
FEET Crouch_Walk: a foot near the floor on 20 of 20 frames, none on 0. Planted, it goes back at 5.8 to 7.0 studs/s, against 7. A swinging foot brushes past it on 4 frames. Deepest through the floor 0.00 studs
SNEAK Crouch_Idle: chest 0.0 deg and 0.000 studs off Sneak's, head 0.0 deg
SNEAK Crouch_Walk: chest 1.3 deg and 0.047 studs off Sneak's, head 1.2 deg
HOLD Sprint under HoldSword at 0.6: right arm +4 to +47 degrees forward of hanging, turn 10.8 a frame, roll 0.9
HOLD Sprint under HoldItem at 0.6: right arm +1 to +44 degrees forward of hanging, turn 10.8 a frame, roll 0.5
HOLD Sprint under HoldBlock at 0.6: right arm +7 to +50 degrees forward of hanging, turn 10.8 a frame, roll 0.5
HOLD Crouch_Walk under HoldSword at 0.6: right arm +17 to +29 degrees forward of hanging, turn 1.8 a frame, roll 0.1
HOLD Crouch_Walk under HoldItem at 0.6: right arm +14 to +26 degrees forward of hanging, turn 1.8 a frame, roll 0.0
HOLD Crouch_Walk under HoldBlock at 0.6: right arm +20 to +32 degrees forward of hanging, turn 1.8 a frame, roll 0.0
PROBLEMS: 0

COULD NOT JUDGE FROM STILLS:
- **All of it in motion.** Numbers say nothing whirls and planted feet fit their speed. They don't say it feels like BedWars or Blockverse. I have not seen those games' animation either. Only Aiden's hands can answer that.
- **Spam.** Whether Swing_Single at 5 restarts a second reads as chopping or as flapping.
- **Sprint's rhythm.** Whether the body's bounce (0.24 studs) reads as bounce or jitter, and how it looks at speed with a foot near the floor for only 2 frames a step and the other brushing past it once a step. A rigid leg has no knee to lift clear.
- **Crouch_Walk.** Legs are straight at mid-stride, so the crouch shows only in the chest. 3 steps a second may look busy for a crouch.
- **Crossfades and layers.** I checked poses and the Hold blend, not the fades. Starting Sprint resets it to its first frame from any point in Run's cycle. Keeper_Beckon fades in from the keeper's forward arm while its 50 degree twist turns in. Swing_Single with RootAdd adds to Sprint's lean (about 41 degrees at the hit) and to a crouch (about 46). The RootAdd combination is the one most likely to look wrong.
- **The blow's weight.** Whether 3 frames with a dead stop lands hard on Bram, and whether the hammer reads well from where a player stands. I drew one front 3/4 view and one side view.
- **First person.** The small player doesn't exist yet. The strip has a stand-in arm and the sword only. Whether the swing reads as one clean cut needs the real thing.

A TEST WORTH RUNNING: repeat your 24 s sample of the arm against the Torso on Npc_Bram. It should show nothing above about 43 degrees per frame from the clips. The only remaining unknown is the fades.

REGENERATE (from T-Interactive/games/voxelwars/):
"C:\Program Files\Blender Foundation\Blender 5.1\blender.exe" --factory-startup --background --python tools/anim/author_clips.py --python tools/anim/export_clips.py
node tools/anim/clips_to_luau.mjs art/anim/clips.json > art/anim/AnimationData.luau
../../pipeline/vendor/stylua.exe --config-path stylua.toml art/anim/AnimationData.luau art/anim/ViewModelClips.luau
python tools/anim/make_viewmodel_clips.py (before the StyLua line, when the motions change)
VW_PACK_ONLY=polish_swing,polish_moves,polish_keepers,keepers "C:\Program Files\Blender Foundation\Blender 5.1\blender.exe" --factory-startup --background --python tools/anim/render_pack_strips.py
"C:\Program Files\Blender Foundation\Blender 5.1\blender.exe" --factory-startup --background --python tools/anim/render_viewmodel_strip.py
python tools/anim/check_pack.py art/anim/clips.before-polish.json

FILES (under T-Interactive/games/voxelwars/, nothing committed):
- New: art/anim/clips.before-polish.json (byte-identical to the clips.json I found), art/anim/ViewModelClips.luau, art/anim/strip-polish-swing.png, strip-polish-moves.png, strip-polish-keepers.png, strip-polish-viewmodel.png, tools/anim/make_viewmodel_clips.py, tools/anim/render_viewmodel_strip.py
- Changed: tools/anim/pack_clips.py, author_clips.py (a "to" channel; the old clips are unaffected), export_clips.py (new prefixes), check_pack.py, render_pack_strips.py, art/anim/clips.json, AnimationData.luau, AnimationData.rbxmx, strip-keepers.png, art/blender/vw_anim.blend and .blend1
- Not touched: src-mirror, any script Source, MetaConfig, Config, art/models, tools/models, PropClipData.luau, Studio. state.json was already modified before I started and I left it alone.

SPEC: none

BUILT:
- ScreenGuis: none   Elements: 0   FX templates: 0   Templates edited: none (this run makes clip data)
- Mobile check: not applicable   Console clean: not applicable, nothing ran in Studio

PRINCIPLES CHECK:
- 1 World first: PASS — Bram's hammer now comes down on the counter in front of the customer
- 2 Show, don't tell: PASS — sprinting and crouching read in the body, with no words needed, as far as stills can show
- 3 Every action answers back: RISK — a click moves the hand on the first frame in first person and third, but the feel in the hand is unproven until it plays, and sound isn't part of this pass
- 4 One clear goal: PASS — not affected
- 5 The fair is alive: PASS — keepers keep their work and greetings, without the spin
- 6 Players' words: PASS — no text changed
- 7 Phone first: RISK — first-person rest pose not seen on a phone screen; the thumb areas haven't been checked against it
- 8 Calm, kind and honest: PASS — not affected
- 9 Test hooks never shape the UI: PASS — clips are data; rows and attributes are untouched

HANDOFF:
- art/anim/AnimationData.rbxmx, Version 2ef813e2e35a, and art/anim/ViewModelClips.luau: 0 elements, 6 clips and 8 motions to wire, 1 open question (issue #1)
- anim.Voxel.Combo <- { "Swing_Single" }. Keep the other rows; ToolSwing stays Swing_3. SwingMinPlaySeconds unchanged. Row Swing_Single as in the table, RootAdd true | sound none | fx none
- Base clip <- Stance == "Sprint" and moving: Sprint, rate speed / 21; Stance == "Crouch": Crouch_Walk when moving, rate speed / 7, else Crouch_Idle; rates clamped by RateMin and RateMax | sound none | fx none
- airClip <- with Polish on, "Jump" becomes Jump_New and "Fall" becomes Fall_New. FallDelay (0.25 s) cuts Jump_New 0.05 s short, which is fine, and Next also leads to Fall_New | sound none | fx none
- MetaConfig.KeeperProps.Keeper_Hammer C0 <- the new grip above, together with this AnimationData
- Controllers/ViewModel <- ViewModelClips as its header says, the arm aimed at Shoulder and R on the item only | sound none | fx none

ISSUES:
- #1 [MEDIUM]: Tools still whirl on Swing_3
  Location: art/anim/AnimationData.luau Swing_3, Config anim.Voxel.ToolSwing
  Expected: nothing in the hand spins   Actual: Swing_3 rolls 68 degrees a frame on the rise and turns 116 in a frame, with a pick or axe in the hand
  Impact: this could be another of Aiden's "sometimes spins his arm". The contract keeps ToolSwing as Swing_3
  Fix: architect — decide whether ToolSwing should become Swing_Single. It would be one line, but I didn't draw a pick through it
- #2 [MEDIUM]: The sword grip limits every third-person swing
  Location: Config.Inventory.HeldGripsVoxel.Sword
  Expected: the blade leads a cut   Actual: the blade sits 135 degrees off the arm, so with the arm forward it points back across him. It is hidden through Swing_Single's wind-up from the front and side
  Impact: the swing reads through the arm and chest more than the blade
  Fix: experience-designer — if Aiden says the swing still doesn't read, try a grip closer to square with the arm. It changes every held pose, so I didn't try it here
- #3 [LOW]: The old grip is still on file
  Location: tools/models/make_voxels.py PROPS, art/models/manifest.json
  Expected: one grip everywhere   Actual: both still hold the old hammer grip, as asked. render_pack_strips.py draws the new one
  Impact: anyone reading the manifest gets the wrong C0
  Fix: experience-designer — update both once MetaConfig has the new C0
- #4 [LOW]: The same roll fault remains in locked clips, all with empty hands
  Location: FAST_ROLL in tools/anim/check_pack.py, marked NOT EARNED. Worst: Cut_LidHeave 119, Cut_CheerSmall 99, Cut_CheerBig 84, Class_Tank 73, Class_Forager 47, Win_Dance1 42.5, degrees a frame. Bow_Release_New rolls 129 for one frame and is excused as a release
  Expected: under the limit   Actual: excused by name, because old clips stay byte-identical
  Impact: a square empty arm hides most of it, but the cutscene and end-screen fist pumps may look odd
  Fix: experience-designer — a later pass, if Aiden notices them
- #5 [LOW]: The contract needs one line changed
  Location: ui/CONTRACT-polish.md, "Only Keeper_Beckon and Keeper_Hammer may change"
  Expected: it names what changed   Actual: Keeper_Wave changed as well, on your instruction to fix what the numbers show
  Impact: none in play
  Fix: Game Master — add Keeper_Wave

WAITING ON AIDEN:
- None (he judges the feel in his hands)

READY FOR REVIEW
