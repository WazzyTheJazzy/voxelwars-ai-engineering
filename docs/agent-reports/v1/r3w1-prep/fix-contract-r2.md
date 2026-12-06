=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Wave 1 (offline prep, the Game Master's Workflow A), fix round 2, contract owner
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Not called. The task is offline and the mirror equals Studio.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\reports\fix-contract-r2.md
Architecture: r3w1\design.md, the plan's "Wave 1: the fight and the fall" (C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md), r3w1\contract.md
Mode: B targeted fixes
Task: Add the missing Config.Gameplay.Fall.FootprintStuds row and its type, and bring contract 2.1, 2.11 and 9.8 up to the five-ray floor with the level-ray rule (review-correctness-r1 #1 and review-publish-r1 #1, the same defect).

Read first: design.md in full, the plan's Wave 1 section, luau-notes.md (Luau-through-MCP, strict, mirror and gates, gotchas), contract.md 2.1, 2.11, 8 and 9, both round-1 reviews, my round-1 report, and FallService.luau in ROOT\new (floorUnder and sample). I checked against the mirror: orig\Config.luau is byte-identical to the mirror (`cmp`). CharacterRig.Build sets CanCollide true only on the Torso, so the root and the Hitbox do not collide. Torso is 8 x 12 x 4 px at PxStuds 0.1875 (1.5 x 0.75 studs across).

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config (ModuleScript, 2814 -> 2816 lines; 91,490 -> 91,610 bytes): adds the FootprintStuds type field and row that FallService.floorUnder reads [surgical, 2 unique-string insertions]
  - Line 82, in `export type FallRows`, after `GroundStuds: number,`: `	FootprintStuds: number,`
  - Line 756, in `Gameplay.Fall`, after the `GroundStuds = 0.6` row: `			FootprintStuds = 0.8, -- the side floor rays start this far out along X and Z (FallService)`
- ROOT\contract.md (contract, not a script; 682 -> 685 lines)
  - 2.1: `FallRows` gains `FootprintStuds: number`, and the `Fall` row gains `FootprintStuds = 0.8`.
  - 2.11 "Floor":
    - Five downward rays: one at the root's middle and four `FootprintStuds` out along +X, -X, +Z and -Z.
    - The level-ray rule: a side ray runs only when a level ray from the middle ray's start to that side ray's start meets nothing. The rule's reason is given: only the torso collides, so a wall face can sit 0.375 studs from the middle.
    - `floorTopY` is the highest hit among the rays that ran. The same RaycastParams apply to every ray.
    - Grounded when `feet - floorTopY <= GroundStuds`. The cost is at most 9 rays per sample.
  - 2.11 "Landing": `floorTopY` is "the highest hit Y among the floor rays that ran".
  - 9.8: `Fall.FootprintStuds` is listed with the other added Fall rows.

REMOTES:
- None. Nothing in this fix adds or changes a remote, and Config holds no handler.

INTERFACE CONTRACT:
- Attributes: none added or changed.
- Config keys: `Config.Gameplay.Fall.FootprintStuds = 0.8` (studs; type `Config.FallRows.FootprintStuds: number`). Its only reader is ServerScriptService.Server.Services.FallService (floorUnder: `local side = offset * rows.FootprintStuds`).
- Authority: unchanged. FallService runs on the server and reads the floor with its own raycasts. No client value takes part.

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: N/A. No saved data changes; the schema baseline is untouched.

FIXES APPLIED:
- #1 [HIGH] (review-correctness-r1 #1) ROOT\new\ReplicatedStorage\Shared\Config.luau and ROOT\contract.md 2.1, 2.11, 9.8: the FootprintStuds type field and row are added, and the contract Floor text now describes the five rays plus #2's level-ray rule.
  VERIFIED:
  - `diff -u` against the round-1 Config (gate\S1 copy, sha256 51ed7af8..., the hash my round-1 report gave) shows exactly two `+` lines and nothing else.
  - A read-only copy of integrate\crosscheck-r1.mjs check 5 now reports "12 aliases; every row exists". In round 1 it reported "MISSING FallService: rows = Gameplay.Fall, reads rows.FootprintStuds". The copy is scratchpad\fix-contract-r2-lint\rows-check.mjs, and it writes nothing.
  - The same script finds the FallRows type and the Gameplay.Fall table identical (11 keys).
  - I ran it again after the Movement owner's FallService write landed (14:59); the result was the same.
- #1 [HIGH] (review-publish-r1 #1) is the same defect and the same two insertions. The contract text is as the issue gave it, plus the level-ray rule that correctness #1 asks for. I did not copy one part of this issue's row comment; see ISSUES #2.
  VERIFIED:
  - The switch line `Enabled = false, -- the master switch: the wave's last write` occurs exactly once, so integrate's SWITCH_OLD still matches.
  - StyLua and Selene are clean on Config with the switch off and with it on (below).

VERIFICATION:
- [x] File read back. `--!strict` is on line 1 and `return Config` is the last line. A Python byte count gives 0 CR, no BOM (first bytes `2d 2d 21`) and a final LF. 2816 LF, 91,610 characters (under 200,000). sha256 d9202b6dc77178edd771ece50bcc3200df54e9e6a199d2dfe2884658fad014dc.
- [x] contract.md read back: 0 CR, no BOM, a final LF, 685 lines. FootprintStuds appears at lines 92, 113, 353, 354 and 676.
- [x] Remote cross-reference: no remote was added or changed (R1 unaffected).
- [x] Purchase-finished handlers: none touched. ProcessReceipt assignments in Config: 0, unchanged.
- [ ] Every handler: RateLimiter, typeof, range, existence, state
  N/A: this fix touches no handler.
- [ ] DataStore writes with pcall and retry; SCHEMA_VERSION
  N/A: Config makes no DataStore call, and the schema is unchanged.
- [x] No magic numbers: 0.8 is now a Config row, and FallService reads it from there. No loadstring (E3), no permission flag set false (E2).
- [x] Switch rule:
  - The new row is data. FallService, its only reader, is required only with the switch (or the Studio preview) on, and no code iterates Gameplay.Fall. A grep of ROOT\new finds no loop over Config.Gameplay, GAMEPLAY or a Fall table.
  - With `Config.Gameplay.Enabled == false` every file behaves exactly as in round 1, which is today's build.
- [x] StyLua 2.5.2 and Selene 0.29.0:
  - I found the binaries the way T-Interactive\pipeline\lib\lint.mjs resolves them: STYLUA_BIN and SELENE_BIN are unset and there is no ~/.local/bin binary, so both come from T-Interactive\pipeline\vendor.
  - They ran with games\voxelwars\stylua.toml and selene.toml in scratchpad\fix-contract-r2-lint, on new\Config.luau and on a switch-on copy (SWITCH_OLD -> SWITCH_NEW, the S19 / 13b state).
  - StyLua `--check`: exit 0. Selene: 0 errors, 0 warnings, 0 parse errors, exit 0.
  - Both controls fired: StyLua exit 1 on an unformatted control, and Selene exit 1 on an undefined-global control.
- [ ] Luau strict type check
  There is no luau-analyze binary on this machine. By reading: FallService annotates `rows: Config.FallRows` and reads `rows.FootprintStuds` as a number. The type now declares that field and the table supplies it. Studio's Script Analysis is the real check at the write.
- [ ] Instances proved with search_game_tree / inspect_instance
  Offline task: nothing was created and no Studio call was made.
- [ ] get_console_output clean
  Not run, because nothing was written to Studio.

ISSUES:
#1 [HIGH]: The integrate step must rerun, because Config's bytes moved
Location: ROOT\new\ReplicatedStorage\Shared\Config.luau (W01); ROOT\integrate\*, ROOT\diffs, ROOT\gate, ROOT\digest-chain.json
Expected: the diffs, gate states S0-S19 and R14-R17, the digest chain, transport and crosscheck match new\.   Actual: they were computed from the round-1 Config (2814 lines, 91,490 bytes, sha256 51ed7af8...). It is now 2816 lines, 91,610 bytes, sha256 d9202b6d.... FallService also changed this round (Movement owner, correctness #2).
Impact: W01's hash and every digest from S1 on are stale until the rerun, and the planted copies in gate\ still hold the old Config. integrate\crosscheck-r1.json still records the FootprintStuds failure.
Fix: luau-scripter (integrate). Rerun diffs, gates, chain, transport and the cross-check. SWITCH_OLD still occurs exactly once, so chain.mjs and gate.mjs need no change. I did not run integrate, because it writes ROOT\integrate, ROOT\diffs, ROOT\gate and digest-chain.json, which are outside the files I own.

#2 [LOW]: Part of review-publish-r1 #1 not applied as written: the row comment's reason
Location: ReplicatedStorage.Shared.Config, line 756
Expected (publish #1): `-- the floor rays also start this far out along X and Z (inside the hitbox's 0.9)`.   Actual: `-- the side floor rays start this far out along X and Z (FallService)`, the wording from correctness #1.
Impact: none at run time.
- The reason in parentheses is wrong (review-correctness-r1 #2): the Hitbox does not collide (CharacterRig.Build sets CanCollide true only on the Torso), so walls do not stay 0.9 studs away.
- A comment that says otherwise would invite a later fixer to drop the level-ray guard.
Fix: reviewer to judge; no change proposed.

#3 [LOW]: The contract's level-ray text depends on correctness #2 landing in FallService
Location: contract.md 2.11 "Floor"; ROOT\new\ServerScriptService\Server\Services\FallService.luau floorUnder (Movement owner)
Expected: the contract and the code agree.   Actual: they agree now. The Movement owner's FallService (written 14:59 this round) has the level ray `workspace:Raycast(centre, side, params) == nil` before each side ray's down ray `workspace:Raycast(centre + side, down, params)`. The middle ray always runs, and every ray uses the same params, exactly as 2.11 now says.
Impact: if the reviewer rejects correctness #2 and FallService goes back to plain five rays, the "level-ray rule" bullet and the 9-ray cost line in 2.11 must come out.
Fix: luau-scripter (contract owner), only in that case: delete those two bullets. Nothing to do otherwise.

#4 [LOW]: Contract-owner LOW fixes not in this round's list
Location: contract.md 2.8, 2.10, 2.11 (the third reset), 2.14 (review-correctness-r1 #4); contract.md 4 and 2.16 (review-publish-r1 #5 to #8)
Expected: the Game Master decides their scope.   Actual: this round listed only the two HIGH issues, so I did not apply these. The 2.11 third reset still reads "every sample during SpawnGraceSeconds after Spawned". The code counts from the life's first sample.
Impact: documentation only. Nothing runs differently.
Fix: Game Master. Assign them to the contract owner next round, or waive them. Each reviewer gave the exact replacement text.

#5 [LOW]: Two comments still say "the floor ray" in the singular
Location: Config.luau:753 (`RayUpStuds = 1, -- the floor ray starts this far above the feet`); FallService's own comments (Movement owner)
Expected: wording that matches the five rays.   Actual: a singular "ray". It is still true of each ray.
Impact: none. I left it alone, because the fix asked for exact insertions only.
Fix: optional, any later Config round: "the floor rays start this far above the feet".

WAITING ON AIDEN:
- None. This is test-plumbing data under a switch that stays off. No publish, questionnaire, pricing or spending is involved.

TOTAL: 1 script (Config, 2816 lines) and contract.md (685 lines)
READY FOR REVIEW
