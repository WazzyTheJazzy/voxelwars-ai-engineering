# Giant Pumpkin Weigh-Off v2 Drop 2 "The Weigh-Off": release record

Status: **live since 2026-10-13 15:17:08 UTC (place version 173).** Every gate passed on the exact build that was published.

## What changed for a player (Aiden's four picks, 2026-10-12)

| Pick | Drop 1 (live v99) | Drop 2 |
|---|---|---|
| 1A: the weigh-off at the stage | A weigh-in, then nothing to come back for | A weigh-off every 10 minutes. Each player's heaviest pumpkin of the round counts, and weighing in enters it. The host rings the bell a minute before the end, then calls the top three by display name, and a podium beside the stage shows the standings. Every entrant is paid: 1st half the weight in coins (at least 40), 2nd a third (25), 3rd a fifth (15), everyone else a tenth (10) |
| 2A: rosettes on your patch gate | Ribbons only | 1st, 2nd and 3rd rosettes (orange, teal, rose), kept forever, on the patch gate's rail and in a fifth satchel tab, Ribbons |
| 3B: a marker on the HUD | Coins and the goal chip | After the first result, a round marker beside the goal chip. Five lanterns fill toward the next weigh-off, a medal shows this round's place, a short caption says it in words ("3rd so far", "Next weigh-off"), and a tap draws a trail to the podium |
| 4A: fair growers weigh in too | Nobody to beat | Fern (120 lbs), Theo (350) and Mabel (900) hold the podium until players beat them |

Also new:
- A newcomer's first weigh-in gives the rule: "You're in the weigh-off! Top 3 win rosettes every 10 minutes!"
- The first result is a two-beat card with a mini podium.
- Drop 1's copy notes are done: the stall's "n left" and "Fresh seeds coming", watering "+n lbs", "Seed stall", and the Index looks note.
- The stall opens with E from 15 studs (was 10).

There is no entry fee, no betting and nothing new to buy.

## Gates

| Gate | Result | Evidence |
|---|---|---|
| Code review | PASS after 9 reviews: the stage split, the contest server, client A and B, and a re-review after each of fix rounds 1-5 | reports/v2/46, 50, 52, 55, 56, 58, 64, 68, 72 |
| Mirror gate | PASS with 0 findings on every Drop 2 build. Schema-guard v2 f8bac6048cbe344a, additive over v1 | reports/v2/gate-fix-8.json, gate-fix-9.json, gate-fix-10.json |
| Structural playtest | PASS 8/8, then PASS 8/8 with 0 issues after fix rounds 3-5 | reports/v2/60, 69 |
| Drills | 11/11 PASS. A v1 save upgrades and keeps every coin and seed, a weigh-off pays once even after a rejoin, and purchases grant once | reports/v2/drills-d2.md |
| Walkthrough player | Level completed: yes. A new player was paid at the first weigh-off, using real input only (fix round 2 build) | reports/v2/61 |
| Blind player | Gates met. It found the lost first card (fix round 3) and the stall's E range (decision 26); both were re-checked | reports/v2/62, 63, 64 |
| Fresh eyes | Run 1 FAIL (the entry read as a solo weigh-in), then the clarity pass and fix round 4. Run 2 FAIL (the rule came only with the result), then fix round 5. Run 3 PASS on the release build: a new player, real input, two real weigh-offs | reports/v2/65, 66, 70, 73 |
| Before/after board | Published (private): https://claude.ai/artifact/CfqZ4KxukyrAdaaWu5JSzQ | art/review-drop2, tools/review/content-drop2.json |

## Data

- **Schema v2, additive:** `contest.{firsts, seconds, thirds, entered, lastRound}` through MIGRATIONS[1], hash f8bac6048cbe344a.
- **Old saves:** a v1 save upgrades on first load and keeps every field (drills). Drop 1 (v99) reads a v2 save without saving it.
- **Unchanged:** product and pass ids, prices, ProcessReceipt and its ledger.

## Publish

- **Published version: 173,** at 2026-10-13 15:17:08 UTC (11:17 ET), by Aiden (Alt+P in the Giant Pumpkin Weigh-Off Studio session).
  - He pressed it 13 s after the commit that recorded every gate passed (ac43148, 15:16:55 UTC), before the announcement reached him.
  - Later he confirmed "Yes, check via my Chrome".
  - The published-versions record lists v173, then v99. The versions in between are Team Create saves.
- **Proof it is the release build:**
  - Creator Hub's published-versions record lists v173 as published and current (read in Aiden's Chrome with his OK, read only).
  - The release clean-up came first, before 15:16 UTC: DevContestRoundSeconds was removed, and the preflight (reports/v2/preflight-d2.txt) matched the mirror 40/40 with no helpers, no Dev attribute, no TextBox and 1 spawn.
  - v173's place file holds its script-source blocks at exactly the sizes the reviewed build predicts:
    - ModuleScript: 665,223 bytes (38 modules, 665,056 source bytes);
    - Script: 14,257 (Main);
    - LocalScript: 8,621 (FairClient).
    The two helper modules would have made the ModuleScript block larger.
  - After the publish, Studio still read 40 scripts, djb2 sum 95802209562, no helpers and no Dev attribute.
  - Not done: a per-script hash of the file itself. The Chrome extension now blocks returning the compressed blocks from the page.
- **Live checks:**
  - The games API shows maxPlayers 6 (kept), updated 15:17:08 UTC, R15 and 0 playing, so there was no server to restart.
  - The logged-out page loads ("Giant Pumpkin Weigh-Off | Play on Roblox").
  - Aiden's live join and rejoin: pending.
- **Schema snapshot:** `schema-snapshot T-Interactive/games/giant-pumpkin --stage-version 173 --staged-commit ac43148f0cd15570ac282e11571b49966f621d16` wrote v2 f8bac6048cbe344a, replacing v1 89926e7981727ccb. mirror-gate passes against it.
- **Previous published versions:** v99 (2026-10-12 13:54:29 UTC, Drop 1), v40, v39.

## Rollback

- **Instant:** Creator Hub > the experience > Audience > Private.
- **Restoring v99 is not a clean undo.** Drop 1 reads a v2 save without saving it, so anyone who played Drop 2 keeps their data, but nothing they do under v99 saves. The undo is Private, then a roll-forward fix published from Studio.
- **Code:** `git revert` the Drop 2 commits. The mirror is the record; Studio holds the place.

## Open after release

- Aiden's live join and rejoin.
- Buglist LOW #24-#33 and #36-#44, among them the third fresh-eyes run's ideas:
  - a time on the round marker (#40);
  - ribbons against rosettes (#41);
  - your own place on the first card (#43);
  - podium plates readable on a phone (#44).
- The board's proposals, which are Aiden's calls and not gates: the coin amounts, Fern at 120, the marker from the first result, the trolleys, three analytics events, no pony tag, and the two new sounds.
