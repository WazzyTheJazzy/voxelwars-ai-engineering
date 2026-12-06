# Giant Pumpkin Weigh-Off v2 Drop 3 "Room to breathe": release record

Status: **live since 2026-10-14 20:06:58 UTC (place version 258).** The build that was published is the pre-flighted one: the helpers were removed and every preflight reading was taken before the publish, with no Studio write after the removal.

## What changed for a player (Aiden's three picks, 2026-10-13)

| Pick | Drop 2 (live v173) | Drop 3 |
|---|---|---|
| A, The Green | A 56-stud plaza holding the stage, podium, stall, Fair Records, trolleys and the six NPCs, 5 studs from the patches | A 76-stud village green. The stall faces it from the west and the stage and podium from the east; Fair Records stands on the north walk. At least 37 studs of open ground between any two landmarks, at least 11° between the stall and the stage from every gate, and every gate within about 6 s of both. You arrive inside your own patch facing the gate |
| Farmstead | A flat grass plane with an edge in view | Terrain out to the haze: fields, hedges, woods and stepped hills. A farm to the north (barn, silo, lit farmhouse with chimney smoke, duck pond, cows), a windmill on its hill, a balloon, a tractor, birds. The seed cart comes down a country road through the fair's arch and turns round at the stall. Four new licensed country sounds |
| Quiet edge | Nowhere for a new area to join | Four reserved areas, each with a build space, an entry point and a 75-part allowance: Market Lane, Festival Field, the Glasshouse Garden, and room for patches 7 and 8. Each looks like quiet countryside until a drop opens it. The world uses 780 of its 880 planned parts (hard limit 1,200) |

Also new, from the first fresh-eyes run and blind play:
- the green is dressed low (flower borders, pumpkin clusters, picnic spots, leaf piles; nothing over half an avatar's height, nothing in a walk);
- Fair Records has a painted back (the fair's rosette between two pumpkins), and the stall has seed-bag signs on its north and south ends;
- the trail to the stall is a gold Neon dot with an ink collar, so it reads on sand;
- the east field has stubble rows, a fence along the fair's edge and gateposts.

Fixed: the seed cart no longer drives in backwards (buglist #50, live in v173 on every approach after the first one a client watches).

Nothing new to buy, no entry fee, no change to coins, seeds, passes or prices.

## Gates

| Gate | Result | Evidence |
|---|---|---|
| Code review | PASS (the Drop 3 scripts), then PASS on the cart fix | reports/v2/82, 88 |
| Mirror gate | PASS with 0 findings in every rule. Schema-guard v2 f8bac6048cbe344a UNCHANGED from v173 | reports/v2/gate-d3-review.json, gate-d3-cart-review.json, gate-d3-preflight.json |
| Structural playtest | 8 of 8; the cart re-check PASS; re-check 2 after the world and sign fixes PASS with 0 issues | reports/v2/85, 89, 97 |
| Drills | D9 PASS in the Drop 3 layout. Saves are untouched, so the save drills did not need to run again | reports/v2/drills-d3.md |
| Walkthrough player | Level completed: yes, real input only. From Patch1's gate: the stall 2.88 s, the stage foot 5.40 s, the ViewMark 5.85 s | reports/v2/91 |
| Blind player | Accepted: the loop was found through the world; the first trip from the gate to the stall took 3.0 s | reports/v2/93, 93-blind-play-drop3-gm-read.md |
| Fresh eyes | Run 1 FAIL on the world (a bare green, the trail lost on sand, the stall unreadable from the patches, the board's blank back), then the fixes. Run 2: the loop was clear and the world never felt empty (A and D no). The judge's verdict stayed FAIL, on HUD items unchanged since Drop 2 and on the growers' name tags at the stage (buglist #54). It was read as a pass for this drop under GM decisions 53-54, and the board shows the FAIL | reports/v2/92, 94, 98, 99; architecture-v2-drop3.md decision 58 |
| Preflight | Helpers removed, no Dev attribute in 5,526 instances, 0 TextBox, 41 scripts equal the mirror, the world equal to the applied baseline (3,889 entries) | reports/v2/preflight-d3.txt; decision 59 |
| Before/after board | Published (private): https://claude.ai/artifact/NF7Njb3ZZ5niXfgAhUD6CB | art/review-drop3, tools/review/content-drop3.json |

## Data

- **Schema v2, unchanged** (f8bac6048cbe344a). No saved field changed; saves hold no world positions (slots by key, the patch by index), so the new layout needs no migration.
- **Unchanged:** product and pass ids, prices, ProcessReceipt and its ledger.

## Publish

- **Published version: 258,** at 2026-10-14 20:06:58 UTC (16:06 ET), by Aiden (Alt+P in the Giant Pumpkin Weigh-Off Studio session). He confirmed "Yes, it's published".
  - He pressed it during the preflight: after `scripts/Uninstall.luau` had removed the helpers (about 20:04 UTC) and the last inventory page had been read (20:06:26 UTC), and before the board (about 20:12 UTC) and the commit that recorded the preflight (bbcb90f, 20:14:14 UTC). No Studio write happened between the helper removal and the publish.
  - The published-versions record lists v258 as published and current, then v173, v99, v40, v39 (read in Aiden's Chrome with his OK, read only). The versions in between are Team Create saves; Studio's PlaceVersion reads 240 and is not the published number.
- **Proof it is the release build:** v258's place file (1,370,517 bytes, 123 classes, 5,589 instances) holds its script blocks at exactly the sizes the reviewed build predicts:
  - ModuleScript Source: 711,850 bytes = 15 + 4 × 39 + 711,679 (the 39 reviewed modules). It is the file's largest property block, and the two helper modules would have made it larger;
  - Script Source: 14,257 (Main, 14,238 bytes); LocalScript Source: 8,995 (FairClient, 8,976);
  - ModuleScript Name: 532 (39 names, 363 characters); the ModuleScript INST chunk: 181 bytes (39 instances).
  - After the publish, Studio still read 41 scripts with djb2 sum 93,515,017,124, no helpers, no Dev attribute and Layout "Drop3".
  - Not done: a per-script hash of the file itself. The Chrome extension blocks returning the compressed blocks from the page.
- **Live checks:** the games API shows updated 20:06:58 UTC, maxPlayers 6 (kept), MorphToR15, 0 playing. There was no server to restart.
- **Schema snapshot:** `schema-snapshot T-Interactive/games/giant-pumpkin --stage-version 258 --staged-commit bd7514e` reported UNCHANGED: v2 f8bac6048cbe344a stays the baseline (stage v173, ac43148), and nothing was written.
- **Previous published versions:** v173 (2026-10-13 15:17:08 UTC, Drop 2), v99 (Drop 1), v40, v39.

## Audience (read 2026-10-14, Creator Hub, Aiden's Chrome, read only)

- **Manage audience:** "available to players ages 16+". To open it to players under 16 and more regions, one step is incomplete: "Reach 250 highly engaged players", counted at 0 as of Oct 14, 6:00 PM. The page says Roblox reviews data from highly engaged players to confirm the game is appropriate, and that a refundable fee can speed up the review. Complete: the content rating review, ID verification, 2-step verification; the Kids & Select publishing fee is waived (Roblox Plus).
- **Overview (7-day moving averages):** 0 visits, 0 daily active users, Day 1 retention 0.00%, average playtime 8.8 min (most likely the team's own sessions). The games API shows 0 visits and 0 favorites.
- This is the main constraint on growth for the next drop: the game's natural audience is mostly under 16.

## Rollback

- **Instant:** Creator Hub > the experience > Audience > Private.
- **Clean undo:** restore v173 from Version History, then restart servers. The schema is the same v2 and no saved field changed.
- **Studio:** the Drop 2 world is parked in ServerStorage (Drop2Parked, Drop3Stage); `world/d3-90` MODE "undo" puts the Drop 2 layout back for a Drop 2 hotfix (decision 49, D.5).
- **Code:** `git revert` the Drop 3 commits. The mirror is the record; Studio holds the place.

## Open after release

- `d3-90 finalize` in a later session: retire the parked Drop 2 world once Drop 3 has run live.
- Aiden's live join (optional).
- Buglist LOW #51-#54, among them the growers' clump and Fairgoer4 at Fair Records (#54, Aiden's call on the board).
- The HUD clarity items both fresh-eyes runs and blind play named (architecture-v2-drop3.md decisions 53 and 58).
- The audience gate: 250 highly engaged players, or the refundable fee (a spending decision for Aiden).
