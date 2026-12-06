# VOXELWARS BOTS — Architecture Document
Cycle: voxelwars Part A, Q1-3 C129 control amendment (TYPE C, amendment only; do not redesign) | Studio: not provided (I make no Studio calls) | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-q1-3-c129-amendment.md (the Game Master files it and applies the blocks)
Architecture: T-Interactive/games/voxelwars/architecture.md (af9fbdea, A1-A21 applied, 822 lines), plus architecture-arenas.md revision 2 PLAY-TEST WALKTHROUGH (lines 777-837). Evidence: reports/v1/luau-scripter-q1-3-proof.md, and the built BotHarness in the working-tree mirror | Task: make C129's judged control the copied old rule on the "wall" fixture, and fix two walkthrough-order LOWs; plus the Game Master's additions (counted walks at the defaults, an explicit bound check, step 14 as the proof of the stop guard) (shortened echo)
Task type: C-SYSTEMIC | Genre: VoxelWars (existing game, voxel PvP minigames; Aiden's Hypixel-style minigame network)
Feature: C129 wall control, Q1-4 single-player guard (contract), arenas walkthrough order (contract amendment)
HOOK: Six classic voxel minigames in one lobby, and a match always starts: clearly tagged [BOT]s fill any empty seat, and they play by the same server rules as you.
ORIGINALITY CHECK: RISK
Originality source: carried from cycle voxelwars v1 feature design 1
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 272 (hard limit 3000; actual before this cycle: not re-counted, because this amendment only changes the documents; it adds 0 parts)

## Overview
**This report replaces my earlier hand-off in full.** It adds your two rules (a) and (b), step 14 as the play proof of the guard, and the #6 data walk in the expected evidence. Block ids are renumbered in line order: a new C4 covers step 14, and the old C4-C14 are now C5-C15. Apply only the blocks below.

- **Why C129 changes:** it failed closed in the proof run. The copied old rule reached its generator on pressed in 4 of 4 walks, because PivotTo plus MoveTo does not recreate the phantom 3.07-3.22 studs/s seen on C10 seed 7.
- **New judged control:** `t129Stuck {rule="velocity", fixture="wall"}`. It runs first, at the defaults, and is expected not to reach. `t129Rule`'s pressed case (`controlHeld`) still proves the velocity blind spot.
- **Counted walks at the defaults, explicit bound:** C129 counts the control and the three live walks only at the defaults (`t129AtDefaults`). It checks every live reach as `reachedAfter <= bound`.
- **Stop guard:** the Q1-4 `stop` fallback now acts only when exactly one player is in the server. Step 14 is its play proof, and the old risk LOW is marked resolved.
- **Arenas reorder:** steps 4, 5 and 7 of architecture-arenas.md are reordered, so that the server marks, the +X read and the captures come before the auto bots can end the match or kill the player.
- **Code check:** I read the built code in the working-tree mirror (`src-mirror/ServerStorage/VoxelTest/BotHarness.luau`: `t129AtDefaults` 2797-2800, CHECKS.C129 2802-2905, `stop` 871-892). The blocks below describe it as built.
- **Originality:** the verdict stays RISK, carried from feature design 1, because of game-level metadata. Nothing here changes the loop, the metadata or the place structure.

## Feature Scope
- **Flavour:** C-SYSTEMIC, documents only.
- **Agents needed:** none for the documents; the Game Master pastes the blocks. luau-scripter has built the matching BotHarness change (95827 bytes, djb2 1077422490 per the Game Master; I did not re-hash it). luau-reviewer reviews it against C2 and C10, and then the proof walkthrough runs.
- **World changes:** none.
- **Current actuals:** 127 scripts (proof report). No game script changes.

## Feature Design

### Amendments to architecture.md (each Current block is verbatim and unique; none overlap, so they can be applied in any order)

**C1. Harness table, `t129Stuck` row, its step 4 (line 334; a fragment inside the row, the rest of the row unchanged)**
Current:
```text
4. live: `SetCommand(bot, nil)` hands the bot to its Bed Wars brain (Collect walks it through BotNav.MoveTo). velocity, the control: the bot stays Idle and the harness walks it with `humanoid:MoveTo` every `TickInterval` under the copied old rule.
```
Replace with:
```text
4. live: `SetCommand(bot, nil)` hands the bot to its Bed Wars brain (Collect walks it through BotNav.MoveTo). velocity, the copied old rule: the bot stays Idle and the harness walks it with `humanoid:MoveTo` every `TickInterval` under that rule. C129's judged control is velocity on wall; velocity on pressed after it is unjudged data, because PivotTo plus MoveTo does not recreate C10 seed 7's phantom velocity (step 15c). Each row keeps its `seed`, `gap` and `lateral`, and C129 counts the control and its live walks only at the defaults (seed 7, gap 0.32, lateral 0; `t129AtDefaults`). Other values are for probes, never for a counted walk.
```

**C2. Harness table, `stop` row (line 335)**
Current:
```text
| `stop` | `matchId?` | `MatchService.Close(match)`. 1. A `matchId` that names a match: that match. 2. Otherwise the last harness match. 3. Q1-4: with no `matchId`, when there is no last harness match or it is already closed, the player's current match (`Players:GetPlayers()[1]`, C01's one player), so step 14's `H("stop", {})` closes C16's queue Duels. Returns `{ ok, matchId }`, or `{ ok = false, error = "no match" }`. |
```
Replace with:
```text
| `stop` | `matchId?` | `MatchService.Close(match)`. 1. A `matchId` that names a match: that match. 2. Otherwise the last harness match. 3. Q1-4: with no `matchId`, when there is no last harness match or it is already closed, the current match of the server's one player, only when exactly one player is in the server (C01's one player). So step 14's `H("stop", {})` closes C16's queue Duels, and step 14 is the guard's play proof. With no player, more than one, or a player in no match, it takes no player's match. It then returns the closed last harness match's `matchId` (`MatchService.Close` on a closed match does nothing), or `{ ok = false, error = "no match" }` when no harness match was recorded (Q1-3 review round 2, #2, resolved 2026-11-10). Returns `{ ok, matchId }`, or `{ ok = false, error = "no match" }`. |
```

**C3. Build Order, new step 13 (line 628)**
Current:
```text
12. **Q1-3 and Q1-4 (2026-11-10, Part A; review round 2 PASS; play proof pending):** BotNav `standable`, `sidestepTarget` and `unstick` (the displacement stuck rule: jumps, then a sidestep); `Stop` clears the stuck window and any sidestep; Config drops `Bots.StuckSpeed` and adds `StuckMoveStuds`, `StuckJumps`, `StuckSidestepCells` and `StuckSidestepSeconds`; Brains.BedWars Collect falls back to `PathTo` on `Brain.Stuck`; the harness gains `t129Rule`, `t129Stuck` and C129, and `stop` with no matchId falls back to the player's own match (Q1-4). Proof: walkthrough step 15c, then the regression run (steps 1-18 with C10 on seeds 7 and 11; architecture-arenas.md's C124 in its own session). No publish before it.
```
Replace with:
```text
12. **Q1-3 and Q1-4 (2026-11-10, Part A; review round 2 PASS; play proof pending):** BotNav `standable`, `sidestepTarget` and `unstick` (the displacement stuck rule: jumps, then a sidestep); `Stop` clears the stuck window and any sidestep; Config drops `Bots.StuckSpeed` and adds `StuckMoveStuds`, `StuckJumps`, `StuckSidestepCells` and `StuckSidestepSeconds`; Brains.BedWars Collect falls back to `PathTo` on `Brain.Stuck`; the harness gains `t129Rule`, `t129Stuck` and C129, and `stop` with no matchId falls back to the player's own match (Q1-4). Proof: walkthrough step 15c, then the regression run (steps 1-18 with C10 on seeds 7 and 11; architecture-arenas.md's C124 in its own session). No publish before it.
13. **C129 wall control and the Q1-4 single-player guard (2026-11-10, Part A; BotHarness only, no game script):**
    - CHECKS.C129 takes velocity on wall at the defaults, not reaching, as walk 1.
    - It wants a live walk at the defaults on each of pressed, spawn and wall. Every live walk must reach with `reachedAfter <= bound`.
    - It treats velocity on pressed after walk 1 as unjudged data (step 15c).
    - `stop`'s Q1-4 fallback acts only when exactly one player is in the server; step 14 proves it.
    - Proof: the whole walkthrough in one fresh session, with step 15c's wall control first: ChecksPassed 21, ChecksFailed 0. The first proof run (reports/v1/luau-scripter-q1-3-proof.md) passed everything else, so C10 seed 11 and C124 need not re-run. No publish before it.
```

**C4. Step 14, the guard's play proof (line 715)**
Current:
```text
    - Then `H("stop", {})` and `H("setFill", {reset=true})`. C16's match is a queue match, not a harness match, so `stop` falls back to the player's own match and closes the queue Duels (Q1-4). Expect `ok: true` with that `matchId`.
```
Replace with:
```text
    - Then `H("stop", {})` and `H("setFill", {reset=true})`. C16's match is a queue match, not a harness match, so `stop` falls back to the player's own match and closes the queue Duels (Q1-4). Expect `ok: true` with that `matchId`.
    - This is the play proof of the one-player guard (Q1-3 review round 2, #2):
      - Before the `stop`, `H("ping")` shows `players: 1` and `activeBots: 1`.
      - The returned `matchId` is C16's queue Duels, which C16's evidence names (for example `queue Duels match with 1 bot=20`). The last harness match's id would mean the fallback did not act.
      - After the `stop`, `activeBots: 0`.
      - `t128Queue` cannot prove the guard, because it closes its own match.
```

**C5. Step 15c, title (line 745)**
Current:
```text
15c. Stuck bot walks free (Q1-3): a Bed Wars bot pressed against its own bed (C10 seed 7's Bot_18), walked once by a copy of the old rule and three times by the live rule:
```
Replace with:
```text
15c. Stuck bot walks free (Q1-3): a Bed Wars bot pressed against its own bed (C10 seed 7's Bot_18). A copy of the old rule walks it once into a wall it cannot jump and stays stuck; then the live rule walks it free three times:
```

**C6. Step 15c, order and defaults (line 747)**
Current:
```text
    - Order matters. C129 judges the session's first `t129Stuck` walk as the control, and `reset` does not clear the walks. So run this step in a session where no `t129Stuck` call has run yet (none of steps 1-15b makes one). The seq numbers below hold when `t129Rule` runs once, first.
```
Replace with:
```text
    - Order matters. C129 judges the session's first `t129Stuck` walk as the control, which must be velocity on wall, and `reset` does not clear the walks. So run this step in a session where no `t129Stuck` call has run yet (none of steps 1-15b makes one), and run no live walk before the control. The seq numbers below hold when `t129Rule` runs once, first.
    - Defaults matter. Give the control and the three live walks no `seed`, `gap` or `lateral` argument. C129 counts them only at the defaults (seed 7, gap 0.32, lateral 0; `t129AtDefaults`), so a walk at other values cannot stand in for the control or for a required live walk.
```

**C7. Step 15c, the blind-spot case (line 750)**
Current:
```text
      - Copied rule on pressed: no jump (`legacyJumps = []`) while `readBack` is at least 1.5. That is the old rule's blind spot.
```
Replace with:
```text
      - Copied rule on pressed: no jump (`legacyJumps = []`) while `readBack` is at least 1.5 (3.1 in the 2026-11-10 proof run). That is the old rule's blind spot. This case is where C129 proves C10 seed 7's: the harness sets the stand-in's velocity, and no physical walk recreates it (every pressed walk in the proof run read 0.00-0.03 studs/s on a still root).
```

**C8. Step 15c, the control (lines 751-753)**
Current:
```text
    - `H("t129Stuck", {rule="velocity"})` is the control and runs FIRST. The bot stays Idle, and the harness walks it toward its generator with `humanoid:MoveTo` under the copied old rule (StuckSpeed 1.5). Expect `ok: true` and `row.reached = false` after the 6 s bound. `row.stalledSpeed` shows the velocity the old rule trusted; on C10 seed 7 it read 3.07-3.22 studs/s on a root that did not move.
      - This control is the harness's copy of the old rule, not the old BotNav source. The control on the old source itself was never run, because Studio already held the new BotNav when C129 first could run. luau-reviewer checked the copy against the old `MoveTo` (reports/v1/luau-reviewer-q1-3-r2.md).
      - If the control reaches, C129 fails closed. File that for luau-scripter (the fixture's `gap` or `lateral`); it is not a game fault.
```
Replace with:
```text
    - `H("t129Stuck", {rule="velocity", fixture="wall"})` is the judged control and runs FIRST, at the defaults. The bot stays Idle, and the harness walks it toward its generator with `humanoid:MoveTo` under the copied old rule (StuckSpeed 1.5), into the wall fixture: Wool on the bed cell's layers 2 and 3, 9 studs high with the bed. The old rule can only jump, and 9 studs is too tall to jump, so it has no way round. Expect `ok: true` and `row.reached = false` after the 12 s bound. `row.jumps` and `row.stalledSpeed` are reported, not judged.
      - Why wall, not pressed (Game Master, 2026-11-10, from reports/v1/luau-scripter-q1-3-proof.md ISSUES #1): on pressed the copied rule reached in 1.20-1.87 s in 4 of 4 walks (gap 0.32, 0.1 and 6; lateral 0 and 1.2). The pressed root read 0.00-0.03 studs/s, so the old rule jumped and cleared the 3-stud bed. PivotTo plus MoveTo does not recreate C10 seed 7's 3.07-3.22 studs/s on a still root. C129 failed closed there (ChecksPassed 20, ChecksFailed 1).
      - What each control proves: `t129Rule`'s pressed case (above) still proves the velocity blind spot. The wall control proves the other half: the old rule has no way round a block that needs a sidestep, and the live rule gets round it.
      - This control is the harness's copy of the old rule, not the old BotNav source. The control on the old source itself was never run, because Studio already held the new BotNav when C129 first could run. luau-reviewer checked the copy against the old `MoveTo` (reports/v1/luau-reviewer-q1-3-r2.md).
      - If the wall control reaches, C129 fails closed. File it for luau-scripter (the wall fixture); it is not a game fault.
      - Documented fallback, decided by the Game Master and never applied automatically: drop the physical control and judge only `t129Rule`'s `controlHeld` for it. It counts only after a contract amendment and a CHECKS.C129 change.
```

**C9. Step 15c, the live wall walk and the data walk (line 756)**
Current:
```text
    - `H("t129Stuck", {fixture="wall"})`: pressed, with Wool on the two cells above the bed cell, 9 studs, too tall to jump. Expect `row.reached = true` within 12 s. `row.sidesteps` is usually at least 1, but C129 does not judge the count.
```
Replace with:
```text
    - `H("t129Stuck", {fixture="wall"})`: pressed, with Wool on the two cells above the bed cell, 9 studs, too tall to jump. Expect `row.reached = true` within 12 s. `row.sidesteps` is usually at least 1, but C129 does not judge the count.
    - Then the data walk, #6: `H("t129Stuck", {rule="velocity"})`, the copied rule on pressed.
      - C129 marks it `data` and does not judge it. In the 2026-11-10 proof run it reached in about 1.2 s.
      - It is in the expected evidence below, but leaving it out does not fail C129.
      - It is the only velocity walk allowed after walk 1: velocity on spawn, or on wall again, fails C129.
```

**C10. Step 15c, what C129 judges (lines 758-762)**
Current:
```text
      - Every `t129Rule` case passes and the control held.
      - The first walk is the velocity control on pressed, with `reached = false` and no error.
      - Every live walk after it reached within its bound, with no error.
      - There is at least one live pressed walk.
      - Expected evidence: `<case> live=[...] velocity=[...]` for each rule case, then `#2 velocity pressed reached=false ... | #3 live pressed reached=true ... | #4 live spawn reached=true ... | #5 live wall reached=true ...; failed=[]`.
```
Replace with:
```text
      - Every `t129Rule` case passes and the control held (`controlHeld = true`: the copied rule did not jump on pressed at a `readBack` of 1.5 or more).
      - The first walk is the velocity control on wall at the defaults (seed 7, gap 0.32, lateral 0; `t129AtDefaults`), with `reached = false` and no error. A first walk that is live, on pressed or spawn, or at other values fails C129 (`the first walk is not the velocity control on wall at the defaults`).
      - Every live walk after it reached within its bound, with no error. The bound is checked as `reachedAfter <= bound` (pressed 6, spawn 6, wall 12). A late reach, no reach or an error is reported as `#n live <fixture> did not reach` and fails C129.
      - Among those, at least one live walk at the defaults on each of pressed, spawn and wall (`no live walk on <fixture>` otherwise). A live walk at other values must still reach within its bound, but it does not count toward the three.
      - Every velocity walk after the first is on pressed (at any values), marked `data` and not judged. Any other velocity walk after the first fails C129 (`#n velocity <fixture> after the control`).
      - Expected evidence: `<case> live=[...] velocity=[...]` for each rule case, then `#2 velocity wall reached=false ... | #3 live pressed reached=true ... | #4 live spawn reached=true ... | #5 live wall reached=true ... | #6 velocity pressed reached=... data; failed=[]`.
```

**C11. Abort if, the C129 line (line 777)**
Current:
```text
- `t129Rule` returns `ok: false` (its error names `no RigTemplate` or `no rig parts`), or a `t129Stuck` call returns `ok: false` with an error starting `start:` or naming `no team`, `no iron generator`, `no bed` or `no character`: the build is broken, not the player. A live walk that does not reach is a C129 failure to file, not an abort.
```
Replace with:
```text
- `t129Rule` returns `ok: false` (its error names `no RigTemplate` or `no rig parts`), or a `t129Stuck` call returns `ok: false` with an error starting `start:` or naming `no team`, `no iron generator`, `no bed` or `no character`: the build is broken, not the player. A live walk that does not reach within its bound, or a wall control that does reach, is a C129 failure to file, not an abort.
```

**C12. Timing retries, the C129 sentence (line 782)**
Current:
```text
A check that fails on timing alone (C09, C10, C12, C15) may be retried once with `seed=11` before it is filed. C129 is never retried inside a session, because its first walk must be the control. Re-run steps 1 and 15c in a fresh play session before filing it.
```
Replace with:
```text
A check that fails on timing alone (C09, C10, C12, C15) may be retried once with `seed=11` before it is filed. C129 is never retried or tuned inside a session, and the `seed=11` retry does not apply to it. Its first walk must be the wall control, and the control and the three counted live walks run at the defaults (seed 7, gap 0.32, lateral 0), so a walk at another seed, gap or lateral cannot stand in for any of them (`t129AtDefaults`). Re-run steps 1 and 15c in a fresh play session before filing it. If the wall control reaches there too, C129 is filed and the Game Master decides on the fallback in step 15c; no agent applies it on its own.
```

**C13. Risk Areas, the shared movement MEDIUM (line 799)**
Current:
```text
- **[MEDIUM] Shared movement rewrite, play proof pending (Q1-3):** every brain, Commands and the hub brain walk through `BotNav.MoveTo`, and the new rule has passed static review only (luau-reviewer-q1-3-r2.md, PASS). Mitigation: walkthrough step 15c (C129), then the regression run before the next publish: steps 1-18 with C10 on seeds 7 and 11, plus architecture-arenas.md's C124 in its own session. The reviewer's `live_publish` carry-over holds that publish.
```
Replace with:
```text
- **[MEDIUM] Shared movement rewrite, C129 still open (Q1-3):** every brain, Commands and the hub brain walk through `BotNav.MoveTo`. The new rule passed static review (luau-reviewer-q1-3-r2.md, PASS) and a first play proof on 2026-11-10 (reports/v1/luau-scripter-q1-3-proof.md):
  - C01-C19, C128, the Q1-4 stop and architecture-arenas.md's C124 (ArenaMarks 9) passed.
  - C10 passed first try on seed 7 (bedsDestroyed 1 in about 40 s, where the code before the fix gave 0 after 241 s) and also on seed 11.
  - The live rule walked free on pressed (1.24 s), spawn (1.67 s) and wall (6.03 s, 4 jumps, 1 sidestep).
  - Only C129 failed, closed, because its pressed control reached.
  Mitigation: before the next publish, run the whole walkthrough again in one fresh session, with step 15c's wall control first (ChecksPassed 21, ChecksFailed 0); step 14 there also proves the one-player `stop` guard. No game script changed, so C10 seed 11 and C124 need not re-run. The reviewer's `live_publish` carry-over holds that publish.
```

**C14. Risk Areas, the C129 control LOW (line 805)**
Current:
```text
- **[LOW] C129's control is a copy of the old rule:** the old BotNav source never ran against the fixture, because Studio already held the new one. Mitigation: luau-reviewer checked `t129LegacyStep` against the old `MoveTo`, and `t129Rule` runs both rules on the same stand-ins. If the physical control does not reproduce the stuck bot (it reaches), C129 fails closed and never passes falsely; the fixture (`gap`, `lateral`) then goes back to luau-scripter.
```
Replace with:
```text
- **[LOW] C129's control is a copy of the old rule, and the velocity blind spot is proven on stand-ins only:** the old BotNav source never ran against the fixture, because Studio already held the new one. The 2026-11-10 proof run also showed that PivotTo plus MoveTo does not recreate C10 seed 7's 3.07-3.22 studs/s on a still root: every pressed walk read 0.00-0.03, and the copied rule jumped the bed. Mitigation:
  - luau-reviewer checked `t129LegacyStep` against the old `MoveTo`.
  - `t129Rule` proves the blind spot on stand-ins whose velocity the harness sets (`controlHeld`).
  - The judged physical control is velocity on wall at the defaults, which the old rule cannot jump.
  - C10 seed 7 itself, the original symptom, failed before the fix (bedsDestroyed 0 after 241 s) and passed first try after it.
  - If the wall control reaches, C129 fails closed and never passes falsely. The Game Master then decides on the fallback in step 15c.
```

**C15. Risk Areas, the Q1-4 LOW, now resolved (line 807)**
Current:
```text
- **[LOW] The Q1-4 `stop` fallback picks `Players:GetPlayers()[1]` (Q1-3 review round 2, #2):** with two players in a Studio test server it could close the other player's match. It is Studio-only, and C01 holds one player. Mitigation: at luau-scripter's next BotHarness touch, apply the fallback only when exactly one player is in the server (the replacement code is in luau-reviewer-q1-3-r2.md; buglist Q1-4).
```
Replace with:
```text
- **[LOW, resolved 2026-11-10] The Q1-4 `stop` fallback picked `Players:GetPlayers()[1]` (Q1-3 review round 2, #2):** with two players in a Studio test server it could have closed the other player's match. It is Studio-only, and C01 holds one player.
  - Resolved in BotHarness together with the C129 control change: the fallback takes the player's current match only when exactly one player is in the server (the `stop` row; buglist Q1-4).
  - Its play proof is walkthrough step 14 in the next regression run: the client's `Queue_Request:FireServer("Join", "Duels")`, then `H("stop", {})`, which returns C16's queue matchId. `t128Queue` cannot prove it, because it closes its own match.
  - Its review goes with the C129 change.
```

### Amendments to architecture-arenas.md (revision 2 PLAY-TEST WALKTHROUGH only; revision 1's copy at lines 1777-1838 is superseded history and stays)
**Uniqueness note:** revision 1 repeats steps 6 and 7 word for word (lines 1820-1823). So R2 starts at step 5's line 818, which is unique, and carries step 6 unchanged.

**R1. Step 4, Sky Wars and the worst pair (lines 813-817)**
Current:
```text
4. `H("t124Start", {mode="SkyWars", bots=3, brains="auto"})`.
   - Wait 6 s, walk to your island's edge and capture the ruined-arch block isles. Let the bots loot for 20 s.
   - Then the worst competitive pair: `H("t124Start", {mode="Duels", bots=2, brains="idle", player=false, allowOthers=true})`. Expect `Arena1_Duels.Decor` with Admit's tier.
   - Turn toward +X (slot 1) and read GraphicsTexture, FrameTime and SceneTriangleCount.
   - `H("reset")` closes both.
```
Replace with:
```text
4. `H("t124Start", {mode="SkyWars", bots=3, brains="auto"})`. Take the read and the capture first, before any waiting: in the 2026-11-10 proof run a Sky Wars bot killed the player during the 20 s loot wait, so the +X read came from the hub.
   - At once, the worst competitive pair: `H("t124Start", {mode="Duels", bots=2, brains="idle", player=false, allowOthers=true})`. Expect `Arena1_Duels.Decor` with Admit's tier.
   - At once, still on your island, turn toward +X (slot 1) and read GraphicsTexture, FrameTime and SceneTriangleCount.
   - Then, as soon as the cage opens (CageTime 5 s from the Sky Wars start), walk to your island's edge and capture the ruined-arch block isles.
   - Only then let the bots loot for 20 s. Being killed from here on is expected.
   - `H("reset")` closes both.
```

**R2. Steps 5 to 7, Duels capture first, Murder Mystery marks first (lines 818-822; step 6 unchanged)**
Current:
```text
5. `H("t124Start", {mode="Duels", bots=1, brains="auto"})`. Capture along the floor toward the far turret on its isle, then fight for up to 30 s. `H("stop")` if it has not ended.
6. `H("t124Start", {mode="TNTRun", bots=3, brains="auto"})`, run for 20 s, then `H("stop")`. Then `H("t124Start", {mode="Spleef", bots=3, brains="auto"})`, play for 20 s, then `H("stop")`.
7. `H("t124Start", {mode="MurderMystery", bots=4, brains="auto"})`.
   - Walk from the north-west room over the runner, through a doorway into the centre room, and capture a painted wall.
   - `H("t124Inert")`, then `H("t124PathSame")`. That command stops this match, runs the bare comparison and stops that one too.
```
Replace with:
```text
5. `H("t124Start", {mode="Duels", bots=1, brains="auto"})`. At once, before any waiting, capture along the floor toward the far turret on its isle (Duels' Grace is 3 s; in the proof run the bot killed the player during the capture). Then fight for up to 30 s; being killed is expected. `H("stop")` if it has not ended.
6. `H("t124Start", {mode="TNTRun", bots=3, brains="auto"})`, run for 20 s, then `H("stop")`. Then `H("t124Start", {mode="Spleef", bots=3, brains="auto"})`, play for 20 s, then `H("stop")`.
7. `H("t124Start", {mode="MurderMystery", bots=4, brains="auto"})`, then at once, before the walk and capture: `H("t124Inert")`, then `H("t124PathSame")`.
   - Both need this match still Playing, and the auto murderer can end it once its knife is out (KnifeDelay 10 s). In the proof run it ended match 10 during the walk, so Inert answered `no dressed Bed Wars or Murder Mystery playing` and the match had to be restarted. On the restart, Inert and then PathSame, run at once, passed (33 of 33 waypoints).
   - PathSame stops this match, runs the bare comparison and stops that one too.
   - Then the look, on a fresh start: `H("t124Start", {mode="MurderMystery", bots=4, brains="auto"})`. At once, before any waiting, walk from the north-west room over the runner, through a doorway into the centre room, and capture a painted wall. Being killed is expected. `H("stop")` if it has not ended.
   - If Inert or PathSame still answers `no dressed ... playing`, start the Murder Mystery again and run that command at once. Both give that answer before their mark is judged, so no mark is lost.
```
Why PathSame moves too, beyond the literal ask: like Inert, it needs a Playing dressed Murder Mystery (ArenaHarness `currentMatch`, lines 377-390 and 1683-1686), and it closes the match. So the walk and capture cannot follow it in the same match. The order Inert, then PathSame at once, is the one that passed in session B. The extra Murder Mystery start is a normal start, and Dressed judges it like every other. Dressed needs its 10 required starts "among them", so an extra start changes no mark.

### Proof counts
No count changes. C129 is still one check: architecture.md stays at 21 (lines 642 and 771). architecture-hub.md stays at 39, or 40 with C38. ArenaMarks stays at 9. The hub imports steps 1-17 verbatim, so the new steps 14 and 15c reach it with no hub edit.

### Decisions log line (T-Interactive/docs/decisions.md, under the existing heading `## 2026-11-10 · VoxelWars Part A: the bot stuck rule (Q1-3)`)
```text
- **C129's judged control is the old rule against a wall, not against the bed (Q1-3):** in the play proof, PivotTo plus MoveTo did not recreate C10 seed 7's phantom 3.07-3.22 studs/s, so the copied old rule jumped the 3-stud bed on 4 of 4 pressed walks and C129 failed closed; the control is now `t129Stuck {rule="velocity", fixture="wall"}`, run first and expected not to reach in 12 s, while `t129Rule`'s pressed case (`controlHeld`) still proves the velocity blind spot; C129 counts the control and its live walks only at the defaults (seed 7, gap 0.32, lateral 0) and checks every live reach as `reachedAfter <= bound`; if the wall control ever reaches, the Game Master decides whether to judge `controlHeld` alone. Game Master, from reports/v1/luau-scripter-q1-3-proof.md and roblox-architect-q1-3-c129-amendment.md.
```

### Checked and left as written
- Line 329, the `check` row: C129 is still one id.
- Line 333, the `t129Rule` row: unchanged, as decided.
- Lines 754-755, the live pressed and spawn walks: "at most 6" and "within 6 s" already match `reachedAfter <= bound`. They pass no seed, gap or lateral, so they run at the defaults.
- Line 647, the Controls timing: "about 31 s for wall" covers the control.
- Line 806, the LOW "C129 walks survive `reset`": still true. The control is still the session's first walk.
- Proof ISSUES #2, the `resumed` margin of 0.07 s: watch only. Nothing changes in the contract.
- architecture-arenas.md Controls, Hazards and Abort: unchanged. The reorder keeps every mark, command and control.

## Script Modifications
These are already built by luau-scripter. I read them in the working-tree mirror, and C2 and C10 describe them:
- **BotHarness, `t129AtDefaults` (2797-2800):** true when `seed == 7`, `gap == 0.32` and `lateral == 0`.
- **BotHarness, CHECKS.C129 (2802-2905):**
  - Walk 1 must be velocity on wall at the defaults, with `reached == false` and no error.
  - Every later live walk must have no error, `reached == true` and `reachedAfter <= T129_BOUNDS[fixture]`; otherwise `#n live <fixture> did not reach`.
  - Only later live walks at the defaults fill `liveSeen`, and each of pressed, spawn and wall must be seen.
  - A later velocity walk on pressed is tagged ` data`. Any other later velocity walk fails (`#n velocity <fixture> after the control`).
  - The header comment (2337-2341) matches.
- **BotHarness, `stop` (871-892):** the fallback uses the player's own match only when `#Players:GetPlayers() == 1`. The header comment (34-35) matches.
- **Unchanged:** the `t129Rule` and `t129Stuck` handlers, the T129 bounds and every game script.

## Data Flow and Config (changed rows only)
- No remote is added or changed. HarnessCall stays a Studio-only BindableFunction.
- No Config row changes.

## Existing System Interactions
- **BotHarness `stop`:** callers in a Studio solo session (steps 9 and 14, and other run sheets that stop with no matchId) behave as before, because there is one player. With 0 or 2+ players it never takes a player's match; see the LOW below.
- **`t129Runs`:** still kept across `reset`. That is why the wall control must be the session's first walk, at the defaults.
- **ArenaHarness:** untouched. The reorder only changes when the existing commands are called.
- **Live:** v53 is unchanged. No game code changes here.

## Build Order
1. The Game Master applies C1-C15 to architecture.md and R1-R2 to architecture-arenas.md, and files the decisions line. Discard the blocks from my earlier hand-off.
2. luau-reviewer reviews the built BotHarness change against C2 and C10, then mirror-gate.
3. The proof walkthrough below runs in one fresh session, when no game is in front. If it passes, buglist Q1-3 and Q1-4 move to FIXED, and the reviewer's `live_publish` carry-over can lift.
4. The reordered arenas steps 4, 5 and 7 take effect at the next C124 run. No re-run is needed now, because C124 passed (ArenaMarks 9) and the reorder changes no mark.

## Part Budget impact
| Zone or agent | Parts | Notes |
|---|---|---|
| Static world | 0 | no change |
| Runtime bots | 0 | the wall control's 2 Wool blocks live in its harness arena and go with it; Murder Mystery's extra start in arenas step 7 runs inside the existing caps |
Total 272 runtime peak, unchanged.

## PLAY-TEST WALKTHROUGH
Goal: in one fresh play session, prove three things. The copied old rule stays stuck at the 9-stud wall, while the live rule walks free on pressed, spawn and wall at the defaults, so C129 passes. The one-player `stop` guard closes C16's queue Duels. The rest of the bots walkthrough holds.
Proof:
- `ServerStorage.VoxelTest` attribute `Check_C129` = true, then `ChecksPassed` = 21 and `ChecksFailed` = 0, within 5 s of the last step.
- Read with `execute_luau`, `datamodel_type: "Server"`: `local f = game.ServerStorage.VoxelTest return f:GetAttribute("Check_C129"), f:GetAttribute("ChecksPassed"), f:GetAttribute("ChecksFailed")`.
- Written by `ServerStorage.VoxelTest.BotHarness` (CHECKS.C129 and `recount`).
Controls:
- `H(cmd, args)` means `execute_luau` (Server) returning `game:GetService("ServerStorage").VoxelTest.HarnessCall:Invoke(cmd, args)`.
- The C129 walks are server-side, and each `t129Stuck` row names its transport. Give `t129Rule` about 4 s and each `t129Stuck` up to about 31 s (the wall control included).
- Step 14's join is client-side: `game.ReplicatedStorage.Remotes.Queue_Request:FireServer("Join", "Duels")` through `execute_luau` (Client). No keys are needed.
Hazards per zone:
- `Workspace.Arenas.Arena<n>_BedWars` during the C129 walks: one bot on its own island, and the player idle at its spawn. Dying is not expected.
- Other arenas: as architecture.md (dying is expected in its steps 3, 4, 10 and 11).
- `Workspace.Map`: none.
Steps:
1. `start_stop_play is_start: true`. Spawn at `Workspace.Map.SpawnPad.SpawnLocation`. `H("ping")`: expect `ok: true`, `templateReady: true`, `activeBots: 0` and `players: 1`. Then `H("check", {id="C01"})`.
2. `H("t129Rule")`: expect `ok: true`, `rules.pass = true` and `rules.controlHeld = true`. On pressed, `readBack` should be at least 1.5 and `legacyJumps = []`.
3. `H("t129Stuck", {rule="velocity", fixture="wall"})`, FIRST, with no seed, gap or lateral: expect `ok: true` and `row.reached = false` after the 12 s bound.
4. `H("t129Stuck", {})`: expect `row.reached = true` and `row.reachedAfter <= 6`.
5. `H("t129Stuck", {fixture="spawn"})`: expect `row.reached = true` and `row.reachedAfter <= 6`.
6. `H("t129Stuck", {fixture="wall"})`: expect `row.reached = true` and `row.reachedAfter <= 12`. Sidesteps are usually at least 1 and are not judged.
7. The data walk, #6: `H("t129Stuck", {rule="velocity"})`. Not judged.
8. `H("check", {id="C129"})`: expect `pass: true` and evidence ending `#2 velocity wall reached=false ... | #3 live pressed reached=true ... | #4 live spawn reached=true ... | #5 live wall reached=true ... | #6 velocity pressed reached=... data; failed=[]`.
9. Regression in the same session: architecture.md steps 2-15b (C02-C17, C128). Step 14 is the guard's proof:
   - Before the stop, `H("ping")` shows `players: 1` and `activeBots: 1`.
   - `H("stop", {})` returns `ok: true` with C16's queue matchId.
   - After the stop, `activeBots: 0`.
10. Steps 16-17: C18, then `H("reset")` and C19.
11. Read the proof. `get_console_output` should show no `[Bots] brain error`. Stop play (`is_start: false`) and confirm `get_studio_state` = Edit.
Abort if:
- `HarnessCall` is missing, or `ping` shows `templateReady: false`.
- `t129Rule` or `t129Stuck` returns `ok: false` with a build error (architecture.md line 777).
- The Output shows `[Bots] brain error`.
A wall control that reaches, or a live walk past its bound, fails C129 closed. Do not abort, and do not tune or re-run C129 inside the session. Finish the regression, file it, and leave the fallback to the Game Master.

## Risk Areas
- **[LOW] The wall control has not run yet:** the choice rests on reasoning: a jump-only rule against a 9-stud wall that the live rule needed a sidestep to pass. If the old-rule bot slides off the wall's edge and reaches, C129 fails closed and never passes falsely. The fallback is then the Game Master's decision (C8).
- **[LOW] Without the guard, `stop` can answer `ok: true` while closing nothing (code, lines 874-891):**
  - The case: with no matchId, and with no player, two or more players, or the one player in no match, it falls back to the closed last harness match. `MatchService.Close` does nothing on a closed match, and `stop` returns that match's id.
  - Your note "(else { ok = false, error = "no match" })" holds only when no harness match was recorded in the session.
  - This is safe: it never takes another player's match, and it is the same as before Q1-4. C2 states it, and step 14 compares the matchId rather than trusting `ok`. No code change is asked for.
- **[LOW] Arenas step 7 adds one Murder Mystery start:** Dressed judges it like every other start, and no mark or count changes.
- **[LOW] `t129Rule` `resumed` margin of 0.07 s (proof ISSUES #2):** watch only. If it flakes, luau-scripter widens the window by one tick.

## WAITING ON AIDEN
- None

No new gate. The reviewer's `live_publish` carry-over (luau-reviewer-q1-3-r2.md, repeated in luau-scripter-q1-3-proof.md) already holds the next publish until C129 passes. The Game Master has it recorded. Nothing here suggests the live game is exploitable: the live stuck bot is a game-feel fault, and every change is in the Studio-only harness or the documents.

Files read: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\architecture.md, C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\architecture-arenas.md, C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\reports\v1\luau-scripter-q1-3-proof.md, C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\reports\v1\roblox-architect-q1-3-amendment.md, C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\src-mirror\ServerStorage\VoxelTest\BotHarness.luau (working tree, as built), C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\src-mirror\ServerStorage\VoxelTest\ArenaHarness.luau, C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\src-mirror\ServerScriptService\Server\Services\MatchService.luau, C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\src-mirror\ReplicatedStorage\Shared\Config.luau, C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\docs\decisions.md

ARCHITECTURE COMPLETE
