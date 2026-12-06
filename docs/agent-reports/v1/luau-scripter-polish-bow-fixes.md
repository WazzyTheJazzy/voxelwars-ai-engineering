=== SCRIPTER REPORT ===
Cycle: VoxelWars one-shot, polish round, Minecraft bow review fixes
Studio: f2b7f7d3-892c-40f6-8a9b-95b3c389e97f (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-polish-bow-fixes.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md
Mode: B targeted fixes
Task: the four review fixes and the red cross. Studio in Edit, nothing saved, committed or mirrored.

RESULT: all four fixes are in. #1 is proven against a real stale yes under Studio's replication lag. The red cross is an arrow stuck in the wall, so it needs no fix. Everything below passed in one play session, apart from the two off boots.

RED CROSS: it is the stuck arrow, as the reviewer read it. No fix.
- Same spot, first person, Training, fresh arena, full draw both times. Field of view 59.5. Stills are in reports/v1/captures-polish-bow/.
- 09-cross-before-any-shot.jpg: ArrowFlight.Debug().stuck = 0. No plus under the crosshair.
- 10-cross-after-one-shot.jpg: stuck = 1 after one full-power shot at the wall. The plus is there. WorldToViewportPoint puts the stuck arrow's centre at 826,448 against the crosshair at 825.5,438.5, 16.9 studs out, which is the plus's place.
- LocalTransparencyModifier read 1 on HeldItem, BowStringTop, BowStringBottom and NockedArrow during both draws, so I added no per-frame copy.

SCRIPTS MODIFIED: (lines against the 20:58:24Z mirror)
- game.StarterPlayer.StarterPlayerScripts.Controllers.Interact (ModuleScript, 570 -> 600 lines): #1, #2, #4, and a control hook for each. [surgical]
- game.ServerScriptService.Server.Bots.Commands (ModuleScript, 322 -> 322 lines): #4. [surgical]
- game.StarterPlayer.StarterPlayerScripts.Controllers.BowRig (ModuleScript, 229 -> 231 lines): #3. [surgical]
- game.StarterPlayer.StarterPlayerScripts.Controllers.TrainingProbe (ModuleScript, 1465 -> 1477 lines): probe commands for the new rows. [surgical]
- game.ServerStorage.VoxelTest.TrainingHarness (ModuleScript, 4540 -> 4613 lines): C92, C93. [surgical]

FIXES APPLIED:
- #1 [HIGH] Interact.stepDraw: the confirmed branch now tells the server. `tell` was then true at every call, so the parameter is gone. `_OldSilentEnd` (Studio only) restores the old silence as the control. VERIFIED: C92 below.
- #2 [MEDIUM] Interact: WindowFocusReleased now ends the draw and clears the button. One addition you didn't ask for: it also clears a press still waiting out the cooldown with the bow in hand, or that press would draw with nobody holding the button. VERIFIED: handler only, C93 below; the engine's signal is unproven.
- #3 [LOW] BowRig: each string part and the nocked arrow start at the stave's LocalTransparencyModifier. VERIFIED: read back as above; the one-frame flash itself was not observed either way.
- #4 [LOW] Interact and Commands: BowFlight is required only on BOW_PATH. VERIFIED: a temporary line in BowFlight set an attribute on load. Polish on, as the control: true on server and client. Polish off and Voxel3D off: nil on both. The line is removed and BowFlight's hash is back to the one below.

NEW CHECKS, control first
- C92, a stale yes. Method: NetworkSettings.IncomingReplicationLag could be set, so I used it at .5, with real mouse input (click, then press and hold). This is Studio's simulated lag, not a real network. I chose .5 over .1 because the tool's steps are too slow for a .2 s round trip. Restored to 0.
  - Control, old silent end: BowDrawing went true, nil, true, the reviewer's trace. Server draws 1, walk 15 to 3, attribute still set, new press could not draw: FAIL. So the bug was real as traced.
  - Real: BowDrawing went true, nil, true, nil. Server draws 0, walk 15, attribute clear, new press drew, no stray shot: PASS.
  - Cost of the fix: that held press is cancelled, so it takes one more press.
- C93, focus lost. A chunk can't fire the engine's signal, so a Studio-only hook runs the same function the signal is connected to.
  - Control, no focus event: draw and button stayed on, the mouse-up shot (shots 3 to 4): FAIL.
  - Real: drawing false, button false, server draws 0, mouse-up shot nothing: PASS.
- Whether the engine delivers InputEnded on focus loss: not found out. The tool's mouse is not the OS button and can't alt-tab, and computer use on Studio is out.

REGRESSION, same play session, control first
- C87 control FAIL (results 8 then 9, breaking), then PASS. C90 control FAIL (FOV 69.87), then PASS: FOV 70 to 61.29, walk 15 to 3.
- C88 control FAIL, then PASS: power .202 at .27 s, .450 at .53 s, 1.000 at 1.02 s; spam started 1.
- C89 control 1 FAIL (speed x1.5, no gravity, RespectCanCollide), control 2 FAIL (shooter not excluded), then PASS: half 81.1 studs/s, g 60.0, range 152; full 180.2, g 60.3, range 522; 0.0 off the equation both; dummy, weak arrow and limb hit; pointing .9998 over 246 frames.
- C89b control FAIL (free kill, arrow left), then PASS. C91 control FAIL (its only hit came at 0.0 studs/s), then PASS: standing in 2, walking in 2 at 14.0, limit 10.
- C65 PASS (37 items). C81 control FAIL, then PASS: full head .05,-.08. C83 control FAIL, then PASS (free 15/15).
- Polish-off boot: no new remotes, Item_Gun in hand, BowFlight not loaded on server or client, a real click fired on press with 1 tracer, target hp 100 to 0, console clean.
- Voxel3D-off boot: no new remotes, BowFlight not loaded, console clean. Boot only, no shot fired.
- Wallet and looks, start and end of the main session (not read on the off boots): HubGold 37604, Gems 2680, Xp 745, Knight, LV 3, all 10 Cos_ the same.
- Console, main session: the 2D-reveal line C83 forces and the tool's camera-reset lines, nothing else.

RETRIES
- C83's first real pass failed, "after not locked". LockerPanel stayed open because the close click after the real E didn't land. That click came in the same tool step as its move; with .2 s between them the panel closed, and the re-driven pass is the PASS above. I take it as the tool's timing, not proven; no code changed.
- Polish-off: my first try teleported the player beside a bot, and they ended up back in the hub with Mode nil. I restarted the match and moved the bot onto the camera's ray instead.
- The display had slept again (viewport 1,1). One zero-pixel mouse move and a display-awake process, as last time. The process is stopped and no setting changed.

BYTES AND DJB2, Studio = tree
- Interact 19579 103245292
- Commands 9634 3955297926
- BowRig 7546 1843625490
- TrainingProbe 47594 2471367268
- TrainingHarness 152172 1049219203
- Theme 39222 100712487 (edited for the off boots, restored)
- BowFlight 1383 2590976851 (edited for the load check, restored)
- Combined, tree: 98 scripts, 1189413334 by tools/combo.mjs. Studio has 98 scripts; the 7 above were compared one by one, and the other 91 were not written this round.
Gates on the tree: StyLua clean, Selene clean, mirror-gate PASS.

REMOTES:
- None added or changed.

INTERFACE CONTRACT: N/A

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: N/A

VERIFICATION:
- [x] Every script read back by hash after writing; line counts as above; --!strict unchanged
- [x] Remote cross-reference unchanged (R1)
- [x] Purchase-finished handlers untouched (R2); ProcessReceipt untouched
- [x] Handlers unchanged since the last report (E5, R3)
- [x] No DataStore writes added (E4); SCHEMA_VERSION N/A
- [x] No new tunables; no loadstring (E3); no permission flag false (E2)
- [x] Ends in Edit, Theme restored, no bridges, replication lag 0
- [x] get_console_output clean, apart from the lines listed above

ISSUES:
- None open. What is unproven:
  - The engine's WindowFocusReleased and its InputEnded behaviour on focus loss. The connection is read in code only.
  - #1 on a real network. C92 is Studio's simulated lag on one machine.
  - The one-frame flash #3 guards against.
  - Still open from my last report: reduced motion, a second real player's client, phones, BotHoldMaxSeconds, C14.

WAITING ON AIDEN:
- None

TOTAL: 0 scripts created, 5 modified, 7 touched, 117 net lines added to the 5 modified
READY FOR REVIEW
