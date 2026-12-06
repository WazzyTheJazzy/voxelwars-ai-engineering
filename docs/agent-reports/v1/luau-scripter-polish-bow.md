=== SCRIPTER REPORT ===
Cycle: VoxelWars one-shot, polish round, Minecraft bow
Studio: f2b7f7d3-892c-40f6-8a9b-95b3c389e97f (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-polish-bow.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md
Mode: E cross-cutting
Task: bow phase B, plus filing batch 7. Studio in Edit, nothing saved, committed or mirrored.

RESULT: on the Polish path, holding M1 draws, letting go shoots a flying arrow, and the server decides every hit. Polish off still clicks and hits as before. All new checks fail on their controls and pass for real.

BATCH 7, FILED
- Filing chunk: "filed new=2 existing=97 of 99, missing=0, containers removed=1". workspace["batch-7"] is gone.
- art/uploaded-voxel.json: Bow_Arrow 103727131396857, Bow_Stave 135847075666008.
- Both meshes are in ReplicatedStorage.Assets.Models with their attachments. They are Studio instances, so they need your save.

SCRIPTS CREATED:
- game.ReplicatedStorage.Shared.BowFlight (ModuleScript, 41 lines): the numbers in studs, Power, and the one flight equation both sides use.
- game.ServerScriptService.Server.Services.BowService (ModuleScript, 409 lines): the draw, the release and the arrow simulation.
- game.StarterPlayer.StarterPlayerScripts.Controllers.BowRig (ModuleScript, 230 lines): string and nocked arrow, on any rig and on the first-person bow.
- game.StarterPlayer.StarterPlayerScripts.Controllers.ArrowFlight (ModuleScript, 240 lines): flying and stuck arrows on the client.

SCRIPTS MODIFIED: (lines against src-mirror at 7840285)
- Shared.Config (1238 -> 1271): Combat.Bow rows; on Polish, CueResults.Shoot = {"release"} and no Next on Bow_Release_New; BowHoldsDrawn and BowReleaseSeconds removed.
- Shared.MetaConfig (1528 -> 1530): limiter gaps.
- Shared.Net (125 -> 132): four remotes, Polish only.
- Shared.ViewModelClips (439 -> 425): generated. BowDraw and BowRelease; Bow and BowEase removed.
- Services.CombatService (370 -> 426): Shoot means release on this path; handlers; BowDraw and BowHeld. The old hitscan is intact.
- Services.StanceService (171 -> 195): SetDrawing; no sprint while drawing.
- Services.InventoryService (450 -> 461): Bow_Stave in the hand on Polish; Item_Gun stays the icon.
- Services.MatchEvents (57 -> 57): header comment only.
- Bots.Commands (263 -> 322): BowAim, BowTick, the Shoot command.
- Bots.Brains.MurderMystery (198 -> 207): the shooter brain draws and lets go, and cancels when it loses the target.
- Controllers.Interact (395 -> 570): the input state machine.
- Controllers.ViewModel (632 -> 679): motions, the only FOV writer, the string; motionAfter, bowDrawRate and BowEase's chain removed.
- Controllers.AnimationPlayer (1478 -> 1507): draw clip from the attribute, rest hold.
- Controllers.Stance (450 -> 455): a drawn bow ends a sprint.
- ClientMain (139 -> 145): starts BowRig and ArrowFlight.
- VoxelTest.TrainingHarness (3423 -> 4540) and Controllers.TrainingProbe (1358 -> 1465): C87-C91, C65's shot, C81's bow row.
- Repo: tools/anim/make_viewmodel_clips.py, art/anim/ViewModelClips.luau.

REMOTES:
- Combat_BowDraw (RemoteEvent, client->server, payload: boolean) fired by Controllers.Interact, handled by CombatService.
- Combat_Shoot (RemoteEvent, client->server, payload: Vector3; on this path, the release) fired by Controllers.Interact, handled by CombatService.
- Combat_ArrowShot (RemoteEvent, server->client, payload: id, shooter's character, origin, velocity) fired by BowService, handled by ArrowFlight.
- Combat_ArrowHit (RemoteEvent, server->client, payload: id, position, stuck) fired by BowService, handled by ArrowFlight.
- Combat_ArrowsClear (RemoteEvent, server->client, no payload) fired by BowService, handled by ArrowFlight.

INTERFACE CONTRACT:
- Attributes: BowDrawing (boolean) on the character, set only by BowService, read by Interact, Stance, AnimationPlayer, BowRig.
- Authority: the server owns the draw clock, power, origin, flight, every hit and the cooldown. The client sends a boolean and a direction.
- Block size: Config.BLOCK = 3 studs, what Grid builds with. So 60 blocks/s is 180 studs/s and 20 blocks/s² is 60 studs/s².
- Your rows, as given: MinDrawSeconds .15, FullDrawSeconds 1, ArrowBlocksPerSecond 60, ArrowGravityBlocks 20, DrawSpeedScale .2, FovNarrow .15. Item Cooldown 3 and damage are unchanged.

NUMBERS AND CHOICES YOU DIDN'T GIVE
Rows under Config.Combat.Bow:
- ArrowLifeSeconds 8; ArrowStuckSeconds 10; ArrowStuckMax 16 per client, oldest first; ArrowStuckDepth .35 studs; ArrowWorldScale .7.
- ArrowStuckCheckSeconds .5: a stuck arrow goes if its block is broken.
- ArrowOwnHideStuds 2.5: the shooter's own arrow leaves from inside the camera, so it shows from there.
- MaxPassThrough 8; FovEaseSeconds .1 on the way back; RestHold "HoldItem"; StaveCentre .1 (half a voxel, so the stave sits where it sat in Item_Gun and the grip row still fits).
- StringThickness .05; StringColor 232,226,208; ResendSeconds .25; ConfirmSeconds .35; EchoWaitSeconds 1; BotAimSteps 3; BotHoldMaxSeconds 5.
- Gaps: Combat_BowDraw .1, Combat_Shoot .1.
Clips:
- BowDraw keys in draws, so T 1 is full draw. It comes in by T .2, tremble T 1 to 1.33 with the old amplitude, LoopFrom 1.
- BowRelease .25 s, blend .1, used for a shot and a cancel alike.
- Full-draw P moved to (-1.047,.148,.06). The iron end now stops at the arrow rest, so the bow sits further along the arrow to keep that end at the crosshair: .05,-.08 against your .15 limit.
Behaviour:
- Only a true draw request is rate-limited. false can only end a draw, and a false the limiter ate would strand a draw at 20% speed. True is what bounds the toggling: 30 true/false pairs in one tick started 1 draw.
- Combat_Shoot is limited on this path. Any release ends the draw, whatever comes of the shot.
- Minimum draw on the client runs from the server's yes (the attribute), not the press, so the server never refuses an honest release. Cost: a press shorter than .15 s plus a round trip cancels. The arm shows the draw from the press. If no yes comes in ConfirmSeconds (a countdown, say), the arm goes back to rest while the client keeps asking.
- After any cancel, the next draw takes a new press. Holding through a cooldown is not a cancel.
- Shooter dead or gone mid-flight: the arrow flies on and lands, and on a character it does nothing and is removed. Shoot reports "miss", or nothing at all if the shooter has left. MM's OnShot credits the shooter and kills them for an innocent, so it assumes a living shooter, and it now always gets one.
- A shooter who switches item after letting go keeps the shot.
- Shoot action: "release" on letting go (this is the only cue), then "ok" with the target or "miss" when the arrow ends. Refusals are "nodraw", "early", "aim", "noitem", "state". C14's filter on "ok" still fits. A bot's Shoot command is "done" when the arrow leaves, not when it hits.
- Characters count by owner: any ancestor Model that is a participant. Living, in this match and not the shooter is a hit. Others are passed.
- Stuck means CanCollide; anything else is passed for the rest of the flight.
- Bots stand still to shoot and get no stance slowdown.
- A drawn bow ends a sprint, and it takes a new tap afterwards.
- A refused release leaves the client's own 3 s wait though the server spent none. Only a client out of step reaches that.
- FOV: ViewModel writes it, first person only. Nothing else writes it in a match; ChestCutscene uses it in the hub and Icon3D has its own camera.

HANDLER AUDIT, by hand (blind spot #21)
- Combat_BowDraw: boolean check; limiter on true; then match Playing, alive, Kind Gun, cooldown less slack, character and living humanoid. false only ends an existing draw.
- Combat_Shoot: limiter (this path only), Vector3 check, finite and length, draw exists, same match still Playing and alive, same item, held >= MinDrawSeconds on the server's clock, same character and a head. Origin is the server's head, and only the unit direction is used.
- Move_Stance: now also refuses Sprint while drawing.
- Heartbeat sweep ends a draw on leaving, match over, death, item change or new character. A bot's draw also ends at BotHoldMaxSeconds.
- OnRemoving ends a leaver's draw. Draws and arrows are the only new per-player state, and arrows die by life, void or match state.
- Listeners on Action: AnimationCues (only "release" cues), BotHarness and TrainingHarness logs. New event "Arrow" has harness listeners only.

CHECKS, in one play session, control first. Passes are that session's.
- C87 input, real mouse held by the tool. Control is the old click path: results 0 then 1 during the hold, drawing=false, breaking=true, motion=Mine: FAIL. Real: results 3/3 through a hold with a block under the crosshair, not breaking, motion BowDraw; a shot on release; cooling started 2->2, then the draw at 4.85 s since the shot with the button down all along; a real click shot nothing, spent no cooldown, and the next press drew; switch (real key), menu, death and leaving the match each cancelled, and letting go after each did nothing; a refused release flew 1 arrow locally and it was gone in 1.3 s: PASS.
- C88 authority, real remotes. Control MinDraw 0 and huge slack: "instant shot an arrow; a draw during the cooldown went through": FAIL. Real: no-draw, instant, NaN, huge and zero aim, bad types, cooldown, wrong item and changed item all refused with no arrow. Power from the server's clock: .202 at .27 s, .451 at .53 s, 1.000 at 1.02 s. Spam started 1: PASS.
- C89 flight. Control 1, speed x1.5 and no gravity, plus RespectCanCollide: speed 121.6 against 81.1, gravity 0, dummy and limb missed: FAIL. Control 2, shooter not excluded: "the arrow straight up was not clean": FAIL. Real: half held .53, 81.0 studs/s, g 60.0, range 151, 0.0 off the equation; full held 1.07, 179.9, g 60.0, range 522, 0.0 off; floor stops it; dummy 100, weak arrow 100, right leg (CanCollide false) hit; straight up comes down through the shooter to the floor with no harm; pointing .9998 over 247 frames; DPS meter 300 over 3 hits: PASS.
- C89b Murder Mystery. Control NoShooterCheck and KeepAtEnd: dead shooter dealt 1000, victim dead, arrow left on the server: FAIL. Real: murderer killed and match Ended; innocent shot and shooter dead; dead shooter "noshooter", damage 0, victim alive; arrow in the air at match end 1 then 0, client parts 0: PASS.
- C90 restore. Control, FOV not put back: "released field of view 69.87": FAIL. Real: FOV 70 to 61.29 at t .91, walk 15 to 3, string straight -1.000 at rest and .123 drawn. FOV, walk, string and arrow parts are back after release, tap, switch, menu, death and match end: PASS.
- C91 bots, at 30 studs, limit 10 arrows. Control, no aim steps and no spread: hit only when the target was at 0.0 studs/s: FAIL. Real, spread 4: standing hit in 1; walking hit in 4 going 14.0 at the release: PASS.
- By hand, client side: ArrowStuckMax 1 held 1 stuck arrow after 2 shots; destroying the block under a stuck arrow removed it within .7 s.

REGRESSION, same session
- C65 PASS (37 items, shoot=1). C81 control FAIL then PASS: bow limbs 19.8, flat 55.7, fist -.57, full head .05,-.08.
- C83 control FAIL (free 0/15) then PASS (free 15/15). C85 control FAIL then PASS. C86 control FAIL then PASS.
- C56, C60, C62, C41, C42, C50, C51 PASS.
- One Murder Mystery match, 5 bots on their own brains, detective @2, ran to its end: mode cleared, 0 arrows, 0 draws, 0 client parts. I didn't record who won.
- Polish-off boot: no new remotes, Item_Gun in hand, a real click fired on press with a tracer, target hp 100 to 0.
- Voxel3D-off boot: no new remotes, clean. Polish needs Voxel3D in Theme, so this is the old bow too. It was boot-only: no shot fired.
- Console: only C51's planned lines and the tool's camera-reset line in that session; other sessions clean.
- Wallet and looks, at the start and end of the main session and at the end of the C91 session (not read on the two off boots): HubGold 37604, Gems 2680, Xp 745, Knight, LV 3, all 10 Cos_ the same. Gems were 2260 in my earlier notes and 2680 at this session's start, before any of this ran.

RETRIES AND HOW THE SESSIONS FELL
- C91 ran in a later play session than the rest, after harness-only changes. Its first walking lane was walled, so misses were not aim; the lane search then placed a bot inside a wall; and a hit on a stopped target proved nothing, so a walking hit now needs 8+ studs/s at release. Game scripts were unchanged between those sessions; only TrainingHarness differs.
- C89's weak arrow first failed because the aim was taken on a dummy still landing from its respawn: harness fix.
- C90 caught a real bug on its first run: BowRig kept rigs of destroyed characters, because a replicated destroy leaves Parent set on this client's copy. Fixed in code with IsDescendantOf(workspace), then everything re-run.
- C87's tap needed mouseButtonClick: down, 30 ms, up through the tool actually holds about .35 s, and it shot.
- C62 and C85 first read "no evidence" because of my own chunk: C62Cutscene not yet sent, and SwingClient's evidence sent under the wrong id. Re-sent, not re-driven.
- The Polish-off shot needed a second click: the first fired its tracer but missed, because the camera script had overwritten my aim. I moved the target onto the camera's ray.
- C81's control rows were put back through the probe by hand, from Config's values, before the real run.
- Studio stopped rendering partway (viewport 1,1; RenderStepped 0) because the display had slept on its 15-minute idle timeout. I sent one zero-pixel mouse move and ran a process holding the display awake (SetThreadExecutionState). It is stopped now and no setting changed. Long Studio tests need the same.
- Before that I tried reading the tree over localhost from an Edit chunk: HTTP is off, I left it off, and that server is stopped.
- A RobloxPlayerBeta process with no visible window has run since 14:10. I didn't touch it.

STILLS: reports/v1/captures-polish-bow/, judged by eye. 01-04 and 07 are real mouse holds. 05 and 06 used the real remotes from a chunk, for a slow arrow I could catch. 08 is the C91 drive.
- 01-rest, 02-draw-33, 03-draw-66 (nearer 60), 04-draw-100, 05-arrow-in-flight, 06-arrow-stuck, 07-third-person-draw, 08-bot-draw.
- At full draw the rig's arrow reads as (0,.03,-1) in the root's frame, so it points along the look. 08 looks sideways because the camera is in front of the bot.

BYTES AND DJB2, Studio = tree on all 22 touched scripts; 98 scripts in each, the other 76 not written this round
- Theme 39222 100712487 (restored, unchanged)
- Config 46788 3236474782
- MetaConfig 44503 3104509808
- Net 4382 2035960314
- BowFlight 1383 2590976851
- ViewModelClips 12302 3268369792
- BowService 12457 4080644652
- CombatService 13585 689920921
- StanceService 5819 2980553960
- InventoryService 14759 1321116798
- MatchEvents 1452 4135199382
- Commands 9603 3419791942
- Brains.MurderMystery 6123 277734396
- ClientMain 4823 662737256
- Interact 18403 24113531
- ViewModel 22181 3292014695
- AnimationPlayer 48260 2068256094
- Stance 14544 3888436363
- BowRig 7408 3201024266
- ArrowFlight 6867 3134508735
- TrainingProbe 47387 1305755020
- TrainingHarness 149769 1125317585
- Tree combined 98 3251349911 by tools/combo.mjs.
Gates on the tree: StyLua clean, Selene clean, mirror-gate PASS with 0 findings.

INSTANCES CREATED:
- game.ReplicatedStorage.Assets.Models.Bow_Stave (MeshPart): the bow in the hand.
- game.ReplicatedStorage.Assets.Models.Bow_Arrow (MeshPart): flying and nocked arrow.

ASSETS USED:
- rbxassetid://135847075666008: Bow_Stave mesh.
- rbxassetid://103727131396857: Bow_Arrow mesh.
- rbxassetid://109967565793613: the existing palette texture on both.

SCHEMA MODULE: N/A

FIXES APPLIED: N/A

VERIFICATION:
- [x] Every script read back by hash after writing; --!strict on line 1 of the four new ones
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt untouched
- [x] Every new handler: limiter, type, range, existence, state (E5, R3), with the one stated exception for false
- [x] No DataStore writes added (E4); SCHEMA_VERSION N/A
- [x] No magic numbers outside Balance rows, here Config.Combat.Bow; no loadstring (E3); no permission flag false (E2)
- [x] Instances proved by reading them back in Studio
- [x] get_console_output clean, apart from C51's planned lines and the tool's camera-reset line
- [x] Ends in Edit, no bridges, no ArrowFlights folder, Theme restored

ISSUES:
- None open. What is unproven:
  - Reduced motion (FOV skipped, no tremble): read in code, not run, since the setting can't be set from a chunk.
  - A second real player's client: other-rig string, draw clip and echo arrow were seen only on bots. A player's attribute takes the same path.
  - Real network delay: Studio's round trip is about .04 s. At a higher ping the shortest shot gets longer, and the own arrow and server arrow differ more until the hit.
  - Losing window focus mid-hold: if the mouse-up is never seen, the bow stays drawn until the next click. Read in code.
  - Phones: M1 only, so no draw on touch, in line with phone controls staying out of this round.
  - BotHoldMaxSeconds never fired. Life and void ends were seen only under the C89 control.
  - C14 wasn't run; not on the list, and its filter was read and still fits.
  - The third-person draw and rest were judged by eye only, from the existing clips, with AnimationData unchanged. Aiden's hands should judge the feel, including .15 plus round trip as the shortest shot.

WAITING ON AIDEN:
- None

TOTAL: 4 scripts created, 17 modified, 920 lines created, 1673 net lines added to modified scripts
READY FOR REVIEW
