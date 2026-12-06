=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Waves 2 and 3 (offline prep, the Game Master's Workflow B)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Not used: offline task, no Studio call of any kind.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2\reports\contract-requests.md
Architecture: r3w2\design.md, the plan C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md ("Wave 2", "Wave 3"), r3w1\contract.md, r3w2\contract.md
Mode: E cross-cutting (the contract-requests pass: builders' Config requests and cross-owner issues, settled in the contract, offline)
Task: Apply the builders' Config row requests, and settle cross-owner issues in the contract.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- None. There were no Config requests, and no decision needed a row. Config.luau (sha256 ab5f76be...) and Net.luau (71e71026...) are byte-identical to the first contract pass.

CONTRACT MODIFIED:
- ROOT\contract.md (880 -> 1001 lines, LF, no BOM): decisions recorded, no cross-file name renamed
  - 3.3 and 8: Knockback's parameter is `velocity` (issue 8). The guard `if not match.Mode.NoKnockback then` stays the caller's (issue 6).
  - 3.8: the button is visible for 3 s today, because both moments hide at 3 s. ShowSeconds = 8 is the cap (issue 10).
  - 3.9 (tests owner, not built yet):
    - `t171PlayAgain` "start" waits for Playing, arms the End after `PLAY_AGAIN_END_AFTER = 5` (a LoopHarness constant), and answers at once with `endsIn` and `closesIn`.
    - Walk step 3 polls `"state"` until `shown`, then presses once.
    - The walk never presses the Lobby key (issues 10 and 11).
  - 6: precondition for step 10c (steps 1a to 9 landed, issue 15), and the rollback reverts Config last (issue 14).
  - 6.1 (new): the apply-time BASE check for every file, with sha256 digests for orig and new, the rebuild script for each file, and the KnockbackHold dependency (issue 7).
  - 6.2 (new): the check for each write (read-back, then get_console_output). Strict analysis is judged once, after step 9 (issues 9, 12, 16).
  - 11 (new): the decision table and reasons for all 16 issues, and two notes for the reviewer.

REMOTES:
- None new, and no argument changes. Queue_Request ("Join", modeId) and Lobby_Snapshot are unchanged (contract 3.8).

INTERFACE CONTRACT:
- Full text: r3w2\contract.md. Section 11 holds this pass's decisions.
- Decisions:
  - #1 HUD label: ACCEPTED + DEFERRED. MatchHud would read a name-only line as a team row, so the fix waits for a MatchHud change.
  - #2 AudioHarness: ACCEPTED.
  - #3 Blurb: DEFERRED.
  - #4 default expression: ACCEPTED (BedWars line 449 matches CombatService line 319) + DEFERRED.
  - #5 TNT row: CONFIRMED.
  - #6 NoKnockback guard: CONFIRMED (ExplosionService line 215).
  - #7 BASE drift: AMENDED for every file.
  - #8 velocity: AMENDED.
  - #9, #12, #16 strict check: AMENDED (6.2).
  - #10 3 s window: ACCEPTED + AMENDED (3.8, 3.9).
  - #11 Join after the Lobby key: ACCEPTED + DEFERRED.
  - #13 BedWars pieces: CONFIRMED (explosivesOn at 91-97, the TNT row at 189-191, the bot refusal at 714-720).
  - #14 and #15: CONFIRMED + AMENDED (6).
- Authority: unchanged. The server decides every purchase, upgrade, tier, fuse, block break, damage and throw. The client only fires the existing Queue_Request("Join", modeId).

INSTANCES CREATED:
- None (offline)

ASSETS USED:
- None

SCHEMA MODULE: N/A (no saved data changes)

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every orig equalled its BASE at 16:49 (cmp: Config, CombatService and Main against r3w1\new; Net, Theme, BedWars, ShopService, VoxelService and Rewards against the mirror). The digests are in contract 6.1.
- [x] Config.luau and Net.luau: StyLua --check exit 0 and Selene 0/0/0 (re-run). They are unchanged, and `diff orig new` on Config shows only its five insertions.
- [x] Every cited line was checked in r3w2\new:
  - BedWars 91-97, 189-191, 714-720 and 449;
  - ExplosionService 215 and 219;
  - CombatService 319;
  - the Rewards hook's "press" and "state" behaviour, which the amended walk relies on;
  - MatchHud renderScoreboard (mirror 376-423);
  - QueueService's gap handling (mirror 228-256).
- [x] Every contract name in sections 3 and 8 appears in its defining and using files (grep of r3w2\new).
- [x] Wave 1's fix round 4 (r3w1\fix4) changes KnockbackHold only, with its API unchanged. CombatService in r3w1\new still hashes 29854e05...
- [x] The contract file is LF, has no BOM and ends in an LF. The repo is unedited (git status clean), and r3w1 was only read.
- [ ] Instances proved with search_game_tree / inspect_instance
  Not applicable: offline task, Studio forbidden.
- [ ] get_console_output clean
  Not applicable: offline task, Studio forbidden.

ISSUES:
#1 [MEDIUM]: LoopHarness must follow the amended contract 3.9
Location: ServerStorage.VoxelTest.LoopHarness (tests owner, not yet built) and the GM's C171 PlayAgain walk
Expected: "start" ends the match PLAY_AGAIN_END_AFTER (5) seconds after Playing and answers at once with endsIn and closesIn, and walk step 3 polls "state", then presses.   Actual: the first contract pass ended the match at once and pressed once, which a 3 s button and MCP latency can miss.
Impact: without the amendment, the real PlayAgain run can fail for the wrong reason (pressed false).
Fix: luau-scripter (tests): build to contract 3.9 as amended. Game Master: run the walk as written.

#2 [LOW]: The Play again button is visible for 3 s
Location: MetaConfig Meta.MatchHud.EndMomentSeconds = 3; Config.Match.EliminateDelay = 3
Expected: design.md, "for ShowSeconds and while the title shows".   Actual: the title hides first, so the button shows for 3 s.
Impact: a player has 3 s to tap it. The computer-player's "use Play again" step must click within 3 s of the title.
Fix: Game Master. Put it in Aiden's play notes. If 3 s feels short, the retune is one MetaConfig row, up to ShowSeconds 8 (contract 11.1, item 10).

#3 [LOW]: Follow-ups for next_planned
Location: contract 11.1, items 1, 3, 4 and 11
Expected: n/a.   Actual: four limits ship as they are, because the fix belongs to an owner outside this wave:
- MatchHud keeps the timer line's label;
- the shop payload carries the Blurb;
- CombatService passes its default to the hook;
- an optional delayed Play again fire step.
Impact: polish only. The switch rule and server authority are unaffected.
Fix: Game Master records them in next_planned (client, shop and client, architect, client).

#4 [LOW]: The client report's line counts are one short
Location: reports\build-client.md (Theme 2578, Rewards 1974)
Expected: 2579 and 1975 (wc -l on the files).   Actual: the report's counts are one less. Character counts match the files.
Impact: none. The files are the ones the report describes. Contract 6.1 has the real counts.
Fix: none needed; noted for the reviewer.

WAITING ON AIDEN:
- None

TOTAL: 0 scripts changed (Config 3033 and Net 161 lines, unchanged), plus contract.md (1001 lines)
READY FOR REVIEW
