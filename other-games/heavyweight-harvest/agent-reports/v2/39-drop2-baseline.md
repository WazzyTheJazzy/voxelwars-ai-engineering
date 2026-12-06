# Drop 2 baseline: what a player has today, and what the Weigh-Off builds on

Game Master, 2026-10-12 (step 1 "Load and measure" for Drop 2). Aiden: "start Drop 2", after Drop 1 went live.

## What is live

- Place version 99 (Drop 1 "Feel, goals and life"), published 2026-10-12 13:54 UTC; schema v1 (89926e7981727ccb).
- Public numbers at 20:55 UTC: 0 visits, 0 playing, 0 favourites, 0 votes. There is no player data yet, so no
  retention or funnel baseline exists; Creator Hub analytics will be read before the Drop 2 release.
- What a new player sees today, at phone size, in order: `reports/v2/review3/01-21` (one continuous session on the
  release build), read by fresh eyes run 3 (`reports/v2/36`, PASS). The main loop and the next goal are clear.

## What the contest can build on (already in the game)

- The **WeighStage**: the scale platform, the raised ScaleDisplay, the host (Hattie Marrow) beside it, four
  fairgoers who cheer, confetti and claps; every harvest plays a weigh-in there (3 s full, 1 s quick).
- The **Records Board** (top 3 server weights) and the host's server-wide **fair record** call for a new record of
  500 lbs or more.
- The **personal-best ribbon ladder**: White (first weigh-in), Green 100, Red 250, Blue 500, Purple 1,000, Gold
  2,000 and every +1,000 lbs; Rosette portraits for each (`art/portraits/items/Rosette_*.png`).
- The **goal chip** (A5): one goal at a time, held while you work on it.
- The **satchel** (seeds, Index, treats, gift) as the only panel set.

## What is missing (the gap Drop 2 fills)

- Nothing is shared: other players never matter to you, and nobody gathers anywhere.
- "Harvest now or keep growing?" only has a personal answer (ribbons, coins). Nothing makes timing interesting.
- Ribbons are only personal. Nothing shows them off on your patch or at the fair.

## Planned already (architecture-v2 F, experience spec 14)

- Rounds on a server-time window of about 10 minutes, offset from the seed-cart restocks; each player's heaviest
  harvest in the round counts; a podium with numbered 1st/2nd/3rd contest rosettes (a new set, distinct from the
  ladder colours); the host reads the winners' DisplayNames in a fixed line; everyone who entered gets a small bonus;
  nothing is lost by entering.
- Schema v2, additive: `contest.firsts`, `contest.seconds`, `contest.thirds`, `contest.entered`,
  `contest.lastRound`, added by `MIGRATIONS[1]`; proven on a `_Studio_<tag>` store with a real v1-shaped profile;
  schema-guard S2/S3; snapshot re-recorded after release.

## Engineering carried from Drop 1

- GardenService holds about 167 top-level locals against Luau's 200: split the stage (scale show, board, shouts,
  display) into `StageService` before any contest code goes in.
- Proposed splits: WeighQueue out of WeighIn, PlotSigns out of PatchView (five client modules are past 600 lines).
- Ui_Notify rows append from 25; the MomentGui queue and lock can host a ceremony overlay.

## Open LOW items worth folding into Drop 2 where cheap (buglist)

- #19 unexplained "Next cart", stock squares, how looks come, the FREE PATCH sign, what watering does (fresh eyes
  flagged them twice). #20 the ribbon bar falls at a replant (a "best so far" tick). #22 the host's weigh-in line
  reads faint. #17, #21, #23 world: the gate post at the plot, the lantern-gate lintel, fences you can climb.

## Constraints for a contest (brief + kid safety)

- No entry fee, no betting, nothing lost by entering; never punishing; it must make timing more interesting.
- No countdown next to a Robux button, no gambling look, no pressure copy. DisplayNames only inside fixed lines.
- Six players x five pumpkins with tags, NPCs and effects stay smooth on a phone.
- Product and pass ids, prices and ProcessReceipt unchanged; no new Robux products (Aiden's gates).
