=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Wave 1, fix round 3 (offline, the Game Master's Workflow A2), publish-lens review round 1
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Not called at all, reads included, as the task requires.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\fix3\reports\review-fix3-publish-r1.md
Architecture: ROOT\design.md, ROOT\contract.md (739 lines, sha256 c6a928ad..., unchanged since round 0; sections 2.16, 4 and 10 read), ROOT\prep-report.md (the FIX3 section in full, plus round 2's APPLY PLAN and ROLLBACK pointers and its S14 row), the plan C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md (Wave 1 lines)
Task: Re-review fix round 3 through the publish lens after integrate-fix3-r1. Covers the delta S18r2 -> S18', the full chain S0..S19', step 12b, the gates, the switch rule, the staged repo copies, and the 7 issues from review-fix3-publish-r0.
Scope: MEDIUM (publish lens only).
- Read in full:
  - the 2 changed Sources: FallService (375 lines) and GameplayHarness (1972 lines), 2,347 lines;
  - the delta lib (00-dlib-1, 432 lines; 00-dlib-2, 417 lines) and every delta call;
  - lib-2's data block and the claim, switch-on, rollback, preview, create and destroy calls (K18, K19, P0, P1, S13, C01, W03, W05 p1-p4, U15, U17, E03, E05);
  - the isle calls A0 (64 lines), R0 (34) and I1 (659). I2, I3 and U1-U3 have bodies byte-identical to I1's, and their headers were checked against fingerprints.json;
  - FIX\apply-delta.md, apply\delta\plan.md, apply\plan.md section 3b, FIX\world\plan.md, FIX\world\fingerprints.json, the FIX\diffs folder, FIX\tools\make-apply-delta.mjs (its r1 diff in full);
  - integrate-fix3-r1, review-fix3-publish-r0, review-fix3-correctness-r0, and the issue lists of critic.md, review-publish-r2, review-correctness-r2 and review-security-r0.
- 31 integration points checked (listed under VERIFIED CORRECT).
- Out of scope:
  - physics feel and the C170 bands (correctness lens);
  - exploits in depth (security lens);
  - fix 4's own code (its own reviews);
  - runtime behaviour (the Studio stage).
  - ArenaHarness did not change: it is not in ROOT\new, and the tests owner reports it "NOT changed".
Completeness: every in-scope script read to its last line, counts matched.
- FallService 375/375 and GameplayHarness 1971 lines plus a final LF = 1972, the manifest's count. Both end with `return <Module>`.
- No ROOT\new file has changed since round 0 (FallService 16:07, GameplayHarness 16:15).
Play session: not checked (no Studio call allowed). I started nothing and wrote nothing outside this report. ROOT has no file newer than 17:36, and the repo's `git status` is empty at c1e42d54.

FOREMAN FINDINGS: 2 received (1 blocking), both in the 2 planted control copies. All 27 tree states (S0-S19, R14-R17, D0-D2) had 0 findings: MIRROR GATE PASSED.
- F1 (CTL-F1) src-mirror\ServerScriptService\Server\Services\FallService.luau: FALSE POSITIVE.
  - `diff -r gate\S18\src-mirror gate\CTL-F1\src-mirror` shows one change: line 77, `local FallService = {}` rewritten as `local FallService={}`, plus its manifest row.
  - No written tree or call holds it. It proves StyLua is live in the gate.
  - GATE-CLEAN: none (a non-blocking control).
- L1 (CTL-L1) src-mirror\ServerScriptService\Server\Services\FallService.luau:374: FALSE POSITIVE.
  - The same diff shows one change: `print(undefinedControlGlobal)` appended after line 373, plus its manifest row. The control copy exits 2, as designed.
  - It proves a Selene error blocks. No GATE-CLEAN is needed:
    - the control copy is never mirrored or written;
    - S18, S19 and D2 (the states the calls reach) exit 0;
    - ROOT\new FallService.luau:374 is `return FallService`.

ISSUES: 3 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 3)

#1 [LOW]: The undo table has no row for a 12b stop with the isle lock still held, and its "after 12b" row starts with A0, which refuses there
Location: FIX\tools\make-apply-delta.mjs:153, which writes FIX\apply-delta.md:59 (section 2, the last row)
Expected: every state the hand-over can leave has an undo row the Game Master can run as written.
Actual:
- The only 12b row is "after 12b (any script state)", and it starts with `A0-claim.luau`.
- A0 refuses while any DevPlayLock is held (A0-claim.luau:42-44). Three things leave `r3w1-isles` held:
  - an I call that returns STOPPED (it restores its own set, but earlier sets stay moved);
  - an I call that ends in a Luau error;
  - a session that ends before R0.
- In those states, the row's first call refuses. Line 5 says "any STOPPED ends the run at that call".
- The U calls run fine under the held lock, because they require `^r3w1%-isles %d+$`. No row says so.
Impact (fail-safe; no player or script effect):
- An operator following the table stops with some sets moved and the isle lock left on ServerStorage.VoxelTest.
- K18 then refuses, so 13a cannot open until someone works out to skip A0.
Fix: integrate — add the row below just before line 153, then regenerate apply-delta.md. No call bytes move.
Current code (FIX\tools\make-apply-delta.mjs:153):
```js
p(`| after 12b (any script state) | \`A0-claim.luau\`, \`U3-bedwars.luau\`, \`U2-skywars.luau\`, \`U1-training.luau\` (only the sets rebuilt), \`R0-release.luau\` (fix3\\world, with \`90_arena_art_lib.luau\` loaded), then the repo's JSONs back by git | the scripts do not move |`);
```
Replacement code (paste as-is):
```js
p(`| inside 12b, the isle lock still held (an I call returned STOPPED or a Luau error, or the session ended before \`R0-release.luau\`) | skip \`A0-claim.luau\` (it refuses while \`r3w1-isles\` is held): load \`90_arena_art_lib.luau\` again if the session ended, run the U call of each set whose I call returned OK (\`U3-bedwars.luau\`, \`U2-skywars.luau\`, \`U1-training.luau\`), then \`R0-release.luau\` (fix3\\world). A set that reads neither FROM nor TO is reported, never forced | the scripts do not move |`);
p(`| after 12b (any script state) | \`A0-claim.luau\`, \`U3-bedwars.luau\`, \`U2-skywars.luau\`, \`U1-training.luau\` (only the sets rebuilt), \`R0-release.luau\` (fix3\\world, with \`90_arena_art_lib.luau\` loaded), then the repo's JSONs back by git | the scripts do not move |`);
```
(90_arena_art_lib's load-time asserts check only the Workspace, ServerStorage and ReplicatedStorage attributes. So reloading it under the isle lock, which is VoxelTest's attribute, is allowed.)

#2 [LOW]: FIX\world\plan.md still expects the round-2 digest, and its undo and rollback text miss the held-lock and Luau-error cases (review-fix3-publish-r0 #6 and review-fix3-correctness-r0 #4, open)
Location: FIX\world\plan.md:68 ("After the calls"), :60 ("Undo"), :64 ("Rollback inside a call"). The file is unchanged since 16:09.
Expected: the plan names the state the calls really run at, and covers every way a call can end.
Actual:
- After the delta, each I call ends `scripts 159 / 321746542 unchanged` (S18'). Line 68 still says 1506002480. The calls pin no digest, so the calls themselves are correct.
- Line 60 always starts the undo with A0 (the gap in #1).
- Line 64 does not say what to do after a Luau error. One between R.build and backup:Destroy() leaves the new set unverified, with no rollback.
Impact: an operator who reads plan.md alone can stop a correct run on a digest "mismatch", or be stuck with the isle lock held. Text only: no player effect.
Fix: world — replace the three lines with the text below. No call bytes or sha256 move.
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

#3 [LOW]: The isle undo is exact in geometry, but nothing proves rotation, colour, material, variant or transparency come back (review-fix3-publish-r0 #4, open)
Location: FIX\world\I1-training.luau:549 (Phase 1) and :642-659 (the OK line). The same applies to I2, I3 and U1-U3: their bodies are byte-identical to I1's.
Expected: the task's "an undo that restores today's sets exactly".
Actual:
- Pinned: the version, isle and seat counts, BaseParts, every isle part's path, position and size, and every seated pivot (FROM/TO).
- compare() also checks every BasePart's path, size and position between the old and new set, and DecorMissing and DecorTargetParts are compared.
- Not compared: rotation, colour, material, MaterialVariant and transparency. If WorldKit changed in those since the live sets were built, the apply would take the new look and the undo would not bring the old one back, with no line showing it.
Impact: cosmetic only. A silent look change in the Training, Sky Wars or Bed Wars decor.
Fix: world — add the function below after `snapshot` (I1:336), and the `fullBefore` line after `local snapBefore = snapshot(old)`. Use the format below, then run StyLua and Selene on all six calls.
- Add to plan.md "Undo": "U<k>'s `set digest A -> B` must end on I<k>'s first number."
- Then integrate reruns gen.mjs (apply\plan.md 3b sizes and sha256) and make-apply-delta.mjs (FIX\apply-delta.md rows 8-12), in the same rerun as #1.
Current code (I1:549 and the head of :642):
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
Replacement code (paste as-is):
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
(The rest of the argument list stays as it is.)

KID SAFETY:
- Paid grants: no purchase code is touched. Neither changed Source, nor any delta, isle or full-chain call I read, contains MarketplaceService, Prompt*Purchase, PurchaseFinished or ProcessReceipt (grep: 0 hits). remote-audit purchaseRegions is 0 in all 27 states.
- ProcessReceipt count: 0 added. The place's single assignment stays in ServerScriptService.Server.Services.ReceiptService (mirror grep).
- PolicyService: not applicable. No paid random item or paid trade is added; Sky Wars refills are free match loot rolled on the server.
- Free text between players: none. No TextBox, FilterStringAsync or text path in FallService, GameplayHarness, the isle calls or the delta calls.
- Client-supplied amount/reward/position/outcome: none.
  - No remote is added or changed (remote-audit: 28 handlers / 55 callers in every state).
  - FallService takes no client input.
  - GameplayHarness is reached only through BotHarness's Studio-only HarnessCall, and Init asserts Studio.

VERIFIED CORRECT:
- Earlier issues (review-fix3-publish-r0):
  - #1 [MEDIUM] fixed, by the reviewer's minimum. FIX\apply-delta.md:13-15 forbids fix4\KH-apply.luau in this sequence and names the two states a stray fix-4 write leaves.
    - I recomputed those states from the gate copies' files and fix4\new's KnockbackHold (5396 / 1403995804 / 147): D0 + fix 4 = 159 / 2197573979, and S18 + fix 4 = 159 / 3466315833. Both match the text.
    - `gen-delta.mjs` takes the `--from` / `--from-chain` options the text names (its line 15).
    - review-fix4-publish-r0 #2 also routes fix 4 through a regenerated chain, so the two hand-overs agree.
    - KH-apply claims its own `r3w1-fix4` lock only when no lock is held, so it cannot land inside the delta, 12b or 13a.
  - #2 [LOW] fixed: apply-delta.md:42 adds 12b's undo for a failing C124 Sets rerun. Line 44's "3 to 9 studs" equals the shortest and longest vector in fingerprints.json (3, then 9).
  - #3 [LOW] fixed in the hand-over: apply-delta.md:38 names the reruns, with AudioHarness C107, C108 and C109. Plan line 337 (the Game Master's own file) still lacks C107/C109; it is not an owner's file in this workflow.
  - #4 [LOW] open: issue #3 above. The isle calls are unchanged since 16:07.
  - #5 [LOW] fixed: the calls-r2 pointer sits once under round 2's "## APPLY PLAN" (prep-report.md:265) and once under "## ROLLBACK" (:469).
  - #6 [LOW] open: issue #2 above.
  - #7 [LOW] fixed: apply\report.mjs:226 and prep-report.md:256 now say "requires Config, which Hotbar (the next require) loaded anyway". ClientMain.client.luau:22 requires Hotbar right after Config.
  - The diff against fix3\before-r1 shows only these edits in apply-delta.md and prep-report.md's round-2 part.
- Gates (every state the calls can reach):
  - All 29 ROOT\gate\*-output.txt files are byte-identical to round 0's (fix3\before-r1\gate).
  - The 27 tree states all read exit 0, MIRROR GATE PASSED, totals clean, blocking 0, schema-guard v4 b9bec3aff5c16421: S0-S19 (155-159 scripts), R14-R17 and D0-D2.
  - My own Python djb2 recomputes each gate copy's digest from the files on disk, with 0 manifest mismatches, 0 missing and 0 extra. Every digest equals digest-chain.json (S0..S18, S19 = switchOn.post, R14-R17 = fullRestore U14-U17), and D0 = digest-chain-r2.json's end, 1506002480.
  - Contents:
    - gate\S18's 18 targets equal ROOT\new byte for byte, and gate\D0's equal new-r2;
    - D1 = D0 plus the new FallService, and D2 = S18 byte for byte;
    - S19 differs from S18 only in Config line 716 (`Enabled = true`) and its manifest row.
  - The sha256 list of every gate-copy file (fix3\out\r1-gate-tree-hashes.txt) equals round 0's, apart from Foreman's own last-gate.json files.
- Delta (S18r2 -> D1 -> S18'), every call checking its pre and post state against the chain:
  - Delta lib data:
    - L.CHAIN [0] = 1506002480, [1] = 2309166976 and [2] = 321746542, with every count 159;
    - TARGETS before/after are new-r2's and new's stats;
    - L.ON = { k = 0 } matches no target, so no switch or rollback can run on it;
    - L.RESTORE is empty, and L.name never matches past k = 2.
  - Writes and undos:
    - L.replace (D01, D02) checks its spec against the lib, then L.state(k - 1) (environment, digest, both targets' Sources), the live before, one Source write, the read-back and L.state(k).
    - L.revert "undo" (DU01, DU02) does the same through L.check(pre) and L.check(post).
    - Claims: K18r2, KD1 and K18p claim at 0, 1 and 2 only with no lock and the preview nil. X1 releases only its own lock and refuses while the preview is set.
  - My Python re-implementation of L.build and L.expand rebuilds the Sources from the hunks:
    - D01's 13 hunks and D02's 36 give ROOT\new's FallService (14387 / 3595082669 / 375) and GameplayHarness (68883 / 272551998 / 1972) from new-r2;
    - DU01's 35 and DU02's 13 give new-r2's exactly.
  - GNU `patch -o -` of fix3\diffs D01/D02 on new-r2 equals new\, with no file written.
  - apply\delta is byte-identical to round 0's. Its replay (A-F, 17 refusal cases) reads REPLAY DELTA OK.
- Full chain (lib-2), switch-on and rollback:
  - lib-2's L.CHAIN equals digest-chain.json, with [18] = 321746542 and [19] = 2288338912, and L.ON = { k = 1, after = 91609 / 1244226217 / 2817 }.
  - S13-switch-on: pre {159, 321746542} = S18', post {159, 2288338912} = S19'. My parser rebuilds gate\S19's Config from new\'s.
  - C01 is the reverse, S19' -> S18', and rebuilds new\'s Config.
  - K18 claims at 18, K19 at 19, and P1 sets the preview only at L.state(18) exactly.
  - W03's part, and W05's 4 parts joined, equal ROOT\new's FallService and GameplayHarness byte for byte.
  - The destroy calls remove only the fix3 Sources, each from its own chain state: U15 and E05 (68883 / 272551998), U17 and E03 (14387 / 3595082669).
  - apply\calls is byte-identical to round 0's. Every plan.json size equals its file: 56 full-chain and 12 delta calls.
- Calls, files and limits:
  - All 56 full-chain, 12 delta, 55 calls-r2 and 8 isle calls are ASCII and LF only, with no BOM and a final LF.
  - Largest: 22,553 (full), 16,673 (delta) and 22,765 (isle), all far under 200,000.
  - The isle and art-lib sha256 values in apply-delta.md rows 7-12 and apply\plan.md 3b match the files; U1-U3's are 0a5e60e2a6c29d2f, cb7be1873634a9bc and f43a07c46f6cc71f.
  - The two Sources have `--!strict` on line 1 and `return <Module>` last, with no CR or BOM and a final LF. They are 14,387 and 67,087 characters. GameplayHarness's only non-ASCII characters are U+2500 rule lines in comments, which the transport carries as `@U2500x..@`.
  - StyLua 2.5.2 (vendor, games\voxelwars\stylua.toml, `--check -`) is clean on both Sources and all 8 isle calls, and a planted control is dirty. Selene 0.29.0 (games\voxelwars\selene.toml) gives 0 errors and 0 warnings on the same 10 files.
- Step 12b, the isle rebuild:
  - Lock: A0 claims `r3w1-isles <os.time>` only with every lock spot nil, the preview nil and ArenaDecor present.
    - Every I and U call requires `^r3w1%-isles %d+$` and no other spot. R0 clears only that pattern.
    - lib-2's K18 and the delta's K18r2 need VoxelTest.DevPlayLock nil (the replay's D6 case), so the locks never overlap.
  - Strict pre-fingerprint: game and place ids, Edit only, exactly one set, then FROM (version, isles, BaseParts, seats, rows, djb2 over isle-part and seat-pivot rows).
    - I re-ran fp.py with -B (prints only, writes no bytecode). The repo's world/97, 92 and 91 give exactly I1-I3's FROM, and FIX\gamecopy's give their TO.
    - The headers' MOVED_PARTS, VECTORS, REACH_HALF and REACH_TOP equal fingerprints.json. U's VECTORS are I's negated, and U's FROM and TO are I's swapped.
  - No script touched:
    - the script digest is taken before and after the write, and a moved digest triggers restore();
    - R.build strips LuaSourceContainer from kit clones (90_arena_art_lib REFUSE list);
    - the art lib's load sets only `_G.VW_ARENA`, after asserts.
    - The only `require` in the call (Config: MetaConfig and Theme) is pure data at module scope.
  - Rollback inside a call: every checked failure after R.build destroys the new set, parents the clone and resets R.specs.
  - Runtime safety of the moved sets:
    - ArenaDecor's boot validation (classIssue: keep-out plus margin, BackdropMaxRadius, BackdropY; isleIssue: grid, blocks, overlap) is passed by whole-cell outward moves, far under the 420-stud radius;
    - DecorVersion is informational only (ArenaDecor.luau:643, 731, 1060; no other reader in the mirror);
    - the calls' Config.Stance.MaxSpeed 24 and Character.JumpHeight 4.3 are the same in orig and new.
  - Reach: I recomputed Training SideE (gap 33, reach 31.34 at g 115, +1.66) by hand. It matches reach-table.md and the staged architecture table.
- Staged repo copies under FIX\repo match what the rebuild builds:
  - the 4 JSONs equal FIX\gamecopy\art\world byte for byte, and all differ from the repo;
  - I1-I3's SPEC tables are token-equal to gamecopy\world\97, 92 and 91, and U1-U3's to the repo's world/97, 92 and 91;
  - gamecopy\world-orig equals the repo's world, and gamecopy\tools\world equals the repo's;
  - every other repo art file is untouched;
  - architecture-arenas.md differs only in section 1a's table and its new paragraph (LF, no BOM, final LF; the repo file is LF too), and the numbers match reach-table.md;
  - the staged JSONs are ASCII and LF with a final LF. The repo's shapes file was CRLF, which is documented, and DecorVersion hashes the parsed JSON.
  - After the Game Master's regeneration, world/93-96 change only their version strings. Studio's Duels, TNT Run, Spleef and Murder Mystery sets keep their old versions, which is harmless (nothing pins DecorVersion) and documented in plan.md:8.
- Switch rule at every state:
  - FallService is required only by Main under `Gameplay.Enabled and (Fall.Enabled or Crit.Enabled)` (Main.server.luau:196-206), and lazily by the Studio-only GameplayHarness.
    - Its module scope requires existing v757 modules and defines constants and tables. Only Init connects.
  - GameplayHarness loads only through MetaHarness:4883 (Main:241 `Config.IsStudio`). Its Init asserts Studio and returns on `not GAMEPLAY.Enabled` before it extends BotHarness. FallService and KnockbackHold load lazily (`lazy`).
    - Its run-time writes are Studio play-session only: Config.Gameplay.Knockback during a sweep, restored on success and error; _Break toggles off in withControl and restoreAll; the GameplayMarks attribute.
  - D1 (new FallService, r2 harness) is inert the same way. R14-R17 hold the new modules with every requirer already reverted.
  - The preview attribute is read only under IS_STUDIO (Config.luau:1335-1340).
  - 12b moves world data only; that is contract section 4 row 12b and apply-delta.md:44.
- Security: no handler or remote is added. t170Mark checks the mark name against MARKS and refuses while busy. tKnockSweep asserts Studio and bounds its rows (0-200) and throws (60).
- Data: no DataStore, profile or schema code in the change set. schema-guard reads v4 b9bec3aff5c16421 in all 27 states.
- Memory and lifecycle:
  - FallService: warnedAt and tracks are cleared in OnRemoving, the tracks are cleared when sampling stops, and Init is idempotent.
  - GameplayHarness: capture() listeners are released in withCapture on success and on error, closeSessions runs after every mark, and restoreAll runs after runMark.
- Cross-system (31 integration points):
  - Main's gated FallService block; Main's Studio-only MetaHarness block; MetaHarness's GameplayHarness loader;
  - CombatService.SetAirProbe and the `crit` Damage field; Config's preview block; ClientMain's require order;
  - ArenaDecor classIssue, isleIssue, KeepOut and its DecorVersion uses; MetaConfig VersionAttribute;
  - the art lib's load asserts, R.build (destroy, then parent), REFUSE and R.verify;
  - fp.py vs the chunks; the generator's version strings; gamecopy vs repo for world, world-orig, tools and art;
  - lib-2 vs the chain; the delta lib vs lib-2 (part 2 differs only in labels and names);
  - KH-apply's lock and pins; review-fix4-publish-r0 #2;
  - contract 2.16, 4 and 10; apply\plan.md 3b; fingerprints.json vs the call headers;
  - calls-r2 (55 files, 217,720 B, largest 22,490, as round 2 recorded); fix3\before-r1 vs today.
- Conventions: `--!strict` on line 1 in both Sources and all 8 isle calls. Only task.* is used, and new tunables are named UPPER_SNAKE constants. (WARN_REPEAT_SECONDS is a log throttle; Config is frozen this round.)
- Not confirmed (static read only):
  - That the live sets read FROM. The fingerprints match the repo's chunks, but only Studio can say. A mismatch returns STOPPED with the measured values and writes nothing. Step: A0, then I1, and read the line.
  - That the repo's generator, run on the staged JSONs, rewrites world/91-97 to equal FIX\gamecopy\world. I am read-only and did not run it. review-fix3-correctness-r0 reproduced it on a scratch copy. Step: plan.md:69's `diff` after the copy must be empty.
  - That the Training Side margin (+1.66 at g 115) holds against Studio's Config. It shows in I1's own reach line, and in C124 at 115 in 13a.
  - Studio's state now. The computed task text says the Game Master "is applying W01-W18 from ROOT\apply\calls (the reviewed round-2 Sources)", but those calls now live in apply\calls-r2, and apply\calls holds lib-2's. apply-studio-r2.md and HEAD c1e42d54 say round 2's apply finished at S18r2. Any lib-2 call run at S18r2 refuses (K00 needs S0, K18 needs S18'), so this is fail-safe. K18r2 decides where the place is.

WAITING ON AIDEN:
- None

FIX ORDER: #1 and #2 are text only and can be done any time before the Game Master starts the sequence. Neither moves a call, Source or digest. #3 moves the six isle calls' bytes. After it, integrate reruns gen.mjs (apply\plan.md 3b) and make-apply-delta.mjs in one pass, which also carries #1's row. None of the three blocks the delta, 12b or 13a.

VERDICT: PASS
