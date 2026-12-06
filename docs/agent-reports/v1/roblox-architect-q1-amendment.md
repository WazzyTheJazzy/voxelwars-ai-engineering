<!-- Filed by the Game Master from workflow wf_2fee8186-4d6 (2026-11-09). Applied the same day to architecture.md (A1-A23) and architecture-hub.md (H1-H3); A7 and A22 were adjusted for the round-1 LOW fixes that landed alongside it. -->

# VOXELWARS BOTS — Architecture Document
Cycle: voxelwars Part A (bots fix Q1), roblox-architect, TYPE C amendment (document only) | Studio: not provided (I make no Studio calls) | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-q1-amendment.md (the Game Master files it)
Architecture: T-Interactive/games/voxelwars/architecture.md (on disk, 748 lines). Before state: src-mirror at 738120b4. After state: the scratchpad q1 copies (BotService, QueueService, Config, BotHarness) | Task: update the bots and queue contract in architecture.md to match the approved Q1 fix (Part A, approved by Aiden 2026-11-09), and rule on Q1 review finding #2 (shortened echo of the Game Master's task)
Task type: C-SYSTEMIC | Genre: Hypixel-style voxel minigame network (Aiden's choice, 2026-10-28; taken from architecture.md because it was not passed)
Feature: Q1 queue launch fill (contract amendment)
HOOK: Six classic voxel minigames in one lobby, and a match always starts: clearly tagged [BOT]s fill any empty seat, and they play by the same server rules as you.
ORIGINALITY CHECK: RISK
Originality source: carried from cycle voxelwars v1 feature design 1
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 272 (hard limit 3000; actual before this cycle: not re-counted; this amendment adds 0 parts)

## Overview
Part A fixed Q1: a queued match could launch with no bots. It added `BotService.LaunchFill`, `QueueService.launch` now takes its seats from it, `Bots.FillInStudio` is now true and `Bots.FillAfterSeconds` is now 8. architecture.md still describes the rules from before the fix. The passages below bring the contract back in line with the code, add the C128 run sheet and rule on review finding #2.
- The originality verdict stays RISK, carried from feature design 1. The cause is a game-level metadata question owned by the Game Master and Aiden. This amendment changes no loop, metadata or place structure.

## Feature Scope
- **Flavour:** C-SYSTEMIC, document only.
- **Agents needed:** none for this amendment; the Game Master applies the text. luau-scripter built the Part A code, and the reviewer gave it PASS (`luau-reviewer-q1-bots.md`).
- **World changes:** none.
- **Current actuals:**
  - 127 scripts at 738120b4.
  - Part A changes 4 of them and adds none: BotService (568 lines), QueueService (276), Config (2364), BotHarness (2375).
  - No remote is added or changed.

## Feature Design

### What the contract now says (Part A)
- **Launch:** `seats = BotService.LaunchFill(mode, #picked, q.Bots)`, which equals `FillCount(mode, #picked, math.huge, q.Bots)`. Then `Acquire(min(seats, MaxPlayers - #picked))`.
- **Config:** FillInStudio true; FillAfterSeconds 8. FillAfterSeconds is now a game-feel tunable. The launch no longer depends on it being shorter than QueueCountdown 10.
- **C17** runs FILL_CASES (9) and LAUNCH_CASES (10) and wants fill 9/0 and launch 10/0.
- **C128** is new. It makes real queue Bed Wars joins (`default` and `race`) and wants Source "queue" and BotCount 3 in both.

### Amendments to architecture.md (apply in order; each Current block is verbatim and unique)

**A1. Overview, Live retention (line 20)**
Current:
```text
- **Live retention.** A lone player in a queue gets [BOT] opponents after 15 s, so the first match starts inside the first minute instead of never (first-play bounce is under 60 s).
```
Replace with:
```text
- **Live retention.** A lone player in a queue gets [BOT] opponents after 8 s (FillAfterSeconds), and every queue launch tops its seats up to FillTo whatever it waited (Q1, LaunchFill), so the first match starts within about 18 s of the join instead of never (first-play bounce is under 60 s).
```

**A2. Feature Scope, Not covered solo (line 57)**
Current:
```text
- **Not covered solo (stays on Aiden's waiting id 3):** two real clients seeing each other's knockback and hover, and a real second player evicting a queued bot. The eviction rule itself is proven by a pure-function check (C17).
```
Replace with:
```text
- **Not covered solo (stays on Aiden's waiting id 3):** two real clients seeing each other's knockback and hover, a real second player evicting a queued bot, and two real players launching a queue together with their bots. The eviction and launch rules are proven by pure-function checks (C17 FILL_CASES and LAUNCH_CASES); C128's race run is the Studio stand-in for the two-player launch.
```

**A3. BotService key functions, after FillCount rule 6 (line 158)**
Current:
```text
  6. `want = min(want, MaxBotsPerServer - ActiveCount())`, and the result is never below 0.
```
Replace with:
```text
  6. `want = min(want, MaxBotsPerServer - ActiveCount())`, and the result is never below 0.
- `LaunchFill(mode, realCount: number, current: number): number` (Q1). Returns `FillCount(mode, realCount, math.huge, current)`: the seats a queue gets at launch, whatever it waited. Every FillCount rule still applies (realCount 0, fill off, MaxBotsPerMatch, `max(want, current)`, the MaxPlayers eviction, the server cap), and the harness overrides reach it through FillCount. It exists because the countdown can end before FillAfterSeconds: two real players start the 10 s countdown at once, and before Q1 the launch read `q.Bots = 0` and started without bots.
```

**A4. BotService overrides (line 160)**
Current:
```text
- `SetCommand(bot, cmd: BotCommand?)` / `SetOverrides(o)`. Harness only. The overrides are `{ fillEnabled, fillAfter, realMinimums, seed, aimSpread }`, kept in a module table. Config is never mutated.
```
Replace with:
```text
- `SetCommand(bot, cmd: BotCommand?)` / `SetOverrides(o)`. Harness only. The overrides are `{ fillEnabled, fillAfter, realMinimums, seed, aimSpread, activeCountStub }` (`activeCountStub` for fillPolicy only), kept in a module table. Config is never mutated.
```

**A5. BotService Interacts with (line 171)**
Current:
```text
**Interacts with:** QueueService (FillCount, Acquire, MinPlayersFor), Main (Release through the MatchService hook), and the harness.
```
Replace with:
```text
**Interacts with:** QueueService (FillCount while a queue waits, LaunchFill at its launch, Acquire, MinPlayersFor), Main (Release through the MatchService hook), and the harness (C17 calls FillCount and LaunchFill).
```

**A6. Harness command table, `check` row (line 321)**
Current:
```text
| `check` | `id` ("C01".."C19"), `matchId?` | Evaluates that check against the recorded log (table under PLAY-TEST WALKTHROUGH). Sets attribute `Check_<id>: boolean` on `ServerStorage.VoxelTest`, recomputes `ChecksPassed: number` and `ChecksFailed: number`. Returns `{ id, pass, evidence }`. |
```
Replace with:
```text
| `check` | `id` ("C01".."C19" and "C128"), `matchId?` | Evaluates that check against the recorded log (table under PLAY-TEST WALKTHROUGH). Sets attribute `Check_<id>: boolean` on `ServerStorage.VoxelTest`, recomputes `ChecksPassed: number` and `ChecksFailed: number`. Returns `{ id, pass, evidence }`. |
```

**A7. Harness command table, `fillPolicy` row plus a new `t128Queue` row (line 323)**
Current:
```text
| `fillPolicy` | none | Runs the C17 table through `BotService.FillCount` (temporarily stubs ActiveCount). Returns `{ passed, failed, cases }`. |
```
Replace with:
```text
| `fillPolicy` | none | Runs C17's two tables. FILL_CASES (9 rows) go through `BotService.FillCount`, each under `{ fillEnabled = true, activeCountStub = active or 0 }`. LAUNCH_CASES (10 rows) go through `BotService.LaunchFill`, each under `{ fillEnabled = true, fillAfter = <row's>, activeCountStub = active or 0 }`, or `{ fillEnabled = false }` for the fill-off row. The saved overrides are restored afterwards. Returns `{ passed, failed, cases, launchPassed, launchFailed, launch }`. |
| `t128Queue` | `case` ("default" or "race"), `hubBots` (optional number) | One real queue launch for C128 (Q1). 1. Takes the first real player out of any queue or match and waits up to `Harness.LobbyWaitSeconds` (3) for the hub. 2. With `hubBots = n`, holds n hub bots for the run (`SetHubBotsOverride`); that run is stored as `<case>+hub<n>` and C128 does not judge it. 3. Saves the overrides and sets the case's: default `{}` (Studio's own Config), race `{ fillEnabled = true, fillAfter = 15 }` (live v53's fill, longer than the 10 s countdown). 4. Clears its Bed Wars snapshot record, then calls `QueueService.Join(player, "BedWars")` on the server (the call Queue_Request "Join" makes; the row names it as `transport`). 5. Waits up to QueueCountdown + `Harness.StartWaitSeconds` (25 s) for that queue's MatchStarted. 6. Records `source`, `botCount`, `realCount`, `inMatch`, `queueBotsMax` (the highest Bed Wars `Bots` any LobbySnapshot showed during the wait), `launchedAfter`, `activeBefore` and `hubBots`. 7. Closes the match, releases its bots, leaves the queue, restores the overrides and the hub count. Returns `{ ok, row }`. |
```

**A8. QueueService CHANGE, the launch (lines 450-451)**
Current:
```text
     - At zero: `picked` = up to MaxPlayers real players, first in first out. `bots = BotService.Acquire(min(q.Bots, MaxPlayers - #picked), mode.Id)`.
     - If `#picked + #bots < min` while not in Studio solo, release those bots, put the players back at the head of the queue, and return.
```
Replace with:
```text
     - At zero: `picked` = up to MaxPlayers real players, first in first out. `seats = BotService.LaunchFill(mode, #picked, q.Bots)` (Q1: the launch tops up to FillTo whatever the queue waited), then `bots = BotService.Acquire(min(seats, MaxPlayers - #picked), mode.Id)`.
     - If `#picked + #bots < min` (the server cap or the rig template left too few seats), release those bots, put the players back at the head of the queue, clear `EndsAt`, and return. Under Studio's solo minimum of 1 (AllowSoloInStudio, no realMinimums override) this never fires.
```

**A9. QueueService EDGE CASES (line 456)**
Current:
```text
  - A real player who joins a full queue lowers `q.Bots` on the next update (rule step 5): eviction.
```
Replace with:
```text
  - A real player who joins a full queue lowers `q.Bots` on the next update (rule step 5): eviction.
  - The countdown ends before FillAfterSeconds (two real players start it at once, or a fillAfter override longer than QueueCountdown): the launch still gets its seats from LaunchFill. The top-up sends no queue notice and never shows in the lobby, because `q.Bots` resets at launch; MatchService's start notice ("%d [BOT] players joined this match") names the count.
  - The MaxPlayers clamp applies on both paths: FillCount on each update and LaunchFill at launch (`MaxPlayers - #picked`).
```

**A10. Config row FillInStudio (line 520)**
Current:
```text
| Bots.FillInStudio | boolean | false | FillCount | Studio solo already starts at min 1; the harness turns fill on explicitly |
```
Replace with:
```text
| Bots.FillInStudio | boolean | true | FillCount (fillOn) | Studio queues fill like live, so a Studio queue plays the shipped path (Q1); for a solo match with no bots, `H("setFill", {enabled=false})` |
```

**A11. Config row FillAfterSeconds (line 522)**
Current:
```text
| Bots.FillAfterSeconds | number | 15 | FillCount | a lone player waits at most 15 s plus the countdown, inside the 60 s bounce window |
```
Replace with:
```text
| Bots.FillAfterSeconds | number | 8 | FillCount | game feel: how long a lone player waits before [BOT] seats show. The launch fills anyway (LaunchFill), so it no longer has to be shorter than QueueCountdown (10). A lone live player waits 8 s plus the 10 s countdown, about 18 s, inside the 60 s bounce window |
```

**A12. Existing System Interactions, Studio solo flow (line 588)**
Current:
```text
- **Studio solo flow.** It works as before, with no fill (min 1); only the Studio Win is no longer counted.
```
Replace with:
```text
- **Studio queue flow.** Since Q1 a Studio queue fills like live (FillInStudio true). A solo join reaches Studio's minimum of 1 and starts the 10 s countdown. FillCount shows FillTo - 1 [BOT] seats at 8 s, and the launch tops up to FillTo (LaunchFill), so a Studio Bed Wars queue starts with 3 bots. For a solo match with no bots, run `H("setFill", {enabled=false})` before the join and `H("setFill", {reset=true})` after. Either way the Studio Win is not counted (MinRealOpponentsForWin 1).
```

**A13. Build Order, new step 11 (line 604)**
Current:
```text
10. **Hand-off:** list the remote handlers touched (all 7) so the reviewer can hand-audit them (#21).
```
Replace with:
```text
10. **Hand-off:** list the remote handlers touched (all 7) so the reviewer can hand-audit them (#21).
11. **Q1 (2026-11-09, Part A; review PASS):** `BotService.LaunchFill`; `QueueService.launch` takes its seats from it; Config `Bots.FillInStudio` true and `Bots.FillAfterSeconds` 8; the harness gains C17's LAUNCH_CASES and `t128Queue` / C128. Proof: walkthrough steps 15 and 15b.
```

**A14. Walkthrough Goal (line 617)**
Current:
```text
Goal: prove every multi-participant server path with one real player plus bots: melee damage, kill credit, void-kill credit, bed shell rule, chest loot by a bot, Murder Mystery gold and both win paths, win conditions per mode, queue fill, and no bot data leakage.
```
Replace with:
```text
Goal: prove every multi-participant server path with one real player plus bots: melee damage, kill credit, void-kill credit, bed shell rule, chest loot by a bot, Murder Mystery gold and both win paths, win conditions per mode, queue fill, the queue launch fill (Q1: a queued match starts with its bots whatever it waited), and no bot data leakage.
```

**A15. Walkthrough Proof (line 618)**
Current:
```text
Proof: `ServerStorage.VoxelTest` attribute `ChecksPassed` expected 19 (and `ChecksFailed` 0) within 5 s of the last step. Read it with `execute_luau`, `datamodel_type: "Server"`: `return game.ServerStorage.VoxelTest:GetAttribute("ChecksPassed")`. The harness and MatchService write these values, and each is backed by `Check_C01`..`Check_C19`.
```
Replace with:
```text
Proof: `ServerStorage.VoxelTest` attribute `ChecksPassed` expected 20 (and `ChecksFailed` 0) within 5 s of the last step, in a session that runs only this walkthrough (`recount` counts every registered check that passed in the session, so other run sheets such as C126, C127 or MetaHarness's C20 and up add to it). Read it with `execute_luau`, `datamodel_type: "Server"`: `return game.ServerStorage.VoxelTest:GetAttribute("ChecksPassed")`. The harness and MatchService write these values, and each is backed by `Check_C01`..`Check_C19` and `Check_C128`, every one true.
```

**A16. Walkthrough Controls (line 621)**
Current:
```text
- Client-side attacks and queue joins use `execute_luau` (Client) calling `game.ReplicatedStorage.Remotes.<Name>:FireServer(...)`. This is the exact path Interact and Hud use; report it as a transport, like `InputHoldBegin`.
```
Replace with:
```text
- Client-side attacks and queue joins use `execute_luau` (Client) calling `game.ReplicatedStorage.Remotes.<Name>:FireServer(...)`. This is the exact path Interact and Hud use; report it as a transport, like `InputHoldBegin`.
- Step 15b's queue joins are made by the harness on the server (`QueueService.Join(player, "BedWars")` inside `t128Queue`, the call Queue_Request "Join" makes); each row names that transport. Each `t128Queue` call yields about 11-14 s (worst case about 31 s), so give its `execute_luau` call that long.
```

**A17. Walkthrough Hazards (line 625)**
Current:
```text
- `Workspace.Arenas.Arena<n>_SkyWars`, `_TNTRun`, `_Spleef`, `_BedWars`: void below. "Dying here is expected" in steps 4, 6, 10 and 11.
```
Replace with:
```text
- `Workspace.Arenas.Arena<n>_SkyWars`, `_TNTRun`, `_Spleef`, `_BedWars`: void below. "Dying here is expected" in steps 4, 6, 10 and 11.
- `Workspace.Arenas.Arena<n>_BedWars` in step 15b: the player is in a queue Bed Wars match with 3 full-brain bots only until the harness sees the match start and closes it; dying is not expected.
```

**A18. Step 15 (C17) and the new step 15b (C128) (lines 688-697)**
The new step is numbered 15b so that steps 16-18 keep their numbers. architecture-hub.md imports "steps 1-17" by number.
Current:
```text
15. Fill policy cases: `H("fillPolicy")`, then check **C17**. Expect `{passed = 9, failed = 0}` on these cases (FillAfterSeconds 15, live rules):
    - Duels, real 0, waited 99 → 0.
    - Duels, real 1, waited 5 → 0.
    - Duels, real 1, waited 16 → 1.
    - BedWars, real 1, waited 16 → 3.
    - BedWars, real 2, waited 16 → 2.
    - Duels, real 2, current 1 → 0 (eviction).
    - SkyWars, real 7, current 3 → 1 (MaxPlayers 8 eviction).
    - BedWars, real 1, waited 16, ActiveCount stubbed 15 → 1 (server cap).
    - MurderMystery, real 1, waited 16 → 4.
```
Replace with:
```text
15. Fill policy cases: `H("fillPolicy")`, then check **C17**. C17 runs two tables and passes only on both: FILL_CASES `{passed = 9, failed = 0}` and LAUNCH_CASES `{launchPassed = 10, launchFailed = 0}` (fill 9/0, launch 10/0).
    - FILL_CASES, through `BotService.FillCount` (FillAfterSeconds 8, live rules; waited 5 still gives 0 and waited 16 still fills):
      - Duels, real 0, waited 99 → 0.
      - Duels, real 1, waited 5 → 0.
      - Duels, real 1, waited 16 → 1.
      - BedWars, real 1, waited 16 → 3.
      - BedWars, real 2, waited 16 → 2.
      - Duels, real 2, current 1 → 0 (eviction).
      - SkyWars, real 7, current 3 → 1 (MaxPlayers 8 eviction).
      - BedWars, real 1, waited 16, ActiveCount stubbed 15 → 1 (server cap).
      - MurderMystery, real 1, waited 16 → 4.
    - LAUNCH_CASES, through `BotService.LaunchFill` (Q1: the seats a queue gets at launch, whatever it waited):
      - BedWars, real 2 → 2.
      - BedWars, real 1 → 3.
      - Duels, real 1 → 1.
      - Duels, real 2 → 0 (MaxPlayers 2).
      - MurderMystery, real 1 → 4.
      - SkyWars, real 7, current 3 → 1 (MaxPlayers 8 eviction).
      - BedWars, real 1, ActiveCount stubbed 15 → 1 (server cap).
      - BedWars, real 0 → 0 (never a bot-only match).
      - BedWars, real 2, fillAfter 15 → 2 (live v53's fill, which the 10 s countdown beats: launch still fills).
      - BedWars, real 1, fill off → 0 (Studio, StudioQueueBots 0).
15b. Queue launch fill (Q1), two real queue joins of the player into Bed Wars:
    - Controls: `H()` only. The harness makes each join on the server and names the transport in the row; no `character_navigation`, no client FireServer, no keys. Each call yields about 11-14 s (worst case about 31 s: 3 s hub wait, 25 s launch wait, 3 s hub wait).
    - `H("t128Queue", {case="default"})`: Studio's own Config (FillInStudio true, FillAfterSeconds 8). Expect `ok: true`, `row.source = "queue"`, `row.botCount = 3`, `row.inMatch = true` and `row.launchedAfter` about 10.
    - `H("t128Queue", {case="race"})`: overrides `{fillEnabled=true, fillAfter=15}`, live v53's fill against the 10 s countdown. Expect the same values and `row.queueBotsMax = 0`: no lobby snapshot showed a Bed Wars bot seat before the launch, so the run really raced.
    - Optional, a reading C128 does not judge: `H("t128Queue", {case="default", hubBots=2})`. Expect `row.botCount = 3` and `row.activeBefore = 2`.
    - Then check **C128**: for both judged runs, a Bed Wars match with `source="queue"`, the player in it and `BotCount = FillTo.BedWars - 1 = 3`; for race also `queueBotsMax = 0`. Both runs failed on the code before Q1 with `bots=0` at about 10.2-10.3 s, so a pass proves the fix.
    - Each run closes its own match and releases its bots, so step 16 need not wait for EndScreenTime.
```

**A19. Step 17, C19 (line 704)**
Current:
```text
17. Clean-up, `H("reset")`, then check **C19**: activeBots 0; `Workspace.VoxelBots` has 0 children; `ServerStorage.VoxelBots` holds only `RigTemplate`; `Workspace.Arenas` has no harness arena after EndScreenTime + 2 s.
```
Replace with:
```text
17. Clean-up, `H("reset")`, then check **C19**: activeBots 0; `Workspace.VoxelBots` has 0 children; `ServerStorage.VoxelBots` holds only `RigTemplate`; `Workspace.Arenas` has no harness arena (step 15b's Bed Wars arenas included) after EndScreenTime + 2 s.
```

**A20. Step 18, proof read (line 705)**
Current:
```text
18. Read the proof: `game.ServerStorage.VoxelTest:GetAttribute("ChecksPassed")` = 19 and `ChecksFailed` = 0. Stop play (`is_start: false`) and confirm `get_studio_state` = Edit.
```
Replace with:
```text
18. Read the proof: `game.ServerStorage.VoxelTest:GetAttribute("ChecksPassed")` = 20 and `ChecksFailed` = 0. Stop play (`is_start: false`) and confirm `get_studio_state` = Edit.
```

**A21. Abort if (line 709)**
Current:
```text
- `start` returns `ok: false`.
```
Replace with:
```text
- `start` returns `ok: false`.
- `t128Queue` returns `ok: false`, or `row.found = false` (no Bed Wars match launched within 25 s of the join): the queue launch is broken, not the player.
```

**A22. Risk Areas (line 732)**
Current:
```text
- **[LOW] Stats rule change:** Studio solo wins stop counting (MinRealOpponentsForWin 1). That is intended; the defaults are left to economy-designer in Phase 3.
```
Replace with:
```text
- **[LOW] Stats rule change:** Studio solo wins stop counting (MinRealOpponentsForWin 1). That is intended; the defaults are left to economy-designer in Phase 3.
- **[LOW] Studio queues now carry bots (Q1):** a run sheet that assumed a botless Studio queue now gets FillTo - 1 bots on full brains. GearHarness t125Match takes the queue path with bot @1, and its comments still say "botless" (Q1 review #3, a luau-scripter comment fix). For the old path, run it under `H("setFill", {enabled=false})`.
- **[LOW] Hub bots count as taken seats in the fill clamp (Q1 review #2):** on a live server holding 14 match bots and 2 hub bots, a lone player gets 0 seats and waits for a match to end. Ruled: fix after Part A with `fillFree()` (design in reports/v1/roblox-architect-q1-amendment.md).
```

**A23. WAITING ON AIDEN note, id 3 (line 746)**
Current:
```text
- id 3, studio_ui two-player test. Its server paths are now covered by C02-C17. What remains for a real second client is client-side knockback and hover seen across two clients, and live queue eviction by a real joiner.
```
Replace with:
```text
- id 3, studio_ui two-player test. Its server paths are now covered by C02-C17 and C128. What remains for a real second client is client-side knockback and hover seen across two clients, live queue eviction by a real joiner, and two real players launching a queue together with their bots (C128's race run is the Studio stand-in).
```

### Sibling document: architecture-hub.md (same stale rule; and step 15b falls inside its "steps 1-17" import)

**H1. Retention Design (line 82)**
Current:
```text
  - Bots fill in 15 s. Duels is tagged "Quick · good first match".
```
Replace with:
```text
  - Bots fill in 8 s and the match starts about 10 s later (Duels about 4 s later, because one bot fills it). Duels is tagged "Quick · good first match".
```

**H2. Proof (line 899)**
Current:
```text
Proof: `ServerStorage.VoxelTest` attribute `ChecksPassed` expected 37 (`ChecksFailed` 0) within 5 s of the last step. Read it with `execute_luau` (Server): `return game.ServerStorage.VoxelTest:GetAttribute("ChecksPassed")`. It is written by BotHarness `recount` over C01-C19 plus MetaHarness C20-C37.
```
Replace with:
```text
Proof: `ServerStorage.VoxelTest` attribute `ChecksPassed` expected 38 (`ChecksFailed` 0) within 5 s of the last step. Read it with `execute_luau` (Server): `return game.ServerStorage.VoxelTest:GetAttribute("ChecksPassed")`. It is written by BotHarness `recount` over C01-C19 and C128 plus MetaHarness C20-C37.
```

**H3. Steps import (line 912)**
Current:
```text
1-17. **Bots walkthrough steps 1-17, verbatim from architecture.md (C01-C19).**
```
Replace with:
```text
1-17. **Bots walkthrough steps 1-17 (15b included), verbatim from architecture.md (C01-C19 and C128).**
```

### Checked and left as written
- **architecture.md:**
  - Line 153: FillInStudio named as a switch; still true.
  - Line 155: the FillAfterSeconds rule; still true.
  - Line 381: a Studio solo match adds no Win; still true with bots.
  - Lines 506, 510, 512: Queue_Request, Lobby_Snapshot and the fill notice are unchanged.
  - Line 586: Queue.
  - Line 597: build step 3's solo starts predate bots; this is history.
  - Lines 683-687: C16 sets its own fill, and LaunchFill(Duels, 1, 1) = 1.
  - Line 714.
- **Other documents:** the slice regression gates that say "C01-C19 19/0" (architecture-gear.md 986, 1065-1066; architecture-fidelity.md 660, 682; architecture-hub.md 850) record past slices and stay as written.
- **Client:** the MetaUI copy "Bots fill in" carries no number, so no client change is needed.

### Ruling on review finding #2 (LOW, pre-existing, outside Part A)
**Decision: fix it later, not in Part A.**
- **Why fix it:** the fill clamp contradicts Acquire's own rule that hub bots give their seats to a real match first.
  - Take a live server holding 14 match bots and 2 hub bots. A lone player gets `free = 0`, so FillCount and LaunchFill both give 0.
  - His count stays 1, below min 2, so the countdown never starts until a match ends, which takes minutes. That is a first-session bounce, although Acquire would have handed him both hub seats.
  - It stays LOW because it needs 15 or more pooled bots on one server, which means four or five bot-filled matches at once.
- **Why later:**
  - The issue is pre-existing, and the reviewer confirms Q1 does not make it worse.
  - Part A's review PASS and its proofs are pinned to BotService djb2 4127709360. A FillCount change would reopen both.
  - Q1 hits every live queue with two real players. #2 needs a busy server. A LOW finding must not hold the live fix back.
- **Filing:** a `next_planned` item. It needs a small design, so by CLAUDE.md's bug-vs-feature rule it is a feature. Owner: luau-scripter, then luau-reviewer, then the runtime run (C17, C128), then mirror-gate. No further architect call is needed.
- **Design** (this refines the reviewer's `fillFree()` with a stub, so a pure C17 row can prove it):
  1. **Move `hubBotCount`.** In BotService, move `local function hubBotCount()` up into the Lifecycle section, after `pooledCount`. A Luau local is not visible above its declaration, so FillCount could not reach it where it is today. UpdateHubBots keeps calling it.
  2. **New override.** `Overrides` gains `hubCountStub: number?`, for the harness fillPolicy only: how many of `activeCountStub` are hub bots.
  3. **New local `fillFree(): number`.**
     - With `overrides.activeCountStub` set: `MaxBotsPerServer - activeCountStub + (hubCountStub or 0)`.
     - Otherwise: `MaxBotsPerServer - pooledCount() + hubBotCount()`.
  4. **FillCount** uses `local free = fillFree()` for both the StudioQueueBots branch and the final clamp. LaunchFill inherits it.
  5. **Unchanged:**
     - `ActiveCount()`, which `ping` and C128's `activeBefore` read.
     - UpdateHubBots' `free <= KeepFreeForFill` test, so hub bots still never take the last 6 seats.
     - Acquire, which already evicts hub bots when `room < count`.
  6. **Harness rows.**
     - FILL_CASES gains `{ mode = "BedWars", real = 1, waited = 16, current = 0, active = 16, hub = 2, expect = 2 }`.
     - LAUNCH_CASES gains `{ mode = "BedWars", real = 1, current = 0, active = 16, hub = 2, expect = 2 }`.
     - Both override builders pass `hubCountStub = c.hub`.
     - C17 then wants fill 10/0 and launch 11/0. Every existing row keeps its value, because an absent hub counts as 0.
  7. **Edge cases:**
     - Two queues can count the same hub seats. Launch's Acquire hands out what is left, and the existing put-back rule handles a short launch. This is the same over-promise behaviour as today.
     - After an eviction the hub loop sees `free <= KeepFreeForFill` and does not respawn, so there is no thrash.
     - In Studio, hub bots are off (InStudio false), so nothing changes. C128's `hubBots=2` run still gives 3: free is 16 instead of 14.
  8. **When built:** the Game Master updates step 15 to fill 10/0 and launch 11/0, and the fillPolicy row to 10 and 11 rows. Not now.

## Script Modifications
These are already built and reviewed PASS. Recorded here for the contract.
- **BotService:**
  - CURRENTLY: FillCount only.
  - CHANGE: `LaunchFill` after FillCount; the header comment names both.
  - READS: Config.Bots through FillCount.
  - EDGE CASES: `math.huge` passes every finite fillAfter override.
- **QueueService:**
  - CURRENTLY: launch acquired `min(q.Bots, MaxPlayers - #picked)`.
  - CHANGE: `seats = LaunchFill(mode, #picked, q.Bots)`, then `Acquire(min(seats, MaxPlayers - #picked))`. The put-back and reset paths are unchanged.
  - EDGE CASES: as A9.
- **Config:** FillInStudio false → true. FillAfterSeconds 15 → 8, with the game-feel comment.
- **BotHarness:**
  - C17 adds LAUNCH_CASES, and fillPolicy returns the `launch*` fields.
  - New `t128Queue` and C128, and `CHECK_IDS` gains C128.
  - Open LOW (review #1, at the next touch): wrap t128Queue in a pcall and close a stray launch. That adds row fields `strayClosed` and `error`, and a run that throws returns `ok: false`. Step 15b's expectations already cover this.
- **GearHarness:** comment-only fix (review #3), luau-scripter, at the next touch.
- **Follow-up (not Part A):** BotService `fillFree()`, per the ruling above.

## Data Flow and Config (changed rows only)
- No remote is added or changed.
- Lobby_Snapshot `Bots` stays FillCount's seat count. The launch top-up never shows in it.
- Config: only the FillInStudio and FillAfterSeconds rows change (A10, A11). No new keys. The follow-up's `hubCountStub` is a harness override, not Config.

## Existing System Interactions
- **MatchService.Start:** its start notice names the bot count, so the top-up stays honestly labelled.
- **Acquire:** evicts hub bots when seats are short (live only).
- **Live lone player:** bots at 8 s, then the 10 s countdown, about 18 s in total. Duels takes 8 + 4 s because it reaches MaxPlayers.
- **Two live players in Bed Wars:** 2 bots at launch.
- **Harness flows (reviewer-traced):**
  - TrainingProbe runHub leaves the Duels queue at about 4.2 s, before the 8 s fill.
  - C74 t74After and WorldHarness are unaffected.
  - C16 uses its own overrides.
  - t125Match now takes the queue path with 3 full-brain bots. It is a run-sheet risk (A22); use setFill `{enabled=false}` if it proves flaky.

## Build Order
1. The Game Master applies A1-A23 to architecture.md and H1-H3 to architecture-hub.md. This is document only.
2. The post-fix runtime proof, unless it is already on file: the walkthrough below, then the reviewer's regression list:
   - t125Match, C08, C09, C10, C127, C63, C74, C18
   - `H("reset")`, then C19
   - `get_console_output`
3. luau-scripter, at the next touch: review #1 (t128Queue pcall) and review #3 (GearHarness comments).
4. The `next_planned` follow-up: review #2 (`fillFree`), as designed above.

## Part Budget impact
| Zone or agent | Parts | Notes |
|---|---|---|
| Static world | 0 | no change |
| Runtime bots | 0 | MaxBotsPerServer 16 unchanged; Studio queues now spawn bots inside the same cap |
Total 272 runtime peak, unchanged.

## PLAY-TEST WALKTHROUGH
Goal: prove a queued match launches with its bots whatever it waited (Q1), without regressing queue fill.
Proof:
- `ServerStorage.VoxelTest` attributes `Check_C17` and `Check_C128`, read with `execute_luau`, `datamodel_type: "Server"`: `local f = game.ServerStorage.VoxelTest return f:GetAttribute("Check_C17"), f:GetAttribute("Check_C128")`.
- Expected `true, true` within 5 s of the last step.
- Run it in a fresh play session. Under B2, a check keeps an earlier pass from the same session.
- Written by `ServerStorage.VoxelTest.BotHarness`.
Controls:
- `H(cmd, args)` means `execute_luau` (Server) returning `game:GetService("ServerStorage").VoxelTest.HarnessCall:Invoke(cmd, args)`.
- The C128 joins are server-side inside `t128Queue`, and each row names that transport.
- C16's join is the client path: `Queue_Request:FireServer("Join", "Duels")`.
- No keys are needed.
Hazards per zone:
- `Workspace.Arenas.Arena<n>_BedWars`: briefly in a 3-bot match during steps 3-5; dying is not expected.
- `Workspace.Arenas.Arena<n>_Duels`: dying is not expected.
- `Workspace.Map`: none.
Steps:
1. `start_stop_play is_start: true`. Spawn at `Workspace.Map.SpawnPad.SpawnLocation`. `H("ping")`: expect `ok: true`, `templateReady: true`, `activeBots: 0`.
2. `H("check", {id="C17"})`: expect `pass: true`, with evidence `fill passed=9 failed=0 launch passed=10 failed=0 launch failed=[]`.
3. `H("t128Queue", {case="default"})`: expect `row.source="queue"`, `row.botCount=3`, `row.inMatch=true`, `row.launchedAfter` about 10.
4. `H("t128Queue", {case="race"})`: expect the same values plus `row.queueBotsMax=0`.
5. Optional: `H("t128Queue", {case="default", hubBots=2})`. Expect `row.botCount=3` and `row.activeBefore=2`; C128 does not judge it.
6. `H("check", {id="C128"})`: expect `pass: true`, with evidence `want source=queue bots=3; default source=queue bots=3 ... | race source=queue bots=3 ... queueBotsMax=0 ...; failed=[]`.
7. C16 regression, as architecture.md step 14:
   - `H("setFill", {enabled=true, fillAfter=3, realMinimums=true})`.
   - Client fires Join Duels.
   - Check C16.
   - `H("stop", {})`, then `H("setFill", {reset=true})`.
8. `H("reset")`, then check C19: no harness arena and no bot is left.
9. Read the proof. Stop play (`is_start: false`) and confirm `get_studio_state` = Edit.
Abort if:
- `HarnessCall` is missing, or `ping` shows `templateReady: false`.
- `t128Queue` returns `ok: false` or `row.found = false`.
- The Output shows `[Bots] brain error`.

## Risk Areas
- **[LOW] Studio queues carry bots now:** a run sheet that assumed botless queues changes path. Mitigation: A22, plus setFill `{enabled=false}` for the old path.
- **[LOW] Hub seats in the fill clamp (review #2):** a busy live server can starve a lone player. Mitigation: the follow-up `fillFree()`, filed in `next_planned`.
- **[LOW] Coupling between the two documents:** architecture-hub.md imports bots steps by number. Mitigation: the new step is numbered 15b, and H2 and H3 update the hub proof to 38.
- **[LOW] Unproven solo:** two real clients launching together. Mitigation: C17 LAUNCH_CASES plus the C128 race run; it stays on waiting id 3.

## WAITING ON AIDEN
- None

No new gate. Part A's live publish is already the reviewer's `live_publish` ask (reports/v1/luau-reviewer-q1-bots.md), which the Game Master records. The review #2 follow-up raises its own ask when it ships. Ids 1 and 3 are unchanged in substance; id 3's server coverage now includes C128.

ARCHITECTURE COMPLETE