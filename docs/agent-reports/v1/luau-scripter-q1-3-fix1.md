=== SCRIPTER REPORT ===
Cycle: voxelwars Part A, Q1-3 stuck-bot fix, luau-scripter fix round 1 (Mode B)
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704). I re-ran list_roblox_studios and the id has not changed.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-q1-3-fix1.md. I did not write this file, because my harness forbids report files. This message is the report.
Architecture: T-Interactive/games/voxelwars/architecture.md (lines 174-180, 238 and 545-560 read), with the Q1-3 evidence in reports/v1/luau-scripter-q1-proof.md ISSUES #1
Mode: B targeted fixes
Task: Apply review findings 1-3 to the Q1-3 stuck-bot fix, then re-run C129, C10 (seeds 7 and 11), C124 and C128 in play.

**Result: fixes 1 and 3 are written and verified by static checks. Fix 2 is not applied: I am not allowed to write architecture.md, so the exact text is under ISSUES #2. The play re-runs were NOT RUN, because Deadlock was running at the game check.**
- Before the write, Studio held the Q1-3 BotHarness (94297 / 3048699337, including C129). BotNav, Config and BedWars were still the 0d2103cb mirror state. The prepared BotNav and Config had never reached Studio.
- The prepared code is now in Studio: the displacement stuck rule, jumps, then a sidestep. The prepared sidestepTarget was replaced with the reviewer's version, and BedWars `collect` now reads Brain.Stuck.
- Nothing is saved, published or committed. Live v53 is unchanged. The next publish would carry this LIVE bot code without play proof, so it must not be published before the play run under ISSUES #1.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ServerScriptService.Server.Bots.BotNav (ModuleScript, 357 -> 449 lines, 11216 -> 14666 bytes, djb2 1596598976 -> 2205971747). Changes:
  - New: CLEAR_CELLS, `standable`, the reviewer's `sidestepTarget` (whole cells along the grid axis, every crossed cell checked) and `unstick` (displacement over StuckSeconds, StuckJumps jumps, then a sidestep).
  - MoveTo: the AssemblyLinearVelocity/StuckSpeed rule and SlowSince are removed.
  - Stop: also clears StuckFrom and SidestepTo.
  - [surgical: one atomic multi_edit, 5 edits]
- ReplicatedStorage.Shared.Config (ModuleScript, 2365 -> 2368 lines, 73646 -> 73946 bytes, djb2 3294962679 -> 2124031413). Bots.StuckSpeed is removed. New rows: StuckMoveStuds = 1, StuckJumps = 2, StuckSidestepCells = 1, StuckSidestepSeconds = 0.6. [surgical: one multi_edit, 1 edit]
- ServerScriptService.Server.Bots.Brains.BedWars (ModuleScript, 251 -> 262 lines, 6961 -> 7260 bytes, djb2 1385134985 -> 3769280151). `collect` reads Brain.Stuck: it clears the flag and sets CollectByPath, then uses BotNav.PathTo until it is within GENERATOR_REACH, where it clears CollectByPath. [surgical: one multi_edit, 1 edit]
- Unchanged, already in Studio from the Q1-3 fix: ServerStorage.VoxelTest.BotHarness (2982 lines, 94297 bytes, djb2 3048699337, C129 included). It does not reference StuckSidestepStuds or StuckSpeed. The only remaining mention of StuckSpeed is T129_LEGACY_STUCK_SPEED's comment, which is the control's copy.

REMOTES:
- None (no remote added or changed)

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None. No DevPlayLock was set, because no session started.

ASSETS USED:
- None

SCHEMA MODULE: N/A

FIXES APPLIED:
- #1 [MEDIUM] ServerScriptService.Server.Bots.BotNav and Config.Bots: the reviewer's replacement, applied verbatim.
  - `standable(cell)` is true for a voxel record with CLEAR_CELLS (ceil(5/3) = 2) free cells above it.
  - `sidestepTarget` returns nil unless the bot's floor cell is a voxel. It picks the grid axis most square to the way. It requires every cell from 1 to StuckSidestepCells on that side to be standable, and returns the StandPos of the last one. It tries the remembered side first.
  - Config: the row `StuckSidestepStuds = 4` became `StuckSidestepCells = 1, -- whole blocks a sidestep goes, across the bot's way`.
  - I added a comment to StuckSidestepSeconds. It is the only text beyond the replacement.
  - VERIFIED:
    - Studio Source is 14666 bytes, djb2 2205971747, 449 lines, the same as the local file built from the reviewer's block. Line 1 is `--!strict`; the file ends `return BotNav`.
    - script_grep finds no `SlowSince` and no `StuckSpeed` in game code.
    - Config is 73946 bytes, djb2 2124031413, the same as the local file.
- #2 [LOW] T-Interactive/games/voxelwars/architecture.md:178 and :552. NOT APPLIED. My role does not write architecture.md (the Q1 amendment went through the architect and the Game Master). The exact replacement text, matched to the code as written, is under ISSUES #2.
- #3 [LOW] ServerScriptService.Server.Bots.Brains.BedWars `collect`: the reviewer's replacement, applied verbatim.
  - Bot.LoadCharacter resets `Brain = {}` on every respawn, so CollectByPath and SidestepSide never carry over.
  - PathTo calls MoveTo for each waypoint, so jump and sidestep still apply on a path.
  - VERIFIED: Studio Source is 7260 bytes, djb2 3769280151, 262 lines, the same as the local file. script_grep finds CollectByPath at lines 103, 105 and 111 only.

CHECKS:
| Check | Result | Evidence |
|---|---|---|
| Game check | BLOCKED | At 2026-11-10T00:03:11Z, Get-Process found `deadlock`. Visible titles include "Deadlock", "Riot Client" and "Steam". No browser game title was found. By the rule I started no play session and did not wait to play. No window was brought forward. |
| StyLua --check (the game's stylua.toml) | PASS | exit 0 on BotNav, Config and BedWars |
| Selene (the game's selene.toml, std roblox) | PASS | 0 errors, 0 warnings, 0 parse errors |
| Write = local file | PASS | All three Studio Sources match the local files by bytes and djb2. The edit strings were generated from the files and replayed on the before state (equal = true) before sending. |
| Before state | PASS | BotNav, Config and BedWars matched the 0d2103cb mirror (11216/1596598976, 73646/3294962679, 6961/1385134985). Studio had 127 scripts before and after. |
| C129 (t129Rule; t129Stuck velocity, then live pressed, spawn and wall) | NOT RUN | game running |
| C10 seed 7, C10 seed 11 | NOT RUN | game running |
| C128 (t128Queue default, race) | NOT RUN | game running |
| C124 (arena walkthrough steps 1-12) | NOT RUN | game running |
| MoveTo regression (C01-C19) | NOT RUN | game running |
| Studio end state | PASS | get_studio_state: Edit. No DevPlayLock on Workspace, ServerStorage or ReplicatedStorage. No play session was started, so nothing was left behind. |

VERIFICATION:
- [x] Every script read back after writing; line counts and djb2 match; --!strict on line 1
- [ ] Remote cross-reference (R1)
  Not applicable: no remote was added or changed.
- [ ] Purchase-finished handlers (R2); ProcessReceipt assignments
  Not applicable: no purchase code was touched.
- [ ] Handler checks (E5, R3)
  Not applicable: no handler was touched.
- [ ] DataStore pcall (E4); SCHEMA_VERSION = N/A
  Not applicable: no DataStore code; no saved shape changed.
- [x] No magic numbers outside Config (the new tunables are Config.Bots rows; CLEAR_CELLS is derived from PathAgentHeight and BLOCK); no loadstring (E3); no permission flag false (E2)
- [x] Instances proved: no instance was created; the lock state was read on all three services
- [x] get_console_output: no new lines after the writes (Edit mode; only lines from earlier sessions)
- [ ] Play proof
  NOT RUN: Deadlock was running (ISSUES #1).

ISSUES:
#1 [MEDIUM]: The Q1-3 play re-runs were not run (a game was running)
Location: Studio session d00f28cd-e798-4731-8693-3571b0af2a91; game check at 2026-11-10T00:03:11Z.
Expected: the play session runs C129, C10 seeds 7 and 11, C124, C128 and the MoveTo regression.   Actual: the `deadlock` process was running, so no session started.
Impact: the new stuck rule and the collect fallback are LIVE code in Studio with no play proof. BotNav.MoveTo is used by every brain and by Commands, the hub brain included.
Fix: Game Master. When no game runs, route a play run to luau-scripter (or the playtester). The run sheet:
- Session A, with no ArenaHarness active:
  - H("ping")
  - H("t129Rule")
  - H("t129Stuck",{rule="velocity"}). It must come first. Expect reached=false.
  - H("t129Stuck",{}), H("t129Stuck",{fixture="spawn"}) and H("t129Stuck",{fixture="wall"}).
  - H("check",{id="C129"})
  - architecture.md walkthrough steps 1-15b (C01-C17, C128). Step 9 runs with seed=7. After it, run H("start",{mode="BedWars",bots=1,brains="auto",seed=11}) and H("check",{id="C10",matchId=<id>}). A kept earlier pass shows its re-run result after "re-run now:".
  - C18, then reset, then C19.
- Session B: architecture-arenas.md walkthrough steps 1-12 for C124 (ArenaMarks 9). It is kept apart because t124's MatchStarted listener judges every start.

#2 [LOW]: The architecture contract still describes the velocity stuck rule
Location: T-Interactive/games/voxelwars/architecture.md:178 (BotNav MoveTo), :238 (BedWars Collect) and :552 (Bots.StuckSpeed row).
Expected: the contract names the displacement rule and the new rows.   Actual: StuckSpeed is still listed, and none of the new rows are.
Impact: a playtester manifest built from the Config table looks for Bots.StuckSpeed, which no longer exists, and a review against the contract flags the new rule. C129 is not in the walkthrough or the `check` id list (:322) either.
Fix: architect or Game Master. Replace line 178 with:
  `  - Stuck detection (Q1-3): short of the goal (over ArriveDistance) and under StuckMoveStuds across the ground in StuckSeconds → Humanoid.Jump = true. A gap in MoveTo calls over StuckSeconds, or Stop, restarts the window. After StuckJumps jumps that did not free it, it sidesteps StuckSidestepCells blocks along the grid axis square to its way, for StuckSidestepSeconds, only when it stands on a block and every block the step crosses has ceil(PathAgentHeight / B) (2) free cells above it; with none, it jumps again.`
  Append to line 238's Collect item:
  ` It walks there with BotNav.MoveTo; once MoveTo flags Brain.Stuck, it goes by BotNav.PathTo until it is within reach (Q1-3).`
  Replace the line 552 row with:
  `| Bots.StuckMoveStuds | number | 1 | BotNav.MoveTo | flat studs a walking bot covers in StuckSeconds; a root pressed still can read 3 studs/s of velocity (Q1-3) |`
  `| Bots.StuckJumps | number | 2 | MoveTo | jumps before a sidestep |`
  `| Bots.StuckSidestepCells | number | 1 | MoveTo | blocks a sidestep goes, each one checked standable |`
  `| Bots.StuckSidestepSeconds | number | 0.6 | MoveTo | how long a sidestep walks before the goal again |`
  Also add C129 to the `check` ids at :322 and a walkthrough step for it, using the Session A order from ISSUES #1.

WAITING ON AIDEN:
- None

TOTAL: 3 scripts modified, 1079 lines (449 + 2368 + 262)
READY FOR REVIEW
