<!-- Filed by the Game Master from workflow wf_e400ad93-3dd (2026-11-09); the agent could not write report files. -->

=== SCRIPTER REPORT ===
Cycle: voxelwars Part A (bots fix Q1), luau-scripter, Mode B targeted fix with proofs
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704). I re-ran list_roblox_studios and the id is the same.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-q1-bots.md (not written, because my harness forbids report files; this message is the report)
Architecture: inline (task text); buglist T-Interactive/games/voxelwars/buglist.md HIGH Q1
Mode: B targeted fixes
Task: Q1. Queued matches launch without bots: in Studio because fill is off, and on live v53 because the 10 s countdown beats the 15 s fill.

**Status: PARTIAL.** The fix is written and both C128 controls failed as expected on the old code. The regression play session was **NOT RUN**: at 21:35Z the OpenFront browser game ("OpenFront (ALPHA) - Opera") was in front and maximised on the main display. Under the run rules a game in front means no play session, so I stopped there.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED (bytes / djb2 / lines, before -> after):
- game.ServerStorage.VoxelTest.BotHarness (ModuleScript, 64702 / 669251554 / 2116 -> 73201 / 2269092426 / 2375) [surgical, 9 edits in one multi_edit]
  - C17 now runs two tables:
    - FILL_CASES are unchanged; their comment now says FillAfterSeconds is 8.
    - New LAUNCH_CASES has 10 rows run through BotService.LaunchFill. Each row runs under `{ fillEnabled = true, activeCountStub = active or 0 }` plus its own fillAfter, or under `{ fillEnabled = false }` for the fill-off row.
    - fillPolicy returns launchPassed, launchFailed and launch.
    - C17 passes only when every row of both tables passes. Its evidence names both counts and every failing launch row.
  - New command t128Queue { case = "default" | "race", hubBots? } and new check C128. C128 is in CHECK_IDS after C127, and the header run sheet has a C128 entry.
- game.ServerScriptService.Server.Services.BotService (ModuleScript, 17272 / 914978450 / 555 -> 17896 / 4127709360 / 568) [surgical, 2 edits]
  - New `BotService.LaunchFill(mode, realCount, current)` returns `BotService.FillCount(mode, realCount, math.huge, current)`.
  - It reuses every FillCount clamp (realCount <= 0 gives 0, the fill-off and StudioQueueBots branch, FillTo, MaxBotsPerMatch, the max with current, MaxPlayers - realCount, free server seats) and both harness overrides.
  - FillCount itself and its lone-player waiting rule are unchanged. The header comment is updated.
- game.ServerScriptService.Server.Services.QueueService (ModuleScript, 7627 / 2770812834 / 273 -> 7830 / 3123707923 / 276) [surgical, 2 edits]
  - launch now calls `local seats = BotService.LaunchFill(mode, #picked, q.Bots)`, then `Acquire(math.min(seats, mode.MaxPlayers - #picked), mode.Id)`.
  - The put-back path, Source "queue" and the rest of launch are unchanged. The header comment is updated.
- game.ReplicatedStorage.Shared.Config (ModuleScript, 73514 / 3630255226 / 2362 -> 73646 / 3294962679 / 2364) [surgical, 2 edits]
  - Bots.FillInStudio is now true.
  - Bots.FillAfterSeconds goes from 15 to 8, commented as a game-feel tunable that launch no longer depends on.
  - StudioQueueBots stays 0.
- How each write was made: I edited a scratch copy of the mirror file and formatted it with the vendored StyLua 2.5.2 (games/voxelwars/stylua.toml). Selene 0.29.0 (games/voxelwars/selene.toml) reports 0 errors, 0 warnings and 0 parse errors on all four files. I built the multi_edit edits from that copy, proved locally that they rebuild it byte for byte, and wrote each script in one atomic multi_edit. The Studio read-back bytes and djb2 equal the formatted copies, `--!strict` is still line 1, and the last line is `return <Module>`.
- The formatted copies are in C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\94fadc9d-5e59-47b4-a9aa-58fbfa912076\scratchpad\q1 (BotService.luau, QueueService.luau, Config.luau, BotHarness.luau).
- Studio no longer equals the mirror at 738120b4 for these four scripts. GearHarness (50796 / 3588414466) and TrainingProbe (93630 / 2282731930) are unchanged.

REMOTES:
- None (no remote added or changed)

INTERFACE CONTRACT: N/A

INSTANCES CREATED:
- None. DevPlayLock was set on ServerStorage for the control session and cleared afterwards (nil confirmed).

ASSETS USED:
- None

SCHEMA MODULE: N/A (the saved shape is untouched; schema-guard reads StatsService)

FIXES APPLIED:
- #1 [HIGH] BotService: added LaunchFill as above.
  - VERIFIED: the read-back contains `function BotService.LaunchFill(`, at 17896 / 4127709360.
  - NOT verified at run time; C17 has not run on the new code.
- #2 [HIGH] QueueService.launch: the seats now come from LaunchFill.
  - VERIFIED: the new call is present and the old `Acquire(math.min(q.Bots,` text is absent, at 7830 / 3123707923.
  - NOT verified at run time.
- #3 [HIGH] Config.Bots: FillInStudio true, FillAfterSeconds 8.
  - VERIFIED: the new text is present and `FillInStudio = false` and `FillAfterSeconds = 15` are absent, at 73646 / 3294962679.
- #4 C17 LAUNCH_CASES are in.
  - SkyWars real 7, current 3 gives 1. FillTo 4 is below the 7 real players, so the top-up adds 0. The max keeps the 3 promised seats, and the MaxPlayers clamp (8 - 7 = 1) cuts them to 1.
  - I added two rows beyond the plan: BedWars real 0 gives 0 (the realCount <= 0 rule), and BedWars real 2 with fillAfter 15 gives 2 (launch ignores the wait).
  - VERIFIED as a control on the old code (below).
- #5 C128 is in, written before the game code was touched.
  - Transport: `QueueService.Join(player, "BedWars")` called on the server inside the harness VM, which is the same call Queue_Request "Join" makes. Each row names it.
  - Each run starts from the hub and saves and restores the overrides. It waits for the queue match's MatchStarted, reads Source, BotCount and whether the player is in it, then closes the match and releases its bots.
  - The race case also requires that the Bed Wars lobby snapshots showed 0 bot seats before the launch, which proves the countdown really beat the fill.
  - VERIFIED: both controls fail (below).

CHECKS:
| Check | Result | Evidence |
|---|---|---|
| C128 control, old code, case default (overrides {}) | FAILED as expected | source=queue, bots=0, inMatch=true, queueBotsMax=0, launchedAfter=10.24 s, activeBefore=0, hubBots=0, backInHub=true |
| C128 control, old code, case race ({ fillEnabled=true, fillAfter=15 }) | FAILED as expected | source=queue, bots=0, inMatch=true, queueBotsMax=0, launchedAfter=10.32 s, activeBefore=0 |
| C128 check on the old code | FAILED | "failed=[default: bots 0; race: bots 0]", want bots=3 |
| C17 on the old code (side control) | FAILED | "fill passed=9 failed=0 launch passed=0 failed=10"; every launch row says "attempt to call a nil value" because LaunchFill was missing |
| C128 after the fix (default and race) | NOT RUN | a game was in front |
| C17 after the fix | NOT RUN | a game was in front |
| C16, C18, C08, C09, C10, C19, C127 (all cases), C125 Match, C63, C74 | NOT RUN | a game was in front |
| Hub ActiveCount before a queue join | read on the old code: 0 | hub bots are off in Studio (HubBots.InStudio false); the hubBots=2 reading was not run |
| Display | drawing during the control session | viewport 1651x877, 26 RenderStepped/s, 25 Heartbeat/s |
| Console | control session clean | only "[BotHarness] ready", "[MetaHarness] ready" and "[VoxelWars] Server ready with 6 modes" |

Affected tests (grepped in Studio and in the mirror for QueueService.Join, "Join", Queue_Request, Source == "queue", BotCount and FillInStudio):
- **BotHarness C16:** not affected. It runs with setFill fillAfter=3 and realMinimums=true, and at launch LaunchFill(Duels, 1, 1) = 1. With default settings it would now also pass (fill at 8 s, full, launch at 10 s with 1 bot).
- **GearHarness t125Match:** affected. A Studio queue Bed Wars now has 3 bots, so it takes the queue-match path (transport "queue") instead of "queue player, then harness Bed Wars". The queue match ends on its own once the Duels start pulls the player out. Must be run.
- **TrainingProbe runHub (:231):** not affected by reading. It leaves the Duels queue after about 4.2 s (SETTLE 0.4 + the 3 s gap + 0.8), well before the 8 s fill.
- **TrainingProbe runFailedEntry (:985, C74):** not affected by reading. t74After reads and leaves the queue within seconds. A 10 s dwell already launched before the fix.
- **WorldHarness C120:** not affected by reading. Each statue press is answered within 4 s, and the boundary only changes past 8 s of waiting.
- **ArenaHarness t124:** only listens to MatchStarted.
- **Game UI** (Hud, MetaUI, ModeStatues, MatchHud): these join through the remote and now get bots in Studio.

ISSUES:
#1 [HIGH]: The Q1 fix has not been proven in play
Location: the play session after the fix
Expected: C128 default and race both give bots=3; C17 gives fill 9/0 and launch 10/0; the listed regression checks pass.   Actual: NOT RUN, because OpenFront was maximised in front at 21:35Z.
Impact: none yet; live is unchanged until a publish. Studio holds the unproven fix.
Fix: luau-scripter or the Game Master, once no game is in front, runs these steps (H is HarnessCall:Invoke from a Server chunk):
- C17: H("check", {id="C17"}).
- C128: H("t128Queue", {case="default"}), then H("t128Queue", {case="race"}), then H("t128Queue", {case="default", hubBots=2}) as the hub reading, then H("check", {id="C128"}).
- C16: H("setFill", {enabled=true, fillAfter=3, realMinimums=true}); from a Client chunk fire `ReplicatedStorage.Remotes.Queue_Request` "Join" "Duels"; poll check C16 for up to 15 s; then H("stop") and H("setFill", {reset=true}).
- C125 Match: H("t125Begin"); Client Queue_Request "Join" "BedWars"; wait about 12 s; H("t125Match") and read `match`; H("t125End").
- C08, C09, C10, C127: architecture walkthrough steps 7-9 and the C127 run sheet.
- C63 and C74: the run sheet in reports/v1/luau-scripter-polish-fixes1.md.
- Then C18, H("reset"), C19, and get_console_output.

#2 [LOW]: Hub bots can starve LaunchFill near the server cap
Location: BotService.FillCount (`free = MaxBotsPerServer - ActiveCount()`) together with BotService.Acquire
Expected: launch seats use the room Acquire can actually make.   Actual: ActiveCount counts hub bots. Acquire evicts them for a match, but LaunchFill clamps by free seats before any eviction, so a launch can get up to HubBots.Count (2) fewer bots. On live this needs at least 12 match bots on the server for a one-player Bed Wars (16 - m - 2 < 3). The same gap already existed in FillCount. In Studio ActiveCount was 0 because hub bots are off there.
Impact: a rare short-handed match on a busy live server.
Fix: architect or luau-scripter, as a decision outside the approved plan: count hub bots as free for non-hub fills (pooledCount minus hub bots).

#3 [LOW]: Studio queue matches now carry bots
Location: Config.Bots.FillInStudio = true
Expected: any walkthrough that relied on a solo statue or queue match still works.   Actual: Bed Wars now launches with 3 bots that play, can break beds and kill the player. GearHarness's header still calls the Studio solo queue "botless".
Impact: computer-player walkthroughs and t125Match take different paths.
Fix: computer-player and the Game Master use H("setFill", {enabled=false}) where a solo queue match is wanted. Update the GearHarness comment at its next touch.

WAITING ON AIDEN:
- live_publish: this changes live queue code. Bed Wars and the other modes will get bots at launch up to FillTo, and a lone player's bot seats show after 8 s instead of 15 s. It reaches players only on his next publish, after the regression in #1 passes.

TOTAL: 4 scripts modified, +277 lines (BotHarness +259, BotService +13, QueueService +3, Config +2). Studio: Edit, no DevPlayLock, no match running, overrides cleared, no bots. Nothing saved, published or committed.
READY FOR REVIEW (code only; the play proof is still open, see ISSUES #1)
