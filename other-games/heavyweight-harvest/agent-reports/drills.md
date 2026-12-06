# Giant Pumpkin drills D1-D6: results (Game Master, 2026-10-11)

Studio 0615d94b (Pumpkin Game, placeId 94361761899405). Two local Play sessions in Studio Store mode
(ServerStorage DevDataMode "Store", DevStoreTag "d1", so the real DataStore `GiantPumpkinPlayer_v1_Studio_d1`,
never the live store). The test account is the creator (Partydude896), so it owns all three passes
(Growth2x, ExtraSlot, BrassCan). Chunks: drills/drills.md. All Dev attributes were removed afterwards.

**Verdict: 6/6 PASS.**

| Drill | Result | Evidence |
|---|---|---|
| D1 persistence (real Studio store, across a Play restart) | PASS | Session A seeded `coins 1234, seeds patch 3 / lumina 1, slotsBought 1, tutorialStep 6, heaviest 777` via Rejoin, SaveNow "saved"; PeekStore read the same values back. After Stop/Play, session B loaded Coins 1234, Seeds_patch 3, Seeds_lumina 1, SlotsUnlocked 3, Heaviest 777, TutorialStep 6. |
| D2 offline growth: cap and clamp | PASS | 10 h absence seeded on s1 (patch). Credited exactly the 8 h cap at the pass's 2x: growthSec 60 + 57,600 = 57,660, so 1,240 lbs, ripe (uncapped would have been 72,060). s2 (lumina) seeded with plantedAt/accruedAt 1 h in the future: growthSec 0, 0 lbs, not ripe, accruedAt clamped to now. |
| D3 daily calendar | PASS | Day 0: tile 1, +150 coins; a second claim the same day changed nothing. Day 1: tile 2, +2 Lumina seeds; no double claim. Day 3 (day 2 skipped): tile 3, +2,500 coins (pauses, never resets). From tile 7: tile 1 again, +150 (loops). GiftReady toggled true/false with each day and claim. |
| D4 receipts | PASS | CoinsS "drill-d4-1": PurchaseGranted, coins 0 to 3,000; same id again: "already in ledger", unchanged. InstantGrow: growTokens 0 to 1. A receipt sent while the NEW session was loading (FailNext 2, then success) waited 3.58 s and was granted once DataState was Ready (3,000 to 6,000); a duplicate stayed in the ledger. A receipt refused earlier (sent while the old session was releasing) went through exactly once on retry (6,000 to 9,000). When all three load retries failed (FailNext 3), the receipt waited 3.05 s, the profile resolved Unsaved, and it returned NotProcessedYet (no write to an unsafe session; Roblox retries later). Session B: "drill-d4-1" was still "already in ledger" (the ledger persisted). |
| D5 game passes | PASS | Pass_Growth2x / Pass_ExtraSlot / Pass_BrassCan true at join; slot 5 unlocked (SlotsUnlocked 2 fresh, 3 with slotsBought 1); PassGrant(ExtraSlot) "granted ExtraSlot". Brass Watering Can: one Garden_Water from the client added exactly +120 growth-seconds (measured from the stored profile, net of tick growth), cooldown 60 s. Growth2x: the 2x offline credit in D2. |
| D6 restock determinism | PASS | Session A, windows 5972464..66: `patch=6 sugarpie=4 lumina=3 jarrahdale=2` / `patch=6 sugarpie=3` / `patch=6 jarrahdale=2`; the pity window 5972459 lists `atlantic=1`. Session B, after Stop/Play: identical strings for the same windows. Patch is 6 in every window. |

Notes:

- The live pass-confirmation path (`UserOwnsGamePassAsync` after a real purchase) cannot be exercised in Studio; it is the optional spending check `waiting_on_aiden` #6.
- With every pass owned, the walkthrough's 49 lbs / 40 s numbers run faster (2x growth, +120 s water). The TutorialStep 6 proof is unaffected.
