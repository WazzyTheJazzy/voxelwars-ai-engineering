=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), R2-PRICING-PASS build, PREP ONLY (offline), 2026-11-18
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704). I made no Studio call in this run, not even a read. The repo mirror equals Studio: 155 scripts, digest 2611656116.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-r2-pricing-prep.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-pricing-pass.md (4a items 1-4 and the optional C46 guard, 4c, Build Order steps 3-5)
Mode: B targeted fixes (a config change and one test guard, prepared offline; nothing applied)
Task: prepare offline the option A change Aiden approved on 2026-11-18 (P1 A, P2 keep). It covers four things: the R2_PRICING Starter 120 block behind Theme.KitArt, Workshop.Placeholder set to false, the header PRICING line, and the optional C46 guard (e).

WHAT THE CHANGE IS
- MetaConfig (ReplicatedStorage.Shared.MetaConfig):
  - 1a. New block R2_PRICING, exactly as 4a item 1 gives it, with "<date>" filled as 2026-11-18. It sits after the SLICE12_LOOT block's closing `end` and before the top-level `for _, row in COSMETICS do`. I found both by string; the anchor was the block's last line, `wardrobeCopy.WorkshopButton = "Buy %s"`, then `end`, then the loop, and it matched once. Inside `if Theme.KitArt.Enabled then` it sets `starter.Gems = 120` and `starter.Desc = "120 Gems, a cape and a title. One per account."`. The Starter row itself still has `Gems = 100` and its own Desc.
  - 1b. In SLICE12_LOOT, `Meta.Workshop` `Placeholder = true` becomes `false` (P2 keep). The prices are unchanged.
  - 1c. In the header comment, the current wording was exactly as given. I quote both forms:
    - old: "(Workshop, flagged Placeholder until the R2 pricing pass)"
    - new: "(Workshop, confirmed in the R2 pricing pass)"
    - I added the R2 pricing pass line after the Slice 12 Loot paragraph, the last one in the header. It is wrapped to the header's width at 107 columns, the same as the Slice 12 paragraph's lines, so it takes two physical lines. It ends with a period, like the other three paragraphs. The text is otherwise word for word.
    - A plain find for the whole sentence on one line will not match across the wrap. Find `R2 pricing pass (Aiden 2026-11-18): Starter Pack 120 Gems from Release 2` instead.
  - 1d. Nothing else changed. The diff below is the whole change.
    - The Products table is byte-identical: all four Gem packs, the Starter row, the 8 Kits and the Champion row, 6,285 bytes compared.
    - There are 9 switch lines in the old file. All 9 are byte-identical and in order, and the new file adds only R2_PRICING's `if Theme.KitArt.Enabled then`.
    - `local IS_STUDIO = ...` is unchanged.
    - KIT_ART_ENABLED and WARDROBE_ENABLED (`= IS_STUDIO`) are not in MetaConfig. They live in Theme.luau, which this change does not touch.
- MetaHarness (ServerStorage.VoxelTest.MetaHarness, Studio only): C46 guard (e), placed right after part (a)'s ledger `if ... end` and before `-- (b) The refusals, read pure.`.
  - It uses C46's own locals `pack` (= META.Products.Packs.Starter) and `fail`.
  - The spec's one-line `if` is 108 columns, so StyLua wraps it into the multi-line `if ... then` form shown in the diff. I checked that the one-line form trips F1 (see GATE RESULT).
  - If the guard is removed, the file is byte-identical to the original.

UNIFIED DIFF (full; also at C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r2-price1\r2-price1.diff)
```diff
--- a/src-mirror/ReplicatedStorage/Shared/MetaConfig.luau
+++ b/src-mirror/ReplicatedStorage/Shared/MetaConfig.luau
@@ -15,9 +15,11 @@
 	R$199 (developer product 3730470072). Both ship disabled until build step K3b (the Release 2 flip, with
 	Theme.KitArt and Theme.Wardrobe).
 	Slice 12 Loot (Aiden, 2026-11-16, asks 66-71 "Yes"): the pools of the 37 new rows (Wood Chest 43 items,
-	Gem Chest 53), the Workshop prices (Workshop, flagged Placeholder until the R2 pricing pass) and the
+	Gem Chest 53), the Workshop prices (Workshop, confirmed in the R2 pricing pass) and the
 	Kill Effect, Aura and Win Effect Index pages (under Index's flag) are the spec's P table; chest prices,
 	odds, pity and refunds are unchanged. All of it is in the SLICE12_LOOT block, Studio only until K3b.
+	R2 pricing pass (Aiden 2026-11-18): Starter Pack 120 Gems from Release 2; Kits 220, Gem packs, Champion
+	Bundle, chests, odds and Workshop unchanged.
 ]]
 
 local IS_STUDIO = game:GetService("RunService"):IsStudio()
@@ -2384,7 +2386,7 @@
 	-- open chest holding it is closed for him. Gold if any of those chests is a Gold chest, else Gems; by rarity. Rows:
 	-- per-item overrides { [id] = { Currency, Price } } (none). The weekly featured offer keeps its Store price.
 	Meta.Workshop = {
-		Placeholder = true,
+		Placeholder = false,
 		CurrencyOrder = { "HubGold", "Gems" },
 		Prices = {
 			HubGold = { Common = 500, Uncommon = 900, Rare = 1500, Epic = 3000 },
@@ -2398,6 +2400,15 @@
 	wardrobeCopy.WorkshopButton = "Buy %s"
 end
 
+-- R2_PRICING (reports/v1/roblox-architect-pricing-pass.md, option A; Aiden 2026-11-18, P1 "A"): Release 2's Starter Pack
+-- amount, Studio only until K3b (Theme.KitArt), so live keeps 100 Gems until the Release 2 publish. Desc, Gems and
+-- the Creator Hub description of developer product 3727584925 must name the same number.
+if Theme.KitArt.Enabled then
+	local starter = Meta.Products.Packs.Starter
+	starter.Gems = 120
+	starter.Desc = "120 Gems, a cape and a title. One per account."
+end
+
 for _, row in COSMETICS do
 	Meta.Cosmetics.Rows[row.Id] = row
 	table.insert(Meta.Cosmetics.List, row)
--- a/src-mirror/ServerStorage/VoxelTest/MetaHarness.luau
+++ b/src-mirror/ServerStorage/VoxelTest/MetaHarness.luau
@@ -2516,6 +2516,13 @@
 	then
 		fail("ledger amounts")
 	end
+	-- (e) The row says what it gives: its Desc starts with its Gems.
+	if
+		type(pack.Desc) ~= "string"
+		or pack.Desc:find(string.format("%d Gems", pack.Gems), 1, true) ~= 1
+	then
+		fail("desc " .. tostring(pack.Desc))
+	end
 	-- (b) The refusals, read pure.
 	local isLive = META.Products.IsOnSale(pack)
 	local freshCode = if isLive then nil else "disabled"
```

C46 GUARD (e): HOW IT BEHAVES
- **No control in C46.** C46 passes on `#fails == 0` and has no stand-in that must fail first, so there is no control to keep failing first. The guard adds none of its own; it is one more `fail` line inside the same result.
- **Switch-off boot** (Theme.KitArt off, so R2_PRICING does not run): the row has Gems 100 and Desc "100 Gems, a cape and a title. One per account.". `find("100 Gems", 1, true)` returns 1, so the guard passes. C46 there reads "live +100 race +200", as the spec says.
- **KitArt on:** R2_PRICING sets Gems 120 and Desc "120 Gems, a cape and a title. One per account.". The find returns 1 and the guard passes.
- **Drift:** it fails as `desc <the Desc>` inside C46's `failed=[...]`, and C46 fails. "<n> Gems" must be at position 1, with the space and "Gems" after the digits, so neither a longer nor a shorter number can match.
- **Offline emulation** in JS (scratchpad r2-price1\guard-emulation.txt; I could not run Luau here). All 8 cases came out as expected:
  - 100/100 and 120/120 pass;
  - each of these fails: 120 with a "100 Gems" Desc, 100 with a "120 Gems" Desc, 120 with "1200 Gems", 12 with "120 Gems", no Desc ("desc nil"), and a Desc whose amount is not first.
- **Evidence string:** its format is unchanged, so the walkthrough's step 4 expectation "ledger granted/already/granted live +120 race +240 ..." still holds.

KNOCK-ONS FOR OPTION A (4c), confirmed by reading src-mirror
- **C46 (MetaHarness) takes the amount from the row; no constant changes.**
  - Part (a) checks `rec1.Gems ~= pack.Gems` and `rec3.Gems ~= pack.Gems * 2`.
  - Part (c) checks `afterFirst ~= pack.Gems` and `afterRace ~= pack.Gems * 2`.
  - The ops come from `ReceiptService.GrantOps(pack)`, which is `{ Op = "Add", Path = "Gems", Amount = pack.Gems }` plus the Owns ids.
  - The evidence is `live +%d race +%d` of afterFirst and afterRace. So with KitArt on it reads "live +120 race +240", and on a switch-off boot "+100 / +200".
  - The live path agrees: `ReceiptService.Process` reads `Config.Meta.Products.ByProductId[productId]`. That entry is the same table R2_PRICING edits: the ByProductId loop runs after the block and stores the reference. The "Bought" result carries `gems = pack.Gems`, which MetaUI's toast uses.
- **C150 (KitHarness): no change.**
  - It reads GemPrice.
  - START_GEMS 1000 and FUNDS_GEMS 100 are test wallets, not the Starter grant. "short 120" is GemPrice 220 minus FUNDS_GEMS 100.
  - The Starter is read only through `OwnedFlag`: oracleEligible, eligibleBy, noThreshold and two record fixtures.
- **C151 (KitHarness): no change.** It holds the Bundle_Champion row, and its Desc against GetProductInfo. The Products table is byte-identical.
- **C135 APPROVED_POOLS / APPROVED_ODDS / APPROVED_WORKSHOP (LootHarness): no change.**
  - APPROVED_WORKSHOP rows are Id|Currency|Price.
  - Nothing outside MetaConfig reads `Workshop.Placeholder`. The only other Placeholder reads are LootHarness's frozen V620_CRATES chest rows and its season fixtures, and MetaUI's top-level `META.PricingPlaceholder`.
  - LootRules.WorkshopOffer reads only CurrencyOrder, Prices and Rows.
  - The flip is also inert live, because `Meta.Workshop` is nil with KitArt off.
- **C27 / C28 / C29 (MetaHarness): no change.** Their bodies read no Products, Packs, Starter, Workshop or Placeholder.
- **K3 walkthrough expectations (roblox-architect-class-kits-k3.md): no change.** The Starter appears there only as the Champion eligibility flag and as the row above the Champion row. No Starter amount is expected anywhere.
- **Grep for a hard-coded Starter 100 in src-mirror: none.**
  - "100 Gems" appears in two places only:
    - the Starter row's own Desc (MetaConfig, kept);
    - a KitHarness header comment about C150's 100-Gem test wallet.
  - `Gems = 100` (and `== 100`) appears in three places only:
    - the Starter row (kept);
    - the Index Classes page's "all" reward, `[2] = { Gems = 100 }`;
    - C31's stand-in pack `{ Gems = 100 }` and its `now.Gems - before == 100`, a fake row passed to `_TestProcess`, not the Starter.
  - Every other Starter read uses OwnedFlag, Owns, ProductId, Desc or PreviewRobux: ClassKits.ChampionEligible, KitHarness, WardrobeHarness, MetaUI's StarterPackRow, and StoreService's `"Starter"` key.
  - voxelwars\tools has no Starter amount either.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED: (prepared offline in the scratchpad; not applied in Studio)
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 3704 -> 3715 lines; manifest `lines` 3705 -> 3716) — R2_PRICING block (Starter 120 Gems and its Desc behind Theme.KitArt), Workshop.Placeholder false, the header PRICING wording and the new line [surgical, 4 exact-string edits, 3 hunks]
- ServerStorage.VoxelTest.MetaHarness (ModuleScript, 4278 -> 4285 lines; manifest `lines` 4279 -> 4286) — C46 guard (e): the Starter row's Desc must start with "<Gems> Gems" [surgical, 1 insertion]

SUMMARY NUMBERS (scratchpad r2-price1\summary.json)
| Script | Class | Old bytes / djb2 | New bytes / djb2 |
|---|---|---|---|
| ReplicatedStorage.Shared.MetaConfig | ModuleScript | 129475 / 3602917062 | 130106 / 470334731 |
| ServerStorage.VoxelTest.MetaHarness | ModuleScript | 137172 / 3381560006 | 137394 / 3999203366 |
- **Place digest method:** djb2 over the sorted `<dot path>|<className>|<bytes>|<djb2>` rows of all 155 scripts, joined with "\n". The calculator is s12-fix1\tools\digest.mjs, copied to r2-price1\tools\.
  - It reproduces 2611656116 from the unchanged src-mirror/.mirror-manifest.json (at 2026-11-18T17:30:22.681Z, placeVersion 666).
  - It gives the same value again with both original files swapped in. Both old rows equal the mirror files.
- **Expected after the apply:** 1850393607 (155 scripts, 2 rows changed).
  - If the optional guard is not taken (MetaConfig only): 597874767.
- **Size:** both new Sources are under the 200,000-character Source write limit (130,106 and 137,394 bytes, ASCII).
- **Files** (C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r2-price1\):
  - orig\: MetaConfig.luau and MetaHarness.luau as in the mirror, plus mirror-manifest.json;
  - new\: the complete new files, LF, StyLua-formatted with the voxelwars stylua.toml;
  - MetaConfig.diff, MetaHarness.diff, r2-price1.diff;
  - summary.json, checks.txt (24 byte checks, all PASS), guard-emulation.txt, stylua-check.txt, selene.txt, digest-after.txt, gate-copy-output.txt, gate-control-output.txt;
  - tools\ (apply-edits.mjs, checks.mjs, guard-emulation.mjs, digest.mjs).

GATE RESULT (on a copy)
- **The copy:** I copied the voxelwars foreman.json, selene.toml, stylua.toml, content\, releases\ and src-mirror\ to r2-price1\gate-copy\. I put both new files in and set the copy's two manifest rows (bytes, hash, lines) to the new values.
- **Command:** `node T-Interactive/pipeline/foreman.mjs mirror-gate <scratchpad>\r2-price1\gate-copy`, exit 0.
- **Result:** MIRROR GATE PASSED, 155 scripts.
  - remote-audit 0 (handlers 28, callers 55)
  - exploit-lint 0
  - content-lint 0
  - schema-guard 0 (version 3, hash ac396a5502ad4479, equal to the snapshot's previous; S2 quiet, as expected for a config amount)
  - selene 0
  - stylua 0
  - blocking 0
- **Control: the gate reads the copy.** In a second copy, I put back the spec's unwrapped one-line guard. That gate reported `F1 src-mirror\ServerStorage\VoxelTest\MetaHarness.luau, File is not stylua-formatted` (LOW). I then deleted that copy.
- **Repo check:** the gate wrote its last-gate.json inside the copy only. `git status --porcelain` printed nothing before and after both gate runs.
- **StyLua --check** (pipeline/vendor/stylua.exe, voxelwars stylua.toml): exit 0 on both new files and on both originals. The unwrapped-guard copy exits 1, so the check is live.
- **Selene** (voxelwars selene.toml, std roblox): 0 errors, 0 warnings, 0 parse errors on both new files and on both originals. As a control, a file with an undefined global and an unused local gives 1 error and 1 warning (exit 1). There are no CR bytes.

REMOTES:
- None (no remote added, changed or handled)

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: N/A (StatsService untouched; schema v3, hash ac396a5502ad4479; src-mirror/ServerScriptService/Server/Services/StatsService.luau as in foreman.json)

FIXES APPLIED: (prepared offline; NOT applied in Studio)
- #1 [MEDIUM] 4a item 1, ReplicatedStorage.Shared.MetaConfig: R2_PRICING block after SLICE12_LOOT. VERIFIED (offline):
  - `starter.Gems = 120` once and the Desc line once, inside `if Theme.KitArt.Enabled then`, between SLICE12_LOOT's `end` and the top-level loop;
  - no "<date>" left;
  - the Starter row still `Gems = 100` with its Desc;
  - `GemPrice = 220,` 8 times in the old and the new file;
  - the Champion `Gems = 250` and `ProductId = 3730470072` once each.
- #2 [LOW] 4a item 2, the same file: `Meta.Workshop` Placeholder true -> false. VERIFIED (offline): the old text is absent and the new present; both Workshop price lines are unchanged.
- #3 [LOW] 4a item 3, the same file: the header wording and the R2 line. VERIFIED (offline): "flagged Placeholder until the R2 pricing pass" is absent, and "(Workshop, confirmed in the R2 pricing pass)" and the two-line R2 sentence are each present once.
- #4 [LOW] optional C46 guard (e), ServerStorage.VoxelTest.MetaHarness. VERIFIED (offline):
  - the guard sits once, right after part (a) and before (b);
  - removing it gives back the original byte for byte;
  - the emulation's 8 cases came out as expected;
  - StyLua, Selene and the gate are clean.

VERIFICATION: (offline only; nothing was applied in Studio and no Studio call was made, read or write)
- [ ] Every script read back after writing in Studio
  Not applied. The Game Master applies new\ in Edit and checks:
  - MetaConfig: 130106 bytes, djb2 470334731;
  - MetaHarness: 137394 bytes, djb2 3999203366;
  - place digest 1850393607.
  Offline: both new files start with `--!strict`, end with `return Meta` / `return MetaHarness` and a newline, and are LF only.
- [x] Remote cross-reference (R1): no remote touched; remote-audit 0 on the copy
- [x] Purchase-finished handlers UI-only (R2): none touched. ProcessReceipt assignments in place: 1 (ReceiptService.Init, unchanged). ReceiptService untouched.
- [x] Every handler rate-limited and validated (E5, R3): no handler touched
- [x] DataStore writes (E4): none touched; SCHEMA_VERSION = 3 (unchanged)
- [x] No magic numbers outside config: the new values (120 and its Desc) are MetaConfig rows (Config.Meta, this game's Balance). No loadstring (E3), no permission flag false (E2).
- [ ] Instances proved with search_game_tree / inspect_instance
  No instance created; no Studio call in this run.
- [ ] get_console_output
  No Studio call in this run.
- [x] Offline lint and digest, each with a live control:
  - StyLua --check 0 (control 1);
  - Selene 0/0/0 (control 1 error, 1 warning);
  - mirror-gate PASS on a copy (control F1);
  - the digest calculator reproduces 2611656116 before computing 1850393607.
- [x] Byte checks (checks.txt, 24 PASS): switch lines, the Products table, Kit, Champion and Gem pack rows, and the R2_PRICING placement and lines

ISSUES:
- None

WAITING ON AIDEN:
- None (P1-P5 were answered on 2026-11-18; this prep adds no gate. The Studio apply and the walkthrough run under the P5 session, then Aiden saves, as with asks 74 and 75. The Creator Hub description edit stays after the verified Release 2 publish (P4).)

TOTAL: 2 scripts, 8000 lines (MetaConfig 3715, MetaHarness 4285), prepared offline, nothing applied
READY FOR REVIEW
