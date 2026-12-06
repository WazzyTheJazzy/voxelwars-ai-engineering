=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Waves 2 and 3, fix round 1 (offline, the Game Master's Workflow B2)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Not used: offline task, no Studio call of any kind (the Game Master is test-playing Wave 1 there).
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2\reports\fix1-tests.md
Architecture: r3w2\design.md, r3w2\contract.md, r3w2\prep-report.md, the plan published-i-am-testing-rippling-moon.md (Wave 2 and Wave 3); fix sources read in full: reports\critic.md, review-publish-r1.md, review-correctness-r0.md
Mode: B targeted fixes (tests owner row: LoopHarness and the run sheet)
Task: LoopHarness and the run sheet: controls assert design.md's control column; PlayAgain's "unqueued" is measurable and an abandoned run cleans up; Plating II and the team title; the Next line; the placer in his own radius with Wood and Clay; tests.md's preview and C170 lines.

ROOT = C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2

SCRIPTS CREATED:
- None (LoopHarness is new to this prep but already existed before this round; see SCRIPTS MODIFIED)

SCRIPTS MODIFIED:
- ServerStorage.VoxelTest.LoopHarness (ModuleScript, 2018 -> 2334 lines) — every C171 control now has to show design.md's control column as well as fail the judge; Upgrades buys Plating II and judges the team title; Tiers reads the scoreboard's Next line; Tnt puts the placer in his own radius and adds placed Wood and Clay; PlayAgain measures "in no match, in no queue" on the server and ends an abandoned run by itself. [rewrite: 6 fixes across 4 marks, done as anchored edits on the one file, StyLua-formatted to a fixed point]
  - File: ROOT\new\ServerStorage\VoxelTest\LoopHarness.luau. 83,492 bytes / 81,826 chars. sha256 f28e44d827eb510b98749195c58200e15b767d5ca8a5a7f4a5f73bfae8173206 (was 6aa7040388b70a0181c1f1d61a566f5dffdbb54b2befb49de0a805fc2871f0fd).
  - BASE: none (a NEW file in this prep), so ROOT\orig holds no LoopHarness, as before.
- ServerStorage.VoxelTest.MetaHarness: not touched (the loader needs no change). ROOT\new sha256 23c451d4a6a64c62... unchanged. ROOT\orig\ServerStorage\VoxelTest\MetaHarness.luau is byte-equal (cmp) to its BASE r3w1\new (sha256 f71c217c4711a07d...).
- ROOT\reports\tests.md (the run sheet, a document): the three lines review-publish-r1 #4 names, the mark table, the logger's description, bands, names read, instances, durations, the PlayAgain notes, and the digest row (LoopHarness sha256 f28e44d8..., 0 -> 2334 lines).

Rows for contract section 6.1's digest table (for the contract owner and the integrator):

| File (mirror-relative) | BASE | orig sha256 | new sha256 | lines orig -> new |
|---|---|---|---|---|
| `ServerStorage/VoxelTest/LoopHarness.luau` | NEW | none | `f28e44d827eb510b98749195c58200e15b767d5ca8a5a7f4a5f73bfae8173206` | 0 -> 2334 |
| `ServerStorage/VoxelTest/MetaHarness.luau` | `r3w1\new` | `f71c217c4711a07dd82c07c66b6d0165e9361e9ed3c1a0b1b40f04fb1ac63a2a` | `23c451d4a6a64c6275af27a356435d39f1ddb4b6847f2b71d0445a3f54eb9882` (unchanged) | 4903 -> 4918 |

REMOTES:
- No remote added, removed or changed. The harness is reached only through the existing Studio-only BindableFunction ServerStorage.VoxelTest.HarnessCall.
- Queue_Request (RemoteEvent, client->server, payload: (action: string, modeId: string?)), existing: fired by StarterPlayer.StarterPlayerScripts.Controllers.Rewards (Play again) and MetaUI, handled by ServerScriptService.Server.Services.QueueService. LoopHarness's Studio-only logger for it now records `{ action, modeId, inMatch, queued, at }`. `queued` comes from a Heartbeat poll of `QueueService.GetQueue(player)` from the frame before the request. Both connections end at the check, at the next start, at a failed start, or by themselves PLAY_AGAIN_ABANDON_SECONDS after the close.

INTERFACE CONTRACT: (mode B; "- N/A" otherwise)
- N/A. No contract name changed. For the contract owner: contract 3.9's logger row gains `queued` (the server's reading), and the real path's "unqueued" is now measured on the server. The client's `fired[1].inMatch / queued` are logged only, because Rewards writes a row only after its own guard, so they cannot fail (review-correctness-r0 #1).

INSTANCES CREATED: (non-script instances; "- None" if none)
- None in Studio (offline). At run time, besides what tests.md already lists: two more fixture blocks in the Tnt match (placed Wood and Clay, removed by the run's clean-up) and the PlayAgain Heartbeat poll connection (disconnected with the logger).

ASSETS USED:
- None

SCHEMA MODULE: N/A

FIXES APPLIED:
- #1 [LOW] review-publish-r1 #3 / critic #2. LoopHarness: `local NO_ENTRY = "noentry"` after `RULE` (:172). Each mark's `controlFailed` is now `not <judge>(control) and controlIsBase`.
  - Upgrades (:1042): the review's block, plus every other upgrade purchase in CONTROL_BUYS (:217) is NO_ENTRY, no TeamUpgrade event, and no Bought title.
  - Tiers (:1368): the review's block (no changes, no events, TiersDone nil), plus no tier title (tierTitleCount, :1303) and no Next line.
  - Tnt (:1860): the review's block (primed false, blasts 0), plus `placed == OK` and `breakDuringFuse == OK`, which is the "inert block" evidence (Hardness 0).
  - PlayAgain (playAgainCheck, :2191): the review's block exactly (broken, pressed == false, nothing in `fired`, no logged Join, not core).
  - c171's state text now reads "did not fail with its control column" in place of "PASSED".
  - VERIFIED: `grep` finds `controlFailed = not upgradesJudge(control) and controlIsBase` (:1072), `... tiersJudge ...` (:1381), `... tntJudge ...` (:1876) and `e.pressed == false` (:2218). It finds no `controlFailed = not <x>Judge(control),` and no `e.broken == true and not core`.
- #2 [LOW] review-correctness-r0 #1 (by the task's choice: make it measurable, not drop it).
  - playAgainStart (:2091) connects a Heartbeat poll, `queuedBefore = QueueService.GetQueue(p)` (:2117), and the logger records `queued = queuedBefore ~= nil` (:2131) beside its existing `inMatch = MatchService.GetMatch(from) ~= nil`. The poll is needed because QueueService's handler may run before or after the logger's, so reading the queue at the request could see the Join itself.
  - playAgainCore (:2032) asserts the server's `join.inMatch == false and join.queued == false` (:2046). The always-false client terms are now a log only, labelled in the evidence text "logged after its guard".
  - The header and the evidence wording now name what is measured.
  - VERIFIED: `sent.inMatch == false` and `sent.queued == false` are absent, and `and join.queued == false` is present.
- #3 [LOW] review-correctness-r0 #2.
  - Constants: `PLAY_AGAIN_ABANDON_SECONDS = 120` (:146), with the review's delay block at :2145, which runs PLAY_AGAIN_END_AFTER + EndScreenTime + 120 s after the start.
  - Matching: the timer ends a run only when that run is still the current one (its Connection matches), so a newer run is never touched. It then clears busy if busy is still PlayAgain.
  - endPlayAgainRun takes a `leaveQueue` flag (:2019) and disconnects the logger and the poll on every exit. The check, the next start and a failed start pass true. The abandon timer passes false, because the logger already left every Join it saw, and a Leave there could only take the Game Master out of a queue he joined by hand later.
  - VERIFIED: `run.Poll:Disconnect()` (:2021); all 4 endPlayAgainRun calls pass the flag (grep).
- #4 [LOW] critic #6.
  - upgradesRun (:804) wraps the harness match's own `Title` as tiersRun does, and sets it back with `match.Title = nil` after the pcall. Each title records `{ everyone, teamOnly, text, subtitle }`. `teamOnly` comes from toTeamOnly (:781): the target is a list, not one participant, holding exactly the team's members. It is read under pcall, so the reading can never break the grant.
  - After Plating I and its hit, standBoth, buy `plating2` (`"ok"`), then the bot's hit is judged as sword x (1 - plating2.Value) x (1 - PLAYER_ARMOR) = 20 x 0.84 x 0.75 = 12.6.
  - The final balance is START_DIAMONDS less all four Costs (6), with `owned[plating2.Id] == true`. There are four TeamUpgrade events in order (keen, forge, plating1, plating2).
  - teamTitlesOk (:915) requires exactly one title per purchase with text `string.format(Copy.Bought, DisplayName, row.Name)`, subtitle `row.Blurb`, and teamOnly.
  - VERIFIED: `owned[plating2.Id] == true` and `teamTitlesOk(r, bought)` are present (:983, :985), and `owned[plating2.Id] == nil` is absent.
- #5 [LOW] critic #7. The critic's tiersRun block, read under pcall (`pcall(mode.Scoreboard, match, session.Bots[1])`), collects `nextNames`, which is added to the result.
  - tiersJudge's tail asserts the names of the watched steps, then the next step's Name or SuddenDeathName: "Tier II|Tier III|Sudden Death" with today's rows. This stays right if a third step row is added later, which the critic's version would fail.
  - VERIFIED: present at :1296. On the off path, `string.format(Line, "Sudden Death")` = "Next: Sudden Death in " never prefixes today's "Sudden Death in ", so the control's nextNames stays empty.
- #6 [LOW] critic #8.
  - The placer still buys, places and Breaks from PLACER_STAND (2,0,-5). Then he is placed at PLACER_BLAST_STAND = (1,0,0) and healed (:1555). That is SELF_BLOCKS = 1 from the TNT, on the axis to the near bot, so his push goes into the same Obsidian wall and he stays on the island.
  - Judged:
    - exactly one "explosion" Damage on him, with no attacker and itemId TNT;
    - dealt equal (+-0.01) to Damage x (1 - d/9) x SelfScale x (1 - armour) at his decided root position (about 19);
    - one Knockback with no attacker;
    - `CombatService.GetKiller(p) == nil` read right after the blast (:1598), so no kill credit on him, not even his own;
    - no Death of him;
    - BLAST_HITS is now 3.
  - RESISTING_BREAKS (:232) adds placed Wood at (-1,0,-1) from the TNT (1.41 blocks, Power 2.11 > 1.5) and Clay at (-1,0,-2) (2.24 blocks, 1.02 > 1). Both must be gone, and `blast.broken == 1 + #WOOL_OFFSETS + #RESISTING_BREAKS` (5).
  - End Stone stays at 2 blocks: Power 1.33 < the contract owner's 2.5, which I confirmed in ROOT\new Config.luau:1405.
  - VERIFIED by a Python emulation of ExplosionService.shielded on the full fixture: only the Wool behind the Glass is shielded, and Wood, Clay, the two Wool and the End Stone have a clear line.
- #7 [LOW] review-publish-r1 #4 / critic #4. tests.md:98-99 now set the previews only through `apply\calls\P1L-loop-preview-on.luau` / `P1E-explosives-preview-on.luau`. tests.md:152 points the C170 rerun at r3w1\fix3\reports\fix3-tests.md "Studio command sequence for the Game Master (C170 now has 9 marks)", the review's replacement text.
  - VERIFIED: both P1L/P1E lines and the fix3-tests.md line are present. `SetAttribute("LoopPreview", true)` and the old `r3w1\reports\tests.md "Exact Studio sequence"` pointer are absent (grep). The heading exists in that file (:79), with "GameplayMarks 9 of 9" (:102).

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - LoopHarness 2334 lines (wc -l).
  - LF only (0 CR), no BOM, one final LF, `--!strict` on line 1, last line `return LoopHarness` (python -I bytecheck.py).
  - Only non-ASCII is U+2500 in the section rules (house style). 81,826 characters, under 200,000.
  - tests.md: 0 CR, no BOM, one final LF (Python -I, newline="\n" for the one scripted write).
- [x] Remote cross-reference: no remote added or changed (R1); the logger stays a Studio-only listener whose client arguments are typed before use
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0 (none in this file)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): no game handler added; t171Mark / t171PlayAgain keep their argument, predicate and busy checks
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A (no DataStore call)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  - The new numbers are UPPER_SNAKE harness constants at the top (SELF_BLOCKS, PLAY_AGAIN_ABANDON_SECONDS, BLAST_HITS, RESISTING_BREAKS, PLACER_BLAST_STAND).
  - Expected values come from Config rows (Copy.Bought, Blurb, Plating II's Value and Cost, Tiers.Line, Steps[].Name, SuddenDeathName, Explosives.SelfScale).
  - Config.Gameplay is read only.
- [x] Every cross-file name checked against ROOT\new and the mirror (grep and read):
  - BedWars: Scoreboard (:783), its second line `string.format(Config.Loop.Tiers.Line, name) ..` (:791), and grantTeamUpgrade's `match:Title(team.Members, string.format(copy.Bought, Participant.DisplayName(player), row.Name), row.Blurb, ...)` (:700-704).
  - ShopService `"noentry"` comes before the range check (:163, :181), so every control buy is NO_ENTRY wherever the player stands.
  - CombatService.GetKiller (:170). QueueService.GetQueue (mirror :141). Match.Title is a metatable method (mirror MatchService :138, :317), so `match.Title = nil` restores it. Participant.Is / DisplayName exist (mirror Participant :32, :86).
  - ExplosionService decideHits' placer branch (`amount * SelfScale`, no Attacker; :146-150) and its hit count (:198-214).
  - The Blocks ids Wood and Clay (mirror Blocks :45, :52).
- [x] StyLua and Selene
  - StyLua 2.5.2 (pipeline/vendor) with games/voxelwars/stylua.toml: formatted to a fixed point, then `--check` exits 0 on the file in ROOT\new.
  - Selene 0.29.0 with games/voxelwars/selene.toml (std roblox): 0 errors, 0 warnings, 0 parse errors.
  - Both live controls fired in the same tree: a probe gave 1 error and 3 warnings (undefined global, unused, shadowing), and an unformatted file failed `--check`.
  - Lint tree (copies only): <scratchpad>\r3w2-fix1-tests-lint, byte-equal (cmp) to ROOT\new.
- [x] Switch rule: unchanged. LoopHarness.Init still returns before anything while Config.Loop.Enabled and Config.Explosives.Enabled are both false, its module scope still creates and connects nothing, and every new connection (the poll) lives inside a PlayAgain start.
- [x] ROOT\orig: no LoopHarness (NEW, no BASE); MetaHarness orig byte-equal to r3w1\new (cmp). I touched no other file. The repo and r3w1 were not edited (`git status --short` empty); nothing committed.
- [ ] Instances proved with search_game_tree / inspect_instance
  Offline task: Studio is forbidden. The Game Master proves LoopHarness after its write step.
- [ ] get_console_output clean
  Not run (offline).
- [ ] Luau strict type check
  No luau-analyze in pipeline/vendor. Checked by hand:
  - new optionals are refined in the same `and` chain (`record ~= nil and VoxelService.Get(record.Key)`, `own ~= nil and ...`);
  - pcall multi-returns are taken as `(ok, _, board)` / `(read, teamOnly)`;
  - RESISTING_BREAKS and the reading tables are typed;
  - the Upgrades Title wrap has Match.Title's signature.

ISSUES:
#1 [LOW]: Digests from S4 on move again
Location: ROOT\digest-chain.json, apply\calls\W04-LoopHarness-p1..p4.luau, contract 6.1
Expected: the chain names LoopHarness sha256 f28e44d8...   Actual: it still names 6aa70403... (the integrator's tree is untouched by this owner, by rule).
Impact: none until applied: the apply calls would refuse at the BASE/digest check.
Fix: integrator — one integrate run (chain, gate, gen, replay, lint, proof, report) after every fix owner of this round; contract owner — contract 6.1's LoopHarness row (the table above).

#2 [LOW]: The new C171 assertions are proven only by the code read
Location: LoopHarness Upgrades (Plating II hit 12.6, the team titles), Tiers (the Next line), Tnt (the placer's SelfScale hit about 19, his throw and GetKiller nil; Wood and Clay gone, broken 5, hit 3), PlayAgain (the server's queued)
Expected: each passes in Studio with its control showing its column.   Actual: offline; no Studio run.
Impact: a Studio run may show a fixture detail to tune. The one I would watch first is Tnt's placer at (1,0,0): his client-held push goes toward the near bot and its wall. If he ever lands off the island, `placerDeaths == 0` fails the mark visibly, never as a wrong pass.
Fix: Game Master — run C171 by tests.md "Exact Studio sequence" in the Wave 2/3 windows; a failure is a finding for luau-scripter (tests), not a band to loosen.

#3 [INFO]: Harness evidence strings still say "End Stone"
Location: LoopHarness tntText and the Tnt evidence (Studio only)
Expected / Actual: this round's display-name renames are player text in Blocks / Items / MetaConfig; the harness uses the id `EndStone` for every lookup and prints "End Stone" only in Studio evidence, which no player sees (critic VERIFIED CORRECT "Text").
Impact: none on players.
Fix: none needed; rename at the next tests touch if wanted.

WAITING ON AIDEN:
- None

TOTAL: 1 script modified, 2334 lines (LoopHarness); MetaHarness unchanged (4918); tests.md updated
READY FOR REVIEW
