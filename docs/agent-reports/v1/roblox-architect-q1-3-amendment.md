# VOXELWARS BOTS — Architecture Document
Cycle: voxelwars Part A, Q1-3 contract amendment (TYPE C, amendment only — do not redesign anything) | Studio: not provided (I make no Studio calls) | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-q1-3-amendment.md (the Game Master files it)
Architecture: T-Interactive/games/voxelwars/architecture.md (named in the Task; on disk, 777 lines), plus its sibling architecture-hub.md, which imports the bots walkthrough by step number. Before state: src-mirror at 0d2103cb. After state: the working-tree mirror (BotNav 449 lines, Config 2368, Brains.BedWars 262, BotHarness 2982), whose line numbers match luau-reviewer-q1-3-r2.md | Task: amend architecture.md so its contract matches the Q1-3 bot stuck fix now in Studio and reviewed PASS (play proof pending), plus Q1-4; exact old → new text per location; C129 walkthrough step, proof counts, check id list, decisions line (shortened echo)
Task type: C-SYSTEMIC | Genre: VoxelWars (existing game, voxel PvP minigames; Aiden's Hypixel-style minigame network)
Feature: Q1-3 bot stuck rule and Q1-4 harness stop fallback (contract amendment)
HOOK: Six classic voxel minigames in one lobby, and a match always starts: clearly tagged [BOT]s fill any empty seat, and they play by the same server rules as you.
ORIGINALITY CHECK: RISK
Originality source: carried from cycle voxelwars v1 feature design 1
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 272 (hard limit 3000; actual before this cycle: not re-counted, because this amendment only changes the document; it adds 0 parts)

## Overview
Q1-3 replaced the bots' velocity stuck rule with a displacement rule: after a set number of jumps the bot sidesteps. Bed Wars Collect falls back to a path, and the harness gains C129. Q1-4 gives the harness `stop` a fallback for when no harness match is open. architecture.md still describes the old rule and lists `Bots.StuckSpeed`, a key that no longer exists, so a playtester Test 6 manifest built from the doc would fail (buglist Q1-8). The passages below bring the contract back in line with the code and add C129 as step 15c.
- The originality verdict stays RISK, carried from feature design 1. The cause is game-level metadata, owned by the Game Master and Aiden. This amendment changes no loop, metadata or place structure.
- I found one counting error the Q1 amendment left in architecture-hub.md (H1-H5 below). Since Q1, the hub proof has read one check short.

## Feature Scope
- **Flavour:** C-SYSTEMIC, document only.
- **Agents needed:** none for this amendment; the Game Master pastes the text. luau-scripter built Q1-3 and Q1-4 (luau-scripter-q1-3.md, -q1-3-fix1.md), and luau-reviewer gave round 2 PASS (luau-reviewer-q1-3-r2.md).
- **World changes:** none.
- **Current actuals:** 127 scripts. Q1-3 changes 4 of them and adds none: BotNav (449 lines, djb2 2205971747), Config (2368, 2124031413), Brains.BedWars (262, 3769280151), BotHarness (2982, 3048699337). No remote is added or changed.

## Feature Design

### What the contract now says (Q1-3, Q1-4)
- **Stuck rule:** a bot is stuck when it moves less than `StuckMoveStuds` (1) across the ground in `StuckSeconds` (0.6) while still farther than `ArriveDistance` (2) from its goal. Then it jumps. After `StuckJumps` (2) jumps it sidesteps `StuckSidestepCells` (1) standable block for `StuckSidestepSeconds` (0.6). With no standable side, it jumps again.
- **Collect:** after `MoveTimeoutSeconds`, Bed Wars Collect walks the rest of the way to the generator by `PathTo`.
- **C129:** `t129Rule`, then `t129Stuck` with the velocity control first, then three live walks, then `check C129`.
- **Q1-4:** `stop` with no `matchId` closes the player's own match when no harness match is open.
- **Proof counts:** architecture.md 20 → 21. architecture-hub.md 38 → 39 in revision 2's body, and 40 with revision 3's C38.

### Amendments to architecture.md (apply in order; each Current block is verbatim and unique)

**A1. Feature Scope, CPU bound (line 55)**
Current:
```text
  - Pathfinding at most 6 computes per second server-wide; only Murder Mystery uses it.
```
Replace with:
```text
  - Pathfinding at most 6 computes per second server-wide. Murder Mystery uses it, and Bed Wars Collect after a MoveTo timeout (Q1-3).
```

**A2. BotNav, MoveTo and Stop (lines 176-180)**
Current:
```text
- `MoveTo(bot, worldPos: Vector3)`:
  - Calls `Humanoid:MoveTo`.
  - Stuck detection: moving but horizontal speed below `StuckSpeed` for `StuckSeconds` → `Humanoid.Jump = true`.
  - After `MoveTimeoutSeconds` it sets `Brain.Stuck = true` so the brain picks a new goal.
- `Stop(bot)`.
```
Replace with:
```text
- `MoveTo(bot, worldPos: Vector3)`:
  - Calls `Humanoid:MoveTo`. A new goal (more than 1 stud from the last) restarts the timeout clock (`MoveStarted`), clears `Brain.Stuck` and drops any sidestep.
  - Stuck detection (Q1-3, `unstick`) judges how far the root really went, not its velocity. Farther than `ArriveDistance` from the goal and under `StuckMoveStuds` across the ground in `StuckSeconds` → `Humanoid.Jump = true`.
    - Why not velocity: a Bed Wars bot pressed against its own bed read 3.07-3.22 studs/s of `AssemblyLinearVelocity` while it did not move (C10 seed 7), so the old rule (`StuckSpeed` 1.5, removed) never fired.
    - The window restarts after a gap in MoveTo calls longer than `StuckSeconds` (the brain paused or did something else), on arriving within `ArriveDistance`, and on `Stop`. Getting more than `StuckMoveStuds` from the window's start opens a new window and resets the jump count.
    - After `StuckJumps` jumps that did not free it, it sidesteps instead: `StuckSidestepCells` whole blocks along the grid axis most square to its way, to the StandPos of the last one, for `StuckSidestepSeconds`. Then it heads for the goal again, and the next stuck starts with a jump.
    - It sidesteps only when it stands on a voxel and every cell the step crosses is standable: a voxel with ceil(`PathAgentHeight` / BLOCK) = 2 free cells above it. It tries the side it stepped to last first, then the other. With no standable side (a one-block bridge, an island edge, a hole on the way, the hub, which has no voxels, or in the air) it jumps again, so a bot never steps over air.
    - Its state is per life, in `bot.Brain`: `StuckFrom`, `StuckSince`, `StuckJumps`, `MoveCalledAt`, `SidestepTo`, `SidestepUntil`, `SidestepSide`. No yield, no raycast.
  - After `MoveTimeoutSeconds` it sets `Brain.Stuck = true` so the brain picks a new goal. The clock runs from the goal's start, so jumps and sidesteps count against it.
- `Stop(bot)`: acts once (repeated calls do nothing, so knockback is never undone). Clears the goal, the stuck window and any sidestep, then `Humanoid:MoveTo(root.Position)`.
```

**A3. Brains.BedWars, Collect (line 238)**
Current:
```text
  1. `Collect`: stand on the team's own Iron generator, the nearest `match.Data.Generators` entry with Resource "Iron" to `team.Data.Spawn`, until `Iron >= WoolIronCost * WoolPurchases` (12).
```
Replace with:
```text
  1. `Collect`: stand on the team's own Iron generator, the nearest `match.Data.Generators` entry with Resource "Iron" to `team.Data.Spawn`, until `Iron >= WoolIronCost * WoolPurchases` (12).
     - It walks there with `BotNav.MoveTo` and stops within `GENERATOR_REACH` (`Modes.BedWars.GeneratorPickupRadius * 0.5` = 2.25 studs).
     - When MoveTo flags `Brain.Stuck` (after `MoveTimeoutSeconds`), Collect clears the flag, sets `Brain.CollectByPath` and walks the rest by `BotNav.PathTo`. Within `GENERATOR_REACH` it clears `CollectByPath` (Q1-3).
```

**A4. Harness command table, `check` row (line 322)**
Current:
```text
| `check` | `id` ("C01".."C19" and "C128"), `matchId?` | Evaluates that check against the recorded log (table under PLAY-TEST WALKTHROUGH). Sets attribute `Check_<id>: boolean` on `ServerStorage.VoxelTest`, recomputes `ChecksPassed: number` and `ChecksFailed: number`. Returns `{ id, pass, evidence }`. |
```
Replace with:
```text
| `check` | `id` ("C01".."C19", "C128" and "C129"), `matchId?` | Evaluates that check against the recorded log (table under PLAY-TEST WALKTHROUGH). Sets attribute `Check_<id>: boolean` on `ServerStorage.VoxelTest`, recomputes `ChecksPassed: number` and `ChecksFailed: number`. Returns `{ id, pass, evidence }`. |
```

**A5. Harness command table, new `t129Rule` and `t129Stuck` rows and the `stop` row (line 326)**
Current:
```text
| `stop` | `matchId` | `MatchService.Close(match)` |
```
Replace with:
```text
| `t129Rule` | none | C129's rule cases (Q1-3), with no match and no world. 1. Clones a pair of stand-in rigs per case (`BotService.CloneRig`: root anchored, nothing collides, never parented to Workspace) at Y 1000, where no voxel record is, so the live rule can only jump. 2. For 3 s, every `TickInterval`, sets both roots' position and velocity from the case, then calls live `BotNav.MoveTo` on one and the harness's copy of the old velocity rule (`t129LegacyStep`, StuckSpeed 1.5) on the other, and records when each sets `Humanoid.Jump`. 3. The cases (velocity read, real motion → the first live jump): pressed (3.1, still → within 1.0 s), stalled (1.1, still → within 1.0 s), walking (14, 14 studs/s → none), bridging (8, 8 studs/s → none), arrived (0, still, 1.5 studs from the goal → none), resumed (0, still, no MoveTo call from 0.4 to 1.4 s → between 1.9 and 2.4 s), stopped (0, still, `BotNav.Stop` at 0.4 s → between 0.9 and 1.4 s). 4. `controlHeld` is true when the copied rule did not jump on pressed while the read-back velocity was at least 1.5. 5. Destroys every stand-in, even after an error. Returns `{ ok, rules = { seq, cases = { [name] = { expect, liveJumps, legacyJumps, sidestep, readBack, pass } }, pass, controlHeld, error }, error }`. |
| `t129Stuck` | `rule` ("live" default, or "velocity"), `fixture` ("pressed" default, "spawn" or "wall"), `seed` (default 7), `gap` (default 0.32), `lateral` (default 0) | One C129 walk (Q1-3). 1. `start` {mode "BedWars", bots 1, brains "idle", seed}: the player and one idle bot. 2. Finds the bot's home Iron generator and its bed cell nearest its spawn, as Brains.BedWars picks them. 3. Places the bot with PivotTo, facing the generator. pressed = centred on that bed cell's line, `gap` studs short of its near face and `lateral` studs across (where Bot_18 stood on C10 seed 7). spawn = at its team spawn. wall = pressed, with Wool set on the bed cell's local layers 2 and 3 (9 studs with the bed, too tall to jump, so only a sidestep gets round). Waits 0.5 s to settle. 4. live: `SetCommand(bot, nil)` hands the bot to its Bed Wars brain (Collect walks it through BotNav.MoveTo). velocity, the control: the bot stays Idle and the harness walks it with `humanoid:MoveTo` every `TickInterval` under the copied old rule. 5. Samples the root every Heartbeat for the fixture's bound (pressed 6 s, spawn 6 s, wall 12 s). It reaches when the root is past the bed and within GENERATOR_REACH (2.25 studs) of the generator. 6. Records `reached`, `reachedAfter`, `passedBed`, `bedOnWay`, `stalledFrames`, `stalledSpeed` (the velocity range read on frames where the root did not move), `jumps`, `sidesteps`, `longestStill`, `genDistance`, `phase`, `alive` and `transport`. 7. Closes the match and releases the bot. The walk and its clean-up each run inside a pcall; a throw sets `row.error`, which fails C129. Every row is kept for C129 until the play session ends (`reset` does not clear them). Returns `{ ok, row, error }`; a bad `rule` or `fixture` returns `{ ok = false, error }`. |
| `stop` | `matchId?` | `MatchService.Close(match)`. 1. A `matchId` that names a match: that match. 2. Otherwise the last harness match. 3. Q1-4: with no `matchId`, when there is no last harness match or it is already closed, the player's current match (`Players:GetPlayers()[1]`, C01's one player), so step 14's `H("stop", {})` closes C16's queue Duels. Returns `{ ok, matchId }`, or `{ ok = false, error = "no match" }`. |
```

**A6. Config rows, StuckSpeed through PathAgentHeight (lines 552-556)**
Current:
```text
| Bots.StuckSpeed | number | 1.5 | BotNav.MoveTo | studs/s below which a moving bot counts as stuck |
| Bots.StuckSeconds | number | 0.6 | MoveTo | jump over 1-block steps (JumpHeight 4.3) |
| Bots.MoveTimeoutSeconds | number | 4 | MoveTo | give up and re-pick a goal |
| Bots.PathAgentRadius | number | 2 | BotNav.PathTo | R15 width |
| Bots.PathAgentHeight | number | 5 | PathTo | R15 height |
```
Replace with:
```text
| Bots.StuckMoveStuds | number | 1 | BotNav.MoveTo (unstick) | flat studs a walking bot must cover in StuckSeconds, or it counts as stuck (Q1-3). It replaced the velocity rule (StuckSpeed 1.5, removed): a root pressed still against its bed read 3.07-3.22 studs/s. A walking bot covers 2.8 studs per 0.2 s tick (1.6 bridging), well over 1 |
| Bots.StuckSeconds | number | 0.6 | MoveTo (unstick) | the stuck window, and the longest gap between MoveTo calls that keeps it open; short enough to hop a 1-block step (JumpHeight 4.3) without a visible stall |
| Bots.StuckJumps | number | 2 | MoveTo (unstick) | jumps in a row that did not free a stuck bot before it sidesteps; most stalls are a 1-block step that a jump clears |
| Bots.StuckSidestepCells | number | 1 | MoveTo (sidestepTarget) | whole blocks a sidestep goes, across the bot's way; every crossed cell must be standable, so a bot never steps over air |
| Bots.StuckSidestepSeconds | number | 0.6 | MoveTo | how long a sidestep walks before the bot heads for its goal again; one block (3 studs) takes 0.2-0.4 s at WalkSpeed 14 or BridgeWalkSpeed 8 |
| Bots.MoveTimeoutSeconds | number | 4 | MoveTo | give up and re-pick a goal (`Brain.Stuck`); jumps and sidesteps count against it; Bed Wars Collect then paths round (Q1-3) |
| Bots.ArriveDistance | number | 2 | MoveTo, Commands, TNTRun, MurderMystery and Hub brains, HubWalks | studs from a goal that count as arrived: no stuck jump and no timeout there (an existing row this table had missed; the Q1-3 rule reads it) |
| Bots.PathAgentRadius | number | 2 | BotNav.PathTo | R15 width |
| Bots.PathAgentHeight | number | 5 | PathTo, BotNav standable | R15 height; a standable block needs ceil(5 / BLOCK 3) = 2 free cells above it (Q1-3 sidestep) |
```

**A7. Config row Bots.Harness (line 565). Not part of Q1-3: the Q1 amendment named `Harness.LobbyWaitSeconds` in the t128Queue row but never added it to this row, and step 15c's timing reads it.**
Current:
```text
| Bots.Harness | table | `{ LogLimit = 200, ReportEntries = 50, StartWaitSeconds = 15 }` | BotHarness | bounded memory; Invoke returns in time |
```
Replace with:
```text
| Bots.Harness | table | `{ LogLimit = 200, ReportEntries = 50, StartWaitSeconds = 15, LobbyWaitSeconds = 3 }` | BotHarness | bounded memory; Invoke returns in time; LobbyWaitSeconds is how long `start`, `t128Queue` and `t129Stuck` wait for the player to reach the hub |
```

**A8. Existing System Interactions, new bot-movement bullet (before line 593)**
Current:
```text
- **remote-audit (#21).** Still blind to Net.Get handlers, so luau-reviewer hand-audits the changed Combat_Attack and the five handlers whose bodies moved into the extracted functions.
```
Replace with:
```text
- **Bot movement (Q1-3).** Every `BotNav.MoveTo` caller gets the displacement rule: the mode brains, Commands, the Hub brain and Training, plus BotNav's own BridgeStep, Travel and PathTo (21 call sites, checked in reports/v1/luau-reviewer-q1-3-r2.md).
  - A walking bot covers 2.8 studs per 0.2 s tick (1.6 bridging), over `StuckMoveStuds` 1, so it never trips the rule.
  - These restart the window, so no bot jumps the moment it resumes: a pause, the Idle command, a Stop (Murder Mystery, Spleef, between bridge placements) and a melee stand (Common.Fight faces instead of walking inside AttackRange × 0.6). Knockback moves the root more than 1 stud, which opens a new window.
  - The `Brain.Stuck` readers (TNTRun, MurderMystery, Hub, Bed Wars Bridge) are unchanged; Bed Wars Collect is the new one. A `Brain.Stuck` left over from Buy or Bridge can start the next Collect on PathTo: one path compute, the same outcome.
  - PathTo calls MoveTo per waypoint, so a path walk still jumps and sidesteps. With no path it falls back to MoveTo, so the Collect fallback never leaves a bot standing.
- **remote-audit (#21).** Still blind to Net.Get handlers, so luau-reviewer hand-audits the changed Combat_Attack and the five handlers whose bodies moved into the extracted functions.
```

**A9. Build Order, new step 12 (line 609)**
Current:
```text
11. **Q1 (2026-11-09, Part A; review PASS):** `BotService.LaunchFill`; `QueueService.launch` takes its seats from it; Config `Bots.FillInStudio` true and `Bots.FillAfterSeconds` 8; the harness gains C17's LAUNCH_CASES and `t128Queue` / C128. Proof: walkthrough steps 15 and 15b.
```
Replace with:
```text
11. **Q1 (2026-11-09, Part A; review PASS):** `BotService.LaunchFill`; `QueueService.launch` takes its seats from it; Config `Bots.FillInStudio` true and `Bots.FillAfterSeconds` 8; the harness gains C17's LAUNCH_CASES and `t128Queue` / C128. Proof: walkthrough steps 15 and 15b.
12. **Q1-3 and Q1-4 (2026-11-10, Part A; review round 2 PASS; play proof pending):** BotNav `standable`, `sidestepTarget` and `unstick` (the displacement stuck rule: jumps, then a sidestep); `Stop` clears the stuck window and any sidestep; Config drops `Bots.StuckSpeed` and adds `StuckMoveStuds`, `StuckJumps`, `StuckSidestepCells` and `StuckSidestepSeconds`; Brains.BedWars Collect falls back to `PathTo` on `Brain.Stuck`; the harness gains `t129Rule`, `t129Stuck` and C129, and `stop` with no matchId falls back to the player's own match (Q1-4). Proof: walkthrough step 15c, then the regression run (steps 1-18 with C10 on seeds 7 and 11; architecture-arenas.md's C124 in its own session). No publish before it.
```

**A10. Walkthrough Goal (line 622)**
Current:
```text
Goal: prove every multi-participant server path with one real player plus bots: melee damage, kill credit, void-kill credit, bed shell rule, chest loot by a bot, Murder Mystery gold and both win paths, win conditions per mode, queue fill, the queue launch fill (Q1: a queued match starts with its bots whatever it waited), and no bot data leakage.
```
Replace with:
```text
Goal: prove every multi-participant server path with one real player plus bots: melee damage, kill credit, void-kill credit, bed shell rule, chest loot by a bot, Murder Mystery gold and both win paths, win conditions per mode, queue fill, the queue launch fill (Q1: a queued match starts with its bots whatever it waited), a stuck bot walking free (Q1-3: a bot pressed against a block jumps, then sidesteps), and no bot data leakage.
```

**A11. Walkthrough Proof (line 623)**
Current:
```text
Proof: `ServerStorage.VoxelTest` attribute `ChecksPassed` expected 20 (and `ChecksFailed` 0) within 5 s of the last step, in a session that runs only this walkthrough (`recount` counts every registered check that passed in the session, so other run sheets such as C126, C127 or MetaHarness's C20 and up add to it). Read it with `execute_luau`, `datamodel_type: "Server"`: `return game.ServerStorage.VoxelTest:GetAttribute("ChecksPassed")`. The harness and MatchService write these values, and each is backed by `Check_C01`..`Check_C19` and `Check_C128`, every one true.
```
Replace with:
```text
Proof: `ServerStorage.VoxelTest` attribute `ChecksPassed` expected 21 (and `ChecksFailed` 0) within 5 s of the last step, in a session that runs only this walkthrough (`recount` counts every registered check that passed in the session, so other run sheets such as C126, C127 or MetaHarness's C20 and up add to it). Read it with `execute_luau`, `datamodel_type: "Server"`: `return game.ServerStorage.VoxelTest:GetAttribute("ChecksPassed")`. The harness and MatchService write these values, and each is backed by `Check_C01`..`Check_C19`, `Check_C128` and `Check_C129`, every one true.
```

**A12. Walkthrough Controls (line 627)**
Current:
```text
- Step 15b's queue joins are made by the harness on the server (`QueueService.Join(player, "BedWars")` inside `t128Queue`, the call Queue_Request "Join" makes); each row names that transport. Each `t128Queue` call yields about 11-14 s (worst case about 31 s), so give its `execute_luau` call that long.
```
Replace with:
```text
- Step 15b's queue joins are made by the harness on the server (`QueueService.Join(player, "BedWars")` inside `t128Queue`, the call Queue_Request "Join" makes); each row names that transport. Each `t128Queue` call yields about 11-14 s (worst case about 31 s), so give its `execute_luau` call that long.
- Step 15c's walks are also made on the server: `t129Rule` runs on stand-ins outside Workspace, and each `t129Stuck` starts its own harness Bed Wars and places the bot with PivotTo. Each `t129Stuck` row names its transport. `t129Rule` yields about 3-4 s. Each `t129Stuck` yields about 10-20 s, at worst about 25 s, or about 31 s for wall (3 s lobby wait, 15 s start wait, 0.5 s settle, then its 6 s or 12 s bound). Give each `execute_luau` call that long.
```

**A13. Walkthrough Hazards (line 632)**
Current:
```text
- `Workspace.Arenas.Arena<n>_BedWars` in step 15b: the player is in a queue Bed Wars match with 3 full-brain bots only until the harness sees the match start and closes it; dying is not expected.
```
Replace with:
```text
- `Workspace.Arenas.Arena<n>_BedWars` in step 15b: the player is in a queue Bed Wars match with 3 full-brain bots only until the harness sees the match start and closes it; dying is not expected.
- `Workspace.Arenas.Arena<n>_BedWars` in step 15c: a harness Bed Wars with one bot, which walks only on its own island toward its own generator; the player stays idle at its spawn; dying is not expected.
```

**A14. Step 14, the Q1-4 stop (line 694)**
Current:
```text
    - Then `H("stop", {})` and `H("setFill", {reset=true})`.
```
Replace with:
```text
    - Then `H("stop", {})` and `H("setFill", {reset=true})`. C16's match is a queue match, not a harness match, so `stop` falls back to the player's own match and closes the queue Duels (Q1-4). Expect `ok: true` with that `matchId`.
```

**A15. New step 15c (C129), after step 15b's last bullet (line 723)**
The new step is numbered 15c, so steps 16-18 keep their numbers. architecture-hub.md imports "steps 1-17" by number.
Current:
```text
    - Each run closes its own match and releases its bots, so step 16 need not wait for EndScreenTime.
```
Replace with:
```text
    - Each run closes its own match and releases its bots, so step 16 need not wait for EndScreenTime.
15c. Stuck bot walks free (Q1-3): a Bed Wars bot pressed against its own bed (C10 seed 7's Bot_18), walked once by a copy of the old rule and three times by the live rule:
    - Controls: `H()` only. The harness starts each Bed Wars itself (the player and 1 idle bot), places the bot with PivotTo and names the transport in each `t129Stuck` row. No `character_navigation`, no client FireServer, no keys. The player stays idle at its own spawn. For timings, see Controls.
    - Order matters. C129 judges the session's first `t129Stuck` walk as the control, and `reset` does not clear the walks. So run this step in a session where no `t129Stuck` call has run yet (none of steps 1-15b makes one). The seq numbers below hold when `t129Rule` runs once, first.
    - `H("t129Rule")` runs stand-in rigs through live `BotNav.MoveTo` and through the harness's copy of the old velocity rule, side by side. Expect `ok: true`, `rules.pass = true` and `rules.controlHeld = true`.
      - Live rule: pressed and stalled jump within 1.0 s. Walking, bridging and arrived never jump. Resumed first jumps between 1.9 and 2.4 s, stopped between 0.9 and 1.4 s.
      - Copied rule on pressed: no jump (`legacyJumps = []`) while `readBack` is at least 1.5. That is the old rule's blind spot.
    - `H("t129Stuck", {rule="velocity"})` is the control and runs FIRST. The bot stays Idle, and the harness walks it toward its generator with `humanoid:MoveTo` under the copied old rule (StuckSpeed 1.5). Expect `ok: true` and `row.reached = false` after the 6 s bound. `row.stalledSpeed` shows the velocity the old rule trusted; on C10 seed 7 it read 3.07-3.22 studs/s on a root that did not move.
      - This control is the harness's copy of the old rule, not the old BotNav source. The control on the old source itself was never run, because Studio already held the new BotNav when C129 first could run. luau-reviewer checked the copy against the old `MoveTo` (reports/v1/luau-reviewer-q1-3-r2.md).
      - If the control reaches, C129 fails closed. File that for luau-scripter (the fixture's `gap` or `lateral`); it is not a game fault.
    - `H("t129Stuck", {})` (live, pressed): the bot's own Bed Wars brain walks it (Collect, BotNav.MoveTo). Expect `ok: true`, `row.reached = true` and `row.reachedAfter` at most 6.
    - `H("t129Stuck", {fixture="spawn"})`: the same walk from its team spawn. Expect `row.reached = true` within 6 s.
    - `H("t129Stuck", {fixture="wall"})`: pressed, with Wool on the two cells above the bed cell, 9 studs, too tall to jump. Expect `row.reached = true` within 12 s. `row.sidesteps` is usually at least 1, but C129 does not judge the count.
    - Then check **C129**. All of these must hold:
      - Every `t129Rule` case passes and the control held.
      - The first walk is the velocity control on pressed, with `reached = false` and no error.
      - Every live walk after it reached within its bound, with no error.
      - There is at least one live pressed walk.
      - Expected evidence: `<case> live=[...] velocity=[...]` for each rule case, then `#2 velocity pressed reached=false ... | #3 live pressed reached=true ... | #4 live spawn reached=true ... | #5 live wall reached=true ...; failed=[]`.
    - Each walk closes its own Bed Wars and releases its bot, so step 16 need not wait.
```

**A16. Step 17, C19 (line 730)**
Current:
```text
17. Clean-up, `H("reset")`, then check **C19**: activeBots 0; `Workspace.VoxelBots` has 0 children; `ServerStorage.VoxelBots` holds only `RigTemplate`; `Workspace.Arenas` has no harness arena (step 15b's Bed Wars arenas included) after EndScreenTime + 2 s.
```
Replace with:
```text
17. Clean-up, `H("reset")`, then check **C19**: activeBots 0; `Workspace.VoxelBots` has 0 children; `ServerStorage.VoxelBots` holds only `RigTemplate`; `Workspace.Arenas` has no harness arena (step 15b's and 15c's Bed Wars arenas included) after EndScreenTime + 2 s. Step 15c's stand-in rigs were never in Workspace and were destroyed by `t129Rule`.
```

**A17. Step 18, proof read (line 731)**
Current:
```text
18. Read the proof: `game.ServerStorage.VoxelTest:GetAttribute("ChecksPassed")` = 20 and `ChecksFailed` = 0. Stop play (`is_start: false`) and confirm `get_studio_state` = Edit.
```
Replace with:
```text
18. Read the proof: `game.ServerStorage.VoxelTest:GetAttribute("ChecksPassed")` = 21 and `ChecksFailed` = 0. Stop play (`is_start: false`) and confirm `get_studio_state` = Edit.
```

**A18. Abort if (line 736)**
Current:
```text
- `t128Queue` returns `ok: false`, or `row.found = false` (no Bed Wars match launched within 25 s of the join): the queue launch is broken, not the player.
```
Replace with:
```text
- `t128Queue` returns `ok: false`, or `row.found = false` (no Bed Wars match launched within 25 s of the join): the queue launch is broken, not the player.
- `t129Rule` returns `ok: false` (its error names `no RigTemplate` or `no rig parts`), or a `t129Stuck` call returns `ok: false` with an error starting `start:` or naming `no team`, `no iron generator`, `no bed` or `no character`: the build is broken, not the player. A live walk that does not reach is a C129 failure to file, not an abort.
```

**A19. Timing retries (line 741)**
Current:
```text
A check that fails on timing alone (C09, C10, C12, C15) may be retried once with `seed=11` before it is filed.
```
Replace with:
```text
A check that fails on timing alone (C09, C10, C12, C15) may be retried once with `seed=11` before it is filed. C129 is never retried inside a session, because its first walk must be the control. Re-run steps 1 and 15c in a fresh play session before filing it.
```

**A20. Risk Areas, new MEDIUM (insert before line 758)**
Current:
```text
- **[LOW] Content-lint C3** may flag the Roblox default walk animation id (`rbxassetid://507777826`, Roblox-owned) as unverified. Set `WalkAnimationId = ""` if the Game Master rejects it.
```
Replace with:
```text
- **[MEDIUM] Shared movement rewrite, play proof pending (Q1-3):** every brain, Commands and the hub brain walk through `BotNav.MoveTo`, and the new rule has passed static review only (luau-reviewer-q1-3-r2.md, PASS). Mitigation: walkthrough step 15c (C129), then the regression run before the next publish: steps 1-18 with C10 on seeds 7 and 11, plus architecture-arenas.md's C124 in its own session. The reviewer's `live_publish` carry-over holds that publish.
- **[LOW] Content-lint C3** may flag the Roblox default walk animation id (`rbxassetid://507777826`, Roblox-owned) as unverified. Set `WalkAnimationId = ""` if the Game Master rejects it.
```

**A21. Risk Areas, PathfindingService and the new LOWs (line 762)**
Current:
```text
- **[LOW] PathfindingService cost:** capped at 6 computes per second server-wide, Murder Mystery only.
```
Replace with:
```text
- **[LOW] PathfindingService cost:** capped at 6 computes per second server-wide. Murder Mystery uses it, and Bed Wars Collect after a MoveTo timeout (Q1-3: about one compute per `PathRecomputeSeconds` per such bot, inside the same cap).
- **[LOW] C129's control is a copy of the old rule:** the old BotNav source never ran against the fixture, because Studio already held the new one. Mitigation: luau-reviewer checked `t129LegacyStep` against the old `MoveTo`, and `t129Rule` runs both rules on the same stand-ins. If the physical control does not reproduce the stuck bot (it reaches), C129 fails closed and never passes falsely; the fixture (`gap`, `lateral`) then goes back to luau-scripter.
- **[LOW] C129 walks survive `reset`:** the control must be the session's first `t129Stuck`. Mitigation: step 15c says so, and a failed C129 is re-run in a fresh session (A19).
- **[LOW] The Q1-4 `stop` fallback picks `Players:GetPlayers()[1]` (Q1-3 review round 2, #2):** with two players in a Studio test server it could close the other player's match. It is Studio-only, and C01 holds one player. Mitigation: at luau-scripter's next BotHarness touch, apply the fallback only when exactly one player is in the server (the replacement code is in luau-reviewer-q1-3-r2.md; buglist Q1-4).
```

### Sibling document: architecture-hub.md (it imports steps 1-17 by number; its proof counts check by check)
**Finding [LOW], document only:** the hub proof has been one short since Q1.
- Before Q1, revision 2 read 37 (C01-C19 and C20-C37), and revision 3's amendment (lines 1219, 1231) made it 38 by adding C38.
- The Q1 amendment's H2 moved line 899 to 38 by adding C128. It did not account for C38, and it left step 37 (line 1003) at 37.
- The true count after Q1 was 39. With C129 it is 39 in revision 2's body and 40 with revision 3.

**H1. Proof (line 899)**
Current:
```text
Proof: `ServerStorage.VoxelTest` attribute `ChecksPassed` expected 38 (`ChecksFailed` 0) within 5 s of the last step. Read it with `execute_luau` (Server): `return game.ServerStorage.VoxelTest:GetAttribute("ChecksPassed")`. It is written by BotHarness `recount` over C01-C19 and C128 plus MetaHarness C20-C37.
```
Replace with:
```text
Proof: `ServerStorage.VoxelTest` attribute `ChecksPassed` expected 39 (`ChecksFailed` 0) within 5 s of the last step. Read it with `execute_luau` (Server): `return game.ServerStorage.VoxelTest:GetAttribute("ChecksPassed")`. It is written by BotHarness `recount` over C01-C19, C128 and C129 plus MetaHarness C20-C37. Revision 3's amendment below adds C38, which makes it 40.
```

**H2. Steps import (line 912)**
Current:
```text
1-17. **Bots walkthrough steps 1-17 (15b included), verbatim from architecture.md (C01-C19 and C128).**
```
Replace with:
```text
1-17. **Bots walkthrough steps 1-17 (15b and 15c included), verbatim from architecture.md (C01-C19, C128 and C129).**
```

**H3. Step 37 (line 1003)**
Current:
```text
37. Read the proof: `ChecksPassed` = 37, `ChecksFailed` = 0. Stop play (`is_start: false`) and confirm `get_studio_state` = Edit.
```
Replace with:
```text
37. Read the proof: `ChecksPassed` = 39 (40 with revision 3's C38), `ChecksFailed` = 0. Stop play (`is_start: false`) and confirm `get_studio_state` = Edit.
```

**H4. Revision 3 proof (line 1219)**
Current:
```text
Proof changes to `ChecksPassed` expected **38** (`ChecksFailed` 0), read the same way.
```
Replace with:
```text
Proof changes to `ChecksPassed` expected **40** (`ChecksFailed` 0): revision 2's 39 (C01-C19, C128, C129 and C20-C37) plus C38, read the same way.
```

**H5. Revision 3 step 37 (line 1231)**
Current:
```text
Step 37 then reads `ChecksPassed` = 38.
```
Replace with:
```text
Step 37 then reads `ChecksPassed` = 40.
```

### Decisions log line (T-Interactive/docs/decisions.md)
This is a real decision. It changes the movement contract every brain uses and removes a Config key. Add it under a new heading, `## 2026-11-10 · VoxelWars Part A: the bot stuck rule (Q1-3)`:
```text
- **Bots judge "stuck" by distance moved, not velocity (Q1-3):** a bot pressed against its own bed read 3.07-3.22 studs/s while standing still, so `StuckSpeed` never fired; `BotNav.MoveTo` now calls a bot stuck under 1 stud in 0.6 s short of its goal, jumps twice, then sidesteps one standable block, and Bed Wars Collect paths round after the 4 s timeout (`StuckSpeed` removed; C129 proves it against a harness copy of the old rule; no publish before the play proof).
```

### Checked and left as written
- **architecture.md:**
  - Line 168: brains must not yield. Still true: PathTo's compute runs in `task.spawn`.
  - Lines 243 and 247: back to Collect when out of blocks, and a respawn restarts at Collect. Still true; `Brain` is reset each life, so `CollectByPath` never carries over.
  - Line 255: TNTRun re-picks "when stuck". Its `Brain.Stuck` reading is unchanged.
  - Line 616: the part budget. The stand-ins are transient clones outside Workspace.
  - Line 751: bridge physics. Still true, and a sidestep never crosses air.
  - Line 775: waiting id 3. C129 is a one-client server path, so nothing changes.
- **architecture-fidelity.md 713** ("43 over C01-C38") and **architecture-hub.md 850** ("C01-C19 19/0") are past slices' proofs. They stay, as the Q1 amendment ruled.
- **[LOW] Drift outside Q1-3, not amended here.** Route it to a later contract sweep if wanted. A Test 6 manifest built from the table would flag the first two values.
  - `Bots.BridgeCenterTolerance`: the doc says 0.6, the code 1.
  - `Bots.WalkAnimationId`: the doc has the Roblox walk id, the code `""`. That also makes risk line 758 moot.
  - Rows missing from the table: `PathWaypointReach` 2.5, `OrphanReleaseSeconds` 10, `TNTRun.PickAttempts` 12, `Spleef.HoleOvershoot` 1.5, `MurderMystery.FleeDistance` 12 and `GoldAwayDot` 0.3.
  - Line 181: the FeetCell formula. The code uses `CharacterRig.FeetY` minus `FEET_PROBE` 1.
  - Line 636: the spawn is named `Workspace.Lobby.LobbySpawn`. The hub document and the Q1 sheet use `Workspace.Map.SpawnPad.SpawnLocation`.
  - The `check` row omits BotHarness's C126 and C127. Their run sheets exist only in the BotHarness header.

## Script Modifications
These are already built and reviewed PASS (round 2). They are recorded here for the contract.
- **BotNav:**
  - CURRENTLY (0d2103cb, 11216 bytes): MoveTo jumped when the flat `AssemblyLinearVelocity` stayed under `StuckSpeed` 1.5 for `StuckSeconds` (`SlowSince`).
  - CHANGE (449 lines, 14666 bytes):
    - New: `CLEAR_CELLS`, `standable`, `sidestepTarget` and `unstick`.
    - MoveTo walks an active sidestep, or else calls `unstick`; a goal change drops `SidestepTo`.
    - Stop clears `StuckFrom` and `SidestepTo`.
    - The timeout block is byte-identical to before.
  - READS: Config.Bots `StuckMoveStuds`, `StuckSeconds`, `StuckJumps`, `StuckSidestepCells`, `StuckSidestepSeconds`, `ArriveDistance`, `MoveTimeoutSeconds` and `PathAgentHeight`; `VoxelService.Get`; `CharacterRig.FeetY`.
  - EDGE CASES: as A2 and A8.
- **Config:** `Bots.StuckSpeed` is removed. `StuckMoveStuds` 1, `StuckJumps` 2, `StuckSidestepCells` 1 and `StuckSidestepSeconds` 0.6 are added (Config:1004-1008).
- **Brains.BedWars:**
  - CURRENTLY: `collect` used MoveTo only.
  - CHANGE (262 lines): it reads `Brain.Stuck`, sets `CollectByPath` and switches to `PathTo`; it clears `CollectByPath` within `GENERATOR_REACH`.
  - EDGE CASES: as A8.
- **BotHarness (2982 lines):**
  - New: `t129Rule`, `t129Stuck`, `CHECKS.C129`, `CHECK_IDS` + C129, and the header run sheet.
  - Q1-4: the `stop` fallback.
  - Open LOW: review r2 #2, the single-player guard (A21).

## Data Flow and Config (changed rows only)
- No remote is added or changed. HarnessCall stays a Studio-only BindableFunction.
- Config:
  - `Bots.StuckSpeed` is removed, and the four new rows are added (A6).
  - `Bots.ArriveDistance` and `Bots.Harness.LobbyWaitSeconds` are existing keys that the table now documents (A6, A7).
  - The `MoveTimeoutSeconds` and `PathAgentHeight` rows gain readers.

## Existing System Interactions
- **Every MoveTo caller:** as A8 (21 call sites, reviewer-traced).
- **Harness flows:**
  - Step 14's `stop {}` now closes C16's queue Duels instead of nothing.
  - The `t129Stuck` walks set `lastMatchId` and close their own matches.
  - The stand-ins never reach Workspace, so C18 and C19 are unaffected.
  - `reset` keeps `t129Runs`, which is why the control must come first.
- **Live:** live v53 still carries the old rule. Its Bed Wars bots can stay stuck against their own bed (buglist Q1-3, a game-feel fault, not an exploit). The fix reaches live only with the next publish, after the play proof.

## Build Order
1. The Game Master applies A1-A21 to architecture.md and H1-H5 to architecture-hub.md (document only), files the decisions line, and moves buglist Q1-8 to FIXED.
2. The play proof, when no game is running (buglist Q1-3): the walkthrough below, run by luau-scripter or roblox-playtester. Then Q1-3 moves to FIXED.
3. luau-scripter, at the next BotHarness touch: review r2 #2 (buglist Q1-4).
4. Optional and LOW: a contract sweep for the drift list above.

## Part Budget impact
| Zone or agent | Parts | Notes |
|---|---|---|
| Static world | 0 | no change |
| Runtime bots | 0 | MaxBotsPerServer 16 unchanged; t129Rule's 14 stand-in clones are never parented to Workspace and are destroyed; the wall fixture's 2 Wool blocks live in a harness arena and go with it |
Total 272 runtime peak, unchanged.

## PLAY-TEST WALKTHROUGH
Goal: prove a Bed Wars bot pressed against its own bed walks free under the displacement rule while a copy of the old velocity rule stays stuck, and that the shared MoveTo rewrite does not regress bot play.
Proof:
- `ServerStorage.VoxelTest` attribute `Check_C129` = true, then `ChecksPassed` = 21 and `ChecksFailed` = 0, within 5 s of the last step.
- Read with `execute_luau`, `datamodel_type: "Server"`: `local f = game.ServerStorage.VoxelTest return f:GetAttribute("Check_C129"), f:GetAttribute("ChecksPassed"), f:GetAttribute("ChecksFailed")`.
- Written by `ServerStorage.VoxelTest.BotHarness` (CHECKS.C129 and `recount`).
- Use a fresh play session: the control must be the session's first `t129Stuck`.
Controls:
- `H(cmd, args)` means `execute_luau` (Server) returning `game:GetService("ServerStorage").VoxelTest.HarnessCall:Invoke(cmd, args)`.
- The C129 walks are server-side, and each `t129Stuck` row names its transport. Give `t129Rule` about 4 s and each `t129Stuck` up to about 31 s.
- The regression steps use architecture.md's own controls. No keys are needed.
Hazards per zone:
- `Workspace.Arenas.Arena<n>_BedWars` during the C129 walks: one bot on its own island, the player idle at its spawn; dying is not expected.
- Other arenas: as architecture.md (dying is expected in its steps 3, 4, 10, 11).
- `Workspace.Map`: none.
Steps:
1. `start_stop_play is_start: true`. Spawn at `Workspace.Map.SpawnPad.SpawnLocation`. `H("ping")`: expect `ok: true`, `templateReady: true`, `activeBots: 0`. Then `H("check", {id="C01"})`.
2. `H("t129Rule")`: expect `ok: true`, `rules.pass = true`, `rules.controlHeld = true`, and every case as architecture.md step 15c.
3. `H("t129Stuck", {rule="velocity"})`, FIRST: expect `ok: true` and `row.reached = false`. This is the harness's copy of the old rule; the old BotNav source itself never ran this control, because Studio already holds the new BotNav.
4. `H("t129Stuck", {})`: expect `row.reached = true`, `row.reachedAfter` at most 6.
5. `H("t129Stuck", {fixture="spawn"})`: expect `row.reached = true` within 6 s.
6. `H("t129Stuck", {fixture="wall"})`: expect `row.reached = true` within 12 s (sidesteps usually at least 1, not judged).
7. `H("check", {id="C129"})`: expect `pass: true` and evidence ending `failed=[]`, with walks #2 velocity pressed reached=false, then #3 to #5 live reached=true.
8. Regression in the same session: architecture.md steps 2-15b (C02-C17, C128), with step 9 on seed 7. After step 9, run `H("start", {mode="BedWars", bots=1, brains="auto", seed=11})`, and within 240 s `H("check", {id="C10", matchId=<that id>})`; a kept pass shows the re-run after "re-run now:". Then `H("stop", {})`.
9. Steps 16-17: C18, then `H("reset")` and C19.
10. Read the proof. `get_console_output` shows no `[Bots] brain error`. Stop play (`is_start: false`) and confirm `get_studio_state` = Edit.
11. Session B, a separate play session: architecture-arenas.md steps 1-12 (C124).
Abort if:
- `HarnessCall` is missing, or `ping` shows `templateReady: false`.
- `t129Rule` or `t129Stuck` returns `ok: false` with a build error (as architecture.md A18).
- The Output shows `[Bots] brain error`.
A control that reaches fails C129 closed: file it for luau-scripter (the fixture), do not abort.

## Risk Areas
- **[MEDIUM] Shared movement rewrite, play proof pending:** see A20. No publish before the walkthrough above.
- **[LOW] C129's control is a copy, not the old source:** see A21. It fails closed.
- **[LOW] C129 walks survive `reset`:** run them first in a fresh session (A19).
- **[LOW] Q1-4 single-player guard (review r2 #2):** Studio-only. Fix it at the next touch.
- **[LOW] The hub proof was one short since Q1:** H1-H5 correct it to 39, and 40 with C38.

## WAITING ON AIDEN
- None

No new gate. The reviewer's `live_publish` carry-over (luau-reviewer-q1-3-r2.md) already holds the next publish until the Q1-3 play proof; the Game Master records it. Nothing here suggests the live game is exploitable: the live stuck bot is a game-feel fault.

ARCHITECTURE COMPLETE
