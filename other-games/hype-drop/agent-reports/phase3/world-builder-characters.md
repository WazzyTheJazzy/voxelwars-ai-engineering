=== WORLD BUILT ===
Cycle: HYPE DROP Phase 3 (characters): socket the crowd outfits, FanPose A-D and DJ VOLT; bake the 8 crowd cards
Studio: e7d8fe4e-4e6b-4213-ab9d-e5a49056a49b (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/phase3/world-builder-characters.md
Report file (absolute): C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\reports\phase3\world-builder-characters.md
Architecture: T-Interactive/games/drop/architecture.md (rev 2) + reports/06 (rev 3: A2, C5, D1-D5, E3) + reports/09 (rev 3.1)
Task: detail, templates only: socket FanRig B-D, FanPose A-D and Rigs.Volt; bake the 8 impostor PNGs; destroy the import models

BUILD TYPE: detail
LIGHTING: skipped (not part of this task; untouched: ClockTime 14.5, Brightness 3, Ambient 70,70,70, OutdoorAmbient 70,70,70; SunRays on, Bloom on, DepthOfField off, Atmosphere and Sky as found)

ZONES BUILT:
- None. No Workspace.Map part was added (templates only). The templates are listed under TEMPLATES BUILT.

TAGGED OBJECTS:
- None. The crowd templates carry no tags and no attributes (tags table); none were added.

ASSETS INSERTED:
- None (no search_asset, insert_asset or generate_* call). The Game Master's uploads were socketed (ids below); 0 scripts anywhere in the templates.

TEMPLATES BUILT (all A2: Anchored, CanCollide/CanQuery/CanTouch false, CastShadow false, CollisionFidelity Box, RenderFidelity Automatic, DoubleSided false; every number read back after the clean-up):
- ReplicatedStorage.Assets.Crowd.FanRig_B / _C / _D: exact clones of FanRig_A, only Body.SurfaceAppearance.ColorMap changed
    parts 2 (Root + Body) + 23 Bones + AnimationController > Animator; height 4.500, feet y 0.000, scale 0.034615, Body 2.533 x 4.500 x 0.970
    facing -Z (headfront minus Head = -0.471 in z); PrimaryPart Root, pivot at the feet (0,0,0)
    MeshId 94594142088397 (same as FanRig_A); Normal 119473662129231, Roughness 127789520676457, Metalness "" (same as FanRig_A)
    ColorMap: B 90599218149007 | C 134472295005247 | D 132448653200123
- ReplicatedStorage.Assets.Crowd.FanPose_A: Model with one MeshPart Body (PrimaryPart)
    parts 1; height 4.500, feet y 0.000, Body 2.287 x 4.500 x 1.065 centred at (0, 2.25, 0); identity orientation, Body LookVector (0,0,-1)
    facing -Z like FanRig_A: the face side is at -Z, the back with the raised RIGHT fist is at +Z, toward the booth camera (confirmed by captures from both sides)
    MeshId 95942633975957; ColorMap 94184960391817, Normal 120396402849870, Roughness "", Metalness "" (class crowdMid); pivot = the Body centre (see ISSUES #5)
- ReplicatedStorage.Assets.Crowd.FanPose_B / _C / _D: clones of FanPose_A, only ColorMap changed; one MeshId 95942633975957 for all four
    ColorMap: B 79672774248025 | C 118862509293732 | D 102135937015325
- ReplicatedStorage.Assets.Rigs (Folder, new) > Volt: Root (Part, 1x1x1, Transparency 1, Anchored, PrimaryPart, at the feet) + Body (skinned MeshPart, 23 Bones) + AnimationController > Animator (added: the import had none)
    parts 2; height 6.000, feet y 0.000, scale 0.035294 (6/170), Body 2.583 x 6.000 x 1.505
    facing +Z: headfront minus Head = +0.742 in z, Root LookVector (0,0,1); the visor face was confirmed by capture. The import faces -Z, so the model is turned 180 degrees about Y.
    MeshId 123027489397709; Color 75447916645077, Normal 115071912650909, Roughness 102104904421001, Metalness 105752555096811 (all four kept); AnimSaves -> ServerStorage.RBX_ANIMSAVES.Volt
- Shared checks: FanRig B-D share FanRig_A's MeshId: true; FanPose B-D share FanPose_A's MeshId: true; outfits differ only in ColorMap: true; 115 Bones in total, 0 posed (every Bone.Transform identity); A2 bad parts 0; scripts 0; pilot's FanRig_A untouched.
- Build chunks (all in C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\world\): p3-socket-1-fanrigs, 2-fanposes, 2b-fanpose-a-fidelity, 3-volt, 4-verify-templates, 10-final-verify (.luau).

RBX_ANIMSAVES LAYOUT (ServerStorage.RBX_ANIMSAVES is a Model; chunk p3-socket-8-animsaves):
- Scene (ObjectValue) -> ReplicatedStorage.Assets.Crowd.FanRig_A: Armature|clip0|baselayer, Crowd_Groove, Crowd_Cheer, Crowd_Dance, Crowd_FistPump, Crowd_Jump   (moved in: Dance, FistPump, Jump)
- Scene (ObjectValue) x2 -> unparented "Scene": empty (the pilot's; left alone as asked)
- DJ_R15Rig (ObjectValue) -> Workspace.DJ_R15Rig: DJ_Groove, DJ_ArmsUp, DJ_Point, DJ_Hush (the luau-scripter's; not touched)
- Volt (ObjectValue, NEW) -> ReplicatedStorage.Assets.Rigs.Volt: Rival_Wave, Rival_Bow   (moved in)
- Rigs.Volt.AnimSaves was re-pointed at the new Volt entry (the clone still pointed at the Volt_Import entry).
- Destroyed after their clips were moved out: the ObjectValues for Volt_Import (it held only the importer's 1-keyframe Armature|clip0|baselayer) and Clip_Crowd_Dance, Clip_Crowd_FistPump, Clip_Crowd_Jump, Clip_Rival_Wave, Clip_Rival_Bow. Entries were matched by name AND by Value (the import rig), so nothing else was touched.

IMPOSTOR IMAGES (8, 256 x 512 RGBA PNG, straight alpha, transparent corners) in C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\art\meshy\images\ :
  file                       bytes   made from
- crowd.ImpostorA_Sway.png   107170  FanPose_A, rest pose, seen from behind
- crowd.ImpostorB_Sway.png   105491  FanPose_B
- crowd.ImpostorC_Sway.png   105969  FanPose_C (inherits ISSUES #2)
- crowd.ImpostorD_Sway.png   107768  FanPose_D
- crowd.ImpostorA_Up.png      90839  FanRig_A at Crowd_Cheer keyframe 19 (t 0.747 of 1.867 s, hands 4.62 / 4.50 studs), seen from behind, converted pose (below)
- crowd.ImpostorB_Up.png      92270  FanRig_B, same pose
- crowd.ImpostorC_Up.png      92083  FanRig_C
- crowd.ImpostorD_Up.png      93896  FanRig_D
  sha256 (first 16 hex): A_Sway 93902da408b81551, A_Up 4cc5b611d91b07bf, B_Sway ea0e46092015d2d6, B_Up 3619d3e072e48de2, C_Sway 740fa7737234c8dd, C_Up f9c2edd103d322a1, D_Sway b8a9ec6a2c6eb662, D_Up 6b34b1080b4eff4d
How each was made (all eight identical except figure and pose):
  1. Temporary stage Workspace.P3_Bake far from the content (400, 80, 400): a SmoothPlastic backdrop Part Color #00FF00 (renders (27, 224, 49), uniform +-3 in this lighting) 8 studs behind the clone. The clone is turned 180 degrees about Y, so the camera on the stage's -Z side sees the fan's BACK and the place's sun (world -Z side, 47 degrees up) lights it. Lighting was not touched; Bloom and SunRays stayed on and showed no halo.
  2. Studio camera: FieldOfView 4 at 88.8 studs (nearly orthographic), looking at y 2.65. Capture with tools/capture.ps1 (PrintWindow, 1654 x 1145; the viewport is the (73,97)-(1586,1127) region, 166 px per stud: the 4.5-stud FanPose measures 747 px).
  3. Pillow (no numpy): colour-difference key (G - max(R,B), key strength 175 against the measured backdrop, soft clip 5-95%), despill on edge pixels, region of interest +-470 px around the viewport centre (excludes Studio's gizmo and crosshair overlays). One common window for all eight: 431.6 x 863.2 capture px centred on the stage axis, feet baseline from the standing Sway figures, the tallest silhouette (hands up) at the top: scale 98.46 output px per stud, resampled with premultiplied alpha (LANCZOS) to 256 x 512, then 8 px of edge colour bled into transparent texels (no black or green in bilinear or mip sampling). Checked over white, grey and black: no fringe.
  4. Result geometry: Sway figure alpha bbox x 15..241, y 62..507 (5 px bottom margin); Up figure x 56..200, y 5..509 (5 px top margin). Sway and Up share scale, axis and feet line, so a Decal swap never changes the figure's size.
- DEVIATION from the brief (pose of the four _Up cards): applying every Pose CFrame to its Bone.Transform, as briefed, gives a broken figure (ISSUES #1). The delivered _Up cards use the converted pose from ISSUES #1 (non-root poses conjugated by the Hips rest frame's 180 degree yaw; Hips and its dropped pose left at identity). The engine-literal first pass (Hips and legs at rest, upper body posed; funnel-shaped torso, sleeve accents bunched at the head) is kept as an alternate in the scratch folder below.
- Artefacts (scratch, not in the repo): C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-LifeIsRoblox\9dbf6ae9-463f-44e0-82b4-8f1b09a80f0d\scratchpad\ : matte.py, bake.py (python -P bake.py <out dir>), sheet.py, caps\ (raw captures: FanPose_X_rest_green, FanRig_X_upc_green = delivered, FanRig_X_up_green = first pass), alt_engine_upper_only\ (the first-pass _Up cards). Stage chunks: world/p3-socket-5, 5b, 6, 6c, 6d, 7, 11 (.luau).

CLEAN-UP (chunk p3-socket-9-cleanup, run twice because the converted re-bake rebuilt the stage):
- Destroyed Workspace.Volt_Import, FanPose_Import, Clip_Crowd_Dance, Clip_Crowd_FistPump, Clip_Crowd_Jump, Clip_Rival_Wave, Clip_Rival_Bow (guarded: nothing deleted unless all nine templates existed and were complete), plus my temporary Workspace.P3_Bake and P3_ConvTest. The Studio camera was restored (pos 0,14,30, FOV 70, Scriptable).
- Workspace now holds: Terrain, SpawnLocation, Baseplate, Camera, DJ_R15Rig. No RBX_MICROBONE_NODES. DJ_R15Rig and its animation entry were never touched.

VERIFICATION:
- Unanchored parts: 0, default-named instances: 0 (the only names equal to their class are Roblox's own Animator, AnimationController, SurfaceAppearance)
- Decorative or thin parts with CanCollide=true: 0 (A2: every template part is CanCollide false)
- Untagged slabs with CanCollide=false: n/a (templates only; none walkable)
- Interactive objects inside solid geometry: 0 (none placed)
- Sealed openings: 0 (none)
- Tag counts match the tags table: yes (the crowd templates carry none)
- Console errors or warnings after build: none from my scripts. The console also holds lines I did not cause: "Asset content representation is being generated / pending moderation" for other agents' ids, "Asset 123480233606534 is not allowed to be forked" (not mine), the Assistant wrapper's camera-type reset notices, and two lines that are mine: "ContentId 132448653200123 failed due to: HttpError: NetFail" and the same for 79672774248025 (ISSUES #3).
- Screenshot: taken (tools/capture.ps1, PrintWindow; screen_capture not used). Lineup of all nine templates from behind and from the front: faces smiling toward -Z with the raised right fist on the figure's right; the VOLT visor face toward +Z; every outfit colour renders, FanRig_D (gold) and FanPose_B (cyan) included; the eight baked cards look right over dark violet, white, grey and black.

TOTAL PART COUNT: 0 / 900   (BaseParts under Workspace.Map: 0, the folder does not exist yet; the nine templates hold 14 BaseParts in ReplicatedStorage, outside Map)
SPAWN: unchanged, not part of this task (Workspace.SpawnLocation untouched)

REMOVED: the seven import models and the six RBX_ANIMSAVES ObjectValues named above (this cycle's own imports, as the task ordered); temporary Workspace.P3_Bake and P3_ConvTest

ROLLBACK:
- Nothing was saved or published. Closing Studio without saving returns the place to the last save (the Phase 2 save), which has none of the Phase 3 imports, templates or clip moves.
- Piecemeal: destroy ReplicatedStorage.Assets.Crowd.FanRig_B, FanRig_C, FanRig_D, FanPose_A..D, the folder ReplicatedStorage.Assets.Rigs, and ServerStorage.RBX_ANIMSAVES.Volt (its two clips go with it; the clips stay published). The seven imports are gone: to get them back re-import from the glb files (ids in meshes.json).
- Repo: delete art/meshy/images/crowd.Impostor*.png (8 files), world/p3-socket-*.luau (new, untracked) and this report.
- Lighting before this cycle (unchanged): ClockTime 14.5, Brightness 3, Ambient 70,70,70, OutdoorAmbient 70,70,70

ISSUES:
#1 [HIGH]: Every Phase 3 clip mirrors the left and right limbs on both rigs (clip/rig mismatch); candidate fix validated
Location: ReplicatedStorage.Assets.Crowd.FanRig_A..D, ReplicatedStorage.Assets.Rigs.Volt, and the seven clips (Crowd_Groove, Crowd_Cheer, Crowd_Dance, Crowd_FistPump, Crowd_Jump, Rival_Wave, Rival_Bow)
Expected: legs and shoulders keep their own sides through the clip.
Actual (Studio Edit mode, the real Animator): I loaded the published Crowd_Cheer (rbxassetid://139693873646257) onto a temporary clone, set track.TimePosition by hand and called Animator:StepAnimations. Every bone's Transform equals its Pose CFrame (rotation within 0.1 degree, translation exact once multiplied by the model scale) EXCEPT Hips: its Transform stays identity, so the clip's root Hips pose (a 170 degree yaw) is never applied, while the leg and shoulder poses assume it. Result: LeftUpLeg/RightUpLeg and LeftShoulder/RightShoulder end up exactly mirrored in EVERY keyframe of ALL seven clips: separation +0.435 (legs) against -0.435 at rest on the fans, +0.704 against -0.704 on VOLT (keyframes: Groove 149, Cheer 46, Dance 169, FistPump 37, Jump 89, Wave 129, Bow 185: 100% swapped). The render of the engine's own Cheer peak shows crossed legs and a pinched torso (renaming the MeshPart to Mesh_0, the clip's root pose name, changes nothing). Setting the transforms directly gives the same picture. A first attempt that wrote raw pose translations also showed that a direct Bone.Transform is in studs: multiply pose translations by the model scale, as the Animator does.
Impact: every animated near fan and VOLT would show crossed legs and swapped shoulders in game. Measured in Edit mode only: a play session was out of scope, so the first step is to confirm it there.
Candidate fix (tested on temporary clones, nothing shipped changed): conjugate every NON-ROOT pose by the 180 degree yaw the Hips rest frame carries: Transform = R^-1 * C * (R * P) * C^-1, with R = Bone.CFrame (rest), P = Pose CFrame (translation x model scale), C = CFrame.Angles(0, pi, 0); Hips stays identity. With it: 0 swapped keyframes in all seven clips (leg and shoulder separation equals the rest value in every keyframe), motion ranges are plausible (Cheer hands up to 4.62 studs, Jump foot lift up to 1.68, Rival_Wave hands up to 4.84 on a 6-stud VOLT, Rival_Bow hands at 2.3), and the Cheer peak renders as a clean both-hands-up cheer from behind and from the front (open-mouth smile, planted legs). The delivered _Up cards use this pose.
Fix: architect / Game Master: confirm in a play session first (computer-player: one FanRig clone playing Crowd_Cheer, one capture from the front). If it shows crossed legs, world-builder can generate converted KeyframeSequences from the saved chunk (world/p3-socket-11-conversion-experiment.luau, formula above) for the Game Master to republish through the studio_ui path; the animation ids then change in Assets.Animations. Alternative: re-export the rig and clips with the root yaw applied and re-import. Diagnostics: world/p3-socket-6c-animator-step-probe.luau, 6d-clip-mirror-survey.luau.

#2 [MEDIUM]: FanPose_C's colour map is off spec and unlike FanRig_C
Location: ReplicatedStorage.Assets.Crowd.FanPose_C (ColorMap 118862509293732); crowd.ImpostorC_Sway.png
Expected (report 06 D3): C = Ultraviolet shirt accents, deep skin (#A86B44), as FanRig_C shows (short violet sleeves, deep brown hands about (155,92,71)).
Actual: the violet runs down both whole arms to the wrists and the arm skin reads pale pink-brown (lowered hand about (146,100,101) lit, against (124,69,56) on FanPose_B).
Impact: C's mid-tier fan and its Sway card look different from C's near fan and Up card, so a LOD swap changes the character.
Fix: Game Master: redo FanPose_C's colour retexture; then world-builder re-bakes crowd.ImpostorC_Sway only (stage FanPose_C with chunk p3-socket-7, capture, bake.py).

#3 [MEDIUM]: FanRig_D and FanPose_B colour maps fail the asset fetch right now
Location: FanRig_D.Body.SurfaceAppearance.ColorMap (132448653200123); FanPose_B.Body.SurfaceAppearance.ColorMap (79672774248025)
Expected: Success, like the other five new maps (typed ContentProvider:PreloadAsync through an ImageLabel).
Actual: Failure for exactly these two; the console logged "HttpError: NetFail" once for each. Studio still rendered both correctly in my captures (gold for D, cyan for B), so the owner session sees them.
Impact: if they are still in moderation or failed, other players would see untextured outfit D near fans and outfit B mid fans. The baked cards are unaffected.
Fix: Game Master: re-check both ids (as planned); re-upload if they stay Failure.

#4 [LOW]: the card Part is smaller than the baked scale
Location: CrowdPit.Fan01..18 card Parts (report 06 C4: 2 x 4.5 x 0.1) against the 8 images
Expected: a standing figure the same size as the 3D fans (4.5 studs).
Actual: the images bake at 98.46 px per stud, so 256 x 512 = 2.600 x 5.200 studs at true scale; on a 2 x 4.5 card the figures show 87% tall and 77% wide (11% too thin). Sway and Up share the scale and the feet line.
Fix: architect: size the cards 2.6 x 5.2 (base y 0, centre y 2.6) or accept the shrink.

#5 [LOW]: pivot conventions differ between tiers (for the luau-scripter)
Location: Assets.Crowd.FanRig_* / Assets.Rigs.Volt versus Assets.Crowd.FanPose_*
Expected: report 06 D2 "the near or mid clone takes the card's CFrame".
Actual: FanRig_* and Volt: PrimaryPart Root, pivot at the FEET (PivotTo puts the feet on the target). FanPose_*: PrimaryPart Body, pivot at the Body CENTRE, 2.25 above the feet, so PivotTo or BulkMoveTo of Body to the card CFrame is right for the mid tier; a near rig needs card.CFrame * CFrame.new(0, -2.25, 0) (or the card's base). Both fan families face -Z (back toward the booth camera at +Z); VOLT faces +Z.
Fix: luau-scripter: use the per-tier offset in CrowdFx.

#6 [LOW]: gotcha for luau-notes
Location: execute_luau, MeshPart.CollisionFidelity
Actual: reading CollisionFidelity right after re-parenting a template can still return Default for one frame (FanPose_A read Default after the fix, Box on every later read); set it while the model is in Workspace, then read it in a separate call.
Fix: Game Master: add to the notes if wanted.

WAITING ON AIDEN:
- { "gate": "studio_ui", "ask": "Save the place (Ctrl+S in the open 'music game' Studio session) so the Phase 3 templates (FanRig_B-D, FanPose_A-D, Assets.Rigs.Volt) and the RBX_ANIMSAVES clip moves survive a Studio restart. Nothing was saved or published by this cycle.", "since": "2026-10-23" }

READY FOR REVIEW
