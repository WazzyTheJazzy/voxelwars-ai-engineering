=== TEST REPORT ===
Cycle: voxelwars polish round, Slice 6 play-through (computer-player)
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704); id unchanged
Report path: T-Interactive/games/voxelwars/reports/v1/computer-player-s67-arenas.md (not written; this final message is the report)
Architecture: T-Interactive/games/voxelwars/architecture-arenas.md lines 777-838
Task: play all 6 modes and Training with decor and bots; prove ArenaMarks = 9 and C124
Walkthrough: win signal `ServerStorage.VoxelTest` ArenaMarks = 9, plus "C124" in ChecksPassed

Level completed: yes (server-side proof only; every frame-dependent step was NOT RUN, see Issues)

GOAL VERIFICATION:
- Win signal: `ServerStorage.VoxelTest` attribute ArenaMarks = 9, and C124 passed
- Observed (Server `execute_luau`, after `H("t124End")` and `H("check",{id="C124"})`):
  `return game.ServerStorage.VoxelTest:GetAttribute("ArenaMarks")` gave `9`.
  The attributes read back as `ArenaMarks=9`, `Check_C124=true`, `ChecksPassed=1`, `ChecksFailed=0`.
  The check evidence began `ArenaMarks 9 of 9`.
- Match: yes. ChecksPassed is a numeric attribute (1), not a list, so the literal "C124 in ChecksPassed" is read as `Check_C124=true` with `ChecksFailed=0`.
- Game responded: yes. Each harness command returned a PASS note: Clear, Sets, Dressed (20 starts), Inert, BedOut, Shed, PathSame, Budget, Close.
- Pre-session state: fresh (ArenaMarks nil before play)

Step 0 reads (Edit): StreamingEnabled true, StreamingTargetRadius 1024, StreamingMinRadius 64, StreamOutBehavior Opportunistic, Gravity 196.2.

PLAY SAFETY: no DevPlayLock was set anywhere. Get-Process found no heavy game running. I set `ServerStorage` DevPlayLock for the session and cleared it afterwards (now nil).

MOVEMENT AUDIT:
- character_navigation: WORKS (to the Blue Iron generator, (1.8,105.3,1592.9) -> (1.5,105.3,1605.3), 12.4 studs; also to the Training gate). One "Path Blocked" error toward (0,105.3,1500) while the match had already closed.
- user_keyboard_input: UNVERIFIED. E and L were sent, but neither produced a game response (see issues #1 and #2).
- Mode used: NAV-ONLY (keyboard keys had no effect)
- Rounds spent on movement diagnosis: 0
- AgentControl fallbacks: None. Harness fallbacks, reported as transports: `H("t124Start",{mode="Training"})` instead of the gate press, and the Client `InputHoldBegin()`/`InputHoldEnd()` attempt, which also did nothing.

ROUTE TAKEN:
- Planned: steps 1-12 of the walkthrough
- Actual: all steps ran through the harness except as noted.
  - Step 1: t124Begin gave Sets PASS, base0 1954, 0 stand-ins, 0 `[ArenaDecor]` warnings, marks 1.
  - Step 2: 6-bot Bed Wars, tier "Admit Full", 4 teams, live 4299. Standing on the Blue Iron pad for 3.5 s took Iron from 7 to 10.
  - Step 3: Bed Wars with 1 bot, inert, BedOut and Shed PASS. Bed Wars with 0 bots gave "teams 1", live 3143. With 4 bots it gave "teams 3", live 3919 (its stop and dressed line were fine). Step 3 asks for 1 and 3 teams, so no 4-team Bed Wars with the extra bots was run.
  - Step 4: SkyWars with 3 bots ran 26 s, tier Full, live 2959. Duels with 2 idle bots (no player) gave Arena1_Duels Decor, Full, live 4152. `H("reset")` closed both.
  - Step 5: Duels with 1 auto bot ended in about 20 s with the player killed by the bot (expected).
  - Step 6: TNTRun ran 20 s and Spleef ran 20 s, both with bots auto; Spleef Decor present, dressed Full, live 3204.
  - Step 7: MurderMystery with 4 bots, decor present, live 3853. Inert PASS and PathSame PASS (33 waypoints with and without decor, worst difference 0.000).
  - Step 8: the gate was not entered by E (issue #1). Training was dressed through the harness (Full, live 2546, decor present). L did not leave (issue #2).
  - Steps 9-10: t124Budget PASS (5/5), t124Close PASS (decor left 0, live 1970 vs fresh 1970).
  - Step 11: skipped, the Game Master's regression list.
  - Step 12: ArenaMarks 9; play stopped; Edit confirmed.
- One long chained harness call timed out in the MCP; the harness continued server-side and I re-ran those modes in shorter calls.

ROUND BUDGET:
- Rounds used: about 25/40 | wall clock: about 20/60 min | time-boxed: no
- Lost to deaths / stuck recovery / progress stalls: 1 (expected Duels death) / 0 / 0

DEATHS: 1 total
- Death 1: ENEMY, Duels 1v1 bot, killed by @1, verdict: expected

WHAT WORKED:
- Server-side dressing, inertness, bed reaction, part-pressure shedding, bot path equality, budget and cleanup, per the PASS notes above.
- Boot log has no `[ArenaDecor]` warnings. The one console error is my own `GetBoundingBox` probe on a Folder.
- Every start returned `ok: true`, and no `busy:` or `[Match] failed to build` appeared.
- No tier differed from Admit's answer (every start read "Admit Full").

BUGS FOUND:
- None confirmed. Issues #1 and #2 are most likely caused by the non-rendering display, not by the game.

Issues Found:
#1 [MEDIUM]: Training gate prompt did not fire (E key, a held E, and Client `InputHoldBegin`)
Location: `Workspace.Map.TrainingYard.TrainingGate.GatePromptAnchor.TrainingGatePrompt`
Expected: an Arena0_Training with Decor appears after pressing E within the 16-stud range.
Actual: the player stood about 1 stud from the anchor with the prompt enabled, and no arena appeared after any of the three attempts. Training was started through the harness instead.
Impact: the real gate-to-arena path is untested. The viewport was 1x1 with RenderStepped at 0, so client prompt handling probably did not run. Retest once the display draws.
Fix: none yet. Computer-player to rerun step 8 with a rendering display.

#2 [LOW]: L (leave match) did not end the Training match
Location: client keyboard input
Expected: the Training arena closes after L.
Actual: the arena was still present afterwards, and only `H("reset")` closed it. The cause is the same suspected non-rendering display; it is not a confirmed bug.
Fix: retest with step 8.

#3 [MEDIUM]: Display asleep, so all frame-dependent checks are NOT RUN
Location: Studio client (`CurrentCamera.ViewportSize` 1,1; RenderStepped 0 in 2 s; FrameTime 0; SceneTriangleCount 0).
Actual: the one capture I took showed a stale hub UI frame, so I deleted it. NOT RUN: all 7 stills (arena-play-bedwars/skywars/duels/tntrun/spleef/murdermystery/training.png); the GraphicsTexture, FrameTime and SceneTriangleCount reads at the Bed Wars and Duels steps; and the visual judgements of the home isle, ruined arches, turret floor and painted wall. GraphicsTexture read once: 94.1 MB (under 160), and parts per character were not read.
Impact: no visual proof of the decor. Retest once Aiden's screen wakes, per the studio display rule.
Fix: Game Master to ask for the display to be woken, then rerun the stills.

Console: clean apart from the probe error above (round of step 7)
Screenshots: 1 taken (blank/stale, deleted), 0 timed out; 0 stills saved
WAITING ON AIDEN:
- None
AgentHelpers still installed: no (never installed by me; confirmed absent)

PLAY SESSION STOPPED: yes (get_studio_state = Edit; DevPlayLock cleared)