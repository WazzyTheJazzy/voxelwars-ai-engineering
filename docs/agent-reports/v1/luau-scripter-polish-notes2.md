=== SCRIPTER REPORT ===
Cycle: VoxelWars one-shot, polish round, notes 2
Studio: f2b7f7d3-892c-40f6-8a9b-95b3c389e97f (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-polish-notes2.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md
Mode: E cross-cutting
Task: Aiden's four play notes (menu mouse, holding items like Minecraft, one lock on a chest, swing end) plus T20. Studio in Edit, nothing saved, committed or mirrored.

SWING END, THE ANSWER: cause (a). ViewModel.wantedHere compared camera to Head with ShowDistance 1, and the third-person Action clip moves the Head past that.
- Old rule and old clip, real click: Swing frames head .67 .59 .53 .54 .77; then shown=false, motion nil, for 5 frames at head 1.24 1.34 1.23 1.19 1.03, zoom .50 throughout; then shown=true, remade=1, tip back at rest, move .227.
- Old rule and new clip, control this session: head .60 .50 .46 .47 .84; shown=false for 4 frames at head 1.24 1.31 1.19 1.15; shown=true, remade=1, move .474 at +.35 s. C85 fails on it.
- New rule (camera to Focus) and new clip, real click: shown on all 30 frames, remade 0, head still reaches 1.29; tip moves .576 .149 .075 .096 .132 .162 .181 .137, worst after .1 s is .181, limit .25.
- (b) was also true of the old clip (.379 and .261 per frame) and went with the clip. (c) ruled out: remade is 0 unless the old rule hides the hand.
- Third person in Training, HeldItem against the root per frame, real click: strike 1.75 1.43 1.73, then settling .53 .14 .06 .20 .29 .15 .01. The swing is fast at 26 fps, and its end does not pop.

MENU MOUSE:
- Fixed as you suggested, in both Polish paths: a 1x1 see-through Modal button in its own MenuMouse gui, shown by ClientMain.applyModal. No reason found not to.
- Addition: a 2D chest reveal with no panel open had nothing telling applyModal, and that is the only reveal on live. Rewards now reports it through MetaUI.setRevealOpen.
- MouseBehavior does not discriminate: it read LockCenter in every row, locked or free. C83 judges GetMouseLocation following the tool (pinned at 825.5,576.5 when locked) and real clicks landing.
- Audit in hub first person, zoom .50: 7 panels by MetaUI.Open and 7 stations by prompt moved the mouse 280 to 361 px, 15/15 with the real E at the Locker (450 px). Real clicks landed on Close, the 2D reveal's Nice and the 3D cutscene's Nice. None and after: 0 px, locked.
- Read in code, no click: level-up and reward overlays have no buttons, only reveal's Nice and Wear do. Purchases prompt from the server with the panel open under them, so the guard is up. HubHud buttons with no menu open stay out of reach in first person, as ordinary first person.

HOLDING ITEMS, C81 sword at rest: handle .44,-.62; tip .63,.41; flat 63.2 deg; art not mirrored (side .45 > 0); widest .79, on screen at 1.43 and 1.78; nearest .222 (near plane .1); deepest through a swing .779 (wall contact .87).
Deviations from your numbers, each by eye against the references:
- Block: Yaw 8, not 45. The cube is seen from 37 deg to the eye's left, so 45 shows a face; 8 shows a corner. Centre is .78,-.54, not -.6, and scale .42, so the whole cube stays above the screen's bottom edge.
- Tools: scale .61, higher on the fist. Shears have their own scale .48 and offset because their blades spread both ways. ItemScale now reads by Tool, then Kind.
- Shovel: tip reaches y .49 and passes behind Training's status panel, top right; not clipped by the screen.
- Added: the fist showed shirt colour, because the arm's atlas cell starts with sleeve. cropArm re-tiles the view model's arm only (ArmCapSleeve .375, ArmCellInset .05). C81 checks it.
- Bow: motion and rest rows unchanged, rest and draw looked right. Mine is the same swing, looping.

CHESTS: VW_ChestSide (no latch) carries sides and top, one ChestFront Texture carries the lock. Island chests face their spawn, centre chests face out, Training's faces its spawn: sky rows look .71 to 1.0 at their target across runs, Training .83. Opening darkens both, part 50381e and front 50381e, and the refill lightens both. Polish off: 6 chests VW_Chest, 0 textures.
Added: Training's panel row showed an atlas cell drawn from the old art, a latch on every side, so TrainingPanel mounts the block's own cube for that row. C84 reads what is mounted: 1 front + 5 sides, held cube the same.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED: (base src-mirror at 7273987; bytes djb2 now)
- ReplicatedStorage.Shared.BlockCube (ModuleScript, 95 -> 102) — one FrontFace in Build and BuildTextured [surgical] 3482 3231430160
- ReplicatedStorage.Shared.Blocks (ModuleScript, 205 -> 213) — FrontFace field; Chest variant under Polish [surgical] 5164 3027959342
- ReplicatedStorage.Shared.Config (ModuleScript, 1194 -> 1232) — pose rows, arm crop, ZoomStillStuds [surgical] 44363 306038071
- ReplicatedStorage.Shared.Theme (ModuleScript, 1079 -> 1083) — chest colour and front maps [surgical] 39222 100712487
- ReplicatedStorage.Shared.ViewModelClips (ModuleScript, 267 -> 391) — generated: Swing and Mine are Minecraft's curve; regenerating and formatting gives this file byte for byte [rewrite] 11566 507633838
- ServerScriptService.Server.Modes.SkyWars (ModuleScript, 257 -> 284) — chest facing, TintChest [surgical] 8478 3176843030
- ServerScriptService.Server.Modes.Training (ModuleScript, 572 -> 579) — chest facing, tint on refill [surgical] 18258 1159685826
- ServerScriptService.Server.Services.VoxelService (ModuleScript, 579 -> 595) — BlockOptions.Front, FrontFace templates [surgical] 17385 1624382736
- ServerStorage.VoxelTest.TrainingHarness (ModuleScript, 2924 -> 3295) — C81 rewritten; C83, C84, C85 [surgical] 107282 2263635023
- StarterPlayer.StarterPlayerScripts.ClientMain (LocalScript, 120 -> 139) — MenuMouse [surgical] 4638 140667869
- Controllers.MatchCamera (ModuleScript, 334 -> 338) — T20, the reviewer's replacement [surgical] 10668 3331307418
- Controllers.MetaUI (ModuleScript, 1703 -> 1709) — revealOpen, setRevealOpen [surgical] 55697 322913692
- Controllers.Rewards (ModuleScript, 1681 -> 1689) — reports a reveal open and closed [surgical] 48162 2011195412
- Controllers.TrainingPanel (ModuleScript, 591 -> 597) — the chest row mounts its cube [surgical] 18563 1049744950
- Controllers.TrainingProbe (ModuleScript, 839 -> 1216) — test probe [surgical] 38923 3159060901
- Controllers.ViewModel (ModuleScript, 553 -> 606) — focus show rule, split rest, per-Tool rows, arm crop [surgical] 19473 2611061307
All 94 scripts: Studio 2954624539 = tree 2954624539. StyLua clean, Selene 0, scratch mirror-gate PASSED, all gates 0.

REMOTES:
- None

INTERFACE CONTRACT:
- Attributes: none new
- Config keys, Anim.Polish.ViewModel: ShowDistance 1 (now camera to Focus), Scale .18, HoldFistPosition (.99,-1.36,-2.2), HoldShoulder (.99,-4,-1.4), ItemTip (0,.94,.34), ItemFlatFacing (1,0,0), ItemScale {Default .81, Tool .61, Shears .48, Food .46, Block .42, Gun .5}, ItemOffset {Sword and Knife (0,.25,.09), Tool (0,.37,.13), Shovel (0,.45,.16), Shears (-.15,.6,.2), Food (0,.42,0), Block (0,.3,0), Gun as was}, KindRest {Block Yaw 8 Fist (1.65,-1.47,-2.2), Food Fist (1.25,-1.3,-2.2), Tool Fist (.99,-1.25,-2.2)}, ArmCapSleeve .375, ArmCellInset .05. MatchCamera ZoomStillStuds .05.
- Authority: the hand and clips are display only, combat timing and numbers untouched. Chest facing and tint are server. MenuMouse is client input only.

INSTANCES CREATED: (in Edit; your save keeps them)
- MaterialService.VW_ChestSide (MaterialVariant, WoodPlanks, StudsPerTile 3)
- ReplicatedStorage.Assets.BlockFaces.ChestFront (Texture, Face Top template)
- Runtime only: PlayerGui.MenuMouse (ScreenGui) with Button (TextButton, Modal)

ASSETS USED:
- rbxassetid://76709970532500 — VW_ChestSide colour, new upload
- rbxassetid://129456043094894 — VW_ChestSide normal, new upload
- rbxassetid://83007843398164 — VW_ChestSide roughness, new upload
- rbxassetid://103259331205815 — the lock, existing
Recorded in art/uploaded-fidelity.json, content/assets.json, art/textures/apply-materials.luau. Nothing else re-uploaded.

SCHEMA MODULE: N/A (no shape change)

FIXES APPLIED:
- T20 [from luau-reviewer-polish-notes1-recheck.md] Controllers.MatchCamera — readHubZoom stores only when the zoom held still between reads — VERIFIED: C82 PASS, wall remembered 10.00 with near 2.15.

VERIFICATION: one regression session on the final hashes, controls first.
- [x] C81 control, last round's pose: handle .55,-.48 tip .20,.21 flat 28.0, tip leans left, fist shows sleeve: FAIL. Real: PASS.
- [x] C83 control, MenuMouseOff: free 0/15, all stuck at 0 px, real clicks did not land: FAIL. Real: free 15/15, PASS.
- [x] C84 controls, front tint off, panel icon off and art: opened front stayed ffffff, icon 0+0, sky 6 rows wrong: FAIL. Real: sky 6, Training Left, opened 50381e/50381e, cube 1, icon 1+5: PASS.
- [x] C85 control, OldShowRule: hidden 4, remade 1, jump .474: FAIL. Real: hidden 0, remade 0, worst .181: PASS.
- [x] C82 control, OldHubRead: wall remembered 2.15 and flips short: FAIL. Real: wall 10.00, glass 9.00, plain 7.50, restart and flips 20.00, first0 10.00: PASS.
- [x] C75 control, LetGo: FAIL. Real: modes 7, hubs 7, worstHubOff 0: PASS.
- [x] C76 control, PlaceTurnStopDeg 180: placed 5 past the limit: FAIL. Real: after 0, repress 3: PASS.
- [x] PASS with no new control: C77, C78, C79 (wool 84->100), C80, C62, C56, C02, C57, C50, C51, C52, C53, C07, C08, C09, C41, C42, C69, C70, C17, C18, C19.
- [x] Polish-off boot: chests as above; hub first person, real E, mouse followed to 1000,416, real click closed the panel, guard off after; console clean.
- [x] Voxel3D-off boot: SkyWars starts, 6 chests, console clean.
- [x] Wallet, level, Xp and looks identical before and after: 37,604 gold, 2,260 gems, LV 3, Xp 745, Knight; Cos_Cape=Cape_Starter Cos_DropTrail=Trail_Sparks Cos_Eyes=Eyes_Amber Cos_Frame=Frame_Diamond Cos_Hair=Hair_LongBrown Cos_Head=Head_Crown Cos_KillMessage=Kill_Thunder Cos_NameColor=Name_Emerald Cos_Skin=Skin_Tan Cos_Title=Title_Starter.
- [x] Ends in Edit; Theme restored; no bridges, no C82TestWall.
- [x] Regression console: only test-caused lines (Chest_Wood hidden by the probe, the planned C51 error, the tool's camera-type reset).

RETRIES AND MISSES:
- Dry-run sessions before the regression found three test bugs, all fixed first: C83Mark had no closed row; the portal stands on the plaza's centre, so the stand gave NaN and E_Portal read a stale panel, so C83 now names each row's panel; C84's evidence table was lost when Init swapped it. The block rows and tool rows were also tuned there.
- In the regression, the first C56, C02, C57 and C53 failed. My chunk ran past the tool's 60 s and timed out, killed the player in one-life Duels before the attack, and read C53Hotbar with one item. Run apart on a fresh match, all four passed. C62, C41 and C42 passed inside that timed-out chunk.
- C66 reads false: I called it by mistake without its class drive. It is not on your list and was not otherwise run.
- C84's art control is not literally the old art: VoxelService resolves only variants in use at boot, so its chests show no variant at all. It still breaks the real path, and the old art itself is proven by the Polish-off boot.
- One dry-run chunk required MatchService in a Server chunk, against your standing rule. That session was thrown away.

STILLS: T-Interactive/games/voxelwars/reports/v1/captures-polish-notes2/ — 01 sword, 02 pickaxe, 03 axe, 04 shovel, 05 shears, 06 knife, 07 food, 08 block, 08b block at Place, 09 bow, 10 empty hand, 11-14 sword at 25/50/75/100%, 20-23 chest front, side, top, opened, 24 panel, 24b icon zoomed.

ISSUES:
#1 [LOW]: The old chest art still shows on low-end clients
Location: IconRects.Item_Chest atlas cell
Expected: one lock   Actual: the cell was drawn from the old art; it shows only where Icon3D falls back to the atlas
Impact: a tiny latch on more than one side, in an icon, on a low-end device
Fix: experience-designer or asset pipeline — redraw the cell if wanted. Needs an atlas re-upload, so left out of this round.
#2 [LOW]: The lock is barely legible in the panel icon
Location: Training panel, Give_Chest, 27 px; see 24b
Expected: reads as one lock   Actual: correct cube, too small to read
Impact: cosmetic
Fix: none proposed.

UNPROVEN:
- Feel, and the match to Aiden's references: numbers and stills only, no human eye in play.
- A real hardware mouse: all input is the tool's. A phone. A second client.
- A real purchase prompt over the guard.
- Eat was looked at before its last .1 fist move and not again. Equip is read by motion name in C62, not looked at. A restart mid-swing is read in code, not traced.
- The Polish-off hand is not on live; only MenuMouse and the old chest were exercised on that path.

WAITING ON AIDEN:
- None

Repo files changed, uncommitted: tools/textures/make_textures.py, tools/anim/make_viewmodel_clips.py, tools/skins/make_apply_chunks.py, art/anim/ViewModelClips.luau, art/textures/apply-materials.luau, art/textures/v2/manifest.json, art/textures/v2/{16,512}/VW_ChestSide.png, art/textures/v2/normal/VW_ChestSide_n.png, art/textures/v2/rough/VW_ChestSide_r.png, art/uploaded-fidelity.json, content/assets.json, this report, the stills. Commit, mirror and File > Save are yours.

TOTAL: 16 scripts changed, 63,873 lines in the tree
READY FOR REVIEW
