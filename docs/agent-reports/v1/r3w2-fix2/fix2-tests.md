=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Waves 2 and 3, fix round 2 (offline, the Game Master's Workflow B3)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Not used at all, not even to read: a Studio agent is applying fix round 1's calls there.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2\reports\fix2-tests.md
Architecture: r3w2\design.md, r3w2\contract.md, r3w2\prep-report.md, r3w2\reports\critic-fix1.md, the plan published-i-am-testing-rippling-moon.md; also read in full: review-fix1-correctness-r0.md, review-fix1-security-r0.md, review-fix1-publish-r0.md, fix1-tests.md, tests.md, testplay-checklist-w23.md
Mode: B targeted fixes (the tests owner's row: LoopHarness, tests.md, testplay-checklist-w23.md)
Task: critic-fix1 #2 (B3): the End Stone point-blank row in RESISTING_BREAKS, with the judge's counts; tests.md:96/:98/:99 and the Waves 2+3 checklist brought to fix round 2.

ROOT = C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2
WORK = C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2-fix2-tests (outside ROOT)

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ServerStorage.VoxelTest.LoopHarness (ModuleScript, 2334 -> 2339 lines) — the Tnt mark's fixture gains placed End Stone on top of the TNT, which must break point-blank. Power there is 4 x (1 - 1/3) = 2.67, over Resistance 2.5 (decision 19, contract 2.3). The End Stone 2 blocks out (1.33) must still stay. [surgical: 5 anchored edits by WORK\tools\build_loopharness.py from the round-1 file, sha256-pinned]
  - File: ROOT\new\ServerStorage\VoxelTest\LoopHarness.luau. 84,024 bytes / 82,358 chars, djb2 3624831871, sha256 b1697c6cf9b0c601cca4b522a0d80f27bbe63596080ff55c97244d1f6898d6c7. It was 83,492 / 3573524474, sha256 f28e44d8... The mirror manifest counts lines split on LF: 2335 -> 2340.
  - What changed (diff against round 1: 6 change groups in 5 regions; WORK\lint\LoopHarness-fix1-to-fix2.diff):
    - Header :32-43: the Tnt paragraph, reflowed at its own width, names both End Stones and which one goes.
    - :138: NEAR_BLOCKS' comment now reads "the End Stone that stays".
    - :231-240: RESISTING_BREAKS gains `{ Block = END_STONE, Offset = Vector3.new(0, 1, 0) }`. Its comment gives the arithmetic and says why the top is the cell to use.
    - :1795: tntText reads "Wood, Clay and End Stone on top gone %s (left [%s]) ... End Stone further out %s". The `%` placeholders are the same in number and order.
    - :1883: the evidence "want" reads "the TNT, %d Wool, the Wood, the Clay and the End Stone on top gone".
  - The judge's counts: `blast.broken == 1 + #WOOL_OFFSETS + #RESISTING_BREAKS` is now 6: the TNT, 2 Wool, the Wood, the Clay and the End Stone on top. `r.resistingGone` (all of RESISTING_BREAKS gone) and `r.fixture` (every block set) pick the row up with no code change. `r.endStoneStays` still judges the End Stone 2 blocks out. BLAST_HITS stays 3, because it counts characters.
  - Why the top cell. It is the TNT's one free face cell: Wool, Glass, the bed half, the placer's blast stand (1,0,0) and the Grass hold the other five. It is set with the rest of the fixture, after the placement and the Break, so the placer's line of sight is unchanged. The blast's line to it is vertical, and at RayStepBlocks 0.25 over 1 block its samples round to the two end cells only. It is beside the placer's head cell, not in it, and his throw goes the other way (toward the near bot's wall). decideHits takes no line of sight, and the blast removes blocks before it hits characters. So no hit, throw or other block changes.
  - Emulation (WORK\tools\emulate_blast.py, ExplosionService.breaks/shielded on the full fixture):
    - gone: Wool at 1 and 1.41 blocks, Wood 2.11 > 1.5, Clay 1.02 > 1, End Stone on top 2.67 > 2.5;
    - stay: Glass (immune), the Wool behind it (shielded), End Stone at 2 blocks (1.33);
    - broken including the TNT: 6, the same as the judge's formula.
- ROOT\reports\tests.md (the run sheet, a document), 39,302 bytes. What changed:
  - the round-2 line;
  - LoopHarness' numbers and its digest row (below);
  - the Explosives keys note, which now has both End Stone outcomes;
  - the run-time instances;
  - the Tnt row (the layout cell (2,2,0), broken = 6, outcome 5);
  - the "beyond the design" note;
  - the prerequisites, critic-fix1 #7 / review-fix1-correctness-r0 #2: :97-101 name steps 0a-9 (W01-W16), this round's S16, both apply routes (a from S0, b the delta from round 1's S16) and the rerun rule; :103 says P1L acts only at this round's S16 and :104 says P1E acts only at this round's S16 or FL;
  - the lint and verification lines, ISSUES #3's fixture list, TOTAL.
- ROOT\testplay-checklist-w23.md (a document), 10,227 bytes. Rewritten from critic-fix1.md's TEST-PLAY CHECKLIST and brought to fix round 2:
  - this round's states, with the TODO digests, and both routes in W2-1;
  - Fired Clay: W2-5 (card), W3-4 (buy, notice, hotbar), W3-11 (Training Give);
  - Bastion Stone and Glow Apple everywhere;
  - the labelled ModeTimer, including its phone form ("Tier II 3:5x", "Sudden Death 3:5x" with no mode name): W2-3, W2-9, W2-10;
  - every purchase notice in the card's words, "You purchased Glow Apple." among them (W3-4; an id notice is now a finding, not known issue #1);
  - critic-fix1 #10's optional VICTORY step as W2-17, run after W2-16 leaves the queue or in its own session.
- Round 1's three files are kept byte for byte in WORK\fix1\ (LoopHarness sha256 f28e44d8..., tests.md f5ea37b8..., testplay-checklist-w23.md 0edf8570...).

Rows for contract section 6.1's digest table (check.mjs's SHA_ROW form; tests.md :26-27 carries the same two rows):

| File (mirror-relative) | BASE | orig sha256 | new sha256 | lines orig -> new |
|---|---|---|---|---|
| `ServerStorage/VoxelTest/LoopHarness.luau` | NEW | none | `b1697c6cf9b0c601cca4b522a0d80f27bbe63596080ff55c97244d1f6898d6c7` | 0 -> 2339 |
| `ServerStorage/VoxelTest/MetaHarness.luau` | `r3w1\new` | `f71c217c4711a07dd82c07c66b6d0165e9361e9ed3c1a0b1b40f04fb1ac63a2a` | `23c451d4a6a64c6275af27a356435d39f1ddb4b6847f2b71d0445a3f54eb9882` (unchanged) | 4903 -> 4918 |

For the delta (round 1's S16 -> this round's S16), this owner's target is a replace of ServerStorage.VoxelTest.LoopHarness from 83492 / 3573524474 / 2335 to 84024 / 3624831871 / 2340 (bytes / djb2 / manifest lines). MetaHarness does not move.

REMOTES:
- None added, removed or changed. The harness is still reached only through the Studio-only BindableFunction ServerStorage.VoxelTest.HarnessCall.

INTERFACE CONTRACT: (mode B)
- N/A. No name, event, command or Config key changed. The fixture reads the same ids (END_STONE = "EndStone"), and Config.Explosives.Resistance is still not read by the harness.

INSTANCES CREATED:
- None in Studio (offline). At run time, the Tnt match sets one more fixture block (placed End Stone at the TNT's top cell, the player's team). The run's clean-up removes it if the blast did not.

ASSETS USED:
- None

SCHEMA MODULE: N/A

FIXES APPLIED:
- #1 [LOW] critic-fix1 #2 (B3, End Stone point-blank) ServerStorage.VoxelTest.LoopHarness — RESISTING_BREAKS row `{ Block = END_STONE, Offset = Vector3.new(0, 1, 0) }`, header and evidence text — VERIFIED: grep finds the row at :239 and "the End Stone on top gone" at :1883. The old fragments are absent: "Wood and Clay gone %s", "the Wood and the Clay gone;", "and End Stone NEAR_BLOCKS away." and "Neither cell touches". The emulation gives broken 6 = 1 + 2 + 3.
- #2 [LOW] critic-fix1 #7 / review-fix1-correctness-r0 #2 / review-fix1-publish-r0 #3 ROOT\reports\tests.md :96, :98, :99 (now :97-101, :103, :104) — VERIFIED:
  - grep finds no "1a-9", "only at S12", "S12 or FL", "K12" or "2784292820" in tests.md;
  - "steps 0a-9 (W01-W16", "only at S16, this round's" and "only at S16 or FL, this round's FL" are present.
- #3 [LOW] critic-fix1 #7 / publish-r0 #3 (checklist) and the task's list ROOT\testplay-checklist-w23.md — VERIFIED:
  - grep finds no "S12", "K12" or "2784292820". "Golden Apple" appears only in W2-5's "No cell reads ..." check, and W3-4 no longer looks for a row named "Golden Apple". The other "Golden" hits are W2-2's known-LOW template note and the unchanged id GoldenApple (W3-4's id-notice finding, W3-10, W3-11's Give_GoldenApple).
  - "Fired Clay" is present 7 times, "You purchased Glow Apple." once, and "W2-17 Optional, VICTORY" once.
  - The phone form "Tier II 3:5x" is present.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - LoopHarness: 2339 lines (wc -l). `--!strict` is line 1 and `return LoopHarness` is the last line (tail read).
  - 0 CR, no BOM, one final LF (bytecheck.py). The only non-ASCII is U+2500 in the section rules (house style).
  - 82,358 characters, under 200,000.
  - ROOT\new equals WORK\lint byte for byte (cmp).
  - Both documents: 0 CR, no BOM, one final LF. tests.md has U+2014 as before; the checklist has U+00B7, the HUD's own separator.
- [x] Remote cross-reference: no remote added or changed (R1)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0 (none in this file)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3): no game handler added; t171Mark and t171PlayAgain are unchanged
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A (no DataStore call)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  - The new offset is a layout constant in the UPPER_SNAKE fixture table at the top, like its neighbours.
  - The expected outcome comes from the fixture's design rows, not a typed number. Config.Gameplay is untouched.
- [x] StyLua and Selene
  - StyLua 2.5.2 (T-Interactive\pipeline\vendor) with games\voxelwars\stylua.toml: `--check` exits 0 on the final file.
  - Selene 0.29.0 with games\voxelwars\selene.toml (std roblox): 0 errors, 0 warnings, 0 parse errors.
  - The controls are live in the same configs: WORK\probe\probe.luau gave Selene 1 error and 2 warnings, and StyLua `--check` exit 1.
- [x] Switch rule:
  - LoopHarness.Init still returns at once while Config.Loop.Enabled and Config.Explosives.Enabled are both false, and its module scope creates and connects nothing.
  - The new row is read only inside tntRun, which runs only on t171Mark Tnt under explosivesOn("BedWars"). Every prefix with both switches off behaves as round 1's.
- [x] Owner table: I wrote only LoopHarness, tests.md, testplay-checklist-w23.md and this report under ROOT, plus my own WORK folder. I did not edit the repo or r3w1 (`git status --short` empty) and committed nothing.
- [ ] Instances proved with search_game_tree / inspect_instance
  Offline: Studio forbidden. The Game Master proves LoopHarness after this round's W07, or after the delta's LoopHarness write.
- [ ] get_console_output clean
  Not run (offline).
- [ ] Luau strict type check
  No luau-analyze in pipeline\vendor. By hand: the new row has RESISTING_BREAKS' declared type `{ Block: string, Offset: Vector3 }`, and END_STONE is a string constant declared above it (:193).

ISSUES:
#1 [LOW]: Digests from S7 on move again (W07 creates LoopHarness)
Location: ROOT\digest-chain.json, apply\calls W07-LoopHarness parts, the delta
Expected: the chain and the calls carry LoopHarness 84024 / 3624831871.   Actual: they still carry round 1's 83492 / 3573524474, because the integrator's tree is not this owner's.
Impact: none until applied. The old calls would refuse at their digest checks.
Fix: integrator — one integrate run after every round-2 owner. It covers the full chain from S0 and the delta from round 1's S16. This owner's delta target is the LoopHarness replace above.

#2 [LOW]: check.mjs still reads the tests owner's digest rows from reports\fix1-tests.md
Location: ROOT\apply\check.mjs:6, :21, :25, :63
Expected: the LoopHarness row is b1697c6c...   Actual: fix1-tests.md names f28e44d8..., so check.mjs would fail "sha256 differs from reports\fix1-tests.md". Contract 6.1 has no LoopHarness row (contract.md:219 is a text table row, which SHA_ROW does not match).
Impact: the integrate run stops at its first check.
Fix: integrator — read reports\fix2-tests.md (this report) in place of fix1-tests.md, or after it (the first match wins in check.mjs, so put fix2 first). Both rows are in SHA_ROW form here, and node's matchAll with check.mjs's regex parses them from tests.md (my run).

#3 [LOW]: TODO markers for this round's final numbers (no round-2 chain existed when I finished, 22:07)
Location: ROOT\reports\tests.md:97, :99, :103, :104; ROOT\testplay-checklist-w23.md:3, :5, :22 (grep "TODO(integrator")
Expected / Actual: they hold "TODO(integrator: fix round 2's S16 digest)", "... FL digest)" and "the delta's folder and run sheet". The script count 161 is written because this round creates no script.
Impact: none on players. Calls refuse off their states, so following the text fails closed.
Fix: integrator — fill them from this round's digest-chain.json and the delta's plan once generated (document only, no digest moves).

#4 [LOW]: Contract 2.7's "other text" row names LoopHarness's "End Stone" lines by old numbers
Location: ROOT\contract.md:219 (the contract owner's text)
Expected / Actual: "End Stone" now sits at LoopHarness :34, :35, :37, :138, :232, :1795 and :1883. It is still Studio-only harness text, and no player reads it.
Impact: none.
Fix: contract owner, optional — refresh the line list at the next contract touch.

#5 [LOW]: The new assertion is proven by the code read and the emulation only
Location: LoopHarness tntRun / tntJudge (the End Stone on top, broken 6)
Expected: C171 Tnt passes in Studio with its control showing its column.   Actual: offline.
Impact: the C171 run the Studio agent makes now is on round 1's harness, which has no top End Stone, so it proves round 1's build only.
Fix: Game Master — at this round's S16, in a new session with both previews, run the whole C171 sequence again (tests.md "Exact Studio sequence"; LoopMarks restarts at 0 each session). A failure is a finding for this owner, not a band to loosen.

WAITING ON AIDEN:
- None new from this owner. The TNT questionnaire ask (state.json id 102) is carried by the lenses and is unchanged.

TOTAL: 1 script modified (LoopHarness, 2339 lines); 2 documents updated (tests.md, testplay-checklist-w23.md)
READY FOR REVIEW
