=== SCRIPTER REPORT ===
Cycle: VoxelWars polish round, slice 5 (world), phase two: the rest of the hub, review fixes for the wiring pass
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (place "VoxelWars", placeId 102398406188704; universe 10773531246)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-polish-hub-fixes.md (follows luau-scripter-polish-hub-wiring.md)
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md "Slice 5: world"; review T-Interactive/games/voxelwars/reports/v1/luau-reviewer-polish-hub.md (NEEDS FIXES, 3 issues)
Mode: B targeted fixes
Task: apply the reviewer's #1-#3 (hub bots test each walk from where they really stop, never retry the same unseen blocker, HubLighting's header), add C121's chain mark and a 120 s live run with real hub bots.

## READ THIS FIRST

1. **All three review issues are applied.**
   - #1 and #2 use the reviewer's HubWalks and Brains.Hub text as written.
   - #3 is the reviewer's HubLighting sentence, wrapped over two lines.
   - Studio matches my scratch tree: 120 scripts, combined djb2 2207972552. The mirror-gate on that tree passes with 0 findings.
   - Wallet and level are unchanged: HubGold 37518, Gems 2380, Xp 811, Builder, profile 2154 bytes, aProfileSame true.
   - Studio is in Edit, with no DevPlayLock and nothing temporary left. Nothing is saved or published.
2. **The live run you asked for found a second cause of stuck bots, which I fixed.**
   - With only the reviewer's code, 2 hub bots made 31 walks in 120 s and hit 10 "stuck" turns.
   - The oracle found every one of those 10 walks clear of the map.
   - The cause: BotNav flags a walk stuck after `Bots.MoveTimeoutSeconds`, a match's 4 s. At the hub bots' WalkSpeed of 10, any walk longer than about 40 studs is flagged stuck even while the bot walks freely. So under the switch, bots turned back on every long walk.
   - Now a hub walk has its own time: 1.5 times its length at WalkSpeed, plus 2 s, from two new `World.HubWalks` rows. Brains.Hub ignores BotNav's flag until then.
   - Re-run: 31 walks, 953 studs walked, **0 stuck**, every walk clear by the oracle.
   - The switch-off stroll is unchanged and still has the 4 s abandon, as before.
3. **The chain mark's first run also caught my own oracle on a touch.**
   - From stops near Waypoint_02, the walk to Waypoint_07 grazes ArenaPortal.StepLower. Its top is exactly 202.000, the walk box's bottom (floor plus StepHeight 0.5): a walkable ledge that only touches the box.
   - At an exact touch, HubWalks' separating-axes test answers either way within float noise. It said blocked at 2 and 1.5 studs short and clear at 1 stud short, while the oracle's face points counted the touch as inside.
   - The oracle now samples 0.01 inside the box (`WALK_SAMPLE_INSET`), so only real overlap counts, and the re-run was clean.
   - HubWalks itself is unchanged. An exact touch only ever drops or keeps a walk over a 0.5 ledge a bot steps over anyway.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED: (bytes / lines (newline count), djb2 before -> after. Each write was a line-hunk patch generated from the scratch file and replayed in Node first. It checked the base hash before writing and printed the result hash, which matched every time.)
- ServerScriptService.Server.Bots.HubWalks (ModuleScript): 9502 / 293 -> 10632 / 313; 3437827908 -> 251985683. [surgical, the reviewer's draft byte for byte]
  - Header text as given.
  - New local `clearFrom(position, to)`.
  - `Options(from, position?)` also tests the walk from where the bot stands; forced pairs skip that test.
  - New public `ClearFrom(position, to)`.
  - `NearestClear(position, avoid?)`.
- ServerScriptService.Server.Bots.Brains.Hub (ModuleScript): 6049 / 181 -> 8547 / 236 -> 9306 / 252; 2383599442 -> 2371134132 -> 3736589963. [surgical, in two writes]
  - The reviewer's `pickOpen(rng, from, position?)`, `chooseWalk`, and the whole `tickOpenWalks` (arrival tests the next walk from the stop; stuck walks back only when `ClearFrom` says so, else `NearestClear(position, goal)`).
  - The reviewer's header sentence, plus one line each on the stop test and the walk time.
  - Additions of mine:
    - Studio-only counters and a bounded log (`STUDIO_LOG_MAX` 200) of walks started, stuck turns, resyncs and nowhere-to-go, read by `Hub._Stats(clear?)` (asserts IS_STUDIO; nothing is recorded outside Studio).
    - The hub walk's own deadline: `brain.HubDeadline`, set at the walk's first step, cleared whenever a walk is chosen. A Stuck flag before it is cleared and the walk goes on (BotNav still jumps when slow).
  - `_PickFrom` keeps pair semantics, so C121's controls mean what they meant. The switch-off `Tick` body and `pickWaypoint` are byte-identical.
- ReplicatedStorage.Shared.MetaConfig (ModuleScript): 58003 / 1867 -> 58328 / 1871; 968335388 -> 1963492492. [surgical]
  - Two rows in the Polish-only `Meta.Hub.World.HubWalks`: `WalkTimeFactor = 1.5` and `WalkTimeSlack = 2`.
- ServerStorage.VoxelTest.WorldHarness (ModuleScript, Studio only): 38725 / 1176 -> 45455 / 1389 -> 45881 / 1394; 1923230078 -> 1567776784 -> 3951525835. [surgical, in two writes]
  - The oracle `sampledBlocker` takes positions and a floor, and samples `WALK_SAMPLE_INSET` (0.01) inside the box.
  - `solidsOf` and `pairFloor` helpers.
  - The chain mark in `wHubWalks`.
  - New `wHubBots { seconds?, count? }`, which runs async: it sets the hub bot override, samples the bots every 0.5 s, then releases them and holds every logged walk and stuck turn against the oracle. New `wHubBotsResult`.
  - C121 now needs C121Server and C121Bots, and its evidence names the chain and live-run counts.
  - New Studio constants: `ARRIVE_DISTANCE` (read from Config.Bots), `WALK_STOP_SHARES` {1, 0.75, 0.5}, `LIVE_SECONDS` 120, `LIVE_BOTS` 2, `LIVE_BOTS_MAX` 3, `LIVE_SAMPLE_SECONDS` 0.5, `WALK_SAMPLE_INSET` 0.01.
- StarterPlayer.StarterPlayerScripts.Controllers.HubLighting (ModuleScript): 14549 / 481 -> 14612 / 482; 2903003939 -> 2715120069. [surgical, comment only]
  - The reviewer's sentence: "Rows with Wobble flicker (Glow.Wobble): the brazier's coals, the library's candles, the forge's embers."

REMOTES:
- None added or changed. The live run uses `BotService.SetHubBotsOverride` from the Studio harness, not a remote.

INTERFACE CONTRACT: (mode B; what changed)
- Config keys: `Meta.Hub.World.HubWalks.WalkTimeFactor = 1.5`, `Meta.Hub.World.HubWalks.WalkTimeSlack = 2` (Polish only).
- HubWalks API: `Options(from, position?)`, `ClearFrom(position, to)`, `NearestClear(position, avoid?)`.
- Brains.Hub: a server-only brain field `HubDeadline`; Studio-only `_Stats(clear?)`.
- `ui/CONTRACT-polish.md` "Slice 5: world", hub bots bullet: the stop test, the stuck rule, the walk time, and what HubWalks cannot see (Workspace.HubActors, players, other bots).

INSTANCES CREATED:
- Temporary only, all removed and read back:
  - DevPlayLock "slice5-hubfixes-scripter", held across this round's two sessions, then removed
  - C121's planted `WorldHarnessWalkBlock`, inside play, removed in the same handler
  - two hub bots per session, released (0 hub bot models left, read on the server)

ASSETS USED:
- None

SCHEMA MODULE: N/A (no player-data change; schema-guard version 3)

FIXES APPLIED:
- #1 [MEDIUM] HubWalks + Brains.Hub: each next walk is tested from where the bot really stopped.
  - VERIFIED: C121's chain mark on the dressed map.
  - 60 ordered open walks, each tried with the stop at 2, 1.5 and 1 stud short (180 stops).
  - 894 walks offered; no oracle point inside a solid on any of them.
  - The new test dropped 102. The pair test alone would have offered 78 that clip (this is the defect, and why the mark can tell).
  - 0 stops with nothing offered, so the NearestClear fallback was never needed.
- #2 [MEDIUM] Brains.Hub: a stuck bot walks back only when that walk is clear from where it stands, else to the nearest other waypoint, never the one it stuck on. `chooseWalk` falls back to NearestClear.
  - VERIFIED: the code is the reviewer's tickOpenWalks.
  - The first live run (before the walk-time fix) took this branch 10 times, all false stucks from the 4 s timeout. Every walk chosen after them was clear by the oracle (31 logged walks, 0 clips).
  - The final run had no stuck turn. A stuck on something HubWalks cannot see has not been staged.
- #3 [LOW] HubLighting header.
  - VERIFIED: read back (lines 19-20); hash above.
- Found by the live run: the match's MoveTimeoutSeconds made every hub walk over about 40 studs "stuck". Fixed by the hub walk's own time.
  - VERIFIED: the first live run had 10 stuck turns in 31 walks, all on walks the oracle found clear; the run after the fix had 0 in 31.
- Found by the chain mark: the oracle counted an exact touch (StepLower's top at the box's bottom) as inside. Fixed by the inset.
  - VERIFIED: the two fails ("Waypoint_03/09 > Waypoint_02 > Waypoint_07 clips ArenaPortal.StepLower") were gone, with 0 fails, in the re-run.

CHECKS, what each proved:
- **C121 PASS** (session 2 of this round; check text):
  - 66 walks, 30 open, 36 blocked (the first blocker found is in Plaza for 32 and ArenaPortal for 4), 0 grazing, 0 isolated, one group of 12.
  - Forced Waypoint_01-04: chosen 39 times in 150; shut again, 0.
  - A CanQuery-false solid planted on Waypoint_01-02 shut it (chosen 0); taken away, it opened (chosen 58).
  - Chains from 180 stops: 894 offered, 102 dropped, 78 that the pair test alone would offer clip, 0 stops offered none.
  - Live run: 2 bots for 120 s, 31 walks started, 953 studs walked, stuck 0, resyncs 0, nowhere 0, 0 bots left.
  - Every one of the 31 logged walks is clear by the oracle from where the bot stood.
- Console clean in both sessions: only the three ready lines, 0 server warnings or errors in LogService.
- Not run again this round (code not touched): C115, C116, C117Sources, C118Server, C119, C114. Their results in luau-scripter-polish-hub-wiring.md stand.
- Still PENDING THE RESTART, as before: C117Client, C118Client, C120's presses and picker, and any look.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1 (each write returned the scratch file's bytes and djb2; the tree matches, combined 2207972552)
- [x] Remote cross-reference (R1): no remote touched; remote-audit 0 findings
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1, untouched
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): no game handler added; the new harness commands are Studio-only behind HarnessCall
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4): none touched; SCHEMA_VERSION = 3
- [x] No magic numbers outside Config; no loadstring (E3); no permission flag false (E2). The walk time is two MetaConfig rows; the Studio-only constants are named at the tops of WorldHarness and Brains.Hub.
- [x] Instances proved: after the sessions, Edit shows no DevPlayLock, no WorldBaseline, no WorldHarnessWalkBlock or TestEvidence, Map 2,011 parts, MapV2 15 zones, Theme 42331 / 4249479984
- [x] get_console_output clean
- [x] Gate: `node T-Interactive/pipeline/foreman.mjs mirror-gate` on `C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\2e6aece3-47ad-4c2d-9265-312eb0917ee1\scratchpad\hw\vw` printed MIRROR GATE PASSED, 120 scripts, 0 findings in every gate

ISSUES:
#1 [LOW]: I added the walk-time fix and the Studio stats to the reviewer's Brains.Hub draft
Location: ServerScriptService.Server.Bots.Brains.Hub (HubDeadline, _Stats), MetaConfig HubWalks.WalkTimeFactor / WalkTimeSlack
Expected: the reviewer's draft as written.   Actual: the draft plus the hub walk time (the live run showed 10 false stucks in 120 s without it) and the Studio-only counters the live run reads.
Impact: hub bots finish long walks instead of turning back after 4 s. A truly blocked bot waits up to its walk's time (about 12 s for the longest, 70-stud walk) before turning.
Fix: luau-reviewer: judge the addition.

#2 [LOW]: HubWalks decides an exact touch either way
Location: ServerScriptService.Server.Bots.HubWalks overlaps() (separating axes, touching counts as meeting, so float noise decides)
Expected: -   Actual: walks that only touch a ledge exactly StepHeight tall (ArenaPortal.StepLower) read blocked from some stops and clear from others.
Impact: none for players. Either way the walk is safe (a 0.5 ledge is stepped over); at worst one walk fewer.
Fix: none needed. If wanted later, a `World.HubWalks` slack row that shrinks the walk box by 0.01 would make it deterministic.

#3 [LOW]: HubWalks cannot see Workspace.HubActors, players or other bots (unchanged, now in the contract)
Location: ServerScriptService.Server.Bots.HubWalks
Expected: -   Actual: the live run had no stuck turn, but a keeper or player in a walk still makes one, after the walk's own time.
Impact: such a turn now goes to a different waypoint (#2's fix), so it does not repeat.
Fix: none now.

WAITING ON AIDEN:
- None new. The open studio_ui ask, to restart Studio so it renders, still gates C117Client, C118Client and C120's presses.

TOTAL: 120 scripts; 0 created, 5 modified (+1,130 bytes in HubWalks, +3,257 in Brains.Hub, +325 in MetaConfig, +7,156 in WorldHarness, +63 in HubLighting; +11,931 bytes and +314 lines in all)
READY FOR REVIEW
