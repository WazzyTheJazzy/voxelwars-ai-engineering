# Giant Pumpkin Weigh-Off v2 Drop 1 "Feel, goals and life": release record

Status: **live since 2026-10-12 13:54:29 UTC (place version 99).** Every gate passed on the exact build that was published.

## What changed for a player (against Aiden's four problems)

| Problem (Aiden, 2026-10-11) | v1 (live v39) | Drop 1 |
|---|---|---|
| The screens were made for the agents | Text pills, a full-screen menu to plant one seed, engine words ("slot 1", "x6 left", "+120 s"), four menu buttons (one under the phone jump button) | The painted fair look Aiden picked (1A); a bubble beside the pumpkin with picture buttons (2A); one satchel for seeds, Index, treats and the gift (3B); crop art everywhere; no engine words |
| No sound, motion or feel | One chime, one particle; the weigh-in happened 75 studs off screen | 26 licensed sounds; motion on every tap; the weigh-in on the fair stage (camera, scale count-up, host call, confetti, coins into the purse) |
| Nothing to aim for | No goal after the tutorial | A goal chip that always names the next ribbon, plot or Index card; a ribbon ladder (100/250/500/1,000/2,000 lbs, then every 1,000) paying its pounds in coins; a real-art Index |
| The fair felt empty | Nobody, no sound, bare free patches | A host (Hattie Marrow), a keeper (Pip Furrow), four fairgoers, a seed cart with each restock, bunting and lanterns, dressed free patches |

## Gates

| Gate | Result | Evidence |
|---|---|---|
| Code review | PASS after 7 rounds (re-review 4 NEEDS FIXES on the goal chip; re-review 6 NEEDS FIXES on the join gap; re-review 7 PASS) | reports/v2/12, 13, 15, 17, 22, 27, 29, 33, 35 |
| Mirror gate | PASS, 0 findings in all 12 runs (build, fixes 1-7, copies 1-2, re-reviews 3 and 5); schema hash 89926e7981727ccb unchanged | reports/v2/gate-*.json |
| Structural playtest | PASS 8/8, then PASS 8/8 again on the release build | reports/v2/20, 37 |
| Drills D1-D9 | 9/9 PASS | reports/v2/drills-v2.md |
| Walkthrough player | Level completed: yes, then again on the release build | reports/v2/23, 38 |
| Blind player | PASS: harvest and replant with no instructions (TutorialStep 6, PumpkinsSold 1 read by the Game Master) | reports/v2/24 |
| Fresh eyes | run 1 FAIL (goal chip) -> rounds 4-5; run 2 FAIL (the first goal) -> rounds 6-7; run 3 PASS on the final build | reports/v2/25, 30, 36 |
| Before/after board | Published (private): https://claude.ai/artifact/A8Kwmvb9cZakdh9nYqVjRD | art/review, tools/review |

## Data

- Schema v1 unchanged (hash 89926e7981727ccb, the v39 baseline): Drop 1 changes no saved field.
- Products and pass ids unchanged; ProcessReceipt and its ledger unchanged (D4/D5 re-run).

## Publish

- **Published version: 99**, at 2026-10-12 13:54:29 UTC (09:54 ET), by Aiden (Alt+P in the Giant Pumpkin Weigh-Off Studio session). He pressed it when the session announced that every gate had passed, a minute before the Game Master's question, and then confirmed "Published". Coin bags: "Keep the words".
- **Proof it is the release build:** Creator Hub's published-versions record lists v99 as published and current (read in Aiden's Chrome with his OK, read only). The test helpers were removed at about 13:54:24 UTC, five seconds before. v99's place file holds 30 ModuleScripts and 1 LocalScript, the game's own; with the helpers it would hold 32. Studio matched the mirror at `3758dd8` for all 32 scripts (bytes and djb2) at the last pre-publish check, with 1 SpawnLocation, no TextBox, no Dev attributes and one ProcessReceipt, and nothing changed after.
- **Live checks:** games API maxPlayers 6 (the publish did not reset it; the place file reads 60), updated 13:54:29 UTC, R15; the logged-out page loads ("Giant Pumpkin Weigh-Off | Play on Roblox"); Aiden joined live: "Kept, new look" (his coins, seeds and pumpkins intact, the Drop 1 screens live).
- **Schema snapshot:** `schema-snapshot --stage-version 99 --staged-commit 3758dd84343dd9baa135bd8d4d1593ec75d6deb3` reports UNCHANGED: v1 `89926e7981727ccb` stays the baseline recorded at v39, as expected for a drop with no saved-field change.
- Previous published versions: v40 (2026-10-11 21:08 UTC, the v1 build live until today) and v39 (18:35 UTC).

## Rollback

- Instant: Creator Hub > the experience > Audience > Private.
- Full: Creator Hub > the place > Version History > restore v40 (a restore only saves it as a new version), then open the place in Studio and publish it. Saves stay compatible either way (schema v1).
- Code: `git revert` the Drop 1 commits (the mirror is the record; Studio holds the place).
