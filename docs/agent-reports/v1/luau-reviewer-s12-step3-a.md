=== REVIEW REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), Slice 12 Loot, build step 4: review of build step 3 half A (shared and server), PREPARED OFFLINE, NOT applied
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704 per the spec's ui/36 assert; not re-listed)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-s12-step3-a.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice12-loot.md (read whole, 830 lines)
Task: half A's 11 prepared sources (Theme, MetaConfig, LootRules, PolicyGate, CrateService, StoreService, IndexService, HubStatusService, WardrobeRules, LootHarness, MetaHarness) against orig\ = HEAD mirror, plus the half A/half B contract from half A's side
Scope: MEDIUM. 7 scripts read in full (LootRules 457, PolicyGate 92, CrateService 241, StoreService 288, IndexService 230, HubStatusService 142, LootHarness 2444: 3894 lines) and their originals; 4 large modules read as full diffs plus context (Theme +11, MetaConfig +189, WardrobeRules 6 hunks, MetaHarness 5 hunks); 16 integration points checked. Out of scope: half B's own logic (second reviewer); I read half B only where it calls LootRules, reads the MetaConfig copy keys, or sends the evidence LootHarness judges.
Completeness: every in-scope new or changed line read to the last line. The regions of Theme, MetaConfig, WardrobeRules and MetaHarness that the diffs do not touch were not re-read. My own replay proves they are byte-identical to the HEAD mirror (every edits\ list applied to orig\ rebuilds new\ byte for byte). new\ = half-a-final\ for all 11 files.
Play session: none (get_studio_state: Edit only; Edit read only)

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (GM overlay s12-step3\calc-b\gate\ab, 155 scripts; text in s12-step3\calc\gate-ab-gm.txt, re-read by me)
- R1 (project-wide): clean, judged correct. Half A adds no handler; Crate_Open, Store_Buy, Index_Claim and Index_MarkSeen keep their existing MetaUI callers (Store_Buy also gains half B's sheet and Wardrobe callers).
- R2 (project-wide): clean, judged correct. No purchase-finished code is touched; the Workshop sells for HubGold or Gems through StatsService.Apply, never Robux.
- R3 (project-wide): clean, judged correct. Store_Buy's `offerId` is an index into COS.Rows and Store.Rotation; currency and price come from `LootRules.WorkshopOffer` or the featured row on the server (StoreService.luau:73-85, 99-112).
- E1-E5 (project-wide): clean, judged correct. No new DataStore call in half A; no loadstring; no permission flag; every handler still starts with `RateLimiter.Guard` (Store_Buy gap 1 s with KitArt).
- C1-C3 (project-wide): clean, judged correct. No product id and no rbxassetid is added by half A.
- S0-S3 (project-wide): clean, judged correct. StatsService is untouched (v3, hash ac396a5502ad4479). The new keys go only into existing open maps (Pity.*, IndexClaimed.*, Owned.Cosmetics, IndexSeen).
- L0-L2 / F1 (project-wide): clean, judged correct. Selene 0.29.0 and StyLua 2.5.2 are clean on the overlay, and on my proposed file below.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: PolicyGate._TestClear sets PaidRandomAllowed to false, but a real "still loading" player has it nil (contract gap #2)
Location: ServerScriptService.Server.Services.PolicyGate:74-80   (new\PolicyGate.luau:74-80; multi_edit list edits\PolicyGate.json edit 3)
Expected: per the spec, `t135Policy { allowed = "pending" }` reproduces the live pending state. Live, PolicyGate writes the attribute only in `publish` after `Load`, so a pending player has attribute nil and view field false (CanBuyRandomItem).   Actual: `_TestClear` calls `publish`, which writes `policy ~= nil and policy.paidRandom`, which is `false`.
Impact: Studio only, and C135 is unaffected, because mark 6 judges only the server, which reads the cache (IsKnown false, CanBuyRandomItem false, so "policy" and "rotation" are right). On the client, Studio "pending" looks like a known restriction:
- MetaUI `workshopMode()` (attribute == false, new\MetaUI.luau:272-273) shows the Workshop sheet with Buy buttons.
- Wardrobe sets `PolicyKnown = attribute ~= nil` to true (new\Wardrobe.luau:917) and offers the Workshop line.
Live never shows either while loading. A walkthrough step, a manual look or a later probe would test a state that live never reaches, and could log a false bug. The spec's statement ("the attribute reads false, the same as the live pending state") is wrong about live.
Fix: luau-scripter: in `_TestClear`, clear the attribute and re-send the view instead of calling `publish`. Accept by byte comparison:
- the proposed file C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\review-s12a\proposed\PolicyGate.luau: 3213 bytes, djb2 2879037427, 94 lines (newlines + 1), LF, `--!strict` line 1, StyLua --check exit 0, Selene 0 errors / 0 warnings;
- its edit list C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\review-s12a\proposed\PolicyGate.edits.json: the same 3 edits with edit 3's new_string changed; replayed on orig\PolicyGate.luau it rebuilds the proposed file byte for byte.
Current code:
```lua
-- Studio only (LootHarness C135): forget the answer, as while it loads (IsKnown and CanBuyRandomItem false), and
-- publish, so the attribute reads false. Load(player) brings the real answer back.
function PolicyGate._TestClear(player: Player)
	assert(Config.IsStudio, "PolicyGate test hook runs in Studio only")
	cache[player] = nil
	publish(player)
end
```
Replacement code (complete function, paste as-is):
```lua
-- Studio only (LootHarness C135): forget the answer, exactly as while it loads: IsKnown and CanBuyRandomItem false,
-- the attribute nil (it is first set by Load) and the view field false. Load(player) brings the real answer back.
function PolicyGate._TestClear(player: Player)
	assert(Config.IsStudio, "PolicyGate test hook runs in Studio only")
	cache[player] = nil
	player:SetAttribute("PaidRandomAllowed", nil)
	StatsService.Touch(player, "policy")
end
```
`StatsService.Touch` runs `changed()` synchronously (StatsService.luau:779-788), so HubStatusService refreshes the badge and goal at once, as `publish` did, and mark 6's reads stay valid. Every reader treats nil the way live does: HubShowpieces, WorldProbe ("anything but true is no"), MetaUI (`== false` is a known no), and Wardrobe (PolicyKnown false). The digest chain changes from step 4 onward, so the Game Master re-runs calc\assemble.mjs.

CONTRACT GAPS AND SCRIPTER ISSUES, judged:
- Gap #2 (_TestClear attribute): FIX → issue #1.
- Gap #4 (WardrobeRules Workshop needs `PolicyKnown == true and PaidRandomAllowed ~= true`): OK. The extra test can never be reached by an allowed player: `LootRules.Blocked(crate, true)` is false for every chest, so `blocked` stays nil and the Workshop branch never runs. It also fails closed if the state is contradictory. A loading player (PolicyKnown false) gets ChestBlocked, as specified.
- Gap #7 (seasonal rows default PolicyBlocked to the Wood row's): OK. Decision 4 says "Seasonal chests are blocked by the same rule", so one switch line governs every chest that is not paid random, and an explicit row value wins. Note for S1: a seasonal chest priced in Gems must set `PaidRandom = true`, and `LootRules.Blocked` then closes it whatever the Wood line says.
- Gap #9 (Workshop.Placeholder stays true): OK. Nothing reads `.Placeholder`: 0 readers in the HEAD mirror and in all 20 new\ files. Like Crates.Placeholder and Index.Placeholder, which also stay true over Aiden-approved values, it tracks R2-PRICING-PASS.
- Gap #10 (check C135 once per t135Begin session): OK. A second check cannot pass falsely: mark 5 (Season<n+1> tier 1 already claimed, so "tier") and mark 8 (KillFx tier 1 already claimed, so "tier") fail loudly and LootMarks drops. It is documented in the header, and the walkthrough runs it once.
- Scripter ISSUE #2 (C27 rerun needs the policy allowed with KitArt on): OK, no code change. C29 does not set the policy in its check: its walkthrough does (`metaPolicy`). C27 judges the rolls since the baseline, so an override inside the check would come after the opens. Walkthrough change for the Game Master:
  1. `metaPolicy { paidRandom = true }` before C27's five Wood opens;
  2. after C27, `t135Policy {}` (PolicyGate.Load) to bring the real answer back.
- Gaps #1, #3, #5, #6, #8, #11: OK.
  - #1: Fixture.Order is used only by Validate.
  - #3: the evidence shape matches LootProbe's `{ id, ok, control = { failed }, real }`; `ok` already includes the control (new\LootProbe.luau:483, 627, 1003), and MetaHarness clientEvidence checks `decoded.id == id`.
  - #5: the new result fields are as specified.
  - #6: every test hook asserts `Config.IsStudio`.
  - #8: the nil-typed slots type-check: Wardrobe.Copy and Gaps are `{ [string]: string|number }` indexers, and CrateRow, IndexPage and WorkshopConfig gained their fields.
  - #11: the fixture ids and Pity.Season are removed at t135End, because `restoreSnapshot` replaces the whole profile (MetaHarness.luau:363-398) and `keptFaults` then compares the wallet, Owned, Equipped, Pity.* and IndexClaimed.*.
- Scripter ISSUE #1 (new\ overwritten by half B): resolved. All 11 new\ files equal half-a-final\, and every edits\ list (plus the three whole alternates) replays onto orig\ into new\ byte for byte, LF, `--!strict` (my replay, review-s12a\calc\replay.js).
- Scripter ISSUE #3 ("46" in the spec): confirmed. The HEAD MetaConfig has 57 non-look live rows, 36 of them pooled. This is a spec text slip (architect), and nothing in the code depends on it.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:82, untouched. Half A adds no paid grant; the Workshop spends HubGold or Gems through StatsService.Apply.
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService:82; no new\ file assigns it (MetaUI mentions it only in comments).
- PolicyService: CrateService closes the Gem Chest (PaidRandom) and, with KitArt on, the Wood Chest (PolicyBlocked) through `LootRules.Blocked(crate, PolicyGate.CanBuyRandomItem(player))` (CrateService.luau:145-149). It fails closed: an error is cached as not allowed, and a pending player has a nil cache, so the answer is false. The Workshop opens only on `IsKnown and not CanBuyRandomItem` (StoreService.luau:73-85). Rolls stay on the server from Config odds. The per-item odds UI is half B's (ItemsSheet), computed by the same `LootRules.Table` the server rolls from.
- Free text between players: none. Half A adds no TextBox, and ui/36 asserts that it builds none (half B).
- Client-supplied amount/reward/position/outcome: none. Crate_Open takes a crate id, Store_Buy an offer id, Index_Claim a page id and a tier 1..2; rarity, item, pity, price and currency are all server-derived.

VERIFIED CORRECT:
- Security:
  - Crate_Open (CrateService.luau:196-204, 127-194): Guard, then IsId ≤ CrateIdMaxLength, then row, Enabled and profile, then `IsOpen` ("closed", before any charge), then `Blocked` ("policy"), then funds, then the server roll (`RollRarity` with `LootRules.PityOf`, `PickItem` from `LootRules.Pool`). An empty pool warns and charges nothing. A big roll is announced only when `result == StatsService.Result`.
  - Store_Buy (StoreService.luau:155-163, 123-153): Guard, then IsId, then profile, then the featured path first and unchanged. Otherwise the Workshop path: Meta.Workshop, IsKnown, not allowed, the row exists and the offer is non-nil. Then the refusals "owned" and "funds" (with short and currency), then one Apply of { Add −Price, Own }, then Bought { offerId, workshop, currency, spend }. Everything else answers "rotation". Apply does not yield (StatsService.luau:1014-1039), so the owned check and the charge cannot interleave, and there is no double charge.
  - Index_Claim and Index_MarkSeen (IndexService.luau:152-186): Guard, then IsId, then the tier is an integer 1..2 and not NaN, then the page exists, then `IndexListed` ("tier"; MarkSeen silent), then NextTier and the threshold. An empty page can no longer pay.
  - Every `_Test*` and `_SetBreak` hook asserts `Config.IsStudio`. The breaks tables are bounded allowlists.
- Money and fairness (the brief's item 1):
  - Blocked = `(PaidRandom or PolicyBlocked) and allowed ~= true`, IsOpen = `Enabled ~= false and season matches`, and PityKey and PityOf are as specified; Pity.<key> is floored and clamped.
  - My independent Python model of MetaConfig (review-s12a\calc\model.py, spec.py, frozen.py) with KitArt on gives:
    - Wood 43 (12 / 13 / 13 / 5) and Gem 53 (5 / 13 / 13 / 13 / 9), every id and rarity equal to the spec's two tables;
    - per-item odds equal to the spec at 4 decimals;
    - 73 Workshop offers (43 Gold, 30 Gems) by the price rule, none unpriced;
    - Index Classes 8, Head 15, NameColor 5, Title 6, Frame 4, KillMessage 5, DropTrail 10, Cape 12, KillFx 6, Aura 5, WinFx 5, All 81.
  - `Validate()` = {} and `Unsourced()` = {} by hand: every non-Free unpooled row is owned by a pack (Starter, the 8 ClassKit packs, Bundle_Champion) or is the All reward (Title_Completionist).
- Live parity (item 2):
  - The HEAD MetaConfig with KitArt off and the new MetaConfig with KitArt off parse to the same 57 rows. Pools are Wood 21 (7 / 6 / 6 / 2) and Gem 25 (2 / 6 / 6 / 7 / 4).
  - The old and new Index rules give the same lists on all 9 pages (All 44): every ProductOnly row is InIndex false, so excluding ProductOnly rows from All changes nothing live.
  - PerItem is `odds / #pool * (100 / 100)`, which is bit-identical because both chests sum to exactly 100. UnseenCount over the listed pages equals the old count over All.
  - The HubStatusService badge and goal, the WardrobeRules lockedCase and the CrateService policy and pity lines reduce to today's expressions when PolicyBlocked and Season are absent.
  - Theme lines 1-40 are byte-identical, and FxReveal sits inside `Cutscene.Effects` (Theme.luau:1802 → 1961).
  - Prefixes:
    - steps 1-2: data only, or gated off;
    - step 3: LootRules has no side effects at require;
    - steps 5-9 need step 3 (HARD EDGE 1 confirmed: `Shared:WaitForChild("LootRules")` without a timeout, required at Main's top through CrateService);
    - step 6 needs step 4 only when Meta.Workshop exists;
    - steps 19-20 are Studio-only (Main loads harnesses only under `Config.IsStudio`, Main.server.luau:222-243).
  - There is no require cycle: LootRules needs Config and Progression, which need MetaConfig and Theme.
- Data (item 5): no new saved field and no DataStore call.
  - Schema v3 holds.
  - `Pity.*`, `IndexClaimed.*` and `Own` accept the new keys (StatsService FIELDS:66-96); normalize keeps unknown Pity keys and floors only Crates.Order's (StatsService.luau:337-340).
  - LootHarness's Studio writes (fixture ids, Pity.Season, IndexClaimed.T135_* / Season<n>) are wiped by the full snapshot restore.
- Memory and lifecycle: LootRules holds no per-player state. LootHarness connects MetaResult once (`connected` guard) and caps its log at 1000. No new player-keyed table; PolicyGate.Clear is unchanged.
- LootHarness (item 4):
  - All 12 marks compute their control before the real path, and each control is a real break that the real assertion would catch:
    1. 3 planted faults, each named in the problems;
    2. NoNormalize sum 90;
    3. an always-low rng leaves rows never rolled;
    4. IgnorePity: the 5th open is Common;
    5. NoWindow: the closed chest rolls;
    6. IgnorePolicyField: the Wood rolls;
    7. WorkshopForAll: an allowed player buys;
    8. AllowEmpty pays +10, AND LootProbe's moved-row control;
    9. and 10. LootProbe's controls;
    11. an orphan row is listed;
    12. a Trail_Sparks drift differs.
  - The frozen tables, checked by script against the spec and orig\MetaConfig:
    - APPROVED_POOLS 73 equals the P table;
    - APPROVED_ODDS 96 equals the spec's 4-decimal values;
    - APPROVED_WORKSHOP 73 equals the price rule;
    - LIVE_V620_ROWS 36 equals HEAD's pooled rows in List order;
    - V620_CRATES equals HEAD's two crate rows;
    - NO_CHEST 21 equals HEAD's unpooled non-Free rows.
  - The pasted v620 Pool, PerItem and Entries are the HEAD code.
  - t135End resets the breaks, reloads the real policy, restores the snapshot and compares it with t135Begin's copy.
  - Nothing runs outside Studio: Init asserts IsStudio and VoxelTest, it is reached only from MetaHarness.Init under Main's IsStudio gate, and every service hook it calls asserts too.
  - Mark 6's badge and goal reads are valid because Touch → changed → listeners is synchronous.
  - `Matches` and `CrateOpens` are Add-allowed, so noOpensYet's grant lands.
- Cross-system:
  - Half B calls `Blocked`, `IsOpen`, `PityOf(v, crate)` (the view carries Pity, StatsService.luau:728), `Table`, `WorkshopOffer(row, false, serverNow())`, `IndexEntries` and `IndexListed` with the exported shapes.
  - MetaUI reads 9 of the 10 `Crates.Copy` keys, all present (`Closed` is unused). Wardrobe and WardrobeRules read `Wardrobe.Copy.WorkshopLine` and `WorkshopButton`, both present. ChestCutscene reads `Theme.Cutscene.Effects.FxReveal` and `Crates.Rows[id].Model` (nil falls back to Id).
  - LootProbe's `real.counts` is keyed by Index.Order, as mark 8 compares.
  - RateLimiter reads the same `Meta.Remote.Gaps` table that SLICE12 writes Store_Buy = 1 into.
  - BotHarness.Extend returns the handler table that holds `metaGrant`, the FxHarness pattern.
- Conventions: `--!strict` on line 1 of all 11 files, LF only, `task.*` only, no deprecated API or loadstring. Every tunable is a MetaConfig row; the harness numbers are named constants.
- Studio (read-only, Edit): 152 scripts. LootRules and LootHarness are absent. Source bytes and djb2 of all 9 originals equal the apply table's "before" rows, so nothing of Slice 12 is applied and orig\ is Studio.
- Not confirmed:
  - C135 has never run: offline prep, and the Studio session is an Aiden ask. Mark 3 is a fixed-seed statistical test (Random.new(7), 20,000 rolls, ±1.0 pp per rarity, about 2.9 standard deviations on the large tiers). There is roughly a 2% chance that this seed sits outside a tolerance and fails the same way every run. If it does, the evidence names the rarity and the cause is the tolerance, not the code. Proof: the walkthrough's step 11 evidence line for Rolls.
  - Script Analysis (Luau type check) was not run; Selene and StyLua only.
  - Whether Studio's PolicyService answers "allowed" for the test account (C27; see the walkthrough change above).
  - S1 note for the architect (dormant under S0): a seasonal crate appended to Crates.Order makes StatsService normalize write `Pity.<seasonalId> = 0` into every profile (StatsService.luau:338-340). The real counter is Pity.Season, so these are harmless junk keys. The S1 TYPE C should either keep seasonal ids out of normalize's loop or accept them.

WAITING ON AIDEN:
- None

FIX ORDER: #1 is independent. Apply it at step 4 (swap edits\PolicyGate.json for review-s12a\proposed\PolicyGate.edits.json, after the byte check against review-s12a\proposed\PolicyGate.luau). Then re-run calc\assemble.mjs for the digest chain from step 4, then re-run mirror-gate on the overlay. The C27 walkthrough step needs no code.

VERDICT: PASS
