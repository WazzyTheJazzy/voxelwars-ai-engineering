=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Wave 1 (offline prep, the Game Master's Workflow A), review round 2, lens (c): publish safety and tests
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Not called. The review is offline, and the mirror equals Studio (155 scripts, digest 2423447168, live v757). I re-proved that from the mirror's own manifest: 155 rows, 0 differ from their files.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\reports\review-publish-r2.md
Architecture: r3w1\design.md (the brief), the plan's "Wave 1: the fight and the fall" (C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md), r3w1\contract.md (as amended in fix round 2)
Task: Round 2 publish-lens review of the Wave 1 prep. It checks every round-1 issue in this lens, then looks for new ones.
Scope: HIGH (FULL for this lens).
- Read in full:
  - the 4 new files: KnockbackHold 126, FallService 333, FeelFx 369 and GameplayHarness 1715 lines (2,543 lines);
  - apply\lib.luau (833 lines);
  - the contract, the prep report, fix-movement-r2, fix-contract-r2 and review-publish-r1.
- Read as diffs (ROOT\diffs, all 18), plus targeted reads around them: the 14 modified files. That covers Config, StanceService, CombatService, AudioEvents, AudioCombat, Stance, Interact, SkyWars, Main, ClientMain, AudioHarness, BotHarness, TrainingHarness and MetaHarness, including MetaHarness's loaders, C56 and C58, and BotHarness.Extend.
- 31 integration points checked.
- Re-run by me, read-only, with my own scripts in scratchpad\rp2-lint (outside ROOT):
  - StyLua and Selene on all 18 new Sources;
  - the digest chain, from the mirror manifest, new\ and orig\;
  - all 24 gate copies, against their expected trees;
  - a transport rebuild of every target from the 55 call files on disk;
  - a scan of every Config.Gameplay row read against Config.
- Out of scope:
  - physics feel and lifecycle (lens a), including fix-movement-r2 #1 (the ledge under-count);
  - exploits in depth (lens b), including review-security-r0 #1-#3;
  - runtime behaviour (the Studio stage).
Completeness: GAP for the unchanged lines of the 14 modified files. I read their hunks and the integration points around them, not every unchanged line. Those lines are proven byte-identical to the live Source:
- orig\ equals the mirror byte for byte (cmp, all 14).
- My rebuild of orig\ plus the calls' hunks gives new\ byte for byte (35 of 35 rebuilds).
Every new file was read to its last line (`return <Module>`).
Play session: not checked. No Studio call was made, and nothing was started or written.

FOREMAN FINDINGS: 0 received on the 24 tree states (S0-S18, S19 = step 13b, and the restore states R14-R17); 2 exist only in the 2 injected control states.
- The 24 states:
  - Every one reads "MIRROR GATE PASSED", "totals: clean" and "blocking (critical/high): 0".
  - schema-guard: v4 b9bec3aff5c16421, unchanged.
  - remote-audit: handlers 28 / callers 55, as at S0.
- F1 (CTL-F1) src-mirror\ServerScriptService\Server\Services\FallService.luau: FALSE POSITIVE.
  - Evidence: `diff -r gate\S18 gate\CTL-F1` shows only FallService.luau:69, `local FallService = {}` rewritten as `local FallService={}` (an injected control).
  - No written tree contains it.
  - It proves StyLua is live in the gate, so no GATE-CLEAN is needed.
- L1 (CTL-L1) src-mirror\ServerScriptService\Server\Services\FallService.luau:332: FALSE POSITIVE.
  - Evidence: `diff -r gate\S18 gate\CTL-L1` shows only the appended `print(undefinedControlGlobal)` at line 332. The copy exits 2, as intended.
  - No written tree contains it.
  - It proves Selene errors block, so no GATE-CLEAN is needed.

ISSUES: 8 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 8)

#1 [LOW]: Main.server.luau still has no final `return` (review-publish-r0 #3 and r1 #2, open)
Location: ServerScriptService.Server.Main:263 (mirror: ServerScriptService/Server/Main.server.luau, line 263 of new\)
Expected: a final `return`, as the task's hard rule and contract rule 0.8 require. The other 17 files have one.   Actual: the last line is the "Server ready" print. The live v757 Main has none either.
Impact: none at run time. This is a convention gap that the hard rule names.
Fix: luau-scripter (Movement owner): append a blank line and `return` after the last line, ending with LF.
- W13's hash and every digest from S13 on move, so it belongs in the same integrate rerun as #2.
- If no other Source change is planned, the Game Master may waive it instead.
Current code:
```lua
print(string.format("[VoxelWars] Server ready with %d modes", #modes))
```
Replacement code:
```lua
print(string.format("[VoxelWars] Server ready with %d modes", #modes))

return
```

#2 [LOW]: SpawnSafe's Sky Wars and Training legs can still pass vacuously (review-publish-r0 #7 and r1 #3, open)
Location: ServerStorage.VoxelTest.GameplayHarness:1143-1145 (MARKS.SpawnSafe's `pass`). The file is byte-identical to rounds 0 and 1 (58480 / 4127043203).
Expected: each leg's "no fall damage" means "safe", not "fall damage is off there".
Actual: the control (Grace off) proves on the Bed Wars lift alone that damage can be seen. If Modes.SkyWars.FallDamage or Training.FallDamage were false, those legs would still pass.
Impact: a wrong mode row would pass C170. This is Studio only, and nothing changes for players.
Fix: luau-scripter (Tests owner): require both rows in the pass.
- W05 and every digest from S5 on move.
- review-correctness-r1 #3 (fallJudge's credit half) is the other open Tests fix in this file, so land both in one W05 change.
- I checked this block in round 1: StyLua and Selene are clean.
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

#3 [LOW]: The contract's 13a text still lacks the lock sentence (review-publish-r1 #5, half fixed)
Location: ROOT\contract.md section 4, "13a, preview on" (lines 571-575)
Expected: the contract says what the generated plan now says.
Actual:
- The plan has the sentence: gen.mjs:503, plan.md:77 and prep-report.md:339.
- The contract does not.
Impact: documentation only. A test-play agent briefed from the contract alone could clear DevPlayLock during 13a. P0, S13 and X1 would then refuse (safe direction), and the clean-up would fall back to an unreviewed one-line write.
Fix: contract owner: append this bullet to section 4, 13a:
`- Every play session in this window runs under that lock: the Game Master and every test-play agent (C170, tKnockSweep, the reruns, computer-player) are told the lock is held as r3w1-apply and must neither set nor clear DevPlayLock. If its value ever changes, P0, S13 and X1 refuse; the fallback is the one Edit line game:GetService("ReplicatedStorage"):SetAttribute("GameplayPreview", nil).`

#4 [LOW]: The C124 isle rebuild is still not a row in the contract's write order (review-publish-r0 #4 and r1 #6, open)
Location: contract.md section 4, the table (between rows 12 and 13). prep-report.md APPLY PLAN 3 names it after X1, but the contract does not.
Expected: every write the wave needs appears in the order the publish-safety argument covers.   Actual: build-movement #1's isle moves and the ServerStorage.ArenaDecor.<Mode> rebuild appear only in the prep report's release line.
Impact: documentation only. The rebuild is world data, so the script digest does not move, and it is safe at every prefix (gaps only grow).
Fix: contract owner: add this row between 12 and 13:
`| 12b | C124 isle rebuild (world-builder, Studio Edit, under its own DevPlayLock, after X1 and before K18): the placement and "on" row moves, reach.gravity 115, make_town_art.py --arenas, world/90_arena_art_lib.luau | ServerStorage.ArenaDecor.<BedWars, SkyWars, Training> | Models (no script; the script digest is unchanged) |`
Then note under the table that the one-write rollback does not undo it, and need not.

#5 [LOW]: "Unchanged: ... C65" is still not literally true (review-publish-r0 #5 and r1 #7, open)
Location: contract.md 2.16, line 518 (the "Unchanged" bullet); ServerStorage.VoxelTest.TrainingHarness useHit, itemDrive and CHECKS.C65
Expected: the contract's "unchanged" means the code is untouched.   Actual: C65's item list and pass rule are unchanged, but it now judges hits through the crit-aware useHit, and its evidence gains "crits=n" on a crit. With the switch off it is byte-identical in behaviour.
Impact: a reader expects C65's code untouched and finds it changed.
Fix: contract owner: replace the bullet with:
`- **Unchanged:** C55, C56, C58, C59, and C65's item list and pass rule. C65 and C67 judge their hits through the crit-aware useHit and dummyDrive, and add crits= to the evidence only on a crit. C56 reads the top-level rows, which stay. Its smallest-gap test passes at 0.5 ≥ 0.42.`

#6 [LOW]: The C59 risk note still names the wrong cause (review-publish-r0 #6 and r1 #8, open)
Location: contract.md 2.16, lines 519-521
Expected: the note says what can move C59.
Actual:
- C59's blow is CutsceneProbe's own client-side `root.AssemblyLinearVelocity = C59_KNOCK`.
- It never passes through CombatService, Combat_Knockback or KnockbackHold.
- So "a held throw is 6-11 studs" does not apply to it.
Impact: tuning attention goes to the wrong place.
- Gravity 115 is what reaches C59: a 0.547 s jump against its 0.6 s read window.
- Rise is safe: 26²/(2 x 115) = 2.9 against C59_MIN_RISE 1.
Fix: contract owner: replace the three lines with:
`- **Risk to watch: C59.** C59 measures its own client-side blow (CutsceneProbe C59_KNOCK), not the held push. Only gravity 115 reaches it, and its read windows (0.6 s, 0.45 s settle) cover a 0.55 s jump and a 0.23 s step-off with little margin. A failing rerun points at gravity timing, not at the hold or the knockback rows.`

#7 [LOW]: AudioHarness C107/C109 are still missing from the Wave 1 reruns (review-publish-r0 #8 and r1 #9, open)
Location: C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md, Verification step 4, Wave 1 ("C170 plus reruns of ... C108, C124")
Expected: every check whose ground changes is rerun with the switch (preview) on.
Actual: AudioHarness builds C107/C109's strip at STRIP_Y 24 cells over Training (AudioHarness:44), and Config.Training.FallDamage is now true. A step off the strip is a 24-block fall: (24 - 3) x 5 = 105 damage.
Impact: a C107/C109 failure would first show after the publish. It is harness-only; players never stand on that strip.
Fix: Game Master: change the line to `- **Wave 1:** C170 plus reruns of MetaHarness C54-C62, BotHarness C01-C19, TrainingHarness C63-C103, AudioHarness C107, C108 and C109, and C124.`

#8 [LOW]: The prep report gives the wrong reason why ClientMain's new Config require is harmless (new)
Location: ROOT\apply\report.mjs:224, which flows into prep-report.md "WHAT EACH PREFIX SWITCHES ON", row S14
Expected: the stated reason is true.
Actual:
- The row says "requires Config (already loaded by Theme)". Theme requires nothing: its only `require` matches are comments.
- The claim itself holds for another reason. In v757, ClientMain's very next require, Hotbar, requires Config at Hotbar.luau:18. Config's module scope only builds tables and, in Studio alone, reads one attribute.
- So the new line moves Config's first load two statements earlier, with no other effect.
Impact: documentation only. A reader checking the prefix argument would find the stated reason false.
Fix: luau-scripter (Integrate): at report.mjs:224 change the text to `ClientMain: "requires Config, which Hotbar (the next require) loaded anyway; FeelFx is gated off",`, then regenerate the prep report in the next rerun. No call or digest moves.

KID SAFETY:
- Paid grants: no purchase code is added or changed. No added line in the 18 files has a PromptPurchase, ProcessReceipt or grant, and exploit-lint finds 0 in all 24 states.
- ProcessReceipt count: unchanged by this wave. None of the 18 files adds an assignment.
- PolicyService: not applicable. Refills and guarantees are free chest loot, rolled on the server (SkyWars rollLoot). No paid random item or trading is added.
- Free text between players: none.
  - Stance only reads `UserInputService:GetFocusedTextBox()` and ChatInputBarConfiguration.IsFocused, to ignore typing.
  - No TextBox is created, and no text leaves the client.
- Client-supplied amount/reward/position/outcome: none.
  - remote-audit reads 28 handlers and 55 callers in every state, so no client-to-server remote is added.
  - Combat_Knockback gains `hold = true` and Combat_Hit gains `crit = true`. Both go server to client.
  - Double-tap W sends the existing, validated and rate-limited `Move_Stance("Sprint")`.

VERIFIED CORRECT:
- Round 1 issues in this lens:
  - #1 (HIGH, FootprintStuds missing) is FIXED.
    - Config.luau:82 has `FootprintStuds: number,` in FallRows.
    - Config.luau:756 has `FootprintStuds = 0.8`.
    - Contract 2.1 and 2.11 describe the five rays and the level-ray rule, and match FallService.floorUnder (lines 126-145).
    - My own scan of every `Config.Gameplay.` / `GAMEPLAY.` / `gameplay.` read, and of its table aliases in all 18 files, finds no row that Config lacks.
    - fix-contract-r2 #2: I accept the row comment's new wording. My round-1 reason ("inside the hitbox's 0.9") was wrong, because only the Torso collides.
    - fix-contract-r2 #5 (the singular "the floor ray" on RayUpStuds) is true of each ray. No change is needed.
  - #4 (LOW, plan sizes) is FIXED.
    - gen.mjs:348 writes `partBytes`.
    - plan.json's 55 call sizes equal the files on disk (0 mismatches).
    - The largest call is W05-GameplayHarness-p1 at 22,490 bytes, and the total is 217,720 bytes, as the prep report now says.
  - #5 (LOW, the lock sentence) is fixed in the generated plan; the contract half is #3 here.
  - Open, unchanged: #2 here (r1 #2), #2 here (r1 #3), and #4-#7 here (r1 #6-#9).
- Every prefix S1-S18 with the switch off (each off-path read; only Config and FallService moved since round 1):
  - W01 Config:
    - The new rows are read by no loop. The only key loop over Config.Modes is CutsceneProbe:685, and no new Modes key is added.
    - No code iterates Config.Training, a mode row, Gameplay or Audio.Rows generically (grep of the mirror). No code hashes or encodes a Config table.
    - HitCrit and CritRow exist only behind `gameplay.Enabled and gameplay.Crit.Enabled`.
    - The preview block's `IS_STUDIO` (Config:12) short-circuits on live. The switch line occurs exactly once.
    - FootprintStuds is data that only FallService reads.
  - W02-W05: nothing requires the new modules before W07 (KnockbackHold, side-effect free), W13 (FallService, under the switch) or W18 (GameplayHarness).
    - Their module scopes create and connect nothing. FeelFx makes only a RaycastParams and a Random, and GameplayHarness only requires modules that already exist.
    - FallService's level-ray change lives inside floorUnder, which runs only from the sampler.
  - W06 StanceService: EndSprint's only caller is CombatService under kbOn.
  - W07 CombatService:
    - kbOn is false, so the immunity is HitInvulnerability and the push is today's `knockback()` with one remote argument.
    - isCrit returns false at its predicate, so `amount` is `damage`, Damage's 7th argument is nil and the payload adds no key.
    - The module-scope KnockbackHold require has been satisfied since S2.
  - W08 AudioEvents: `crit` is false, so the 4-argument FireClient is unchanged.
  - W09 AudioCombat: CritRow is nil and the predicate is false.
  - W10 Stance:
    - onDoubleTapKey returns at its first test, and readServerStance from Heartbeat is gated.
    - The always-connected attribute watch only stores serverStance, and it is disconnected on each new character.
    - The module-scope TextChatService lookup is a service fetch.
  - W11 Interact: hoverPoint is state only. `mined` is gated, with no listeners anyway. Combat_Knockback with no `hold` argument is today's velocity set.
  - W12 SkyWars:
    - refillOn is false, so there is no guarantee, no RefillsDone, no refill, and today's scoreboard lines in today's order.
    - rollLoot makes the same math.random draws in the same order; InventoryService has no random draw, so moving Give after the draws changes nothing.
    - Training's 6-argument AddChest gives Island = false, and rollGuarantee returns before it reads match.Data.
  - W13 Main: gravity and the FallService init are gated, so the place keeps its saved 196.2.
  - W14 ClientMain: Config was already loaded on the next line (#8). FeelFx is gated. The final `return` is valid.
  - W15-W18 harness pins: with no crit every expectation is multiplied by 1, the evidence is byte-identical and no `crits` key exists. TrainingHarness invulnerableWait() is 0.50, the old constant. All 6 one-value callers of damageSince take its first value.
  - During 13a, a publish would ship the S18 Source plus the GameplayPreview attribute. No game code enumerates ReplicatedStorage's attributes (grep: GetAttributes() is used only on players and KitArt parts), and Config reads the attribute only in Studio.
- Digest chain, recomputed independently (my own Python: djb2 over the sorted `path|class|bytes|hash` rows):
  - S0 = 155 / 2423447168, from the mirror files.
  - S1-S18 equal digest-chain.json's post, after and class for all 18 writes; S18 = 159 / 1506002480.
  - S19 = 159 / 1979041250, with Config 91609 / 1244226217.
  - The full restore passes through S17..S5, then R14 159/3337216742, R15 158/2708647184, R16 157/2431876218 and R17 156/2429429315, and ends at S0.
  - The one-write rollback lands on S18. All equal the chain and the prep report.
- Gates:
  - Each of the 24 gate copies holds exactly its expected tree: 0 extra, 0 missing, 0 differing.
  - Each copy's manifest matches its files.
  - Each copy's foreman.json, selene.toml, stylua.toml, content/assets.json and releases/.schema-snapshot.json are the game folder's, byte for byte.
- Apply plan and calls:
  - lib.luau, read in full:
    - A create runs only after the spec, the staging, the lock and the full pre-state are checked and the parent is unique with no child of that name. It then makes `Instance.new`, sets Name, then Source, and sets Parent last.
    - A replace checks class (Main is a Script, ClientMain a LocalScript), the live before and the post-state.
    - A destroy runs only from a named chain state, on the reviewed class, bytes and djb2.
    - setPreview(true) runs only at S18 exactly.
    - The release refuses while the preview is set.
    - The switch clears the attribute in the same chunk.
  - My transport rebuild: W01-W18 from orig\ give new\, U01-U14 and E01 give orig\ back, S13 gives the switch-on Config and C01 gives new\'s Config. That is 35 of 35, byte for byte.
  - All 55 calls are ASCII and LF only.
  - `gen.mjs --on` accepts only the switch line and Knockback Horizontal/Vertical/SprintBonus values (gen.mjs:156-175).
- Sizes and format:
  - The largest Source is TrainingHarness at 159,187 characters (161,407 bytes), then MetaHarness at 157,873. All 18 are under 200,000.
  - All 18 have `--!strict` on line 1, no CR, no BOM, a final LF and no trailing blank line. 17 end in a return (#1).
- StyLua and Selene:
  - Binaries found the way lib/lint.mjs resolveBin does: STYLUA_BIN and SELENE_BIN are unset and ~/.local/bin has none, so both come from T-Interactive\pipeline\vendor.
  - Run with games\voxelwars\stylua.toml and selene.toml on a copy of new\: StyLua 2.5.2 `--check` exits 0, and Selene 0.29.0 reports 0 errors, 0 warnings and 0 parse errors.
  - Both live controls fired: StyLua exit 1, and Selene exit 1 on an undefined global.
  - The S19 gate copy (switch on) is also StyLua- and Selene-clean.
- C170 controls (static):
  - The framework:
    - Each control is a runtime override, switched back in withControl's pcall'd off step, and runMark always ends in restoreAll.
    - A mark counts only with `pass and controlFailed`, and a mark error is a fail.
  - What each control puts back:
    - KnockBot, KnockPlayer and SprintHit: `_Break("Knockback")` gives today's push, HitInvulnerability, one remote argument and no EndSprint. SprintHit's stance then stays Sprint, which fails `== Walk` deterministically.
    - Crit: no crit flag, so `lifted.crit` fails.
    - Fall: no fall hit and no death.
    - SpawnSafe: no grace, and the 5-block lift deals (5 - 3) x 5 = 10.
    - Gravity: 196.2 fails the gravity test.
    - Refill: Data.NoRefill gives no refill by 13.5 s, and the second open is refused.
- Pins keep their meaning: each multiplies the expected damage only on a hit the server flagged crit, with armour after (CombatService multiplies before Damage applies armour). For example, MELEE_DEALT 18 x 1.5 = 27.
- C55, C56, C58 and C59 are untouched:
  - The MetaHarness diff is the header plus the loader.
  - C56/C58's C56_PINS read top-level rows, and Config's diff is +204 -0.
  - C56's smallest gap at HitImmunity 0.5 clears 0.45 - 0.03.
  - C58_BOT_GAP 0.7 clears 0.5.
  - C55 walks Items, and no item is added.
  - C65: see #5.
- Loaders:
  - MetaHarness's FeelHarness, FxHarness and LootHarness blocks are untouched.
  - The GameplayHarness block has their shape (FindFirstChild, IsA, pcall, warn) and comes after LootHarness.
  - GameplayHarness.Init asserts Studio, returns with the switch off, and otherwise calls BotHarness.Extend({ checkIds, checks, handlers }), as FeelHarness does. BotHarness.Extend (BotHarness:3095-3115) is unchanged.
- The prep report's LOW #4 items left to the reviewer are outside this lens: fix-movement-r2 #1, and review-security-r0 #1-#3. None is CRITICAL, and none can run with the switch off, because FallService is never required.
- Not confirmed (Studio stage):
  - Whether the Knockback controls really fail at gravity 115 (B1's "about 1 stud" was seen at 196.2). Shown by t170Mark KnockBot and KnockPlayer: control travel under 6.
  - That a Studio client's Config sees GameplayPreview at load. Shown by KnockPlayer passing.
  - C59, C56 and C58 at gravity 115 with the hold. Shown by the MetaHarness C54-C62 rerun.
  - C124 after the isle rebuild (#4), and C107/C109 on the strip (#7).

WAITING ON AIDEN:
- None. The publish itself stays Aiden's Alt+P after 13b and the preflight, as planned. Every publishable state up to S18 behaves like v757, with or without the preview attribute.

FIX ORDER:
1. #1 and #2, if the Game Master takes them: Source changes in W13 and W05. Land them together with review-correctness-r1 #3, then run one integrate rerun (check, diffs, lint, gates, chain, transport, gen, replay, report) with #8's text.
2. The text items, in any order: #3, #4, #5, #6 (contract) and #7 (plan).
None blocks the apply.

VERDICT: PASS
