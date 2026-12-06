=== WORLD BUILT ===
Cycle: 4 (HYPE DROP story build "The Forever Loop"), world-builder run 5
Studio: 7a8d5654-fb4d-4b62-8b01-fef5151bc401 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/c4/world-builder-5-story-props.md (written; same text)
Task: Build Order step 3: the 4 Assets.Story props, project and verify the StoryMarks and the 10 story Shots, confirm FanRig_B's facing, diagnose buglist #29 (VOLT missing in RivalPanel)

BUILD TYPE: detail
LIGHTING: skipped (not ordered this cycle; Lighting untouched, reads ClockTime 23.0, Brightness 1.20)

ZONES BUILT:
- ReplicatedStorage/Assets/Story (no Workspace.Map zone; the story plays at Map/Booths/Booth4): 4 prop models, 14 parts, 0 lights, openings: none, CameraPoint: n/a (no new zone)
  - DeckTarp 3 parts, StreetSpeaker 4, GarageTV 2 (+ SurfaceGui TvGui > Frame Face), LoopTower 5 (counts as the spec: 3/4/2/5)

TAGGED OBJECTS:
- None (the spec adds no tag; props and actors are client-local and found by name)

ASSETS INSERTED:
- None (primitives only; no insert, no generate)

VERIFICATION:
- Unanchored parts: 0, default-named instances: 0 (c4-w5-4: every part checked against the World Layout table: size, local position, colour, material, transparency; 0 problems)
- Every prop part: Anchored true, CanCollide / CanQuery / CanTouch / CastShadow false; the only Neon parts are DropGlow (steady, Transparency 0.4), LoopRing (Transparency 1, scripts raise it), LoopTower Ring1 / Ring2 / Top (steady). No script, light, emitter, sound or animation inside any prop
- Decorative or thin parts with CanCollide=true: 0
- Untagged slabs with CanCollide=false: n/a (client-local template folder, nothing is walked on)
- Interactive objects inside solid geometry: 0 (no interactive object; mark clearances measured below)
- Sealed openings: 0
- Tag counts match the tags table: yes (no tags)
- Pivot: each model's PrimaryPart.PivotOffset is set so Model:GetPivot() is the spec's local origin (feet centre; DeckTarp = deck base centre; GarageTV = body centre); verified (0,0,0) on all four
- Workspace untouched: Workspace.Map 340 BaseParts before and after, StarterGui still TapGui/DropGui/YouTag/ShowGui, ServerStorage 4 children, no W5* leftover anywhere (c4-w5-10 plus a final read)
- Console after the run: only "PlayerData: mode Memory" and the existing DropClient "PlayerModule has not arrived after 10 s" line (not mine)
- Screenshot: taken (Edit viewport and play viewport); the props themselves were verified numerically (they live in ReplicatedStorage; StoryCast places them in S6)

TOTAL PART COUNT: 340 / 900
  (Workspace.Map static, unchanged. The 14 Assets.Story parts are templates, client-local at runtime, at most 14 on stage: the spec's worst case stays 710 of 900.)
SPAWN: Map/Arena/SpawnLocation at (0, 0.5, 0), unchanged (Enabled, the only SpawnLocation)

REMOVED: None
ROLLBACK:
- Destroy ReplicatedStorage.Assets.Story (4 models). Nothing else changed in the place. Lighting not touched.

=== FINDINGS FOR THE GAME MASTER ===

## 1. The 4 props (Assets.Story), exactly per the World Layout, plus three notes
Chunks in T-Interactive/games/drop/world/: c4-w5-2-build-props-a, c4-w5-3-build-props-b, c4-w5-4-verify-props (all start with the place assert).
- PrimaryPart: DeckTarp.TarpTop, StreetSpeaker.Pole (the spec's "Base = Pole"; part keeps the name Pole), GarageTV.Body, LoopTower.Base. Only LoopTower has a part literally named Base; StoryCast must use model.PrimaryPart or PivotTo, not FindFirstChild("Base").
- Model pivot = the spec's local origin (PivotOffset set), so prop:PivotTo(CFrame.new(cx+x, y, z) * CFrame.Angles(0, rad(yaw), 0)) is exact for all four (GarageTV: mark y = body centre; DeckTarp: y 4 = deck base). Do NOT place props by bbox bottom (local bbox bottoms: DeckTarp 2.6, StreetSpeaker 0, LoopTower 0, GarageTV -1.3).
- DEVIATION, flagged: GarageTV.Screen.TvGui.Face = Back, not "Front". NormalId.Front is the part's -Z face, away from the booth camera; the prop faces +Z. Screen part is not rotated. Rest of TvGui as spec (PixelsPerStud 50, LightInfluence 0, Brightness 1.2; Frame Face {1,0},{1,0}, #0B0716; canvas 180 x 110 px).
- Observation, built as specified: DeckTarp.TarpTop's front edge is local z 1.8, TarpFront's back face 2.1: a 0.3 stud see-through gap (cosmetic; optional fix TarpTop Size.Z 4.2, Z 0.3).

## 2. FanRig_B facing for Story.RigYawOffset: 180 is correct
- FanRig_B/D: Head bone z +0.125, headfront bone z -0.346, so the face points -Z at identity. Yaw 0 (face +Z, booth camera) needs +180; PitFront 180+180=360 leaves PIP facing -Z (toward the stage; his face shows to PitHero's stage-edge camera). VOLT is opposite (headfront z +0.525 vs Head -0.218: faces +Z).
- FOUND for StoryCast (S6): GetBoundingBox() on these rigs includes the invisible 1x1x1 Root part, so bbox bottom is 0.5 x scale BELOW the feet (FanRig bbox y -0.5..4.5, Body mesh 0..4.5; VOLT -0.5..6.0, mesh 0..6.0). "Bounding-box bottom at the mark's y" would float PIP 0.425 and KNOX 0.675 studs. The pivot is already at foot level: use PivotTo(CFrame.new(cx+x, y, z) * CFrame.Angles(0, rad(yaw+RigYawOffset), 0)) after ScaleTo.
- Rest-pose Body box 2.533 x 4.5 x 0.97 times scale; head centre about 4.0 x scale (Head bone 3.547, mesh top 4.5; there is no head_end bone).

## 2b. Real geometry the spec's clearance column missed (booth-relative x, cx = -12)
- Arena.Barricade segments at z -17..-16 (y 0..3; x -20..-4 around Booth4) between stage (front edge z -18) and pit. PitFront at z -15.5 left PIP 0.09 stud from it.
- Backdrop fronts are NOT z -39.5: garage Shell -41.85 (its Props mesh, x -8..-4 only, reaches -39.64); club Shell -40.45; festival -41.45; stadium -41.04; space ChromeArch -40.45 (raycast-confirmed flat across the marks).
- Gear is venue-gated (Content.Gear venueMin): lightbars/haze/speakers/confetti 1; lasers/ledpanels/mirrorball 2; sparks/fireworks 3; jumbotrons 4; hologram 5. Boxes at Booth4 (x rel, y, z): stacks +-(6.75..11.25) y 4..11.84 z -23.19..-19.31; confetti cannons +-(2.77..4.23) y 4..7 z -19.72..-18.28; ledpanels frames +-(4.75..9.25) y 4..11.67 z -36.56..-35.44; jumbotron frames +-(7.25..11.75) y 12..19.32 z -38.70..-37.55; fireworks rack +-4.25 y 15.5..17.6 z -39.34..-37.06; hologram +-3 y 4.46..13.69 z -34.13..-31.87. Neighbour booths are 24 apart (Booth3's right jumbotron frame is 0.5 from Booth4's left one).
- Method: Booth3/4/5 + Arena + Wings cloned into a WorldModel under ServerStorage (destroyed in the same chunk), gear from ServerStorage.Templates.Gear at the real anchors, backdrops from Templates.Venues at (cx,4,-42). Scenes: garage1 (garage + venue-1 gear: the Prologue), club2 (club + venue-2 gear: Ch.1), showcase (space + all 11 gear). Gaps are exact box-to-box; rigs use the rest-pose Body box.

## 3. FINAL StoryMarks rows (booth-relative; y = feet, GarageTV y = centre; yaw 0 faces +Z). Three change, four stand.
| id | x | y | z | yaw | vs spec | gaps (garage1 / club2 / showcase) |
|---|---|---|---|---|---|---|
| PitFront | 0 | 0 | -15.3 | 180 | z was -15.5 | barricade 0.29 (was 0.09); front-row card plane 0.84; GlowStrip 1.79; same in all scenes |
| DeckLeft | -5.6 | 4 | -27 | 0 | unchanged | DeckBody 0.79, JogL 1.65, StackL 3.40 |
| DeckRight | 5.6 | 4 | -27 | 0 | unchanged | DeckBody 0.35 (z gap), JogR 1.04, StackR 3.16; KNOX box 3.42 wide, DJ at x 0 2.4 clear |
| TarpDeck | 0 | 4 | -24.5 | 0 | unchanged | covers the deck by design: rests on DeckBody (0.00), TarpFront 0.10 from DeckLights, 0.16 above jogs, 0.6 above NamePlate |
| StreetSpeaker | -10.5 | 4 | -37.5 | 0 | unchanged | garage1: Props mesh 2.87, Shell 4.05. club2: ledpanels FrameL 1.15. showcase: Box and Pole OVERLAP jumbotron FrameL (venue 4+ only) |
| GarageTV | 8.5 | 9.5 | -40.15 | 0 | z was -38.8 | garage1: Shell 1.45 (floats 1.45, was 3.05). club2/showcase: 0.05 from Shell/ChromeArch, no overlap |
| TowerBack | 10 | 4 | -39.0 | 0 | z was -38.5 | ledpanels z gap 1.24 (was 0.74: the architect's >= 1 stud met). club2: Shell 0.25, FloorTiles edge 0.00 (no overlap). showcase: Ring2/Top/Mast OVERLAP jumbotron FrameR (venue 4+ only) |

Showcase overlaps cannot be cleared at the spec's x (jumbotron frames fill x +-(7.25..11.75), y 12..19.3; neighbours fill the sides). Only venue-4+ profiles (Tour Log replays, free play after the Stadium). Your call: (a) accept, (b) StoryCast/StageFx hides gear jumbotrons while Story_streetspeaker / Story_looptower stands, (c) alternates StreetSpeaker x -5.8 and TowerBack x 5.75, COMPUTED from the box tables (not run through the scene; gaps about 0.15-0.35), which put the props nearly behind the deck marks so the Shots need a rerun. Also: from the Shots' cameras the LED panels (venue 2+) hide GarageTV and the lower tower mast (fine in the Prologue; the tower shows from Ring2 up, which is what TowerClose frames).

## 4. FINAL Shot rows (CameraRig: CFrame.lookAt(eye, look), vertical FOV; booth frame = x offset from cx)
Screen y 0 = top; y identical at 16:9 and 844x390 (vertical FOV), x differs. Targets: hero head y .25-.45, nothing important below .70, no visible part within 1 stud of the eye. Chunks c4-w5-6 (spec rows), c4-w5-7 (tuned).
| id | frame | eye | look | fov | changed | result (x 16:9/844, y) |
|---|---|---|---|---|---|---|
| StoryWide | booth | {0,13,20} | {0,0.6,-30} | 55 | look y was 7 | PIP@DeckLeft head x .44/.45 y .38; KNOX head x .57/.55 y .34 (spec: .50/.46 out of band); PIP@PitFront head .52 (was .64), feet .61, front row .62 (was .74); backdrop top .18 |
| PitHero | booth | {3,8.5,-21} | {0,-0.4,-13} | 50 | look y was 2.5 | PIP@PitFront head x .56/.55 y .36 (was .58); chest .44 |
| DeckClose | booth | {0,10,-14} | {0,6.5,-24.5} | 45 | none | tarp top y .32; deck .55; flap bottom .58; tarp ends x .21/.79 (16:9), .26/.74 (844) |
| SpeakerClose | booth | {-3,11,-21} | {-10.5,12.5,-37.5} | 45 | look y was 10 | speaker box x .49 y .36 (spec: .19, top edge); box top .29 |
| GarageTV | booth | {5,10,-27} | {8.5,8.1,-40.15} | 40 | follows the new mark; y was 9.5 | TV centre x .50 y .36 (spec y .50); edges x .39/.61 (.41/.59); top .22, bottom .49 |
| KnoxClose | booth | {2,10,-15} | {5.6,8.1,-27} | 40 | look y was 9.5 | KNOX head x .50 y .36 (spec .51); shoulders y .47 |
| TowerClose | booth | {2,12,-18} | {10,13.1,-39} | 45 | follows the new mark, aims at the glowing top | tower Top x .50 y .36; Ring2 y .53 |
| StreetWide | world | {0,26,100} | {0,14,-40} | 58 | eye z was 80, fov was 50 | outer pit corners of Booth1/8 x .08/.92 (16:9), .16/.84 (844) (spec: -0.10/1.10, cropped at 16:9); wall ends x .17-.83; wall top y .37; pit front row .60 |
| WallCentre | world | {0,20,2} | {0,22,-47.5} | 46 | none | RivalPanel (x -7.2..7.2, y 18.64..33.04) top y .24, bottom .58, x .40-.60; VOLT's head within it about world y 28.4 -> y .35 |
| PitSweep | world | {-22,8,6} | {-12,2,-12} | 55 | none | front-row centre y .42; pit ends x .22/.27 and .72/.68; stage front edge .37 |
Eye clearance (nearest visible part): PitHero 1.24 (DeckTarp.TarpFront, a prop on stage only in P1; 1.72 without props, DeckLights); DeckClose 5.92; SpeakerClose 3.05; GarageTV 2.45; KnoxClose 4.51; TowerClose 4.93; StoryWide 13.0; StreetWide 28.6; WallCentre 19.0; PitSweep 8.0. None under 1 stud, in all three scenes.
Sight lines (eye -> subject, own prop/actor excluded, only what is on stage in that shot's scenes): every hero clear in garage1, club2, showcase EXCEPT GarageTV's TV behind the LED panels in club2/showcase (clear in the Prologue); TowerClose Top/Ring2 behind jumbotron frames in showcase only; StoryWide's backdrop top corners behind jumbotrons in showcase; PitHero's PIP chest (not head) behind a sparks base in showcase.
Notes: StreetWide's eye z 100 is past the Arena floor edge (z 80): camera over empty space, nothing renders behind it (StreamingEnabled false). Look y values were bisected to put the mean hero at .36, rounded to 0.1.

## 5. DIAGNOSIS, buglist #29 (read-only; no fix made)
ROOT CAUSE, reproduced in Studio: a ViewportFrame inside a SurfaceGui (or BillboardGui) that is a child of a Workspace part draws nothing, not even its own solid background. RivalView sits under Workspace.Map.Arena.HeadlineScreen.HeadlineGui (a SurfaceGui child of the part). Camera, rig, lighting, animation are fine. The same RivalView copy draws VOLT in a ScreenGui, and on a part when the SurfaceGui is parented to PlayerGui with Adornee = the part.
Evidence (client of a short play session with DevHooks Track boss1 so the panel was live; chunk c4-w5-13; images under C:\Users\aiden\.claude\projects\C--Users-aiden-LifeIsRoblox\8ea24262-9490-4cb6-a108-472cc1d1159e\tool-results\):
- live state: panel and view Visible, 144x144, CurrentCamera cf (0,4.21,7.67) looking -Z, FOV 30, WorldModel > Volt pivot (0,0,0), Head bone (-0.20,3.81,-0.22). The c2 report's "Head at NDC y -1.93" is wrong: Head is at NDC y -0.16 (panel y .58), and in all five clips (Rival_Challenge/Groove/Spin/Dance/Bow, 5 times each, Edit-mode stepping) y .58-.60, never out of frame.
- mcp-Roblox_Studio-blob-1793080973876-6y20md.jpg: boss live, the wall region where the panel docks is empty.
- ...1793081010457-nhes7y.jpg: ScreenGui copy renders VOLT waist-up. ...1793081048310-95z4p0.jpg: SurfaceGui copy on a Workspace part: red control Frame and label draw, the three ViewportFrames (VOLT copy, bare green, blue cube) do not. ...1793081081392-9bh8fk.jpg: four SurfaceGui settings (PixelsPerStud/FixedSize, LightInfluence 0/1, Brightness 1/1.2, AlwaysOnTop) and a BillboardGui: none draws a ViewportFrame. ...1793081105628-zf5jpb.jpg: PlayerGui SurfaceGui with Adornee = part: VOLT draws.
- Edit probe (c4-w5-9; ...1793080817560-zlrzyz.jpg): shipped Volt with the code camera shows fine; clearing MetalnessMap or the SurfaceAppearance changes only the finish, so the Volt PBR maps are not the cause; FanRig_B control fine.
Caveat: Studio only. gate #32 (Roblox app) is the first real client; S6's acceptance should repeat the capture there.

Rig measurements (ReplicatedStorage.Assets.Rigs.Volt, scale 0.0353): PrimaryPart Root; pivot (0,0,0); bbox centre (0,2.75,0) size (2.583,6.5,1.505) (y -0.5..6.0 because it includes Root). Two BaseParts: Root Part 1x1x1 at (0,0,0) Transparency 1 Anchored CanQuery false (not named HumanoidRootPart); Body MeshPart 2.583x6.0x1.505 at (0,3,0) Transparency 0 Anchored with a SurfaceAppearance (Color/Metalness/Normal/Roughness maps). Bones at rest: Hips y 2.827, neck 3.635, Head 3.875 (z -0.218), headfront (0,3.875,0.525), hands (+-1.09, 2.4), toes 0.03. The crest is part of the mesh (top 6.0).
Camera as built: bottom -0.5, top 6.0, waist = -0.5 + 0.45*6.5 = 2.425, centre y 4.2125, height (6.0-2.425)*1.15 = 4.111, distance 2.0556/tan15deg = 7.671: eye (0, 4.2125, 7.671) looking at (0, 4.2125, 0), FOV 30; frames y 2.16..6.27, x +-2.06 (VOLT from just above the hips up, crest 6.5% below the top edge): exactly the cycle 2 waist-up intent. No camera change needed (optional: excluding Root gives centre 4.35, distance 7.08, a 0.14 stud shift).
Where the values live: Balance.Boss.ViewFov 30, ViewWaistFraction 0.45, ViewPadding 1.15; the CFrame is computed at runtime in StageFx.buildVolt (StageFx.luau 2364-2381) from rig:GetBoundingBox(); no Content row, no attribute. Lighting (Boss.ViewAmbient #8A7CB0, ViewLightColor #F2EEFF, ViewLightDirection (-0.3,-1,-0.6)) is copied onto RivalView at StageFx init (3755-3762).
Panel geometry: HeadlineGui canvas 1920x240 (PixelsPerStud 10 on the 192x24 HeadlineScreen, Face Back, Brightness 1.2, LightInfluence 0); RivalPanel AnchorPoint (0.5,0), Position {wallDockX,0},{0.04,0}, Size {0.075,0},{0.6,0} + UIAspectRatioConstraint = 144x144 px = 14.4 studs (world y 18.64..33.04).
FIX for run S6 (StageFx, not mine): in StageFx init where `_rival.panel` is found, create once on the client a SurfaceGui "HeadlineRival" under PlayerGui with Adornee = ClientState.headlineScreen(), Face = HeadlineGui.Face (Back), SizingMode PixelsPerStud, PixelsPerStud 10, LightInfluence 0, Brightness 1.2, ResetOnSpawn false, and reparent RivalPanel into it. Same 1920x240 canvas, so dockRival/stepRival scales stay valid; _rival.view, _rival.grid and the PixelGrid fallback move with it. (Alternative: reparent the whole HeadlineGui that way.) Verify with a wall capture during a boss track. Until it lands, every story `wall volt` step (P0, C1_1, C1_2, C1_3) shows at best the PixelGrid.
Temporary probes (all destroyed): StarterGui.W5_VoltProbe (Edit; StarterGui back to 4 ScreenGuis), a CoreGui probe, ServerStorage WorldModels (in-chunk), client parts/GUIs in the play session. Play stopped; Studio reports Edit.

ISSUES:
#1 [MEDIUM]: VOLT never shows in RivalPanel (buglist #29, root cause found)
Location: Workspace.Map.Arena.HeadlineScreen.HeadlineGui.RivalPanel.RivalView; StageFx.luau 3743-3770
Expected: VOLT waist-up in the 144x144 panel. Actual: nothing draws; ViewportFrames do not render in Workspace-parented SurfaceGuis (reproduced; renders in a ScreenGui and in a PlayerGui SurfaceGui with Adornee).
Impact: no VOLT on the wall in boss sets, the VOLT entrance and every story `wall volt` step.
Fix: luau-scripter (run S6) — host RivalPanel in a PlayerGui SurfaceGui with Adornee = HeadlineScreen as described; keep the camera.

#2 [LOW]: StoryMarks rows to patch in Content (S5 owns the rows)
Location: Config.Content StoryMarks, Shots
Expected: spec rows. Actual: three collide or float against real geometry (barricade 0.09, TV 3.05 off the wall, tower 0.74 from the LED panels); 7 Shots rows miss their targets.
Impact: PIP clips the barricade, floating TV, tower too close to the LED wall, heads off-band.
Fix: luau-scripter — PitFront z -15.3, GarageTV z -40.15, TowerBack z -39.0; Shots per section 4.

#3 [LOW]: StreetSpeaker and LoopTower overlap jumbotron gear in the Showcase / venue-4+ skin
Location: StoryMarks StreetSpeaker (-10.5,4,-37.5), TowerBack (10,4,-39)
Expected: no overlap. Actual: speaker box/pole cross jumbotrons FrameL; tower Ring2/Top/Mast cross jumbotrons FrameR.
Impact: cosmetic clipping on replays by venue-4+ players.
Fix: architect — choose (a) accept, (b) hide jumbotrons while the prop stands, (c) alternates x -5.8 / x 5.75 (then rerun the Shots).

#4 [LOW]: StoryCast must place rigs by pivot, not bounding-box bottom
Location: spec text "Pivot so the bounding-box bottom sits at the mark's y" (StoryCast.place)
Expected: feet on the mark. Actual: bbox includes the invisible Root, 0.5 x scale below the feet.
Impact: PIP floats 0.425, KNOX 0.675 studs.
Fix: luau-scripter (S6) — PivotTo at the mark after ScaleTo.

#5 [LOW]: DeckTarp has a 0.3 stud gap between top sheet and front flap (as specified)
Location: ReplicatedStorage.Assets.Story.DeckTarp.TarpTop / TarpFront
Expected: continuous tarp. Actual: top ends local z 1.8, flap starts 2.1.
Impact: thin see-through line in DeckClose.
Fix: world-builder — TarpTop Size.Z 3.6 -> 4.2, Z 0 -> 0.3 if the architect agrees (nothing collides).

#6 [LOW]: GarageTV.Screen.TvGui.Face is Back, not Front as written
Location: ReplicatedStorage.Assets.Story.GarageTV.Screen.TvGui
Expected: visible to the booth camera. Actual (spec value): Front faces -Z, away from it.
Impact: none (deliberate); the spec text should say Back.
Fix: architect — correct the World Layout line.

WAITING ON AIDEN:
- None

Chunk files (all in T-Interactive/games/drop/world/): c4-w5-1-survey-rigs, -2-build-props-a, -3-build-props-b, -4-verify-props, -5-marks-clearance, -6-shots-projection, -7-shots-tuned, -8-marks-final-gaps, -9-volt-viewport-probe, -10-probe-cleanup, -11-volt-clip-pose-probe, -12-gear-venue-aabb-survey, -13-rivalview-play-probe-notes (.luau).

READY FOR REVIEW
