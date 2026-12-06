# Drop 5 brief: the fair's games (Game Master, 2026-10-15)

## Aiden's request (verbatim, 2026-10-15)

> Great work. Let's continue forward with updating the environment and adding minigames the player can interact with across the map. This means updating the broken pieces scattered across the map. Be intentional with the design. I believe in your abilities. Be creative.

Earlier, the reason for Drop 4 (2026-10-14):

> Looks great, feels great, content is now our weakest link. We need some way to keep users engaged for months through this loop.

## What this drop is

**1. Fix the broken pieces across the map.** "Broken" covers three kinds of piece, and the world audit (step 0) finds all three:
- **Real defects.** Floating, sunk, clipping, Z-fighting, gappy or sealed pieces; pieces that trap or snag a player; camera blockers.
  - The open world bugs: buglist #13, #17, #21, #23, #27, #28, #30, #44, #48, #52, #54 and #56.
- **Dead props.** Things that invite a player and then do nothing when walked up to.
  - Examples: the windmill, the hot-air balloon, the farmstead's animals, the scarecrow, the picnic spots, the hay bale stacks, the field fences and the "furniture" sectors, the pumpkin clusters on the green.
- **Closed-off places.** The three reserved districts behind closed farm gates since Drop 3:
  - MorePatches.Plot7 and Plot8;
  - MarketLane by the country road;
  - GlasshouseGarden south-east of the green.
  To a player these read as unfinished.

**2. Minigames the player can interact with across the map.** Intentional, creative, and tied to the loop:
- grow giant pumpkins;
- weigh them;
- win ribbons and rosettes;
- the Prize Pumpkin Season (Drop 4, through Mon 30 Nov).
Games give players a reason to walk the map between tends and weigh-offs, and a reason to come back on a different day. They are not separate apps bolted onto the fair.

## Constraints (unchanged, live game)

- **A live public game.**
  - Never publish work in progress; Alt+P is Aiden's.
  - Keep saves compatible: a schema change is one additive migration, v3 to v4, with drills.
  - Leave purchases and ids alone.
  - Keep the Minimal content label.
- **Kid safety:**
  - no free text and no drawing;
  - no paid random items;
  - no gambling look: no wheels, reels, scratch cards or "prize booth" randomness that looks like a slot. Carnival games are skill games with a known reward.
  - PolicyService for anything random that is paid (there should be none);
  - server-authoritative rewards with a rate limit and a daily cap where a reward repeats;
  - no countdown or urgency beside a Robux price.
- **The economy.**
  - Rewards are coins, seeds, looks the player already knows, keepsakes and cosmetic titles.
  - Nothing a purchase speeds up enters a competitive board; the Prize race stays purchase-proof.
  - The architect sets the numbers against the existing Balance (a first hour's budget, the stall's prices, the ribbon ladder).
- **Performance.**
  - Map is 824 parts before the opening and 835 at worst, against Drop 3's cap of 880 and a hard limit of 1,200.
  - Mobile first, phones at 844x390 and 667x375.
  - The architect sets a new budget line with its reasons, and says what is removed or merged if needed.
- **The world's conventions** (architecture-v2-drop3 B5):
  - districts build inside Bounds and join at Connection;
  - reserved names under Map stay unique;
  - decor a player can walk into collides (decision 11).
- **Players.** 0 visits so far. The game is 16+ until 250 highly engaged players. Ads start at the season's opening (Aiden's spend). Max players 6 per server, so a game must be fun alone and better with others.

## Timeline

- **Drop 4 ships first, unchanged.** Aiden's Alt+P by Thu 22 Oct; the season opens by itself Fri 23 Oct 16:00 UTC.
  - Until Drop 4 is published, nothing of Drop 5 is built in Studio: the Studio session is Drop 4's release candidate.
  - Design work (audit, board, blueprint) runs now.
- **Drop 5 targets mid-season,** around Fri 6 Nov: a second wave for the ads and for players who joined at the opening. The architect proposes the date.
- Drop 4's build 2 (the Hall of Fame and the finale ceremony, Sat 28 Nov) keeps its date. The architect may fold build 2 items into Drop 5 if that is better, and says so.

## Aiden's picks on the direction board (2026-10-16, verbatim)

> 1 b
> 2 keep them for patches
> 3 The pumpkin Regatta
> 4 Personal bests

These answer the four questions on `art/review-drop5/board-directions.html` (report 123):
1. **Direction B, "Country Games".** You go out to the games, each where the world invites it:
   - the Pumpkin Regatta on a Terrain pond in the Glasshouse Garden (the Mill Pond);
   - a pedal Tractor Pull on the tractor field;
   - Kite Hill on the windmill summit, with steps up the terraces;
   - Market Lane opens as an orchard with no game.
   Shared with A: Guess the Weight, Lost Ducklings, the Fair Card and pennants, and props that answer back.
2. **Plots 7 and 8 stay the reserve for patches 7 and 8.** They get a full fence and a closed gate (a hay wagon inside) now, so they stop reading as unfinished.
3. **The Pumpkin Regatta leads the drop's ad.**
4. **Personal bests:** three pennants per game for your own marks, plus "Today's best here" on each game's sign for that server only. No global board for the games.

## Process

0. **World audit** (world-builder, Edit, read-only): every broken piece of the three kinds above, with captures, positions and a severity. reports/v2/120.
1. **Direction board** (experience-designer, board mode): two directions for the fair's games and the renewed spots, with the real choices for Aiden (his design gate).
2. **Blueprint** (roblox-architect, TYPE B), around Aiden's pick:
   - the games, each with its place on the map, controls, server validation, rewards, caps and feedback;
   - the fixes;
   - the schema;
   - the budget;
   - the walkthrough and the drills.
3. **Build after Drop 4 is live,** then the usual gates: review, mirror-gate, playtester, drills, walkthrough, blind play, fresh eyes, the board, the preflight, and Aiden's Alt+P.
