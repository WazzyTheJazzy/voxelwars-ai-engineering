=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Wave 1 (offline prep, the Game Master's Workflow A), review round 1, lens (c): publish safety and tests
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Not called. This is an offline review, and the mirror equals Studio (155 scripts, digest 2423447168, live v757). I re-proved that from the mirror's own manifest: 155 rows, 0 differ from their files.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\reports\review-publish-r1.md
Architecture: r3w1\design.md (the brief), the plan's "Wave 1: the fight and the fall" (C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md), r3w1\contract.md (round 1)
Task: Round 1 publish-lens review of the Wave 1 prep. It covers every write-order prefix with the switch off, the gate outputs, the digest chain, the apply plan (creates, write order, rollback), Source sizes, StyLua and Selene, the C170 controls, the crit-aware pins, C55/C56/C58/C59/C65 and the harness loaders. It also checks every round-0 issue in this lens.
Scope: HIGH (FULL for this lens).
- Read in full: the 4 new files (KnockbackHold 126, FallService 328, FeelFx 369 and GameplayHarness 1715 lines; 2,538 lines).
- Read as -U8 diffs (my own, orig\ -> new\), plus targeted reads around them: all 14 modified files. That covers Config, StanceService, CombatService, AudioEvents, AudioCombat, Stance, Interact, SkyWars, Main, ClientMain, AudioHarness, BotHarness, TrainingHarness and MetaHarness.
- Read in full: apply\lib.luau (832 lines) and the small calls (K00, K18, P0, P1, S13, X1, U15, E05, W06). Read the parts of gen.mjs and replay.mjs that write and replay the calls.
- 34 integration points checked.
- Re-run by me, read-only:
  - StyLua and Selene on all 18 new Sources and on my proposed fixes;
  - the digest chain;
  - all 24 gate copies;
  - a transport rebuild of every target from the 55 calls on disk.
- Out of scope: physics feel and lifecycle (lens a), exploits in depth (lens b), and runtime behaviour (the Studio stage).
Completeness: GAP for the unchanged lines of the 14 modified files. I read their hunks with 8 lines of context and the integration points around them, not every unchanged line; the largest are Config 2815, BotHarness 3164, TrainingHarness 4877 and MetaHarness 4904 lines. The unchanged lines are proven byte-identical to the live Source:
- orig\ equals the mirror byte for byte for all 14 files.
- My own rebuild of orig\ plus the calls' hunks gives new\ byte for byte.
Every new file was read to its last line (`return <Module>`).
Play session: not checked. No Studio call was made, and nothing was started or written.

FOREMAN FINDINGS: 0 received on the 24 tree states (S0-S18, S19 = step 13b, and the restore states R14-R17); 2 exist only in the 2 injected control states.
- The 24 states: every one reads "MIRROR GATE PASSED", "totals: clean", "blocking (critical/high): 0", schema-guard v4 b9bec3aff5c16421 unchanged, and remote-audit handlers 28 / callers 55 / unresolved 1/1, the same as S0.
- F1 (CTL-F1) src-mirror\ServerScriptService\Server\Services\FallService.luau: FALSE POSITIVE.
  - Evidence: an injected control (integrate\gate.mjs, plan("CTL-F1"), which rewrites `local FallService = {}` as `local FallService={}` in a throwaway copy). No written tree contains it.
  - It proves StyLua is live in the gate, so no GATE-CLEAN is needed.
- L1 (CTL-L1) src-mirror\ServerScriptService\Server\Services\FallService.luau:327: FALSE POSITIVE.
  - Evidence: an injected control (integrate\gate.mjs, plan("CTL-L1"), which appends `print(undefinedControlGlobal)` in a throwaway copy). The copy exits 2 as intended, and no written tree contains it.
  - It proves Selene errors block, so no GATE-CLEAN is needed.

ISSUES: 9 (CRITICAL 0, HIGH 1, MEDIUM 0, LOW 8)

#1 [HIGH]: FallService reads `Config.Gameplay.Fall.FootprintStuds`, which neither Config nor the contract has, so C170 cannot pass and the wave cannot reach 13b
Location: ROOT\new\ServerScriptService\Server\Services\FallService.luau:133 (floorUnder). ROOT\new\ReplicatedStorage\Shared\Config.luau:71-82 (`export type FallRows`) and :744-755 (`Gameplay.Fall`). contract.md 2.1 (lines 90-92 and 113) and 2.11 (lines 352-356, plus "Landing").
Expected: every Gameplay row a file reads exists in Config with its type and is named in the contract (contract rule 0.7; the task's "never invent a cross-file name").
Actual:
- Fix round 1 landed fix-movement-r1's five-ray floor (`+ offset * rows.FootprintStuds`) but not its configRequest. Config and contract 2.1/2.11 still describe one ray.
- I confirmed it by grep: the only `FootprintStuds` in ROOT\new or contract.md is FallService's three mentions.
- A scan of every `rows.` / `r.` / `crit.` / `GAMEPLAY.` read in the four new modules finds no other missing row.
Impact:
- None at S0-S18. Main requires FallService only with the switch on, and no prefix turns it on.
- From step 13a (preview) on, every tick's first sample throws `Vector3 * nil`. onHeartbeat's pcall warns once, and then nobody is ever tracked: Falling is always false and no landing is ever seen.
- In C170:
  - Crit's real lifted hit is never a crit.
  - Fall sees no "fall" hit and no death.
  - SpawnSafe's control (Grace off, a 5-block lift) deals nothing, so the control never fails.
- GameplayMarks therefore stops at 5 of 8, check C170 fails, and contract step 13b may not be written.
- If 13b were written anyway, the live build would have no crits and no fall damage, with one warning per server.
Fix: luau-scripter (contract owner).
- Add the row and its type to new\Config.luau.
- Bring contract 2.1 and 2.11 up to the five rays.
- Then run the integrate rerun: W01's hash and every digest from S1 on move, and the calls regenerate. The write order is unchanged.
- FallService needs no change.
- I checked the patched Config: StyLua 2.5.2 --check is clean, Selene 0.29.0 reports 0/0/0, and the switch line still occurs exactly once.
Current code (Config.luau:79-82):
```lua
	RayUpStuds: number,
	RayDownStuds: number,
	GroundStuds: number,
}
```
Replacement code:
```lua
	RayUpStuds: number,
	RayDownStuds: number,
	GroundStuds: number,
	FootprintStuds: number,
}
```
Current code (Config.luau:754-755):
```lua
			GroundStuds = 0.6, -- feet this near the floor's top stand on it
		},
```
Replacement code:
```lua
			GroundStuds = 0.6, -- feet this near the floor's top stand on it
			FootprintStuds = 0.8, -- the floor rays also start this far out along X and Z (inside the hitbox's 0.9)
		},
```
Contract text (contract.md 2.1, the FallRows type, lines 90-92), replacement:
```
export type FallRows = { Enabled: boolean, SafeBlocks: number, PerBlock: number, SampleSeconds: number,
	SpawnGraceSeconds: number, TeleportStuds: number, Epsilon: number, RayUpStuds: number, RayDownStuds: number,
	GroundStuds: number, FootprintStuds: number }
```
Contract text (2.1, the `Fall` row, line 113): after `GroundStuds = 0.6`, insert `, FootprintStuds = 0.8`.
Contract text (2.11 "Floor", lines 353 and 356), replacement bullets:
```
- Five downward `workspace:Raycast` calls from `feet + RayUpStuds` over `RayUpStuds + RayDownStuds`: at the root's middle and `FootprintStuds` out along +X, -X, +Z and -Z. The highest hit Y is the floor top.
- Grounded when a ray hits and `feet - floorTopY <= GroundStuds`.
```
Contract text (2.11 "Landing"): "where `floorTopY` is the ray's hit Y" becomes "where `floorTopY` is the highest of the five rays' hit Y".

#2 [LOW]: Main.server.luau still has no final `return` (review-publish-r0 #3, open)
Location: ServerScriptService.Server.Main:263 (mirror: ServerScriptService/Server/Main.server.luau, new file line 263)
Expected: a final `return`, as the task's hard rule and contract rule 0.8 require. The other 17 files have one.   Actual: the last line is the "Server ready" print.
Impact: none at run time; this is a convention gap the hard rule names.
Fix: luau-scripter (Movement owner): append a blank line and `return` after the last line, ending with LF. I checked it: StyLua and Selene are clean. W13 and every digest from S13 on move, so this belongs in the same rerun as #1.
Current code:
```lua
print(string.format("[VoxelWars] Server ready with %d modes", #modes))
```
Replacement code:
```lua
print(string.format("[VoxelWars] Server ready with %d modes", #modes))

return
```

#3 [LOW]: SpawnSafe's Sky Wars and Training legs can still pass vacuously (review-publish-r0 #7, open)
Location: ServerStorage.VoxelTest.GameplayHarness:1143-1145 (MARKS.SpawnSafe's pass). The file is byte-identical to round 0 (58480 / 4127043203).
Expected: each leg's "no fall damage" means "safe", not "fall damage is off there".   Actual: the control (Grace off) proves on the Bed Wars lift alone that damage can be seen. If Modes.SkyWars.FallDamage or Training.FallDamage were false, those legs would still pass.
Impact: a wrong mode row would pass C170. This is Studio only, and nothing changes for players.
Fix: luau-scripter (Tests owner): require both rows in the pass. I checked it: StyLua and Selene are clean. W05 and every digest from S5 on move. Review-correctness-r0 #2 (fallJudge) is the other open Tests fix in this file.
Current code:
```lua
	local bed, sky, training = real.bed, real.sky, real.training
	local pass = liftSafe(bed.lift)
		and bed.startFalls == 0
```
Replacement code:
```lua
	local bed, sky, training = real.bed, real.sky, real.training
	-- The Sky Wars and Training legs mean "safe" only while those modes really take fall damage.
	local rowsOn = Config.Modes.SkyWars.FallDamage == true and Config.Training.FallDamage == true
	local pass = rowsOn
		and liftSafe(bed.lift)
		and bed.startFalls == 0
```

#4 [LOW]: The apply plan gives the wrong size for two calls
Location: ROOT\apply\gen.mjs:346 (the stage-part `info`); this flows into apply\plan.json, apply\plan.md section 8, apply\gen-output.txt and prep-report.md (CALLS table and TOTAL)
Expected: the "Bytes" column is the call file's size.
Actual:
- `calls.push({ file, bytes: Buffer.byteLength(body), ...info })` lets the stage-part's `bytes: b.length` (the part's raw UTF-8 text) replace the file size.
- W05-GameplayHarness-p1.luau is listed as 22584 bytes and is 22490 on disk. W05-GameplayHarness-p2.luau is listed as 22634 and is 22413.
- So "largest 22634 bytes (W05-GameplayHarness-p2.luau)" is wrong: the largest call is p1 at 22490. The total is 217,135 bytes, not 217,450.
Impact: none on what is sent. The calls on disk are the right ones: I rebuilt GameplayHarness from them byte for byte, and L.put checks each part's bytes and djb2. Only the sizes the Game Master reads are wrong.
Fix: luau-scripter (Integrate): at gen.mjs:346 change `of: parts.length, bytes: b.length }` to `of: parts.length, partBytes: b.length }`, then regenerate with the rerun after #1.

#5 [LOW]: The plan does not say that test-play agents must leave the r3w1 lock alone during step 13a
Location: ROOT\apply\gen.mjs:501 (the 13a text in plan.md section 4 and prep-report.md APPLY PLAN 4); contract.md section 4, 13a
Expected: the plan holds ServerStorage.VoxelTest.DevPlayLock = `r3w1-apply <time>` for the whole 13a window. P0-preview-off, S13-switch-on and X1-release all need that exact value (L.setPreview, L.revert and L.release).
Actual:
- Every earlier play-test agent claims DevPlayLock with its own label and clears it at the end (reports/v1: "k2-play ...", "s12-player ...", "vault-computer-player ...").
- An agent doing that inside 13a would change the value, or clear it to nil.
- Then P0, S13 and X1 refuse (LOCK NOT OURS / NO LOCK HELD). X3-adopt cannot take back a cleared lock, and K18 refuses while the preview is set.
- That would leave no reviewed call that clears the preview.
Impact: all of it fails safe and Studio-only. Live never reads the attribute, and clearing it by hand is a one-line, safe-direction write. But it would be unreviewed, and Studio sessions would keep running Wave 1 until someone does it.
Fix: luau-scripter (Integrate): in gen.mjs:501, append this sentence to the 13a text (it regenerates plan.md and the prep report):
` Every play session in this window runs under that lock: the Game Master and every test-play agent (C170, tKnockSweep, the reruns, computer-player) are told the lock is held as r3w1-apply and must neither set nor clear DevPlayLock. If its value ever changes, P0, S13 and X1 refuse; the fallback is the one Edit line game:GetService("ReplicatedStorage"):SetAttribute("GameplayPreview", nil).`
The contract owner adds the same sentence to contract section 4, 13a.

#6 [LOW]: The C124 isle rebuild is still not a row in the contract's write order (review-publish-r0 #4, open)
Location: contract.md section 4 (the table, rows 12-13). prep-report.md APPLY PLAN 3 now names it after X1 ("the C124 isle rebuild"), but the contract does not.
Expected: every write the wave needs appears in the order that the publish-safety argument covers.   Actual: build-movement #1's 19 isle moves and the ServerStorage.ArenaDecor.<Mode> rebuild are listed only in the prep report's release line.
Impact: documentation only. The rebuild is world data, so the script digest does not move, and it is safe at every prefix (gaps only grow).
Fix: contract owner. Add this row between 12 and 13: `| 12b | C124 isle rebuild (world-builder, Studio Edit, under DevPlayLock): the placement and "on" row moves, reach.gravity 115, make_town_art.py --arenas, world/90_arena_art_lib.luau | ServerStorage.ArenaDecor.<BedWars, SkyWars, Training> | Models (no script; the script digest is unchanged) |`. Note under the table that the one-write rollback does not undo it and need not.

#7 [LOW]: "Unchanged: ... C65" is still not literally true (review-publish-r0 #5, open)
Location: contract.md 2.16, line 515; ServerStorage.VoxelTest.TrainingHarness useHit / itemDrive / CHECKS.C65 (new lines 912-940, 1070-1110 and 1142-1160)
Expected: the contract's "unchanged" means the code is untouched.   Actual: C65's item list and pass rule are unchanged, but it now judges hits through the crit-aware useHit, and its evidence gains "crits=n" on a crit. With the switch off it is byte-identical.
Impact: a reader expects C65's code untouched and finds it changed.
Fix: contract owner. Replace line 515 with: `- **Unchanged:** C55, C56, C58, C59, and C65's item list and pass rule. C65 and C67 judge their hits through the crit-aware useHit and dummyDrive, and add crits= to the evidence only on a crit. C56 reads the top-level rows, which stay. Its smallest-gap test passes at 0.5 ≥ 0.42.`

#8 [LOW]: The C59 risk note still names the wrong cause (review-publish-r0 #6, open)
Location: contract.md 2.16, lines 516-518
Expected: the note says what can move C59.   Actual: C59's blow is CutsceneProbe's own client-side `root.AssemblyLinearVelocity = C59_KNOCK` (Vector3.new(38, 26, 0)). It never passes through CombatService, Combat_Knockback or KnockbackHold, so "a held throw is 6-11 studs" does not apply to it.
Impact: tuning attention would go to the wrong place.
Fix: contract owner. Replace the three lines with: `- **Risk to watch: C59.** C59 measures its own client-side blow (CutsceneProbe C59_KNOCK), not the held push. Only gravity 115 reaches it, and its read windows (0.6 s, 0.45 s settle) cover a 0.55 s jump and a 0.23 s step-off. A failing rerun points at gravity timing, not at the hold or the knockback rows.`

#9 [LOW]: AudioHarness C107/C109 are still missing from the Wave 1 reruns (review-publish-r0 #8, open)
Location: the plan's Verification 4, line 337 ("Wave 1: C170 plus reruns of ... C108, C124")
Expected: every check whose ground changes is rerun with the switch on.   Actual: C107/C109's strip is 24 cells over Training, and Config.Training.FallDamage is now true. A step off it is a 24-block fall: (24 - 3) x 5 = 105 damage.
Impact: a C107/C109 failure would first show after the publish.
Fix: Game Master. Change the line to `- **Wave 1:** C170 plus reruns of MetaHarness C54-C62, BotHarness C01-C19, TrainingHarness C63-C103, AudioHarness C107, C108 and C109, and C124.`

KID SAFETY:
- Paid grants: no purchase code is added or changed. Every added line in the 18 files was scanned, and none has a PromptPurchase, ProcessReceipt or grant. exploit-lint finds 0 in all 24 states.
- ProcessReceipt count: unchanged by this wave. No new assignment exists in any of the 18 files.
- PolicyService: not applicable. Refills and guarantees are free chest loot rolled on the server (SkyWars rollLoot); no paid random item or trading is added.
- Free text between players: none. Stance only reads `UserInputService:GetFocusedTextBox()` and ChatInputBarConfiguration.IsFocused, to ignore typing. No TextBox is created, and no text leaves the client.
- Client-supplied amount/reward/position/outcome: none.
  - No client-to-server remote is added: remote-audit reads 28 handlers and 55 callers in every state.
  - The two changed remotes go server to client: Combat_Knockback gains `hold = true`, and Combat_Hit gains `crit = true`.
  - Double-tap W sends the existing, validated and rate-limited `Move_Stance("Sprint")`.

VERIFIED CORRECT:
- Round 0 issues in this lens:
  - #1 (MEDIUM, the Studio preview) is FIXED.
    - Config: GameplayRows has `PreviewAttribute: string`, the row is "GameplayPreview", and the switch line `Enabled = false, -- the master switch: the wave's last write` occurs exactly once.
    - The `if IS_STUDIO and ReplicatedStorage:GetAttribute(...) == true then Config.Gameplay.Enabled = true end` block sits after the Config table and before the clip and Polish blocks, so HitCrit and CritRow follow it. On a live server IS_STUDIO short-circuits, so the attribute is never read there. Nothing else reads the row or the attribute (grep).
    - The writer backs it up: P1 runs only at S18 exactly; X1 refuses while the attribute is set; S13 clears it in the same chunk as the switch; K00/K18/K19 claim only with it nil.
  - #2 (MEDIUM, the apply plan) is FIXED. ROOT\apply has lib.luau, gen.mjs, replay.mjs, 55 generated calls, plan.json/plan.md and prep-report.md's APPLY PLAN (verified below).
  - #3 to #8 are still open; they are #2 and #6-#9 here, plus #3 here for r0 #7.
- Every prefix S1-S18 with the switch off (each off-path read):
  - W01 Config: the new rows (FallDamage, RefillAt, RefillCopy, Guarantee, Training.FallDamage, Gameplay) are read by no loop. The only key loop over Config.Modes is CutsceneProbe:685, and no new Modes key is added. HitCrit/CritRow exist only behind `gameplay.Enabled and gameplay.Crit.Enabled`.
  - W02-W05: nothing requires the new modules before W07 (KnockbackHold, side-effect free), W13 (FallService, under the switch) or W18 (GameplayHarness). No auto-loader walks Shared, Services or Controllers; I grepped every GetChildren/require loop, and only Modes is walked, which is unchanged. Their module scopes create and connect nothing; FeelFx makes only a RaycastParams datatype and a Random.
  - W06 StanceService: EndSprint's only caller is CombatService under kbOn. `setStance` is a local defined above it.
  - W07 CombatService: kbOn is false, so immunity is HitInvulnerability and the push is today's code. isCrit returns false at its predicate, so `amount` is `damage` and Damage's 7th argument is nil; `crit = if crit == true then true else nil` adds no key, so the payload is today's. Combat_Knockback goes out with one argument. The module-scope KnockbackHold require is satisfied from S2.
  - W08 AudioEvents: `crit` is false, so the 4-argument FireClient is unchanged.
  - W09 AudioCombat: CritRow is nil and the predicate is false.
  - W10 Stance: onDoubleTapKey returns at its first test, and readServerStance from Heartbeat is gated. The always-connected attribute watch only stores serverStance and is disconnected on each new character. `lastSent` is state only.
  - W11 Interact: hoverPoint is state only. `mined` is gated, with no listeners anyway. Combat_Knockback with no `hold` is today's velocity set.
  - W12 SkyWars:
    - refillOn is false: no guarantee, no RefillsDone, no refill, and today's scoreboard lines in today's order.
    - rollLoot makes the same math.random draws in the same order (rolls, then pick then amount per roll); only the Give calls move after the draws.
    - Training's 6-argument AddChest gives Island = false. Kit.Gold exists.
  - W13 Main: gravity and the FallService init are gated, so the place keeps its saved 196.2.
  - W14 ClientMain: the new Config require is side-effect free, and FeelFx is gated. The final `return` is valid in a LocalScript.
  - W15-W18 harness pins:
    - Every crit-free expectation is the same number (x 1). C108Damage, C02, C04, C65 and C67 evidence is byte-identical with no crit, and `crits` keys are nil.
    - TrainingHarness invulnerableWait() is 0.50 with the switch off, the old constant.
    - All 6 one-value callers of damageSince take its first value (assignments, `> 0`, and keyed table fields).
  - With the switch on, C56's smallest gap is 0.5 ≥ 0.42, and MetaHarness INVULNERABLE_WAIT 0.6 and GameplayHarness immunityWait (max + 0.05) clear 0.5.
- Digest chain, re-computed independently (my own Python, djb2 over the sorted `path|class|bytes|hash` rows, from the mirror manifest, new\ and orig\):
  - S1-S18 equal digest-chain.json writes[k].pre/post, after, class, fullName and op, all 18.
  - S19 = 159 / 2079323805, with Config 91489 / 476152516 / 2815.
  - The one-write rollback lands on S18 (159 / 4109292324).
  - The full restore U01-U13 passes through S17..S5, then R14 159/3147964965, R15 158/1750577423, R16 157/3683173113 and R17 156/2429429315, and ends at S0 155 / 2423447168.
  - Only Config (90769 -> 91490) and FallService (10863 -> 11652) moved since round 0; the other 16 have round 0's hashes.
- Gates: each of the 24 gate copies holds exactly the expected files (0 off-plan, checked against the mirror plus the new\ / orig\ / switch-on texts per state), and its manifest digest equals the chain's. Each copy's foreman.json, selene.toml, stylua.toml, content/assets.json and releases/.schema-snapshot.json are the game folder's, byte for byte.
- Apply plan, the lib (apply\lib.luau, read in full):
  - Creates: `Instance.new(t.class)`, then Name, then Source, then Parent last. This runs only after the spec matches the lib's chain, the staged text matches bytes, djb2, lines and shape, the lock is held, the full pre-state holds, the parent is unique and the name is free. The post-state is read back afterwards.
  - Replaces check class (Main is a Script, ClientMain a LocalScript), the live before and the post-state.
  - Destroys run only from the chain's own pre-state, on the reviewed class, bytes and djb2.
  - "Absent before its create" counts children by name under a unique parent.
  - The release refuses while the preview is set.
- Apply plan, the calls: I rebuilt every target from the 55 calls on disk, outside the lib. W01-W18 from orig\ give new\ (14 hunk builds and 4 part assemblies, `@U..x..@` expanded). U01-U14 and E01 give orig\ back, S13 gives the switch-on Config, and C01 gives new\ Config: all 33 byte-identical. Every call is ASCII and LF only.
- Apply plan, the additions fix-general-r1 #3 asked about: E05-E01 (the restore for a stop before W06), the generated S13, `gen.mjs --on` limited to the switch plus Knockback Horizontal/Vertical/SprintBonus values, and C01 writing new\ Config back. These are wanted: each keeps every state on a gated path, and rows that are read only with the switch on may return to new\'s values.
- Sizes and format: the largest Source is TrainingHarness at 159,187 characters (161,407 bytes), then MetaHarness at 157,873; all 18 are under 200,000. All 18 have `--!strict` on line 1, no CR, no BOM and a final LF. 17 end in a return (#2).
- StyLua and Selene: binaries found the way Foreman's lib/lint.mjs resolves them (STYLUA_BIN and SELENE_BIN unset, no ~/.local/bin, so T-Interactive\pipeline\vendor), run with games\voxelwars\stylua.toml and selene.toml. StyLua 2.5.2 --check is clean on all 18 files, and Selene 0.29.0 reports 0 errors, 0 warnings and 0 parse errors. Both live controls fired. My replacement code for #1, #2 and #3 is also clean.
- C170 controls (static). Each is a runtime override, switched back in withControl's pcall'd off step, and runMark always ends in restoreAll. A mark counts only with `pass and controlFailed`, and an error is not a pass.
  - KnockBot / KnockPlayer: `_Break("Knockback")` gives today's direct set and one-argument remote, so travel falls outside 6-11.
  - SprintHit: no bonus and no EndSprint, so the stance read in the same frame stays Sprint, which fails `== Walk`.
  - Crit: no crit flag.
  - Fall: no fall hit and no death.
  - SpawnSafe: no grace with a 5-block lift deals 10 (once #1 lands).
  - Gravity: 196.2 fails the gravity test and the 0.5-0.6 s band (0.42 s).
  - Refill: Data.NoRefill gives no refill by 13.5 s, so the second open is refused.
  - The real bands hold on paper: H 30 held from 0.45 s with decay 0.15^t gives about 9.1 studs (band 6-11), and H 56 gives about 16.9 (band 12-19, at least +4).
- Pins keep their meaning: each multiplies the expected damage only on a hit the server flagged crit, and armour applies after, so the expectation is exact (MELEE_DEALT 18 x 1.5 = 27).
- C55, C56, C58 and C59 are untouched: the MetaHarness diff is the header plus the loader. C56/C58's C56_PINS read top-level rows that did not change (Config's diff is +202 -0). C55 walks Items, and no item is added. C65: see #7.
- Loaders:
  - MetaHarness's FeelHarness, FxHarness and LootHarness blocks are untouched.
  - The GameplayHarness block has their shape (FindFirstChild, IsA, pcall, warn) and comes after LootHarness.
  - GameplayHarness.Init asserts Studio, returns with the switch off, and otherwise calls BotHarness.Extend({ checkIds, checks, handlers }), as FeelHarness does. BotHarness.Extend is unchanged.
  - Main requires BotHarness and MetaHarness only under Config.IsStudio.
- Not confirmed (Studio stage):
  - Whether the Knockback controls really fail at gravity 115 (B1's "about 1 stud" was seen at 196.2). Shown by t170Mark KnockBot and KnockPlayer: control travel under 6.
  - That a Studio client's Config sees GameplayPreview at load (fix-contract-r1 #2). Shown by KnockPlayer passing.
  - Crit, Fall and SpawnSafe, once #1 lands.
  - C59, C56 and C58 at gravity 115 with the hold. Shown by the MetaHarness C54-C62 rerun.
  - C124 after the isle rebuild (#6), and C107/C109 on the strip (#9).

WAITING ON AIDEN:
- None. The publish itself stays Aiden's Alt+P after 13b and the preflight, as planned. Every publishable state up to S18 behaves like v757, with or without the preview attribute, and #1 is not a publish risk: it blocks C170, not players.

FIX ORDER:
1. #1, #2 and #3. Each changes Source bytes (W01, W13 and W05), so they come first.
2. The integrate rerun: check, diffs, lint, gate on every state, chain, transport, `gen.mjs` with #4's fix, replay, lint of the calls, and `report.mjs` with #5's sentence.
3. The contract and plan text: #1's contract edits, then #5's contract sentence, #6, #7, #8 and #9.

VERDICT: NEEDS FIXES
