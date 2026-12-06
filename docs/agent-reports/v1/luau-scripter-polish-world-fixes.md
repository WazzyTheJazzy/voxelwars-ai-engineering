=== SCRIPTER REPORT ===
Cycle: VoxelWars polish round, slice 5 (world), step 6: the review's nine fixes, then the checks rerun in play on the real MapV2
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-polish-world-fixes.md
Architecture: C:/Users/aiden/.claude/plans/start-the-world-cryptic-firefly.md (step 4 and 6); reports/v1/luau-reviewer-polish-world.md (issues #1-#9 and their replacement code)
Mode: B targeted fixes
Task: Apply review issues #1-#9 in the reviewer's order (#1 first, #6 before #9), fix the contract's WorldKit facing line, then rerun C110, C114-C119, C43 and the regression (C34, C65, C94, C100, C111, C112, the Training entry) in play on the real MapV2. Run C83 once. Base 7129d1c6. Nothing committed, mirrored or File > Saved; no computer use.

## READ THIS FIRST

1. **Fix #1 took the real route.** A spot exists on the real plaza: the camera at **(-15, 205.05, 37)**, looking toward (-15, 205.05, 20), has all six braziers within AmbFire's RollMax of 36 (the farthest at 33.3) and the portal face within AmbPortal's 75 (at 26.1). That puts **7 loop sources in reach against PlacedLoops 6**. Result: reach 7, sounding 6 (AmbFire 5, AmbPortal 1), fails []. The control is the world-builder's spot (0, 205.05, 24.6). It fails for the right reason: "5 loop sources in reach, the cap needs more than 6". No Studio-only fixture was needed. The reviewer's guard is in: a Cap mark fails when PlacedLoops or fewer sources are in reach. The spot lives in the test chunk, not in AudioProbe, so whoever reruns fireCap must hold the camera there.
2. **C112 failed on its first run and passed on its second.** The first run grew by one Sound: AudioWorld made a loop slot's per-row Sound the first time that slot took a new row. That cache is lazy and capped at 6 slots x 3 rows = 18 (it reads 11 now). It also grew in AudioMix's weak-keyed gap sources: 6 rose to 8, then fell to 2 once collected. A second run from that state, with another 10 matches, was clean: instances 68419 -> 68419, sounds 125 -> 125, loopSounds 11 -> 11. My own counters did not move in either run: 18 emitters, 14 glows, 2 banners, 17 enabled. AudioWorld and AudioMix are slice 4 code, unchanged here.
3. **C83 is unproven again.** I ran it once, as told: "none not locked: far 694; after not locked: far 507". The menus pass (free 15/15), MouseBehavior reads LockCenter, and the real E opened LockerPanel. It is the same background-Studio cursor effect as step 4.
4. **Everything else passes.** Theme was toggled for the two off-boots and is restored (42331 bytes, djb2 4249479984). Studio equals the scratch tree: **117 scripts, combined 3603941316**. The gate is clean: 117 scripts, 0 findings, Selene 0/0, StyLua 0 dirty. The wallet and level match the baseline. Studio is in Edit, my DevPlayLock and the WorldBaseline attribute are removed, and HttpEnabled is false.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED: (bytes, lines, djb2: before (19e15dfb / 7129d1c6) -> after; all [surgical], exact-unique find and replace through execute_luau, each read back by bytes and djb2)
- ReplicatedStorage.Shared.MetaConfig (ModuleScript): 52730 B, 1751 lines, 3711024731 -> 53008 B, 1754 lines, 3136744834. Changes:
  - #6: `"BackpackItem"` added to Dress.RefuseClasses, plus `RefuseUnanchored = true`.
  - #4: the ServerWaitSeconds comment now says it is the "came late" warning threshold and the wait goes on.
  - #7: `FromClockTime = (Meta.Hub.LightPresets :: any).AutumnDusk.ClockTime`, with its comment on its own line.
- ServerScriptService.Server.Main (Script): 6734 B, 187 lines, 3235533516 -> 6988 B, 193 lines, 20569941. #5: `require(HubDress).Run()` sits inside a pcall. A throw warns "[Main] HubDress failed; the hub binds as it is:" and LobbyService.Init still runs.
- ServerScriptService.Server.Services.HubDress (ModuleScript): 9245 B, 294 lines, 3024584726 -> 10123 B, 318 lines, 369117844. #6, the reviewer's four blocks:
  - holders are found by IsA, so a DragDetector counts;
  - an unanchored part is refused ("<path> is not anchored");
  - a Tool is refused through the BackpackItem class;
  - an empty `MapV2.<Zone>` is refused in Run ("empty source"), and that zone is left as it was.
- ServerStorage.VoxelTest.MetaHarness (ModuleScript): 128465 B, 4085 lines, 3144938661 -> 128344 B, 4079 lines, 84910642. #2: back to the old C43 (d) rule with the reviewer's comment. The HubDress require is removed. The WorldHarness load under Polish is kept.
- ServerStorage.VoxelTest.WorldHarness (ModuleScript): 13118 B, 429 lines, 2890254397 -> 15490 B, 499 lines, 418843849.
  - #6: C119 gains the two refusal cases, `unanchored` and `tool`.
  - #9: the backstops fixture runs before `holder:Destroy()`, and `backstops` is in `evidence.C119Server`.
- StarterPlayer.StarterPlayerScripts.Controllers.AudioProbe (ModuleScript): 52475 B, 1618 lines, 61140401 -> 54186 B, 1667 lines, 1420211510.
  - #1: `loopSourcesInReach()` counts every AudioFire-tagged source and the portal face inside its row's RollMax, the way AudioWorld finds them. A Cap mark fails at PlacedLoops or fewer, and `reach` is in every C110Playing mark.
  - #8: `EDGE_SLACK_PX = 0.5`, and BoardScreen's in-window test is `y >= top - EDGE_SLACK_PX and y + button.AbsoluteSize.Y <= bottom + EDGE_SLACK_PX`.
- StarterPlayer.StarterPlayerScripts.Controllers.HubLighting (ModuleScript): 14021 B, 471 lines, 2899195660 -> 14549 B, 481 lines, 2903003939. #4: it waits with no deadline (ChildAdded) for exactly the VW_* instances the server preset's PostFx names, and leaves the server's lighting untouched until then. Past ServerWaitSeconds it warns "the server's lighting came late". The snapshot is taken after the wait, so it is never stale.
- StarterPlayer.StarterPlayerScripts.Controllers.HubWorldFx (ModuleScript): 14500 B, 488 lines, 3198116768 -> 14826 B, 491 lines, 1243094068. #3: `setOn(source, false, clear)` with `clear = Mode ~= nil`. A match or Training clears the live particles; the cutscene only stops emitting.
- Unchanged and verified: Theme (42331, 4249479984), WorldProbe (16293, 3357889187), MapPrint (4090, 1346025322), ClientMain (5198, 2662322079), and LobbyService, HubFx and AudioWorld.
- Not code: `T-Interactive/games/voxelwars/ui/CONTRACT-polish.md`, "Slice 5: world", four lines:
  - WorldKit: "At an identity pivot every piece faces +Z: a word's readable face and a building's front point +Z (world-builder's finding; the manifest's own frame is the designer's to correct)." This replaces "front -Z".
  - The refusal list adds "(a DragDetector is one)", "or Tool, and no part that is not anchored".
  - "A missing or empty `MapV2.<Zone>`".
  - Holders: "(by IsA, so a DragDetector too)".
  - `art/world/manifest.json` and `tools/world/make_world_kit.py` are not touched; git status shows only the contract file modified.

REMOTES:
- None. No remote was added or changed. The TestEvidence and TestCall bridges are created by my Server chunk inside each play session and disappear with it; they are not in the place (Edit read-back: both nil).

INTERFACE CONTRACT: (mode B)
- N/A. The contract's own text changed as listed above. The keep rules, attributes and Config keys are unchanged, apart from the two new Dress keys:
  - `Meta.Hub.World.Dress.RefuseUnanchored = true`
  - `Meta.Hub.World.Dress.RefuseClasses` gains `"BackpackItem"`

INSTANCES CREATED:
- None persistent. During the run only:
  - workspace attribute DevPlayLock = "slice5-world-scripter-fixes"
  - ServerStorage.VoxelTest attribute WorldBaseline (MapPrint's Edit reading)
  - the two play-session bridges
- All are removed: read back in Edit as nil.

ASSETS USED:
- None

SCHEMA MODULE: N/A (no player-data change; schema-guard reads version 3, unchanged)

FIXES APPLIED:
- #1 [MEDIUM] Controllers.AudioProbe: reach guard on Cap marks, through `loopSourcesInReach()`. Real route taken (READ THIS FIRST 1). VERIFIED:
  - Studio text present: `local function loopSourcesInReach(): number` and " loop sources in reach, the cap needs more than ".
  - In play, fireCap real: reach 7, sounding 6, have {AmbFire 5, AmbPortal 1}, fails [].
  - The control at (0, 205.05, 24.6): reach 5, failing on the reach guard, the cap and the AmbFire row.
  - The control was read under the same label just before the real mark replaced it, so only the real one reaches C110Client.
- #2 [LOW] VoxelTest.MetaHarness: old C43 (d) rule; HubDress require removed. VERIFIED:
  - `require(Services:WaitForChild("HubDress"))` and `HubDress.Dressed("Plaza")` are absent from Studio's source.
  - C43 PASS with Polish on and the real MapV2 (lampShadows 0, others 45).
  - C43 PASS in both off-boots (lampShadows 4, others 32).
- #3 [LOW] Controllers.HubWorldFx: clear only when a Mode is set. VERIFIED:
  - `local clear = player:GetAttribute(MODE_ATTRIBUTE) ~= nil` is present.
  - The cutscene mark reads fx off with 0 emitters enabled, and afterCutscene is clean.
  - The match and Training marks read fx off.
  - The engine exposes no live-particle count, so "the live ones finish" is proven by reading the code, not by measurement.
- #4 [LOW] Controllers.HubLighting + MetaConfig comment: no-deadline wait for the server's VW_* instances, late warning. VERIFIED:
  - `parent.ChildAdded:Wait()` is present; the old `local deadline = os.clock() + LIGHT.ServerWaitSeconds` is absent.
  - The new ServerWaitSeconds comment is present.
  - hubStart light mark: 49 properties exact, glows 14/14.
  - The late path is not exercised: the server's instances were already there each boot.
- #5 [LOW] Server.Main: pcall around HubDress. VERIFIED:
  - The pcall block is present verbatim.
  - HubDress ran in the Polish-on boot (C115's report below), and LobbyService bound the hub (C94 and C100 pass).
  - The throw path is not exercised; it needs a broken HubDress.
- #6 [LOW] HubDress + MetaConfig + WorldHarness: DragDetector by IsA, unanchored and Tool refusals, empty source. VERIFIED:
  - `if DRESS.RefuseUnanchored then`, `"empty source"`, `"BackpackItem"` and `RefuseUnanchored = true` are present.
  - C119 PASS with the new refusals "unanchored: ... is not anchored" and "tool: ... is a BackpackItem".
  - Before play the real MapV2 read 0 unanchored parts, 0 Tools and 0 ClickDetectors or DragDetectors, so the real zones are accepted.
  - The empty-source path lives in Run only and is not exercised; MapV2's zones are not empty, and I may not empty them.
- #7 [LOW] MetaConfig: fireflies' FromClockTime derived from AutumnDusk. VERIFIED:
  - The new expression is present; `FromClockTime = 17,` is absent.
  - hubStart fx shows all 18 of my emitters enabled, Fireflies included, so the row is live at the derived 17.0.
- #8 [LOW] Controllers.AudioProbe: BoardScreen edge slack. VERIFIED:
  - `local EDGE_SLACK_PX = 0.5` and the new test are present; the old test is absent.
  - C111 BoardScreen lists all 222 buttons with Row_Victory's Play_0 included. 222 of 222 pressed by real clicks over 21 screens; C111Client fails [], C111 PASS.
- #9 [LOW] VoxelTest.WorldHarness: backstops fixture, `backstops` in the evidence. VERIFIED:
  - `local backstops: { [string]: string } = {}` and `backstops = backstops,` are present.
  - C119 evidence: backstops none = "", and each of Keep, Attributes, Classes and Holders loses only its own fixture part.

THE RERUN (play, Polish on, real MapV2: Plaza 7 children and LockerBooth 8 in ServerStorage.MapV2, untouched before and after)
- Baseline:
  - profile 2155 bytes;
  - wallet HubGold 37456, Gems 2380, Xp 778, class Builder.
  - At the end, aProfileSame is true (2155) and tState shows the same wallet: **matches**.
- C115 PASS:
  - Plaza: 133 removed, 7 moved in, kept Floors 1 and Tags 1.
  - LockerBooth: 94 removed, 8 moved in, kept Floors 1 and Tags 3.
  - 13 undressed zones are part for part identical.
  - TrainingYard (120 -> 135) and LeaderboardRow (125 -> 141) differ by their own runtime builds.
- C116 PASS: 13 client light marks clean, the same count as step 4, and C116Server compared 39 values clean. The marks come from the session's hub start, low-end, queue, match, cutscene, Training, return and respawn readings; the count is unique labels.
- C117 PASS: 20 fx marks clean. The off marks are match, training and cutscene, all 0 enabled. The lowEnd mark reads glows 6/14, expected 78.6 and 0 banners moving.
- Other marks:
  - wobble: 1.5 peaks a second, at most 7.6% of base.
  - Leaves are off in the match and on in the hub and after Training.
- C118 PASS:

  | Phase | Heartbeat | Light | Fx | Frames |
  |---|---|---|---|---|
  | on | 0.365 ms | 0.0106 ms | 0.0350 ms | 302 |
  | paused | 0.249 ms | 0 | 0 | 302 (fx 0, glows 0, light off) |
  | on again | 0.381 ms | 0.0108 ms | 0.0380 ms | 301 (fx 18, glows 14, AutumnDusk) |

  What background Studio cannot measure: FrameTime read 66.7 ms in every phase. Studio was throttled to 15 frames a second in the background, so these are Lua script times only. The particles' simulation and draw cost, the Glow lights' and shadows' render cost, GPU time and the true frame time on a phone are **unmeasured**.
- C119 PASS (above).
- C43 PASS (above).
- C110 PASS (C110Client clean). Marks:

  | Mark | Result |
  |---|---|
  | fire | reach 1 |
  | portal | reach 5 |
  | brazier | camera (-37, 206, 46.5), reach 4 |
  | fxFire | 3 loops for 6 fires |
  | fireCap | real and control as in #1 |
  | farControl | control fails |
  | far | 0 sounding |
  | Clink | 7/7 |
  | clinkOffScreen | KeeperClink 7 |
  | generatorsNone | 0 |
  | rowOn | control fails "AmbGenerator sounds 2" |
  | training | redone inside Training, clean |
  | pickup | redone inside Training, clean |

- C114 PASS, two boots:
  - **Polish off** (Theme `POLISH_ENABLED = false`, TEMP):
    - Server reads Polish false, Hub.World nil, AutumnDusk nil, HubDress not loaded.
    - Plaza 135 parts and LockerBooth 98 parts, both hash-identical to the Edit baseline; 16/17 zones identical.
    - The one difference is LeaderboardRow's runtime statues (125 -> 133). The contract lost only two LeaderboardRow StatueSlot lines, which gained the runtime StatueChanged attribute. 0 changes outside LeaderboardRow.
    - MapV2 untouched; 0 of my emitters; 0 AudioFire tags.
    - C43 PASS on the old rule; C34 PASS (2019 parts).
    - Client: lighting equals GoldenHour (0 fails), clock 16.2, latitude 35, the default sky. 0 emitters, 0 AudioFire, no WorldProbe.Run, no AudioProbe.Run, 0 kit lights, no HubWorldFx folder.
    - A BedWars match starts and stops; the console is clean.
  - **Voxel3D off** (Polish restored, `VOXEL3D_ENABLED = false`, TEMP):
    - Edit map 17/17 identical before the boot.
    - In play, Polish and Voxel3D are both false; Plaza and LockerBooth are hash-identical; MapV2 untouched.
    - A match runs. C43 PASS; C34 PASS (2027 parts; LeaderboardRow's statues had built more by then).
    - Client: clock 16.2, latitude 35, 0 emitters, 0 AudioFire, no WorldProbe.Run. The console is clean.
  - Theme restored: 42331, 4249479984, no TEMP text left.
- Regression:
  - C34 PASS: 2018 map parts.
  - C65 PASS: 37 items.
  - C94 PASS: 22 hub-click rows; C94Menus clean.
  - C100 PASS.
  - C111 PASS: 222/222.
  - C112 PASS on the second run (READ THIS FIRST 2; the first run is ISSUES #3).
  - Training entry PASS on the second press (ISSUES #2).
  - Leaving Training: backFromTraining light clean, glows 14/14, fx expected 181.2, 2 banners moving.
  - Death and respawn: respawned in 3.7 s; the respawn and respawn2 light and fx marks are clean.
- C83 FAIL / unproven: "free=15/15 none=694 after=507 behavior=LockCenter moments=[NiceButton,WearButton] openBeforeReveal=[2d:none,3d:none] openAfter3d=none failed=[none not locked: far 694; after not locked: far 507]".
- Console: only "[ChestCutscene] Assets.Models.Chest_Wood is missing, using the 2D reveal" (pre-existing) and the Assistant's note that it reset my scripted camera holds.

VERIFICATION:
- [x] Every script read back after writing; bytes and djb2 match the scratch tree, line counts as above; `--!strict` on line 1 of all eight (read in Studio)
- [x] Remote cross-reference: no remote added or changed (R1 0 findings)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: unchanged by this step (remote-audit 0 findings)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): no handler touched
- [x] Every DataStore write has a literal pcall( (E4): none touched; SCHEMA_VERSION = 3, unchanged
- [x] No magic numbers outside Config/Theme (EDGE_SLACK_PX is a named constant in a Studio-only probe, as the reviewer wrote it); no loadstring (E3); no permission flag false (E2)
- [x] Instances proved: MapV2 Plaza 7 and LockerBooth 8, WorldKit 30 children, before and after; DevPlayLock, WorldBaseline and bridges nil in Edit
- [x] get_console_output clean (2 known lines, listed above)
- [x] Gate: `foreman.mjs mirror-gate` on the fixed tree: MIRROR GATE PASSED, 117 scripts. Every gate reports 0 findings: remote-audit, exploit-lint, content-lint, schema-guard, Selene (0 errors, 0 warnings) and StyLua (0 dirty)
- [x] Studio equals the scratch tree: 117 scripts, combined 3603941316 (Studio chunk and the tree tool agree)
- [ ] C83
  Studio in the background does not re-centre the cursor under LockCenter; see ISSUES #1
- [ ] #4's late path, #5's throw path and #6's empty-source path
  Each lives only in an unusual boot (late server instances, a throwing HubDress, an empty MapV2 zone). Proving them needs a broken build or a MapV2 change, which I may not make. They are read back, not run.

ISSUES:
#1 [MEDIUM]: C83 cannot pass with Studio in the background (carried from step 4)
Location: TrainingHarness C83, the "none" and "after" rows
Expected: far 0 after a menu closes and after the reveal.   Actual: far 694 and 507, MouseBehavior LockCenter.
Impact: no slice 5 code touches the mouse or the camera; the check is unproven, not failed by the change.
Fix: Game Master — rerun C83 once with Studio in front.

#2 [LOW]: The first Training entry of session A was not accepted
Location: TrainingProbe Enter (Training entry, unchanged code)
Expected: entered on the first press.   Actual: "entered: false" with no server accept. After `T:Invoke("Open", false)` (which closes any open panel) the next Enter entered at once.
Impact: unknown. My guess is the harness's own state, a panel left open by the preceding mark, but I did not prove it and did not chase it. Training's entry code is unchanged by slice 5.
Fix: Game Master — watch the first Training entry in the next play-test; if it repeats with no panel open, luau-scripter looks at the entry path.

#3 [LOW]: C112 needs a warm cache to read clean
Location: StarterPlayerScripts.Controllers.AudioWorld (loop slots' per-row Sounds) and AudioMix (weak-keyed gaps), both unchanged
Expected: no growth over 10 matches.   Actual: the first run grew by one loop Sound, which stays within the 18-Sound cap, and by two uncollected gap sources. The second run was flat.
Impact: none for players (bounded); a cold C112 run can false-fail.
Fix: luau-reviewer — judge whether C112 should warm every loop slot's rows first, or allow growth up to PlacedLoops x rows.

WAITING ON AIDEN:
- None new. The dusk look, the sun's place (latitude 65, 17:00) and which old Plaza and Locker pieces stay are his at Gate B, as in step 4.

TOTAL: 117 scripts in the place; 0 created, 8 modified (+6,226 bytes, +159 lines), plus four lines of CONTRACT-polish.md
READY FOR REVIEW
