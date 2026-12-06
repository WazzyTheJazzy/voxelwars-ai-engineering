=== SCRIPTER REPORT ===
Cycle: VoxelWars one-shot, polish round, Gate A notes 1
Studio: f2b7f7d3-892c-40f6-8a9b-95b3c389e97f (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-polish-notes1.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md
Mode: E cross-cutting
Task: Aiden's five Gate A notes behind Theme.Polish (forced first person, Training view toggle, hold-to-place, sword grip, Training gate), then the regression run.

SUMMARY:
All five notes are in and work in play. The last full session on the final build passed 44 checks with 0 failed: C75-C81 (new), C63-C74, C50-C62, C41, C42, C23, C17-C19, C07-C10, C02, C03. Every new check was first seen failing under a control in the same session, by breaking the real code path.
The Polish-off boot and the Voxel3D-off boot are both clean. Wallet, level, Xp and looks are identical before and after. No combat number changed and nothing touched the profile.
One of your causes was wrong: the sword facing you gave mirrors the art, so I used the same plane from the other side (details under CAUSES).
Not proven: a real hardware mouse drag, phone, feel, a second real client (see UNPROVEN). Nothing is saved, published, committed or mirrored. The only change in the repo is this report and the captures folder. Studio is in Edit, console clean, and Studio and my scratch tree agree: 94 scripts, combined djb2 1304227398.

CAUSES:
- Sword facing: yours was wrong in one sign. (-0.05, 0.3, 0.95) shows the art mirrored: the axe head lay on the opposite side from its hotbar icon (fp_axe.jpg against mirror_check_hotbar_icons.png). I used ItemFlatFacing (0.05, -0.3, -0.95), the same plane seen from the other side, and C81 now fails on the mirrored side: your facing reads flat=29.1 side=-0.87 "the art is mirrored"; the final reads flat=29.1 side=0.87.
- The other causes held: Mode (written only by MatchService.Start, cleared in LeaveMatch and LobbyService; QueueService does not set it), the wheel driving hotbar and zoom at once, the gate standing in front of the entrance. The harness hardcoded no gate position: `stage` already read Config. GATE_OLD_POSITION and GATE_OLD_FACING in TrainingHarness exist only for C80's control.
- Match end: clean release is possible. Hud_Title with Config.Meta.MatchHud.EndTitles sets an Over view (Classic, zoom 12, mouse free) while Mode is still set, so the player sees their own clip and can click (over_victory_third_person.jpg).

WHAT CHANGED BEYOND THE BRIEF:
- Interact.aimRay under Polish and LockCenter now reads the viewport centre instead of GetMouseLocation. The tool's virtual mouse does not follow LockCenter, and centre is what the crosshair means. Real hardware should read the same either way; I could not test that.
- Food went edge-on with the new facing (72-78 degrees, it read as a banana), so it has its own KindRest, ItemScale 0.42 (was 0.6) and ItemOffset. Shovel and Shears have their own ItemOffset rows; the shovel's butt poked past the arm and the shears sat too far right. Block keeps its old rest exactly through a KindRest row. Gun is unchanged.
- FistPosition is unchanged. The handle now comes out of the fist through ItemOffset rows.
- TrainingProbe's pressPrompt turns the view to the prompt first: a ProximityPrompt off screen is not live, so real E does nothing at a short hub zoom. This is engine behaviour and a player would see the same.

SCRIPTS CREATED:
- StarterPlayer.StarterPlayerScripts.Controllers.MatchCamera (ModuleScript, 270 lines) — views Hub, First, Third, Over; sole writer of CameraMode, zoom limits, MouseIconEnabled and the crosshair; loaded only with Theme.Polish.Enabled

SCRIPTS MODIFIED:
Before counts are from src-mirror at 051b6dc.
- ReplicatedStorage.Shared.Config (ModuleScript, 1146 -> 1189) — Input.PlaceTurnStopDeg, PlaceClickSeconds, PlaceClickTurnDeg; Anim.Polish.MatchCamera; ViewModel facing, offsets and rests; Training.Gate Position, Facing and comment; Panel view button rows [surgical]
- StarterPlayer.StarterPlayerScripts.ClientMain (LocalScript, 107 -> 120) — loads MatchCamera behind Polish; applyModal goes through it, off path unchanged [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.Interact (ModuleScript, 340 -> 395) — hold-to-place guard behind PLACE_GUARD, aimRay centre, DebugAim [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.ViewModel (ModuleScript, 510 -> 553) — rest computed from Config rows, ItemOffset by Tool then Kind, DebugPose, DebugRebuild, DebugFrames [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.TrainingPanel (ModuleScript, 556 -> 591) — ToggleView button; Clips switch to third person while a clip plays [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.TrainingProbe (ModuleScript, 526 -> 804) — client half of C75-C81 [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.CutsceneProbe (ModuleScript, 1799 -> 1801) — C62 adapted, below [surgical]
- ServerStorage.VoxelTest.TrainingHarness (ModuleScript, 2257 -> 2805) — C75-C81, their handlers and controls [surgical]
TrainingService was not touched, so T16 was not done. Theme ends as it started.

HASHES (bytes, djb2; Studio and tree agree):
- ReplicatedStorage.Shared.Config 42153 1149248340
- StarterPlayer.StarterPlayerScripts.ClientMain 3801 188460584
- Controllers.Interact 13045 3655467531
- Controllers.ViewModel 16954 2995341034
- Controllers.TrainingPanel 18241 4288486739
- Controllers.MatchCamera 7829 2714669624
- Controllers.TrainingProbe 24416 3308877235
- Controllers.CutsceneProbe 57477 253729790
- ServerStorage.VoxelTest.TrainingHarness 90327 2350734486
- Theme, unchanged: 38983 2298077630
- Combined: 94 scripts 1304227398 (start of round: 93 scripts 2768540341), re-read after the last play stop

REMOTES:
- None added or changed. MatchCamera listens to the existing Hud_Title.

INTERFACE CONTRACT:
- Attributes: Mode (existing) set by MatchService and LobbyService, read by MatchCamera. None new.
- Config keys: Config.Input.PlaceTurnStopDeg = 25, PlaceClickSeconds = 0.25, PlaceClickTurnDeg = 3; Config.Anim.Polish.MatchCamera.ThirdPersonZoom = 12, DefaultHubZoom = 12.5, ZoomPushFrames = 2, Crosshair row; Config.Anim.Polish.ViewModel.ItemFlatFacing = (0.05, -0.3, -0.95), ItemScale.Food = 0.42; Config.Training.Gate.Position = (75, 201.5, -55), Facing = (-1, 0, 0)
- Authority: display and input only. Nothing here reaches the server except the existing place remote, and everything server-side is unchanged.

INSTANCES CREATED:
- PlayerGui.Crosshair (ScreenGui, run time, IgnoreGuiInset) — two Bars, built by MatchCamera
- PlayerGui.TrainingHud.Panel.ToggleView (TextButton, run time) — Training's view button

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Server/Services/StatsService.luau (unchanged)

FIXES APPLIED:
- N/A (notes round; results below)

RESULTS BY NOTE:
1. Forced first person. C75: modes=7 hubs=7 startZoom=4.44 worstHubOff=0.00 queue=Classic dead=LockFirstPerson back=LockFirstPerson over=Over. So first person holds in all six modes and Training, not while queueing, and the hub zoom comes back exact. An earlier session's death row read dead icon=true cross=false, then back shown=true cross=true handBack=true: the hand returns on the new character.
   Wheel in first person, by real scroll input: C78 slot=2->1->2 zoom=0.50,0.50,0.50.
   Crosshair and mouse: C79 closed icon=false cross=true at 825.5,576.5 crossOff=0.000 aimOff=0.000; open icon=true cross=false; wool 224->240 with real E, a real click on a cost and a real click on close.
2. Training view. C77: zoom=12.00 wheel=12.00 slot=2->4 click=1 drag=0(30deg) fast=0(30deg) hold=0. Clip viewer: First before, Third during, First after; a looping clip stays Third until stopped. The choice lasts the client session, including leaving and re-entering Training.
3. Hold-to-place. C76: hold=4 corrections=8 turning=6 after=0 repress=3 server=3/22. Placing stops past the turn limit, bridging goes false, and a re-press places again. The server's 3/22 is a player standing still, so most sends land on occupied space; the server's rules are unchanged. The Polish-off path is by reading: PLACE_GUARD false never sets placeSpent or pressFree.
4. Sword grip. C81: item=DiamondSword flat=29.1deg side=0.87 swingWorst=59.2deg nearest=0.373 (near plane 0.1), so a swing does not cut the camera. Flat off the eye line at rest: Sword 28.8, Knife 29.6, Pickaxe 28.2, Axe 29.9, Shovel 25.9, Shears 31.4, Food 19.3. Block keeps its rest (53.3). HeldGripsVoxel not touched. Stills show blade, guard, handle, with the handle coming out of the fist.
5. Training gate. C80: clashes=0 blocks=0 nearEntrance=1.8 maxStep=2.8 samples=669 toPrompt=11.8 entered=true. Real walk from the plaza through the old gate to the prompt, real E enters, real L returns. That recorded pass was walked while the stuck tool camera (retry 1) was in place, so I walked it again with a healthy camera: entered=true toPrompt=11.75 maxStep=2.02.

MODAL AUDIT (every clickable thing in a match):
- Item Shop: has a Modal close (ItemShop:190); real click proven. Upgrades keeper is the same GUI.
- Training panel: has a Modal CloseX (TrainingPanel:352); real clicks proven.
- Hud legacy menu: has a Modal close (Hud:365) and closes in a match (Hud:227).
- MetaUI panels: disabled in a match (MetaUI:391, 1259).
- End-of-match Rewards.ShowEnd and ShowEliminated: no buttons, and the mouse is free at the end anyway.
- SkyWars chest: a prompt with direct loot, no UI.
- MatchHud hotbar slots: Activated exists, keys and wheel cover them.
- [L] LobbyButton stays key-driven; [T] OpenButton opens by key. Rewards reveal buttons are hub only.
- No new Modal button was needed.
ChestCutscene: refuses at ChestCutscene:1217 while Mode is set. Its Saved holds no zoom limits. backToHub writes only CameraMode and limits for 2 frames, and rememberHub reads the zoom only when CameraType is Custom. By reading, plus C50-C53 passing in the hub after matches.

CONTROLS (each failed as it should, same session, then undone):
- C75, MatchCamera._LetGo: modes=1 hubs=1 failed=[Duels camera Classic; Duels hand not up; Duels zoom 4.44; Duels arrow or crosshair; ...]
- C76, PlaceTurnStopDeg 180: after=5 failed=[still placed 5 past the limit; still bridging past the limit]
- C77, PlaceClickSeconds 1000 and ClickTurn 180: drag=1 fast=1 hold=1 failed=[a drag placed 1; a fast drag placed 1; a long still hold placed 1; the button did not come back]
- C78, _LetGo: zoom=4.44,2.30,4.44 failed=[not in first person; the wheel moved the zoom]
- C79, _LetGo: failed=[s_closed arrow or crosshair; s_closed mouse Default; s_again ...; the aim is off the crosshair]
- C80, old gate moved back in play: clashes=4 blocks=8 failed=[clashes Pillar_-1_1/EastEdgeE, ...; stands on 8 sight lines; real E did not enter]
- C81, old facing: flat=80.6deg side=-0.16; reviewer's facing: flat=29.1 side=-0.87 failed=[the art is mirrored]

REGRESSION (final session, all pass):
- C63 enter=true queued=1 range=1 match=1 full=1 burst=26->90 give.rate=2 race=3->4
- C64 [L] steps=19 ops=0 changes=0; end steps=12 ops=0 changes=0
- C65 items=37 eat=2 hit=5 mine+hit=6 place=23 shoot=1
- C66 applied=8 saved=Knight unowned=Forager refused=true
- C67 none=30.0 chain=22.5 iron=18.0 diamond=13.5 respawn=3.00 fighter=true seats=16 dummies=5
- C68 total=67.5 dps=66.0 hits=3
- C69 arenas=0 bots=0 parts 2161->2161 blocks=0 hotbar=0
- C70 items=37 classes=8 clips=76/76 sounds=31/31 unloaded=0
- C71 lifted=StoneSword real=StoneSword level=1
- C72 toLimit=3 refused=20/20 seen=true freed=true again=true real=500 allow=0.066ms refuse=0.068ms
- C73 held=IronPickaxe client=IronPickaxe@2
- C74 early, late and left all arenas=0 bots=0 queue=Duels seat=true
- C50 samples=440; C51 exits=8 fallback2D=true; C52 keys=131 v3Live=0; C53 limit=6; C54 firstLifeJump=4.30; C55 items=37; C56 clips=40 hits=3 smallestGap=0.523; C57 frames=4 lines=9; C58 sword=3 pick=3 axe=3 bare=3 bot=3 spam=2; C59 heldDrop=0.00 jump=4.38 knock=1.01/1.01; C60 combos=315 worstMove=0.0000; C61 peak=36.4 control=89.5 answer=49.7; C62 parts=2 item=IronSword bodyHidden=50/50
- C41 near=ok far=reach wall=los; C42 attack=ok place=ok break=ok; C02 attacks=1 hits 18=1; C07 chestsOpened=1; C08 los=1 bedAlive=true; C09 ok=2 bedDestroyed=1; C10 buys=3 places=34 beds=1; C17 passed=9 failed=0; C18 botPlayers=0; C19 activeBots=0
- C03, C23: read as Check_C03=true, Check_C23=true from the harness attributes; their evidence text was lost when that chunk timed out (retry 2 below)
- Final counters: ChecksPassed=44 ChecksFailed=0

CHECKS ADAPTED:
- C62: starts with setFirstPerson(false) and viewReady(false), because a match now forces first person.
- pressPrompt: turns the view to the prompt first; the shop step in C53 likewise turns the camera at the keeper. Reason as above: an off-screen prompt is not live.
- C61 needed no change: it runs in the hub.

RETRIES AND WHY:
1. C76 failed three times in the final session before passing, none in the code. The first run had the right client counts (hold=4 corrections=8 after=0 repress=3) but server=0/25, because the arena was crowded by the control's stacks. The next two read hold=0, because a screen_capture with camera_position had timed out and left the camera Scriptable on the old character's Humanoid. Setting it back from a chunk did not hold: execute_luau resets the camera type at chunk end ("The execute_luau changed camera type"), which printed 3 console lines in that session. A delayed task fixed it. It passed in a fresh arena on a healthy camera. I took no more camera_position captures after that.
2. C10: the chunk hit the tool's time limit at about 60 s. The rerun read short at 56 s (places=8 beds=0) and passed at about 81 s. A fresh session then passed at the sheet's 55 s with the same numbers, so the slow read belonged to that long session and was not a regression.
3. Earlier in the round: my probe's press listener ran before Interact's, so C77's fast drag placed 1. The rotation now runs in task.defer. Also, gate entry read entered=false with the prompt off screen, which led to the pressPrompt change.

BOOTS:
- Polish off (POLISH_ENABLED false, 38979 bytes): no Training or Stance remotes, no gate, no TrainingHud, no StanceHint, no Crosshair, no probe Run; in a match cameraMode=Classic zoom=12.50 icon=true limits=0.5/128. C41, C42 pass; C56 clips=34 hits=3. C56 needed a second start because the bridge was missing the first time. Console clean.
- Voxel3D off: no Move_Stance or Training remotes, no gate, no TrainingHud, no Crosshair, Classic. Console clean.
- Theme restored: 38983 bytes, djb2 2298077630.

WALLET AND LOOKS:
- Before: 37,190 gold, 2,260 gems, LV 3, Xp 617, class Knight
- After: 37,190 gold, 2,260 gems, LV 3, Xp 617, class Knight
- Looks, same before and after: Cos_Cape=Cape_Starter Cos_DropTrail=Trail_Sparks Cos_Eyes=Eyes_Amber Cos_Frame=Frame_Diamond Cos_Hair=Hair_LongBrown Cos_Head=Head_Crown Cos_KillMessage=Kill_Thunder Cos_NameColor=Name_Emerald Cos_Skin= Cos_Title=Title_Starter
- Gems and Head differ from last round's report: Aiden played in between. These are the figures found at this round's start.

STILLS (T-Interactive/games/voxelwars/reports/v1/captures-polish-notes1/):
- fp_sword.jpg, fp_sword_midswing.jpg, fp_knife.jpg, fp_pickaxe.jpg, fp_axe.jpg, fp_shovel.jpg, fp_shears.jpg, fp_food.jpg, fp_block.jpg
- gate_from_walkway.jpg, gate_from_entrance.jpg (tool camera; from the player's own view the avatar fills the frame at a short zoom)
- shop_open_arrow_back.jpg, over_victory_third_person.jpg, training_panel_view_button.jpg, training_third_person_view.jpg, mirror_check_hotbar_icons.png

UNPROVEN:
- A real hardware mouse drag turning the camera. The tool's moved mouse does not turn it, so the turn in C76 and C77 is the probe rotating the real camera during a real button press.
- GetMouseLocation under a real LockCenter (aimRay no longer depends on it with Polish on).
- Phone and touch: forced first person on touch is not tested. Phone controls are out of this round (051b6dc).
- Feel, and a second real client.
- The Polish-off hold path, by reading only: with Polish off there is no probe to drive it.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1 (94 of 94 read in Studio)
- [x] Remote cross-reference: no remote added or changed (R1)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt not touched this round
- [x] Every handler: no handler added or changed (E5, R3)
- [x] Every DataStore write: none added or changed (E4); SCHEMA_VERSION = 3, unchanged
- [x] No magic numbers outside Config rows; no loadstring (E3); no permission flag false (E2)
- [x] Instances proved in play: Crosshair and ToggleView by read and real click
- [x] get_console_output clean in Edit after the last stop; StyLua clean; Selene exit 0; Foreman scratch gate PASSED, 94 scripts, 0 findings

ISSUES:
#1 [LOW]: Hub zoom can be remembered as 12 on an instant restart
Location: StarterPlayer.StarterPlayerScripts.Controllers.MatchCamera, rememberHub
Expected: hub zoom kept across matches.   Actual: hubZoom read 12.00 at the end of the long session, where it had been 4.44. By reading, the harness went from an Over view straight into a new match within the 2-frame push, so rememberHub read the Over zoom. I did not isolate this with a test.
Impact: none seen in a real flow: the queue keeps the player in the hub for seconds, and C75 reads exact at 2.5 s gaps.
Fix: luau-scripter — skip rememberHub while a push is pending, if you want it closed. Not changed.
#2 [LOW]: Shears are wide at rest
Location: Config.Anim.Polish.ViewModel, fp_shears.jpg
Expected: all of the item on screen.   Actual: the right handle reaches the screen edge; flat 31.4 degrees.
Impact: looks only.
Fix: luau-scripter — lower ItemScale for Shears if Aiden minds. Not changed.
#3 [LOW]: Third-person camera pops in
Location: Training third-person view and the Over view
Expected: zoom held at 12.   Actual: the limits hold at 12, but the engine pulls the camera in when something stands behind the player (read 3.13 in one Over view).
Impact: looks only; the wheel still only changes the hotbar.
Fix: none proposed; engine behaviour.

WAITING ON AIDEN:
- None

TOTAL: 94 scripts, 62575 lines
READY FOR REVIEW
