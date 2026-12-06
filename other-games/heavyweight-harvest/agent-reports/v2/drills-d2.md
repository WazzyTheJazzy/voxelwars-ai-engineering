# Giant Pumpkin drills for v2 Drop 2: results (Game Master)

Studio 03036d08 (Giant Pumpkin Weigh-Off, placeId 94361761899405). Procedure: `drills/drills.md` (D1-D6),
`drills/drills-v2.md` (D7-D9) and architecture-v2-drop2 E (D10, D11). The test account is the creator
(Partydude896), so it owns all three passes and weights drift up slightly at 2x.

## D7 sanity after the StageService split (2026-10-12, build step 2, before review)

The build is the split at mirror 4868657 (33 scripts). The session ran in Memory mode with no Dev attributes on the
Edit ServerStorage; the play copy shows only PlayerDataMode. Each case was seeded with DevHooks Rejoin, the
character was stood at slot 1, and the client fired the real Garden_Harvest.

| Case | Seed | Ui_Notify rows (client) | Coins / Heaviest | Analytics | vs Drop 1 D7 |
|---|---|---|---|---|---|
| a | record 90, Patch 600 s (127 lbs) | 18 WeighSlot, 19 RibbonEarned(1, 100, 100), 20 PersonalBest 127, 22 IndexNew(1), 4 Harvest(1, 127, 127) | 227 / 127 | Sale_patch 127, Ribbon_green 100 (ending 227) | same |
| b | record 300, Patch 2,540 s (260 lbs) | 18, 4 Harvest(1, 260, 260) | 260 / 300 | Sale_patch 260 | same |
| c | record 2,500, Atlantic 40,042 s (3,100 lbs) | 18, 19 RibbonEarned(6, 3000, 3000), 20 PersonalBest 3100, 21 FairRecord(1, 3100), 22 IndexNew(7, mutation 2), 4 Harvest(7, 3100, 558000, 2), 13 ShoutRecord to all | 561,000 / 3,100 | Sale_atlantic 558,000, Ribbon_gold 3,000 (ending 561,000) | same rows; this harvest rolled the Golden look (random, ×3 sale) |
| d | record 3,100, Patch 600 s (129 lbs) | 18, 4 Harvest(1, 129, 129) | 129 / 3,100 | Sale_patch 129 | same |

Display after case a: "Partydude896 | Patch Pumpkin | 127 lbs". After case c, the Records Board shows one row per
player, as v1 does: "1. Partydude896: 3,100 lbs Golden Atlantic Giant". Server log: only the designed "PlayerData:
mode Memory" notice. Play was stopped and Studio is back in Edit. The scripter's own run (reports/v2/44) covered a
landing on the platform, the 30 s idle display and a ShoutRecord.

**Verdict: PASS.** The split keeps v99's weigh-in, ribbons, records, shouts and analytics.

## D10: the migration, on the real v1 entry (2026-10-13 ~01:15 UTC, after build step 3a)

- **Build:** the contest server at mirror c48f9f4 (35 scripts), schema v2 with `MIGRATIONS[1]`.
- **Store:** `GiantPumpkinPlayer_v1_Studio_d10`, key `u_45671162`. Never the live store; PlayerData refuses it in Studio.
- **Entry:** the real v1 profile the v1 code wrote on 2026-10-12, with all 16 fields non-default (`drills/fixtures/d10-v1-profile.json`).
- **Read in Edit just before Play** (GetAsync, UseCache false): exactly the fixture, SCHEMA_VERSION 1, no `contest`. Nobody had touched it.
- **Comparison:** field by field with `scratchpad/d2-build/d10-compare.mjs`. It passes a correct v2 and flags a changed coins value or a missing receipts table.

| Step | Result |
|---|---|
| Session A, the join (Edit: DevDataMode "Store", DevStoreTag "d10") | Session: outcome **Loaded**, writable true, contest all 0. Attributes: Coins 7613, Heaviest 777, PumpkinsSold 13, TutorialStep 6, SlotsUnlocked 3, GrowTokens 2, Seeds patch 4 / lumina 1 / jarrahdale 2 / atlantic 2, ContestEntered 0, HeaviestCrop patch, HeaviestMutation frosted. |
| PeekStore right after the join | SCHEMA_VERSION **2**, `contest` {0,0,0,0,0}, this session's `_lock`. **Every v1 field is identical** to the fixture, lastSeen and slot growth included: the migrated profile is written in the load's own UpdateAsync. Compare: **PASS**. |
| SaveNow | "saved". PeekStore: v2, contest zeros, coins 7613, the receipt ledger kept; the join's settle raises lastSeen and s2's growthSec (448 to 18,248 at the pass's 2x). Compare: **PASS**. |
| Between sessions (Edit GetAsync) | SCHEMA_VERSION 2, no lock (released cleanly), contest zeros, coins 7613. |
| Session B (Stop, Play, same tag) | Outcome Loaded, writable true. The same attributes; PeekStore v2, coins 7613, the receipt ledger kept. No change. |
| **Newer** (what v99 does with a v2 profile): Rejoin raw with the stored profile at SCHEMA_VERSION 3 and coins 1111 as a marker | DataState **Unsaved**; Session outcome **Newer**, writable **false**; SaveNow **refused**; PeekStore still SCHEMA_VERSION 3 and coins 1111 (never written, no lock taken). The client got row 1 (NotSaved). |
| Gate | mirror-gate PASS: schema-guard v1 to v2 (hash f8bac6048cbe344a), S2 and S3 clean. |
| Cleanup | Dev* attributes removed. A scan of the whole DataModel finds none. Studio is in Edit. The d10 store now holds the drill's SCHEMA_VERSION 3 marker profile (Studio-only store). |

**Verdict: PASS.**
- A real Drop 1 profile loads on Drop 2 as version 2 with nothing lost.
- A newer profile is never overwritten.
- For the release review, this confirms B7's rollback note in practice: once a profile has loaded on Drop 2, a v99 server shows it read-only.

## D1-D9 and D11 on the finished build (2026-10-13 ~06:15-07:20 UTC, mirror 0e9a443, 40 scripts)

Three play sessions, all on the creator account (it owns all three passes, so growth runs at 2x).
- **S1 and S2:** Studio Store mode under the tag `d2a` (`GiantPumpkinPlayer_v1_Studio_d2a`, never the live store).
- **S3:** Memory mode, with a new profile and `DevContestRoundSeconds` 90.
- **Afterwards:** a scan of the whole DataModel finds no Dev* attribute, and there is no AgentHelpers.

| Drill | Result | Evidence |
|---|---|---|
| D1 persistence, v2 with the contest block | PASS | **S1** seeded coins 1,234, seeds patch 3 / lumina 1, slotsBought 1, tutorialStep 6, heaviest 777, harvests 5, contest {firsts 2, seconds 1, thirds 3, entered 9, lastRound 1791800000}. SaveNow returned "saved"; PeekStore showed v2 with the contest block and the 3 receipts. **S2** (Stop, then Play) loaded every value back, contest included: outcome Loaded, writable. |
| D2 offline growth | PASS | s1, a 10 h absence: 1,240 lbs and ripe, which is the 8 h cap at 2x. s2, with plantedAt in the future: 20 lbs after about 6 s online, not ripe (no offline credit). |
| D3 daily calendar | PASS | Claims came from the client, with the server moving DevDayOffset in step on a shared server clock. Results by day: <br>• Day 0, tile 1: +150. The same day again: nothing. <br>• Day 1, tile 2: +2 Lumina seeds. Day 1 again: nothing. <br>• Day 3, after a skipped day: tile 3, +2,500. The calendar pauses and never resets. <br>• Day 4: tile 4, +2 Jarrahdale seeds. Day 5: +10,000. Days 6 and 7: tiles 6 and 7. <br>• Day 8: tile 1 again, +150 (it loops). |
| D4 receipts | PASS | CoinsS: PurchaseGranted, +3,000. A second send: "already in ledger", coins unchanged. InstantGrow: GrowTokens 0 to 1. A receipt sent while the old session was releasing returned NotProcessedYet, the designed refusal (Roblox retries). FailNext 2 + Rejoin, with the receipt sent while DataState read Loading: it waited 3.59 s (Drop 1: 3.60 s), was granted once (+3,000), and its duplicate stayed in the ledger. S2: "drill-d2-d4-1" is still "already in ledger". |
| D5 passes | PASS | PassGrant ExtraSlot "granted" (slot 5 Unlocked); Growth2x "granted". Pass_BrassCan is true at join (owned). |
| D6 restock determinism | PASS | Windows 5972903-05 gave "patch=6 sugarpie=3 / patch=6 sugarpie=3 cinderella=1 / patch=6 sugarpie=5" in both S1 and S2: identical. |
| D7 ribbons (onHarvest now has the contest hook) | PASS | **(a)** record 90, Patch 126 lbs: RibbonEarned(1, 100, +100), PersonalBest, IndexNew, then ContestEntry(3, 126), then Harvest(1, 126, 378). It rolled Golden, so ×3; coins 478 = sale + 100. LastPlaceTag 3 and LastHop 3: it beat Fern's 120 for 3rd. **(c)** record 2,500, Atlantic 3,100 lbs: one RibbonEarned (ordinal 6, +3,000) with no catch-up rungs, then PersonalBest, FairRecord, IndexNew, ContestEntry(1, 3100), Harvest(186,000), then ShoutRecord to all. Coins 189,000, the same amounts as Drop 1. ContestEntry sits between IndexNew/RowComplete and Harvest (B4). |
| D8 analytics | PASS | A new Memory profile played the onboarding through the real remotes. <br>• Onboarding steps 1-6 logged once each, in order (Spawn, FirstPlant, FirstWater, FirstHarvest, FirstSeedBought, Replant); TutorialStep 6. <br>• Sale_patch: Source, Gameplay, 74. <br>• Seed_patch: Sink, Shop, 20, ending 54. <br>• Gift_Day1: TimedReward, 150, ending 204. <br>• CoinsS: IAP, 3,000, ending 3,204, which equals Coins. |
| D9 signs and welcome back | PASS | **Before any harvest:** only Slot 2's sign shows on the own patch (slot 5 is open by the pass). The free Patch2 has FreeDecor, no price signs, and its OwnerSign reads "Waiting for a grower / the next player to join gets it" (#19). **After 1 weigh-in:** the same signs. The gate rail is enabled with the ladder Ribbon item; First/Second/Third are hidden at count 0. **Welcome back** (1 h away): row 24 for slot 1 (+330 lbs), Proxy_S1 AwayGainLbs 330, and the host's LastLineKey is HostWelcomeBack. |
| D10 migration | PASS | See the D10 section above: the real v1 entry migrated to v2 with every field kept, and a Newer profile stays read-only. |
| D11 contest round | PASS | **Server half:** reports/v2/47, cases a-i; re-run of c, d, h plus the boundary harvest in fix round 1 (reports/v2/51). **Client half:** reports/v2/54. **The Game Master saw S3's first weigh-off end to end.** <br>• The first weigh-in (74 lbs) entered quietly at rank 4: row 25 = 4,74; LastPlaceTag 0; LastHop 0; marker hidden. <br>• Lantern 5 lit at T−9 s (0.9 of 90 s). <br>• At T: rows 26, 27 and 28 (0, 10, 74, 1); Coins +10; ContestEntered 1. <br>• At +2.41 s: CardKind "First", "Your first weigh-off!" / "Thanks for entering · +10 coins". <br>• At +6.0 s the lanterns went dark; at +7.0 s lantern 1 lit; then the marker was revealed. |

**Verdict: D1-D11 PASS.**
