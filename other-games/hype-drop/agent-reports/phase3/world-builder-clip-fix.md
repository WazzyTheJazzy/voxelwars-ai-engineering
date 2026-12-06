=== WORLD BUILT ===
Cycle: HYPE DROP Phase 3 (characters), correction run: fixed clips, three colour swaps, two card re-bakes
Studio: e7d8fe4e-4e6b-4213-ab9d-e5a49056a49b (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/phase3/world-builder-clip-fix.md
Report file (absolute): C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\reports\phase3\world-builder-clip-fix.md
Architecture: T-Interactive/games/drop/architecture.md (rev 2) + reports/06-roblox-architect-rev3-production-plan.md (rev 3: C5, D1-D5, E1-E3) + reports/09-roblox-architect-rev3.1-fit.md. PART BUDGET 900 (no Map part in this run); tags table: none on these templates.
Task: detail, templates and animation data only: seven corrected clips (<Clip>_Fixed), three ColorMap swaps, two card re-bakes. Previous report: world-builder-characters.md (its issue #1 confirmed in a play session; its issue #2 fixed here).

BUILD TYPE: detail
LIGHTING: skipped (not part of this task; untouched: ClockTime 14.5, Brightness 3, Ambient 70,70,70, OutdoorAmbient 70,70,70, effects as found; re-read before the re-bake: identical to the first bake's)

ZONES BUILT:
- None. No Workspace.Map part was added (templates and animation data only). Workspace ends with Terrain, SpawnLocation, Baseplate, Camera, DJ_R15Rig.

TAGGED OBJECTS:
- None (the crowd templates carry no tags and no attributes; none added).

ASSETS INSERTED:
- None (no search_asset, insert_asset or generate_* call). Scripts anywhere under ReplicatedStorage.Assets: 0.

======================================================================================================================
A. CORRECTED CLIPS: 7 new KeyframeSequences (chunk 12), originals untouched
======================================================================================================================
Where: ServerStorage.RBX_ANIMSAVES is a Model. Each _Fixed clip sits next to its original under the ObjectValue entry found by its Value
(three entries are named "Scene", so use the Value):
- entry "Scene" whose Value is ReplicatedStorage.Assets.Crowd.FanRig_A (the first of the three "Scene" entries; one clip serves FanRig_A..D, chunk 13d: B, C, D share FanRig_A's 23 bones, rest CFrames, scale and pivot exactly)
- entry "Volt" whose Value is ReplicatedStorage.Assets.Rigs.Volt

  path under RBX_ANIMSAVES                       keyframes  Length   Loop   Priority   (original: same count, times, Loop, Priority, AuthoredHipHeight 2)
  Scene > Crowd_Groove_Fixed                       149      6.167 s  true   Action
  Scene > Crowd_Cheer_Fixed                         46      1.867 s  true   Action
  Scene > Crowd_Dance_Fixed                        169      7.000 s  true   Movement
  Scene > Crowd_FistPump_Fixed                      37      1.500 s  true   Action
  Scene > Crowd_Jump_Fixed                          89      3.667 s  false  Action2
  Volt  > Rival_Wave_Fixed                         129      5.333 s  false  Action
  Volt  > Rival_Bow_Fixed                          185      7.667 s  false  Action

Each is a Clone of the original with every non-root pose replaced (23 poses per keyframe: the clip root Mesh_0 kept as is, Weight 0; 21 bones
converted; the root bone Hips set to identity). Chunk 23 compared every _Fixed with its original: keyframe counts equal, max keyframe time
difference 0.000000, Loop and Priority equal, poses per keyframe 23/23, the originals still carry their 176-180 degree Hips yaw, every _Fixed
Hips pose is identity (0.0000 deg, move 0). The 4 DJ clips (5/5/5/4 keyframes), the two empty Scene entries, the pilot's
Armature|clip0|baselayer and every other entry were not touched.

Formula, exactly as briefed: Transform = R^-1 * C * (R * P) * C^-1, R = Bone.CFrame (rest, local to the parent bone), C = CFrame.Angles(0, pi, 0), Hips = identity.
R is taken at scale 1 from a ScaleTo(1) clone of the template (cross-checked: it equals the template's own frames divided by its model scale,
chunk 12d: FanRig_A difference 0, Volt 1.2e-7 / 0.028 deg), so the written poses are in the clip's own units and do not depend on the rig scale.

How I know it is right, three checks (the third does not depend on my formula at all):
1. The REAL Animator (chunk 13): KeyframeSequenceProvider:RegisterKeyframeSequence, Animation, Animator:LoadAnimation, wait for Length > 0, TimePosition = each keyframe time,
   Animator:StepAnimations(0), on a temporary clone at the real scale (FanRig_A 0.034615, Volt 0.035294). 804 keyframes, every one of them. The Bone.Transform the
   Animator produced equals the formula applied to the ORIGINAL clip's poses at the real scale (797 keyframes compared, the last keyframe of each clip is sampled 0.5 ms
   early so it is not wrapped): worst rotation difference 0.119 deg (Crowd_Cheer), 0.040 deg everywhere else, translation difference at most 2.1e-7 studs; the unposed
   bone (headfront) stays identity. So the Animator produces exactly my corrected transforms.
2. The CONTROL (same checker on the ORIGINAL clips, Crowd_Cheer and Rival_Wave): legs, shoulders, hands AND feet swapped sides in 46 of 46 and 129 of 129 keyframes,
   and the toes pointed backward in every keyframe (forward cosine down to -0.88 and -0.80): the checker does see the bug, and it is gone in the _Fixed clips.
3. The clips' SOURCE animation (chunk 14, new): the formula was derived from the rig, so I checked it against the source. The glb of each clip (art/meshy/clips) holds the
   animation as glTF local transforms L(t) on a rest skeleton G; the rest-relative rotation of a bone is X = G^-1 * L(t), which is exactly what Bone.Transform means.
   For all 7 clips, 4 keyframes each (15, 40, 65, 90 percent), all 21 non-root bones = 588 bone poses (Fan clips on FanRig_A, Rival clips on Volt), the _Fixed pose rotation equals
   X to a worst 0.040 deg (mean 0.000 deg), and every non-root pose carries no translation (largest 0.00017 units; the source animates none, <= 1e-4). So the _Fixed clips ARE
   the source animation, not a plausible look-alike: the left/right swap and the backward toes are gone because every bone now holds the source's own local rotation.
   (What the data show about the original: the glb has the skeleton facing +Z with an identity Hips rest rotation, while the Roblox rig's Hips rest frame carries a 180 degree yaw.
   The imported non-root poses are the source's rest-relative rotations conjugated by that same yaw: Spine02's forward bend of +27 degrees arrives as -27 degrees about the same
   axis, and LeftUpLeg arrives with a pose translation of (-12.9, -1.3, -1.7) that swings the leg across the Hips, where the source animates no translation at all. The Hips pose
   arrives as the leftover ~180 degree yaw, which the Animator never applies. The conjugation by C undoes exactly that.)

Per-clip results, the real Animator, every keyframe (flips = keyframes where the left-right separation along Root.RightVector lost its rest sign; expected 0):

  clip                  kf   flips: legs shoulders hands | feet   head cos   toes: backward L/R, fwd cos min, cos-to-rest min   engine vs formula: rot / pos
  Crowd_Groove_Fixed   149         0      0        0    |  0     0.603      0/0   0.16   0.57                                  0.040 deg / 2.1e-7 studs
  Crowd_Cheer_Fixed     46         0      0        0    |  0     0.739      0/0   0.78   0.86                                  0.119 deg / 1.5e-7
  Crowd_Dance_Fixed    169         0      0        0    |  4     0.576      0/0  -0.04   0.46                                  0.040 deg / 1.8e-7
  Crowd_FistPump_Fixed  37         0      0        0    |  0     0.031      0/0   0.63   0.92                                  0.040 deg / 1.2e-7
  Crowd_Jump_Fixed      89         0      0        0    |  0     0.882      0/0  -0.04   0.06                                  0.040 deg / 2.0e-7
  Rival_Wave_Fixed     129         0      0        0    |  0     0.960      0/0   0.61   0.78                                  0.040 deg / 1.9e-7
  Rival_Bow_Fixed      185         0      0        0    |  0     0.621      0/0   0.79  -0.01                                  0.040 deg / 1.8e-7
  control: original Crowd_Cheer 46 kf: 46/46/46 flips and 46 feet, toes backward 46/46 (fwd cos -0.88); original Rival_Wave 129 kf: 129/129/129 and 129 feet, toes backward 129/129 (-0.80)

  Keyframes with any sign flip in legs, shoulders or hands: 0 of 804. Head: the head direction (headfront minus Head) keeps a positive cosine with the template's facing (-Z for the fans,
  +Z for VOLT) in every keyframe. Toes: never backward (a toe vector counts as backward below a forward cosine of -0.1; the worst values are -0.04 in Crowd_Dance and Crowd_Jump, i.e. the toes
  point straight down for an instant). Two things to read in the table:
  - Crowd_Dance crosses the FEET in 4 of 169 keyframes: a dance step, legs, shoulders and hands never swap.
  - Crowd_FistPump head cosine 0.031 (keyframes 12-16, t 0.46-0.62 s): the head points straight down (up -1.00). That is the source animation: Spine02 27 + Spine01 6 + neck 23 + Head 32 =
    88 degrees of forward bend; the _Fixed rotations match the glb to 0.14 deg there (see ISSUES #2).

  Motion plausibility (studs above the stage floor, rest in brackets; chunk 13 and a look at the poses, below):
  - Crowd_Cheer: hands up to 4.62, both hands up to 4.50 (rest 2.14); the Cheer peak (keyframe 19) reads as a clean both-hands-up cheer, the same pose the Up cards use.
  - Crowd_Jump: feet lift up to 1.72 studs (legs tucked, arms open, hands up to 4.42).
  - Rival_Wave on VOLT (6 studs tall): hand up to 4.84 beside the head (rest 2.40), body planted, a leg back.
  - Rival_Bow on VOLT: the spine and head bow 51 degrees (head up to 0.5 stud forward: lean -0.11 .. 0.40 against rest -0.10), the hands stay low (max 2.37, rest 2.40), a foot lifts up to 1.60 (the source's leg flourish).
  - Crowd_Groove: feet lift 0.95, hands up to 3.91; Crowd_Dance: hands up to 4.50, feet 0.77; Crowd_FistPump: hands 3.18, head lean up to 0.51.
  Looked at, not just measured: seven front views from the real Animator at each clip's peak keyframe (Cheer kf 16 hands, FistPump kf 17 lean, Jump kf 45 foot lift, Dance kf 69 hands, Groove kf 71 foot
  lift, Wave kf 28 hand, Bow kf 82 lean), faces to the camera, grey floor and backdrop: every figure has its limbs on its own sides, smiling face (fans) or visor (VOLT) toward the camera, no twisted
  or crossed limbs (scratch: scratchpad\fix\view_groupA.png, view_groupB.png).

Reusable chunk: C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\world\p3-socket-12-fix-clip.luau. Given an RBX_ANIMSAVES entry (by its Value), a clip name and a template rig, it writes
<Name>_Fixed. Edit only the JOBS rows at the top. It was run on the seven clips, then run AGAIN unchanged to prove it re-runs cleanly: the second run printed the same seven lines, replaced only
its own _Fixed sequences, and a digest of all _Fixed poses (chunk 23) was identical before and after (542991.3503). A clip whose top pose is not a bone is treated as the clip root; a deeper
pose that matches no bone aborts before anything is written.
Chunk 13 (p3-socket-13-verify-fixed-clips.luau) is the same kind of reusable check (JOBS + CONTROL rows at the top).

For the Game Master's Rival_Groove (VOLT's own clip, imported later), run as is:
  1. The clip must sit under an RBX_ANIMSAVES ObjectValue. If the import leaves it under an entry whose Value is the import rig, either move the clip under the Volt entry (as chunk 8 did) or
     use that rig's path as `value`.
  2. Chunk 12: JOBS = { { value = "ReplicatedStorage.Assets.Rigs.Volt", template = "ReplicatedStorage.Assets.Rigs.Volt", clips = { "Rival_Groove" } } }, run the whole chunk (Edit).
  3. Chunk 13 with the same JOBS row (CONTROL = {} or { Rival_Groove = true } for the original): expect flips 0 and an engine difference of about 0.04 deg.
  4. Optional source check (chunk 14): its GROUND_TRUTH table comes from scratchpad\fix\gt_all.py (pure stdlib glb reader); add a row ("Rival_Groove", "Rival_Groove.glb", 0.035294118, <Roblox keyframe
     count>) there (count = ceil(glb seconds x 24) + 1), paste the printed row into chunk 14 and add it to ENTRY_VALUE and CLIP_ORDER. Rival_Groove.glb is already in art/meshy/clips.

======================================================================================================================
B. COLOUR SWAPS (chunk 15): Body.SurfaceAppearance.ColorMap and nothing else
======================================================================================================================
Read-back after the change (the old values were asserted before touching; NormalMap, RoughnessMap, MetalnessMap and AlphaMode were compared before and after: only ColorMap changed):
- ReplicatedStorage.Assets.Crowd.FanRig_D.Body.SurfaceAppearance.ColorMap = rbxassetid://102867358556096   (was 132448653200123)   ContentProvider:PreloadAsync (typed ImageLabel): Success
- ReplicatedStorage.Assets.Crowd.FanPose_B.Body.SurfaceAppearance.ColorMap = rbxassetid://102781837473948   (was 79672774248025)    Success
- ReplicatedStorage.Assets.Crowd.FanPose_C.Body.SurfaceAppearance.ColorMap = rbxassetid://112622644834321   (was 118862509293732)   Success
Chunk 23 re-read all nine templates afterwards: FanRig_A 107781730939347, FanRig_B 90599218149007, FanRig_C 134472295005247, FanRig_D 102867358556096, FanPose_A 94184960391817, FanPose_B 102781837473948,
FanPose_C 112622644834321, FanPose_D 102135937015325, Volt 75447916645077 (Color); meshes, bones (23 each), scale and 0 scripts unchanged. The new FanRig_D and FanPose_C maps render as briefed
(short gold sleeves with light arms; short violet sleeves with deep brown arms), seen in the captures below; FanPose_B (the same cyan art, re-encoded) was not re-rendered here. This fixes the
previous report's issue #2 (FanPose_C's colours) and #3 (the two maps that never loaded).

======================================================================================================================
C. TWO RE-BAKED CARDS (chunks 16-19 + scratchpad\fix\bake_fix.py), written to T-Interactive\games\drop\art\meshy\images\
======================================================================================================================
  file                      size         bytes    sha256 (first 16)   previous (bytes, sha256 prefix)
  crowd.ImpostorC_Sway.png  256 x 512 RGBA  105,489  1b2bba50527bef0c    105,969  740fa7737234c8dd     (from FanPose_C, new colours, rest pose, seen from behind)
  crowd.ImpostorD_Up.png    256 x 512 RGBA   92,395  b484e2097a29b039     93,896  6b34b1080b4eff4d     (from FanRig_D, new colours, converted Crowd_Cheer keyframe 19, hands 4.623 / 4.496 studs)
The other six are untouched (same bytes and timestamps): A_Sway 93902da408b81551, A_Up 4cc5b611d91b07bf, B_Sway ea0e46092015d2d6, B_Up 3619d3e072e48de2, C_Up f9c2edd103d322a1, D_Sway b8a9ec6a2c6eb662.
Exactly the first bake's conditions:
- Stage: the same temporary Workspace.P3_Bake at (400, 80, 400): one SmoothPlastic chroma backdrop Color (0,255,0), 40 x 40 x 0.5, at +(0, 2.65, 8), the figure turned 180 degrees about Y (back to the camera,
  sun-lit); camera FieldOfView 4 at 88.8 studs looking at y 2.65. Chunks 17 and 18 are chunk 7 with only NAME/MODE changed (FanPose_C rest; FanRig_D cheer, recipe "converted", keyframe 19, t 0.747).
  Lighting unchanged (read before: ClockTime 14.5, Brightness 3, Ambient and OutdoorAmbient 70).
- Capture: tools/capture.ps1 (PrintWindow, which reads Studio's own frame even when another window covers it), 1654 x 1145; the rendered viewport rectangle (73, 97, 1586, 1127) and the backdrop colour (27, 224, 49) are identical
  to the first bake's, and so are both silhouettes' alpha bounding boxes in the capture ((640, 306, 1019, 1053) Sway, (709, 210, 950, 1058) Up).
- Window and scale: bake_fix.py computes the common window from the ORIGINAL eight captures (axis x 829.5, feet baseline 1053.0, top 210, 98.46 px per stud, window 431.6 x 863.2 at (613.7, 199.9);
  a 256 x 512 card = 2.600 x 5.200 studs) and applies it to the two new captures with the same matte, despill and 8 px edge-colour bleed. Proof that it is the first bake's window: the six cards I did NOT
  replace were re-baked by the same script and came out byte-identical to the images already uploaded (all six sha256 equal). Alpha boxes: Sway x 15..241, y 62..507 (bottom margin 5), Up x 56..200,
  y 5..509 (top margin 5): the same feet line and scale as the other six; corners transparent (alpha 0).
- Look: contact sheets of all eight over dark violet and over white (scratchpad\fix\sheet_new_dark.png, sheet_new_white.png): no green or black fringe; C_Sway now has short violet sleeves and deep brown arms like
  C_Up; D_Up has short gold sleeves and light arms like D_Sway; all eight read as one family.
- Clean-up (chunk 19): the camera is back at (0, 14, 30), FOV 70, Scriptable (as found) and Workspace.P3_Bake is destroyed.

======================================================================================================================
CHUNK FILES (C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\world\, each starts with the place assert and is the text run, new this run, untracked)
======================================================================================================================
- p3-socket-12-fix-clip.luau (172 lines)             WRITE, reusable: <Clip>_Fixed (JOBS at the top)
- p3-socket-12a-survey / 12b-cheer-structure / 12c-bone-frames / 12d-rest-scale-probe .luau   read-only probes (results in their headers)
- p3-socket-13-verify-fixed-clips.luau (258)         real-Animator check of every keyframe + control, reusable
- p3-socket-13b-head-diagnostic / 13c-pose-dump / 13d-skeleton-equality .luau   read-only diagnostics (FistPump head, pose dump, FanRig_B..D = FanRig_A)
- p3-socket-14-verify-against-glb.luau (147)         the source-animation check (588 bone poses; table from scratchpad\fix\gt_all.py)
- p3-socket-15-colormaps.luau (60)                   WRITE: the three ColorMap swaps
- p3-socket-16-rebake-stage / 17-rebake-c-sway / 18-rebake-d-up / 19-rebake-cleanup .luau   the card re-bake stage, the two figures, the clean-up
- p3-socket-20-view-fixed-clips / 21-view-group-b / 22-view-cleanup .luau   the look at the clips (temporary Workspace.P3_FixView, removed again)
- p3-socket-23-final-verify.luau (149)               final read-only check (run twice, before and after the idempotency re-run)
Scratch, not in the repo (C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-LifeIsRoblox\9dbf6ae9-463f-44e0-82b4-8f1b09a80f0d\scratchpad\fix\): glbdump.py, glbclip.py (pure-stdlib glb reader and
skeleton math), gt_fistpump.py, gt_all.py + gt.txt (ground truth and the Hips motion ranges), bake_fix.py, rebake_out\ (all eight re-baked cards), view_groupA.png, view_groupB.png, sheet_new_dark.png,
sheet_new_white.png; scratchpad\caps\FanPose_C2_rest_green.png and FanRig_D2_upc_green.png (the two new raw captures; the first bake's six others untouched). The previous two cards are kept in scratchpad\out_conv\.

VERIFICATION:
- Unanchored parts: n/a (no part added; the temporary stage parts were Anchored, CanCollide false, and are destroyed), default-named instances: 0 of mine (the new sequences are named <Clip>_Fixed; the only
  instances named after their class are the Keyframe children inside sequences, as in the originals)
- Decorative or thin parts with CanCollide=true: 0 (none added). Untagged slabs with CanCollide=false: n/a. Interactive objects inside solid geometry: 0. Sealed openings: 0.
- Tag counts match the tags table: yes (the crowd templates carry none; none added)
- Workspace after the run: Terrain, SpawnLocation, Baseplate, Camera, DJ_R15Rig; no P3_*, FixCheck_*, View_*, Bake_* instance anywhere in the DataModel (searched); DJ_R15Rig and its RBX_ANIMSAVES entry (5/5/5/4 keyframes) untouched;
  the other templates untouched; no play session (Studio state Edit throughout), no save, no publish, no open_application or computer-use call.
- Console errors or warnings after the run: none from my scripts. The console holds the Assistant wrapper's "execute_luau changed camera type. Resetting from Scriptable back to Custom" notice (my camera chunks changed it;
  the captures were right and the final camera is back to Scriptable (0, 14, 30) FOV 70) and six lines "ContentId rbxassetid://98925209309926 / 109178205248589 failed due to: Asset content representation is being
  generated" (three each, not ids this run set: not a ColorMap, mesh, normal, roughness or metalness id of any template).
- Screenshot: taken with tools/capture.ps1 (PrintWindow; screen_capture not used): the two bake captures and the two clip contact sheets; observations above.

TOTAL PART COUNT: 0 / 900   (BaseParts under Workspace.Map: 0, the folder does not exist yet; the nine templates hold 14 BaseParts in ReplicatedStorage, outside Map)
SPAWN: unchanged, not part of this task (Workspace.SpawnLocation untouched)

REMOVED: None (this run's temporary Workspace.P3_Bake, P3_FixView, P3_FixCheck, P3_FixRestProbe and their clones existed only during the run and are destroyed; the previous report's imports were already gone)

ROLLBACK:
- Nothing was saved or published. Closing Studio without saving returns the place to its last save, which has none of this run's changes (and none of the earlier Phase 3 templates unless Aiden saved them since).
- Piecemeal, clips: destroy the seven *_Fixed KeyframeSequences: Crowd_Groove_Fixed, Crowd_Cheer_Fixed, Crowd_Dance_Fixed, Crowd_FistPump_Fixed, Crowd_Jump_Fixed under the RBX_ANIMSAVES "Scene" entry whose Value is
  Assets.Crowd.FanRig_A, and Rival_Wave_Fixed, Rival_Bow_Fixed under the "Volt" entry. The originals were never modified.
- Colour maps: Assets.Crowd.FanRig_D.Body.SurfaceAppearance.ColorMap back to rbxassetid://132448653200123, FanPose_B back to rbxassetid://79672774248025, FanPose_C back to rbxassetid://118862509293732.
- Repo: restore the two previous cards from scratchpad\out_conv\crowd.ImpostorC_Sway.png (105,969 bytes) and crowd.ImpostorD_Up.png (93,896 bytes); delete world/p3-socket-12*.luau .. 23*.luau (new, untracked) and this report.
- Lighting before this run (unchanged): ClockTime 14.5, Brightness 3, Ambient 70,70,70, OutdoorAmbient 70,70,70. Studio camera as found: Scriptable, (0, 14, 30), FOV 70.

ISSUES:
#1 [MEDIUM]: The Animator never applies the Hips pose, so every clip loses the source's pelvis motion; the Jump suffers most
Location: all seven _Fixed clips (and their originals); most visible in ServerStorage.RBX_ANIMSAVES.Scene.Crowd_Jump_Fixed
Expected: (the brief keeps Hips at identity, and the legs, shoulders and hands are now right; this is what that leaves out)
Actual: the glb's own Hips animation (largest vertical movement / largest horizontal travel / largest pelvis turn, from scratchpad\fix\gt.txt, units x model scale): Crowd_Jump 1.02 studs vertical, 6.04 studs horizontal, 45 degrees;
  Crowd_Dance 0.28 vertical, 1.25 horizontal, 178 degrees (a spin); Crowd_Groove 0.67, 0.92, 86; Crowd_Cheer 0.34, 0.29, 17; Crowd_FistPump 0.24, 0.16, 18; Rival_Wave (VOLT) 0.19, 1.40, 34; Rival_Bow (VOLT) 0.23, 0.41, 66.
  None of that reaches the screen.
Impact: good for a crowd (fans and VOLT stay planted and face the stage: no drift, no spin), but Crowd_Jump reads as legs tucked up to 1.72 studs while the body stays at standing height (a seated pose in the air, see the contact
  sheet), Crowd_Dance never turns, and Groove and Bow lose their hip bob and sway.
Fix: Game Master / architect: decide. (a) accept, the look is cartoonish and the crowd stays put; (b) luau-scripter adds a vertical hop to Crowd_Jump (about 1.0 stud over its 3.67 s, from the numbers above; the Hips curve can be exported from
  the glb per clip); (c) world-builder can write a variant that folds the pelvis delta into the three Hips children (Spine02, LeftUpLeg, RightUpLeg), which moves the whole body and the feet with the pelvis: untested here, the pelvis skin
  stays at rest, and the feet then follow the hips in the dance. I did not do (c) because the brief says Hips stays identity.

#2 [LOW]: Crowd_FistPump bows the head 88 degrees forward at its deepest (about 0.17 s of each 1.5 s loop)
Location: ServerStorage.RBX_ANIMSAVES.Scene.Crowd_FistPump_Fixed, keyframes 12-16 (t 0.46-0.62 s), peak at keyframe 17 (lean)
Expected: a victory fist pump with the head up
Actual: Spine02 27 + Spine01 6 + neck 23 + Head 32 degrees: the fan looks at the floor with fists at the chest. It is the source animation (the _Fixed rotations equal the glb's to 0.14 deg); the source's pelvis counter-tilt (about 16 degrees,
  dropped, see #1) would have eased it
Impact: the near fans playing this clip hunch over for a moment; the head still never faces backward
Fix: Game Master: accept it, or re-animate the motion (Meshy), or ask world-builder for a damped _Fixed variant (neck and Head at half angle)

WAITING ON AIDEN:
- { "gate": "studio_ui", "ask": "Save the open 'music game' place (Ctrl+S) so this run's seven _Fixed clips, the three ColorMap swaps and the earlier Phase 3 templates (FanRig_B-D, FanPose_A-D, Assets.Rigs.Volt, the RBX_ANIMSAVES moves) survive a Studio restart. Publishing the seven _Fixed clips from the Animation Editor is the Game Master's step and also needs the Studio UI. Nothing was saved or published by this run.", "since": "2026-10-23" }

READY FOR REVIEW
