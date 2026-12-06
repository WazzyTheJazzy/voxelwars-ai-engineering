=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Waves 2 and 3, fix round 1 (offline, the Game Master's Workflow B2), lens: publish, round 0
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704); not called at all, by instruction (the Game Master is test-playing Wave 1 there)
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2\reports\review-fix1-publish-r0.md
Architecture: r3w2\design.md, r3w2\contract.md (1136 lines; 0, 2.3, 2.6, 2.7, 3.2.7, 3.2.8, 4, 5, 6, 6.1, 8-11.3 read), r3w2\prep-report.md (565 lines, read in full), plan published-i-am-testing-rippling-moon.md ("Execution", "Wave 2", "Wave 3", "Containment", "Verification")
Task: Waves 2+3 fix round 1 through the publish lens: every prefix of the 16-write order against the Wave 1 final with both switches off (rename exception moves only text), gates per state, chain, calls, rollback, replay, regenerate path, Config.Gameplay, sizes, C171 controls fail first
Scope: MEDIUM: read in full critic.md, review-publish-r1.md, integrate-fix1-r0.md, fix1-bedwars/client/contract/tests.md, prep-report.md, testplay-checklist-w23.md, design.md; every byte this round changed (W01-W03 and W15 diffs, Config and BedWars round-1 -> fix-1 diffs, the 896-line LoopHarness round-1 -> fix-1 diff) plus LoopHarness 1-120, 480-780, 1042-1052, 1090-1290, 1380-1629, 1860-2334, MatchHud's requires and scoreboard path, BedWars 78-170, 530-565, 780-800, ShopService purchase, VoxelService handleBreak/Request, Rewards _PlayAgainFired, prep-tail.md ROLLBACK, the lib's chain/preview code; 20 integration points checked; out of scope: exploit and correctness depth (their lenses), Studio runtime
Completeness: every line this round changed was read; LoopHarness lines not shown above are byte-identical to round 1's reviewed file (rebuilt from diffs-r1, sha256 6aa70403..., then diffed); the 9 untouched writes are byte-identical to round 1 (rebuilt from diffs-r1 and cmp)
Play session: none; no Studio call made

FOREMAN FINDINGS: 2 received (1 blocking), both only in the integrator's planted control copies; the 19 applied states S0-S16, FL and FA each print MIRROR GATE PASSED, 0 findings, exit 0 (ROOT\gate\<state>-output.txt)
- F1 src-mirror\ServerScriptService\Server\Services\ExplosionService.luau (CTL-F1 copy) — FALSE POSITIVE: planted by apply\gate.mjs (`local ExplosionService={}`, CTL-F1 copy line 59 only); ROOT\new ExplosionService.luau:59 is `local ExplosionService = {}`, StyLua `--check` exits 0 on it (my run), and the S16, FL and FA copies equal ROOT\new byte for byte. No applied state carries it, so no GATE-CLEAN.
- L1 src-mirror\ServerScriptService\Server\Services\ExplosionService.luau:320 (CTL-L1 copy) — FALSE POSITIVE: the planted `print(undefinedControlGlobal)` exists only in ROOT\gate\CTL-L1; ROOT\new ExplosionService.luau:320 is `return ExplosionService`, Selene reports 0 errors / 0 warnings on all 16 new files (my run). It proves the gate is live. No GATE-CLEAN.

ISSUES: 4 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 4)

#1 [LOW]: The apply plan does not order K00 after Aiden's Wave 1 Alt+P, and from W01 on every publish carries the renames the green Wave 1 board says will not change
Location: ROOT\apply\gen.mjs:474 (APPLY PLAN "1. Claim"; plan.md and prep-report.md:328)   (board: T-Interactive\games\voxelwars\reports\v1\r3w1-release-board\index.html, commit 6f482fa8)
Expected: plan "Containment": "Each wave is its own publish". Before fix round 1 every prefix behaved exactly like the Wave 1 final, so an Alt+P pressed during or after this apply shipped exactly what the Wave 1 board describes.   Actual: Wave 1 is still unpublished (6f482fa8: "ready for Aiden's publish"); its board says "Shop, prices, items, chests, the Locker and saves do not change" and "Studio holds the finished Wave 1 ... byte for byte". From S1 every prefix shows "Bastion Stone" and, from S2, "Glow Apple" (S2 itself splits the pair: the Apple Pouch and Medic cards still say "Golden Apple" until W03). APPLY PLAN 1 lists every S0 precondition but none about the pending Wave 1 publish, and Aiden presses Alt+P on a green board.
Impact: nothing unsafe reaches players (our own words; no id, number or behaviour moves). But a Wave 1 publish pressed after W01 ships text its board does not mention, and the published-version check against the board's 159 / 3731457446 no longer matches what was published.
Fix: integrator — append the sentence below to gen.mjs:474's text, then `node gen.mjs` and `node report.mjs` (plan text only: the calls stay byte-identical).
Current code (apply\gen.mjs:474):
```lua
md.push(`Run \`${LIB1}\` and \`${LIB2}\`, then \`${K00}\`. The claim refuses unless every precondition of S0 holds: game 10773531246 / place 102398406188704, Edit (not running), VoxelTest present with no DevPlayLock, no other lock spot, no AgentHelpers, no ui/99 leftovers, all three preview attributes nil, the place digest ${sv("S0")}, every replaced script reading its live before (bytes, djb2, lines, \`--!strict\` first, its last line), and the ${CREATES.length} new names absent (0 found under a unique parent).`);
```
Replacement code (paste as-is):
```lua
md.push(`Run \`${LIB1}\` and \`${LIB2}\`, then \`${K00}\`. The claim refuses unless every precondition of S0 holds: game 10773531246 / place 102398406188704, Edit (not running), VoxelTest present with no DevPlayLock, no other lock spot, no AgentHelpers, no ui/99 leftovers, all three preview attributes nil, the place digest ${sv("S0")}, every replaced script reading its live before (bytes, djb2, lines, \`--!strict\` first, its last line), and the ${CREATES.length} new names absent (0 found under a unique parent). Run \`${K00}\` only after Aiden's Wave 1 Alt+P is verified (published-versions names the Wave 1 version). If Wave 1 is still unpublished, first add one line to the Wave 1 board's "What changes" naming the renames ("End Stone" is now "Bastion Stone" and "Golden Apple" is now "Glow Apple"; ids, prices and items unchanged): from W01 on every publish carries them (contract rule 0.1), and between W02 and W03 the Apple Pouch and Medic cards still name the old item.`);
```

#2 [LOW]: ROLLBACK's two retune bullets name only Config rows, but since fix round 1 MetaConfig (W03) is pinned too, the contract's own Play again knob is a MetaConfig row, and "past W04" is now "past S0"
Location: ROOT\apply\prep-tail.md:34 and :35 (copied by report.mjs into prep-report.md:496-497)
Expected: contract 11.1 #10: "If Aiden finds 3 s too short ... `Meta.MatchHud.EndMomentSeconds` (MetaConfig, one row)" (new MetaConfig.luau:1448), a likely Wave 2 note. MetaConfig is now write W03 with a pinned orig, and the renames are pinned from W01.   Actual: :34 says "one Config row written by hand at any state from S4 to FA ... gen.mjs cannot regenerate from a place past W04"; :35 says "One Config row written at FL". A MetaConfig retune at FL strands Wave 3 exactly as a Config row does (K17, P1E, SE, CL and the restore refuse; the place digest covers every script), and its regenerate needs MetaConfig's orig refreshed and build_renames.py, which neither bullet says.
Impact: none on players: every call fails closed. A Game Master who reads "Config row" may write the Play again retune between the publishes, then find Wave 3 blocked, and gen's BASE MOVED for MetaConfig unexplained in the run sheet.
Fix: integrator — replace the two sentences below in apply\prep-tail.md, then `node report.mjs` (document only, no digest moves).
Current text (prep-tail.md:34, the second sentence):
```lua
So one Config row written by hand at any state from S4 to FA (a Loop or Explosives value, or one of Wave 1's Gameplay rows such as Knockback) makes all of them refuse, and gen.mjs cannot regenerate from a place past W04 (BASE MOVED).
```
Replacement text:
```lua
So one row written by hand in any script at any state from S0 to FA (a Loop or Explosives value, one of Wave 1's Gameplay rows such as Knockback, or a MetaConfig row such as `Meta.MatchHud.EndMomentSeconds`, contract 11.1 #10's Play again knob) makes all of them refuse, and gen.mjs cannot regenerate from a place past S0 (BASE MOVED: the renames are pinned from W01). A MetaConfig row is in write W03's file since fix round 1: it goes into Studio at S0 like a Gameplay row, then gen refuses BASE MOVED for MetaConfig until `ROOT\orig\ReplicatedStorage\Shared\MetaConfig.luau` is refreshed from that dump and `scratchpad\r3w2-contract-tools\build_renames.py` rebuilds `new`, and the reviewer reads MetaConfig again.
```
Current text (prep-tail.md:35):
```lua
One Config row written at FL (one of Aiden's Wave 2 notes, or a Wave 1 Gameplay row) makes
```
Replacement text:
```lua
One row written at FL in Config or MetaConfig (one of Aiden's Wave 2 notes, such as a Keen Blades Cost or the Play again moment's `Meta.MatchHud.EndMomentSeconds`, or a Wave 1 Gameplay row) makes
```

#3 [LOW]: Two run sheets still name round 1's end state S12 / K12 and the old item name (carried from integrate-fix1-r0 #3, with the exact text)
Location: ROOT\reports\tests.md:98, :99; ROOT\testplay-checklist-w23.md:3 (W2-1), :17 (W3-1), :20 (W3-4)
Expected: this chain's end is S16 161 / 2484654496 and its claim K16-claim-s16.luau; P1L sets the preview only at S16 and P1E at S16 or FL (lib setPreview, L.N = 16); the shop row reads "Glow Apple".   Actual: S12 is now the state after W12 BedWars (161 / 1570624579), not the end; 161/2784292820 is no state of this chain; there is no K12 call.
Impact: none on players: P1L and P1E refuse off S16 / FL, and X1's state name would not match, so following the old text fails closed. A test player at W3-4 looks for a row named "Golden Apple".
Fix: tests owner (tests.md) and Game Master (checklist) — exact-string replacements, documents only, no digest moves:
- tests.md:98: `only at S12; never a bare SetAttribute` -> `only at S16; never a bare SetAttribute`
- tests.md:99: `only at S12 or FL` -> `only at S16 or FL`
- checklist:3: `W01-W12 applied and X1 reads S12 161/2784292820. K12, then P1L` -> `W01-W16 applied and X1 reads S16 161/2484654496. K16-claim-s16.luau, then P1L`
- checklist:17: `at S12 together with LoopPreview, or at FL` -> `at S16 together with LoopPreview, or at FL`
- checklist:20: `the row after Golden Apple` -> `the row after Glow Apple`

#4 [LOW]: Contract 2.7's "other text" table greps scripts only; the hub panels' StarterGui template text (ui/03 replay) still says "Golden apple"
Location: T-Interactive\games\voxelwars\ui\03-classes-upgrades.luau:19 (`"Golden apple"`, the ClassCard_Medic Perk) and :51 (`"Golden apple at start"`, the UpgradeCard_ApplePouch Effect); the instances under StarterGui.HubPanels (not in the mirror)
Expected: contract rule 0.9 / decision 20: no borrowed item name left in player text.   Actual: MetaUI rewrites both labels from the Desc rows at render (mirror MetaUI.luau:844 `setText(card:FindFirstChild("Perk"), row.Desc)`, :889-890 the Effect line), but each renderer returns early while no view has arrived, so the template text shows only if a panel is drawn before the first snapshot.
Impact: cosmetic at most; not in this round's owner table, and switch-independent.
Fix: Game Master — next_planned for ui-designer at the next StarterGui touch: set those two template labels' Text to "Glow Apple" and "Glow Apple at start" and change ui/03-classes-upgrades.luau:19 and :51 to the same words. Not confirmed (Studio not read, by instruction): an Edit read of StarterGui.HubPanels' ClassCard_Medic.Perk.Text and UpgradeCard_ApplePouch.Effect.Text confirms it.

KID SAFETY:
- Paid grants: no purchases in these files; upgrades cost in-match Diamonds and TNT in-match Gold, debited by ShopService.purchase on the server; no MarketplaceService, PurchaseFinished or prompt in ROOT\new (grep)
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService:82 (mirror), untouched; the only "ProcessReceipt" in ROOT\new is a comment in Net.luau:24
- PolicyService: not applicable, no paid random item and no paid trading
- Free text between players: none; no TextBox in ROOT\new; the renames are fixed display strings in our own words
- Client-supplied amount/reward/position/outcome: none; the only new client fire is the existing `Queue_Request("Join", mode)` (Rewards.luau:1233), validated and gap-limited by QueueService; MatchHud's FireServer lines (498, 505) are BASE, outside its changed span 376-454

VERIFIED CORRECT:
- Security: no remote added (Net NAMES unchanged); remote-audit handlers 28 -> 29 at S7 (LoopHarness's Studio-only logger) and callers 55 -> 56 at S14 (Rewards' Join), 0 findings in all 19 states; tierAt now reads Data.TierAt only under Config.IsStudio (BedWars:141; Config.IsStudio = IS_STUDIO, orig Config:12/163)
- Off path, prefix by prefix (both switches off): S1-S3 move only the four Name/Desc lines (diff orig new: Blocks 60, Items 134, MetaConfig 561 and 692; W01-W03 calls carry exactly those lines); no harness or game script reads either name as a literal (case-insensitive grep of the mirror, r3w1\new and ROOT\new: only Duels.luau:27's legacy-hub description, unowned, and LoopHarness evidence text) and no harness pins those three Sources; S4-S14 and S16 are round 1's accepted prefixes with the renames in front (the 9 untouched writes byte-identical to round 1; Config one row, `EndStone = 2.5`, read only by ExplosionService under Explosives; BedWars one line, inside tierAt, called only under tiersOn at 538/558 and 162/786); S15 MatchHud: nextEventOf returns nil at its first test while Loop or Tiers is off, the timer assignment is BASE's `timer or foundTimer`, and the ModeTimer string is BASE's; renderScoreboard runs only inMatch() (new 721), and no mode but Bed Wars' Tiers line starts with "Next: " and holds m:ss (grep; HubStatus's NextClass has no m:ss)
- Order dependencies: W15 after W04 (replay F27 refuses W15 at S3), U02 before U13 (F29), U16 only at S1 (F28); W15 indexes Config.Loop, which exists from S4
- Config vs Config.Gameplay: five pure insertions at orig chars 589, 2788, 40148, 46281, 50893, all outside Gameplay (orig 29430-32937); Gameplay byte-identical orig -> new (3507 chars); Wave 1, Loop and Explosives switch lines each unique, Loop and Explosives false (my Python)
- Digest chain: my own recompute from the committed repo mirror (52f14be6, manifest 2026-11-24T01:30:26Z, the live place as last dumped, 159 rows all matching their files) plus ROOT\new with Wave 1's switch on gives S0 159/3731457446, S1 159/1638358677, S2 159/933003757, S3 159/1807626556, S4 159/2403320140, S5 159/842746103, S6 160/3140561185, S7 161/1042726804, S8 161/1648344123, S9 161/3381703491, S10 161/4058642493, S11 161/1021099592, S12 161/1570624579, S13 161/3466465055, S14 161/547245921, S15 161/3019206324, S16 161/2484654496, FL 161/1416520205, FA 161/779292479: all in ROOT\digest-chain.json and equal to the lib's L.CHAIN / L.COUNTS; every gate copy's files on disk hash to its state (19 of 19)
- Gates per state: S0-S16, FL, FA MIRROR GATE PASSED, totals clean, blocking 0, schema-guard v4 b9bec3aff5c16421, exploit-lint over 159/160/161 files as the chain's counts; CTL-F1 reports F1 (exit 0) and CTL-L1 fails with L1 (exit 2), as planned
- Calls: `gen.mjs --out <my scratch>` on the default base and `gen.mjs --base <repo mirror>` both reproduce all 55 calls byte for byte (only the chain's mirror path and manifest time differ); my own Python applier rebuilds every replace W01-W05, W08-W16 from the live mirror and every undo U01-U09, U12-U16 from new\, each to the exact expected text with matching before/after bytes and djb2; W06's part and W07's four parts reassemble ExplosionService and LoopHarness byte for byte; all 55 calls ASCII; SL writes only line 1295 (Loop's switch) of target k = 4
- Replay: REPLAY OK on the committed calls and on my live-mirror regeneration (A-H; 29 F refusals incl. F26-F29; 23 H refusals)
- Regenerate path: `gate.mjs --base <repo mirror> --chain <its chain> --gate <my scratch>` prints GATES AS EXPECTED: 21 of 21 (2 m 23 s); the repo stayed clean (git status empty; mirror-gate writes last-gate.json into each copy); chainlib REBUILD names build_renames.py and build_matchhud.py, both present
- Rollback: CE FA -> FL, CL FL -> S16, U01-U16 strict reverse to S0 (each rebuilds the base text, my applier), "keep the renames" stops at S3, a gated prefix; review-publish-r1 #1 (prep-report:497, this chain's K17-claim-fl) and #2 (prep-report:298 and :499) are in the plan text
- Sizes and shape: all 16 new files under 200,000 characters (largest MetaHarness 158,458; LoopHarness 81,826), `--!strict` line 1, LF only, no BOM, one final LF, a final `return` in all 15 ModuleScripts; StyLua 2.5.2 `--check` 16/16 clean and Selene 0.29.0 0 errors / 0 warnings (my runs on copies, both controls live); largest call 22,595 B
- C171 controls fail first: Upgrades, Tiers and Tnt run their control through withControl before the real run (LoopHarness:1042-1052, 1368, 1860-1868); PlayAgain's real mark needs the recorded control (2233-2236); each counts only with `pass and controlFailed`, and controlFailed is now `not judge(control) and controlIsBase` (1072, 1381, 1876; PlayAgain 2216-2221). The columns are reachable: ShopService answers "noentry" before range and CanBuy (ShopService:163, :181, then "range" at :184) and buy waits PurchaseGap + slack (681-685), so every CONTROL_BUYS key is NO_ENTRY under `_Break("Upgrades")` (ExtraCatalog then holds no upgrade row, BedWars:173-194); under `_Break("Tiers")` the second line is "Sudden Death in", which none of "Next: Tier II in ", "Next: Tier III in ", "Next: Sudden Death in " prefixes; under `_Break("Prime")` the inert TNT reaches handleBreak's checks with BreakTime 0 (Hardness 0) and CanBreak true (Placed), giving "ok"; Rewards' "press" with no button records pressed = false (Rewards:1833-1836), which tests.md step 4c/4g requires once
- Conventions: owner table respected (16 files in new\, none frozen, orig = BASE for all 14 by sha256 and cmp against the mirror and r3w1\new)
- Not confirmed: every runtime mark (C171, BotHarness C08-C10, C170, TrainingHarness C64/C65) and the test play, including whether the Tnt control's Break answers "ok" on Studio's clock and the phone ModeTimer wrap (fix1-client #1); Script Analysis after W16; the StarterGui template text in #4. Each needs the Game Master's Studio stage.

WAITING ON AIDEN:
- questionnaire: TNT adds player-damaging explosives to Bed Wars; confirm the current maturity-questionnaire violence answer still holds before Config.Explosives.Enabled goes live (SE, step 10d). Carried from review-security-r0 and the critic, not new.

FIX ORDER: #1 and #2 (integrator plan text: gen.mjs:474, prep-tail.md:34-35; then gen.mjs and report.mjs; no digest moves), then #3 (documents), then #4 (next_planned). None blocks the apply.

VERDICT: PASS
