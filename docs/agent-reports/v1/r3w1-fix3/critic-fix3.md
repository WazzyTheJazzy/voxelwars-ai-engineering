=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Wave 1, fix round 3 (offline, the Game Master's Workflow A2): completeness critic
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Not called, reads included, as the task requires.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\fix3\reports\critic-fix3.md
Architecture: r3w1\design.md, r3w1\contract.md (739 lines, the fix3 text), r3w1\prep-report.md (the FIX3 section in full, round 2's APPLY PLAN and ROLLBACK), and the plan C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md ("Wave 1", "Containment", "Verification")
Task: Check that fix round 3 closed its list (F1-F6, F9, the delta calls from the applied S18, the gates), and write the Wave 1 test-play checklist.
Scope: FOCUSED (the fix-round-3 change set).
- Read: the 2 changed Sources as their full fix3 diffs (D01 FallService, 9 hunks; D02 GameplayHarness, 542 diff lines), with every changed function read to its end.
- Also read, in GameplayHarness: startMatch, duelsWithPlayer, waitDamageOpen, place, c170, t170Mark and Init. In CombatService: attack and Damage.
- Rebuilt with my own script: the 4 delta write and undo calls.
- Checked by hash, lint and plan text: the 8 isle calls. By structural diff against the repo: the 4 staged JSONs and architecture-arenas.md.
- Recomputed from the files on disk: 9 gate states.
- Read for the checklist: BotHarness (start, place, report, the loggers), FeelFx in full, Stance (double tap, typing, readServerStance, Debug), SkyWars (guarantee, refill, scoreboard), AudioProbe and CutsceneProbe (Run), Net, the Config rows and Interact's mining hook.
- 31 integration points in all.
Out of scope: the physics, exploit and publish lenses (review-fix3-correctness-r0 and review-fix3-publish-r1 hold them), fix 4 (its own round), and run-time behaviour (13a).
Completeness: GAP: FallService and GameplayHarness lines that are byte-identical to ROOT\new-r2 were not reread; rounds 0-2 reviewed them in full, and review-fix3-correctness-r0 read both files to their last line this round. Both tails were seen: `return FallService` (line 374) and `return GameplayHarness` (line 1971), each with a final LF.
Play session: none. No Studio call was made.

Inputs I took from disk: the prompt had no `Foreman findings:` line. I took the gate state from ROOT\gate\results.json, results-delta.json and the 29 `*-output.txt` files, as the round-2 critic did. The task names "the gates" as part of the list, so they are judged below.

FOREMAN FINDINGS: 2 received (1 blocking), both in the integrator's planted control copies. All 27 real tree states (S0-S19, R14-R17, D0-D2) read exit 0, MIRROR GATE PASSED, 0 findings and schema v4 b9bec3aff5c16421.
- F1 (CTL-F1) src-mirror\ServerScriptService\Server\Services\FallService.luau — FALSE POSITIVE.
  - It is the planted StyLua control: `local FallService={}` at line 77, which no written tree or call holds.
  - My StyLua 2.5.2 `--check` passes ROOT\new's FallService.
  - Non-blocking, so no GATE-CLEAN is needed.
- L1 (CTL-L1) src-mirror\ServerScriptService\Server\Services\FallService.luau:374 — FALSE POSITIVE.
  - It is the planted `print(undefinedControlGlobal)`. ROOT\new FallService.luau:374 is `return FallService`.
  - No GATE-CLEAN is needed: the control copy is never mirrored or written, and S18, D2 and S19 (the states the calls reach) exit 0.

FIX ROUND 3 CLOSURE (each item, evidence I made myself unless marked):

| Item | Closed | Evidence |
|---|---|---|
| F1 isle moves | yes | Structural diff of FIX\repo's JSONs against the repo. Bed Wars has 10 changed positions: Diag (+6, 0, +6) with its Tree_Far_Green, and team Home (0, 0, -9) with 7 team rows. Sky Wars has 10: Ruin (+3, 0, 0) with 6 rows, and Pillars (+6, 0, +6) with 2. Training has 23: Yard (0, 0, -9) with 18 rows, SideE +6 and SideW -6 with their trees. Every one equals critic #1's table and build-movement's. No other key changed. In the shapes file only `reach.gravity` changed, 196.2 -> 115 (CRLF -> LF, documented) |
| F1 reach table | yes | fix3\reports\reach-table.md: 19 isles failed at 115 before, 0 after. The tightest margin is +1.66 at 115 (Training SideE/SideW) and +9.00 at 196.2. Its formula is ArenaHarness reachOf; I recomputed SideE by hand: 24 x (31.45/115 + sqrt(2 x 61.3/115)) = 31.34 against a gap of 33 |
| F1 rebuild calls | yes | 8 calls in fix3\world. Their sha256 equal FIX\apply-delta.md rows 8-12, and U1-U3's equal review-fix3-publish-r1's. The art lib is 6af6846cbdd88b2e. All are ASCII, LF, no BOM, `--!strict` on line 1. My StyLua and Selene runs are clean |
| F1 undo | yes, with text gaps | U1-U3 exist, and review-fix3-publish-r1 verified them: FROM and TO swapped, the vectors negated. The hand-over text still misses the held-isle-lock case and names the wrong digest: #1 and #2. Nothing checks a full-look digest: #3 |
| F1 staged repo copies | yes | 5 files under FIX\repo\T-Interactive\games\voxelwars. Each is LF with no BOM and a final LF. architecture-arenas.md differs from the repo only in section 1a's table and its new paragraph, and its numbers match reach-table.md |
| F2 fallJudge | yes | bedFallJudge (GameplayHarness:1058-1071) requires: the Bed Wars row, dropJudge(seven), hit.ok, `#lethal == 1`, `fatal.attacker == nil`, a death, `death.at >= fatal.at`, `death.cause == "damage"` and `killer == bed.player`. CombatService.Damage calls TakeDamage before it fires "Damage", and Died runs on the humanoid's step. So the order holds, and stays a 13a reading (correctness-r0, not confirmed (b)) |
| F3 SpawnSafe rows | yes | MARKS.SpawnSafe (:1396-1398): `rowsOn = Modes.SkyWars.FallDamage == true and Training.FallDamage == true`, and `pass = rowsOn and ...`. The evidence prints each row |
| F4 Immunity and its control | yes | MARK_NAMES has 9 names with Immunity fourth, and c170 wants `#MARK_NAMES`. The control is `breakCombat("Knockback", true/false)`. duelsWithPlayer waits for damage to open both ways. In CombatService.attack (:231-260), a "rate" refusal returns before attackLog is written, and an "invulnerable" refusal writes it. So the real gaps are about 0.53-0.55 s and the control's 0.450-0.467 s at 60 Hz, against IMMUNITY_MIN_GAP 0.47 |
| F5 fall legs | yes | Training drops the first dummy at `dummy.Home`, a CFrame (Modes/Training :191 standAt; `.Position` read at :465). Sky Wars drops a bot after `Data.Released` at `StandOn(x, 0, z)`, the island's top (SkyWars Build: `Kit.Island(match, p.X, 0, p.Z, ...)`, cage at y 3). Duels asserts its row only: a flat floor, which the plan accepts ("Duels has no drop today"). fallControlFailed needs every measured leg to fail |
| F6 FallService pcall | yes | D01 (9 hunks): `pcall(sample, ...)` (:259) and `pcall(dealFall, p, landing.Damage)` (:278), and dealFall makes the five-argument Damage call. warnFailed is limited per key by WARN_REPEAT_SECONDS 30. warnedAt is cleared in OnRemoving (:369). The outer `pcall(tick, now)` stays. The cadence and the maths are unchanged |
| F9 contract text | yes, for its list, with new text gaps | Present: section 1's shared rows plus the "Shared rows and two strikes" list (critic #5). 2.8's colour and every-effect lines, 2.10's processed note, 2.11's grace and fault isolation (critic #6). Section 4's lock sentence and row 12b plus its detail block (review-publish-r2 #3, #4). 2.16's C65 and C59 (review-publish-r2 #5, #6). 9 marks in 2.15, 5 and 9. Open: two later texts (#4, #5) and fix3-contract #2 |
| Delta calls from the applied S18 | yes | I rebuilt L.build from each call's hunks. D01's 13 hunks turn new-r2's FallService into new's (14387 / 3595082669 / 375) byte for byte. D02's 36 do the same for GameplayHarness (68883 / 272551998 / 1972). DU01's 35 and DU02's 13 give new-r2's back exactly. The pre and post pins are D01 {159, 1506002480} -> {159, 2309166976} and D02 -> {159, 321746542} |
| Gates | yes | I recomputed the place digest from each gate copy's files, with 0 manifest mismatches. D0 is 159 / 1506002480, which is apply-studio-r2.md's applied S18. D1 is 159 / 2309166976, and D2 = S18 is 159 / 321746542. S19 is 159 / 2288338912, R17 156 / 2429429315 and S0 155 / 2423447168. D0 holds new-r2's two files, D1 the new FallService with the r2 harness, D2 and S18 new's. ROOT\new differs from ROOT\new-r2 in exactly those two files; Config is unchanged |

ISSUES: 10 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 10)

#1 [LOW]: The undo table has no row for a 12b stop with the isle lock still held, and its "after 12b" row starts with A0, which refuses there (review-fix3-publish-r1 #1, open)
Location: FIX\tools\make-apply-delta.mjs:153, which writes FIX\apply-delta.md:59 (section 2, the last row)
Expected: every state the hand-over can leave has an undo row that runs as written.   Actual: A0-claim refuses while any DevPlayLock is held. These leave `r3w1-isles` held: an I call that returns STOPPED, an I call that ends in a Luau error, and a session that ends before R0. The U calls do run under the held lock, because they match `^r3w1%-isles %d+$`, but no row says so.
Impact: fail-safe, with no player or script effect. An operator following the table stops with some sets moved and the isle lock on VoxelTest. K18 then refuses, so 13a cannot open until someone works out to skip A0. The Game Master is about to run this sequence, so the row is worth adding before step 8.
Fix: integrate — add the row below before line 153, then rerun make-apply-delta.mjs. No call bytes move. Until then the Game Master can use the row's text as written.
Current code (make-apply-delta.mjs:153):
```js
p(`| after 12b (any script state) | \`A0-claim.luau\`, \`U3-bedwars.luau\`, \`U2-skywars.luau\`, \`U1-training.luau\` (only the sets rebuilt), \`R0-release.luau\` (fix3\\world, with \`90_arena_art_lib.luau\` loaded), then the repo's JSONs back by git | the scripts do not move |`);
```
Replacement code (paste as-is):
```js
p(`| inside 12b, the isle lock still held (an I call returned STOPPED or a Luau error, or the session ended before \`R0-release.luau\`) | skip \`A0-claim.luau\` (it refuses while \`r3w1-isles\` is held): load \`90_arena_art_lib.luau\` again if the session ended, run the U call of each set whose I call returned OK (\`U3-bedwars.luau\`, \`U2-skywars.luau\`, \`U1-training.luau\`), then \`R0-release.luau\` (fix3\\world). A set that reads neither FROM nor TO is reported, never forced | the scripts do not move |`);
p(`| after 12b (any script state) | \`A0-claim.luau\`, \`U3-bedwars.luau\`, \`U2-skywars.luau\`, \`U1-training.luau\` (only the sets rebuilt), \`R0-release.luau\` (fix3\\world, with \`90_arena_art_lib.luau\` loaded), then the repo's JSONs back by git | the scripts do not move |`);
```

#2 [LOW]: FIX\world\plan.md expects round 2's digest, and its undo and rollback text miss the held-lock and Luau-error cases (review-fix3-publish-r1 #2, review-fix3-correctness-r0 #4, open)
Location: FIX\world\plan.md:60, :64 and :68. The file is unchanged since 16:09.
Expected: the plan names the state the calls run at and covers every way a call can end.   Actual:
- After the delta, every I call ends `scripts 159 / 321746542 unchanged`, but :68 says 1506002480.
- :60 always starts the undo with A0.
- :64 says nothing about a Luau error.
The calls pin no digest, so the calls themselves are right.
Impact: an operator reading plan.md alone can stop a correct run on a digest "mismatch", or be stuck with the isle lock held. Text only.
Fix: world-builder — replace the three lines. No call bytes or sha256 move.
Current text (:68):
```text
- The scripts are unchanged: each call's final line says `scripts <n> / <digest> unchanged`. At S18 expect 159 / 1506002480.
```
Replacement text:
```text
- The scripts are unchanged: each call's final line says `scripts <n> / <digest> unchanged`. After the fix-round-3 delta (FIX\apply-delta.md steps 1-6) expect 159 / 321746542 (S18'); the calls compare before with after and pin no digest.
```
Current text (:60):
```text
`A0-claim`, then `U3-bedwars`, `U2-skywars`, `U1-training` (any order, only the sets that were rebuilt), then `R0-release`. Each U call has FROM and TO swapped and the original spec from the unchanged JSON, the same pre-checks and post-checks, with the allowed vectors negated and a reach margin of only above 0 at 196.2 (the original layout is inside the 115 reach by design). After an undo the repo's JSONs must be restored too (git).
```
Replacement text:
```text
`A0-claim`, then `U3-bedwars`, `U2-skywars`, `U1-training` (any order, only the sets that were rebuilt), then `R0-release`. If the `r3w1-isles` lock is still held (an I call stopped or threw, or the session ended before R0), skip `A0-claim` (it refuses while any lock is held): load `world/90_arena_art_lib.luau` again if the session ended, run the U calls directly, then `R0-release`. Each U call has FROM and TO swapped and the original spec from the unchanged JSON, the same pre-checks and post-checks, with the allowed vectors negated and a reach margin of only above 0 at 196.2 (the original layout is inside the 115 reach by design). After an undo the repo's JSONs must be restored too (git).
```
Current text (:64):
```text
A failed call restores the old set from a clone and returns `STOPPED ... | rolled back, the set reads FROM again`. If it reads `NOT FROM: ...` stop and run the matching U call or report it.
```
Replacement text:
```text
A failed call restores the old set from a clone and returns `STOPPED ... | rolled back, the set reads FROM again`. If it reads `NOT FROM: ...` stop and run the matching U call or report it. If an I or U call returns a Luau error instead of an OK or STOPPED line, stop and run the same call again: it writes nothing unless the set reads its FROM, and its STOPPED line says what the set reads. If that is the call's TO, run the matching U call (or, after a U call, the I call), then go on from that state.
```

#3 [LOW]: The isle undo is exact in geometry, but nothing proves that rotation, colour, material, variant or transparency come back (review-fix3-publish-r1 #3, open)
Location: FIX\world\I1-training.luau:549 (`local snapBefore = snapshot(old)`) and :642-659 (the OK line). I2, I3 and U1-U3 have the same body.
Expected: an undo that restores today's sets exactly.   Actual: the calls pin the version, the isle and seat counts, BaseParts, every isle part's path, position and size, and every seated pivot. The look of a part is not compared.
Impact: cosmetic only, if WorldKit's look changed since the live sets were built.
Fix: world-builder — add the function after `snapshot` (I1:336) in all six calls, the `fullBefore` line, and the format change. Then run StyLua and Selene, and rerun gen.mjs and make-apply-delta.mjs in one pass with #1. This moves the six isle calls' bytes and sha256 (apply-delta rows 9-11 and their U rows), so do it before the Game Master starts 12b, or not this wave.
Current code:
```lua
local snapBefore = snapshot(old)
```
```lua
return string.format(
	"OK %s %s: %s -> %s | moved %d parts | reach margin %.2f at g %.1f (%s), %.2f at g %.1f (%s) | other sets %s | scripts %d / %d unchanged | %s",
	MODE,
	DIRECTION,
	describe(before),
	describe(after),
	moved,
	live,
```
Replacement code (paste as-is; the rest of the argument list stays):
```lua
-- Every BasePart of the set as it looks: path, position, rotation (degrees), size, colour, material, variant and
-- transparency, sorted. An apply's "before" and its undo's "after" must print the same number.
local function fullDigest(set: Instance): number
	local rows = {}
	for _, inst in set:GetDescendants() do
		if inst:IsA("BasePart") then
			local rx, ry, rz = inst.CFrame:ToOrientation()
			table.insert(
				rows,
				table.concat({
					inst:GetFullName(),
					v3(inst.Position),
					f3(math.deg(rx)) .. "," .. f3(math.deg(ry)) .. "," .. f3(math.deg(rz)),
					v3(inst.Size),
					inst.Color:ToHex(),
					inst.Material.Name,
					inst.MaterialVariant,
					f3(inst.Transparency),
				}, "|")
			)
		end
	end
	table.sort(rows)
	return djb2(table.concat(rows, NL))
end
```
```lua
local snapBefore = snapshot(old)
local fullBefore = fullDigest(old)
```
```lua
return string.format(
	"OK %s %s: %s -> %s | moved %d parts | set digest %d -> %d | reach margin %.2f at g %.1f (%s), %.2f at g %.1f (%s) | other sets %s | scripts %d / %d unchanged | %s",
	MODE,
	DIRECTION,
	describe(before),
	describe(after),
	moved,
	fullBefore,
	fullDigest(new),
	live,
```
Also add to plan.md "Undo": "U<k>'s `set digest A -> B` must end on I<k>'s first number."

#4 [LOW]: Contract 2.15 says only HitImmunity 0.5 s keeps every Immunity gap at 0.47 s or more, but the mark cannot tell 0.48 s from 0.5 s (review-fix3-correctness-r0 #2, open)
Location: r3w1\contract.md:505
Expected: the contract says exactly what the mark proves.   Actual: the refused swing at 0.45 s writes attackLog. So the next hit lands about max(HitImmunity, 0.45 + 1/12) after the last, and any HitImmunity from about 0.47 s to 0.53 s reads the same.
Impact: documentation only.
Fix: contract owner — replace the line. No code moves.
Current text:
```text
  - It passes when all of them land and the smallest gap between two landed hits is at least `IMMUNITY_MIN_GAP` (0.47 s). Only `Config.Gameplay.HitImmunity` (0.5 s) keeps every gap there: the swing made 0.45 s past a hit is refused ("invulnerable"), and a later one lands.
```
Replacement text:
```text
  - It passes when all of them land and the smallest gap between two landed hits is at least `IMMUNITY_MIN_GAP` (0.47 s). With `Config.Gameplay.HitImmunity` in force, the swing made 0.45 s past a hit is refused ("invulnerable"). That refusal also sets CombatService's rate gate, so the next hit lands about 0.53-0.55 s after the last. The mark therefore proves that HitImmunity is in force and above about 0.47 s; it does not measure 0.5 s exactly.
```

#5 [LOW]: Contract 2.15 does not describe the Fall mark's three legs, its every-leg control, or SpawnSafe's row test (review-fix3-correctness-r0 #3, open)
Location: r3w1\contract.md:507 (insert after it, before `- **Attribute:**`) and :516 (the Controls row)
Expected: the contract says what each mark asserts.   Actual: the code (F2, F3, F5) asserts what the text below says, and 2.15 says none of it.
Impact: documentation only. A reader briefed from the contract alone expects one Bed Wars match of about 20 s.
Fix: contract owner — insert the bullets and replace the Controls row.
Current text (:516):
```text
| Fall | `FallService._Break("Fall", true)` |
```
Replacement text (:516):
```text
| Fall | `FallService._Break("Fall", true)`; the control counts as failed only when every leg it measured failed (fix3) |
```
Insert after :507:
```text
- **Fall** (fix3, critic #4, review-correctness-r2 #1). Each run plays three legs, each in its own matches. Every leg first needs its mode's FallDamage row true, and Duels' row must be true too (a flat floor, so no drop):
  - Bed Wars: a FALL_DROP_BLOCKS (7) drop is one "fall" hit of 20 with no attacker. Then the player's hit, and a 25-block drop whose one "fall" hit, with no attacker, comes before the bot's death. That death has cause "damage" (never "void") and is credited to the player.
  - Training (skipped without Polish, but its row is still required): the first dummy's 7-block drop at its post is the same one hit of 20.
  - Sky Wars (idle bots, after `Data.Released`): a bot's 7-block drop onto its own island top, under its removed cage, is the same one hit.
  - The run takes about 80-100 s, so it runs with `background = true`.
- **SpawnSafe** (fix3, review-publish-r2 #2) also needs `Modes.SkyWars.FallDamage` and `Training.FallDamage` true. A false row fails it instead of passing it vacuously. A false Bed Wars row already fails its control.
```

#6 [LOW]: A body whose sample keeps failing keeps its last track, so Falling() can keep answering "falling" from stale data (review-fix3-correctness-r0 #1, deferred)
Location: ServerScriptService.Server.Services.FallService:259-262 (tick)   (mirror: new file ServerScriptService/Server/Services/FallService.luau:259)
Expected: a fault costs only that body's step (contract 2.11, "Fault isolation").   Actual: `seen[p] = true` keeps a failing body's track. A fault that starts mid-fall leaves it airborne, with a negative Vy, so each of p's hits crits until a sample succeeds. No caller path is known to throw.
Impact: none known today.
Fix: luau-scripter (Movement owner) — at the next real FallService write, not this round: it moves W03, every digest from S3 and the delta. Add the contract 2.11 sentence in the same touch: "A failed sample keeps the body's track for its landing, with its speed zeroed, so Falling is false until a sample succeeds."
Current code:
```lua
					local ok, err = pcall(sample, match, p, now, params, landings)
					if not ok then
						warnFailed(p, "a sample", now, err)
					end
```
Replacement code (paste as-is):
```lua
					local ok, err = pcall(sample, match, p, now, params, landings)
					if not ok then
						-- The track stays for its landing, but with no stale speed: Falling is false until a sample works.
						local stale = tracks[p]
						if stale then
							stale.Vy = 0
						end
						warnFailed(p, "a sample", now, err)
					end
```

#7 [LOW]: The task's premise is stale: the round-2 apply has finished, and ROOT\apply\calls no longer holds round 2's calls
Location: this task's text ("the Game Master is applying W01-W18 from ROOT\apply\calls (the reviewed round-2 Sources) ... Never change ROOT\new-r2 or ROOT\apply\calls"); ROOT\reports\apply-studio-r2.md; ROOT\apply\calls and ROOT\apply\calls-r2
Expected: the place state and call folders the task names are the ones the Game Master uses.   Actual:
- apply-studio-r2.md records the round-2 apply as done: W01-W18 OK, then X1 at 2026-11-23T21:12:06Z, place 159 / 1506002480. The repo HEAD c1e42d54 says the same.
- integrate-fix3 then regenerated ROOT\apply\calls as lib r3w1-apply-lib-2: 56 calls, whose W03 creates the 14387-byte FallService.
- Round 2's 55 calls are kept in ROOT\apply\calls-r2, lib-1, 217,720 bytes. Every size equals plan-r2.json, and W03 there still creates 12086 / 2353448653.
- ROOT\new-r2 equals the applied Sources. ROOT\new's Config equals new-r2's.
Impact: none to the place.
- The "never change apply\calls" rule was broken in letter, but only after the apply had finished.
- Every lib-2 call refuses at S18r2: K00 needs S0, K18 needs 321746542, and each lib refuses the others' calls.
- A Game Master following this task's wording for a round-2 restore would reach for the wrong folder, and be refused.
Fix: Game Master, no code. For the applied round-2 state, use FIX\apply-delta.md: the delta calls in apply\delta\calls, then 12b, then lib-2's apply\calls from step 13. Use apply\calls-r2 only for round 2's own restore to S0 (apply-delta.md section 2, row 6). Correct the wording in the next computed task.

#8 [LOW]: Main.server.luau still has no final `return` (critic #7, review-publish-r2 #1; not in this round's list)
Location: ROOT\new\ServerScriptService\Server\Main.server.luau:263, `print(string.format("[VoxelWars] Server ready with %d modes", #modes))`
Expected: the hard rule's final return.   Actual: the last line is the print (a Script, so no effect at run time).
Impact: none at run time.
Fix: luau-scripter (Movement owner) — append a blank line and `return`, ending with LF, at the next Main write. It moves W13 and every digest from S13, so not in this delta.

#9 [LOW]: Fix 4's GameplayHarness patch must land as a hunk on ROOT\new, never as a copy of a patched new-r2 (review-fix3-correctness-r0 #5, open; FIX\apply-delta.md section 0 forbids KH-apply here)
Location: ROOT\fix4\reports\fix4-crit.md (drafted against new-r2's 1714 lines); ROOT\new\ServerStorage\VoxelTest\GameplayHarness.luau (1971 lines)
Expected: the next harness write carries F2-F5 and the Immunity mark, plus fix 4's Crit change.   Actual: a whole-file copy of a patched new-r2 would drop the ninth mark, the three Fall legs, the stricter judge and SpawnSafe's rows. critHit and MARKS.Crit (ROOT\new :872-965) are byte-identical to new-r2's, so the hunk route is safe.
Impact: a lost round of test fixes, and a chain that no longer matches ROOT\new. D02 and K18r2 refuse any unreviewed source, so nothing breaks silently in Studio.
Fix: integrate — apply fix 4's Crit change as a hunk to ROOT\new. Then rerun the chain, `gen-delta.mjs --from <the state Studio holds> --from-chain <its chain>`, the gates and both replays. Never force a claim.

#10 [LOW]: The plan's C170 table and Wave 1 Verification lines are behind the harness (fix3-tests #6, review-publish-r2 #7; the Game Master's file)
Location: C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md:229 (the Fall row), the C170 table (no Immunity row) and :337
Expected: the plan names what C170 and the reruns check.   Actual:
- There is no Immunity row.
- The Fall row covers Bed Wars only.
- :337's rerun list lacks AudioHarness C107 and C109, though FIX\apply-delta.md row 16 names C107, C108 and C109.
Impact: documentation only. apply-delta.md and fix3-tests.md are already right.
Fix: Game Master — after :227 (SprintHit, matching MARK_NAMES' order), add `| Immunity | The smallest gap between two hits that land on one bot is at least 0.47 s; the build before's 0.45 s fails it |`.
Current text (:229):
```text
| Fall | A 7-block drop deals 20 with no attacker; hit and then dropped 25 blocks, the death credits the hitter |
```
Replacement text:
```text
| Fall | In Bed Wars, Training and Sky Wars (after the cages open) a 7-block drop deals 20 with no attacker; in Bed Wars, hit and then dropped 25 blocks, the death credits the hitter; Duels' FallDamage row is on |
```
Current text (:337):
```text
   - **Wave 1:** C170 plus reruns of MetaHarness C54-C62, BotHarness C01-C19, TrainingHarness C63-C103, C108, C124.
```
Replacement text:
```text
   - **Wave 1:** C170 (9 marks) plus reruns of MetaHarness C54-C62, BotHarness C01-C19, TrainingHarness C63-C103, AudioHarness C107, C108 and C109, and C124 (at 196.2 in Edit and at 115 in the 13a play session).
```
Carried, not counted (other owners, already filed):
- Config.luau:753's singular "the floor ray" comment, which waits for the next real Config write;
- contract 2.10's sprint-end bullet (fix3-contract #2).

WAVE 1 TEST-PLAY CHECKLIST: written to C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\fix3\testplay-checklist.md (LF, no BOM, ASCII).
- Its Luau (the R0 recorder, the R1 reader and 9 one-line reads) parses clean in Selene 0.29.0: 0 errors, 0 parse errors. The only warnings are `shared` and one-line style.
- Set-up: gravity on both sides, reduced motion, the recorder.
- A, C6: double-tap W gives Stance Sprint and WalkSpeed 20.8, and logs W's processed flag.
- B, C6: "ww" typed in chat leaves Walk.
- C, C1's client half: sprint, hit, hold W for 1 s. Stance stays Walk at 16, and Stance.Debug says not sprinting.
- D, C3: crit 1.5x on the server, HitCrit in AudioMix's log, 6 Neon ffec96 pieces.
- E1: the Sky Wars cage-release jump, recorded for Aiden (expected 5).
- E2, S1: the guarantee from the harness report's inventory and Armor.
- E3, S2: the refill from Hud_Title and the "Refill in" lines.
- F, Bed Wars: a sprint hit (12-19 studs), a crit, a 5-block fall dealing 10, and a void kill credited to @player.
- G, C7: chips during a timed break, BreakPieces on the break, none after 1 s.
- H: the hub walk at 115, with the jump-reach numbers, an ON line after each landing and a 196.2 control.
- Data.RefillAt cannot be overridden for a match with the player in it: BotHarness `start` forwards only Meta and ForcedRoles. So E3 waits the real 3:00; C170's Refill mark proves the 12 s / 24 s override with bots.

KID SAFETY:
- Paid grants: no purchases in the change set. FallService, GameplayHarness, the delta and isle calls, and the checklist's chunks contain no MarketplaceService, Prompt*Purchase, PurchaseFinished or grant.
- ProcessReceipt count: 0 added. The place's one assignment stays in ReceiptService, and exploit-lint is clean in all 27 states.
- PolicyService: not applicable. No paid random item or trade is added; Sky Wars chests and refills are free match loot rolled on the server.
- Free text between players: none added. The checklist's chat step sends "ww" through the existing TextChatService chat in a solo Studio session; no TextBox is created.
- Client-supplied amount/reward/position/outcome: none. No remote is added or changed (remote-audit: 28 handlers / 55 callers in every state). FallService takes no client input. The harness is reached only through the Studio-only HarnessCall, and the checklist's Client chunks only listen and read.

VERIFIED CORRECT:
- Security: no handler or remote changed. t170Mark still checks the mark name against MARKS and refuses while busy. GameplayHarness.Init asserts Studio and returns with the switch off.
- Data: no DataStore, profile or schema code. schema-guard reads v4 b9bec3aff5c16421 in all 27 states.
- Memory and lifecycle: warnedAt and tracks are cleared in OnRemoving. Every Fall leg and the Immunity mark close their sessions, and restoreAll runs on error. The checklist's recorder keeps its connections in `shared.W1Rec.conns` and disconnects them on reinstall and at the end.
- Cross-system:
  - the delta's hunks against new-r2 and new (rebuilt);
  - the gate copies' digests against digest-chain.json and digest-chain-r2.json (recomputed);
  - FIX\repo's JSONs against critic #1's rows (diffed);
  - the isle calls' sha256 against apply-delta.md;
  - StandOn, Kit.Island and the cage height for the Sky Wars leg;
  - dummy.Home's type for the Training leg;
  - CombatService's attackLog order for Immunity, and its Damage event order for F2;
  - for the checklist: the BotHarness report fields; the Remotes Combat_Hit, Block_Changed, Inventory_Sync, Hud_Title and Hud_Scoreboard; AudioProbe and CutsceneProbe Run; and the FeelFx piece name, folder, colour, material and park rule.
- Conventions: both Sources and all 8 isle calls have `--!strict` on line 1, are LF with no BOM and a final LF, and are under 200,000 characters (14,387 and 67,087). StyLua 2.5.2 `--check` exits 0 and Selene 0.29.0 gives 0/0/0, with both controls live. The repo's `git status` is clean.
- Not confirmed (static read; each is a 13a step):
  - (a) that the live ArenaDecor sets read FROM: run A0, then I1, and read the line;
  - (b) Immunity's 60 Hz assumption: run t170Mark Immunity with Studio's display awake;
  - (c) bedFallJudge's death-after-hit order: Fall's real evidence;
  - (d) that a Client `execute_luau` keeps `shared` between chunks: checklist 1.4; the one-line reads are the fallback;
  - (e) that `user_keyboard_input` gives chat key presses as InputBegan events: Step B's NOT EXERCISED rule;
  - (f) C124 Sets at 115: in the 13a session;
  - (g) that the repo generator, run on the staged JSONs, equals FIX\gamecopy\world: plan.md:69's diff;
  - (h) Studio's state now: K18r2 decides.

WAITING ON AIDEN:
- None. The Sky Wars cage-release jump (checklist E1) is a feel note for his play pass, not a gate.

FIX ORDER:
1. #1, then #2: text only, before the Game Master reaches apply-delta.md step 8. No call, Source or digest moves.
2. #3, if taken: only before 12b starts. It moves six isle calls, so rerun gen.mjs and make-apply-delta.mjs once, together with #1.
3. #4, #5 and #10: text, any time.
4. #7: the Game Master's wording, now.
5. #9: when fix 4 lands, before any rerun of the chain or the delta.
6. #6 and #8: with the next real FallService or Main write.
None of the ten blocks the delta, 12b or 13a.

VERDICT: PASS
