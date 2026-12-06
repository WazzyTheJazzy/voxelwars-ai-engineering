# Hooked After Dark bug list

All open items below come from reading the v5.3 source at import (2026-11-02); none is confirmed in play yet.
Paths are under `src/server/Services` unless noted.

## CRITICAL
- [ ] #17: Raid fish breaks the economy. RaidService:167 with Config:255-256 gives a solo top puller a 25% chance per night of a Lurkerino, whatever their depth; about 45,000 coins/s as early as minute 8 (from reading source, not confirmed in play) — luau-scripter

## HIGH PRIORITY
- [ ] #1: Free drop reroll: DropStart sends fishId, mutation and kg before commit (FishingService:357-371); CancelCast clears at no cost (:575), so a client can cast, inspect, cancel and repeat until a Secret — luau-scripter
- [ ] #2: Drop outcome decided by the client: hearts are client-side (src/client Drop.luau:502,516), server only checks timing at 85% of climb (FishingService:444), so a forged success passes — luau-scripter
- [ ] #3: Auto-Reel bypass: usedAuto=false with success=true skips the 40%/70% chance (FishingService:455), devaluing a paid pass — luau-scripter
- [ ] #4: 0 of 34 scripts have --!strict — luau-scripter
- [ ] #5: Lurker fear content likely breaks the Minimal label target (README:188 itself says to declare fear and jump-scare) — roblox-architect plus Aiden's questionnaire gate
  - Note: origin/master's CLAUDE.md line 59 allows Minimal or 16+ declared as label targets, so Aiden's answer may change this bug.
- [ ] #18: Pool Reel has the same client-decided shape and pools reach Mythics (FishingService:14,384; Config.Ledges row 7; MIN_REEL_TIME 1.2s beats a perfect 1.75s) (from reading source, not confirmed in play) — luau-scripter
- [ ] #19: Never booted in Studio; streaming could hide the shaft (default.project.json sets no Workspace properties) (from reading source, not confirmed in play) — luau-scripter
- [ ] #20: DataService has no SCHEMA_VERSION, so schema-guard S1 will block the first gate (from reading source, not confirmed in play) — luau-scripter

## MEDIUM PRIORITY
- [ ] #6: Ledge bonus trusts client position with no Power check (FishingService:84,224); teleport gets Rainbow x8 — luau-scripter
- [ ] #7: No rate limit on Reel (FishingService:376), DropResult (:436), CancelCast (:575), RequestState (DataService:358, full state push per call) — luau-scripter
- [ ] #8: 0 of 34 remotes use Domain_Action (src/shared Remotes.luau:11-52) — luau-scripter
- [ ] #9: Bigger Aquarium pass allows 20 slots but plots build 16 (WorldBuilder:934-968, Formulas:19): fish in 17-20 earn invisibly. A paid-feature bug — luau-scripter
- [ ] #10: No MaxPlayers while PLOT_COUNT is 8: a 9th player gets no plot and Display fails silently (AquariumService:216,349) — luau-scripter
- [ ] #11: Raids ignore Frenzy though the announcement says the Lurker is driven back (RaidService:250-262, BeaconService:58) — luau-scripter
- [ ] #12: A second strike overwrites an unrescued lostBag (LurkerService:104, RaidService:188); can lose a paid rescue — luau-scripter
- [ ] #13: Magic numbers outside Config: RaidService:82,163,166,179; MonetizationService:73,83; FishingService:306,311; DropLogic:35,44,59; FishData:128; AquariumService:193 — luau-scripter
- [ ] #21: Strikes hit divers who cannot react (LurkerService:97-108) (from reading source, not confirmed in play) — luau-scripter
- [ ] #22: Raid HP counts AFK players and a loss takes everyone's bag (RaidService:186,210) (from reading source, not confirmed in play) — luau-scripter

## LOW PRIORITY
- [ ] #14: pruneReceipts keeps the newest 100 ids (DataService:97) — luau-scripter
- [ ] #15: If GetDataStore throws on a live server, profiles go noSave, save returns true, and ProcessReceipt confirms an unpersisted purchase (DataService:60-67,275). Low likelihood, loses real Robux value — luau-scripter
- [ ] #16: Stale docs: README:168,170,173; test/README.md:12,27,45; README:116 — luau-scripter
- [ ] #23: No module named RateLimiter, which gate E5 looks for (Util.allow is the limiter). Do not change the gate (from reading source, not confirmed in play) — Game Master
- [ ] #24: C1's regex at content-lint.mjs:13 doesn't match Config.GamePasses names, so the zero ids pass unseen. Do not change the gate (from reading source, not confirmed in play) — Game Master

## FIXED
