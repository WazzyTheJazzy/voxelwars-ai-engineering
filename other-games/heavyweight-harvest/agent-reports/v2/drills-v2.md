# Giant Pumpkin drills D1-D9 for v2 Drop 1: results (Game Master, 2026-10-12)

Studio 03036d08 (Giant Pumpkin Weigh-Off, placeId 94361761899405), the Drop 1 build after re-review 3 (32 scripts =
src-mirror at 99e3dc8). Procedure: `drills/drills.md` (D1-D6) and `drills/drills-v2.md` (sessions, D7-D9). The test
account is the creator (Partydude896), so it owns all three passes. S1 and S2 ran in Studio Store mode under the
tag `v2a` (store `GiantPumpkinPlayer_v1_Studio_v2a`, never the live store); S3 in Memory mode with a new profile.
All Dev attributes were removed afterwards (ServerStorage: 0 attributes, children = Templates).

**Verdict: 9/9 PASS** (one D9 branch, the not-owned pass sign, cannot run with this account; checked by reading).

| Drill | Result | Evidence |
|---|---|---|
| D1 persistence (real Studio store, across a Play restart) | PASS | S1 seeded coins 1,234, seeds patch 3 / lumina 1, slotsBought 1, tutorialStep 6, heaviest 777, harvests 5; SaveNow "saved"; PeekStore read them back with the 4 ledger receipts of D4. S2 (Stop/Play) loaded Coins 1,234, Seeds 3/1, SlotsUnlocked 3, Heaviest 777, TutorialStep 6, outcome Loaded. |
| D2 offline growth: cap and clamp | PASS | 10 h absence on s1 (patch, growthSec 60): 1,240 lbs and ripe, exactly the 8 h cap at the pass's 2x (60 + 57,600 s), as in v1. s2 (lumina, plantedAt and accruedAt 1 h in the future): no offline credit; 18 lbs after 6 s online at 2x (accruedAt clamped to now), not ripe. |
| D3 daily calendar | PASS | Day 0 tile 1 (+150); same day: nothing; day 1 tile 2 (+2 Lumina seeds); day 1 again: nothing; day 3 after a skipped day: tile 3 (+2,500), the calendar pauses and never resets; days 4-7 tiles 4-7 (day 5 +10,000); day 8 tile 1 (+150), it loops. Claims came from the client (Gift_Claim every 1.25 s). |
| D4 receipts | PASS | CoinsS "drill-v2-d4-1": PurchaseGranted, +3,000; again "already in ledger", unchanged. InstantGrow: GrowTokens 0 to 1. A receipt sent while the old session was releasing: NotProcessedYet (the designed refusal; Roblox retries), and its retry after the reload was granted once. FailNext 2 + Rejoin, receipt sent when DataState turned Loading: waited 3.60 s (v1 3.58 s), granted once Ready, its duplicate stayed in the ledger. S2: "drill-v2-d4-1" still "already in ledger". |
| D5 game passes | PASS | PassGrant ExtraSlot "granted" (slot 5 Unlocked), Growth2x "granted"; Pass_* true at join. Brass Watering Can: one Garden_Water from the client added exactly +120 growth-seconds, measured in the stored profile net of the 2x tick (1,002 to 1,138 over 8 s), with a 60 s cooldown. |
| D6 restock determinism | PASS | Windows 5972641-43 and the pity window 5972459 (atlantic=1) gave identical stock in S1 and S2. Windows 5972464-66 equal v1's recorded strings, so the generator is unchanged from the live v39. |
| D7 ribbons | PASS | (a) record 90, Patch at 128 lbs: Sale_patch 128 + Ribbon_green 100 = 228 coins; one RibbonEarned (ordinal 1, 100 lbs, +100), PersonalBest 128, Heaviest 128, Harvest last. (b) record 300, Patch at 261: sale only (261), no ribbon, Heaviest 300, a Quick moment. (c) record 2,500, Atlantic at 3,101 lbs: Sale_atlantic 186,060 + Ribbon_gold 3,000 = 189,060; one RibbonEarned (ordinal 6), no catch-up rungs; PersonalBest, FairRecord, IndexNew, Harvest, then the ShoutRecord to all. (d) a later Patch at 126 below the 3,101 record: WeighSlot and Harvest only, no ribbon, no personal best. |
| D8 analytics | PASS | A new Memory profile played the onboarding with real taps: onboarding 1 Spawn, 2 FirstPlant, 3 FirstWater, 4 FirstHarvest, 5 FirstSeedBought, 6 Replant, once each, in order; Sale_patch (Source, Gameplay, 82, ending 82); Seed_patch (Sink, Shop, 20, ending 62); Gift_Day1 (TimedReward, 150, ending 212); after Receipt CoinsS: CoinsS (IAP, 3,000, ending 3,212 = Coins). In Studio nothing reaches AnalyticsService (the module logs only). |
| D9 welcome back and signs | PASS | Signs, Patch 1 at 1 weigh-in: only the next bought slot (Slot 2) shows its sign; Slots 3-4 hidden; Slot 5 (pass, owned) open, sign hidden. After buying Slot 2 through the bubble's New plot button (3,212 to 2,912): Slot 2 open, its sign hidden, Slot 3's sign shown. Unowned Patches 2 and 3: FreeDecor in place, every sign hidden. Welcome back (lastSeen 1 h ago, s1 growing): WelcomeBack(slot 1, +330 lbs) to the client; Proxy_S1 AwayGainLbs 330; host LastLineKey HostWelcomeBack; the host's greet Wave played once (Looped false, 1.75 s) and stopped, then Idle only (closes re-review 22's open greet check). Not runnable here: the pass sign hidden at 0 weigh-ins and shown from 1 for a player without the pass (this account owns ExtraSlot); GardenService.signShownFor reads `records.harvests >= PassSignAfterHarvests (1)` and the pass being for sale, checked by reading. |

Notes:

- The S3 session also captured the phone frames of the before/after board (reports/v2/review/, `tools/device-view-v2.luau`).
- The first-time arrival happened before any probe could attach (MCP latency after the play start); the welcome-back greet ran the same greetAt path and was watched from its start.
- Studio-only observation, not a drill: during a full weigh-in the MCP screen capture usually times out; captures before and after the moment work.
