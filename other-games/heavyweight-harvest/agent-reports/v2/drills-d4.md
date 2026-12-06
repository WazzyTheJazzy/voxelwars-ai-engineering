# Giant Pumpkin drills for v2 Drop 4: results (Game Master)

Studio 73b7c827 (Giant Pumpkin Weigh-Off, placeId 94361761899405). Procedures: architecture-v2-drop4 "Player Data" (D12-D16) and the re-runs it names (D1, D4, D5, D7, D9, D11). The test account is the creator (Partydude896); it owns all three passes.

## D12 part 1: the v258 code, before any Drop 4 edit (2026-10-15, about 13:15-13:25 UTC)

- **Build:** the live build, v258 = mirror bd7514e. 41 scripts, djb2 sum 93,515,017,124, no helpers. No script had been touched.
- **Store:** `GiantPumpkinPlayer_v1_Studio_d12`, key `u_45671162`. Edit attributes DevDataMode "Store" and DevStoreTag "d12" were set for the play session and removed afterwards. Never the live store.

| Step | Result |
|---|---|
| Join (fresh) | outcome New, writable, coins 0: the d12 store started empty. |
| Rejoin raw with the seed (the d10 v1 profile's values, SCHEMA_VERSION 2, plus contest {2, 1, 3, 9, 1792000800} and a planted Lumina in s2 with instantGrows 1) | outcome **Loaded**, writable, DataState Ready, coins 7,613, contest kept. |
| SaveNow, then PeekStore | "saved". The v258 code wrote v2: lastSeen 1792070515, and s2's growth settled from 1,200 to 1,538 s (accruedAt moved), as the game does. Every other field equals the seed. Filed without its session lock as `drills/fixtures/d12-v2-profile.json`. |
| **Newer**, what v258 does with a v3 save: Rejoin raw with that profile at SCHEMA_VERSION 3, coins 1111 as a marker, plus a v3 `season` block (lbs 470), `keepsakes` {} and `title` "" | DataState **Unsaved**; Session outcome **Newer**, writable **false**; SaveNow **refused**; PeekStore still SCHEMA_VERSION 3, coins 1111, season.lbs 470, no lock taken. |
| Cleanup | Stop; Studio in Edit; DevDataMode and DevStoreTag removed. A scan of the game's services finds no Dev* attribute. The d12 store holds the v3 marker profile; part 2 seeds the fixture raw first. |

**Verdict, part 1: PASS.** The live v258 code shows a v3 save read-only and never overwrites it. The v3 fields survive untouched, so a player who meets a v258 server after Drop 4 ships loses nothing; that server just doesn't save. The architecture's rollback note (Private plus a roll-forward, never a v258 restore) stands.

D12 part 2 runs on the v3 build (luau-scripter step 1): the fixture migrates 2 → 3 with every v2 field equal, the d10 v1 fixture migrates 1 → 3 in one load, a raw v4 profile loads read-only, and mirror-gate S2/S3 pass.

## D13-D16 and the re-runs

- **D12 part 2:** PASS (luau-scripter, reports/v2/103).
- **D13-D16, server parts:** PASS (luau-scripter, reports/v2/106). D15's client part passed in reports/v2/111.

**The re-run drills on the release candidate: all PASS** (2026-10-15 21:49-22:19 UTC). luau-scripter ran them in drills-only mode on mirror 1408c4c: 47 scripts, djb2 sum 99,762,537,132 before and after (reports/v2/118).
- **D1 with season values.** A v3 profile with a planted Prize (2,975 lbs, 7 tend-days, face 3, Bronze) and keepsakes {fall2026_bronze} saved and read back in session B, field for field, in the Studio store `_Studio_d4d1`.
- **D4.** The receipt ledger is idempotent on a v3 profile. The loading wait took 3.58 s (Drop 1: 3.60 s). Session B answered "already in ledger".
- **D5.**
  - The three passes work, and the Brass Can adds +120 growth-seconds.
  - The Prize stays purchase-proof under all three passes, an Instant Grow and a coin purchase: an extra tend gave exactly 80, and the next day's tend 340.
- **D7.** The ribbon cases paid Drop 2's amounts. A fall crop enters only its own week's race, and a boosted one records (decision 2).
- **D9.** The plot signs and welcome back behave as in Drop 3. The bed signs read "Prize bed / Plant it here" and "Tended 7 days · Bronze".
- **D11.** A contest round ran with the season open, with Prize tends between rounds and inside ceremonies. Neither disturbs the other (200, 50 and 220 again).

Two procedure texts were corrected the same evening: D9's slot numbers (drills-v2.md), and the D1 and D5 PASS lines (drills.md).
