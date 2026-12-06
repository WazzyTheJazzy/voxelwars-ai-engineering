=== CYCLE 15 PATCHES R3 ===

### N1 — PlayerData changelog counts the local unfreeze
<<<<<<< FIND
four new functions and one dev op.
=======
five new functions (beginHandoff, endHandoff, isClosing, devHandoff and the local unfreeze) and one dev op.
>>>>>>> REPLACE

### N2 — Reviewer's additions-only list names unfreeze
<<<<<<< FIND
beginHandoff, endHandoff, isClosing and devHandoff, plus one dev branch.
=======
beginHandoff, endHandoff, isClosing, devHandoff and the local helper unfreeze (placed after canWrite, with the other new functions), plus one dev branch.
>>>>>>> REPLACE

### N3 — HarborRegistry E4 rule covers devExpire and every other adapter call
<<<<<<< FIND
`devSeed` writes `_mem` directly and calls no adapter method.
=======
`devSeed` and `devExpire` write `_mem` directly, with no yield, and call no adapter method. Every other adapter call anywhere in HarborRegistry, including `call()`, uses the `pcall(adapter.X, adapter, …)` form. The adapter's own table-field bodies touch only `_mem` and call no adapter method. No code line or comment line in HarborRegistry contains `word:SetAsync(`, `:UpdateAsync(`, `:RemoveAsync(` or `:IncrementAsync(`.
>>>>>>> REPLACE

### N4 — devExpire states how it deletes
<<<<<<< FIND
`devExpire(userId): string` removes that friend's `u_`, `h_` and `s_` and stops its refresh
=======
`devExpire(userId): string` deletes that friend's `u_`, `h_` and `s_` from `_mem` directly (no yield, no adapter call; see the Memory adapter's E4 rule) and stops its refresh
>>>>>>> REPLACE

### N5 — Terms: P0, the explicit zero seed
<<<<<<< FIND
and no Streak claim today). Session R uses it.
=======
and no Streak claim today). Session R uses it.
    - **`P0`** is `{"tutorialComplete":true,"fightComplete":true,"stats":{"chestsBanked":0,"valueBanked":0,"voyagesBanked":0}}`. A Rejoin seed merges into the stored profile (PlayerData devSeed: `base = deepCopy(old)`, then mergeSeed; mirror PlayerData.luau 394-437 and 1333-1334), so plain P would keep P1's `stats.chestsBanked = 1`. The zero has to be explicit. Merged over the stored profile, P0 resets the banked stats: TreasureComplete false, ungraduated, not gift-eligible. Session R's R4b uses it.
>>>>>>> REPLACE

### N6 — Graduation grep: a pattern whose hit set matches the specified code
<<<<<<< FIND
Graduation (the saved field is never written or read): `graduated%s*=` appears only in PlayerSchema's DEFAULTS row and in MatchmakingService's route-facts table (`graduated = graduatedOf(player)`);
=======
Graduation (the saved field is never written or read): `graduated%s*=[^=]` hits exactly these lines and no others:
           - PlayerSchema's DEFAULTS row `graduated = false`;
           - MatchmakingService's route-facts field `graduated = graduatedOf(player)`;
           - MatchmakingService's Voyage dev format literal `graduated=%s`;
           - Balance's `MinBankedVoyages` trailing comment (`-- graduated = …`), if the scripter kept it.
           The `[^=]` leaves out MatchmakingRules.route's `facts.graduated == true`.
>>>>>>> REPLACE

### N7 — Session R header
<<<<<<< FIND
R4b rejoins with P.
=======
R4b rejoins with P0 (an explicit zero, because a Rejoin seed merges).
>>>>>>> REPLACE

### N8 — R4b actually reaches TreasureComplete false, and proves it first
<<<<<<< FIND
then `Invoke("Rejoin", "<name>", P)`. P has stats.chestsBanked 0, so TreasureComplete is false. The console shows `route=Stay/FollowFriend`. Once DataState is Ready:
=======
then `Invoke("Rejoin", "<name>", P0)`. P0 sets stats.chestsBanked 0, so TreasureComplete is false. The console shows `route=Stay/FollowFriend`. Once DataState is Ready:
         - first (Server): `Players.<name>:GetAttribute("TreasureComplete") == false`. A true here voids R4b, because the `prompt=true` read below would pass with no AfterTreasure fix at all. Fix the seed and run R4b again; never change the expectation;
>>>>>>> REPLACE

### N9 — Step 5b allows the accepted fix-loop changes
<<<<<<< FIND
No other file changes since step 3 unless the ui-designer's report names it.
=======
No file changes since step 3 other than the fixes the step-4 reviewer loop and the step-4b sessions accepted (each re-reviewed to PASS) and the files the ui-designer's report names. Any other changed file is a stop.
>>>>>>> REPLACE

### N10 — Step 7c UI fix reopens playtester Test 5
<<<<<<< FIND
followed by step 5b's mirror, gate and review again.
=======
followed by step 5b's mirror, gate and review again, then roblox-playtester Test 5 again (plus the Layout read's minButtonPx if a Size or Position under CrewGui.VoyagePanel changed), all before step 8.
>>>>>>> REPLACE

### N11 — Hold row budgets from the current reserve
<<<<<<< FIND
from the 210 reserve (246 before cycle 14;
=======
from the 208 reserve (210 before cycle 15, 246 before cycle 14;
>>>>>>> REPLACE

=== DECISION SUMMARY R3 ===
No Studio access this round. The facts come from the mirror (gamemaster/src-mirror/ServerScriptService/Services/PlayerData.luau 394-437 and 1310-1348, TutorialService.luau 386-392), exploit-lint.mjs lines 74-86, and greps of architecture.patched2.md. I did not re-read anything in Studio.
1. FOLD (N5, N7, N8). The mirror confirms it: devSeed builds `base = deepCopy(old)` (line 1333), and mergeSeed only overwrites stats fields that the seed names (lines 403-411). So P kept chestsBanked 1 and R4b was vacuous. The TreasureComplete read is on the Server (`Players.<name>`), where TutorialService sets it (lines 386-392). That is the authority, and it matches findings 4 and 7.
2. FOLD (N6). I used the `[^=]` pattern and listed the hits by name. The hit set also names the Balance trailing comment from finding 8. The drill tables at 12240-12260 are execute_luau chunks, not Studio scripts, so script_grep never sees them.
3. FOLD (N3, N4). E4's regex (`\b\w+\s*:\s*(Set|Update|Increment|Remove)Async\s*\(` with no pcall in the 260 characters before it) is confirmed in exploit-lint.mjs. I added IncrementAsync because the regex covers it.
4. FOLD. Same fix as 1. P0 also carries voyagesBanked 0 (findings 1 and 7) to make it robust.
5. FOLD. Same fix as 2. I took the narrower-pattern alternative, with the hit list spelled out.
6. FOLD (N2).
7. FOLD. Same fix as 1.
8. FOLD. Same fix as 2. The Balance comment is listed as "if kept", so a scripter who drops it does not trip the drill.
9. FOLD (N1, N2). Confirmed: unfreeze is at spec line 6478, under "New functions, placed after `PlayerData.canWrite`".
10. FOLD (N9).
11. FOLD (N11). Lines 12693, 12711 and 15577 already say 208.
12. FOLD (N10).
Invariants hold. No patch touches PlayerSchema, the schema, Balance defaults or the dark switch, so the slice stays dark on live servers and PlayerSchema stays byte-identical to 8aab75b.

=== WAITING ON AIDEN ===
- None new. The cycle-15 entries already in waiting_on_aiden stand unchanged.

PATCHES COMPLETE