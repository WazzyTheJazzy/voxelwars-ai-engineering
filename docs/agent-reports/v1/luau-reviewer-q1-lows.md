<!-- Filed by the Game Master from workflow wf_2fee8186-4d6 (2026-11-09). One LOW, so no skeptic pass ran. -->

=== REVIEW REPORT ===
Cycle: voxelwars Part A (bots fix Q1), review of the round-1 LOW follow-ups (read-only)
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704). I re-ran list_roblox_studios and the id is unchanged.
Report path: none was given in the prompt. This run's harness forbids report files, so this structured output is the report and I wrote no file.
Architecture: N/A. This is Mode B test-code work. I judged it against the round-1 review's issue #1 and #3 specs (T-Interactive/games/voxelwars/reports/v1/luau-reviewer-q1-bots.md) and the Game Master's check list.
Task: the BotHarness t128Queue clean-up (issue #1) and the GearHarness comments about the botless queue (issue #3), per the scripter's round-1 LOWs report.
Scope: FOCUSED.
- Read in Studio with script_read:
  - BotHarness lines 2085-2413: the whole C128 block and the tail.
  - GearHarness lines 1-42, 1188-1222 and 1500-1511.
- Full diffs of before against after for both scripts.
- 10 integration points checked:
  - MatchService Start, LeaveMatch, Close and GetMatch
  - QueueService launch, Join, Leave and removeFromQueue
  - BotService GetOverrides, SetOverrides, SetHubBotsOverride, UpdateHubBots and Release
  - Participant Humanoid, Character and IsBot
  - the BotHarness MatchStarted hook, waitFor, invoke, handlers.check, C19's arena count and setFill
  - GearHarness t125Match
- Out of scope:
  - the rest of both harnesses: unchanged, and proven by hash and diff
  - the live scripts: frozen in this run, and their hashes prove it
Completeness:
- The before state is proven by hash:
  - scratchpad\q1\BotHarness.pre-lows.luau is 73201 bytes, djb2 2269092426. That is the round-1 Studio hash.
  - GearHarness.pre-lows.luau is 50796 bytes, djb2 3588414466. That equals the mirror at 738120b4.
- The after copies equal Studio byte for byte (table below).
- The mirror-to-after diff of BotHarness shows only the Q1 hunks that round 1 reviewed, plus this change.
- Both tails were seen: `return BotHarness` at 2412 and `return GearHarness` at 1510 (the files end with a newline, so the line count is 2413 and 1511).
- Both scripts have `--!strict` on line 1.

| Script | Bytes | djb2 | Lines | State |
|---|---|---|---|---|
| BotHarness | 74919 | 3388822562 | 2413 | matches the scripter report |
| GearHarness | 51138 | 836970960 | 1511 | matches the scripter report |
| BotService | 17896 | 4127709360 | | unchanged |
| QueueService | 7830 | 3123707923 | | unchanged |
| Config | 73646 | 3294962679 | | unchanged |
| TrainingProbe | 93630 | 2282731930 | | unchanged |
| MatchService | 29521 | 2822707152 | | equals the mirror |
| Participant | 7502 | 1542899355 | | equals the mirror |

The place has 127 scripts.
Play session: none. get_studio_state shows Edit only, and no DevPlayLock is set on Workspace, ServerStorage or ReplicatedStorage. Every execute_luau chunk was a read. I made no Studio writes and no repo writes. My scratch diff folder is deleted, and git status is as it was at the start.

FOREMAN FINDINGS: none received: gate not run yet this cycle.
- The change adds no remote handler (R1-R3). It adds no DataStore call, loadstring, permission flag or product id (E1-E5, C1-C3). It does not touch the schema (S0-S3).
- I ran the vendored tools (T-Interactive/pipeline/vendor stylua.exe, and selene 0.29.0) with games/voxelwars/stylua.toml and selene.toml on the two after copies, which are hash-equal to Studio:
  - `stylua --check` is clean (F1).
  - Selene reports 0 errors, 0 warnings and 0 parse errors (L1, L2).
- The Game Master still runs the mirror and mirror-gate.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: The stray clean-up closes any Bed Wars match that holds the player, not only the queue launch
Location: game.ServerStorage.VoxelTest.BotHarness:2206-2208 (mirror: not yet present; this is part of the Q1 C128 block)
Expected: the clean-up closes only a match this run caused. The run's transport is QueueService.Join, and a queue launch always starts with Source "queue" (QueueService:138).
Actual: the stray filter checks only Mode.Id == "BedWars". Another harness command could start a Bed Wars match holding the same player during the run's 25 s window, for example GearHarness t125Match's api.start({ mode = "BedWars" }). That match would pass the filter and be closed.
Impact: this needs two harness commands to overlap, and the Game Master runs them one at a time, so it is Studio test hygiene only. The t128Queue row still fails C128 (found=false). The other command would lose its match mid-run.
Fix: luau-scripter. At the next touch of BotHarness, replace line 2207 with the three lines below. I checked the patched copy: StyLua --check is clean and Selene gives 0/0/0.
Current code:
```lua
		local toClose: any = match or (if stray and stray.Mode.Id == T128_MODE then stray else nil)
```
Replacement code (paste as-is):
```lua
		-- Only a queue Bed Wars can be this run's launch, never a harness start that holds the player.
		local strayOwn = stray ~= nil and stray.Mode.Id == T128_MODE and stray.Source == "queue"
		local toClose: any = match or (if strayOwn then stray else nil)
```

KID SAFETY:
- Paid grants: only in ProcessReceipt, at ServerScriptService.Server.Services.ReceiptService:74. PassService handles PromptGamePassPurchaseFinished on the server and re-checks ownership (:225, :294). This change does not touch either.
- ProcessReceipt count: 1, at ReceiptService:74. The other grep hits are comments (MetaUI:1263, :1275; Net:24; ReceiptService:5).
- PolicyService: not touched by this change. It is Studio-only harness code.
- Free text between players: no game TextBox. The only TextBox in the tree is Studio's own RobloxPluginGuiService.MaterialPicker.
- Client-supplied amount, reward, position or outcome: none. The change adds no remote. t128Queue is reached only through the Studio-only HarnessCall BindableFunction (assertStudio at :2369 and :2386). Its inputs are:
  - args.case, looked up in T128_CASES
  - args.hubBots, type-checked, floored and clamped at 0 or more

VERIFIED CORRECT:
- Security:
  - The handler is Studio-only.
  - SetHubBotsOverride asserts Config.IsStudio (BotService:551).
  - No remote and no client input were added.
- Data: no DataStore call was added or touched.
- Memory and lifecycle: every path through t128Queue (Studio 2135-2251), traced statically.
  - Success:
    - The run finds the match through its MatchStarted (hook at :204-206).
    - The clean-up closes it. Close runs LeaveMatch, which sends the player to the hub, and then destroys the arena folder (MatchService:843-862).
    - The bots are released. Release is idempotent (BotService:187-203).
    - QueueService.Leave does nothing, because launch already took the player out of the queue.
    - The overrides are restored and the hub override is cleared.
    - ok is true, and C128's non-error branch is byte-identical to round 1.
  - Wait timeout, no launch:
    - In the clean-up, GetMatch(p) is nil, so it returns.
    - Nothing yields from the end of the run's pcall through that read to QueueService.Leave (only pcall returns and table operations). So the queue loop cannot launch the player in between, and the player is dequeued.
    - C128 fails on found=false.
  - Wait timeout, launch still loading:
    - launch takes the player out of the queue and task.spawns Start (QueueService:110-112, :138).
    - Start sets playerMatch before its first yield (MatchService:718-722, before the Build pcall), so GetMatch(p) sees the stray.
    - Arena is built in Start's constructor (MatchService:704-713), so toClose.Arena.Folder is never nil.
    - The grace wait guards a real hazard: Start carries on after a Close and sets State to "Spawning"/"Playing" and fires MatchStarted (MatchService:756-791).
    - Close is idempotent if Build already failed and closed the match (:844-846).
    - strayState records the state, so a grace-wait timeout shows up in the row.
  - Throw in the run: the clean-up still runs. It closes the found match or the Bed Wars stray, or else nothing. The restore follows. row.error is set and C128 fails through the new elseif before any string.format (:2266-2267).
  - Throw in the clean-up: the row gets the prefix "clean-up: ". The arena folder was added to harnessArenas before Close, so C19 counts a leftover (:1365-1369).
  - The restore after both pcalls:
    - QueueService.Leave cannot throw (:157-162).
    - t128InHub is nil-safe (Participant.Humanoid, :77-84).
    - SetOverrides(saved) only clones a table.
    - SetHubBotsOverride(nil) assigns the override before UpdateHubBots runs (BotService:550-554). A throw there leaves the hub override cleared and the case overrides already restored, and invoke's pcall catches it (:2374-2377). C128 then reads "not run".
  - Reading `saved` before SetHubBotsOverride is safe. GetOverrides clones `overrides` (:273-275), and neither SetHubBotsOverride nor UpdateHubBots writes it.
  - The scripter's five deviations from my round-1 spec are all improvements and all correct:
    - a separate clean-up pcall
    - both overrides set inside the run
    - the grace wait
    - ok = row.error == nil
    - an elseif instead of a want, which avoids `%d` on nil
- Nothing closes a match from before the handler, or one of another mode:
  - The pre-clean's LeaveMatch clears playerMatch synchronously (MatchService:810), and Start never registers a player again. So the stray read cannot return a match the player was in before the handler ran.
  - Another mode is filtered out on both paths.
  - Issue #1 covers the one remaining stray path.
  - A residual in the predicate is unchanged from round 1 (:2179-2185). A Bed Wars Start that was already in flight when the handler began, or a stray that an earlier run closed after its grace wait timed out, can fire MatchStarted later with the player still in match.Players. The predicate then picks it up. The result is inMatch=false, so C128 fails with "the player is not in it" and never passes falsely. Its Close is idempotent, or it ends a match that has no real player left (endIfNoRealPlayers, MatchService:794). This needs a build longer than 40 s or a second actor, so it is not filed.
- Cross-system:
  - The Config keys exist: HARNESS.StartWaitSeconds 15 and LobbyWaitSeconds 3 (Config:1027-1028), and FillTo.BedWars 4 (:949-950), which gives 3 bots for one player.
  - Every called API exists with a matching signature.
  - The return value encodes as JSON (strings, numbers and booleans only).
- GearHarness changed comments only. The diff has exactly 3 hunks:
  - lines 32-35, inside the header's `--[[ ]]` block (lines 2-41). The new text contains no `]]`.
  - two `--` lines at 1194-1195 and 1217-1218.

  The wording matches the code:
  - the queue branch is taken only when the match is botless (:1193)
  - the fallback is taken only when there is no bot (:1219)
  - the control runs on FindByRef("@1") (:1245)
  - setFill accepts `enabled` (BotHarness:741-742)
- Conventions:
  - `--!strict` is on line 1 of both scripts.
  - task.* only (waitFor uses task.wait).
  - The grace wait reuses an existing Config key and adds no magic number.
  - StyLua and Selene are clean.
- Not confirmed (runtime; a static read cannot show it):
  - Round 1's post-fix run sheet is still owed, with no game in front and a DevPlayLock set:
    - C17
    - H("t128Queue", { case = "default" }) and { case = "race" }, then C128 (both want bots=3, source=queue and inMatch=true; race also wants queueBotsMax=0)
    - the hubBots=2 reading
    - C16 with setFill
    - t125Match on the queue path
    - the regression list
  - The stray path cannot be driven on demand, because it needs a build longer than 25 s. Its proof is static only.
  - On the stray path the worst-case handler time grows from about 31 s to about 46 s (3 + 25 + 15 + 3). If the MCP call times out first, the handler still finishes and stores the row, and H("check", { id = "C128" }) reads it.
  - Strict type analysis did not run, because there is no luau-analyze in pipeline/vendor. Read Script Analysis or the boot console in the next play session.

WAITING ON AIDEN:
- None from this change: it is Studio-only harness code. Round 1's live_publish entry for the Q1 live queue code stands as filed.

FIX ORDER: n/a. The one LOW waits for the next touch of BotHarness.

VERDICT: PASS