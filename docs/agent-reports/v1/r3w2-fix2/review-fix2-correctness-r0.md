=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Waves 2 and 3, fix round 2 (offline, the Game Master's Workflow B3), review round 0, lens: correctness
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704); not called at all, not even to read, by instruction (a Studio agent is applying fix round 1's calls there)
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2\reports\review-fix2-correctness-r0.md
Architecture: r3w2\design.md, r3w2\contract.md (1230 lines; 0, 2.3, 2.7, 3.1, 3.2.8, 3.9, 6.1.1 read), r3w2\prep-report.md (STATUS, DELTA ROUTE, ROLLBACK, ISSUES), r3w2\reports\critic-fix1.md, the plan published-i-am-testing-rippling-moon.md (no fix-round-2 text in it)
Task: Fix round 2 through the correctness lens: the shop notice (display names, fallbacks, Training reuse), Fired Clay, MatchHud's phone fit on and off, the point-blank End Stone row and judge counts, and the delta route (claim, writes, undo, final state = the full route's S16)
Scope: MEDIUM - 4 scripts read in full (ShopService 274, Blocks 213, MatchHud 805, LoopHarness 2339: 3,631 lines), plus the delta lib (00-dlib-1 454 and 00-dlib-2 450 lines) and all 16 other delta calls, the switch calls (SL, SE, CL, CE, K16, P1L, P0L, X1), critic-fix1.md, the three review-fix1-*-r0.md, the four fix2 reports, integrate-fix2-r0.md, apply-delta-fix2.md, tests.md :1-140, testplay-checklist-w23.md; 19 integration points checked (listed under VERIFIED CORRECT). Out of scope: exploit depth and text provenance (security lens), prefix publish safety and the S1-S15 chain values (publish lens), visual layout beyond the ModeTimer fit (ui-designer)
Completeness: every in-scope script read to its last line (`return ShopService` 274, `return Blocks` 213, `return MatchHud` 805, `return LoopHarness` 2339; `wc -l` equals the reports). The other 12 write-order files are byte-identical to fix round 1's reviewed `new` (my cmp of ROOT\new against ROOT\new-fix1: only these four differ)
Play session: none; no Studio call of any kind

FOREMAN FINDINGS: 2 received (1 blocking), both only in the integrator's planted control copies; the 26 gated states S0-S16, FL, FA and D0-D4 each print MIRROR GATE PASSED, 0 findings (ROOT\gate\<state>-output.txt, all read)
- F1 src-mirror\ServerScriptService\Server\Services\ExplosionService.luau (CTL-F1 copy) - FALSE POSITIVE: planted by apply\gate.mjs to prove StyLua is live; my diff of ROOT\new against the CTL-F1 copy is exactly line 59 (`local ExplosionService={}`), ROOT\new:59 is `local ExplosionService = {}`, and the S16 copy equals ROOT\new (cmp). Non-blocking and in no applied state, so no GATE-CLEAN.
- L1 src-mirror\ServerScriptService\Server\Services\ExplosionService.luau:320 (CTL-L1 copy) - FALSE POSITIVE: the planted `print(undefinedControlGlobal)` (my diff: one added line after 319); ROOT\new ExplosionService.luau:320 is `return ExplosionService`. It fails only that control copy, as planned, never an applied state, so no GATE-CLEAN.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: Checklist W3-4 expects a hotbar name flash that the live HUD never draws
Location: ROOT\testplay-checklist-w23.md:25 (W3-4) (tests owner); ROOT\contract.md:209 (2.7 "How the new names reach players", contract owner)
Expected: every PASS line can be seen by real input on the live HUD.   Actual: with the live HUD bound, ClientMain calls `Hotbar.Init(not modernUi)` (mirror ClientMain.client.luau:55), so no legacy bar is built, and `flashName` returns at once while `legacyBuilt` is false (mirror Hotbar.luau:135-138). Its label is also parented to the legacy `holder`, which MatchHud hides in a match (Hotbar.luau:91-95, MatchHud:654). MatchHud's own hotbar draws icons and counts only (MatchHud:133-195). So "selecting each flashes its name ('Fired Clay', 'Bastion Stone', 'Glow Apple', 'TNT')" cannot pass in a Bed Wars match. Contract 2.7:209 also lists the hotbar among the places that show the new names. That holds only on the legacy fallback bar.
Impact: none on players. A test player records a false finding against Fired Clay, or a false PASS. The names are still proven on the cards (W2-5), in the notices (W3-4) and on the Training Give buttons (W3-11).
Fix: luau-scripter (tests owner): replace the W3-4 clause below (document only, no digest moves). Contract owner: the 2.7 sentence below, at the next contract touch.
Current code:
```lua
the hotbar gains 16 Fired Clay, 12 Bastion Stone, 1 Glow Apple and 2 TNT, and selecting each flashes its name ('Fired Clay', 'Bastion Stone', 'Glow Apple', 'TNT').
```
Replacement code (complete block, paste as-is):
```lua
the hotbar gains 16 Wool, 4 Glass, 16 Fired Clay, 12 Bastion Stone, 1 Glow Apple and 2 TNT (the live MatchHud hotbar draws icons and counts only, so the names are read on the cards in W2-5, in the notices below and on Training's Give buttons in W3-11).
```
Contract 2.7:209, current:
```lua
so the shop card, hotbar and Training give panel show "Bastion Stone" and (fix round 2) "Fired Clay".
```
Replacement:
```lua
so the shop card, the Training give panel and (fix round 2) the purchase notice show "Bastion Stone" and "Fired Clay"; a hotbar names an item only on the legacy fallback bar (Hotbar flashName, built only when the live HUD fails to bind), since MatchHud's hotbar draws icons and counts only.
```

#2 [LOW]: Two contract sentences overstate what the delta and the phone panel do
Location: ROOT\contract.md:936 (6.1.1) and :451 (3.2.8) (contract owner)
Expected: the contract describes the delta's real precondition and the panel's real size.   Actual:
- :936 says that "any retuned row stay[s] exactly as Studio has them". The delta never writes Config, but it cannot run on a retuned place. K16r1 and every D write run `L.state`, which compares the whole place digest with 161 / 2484654496 (00-dlib-1:352-357). That digest covers Config's bytes, so a hand retune at round 1's S16 makes them refuse with nothing written. The run sheet (apply-delta-fix2.md section 0) and prep-report ISSUES #1 get this right.
- :451 says the phone InfoPanel "sits at its 196 px floor". The panel is 0.59 x the GUI height, clamped to 196..260 px (ui/08-matchhud.luau:63-66). It reaches the floor only below about 332 px of GUI height. The client owner already corrected the code comment ("can shrink to", MatchHud:451).
Impact: none on players. A Game Master who reads :936 might retune between the rounds, expecting the delta to keep the row, and then find every delta claim refused (fail closed).
Fix: contract owner: replace the two sentences (document only, no digest moves).
Current code:
```lua
Wave 1's switch line, the Loop and Explosives switch lines (both `false`) and any retuned row stay exactly as Studio has them, and the switch calls' anchors are unchanged.
```
Replacement code (complete block, paste as-is):
```lua
Wave 1's switch line and the Loop and Explosives switch lines (both `false`) stay exactly as round 1's S16 has them, and the switch calls' anchors are unchanged. A row retuned by hand at round 1's S16 is no state of the delta: K16r1 and every D write check the place digest 161 / 2484654496, which covers Config's bytes, so they refuse and nothing is written (apply-delta-fix2.md section 0; prep-report ISSUES #1).
```
Current code (:451, the sentence):
```lua
The phone InfoPanel sits at its 196 px floor, where "Bed Wars · Sudden Death m:ss" would take two lines at the label's 14 px floor.
```
Replacement code:
```lua
The phone InfoPanel can shrink to its 196 px floor (it is 0.59 x the GUI height, clamped to 196..260 px, ui/08-matchhud.luau:63-66, so the floor holds below about 332 px of GUI height), where "Bed Wars · Sudden Death m:ss" would take two lines at the label's 14 px floor.
```

KID SAFETY:
- Paid grants: no purchases in this round's files. The changed notice fires after ShopService.purchase's in-match-currency debit and grant (ShopService.luau:208-221). No MarketplaceService, prompt or PurchaseFinished is in ROOT\new
- ProcessReceipt count: 1 place-wide at ServerScriptService.Server.Services.ReceiptService (mirror, untouched); 0 in ROOT\new
- PolicyService: not applicable, no paid random item and no paid trading
- Free text between players: none. There is no TextBox in the four files. The notice is built on the server from Config rows and Shared.Items / Blocks names. The phone label shows only Config words the server already sends
- Client-supplied amount/reward/position/outcome: none. The notice's new lookup reads `entry.Item`, a server row's field, never client input (the client sends only an entry id string, ShopService:263-267). MatchHud fires nothing new. LoopHarness is Studio-only

VERIFIED CORRECT:
- Security: unchanged in this lens's files. Shop_Purchase still type-checks `entryId` and purchase() keeps its gap, state, lookup, range, CanBuy and funds order (ShopService:150-207). The new `local item = if itemId then Items[itemId] else nil` (:216) is a plain read after the grant: it cannot yield, and for every row it cannot error.
- Shop notice, every row (my own parser over ROOT\new Blocks, Items and Config): ShopCatalog's 18 rows and the TNT row give clay "Fired Clay", endstone "Bastion Stone", wood "Oak Planks", stonesword "Stone Sword", ironsword "Iron Sword", diamondsword "Diamond Sword", woodpick "Wooden Pickaxe", ironpick "Iron Pickaxe", diamondpick "Diamond Pickaxe", axe "Iron Axe" and gapple "Glow Apple". Wool, Glass, Obsidian, Shears and TNT are unchanged, because their Name defaults to the id (Blocks.def :34, Items.def :42). The three armour rows and the four team upgrades (ExtraCatalog, BedWars:173-193) use their own Name. Every Item resolves in Shared.Items: blocks through Items:49-51, the rest through their def rows. This is exactly contract 2.7's table and fix2-bedwars' list, and every notice equals the card (catalogPayload :56, the same expression).
- Fallbacks: `entry.Name or (item and item.Name) or itemId or entry.Id` always ends on a string, because ShopEntry.Id is required. It differs from the card only for an Item missing from Shared.Items (the card shows the entry id, the notice the item id), and no row reaches that. The comment at :214-215 says so. `Items.BreakTime` shares the table, but no server row names it.
- Training reuse: Training's ShopCatalog is `table.clone(BedWars.ShopCatalog)` plus `upgrade_<id>` rows, each with a Name (mirror Training.luau:65-81). Its GrantPurchase / CanBuy delegate to BedWars for item rows (:511-540), and it has no ExtraCatalog. So the same 11 rows move and the upgrade rows read as before. No harness or probe pins "You purchased" text (grep of the mirror, r3w1\new and ROOT\new). TrainingProbe compares only TRAINING.Copy lines. TrainingHarness's notice reads are Copy.Queued / Copy.Full, and MetaHarness fires its own lines.
- Fired Clay: `diff new-fix1 new` is Blocks:46 only. The id `Clay`, `VW_Clay` (Variant by id, Blocks:197-201), `Explosives.Resistance.Clay`, LoopHarness `CLAY` and every pin are unchanged. No code reads a block's Name except Items:50, which feeds ItemShop's card, the legacy flash and TrainingPanel:168 (it lists every item by id, Clay included). A case-insensitive "hardened" grep over the mirror, ui\, r3w1\new and ROOT\new finds nothing left in code.
- MatchHud, off: `diff orig new` puts the change inside :376-460. With Loop or Tiers off, `nextEventOf` returns nil before it reads anything (:380-383). `eventOnly = timerEvent ~= nil and UIKit.IsPhone()` then short-circuits, so IsPhone is never called. `modeTimerText` is `name .. " · " .. timer` or `name`, which is BASE's :423 string exactly.
- MatchHud, on, fit: IsPhone is `RunService:IsRunning() and camera.ViewportSize.Y <= Theme.Kit.PhoneMaxHeight (500)` (mirror UIKit.luau:182-208). The InfoPanel is RelativeYY 0.59 x 0.4337 of the GUI, clamped 196x144..260x190 (ui/08:63-66), and the ModeTimer is 0.92 x 0.14 of it with TextScaled and text 14-18 px (ui/08:67, ui/00-prelude:51-61). Theme.Phone.MatchHud moves the panel and never resizes it (Theme:2493).
  - Phone worst case is the floor's 180 x 20 px label. "Sudden Death m:ss" is 9.06 em, which fits on one line even at 18 px (163 px).
  - Desktop (viewport over 500 px) has a GUI of at least 442 px after the 58 px top inset. The panel is then at its 260 px cap and the label is 239 px wide. "Bed Wars · Sudden Death m:ss" (14.42 em) would wrap only below 202 px, which needs a GUI under about 372 px.
  - The forced-phone Studio override (_SetPhone) only shortens the text.
  - After sudden death the line is "Game Ends in", so the text is BASE's on every device. The only other ModeTimer reader is TrainingProbe:1095, and Training never has a Next line.
- End Stone point-blank row and counts: RESISTING_BREAKS gains `{ END_STONE, (0, 1, 0) }` (LoopHarness:236-240). cellOf maps the layout Y straight to the grid Y (:667-675), so this is the cell above the TNT. Its six faces hold Wool (2,1,-1), Glass (2,1,1), the bed half (3,1,0), the placer's cell (1,1,0) and the Grass (2,0,0), so the top is the only free one.
  - Blast (ExplosionService:87-133): Power 4 x (1 - 1/3) = 2.67 > Resistance 2.5 (Config:1405). The line has distance 1 at RayStepBlocks 0.25, so its samples round only to the end cells and nothing shields it.
  - Nothing else moves. The blast decides every target before removing any (:174-193). A non-immune End Stone shields nothing. decideHits takes no line of sight. VoxelService has no block gravity (grep).
  - The fixture is set after the placement and the Break (:1526-1558), on an empty cell (setBlock returns nil when taken, and `r.fixture` then fails closed). Clean-up removes it (:1708-1712).
  - Counts: `blast.broken == 1 + #WOOL_OFFSETS + #RESISTING_BREAKS` = 6 (the TNT, 2 Wool, Wood 2.11 > 1.5, Clay 1.02 > 1, the top End Stone). The shielded Wool, Glass, the End Stone 2 out (1.33), the bed (excluded) and map blocks (not Placed) stay. `resistingGone`, `fixture` and `endStoneStays` pick the row up unchanged, and BLAST_HITS 3 still counts characters.
  - The control (inert TNT broken at once, then the fixture, no blast) still fails the judge, and its controlIsBase reads only placed / primed / break / blasts (:1875-1878). The two changed format strings keep their placeholders (:1795, :1883).
- Delta route: I applied every D and DU call's hunks independently, porting L.build (line starts, old block bytes / djb2 / line count / line end, `@U..x..@` expansion, new-text hash).
  - D01-D04 turn ROOT\new-fix1's Blocks, LoopHarness, ShopService and MatchHud into ROOT\new byte for byte, and DU01-DU04 turn them back. Each spec's before / after / pre / post equals the lib's TARGETS and CHAIN.
  - The sha256 values equal contract 6.1.1's columns: 6f7356b3 -> 45994343, f28e44d8 -> b1697c6c, 62b4b32f -> a6a80b6b, 0e4b4bad -> 127b1242.
  - My own port of L.digest over the gate copies gives gate-fix1\S16 161/2484654496 = D0, D1 161/2512219047, D2 161/3340400254, D3 161/2649585408, and D4 = S16 161/3962710253 (also FL 161/264836218, FA 161/2257348236, S0 159/3731457446). Each manifest row hash matches its file.
  - `diff -r`: D0 equals gate-fix1\S16, D4 equals gate\S16 (manifest included), each Dk differs from D(k-1) in exactly its one target, and gate-fix1\S16 vs gate\S16 differs in exactly those four files. So Config is never written, and the other 157 scripts are equal.
  - The delta lib differs from this round's lib-2 only in its header, VERSION, TARGETS, COUNTS / CHAIN, an empty L.ON and the NAMES / stateName lines (my diff of 00-lib-1/2 against 00-dlib-1/2).
  - K16r1 = claim(0): no lock, previews nil, AgentHelpers absent, the digest, and every target at round 1's text. KD1-KD3 = claim(1..3), K16f2 = claim(4). Undo routes k -> k - 1.
  - All 18 calls are ASCII, LF, with one final LF.
- Full route reaches the same S16: my applier rebuilds every W01-W16 replace from gate\S0 into gate\S16, the W06 and W07 parts reassemble ExplosionService and LoopHarness (= ROOT\new), U01-U16 rebuild S0, and U10 / U11's destroy specs match the S16 files. gate\S0 equals the repo mirror (only the manifest differs), and gate\S16 equals S0 plus ROOT\new, with Config differing only at :791 (Wave 1's switch on). SL / CL / SE / CE turn the S16 / FL / FA Configs into each other exactly (one switch line each).
- Cross-system (19 integration points): Items defs and BreakTime; Config ShopCatalog and Explosives.Shop; BedWars.ExtraCatalog; Training's catalogue, CanBuy and GrantPurchase; ExplosionService breaks / shielded / blast / fuseEnd / Prime; Config.Explosives rows; VoxelService (no gravity, SetBlock); LoopHarness cellOf / standOf / setBlock / clean-up / control; UIKit.IsPhone and isPhone; ui/08 InfoPanel and ModeTimer; ui/00 P.label; Theme.Phone.MatchHud; Hotbar flashName and ClientMain Hotbar.Init; TrainingPanel give list; TrainingProbe's ModeTimer reader; the harness notice readers; the delta lib against lib-2; the full-route W / U calls; the switch calls.
- Conventions: all four files have `--!strict` on line 1, a final `return`, 0 CR, no BOM, one final LF and are under 200,000 characters (largest LoopHarness 82,358). StyLua 2.5.2 `--check` with the voxelwars config exits 0 on all four (stdin, my run), and its unformatted control exits 1. No new number: the End Stone offset is a layout constant in the UPPER_SNAKE fixture table. Config.Gameplay is untouched (Config is byte-identical to round 1's).
- Not confirmed (static read only):
  - The notices on screen ("You purchased Fired Clay." and the rest), checklist W3-4.
  - The phone ModeTimer on screen. The fit is a FredokaOne advance-width estimate (fix2-client), checked in W2-3, W2-9 and W2-10 on a viewport 500 px tall or less.
  - C171 Tnt with the top End Stone in Studio (broken 6), which needs a new session at this round's S16 (tests.md :100).
  - The delta calls on Studio's real round-1 S16. The replay ports and my applier stand in, and every claim refuses off 161 / 2484654496.
  - Strict analysis of the if-expression (Studio Script Analysis after the last write).
  - Selene I did not re-run (it may write a std file into its working folder, and this run writes only this report). I took the owners' and the integrator's 0 errors / 0 warnings with live controls (fix2-*.md VERIFICATION, apply\out\lint-output.txt, delta-fix2\lint-output.txt).

WAITING ON AIDEN:
- questionnaire: TNT adds player-damaging explosives to Bed Wars; confirm the current maturity-questionnaire violence answer still holds before Config.Explosives.Enabled goes live (SE, step 10d). Carried (state.json id 102); nothing new from this lens

FIX ORDER: n/a (two independent document LOWs; neither moves a digest or blocks either apply route)

VERDICT: PASS
