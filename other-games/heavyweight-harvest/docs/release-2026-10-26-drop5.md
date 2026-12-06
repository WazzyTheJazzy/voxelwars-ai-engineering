# Heavyweight Harvest (Giant Pumpkin v2) Drop 5 "The fair's games" (core games first): release record

Status: **live since 2026-10-26 00:13:32 UTC (place version 796),** published by Aiden.
- Aiden asked for Drop 5 "asap" (2026-10-23), picked the core games first (decision 81) and asked to "compress everything into tonight" (2026-10-25).
- v796 went out during the read-only release check, as earlier drops did (the memory note aiden-publishes-on-gates-passed):
  - about 3.7 minutes after the one-chunk clean-up landed (00:09:49 UTC), which removed the helpers, made the two play-through fixes and switched the games on as its last write;
  - 4 s after the part census's result (00:13:28 UTC) and a chat line saying it matched; after the mirror commit 654c4ce (00:11:24 UTC) and the preflight's Studio read;
  - before board v3 "Ready for your Alt+P" (00:14:39 UTC), the HQ ready update (00:14:52 UTC) and the ready message (about 00:16 UTC). Board v2 (the play-through frames, "Not yet") had been up since 00:08:59 UTC, so the board-first order held.
- It is the build the preflight describes. Nothing wrote to Studio after the clean-up chunk: the mirror dump, the preflight and the census only read. So reports/v2/preflight-d5.txt describes v796.
  - A read after the publish (about 00:31 UTC) found the same: Edit, 67 scripts at djb2 sum 144,058,878,467 (ModuleScript 1,801,821 B, LocalScript 64,894 B, Script 26,079 B), Fair.LiveEnabled true, no helpers, no Dev attribute, the two fixes in place.
- Aiden's words: "published, yes check my Chrome" (about 00:28 UTC, after the ready message).
- Nothing else was published since v751: the list reads v796, v751, v723, v686.

## Proof of what is live

- **Creator Hub's published-versions list** (`develop.roblox.com/v1/assets/94361761899405/published-versions`, read in Aiden's Chrome with his OK, 2026-10-26 about 00:29 UTC): **v796, 2026-10-26T00:13:32.632Z, isEqualToCurrentPublishedVersion true,** by user 45671162. Before it is v751 (2026-10-23T17:54:40.497Z).
- **v796's place file** (assetdelivery v2, read from the place's Version History tab for its chunk headers only):
  - 2,797,336 bytes, 122 classes, 8,945 instances, in chunks SSTR 1, INST 122, PROP 2,476, PRNT 1, END 1.
  - The script Source property chunks match the reviewed mirror at 654c4ce to the byte, each found once:

    | Class | Predicted from Studio's manifest | Found in v796 |
    |---|---|---|
    | ModuleScript Source (64) | 15 + 4 × 64 + 1,801,821 = 1,802,092 | 1,802,092 (the file's largest property chunk) |
    | LocalScript Source (2: FairClient, LoadingScreen) | 15 + 4 × 2 + 64,894 = 64,917 | 64,917 |
    | Script Source (Main) | 15 + 4 + 26,079 = 26,098 | 26,098 |

  - 64 ModuleScripts means no AgentHelpers; the ModuleScript sum includes the released Balance (49,199 B, LiveEnabled true).
- **The public games API** (about 00:30 UTC): updated 2026-10-26T00:13:32.674Z, which matches the publish (it also moves on Team Create saves, so it only corroborates). 0 playing, 0 public servers, so no v751 server is left and no restart is needed.

## What changed for a player

- **Three fair games**, open on live servers from this version (Fair.LiveEnabled true; the fairgames programme row starts Sat 24 Oct):
  - the **Pumpkin Regatta** on the new Mill Pond in the Glasshouse Garden: tap in rhythm to paddle, against the five growers and up to five players;
  - **Guess the Weight** at the field gate: one guess a day on the steelyard, revealed at the next weigh-off; the true weight never reaches a client before the reveal;
  - **Lost Ducklings**: five a day around the fair, found and walked home to the nest, with a parade when friends bring theirs home together.
- **The daily Fair Card**: 3 holes, the featured game punches twice, a free prize when full (paid once a day); pennants and personal bests; Today's best on the signs.
- **The world**: the Mill Pond, the Guess stand, the duck pond and its 16 spots, the Kite Hill lookout (its game is Drop 5.1's), the Orchard, Plots 7 and 8, benches and seats (21 SitSpots), the signpost's Mill Pond and Kite Hill boards; Map 868 of 900 parts.
- **The code**: 12 new scripts (FairRules, FairCardService, FairRoundService, RegattaService, GuessService, DucklingService, FairCard, FairPlay, Regatta, GuessStand, Ducklings, PropLife) and 19 changed; 14 remotes (Fair_Start, Fair_Input, Fair_Leave, Fair_Guess new), each with a rate limit and server checks.
- **Unchanged:** purchases, products, prices and ids; one ProcessReceipt; no TextBox; the Minimal label holds; saves stay schema v4.

## Gates

| Gate | Result | Evidence |
|---|---|---|
| Approval | Aiden 2026-10-23: "I want drop 5 in asap"; "Core games first"; 2026-10-25: "Let's try to compress everything into tonight" | GM decisions 80, 81, 84, 85 |
| Code reviews | 230, 230b, 230c, 234, 234b: NEEDS FIXES, no CRITICAL; every real fix in (GM exact edits for 230c #2 and 234 #2; 237 installed 234b's set byte for byte) | reports/v2/230-237 |
| Structural test | PASS, 8 of 8 (2 MEDIUM: #1 to Drop 5.1 behind 237's guard; #2 already fixed at the clean-up) | reports/v2/235 |
| Drills | 79 of 79 | reports/v2/236, drills/d5-fair-drills.md |
| Play-through | Level completed yes: CardHoles 3, CardPrizeDay 20764, the prize paid once | reports/v2/238 |
| Fixes after it | 238 #2 (the Fair Card canvas) and 238 #1 (the guess stand's prompt point), one property each, tested in play first | GM decision 85; buglist #119, #120 |
| Mirror gate | PASS, 0 findings, 67 scripts at 654c4ce; schema-guard v4 unchanged | reports/v2/gate-d5-release.json |
| Preflight | EQUAL: 67 of 67 scripts at 654c4ce; 12 added and 19 modified against live v751; 22 of 22 world checks; d5-74 census PASS | reports/v2/preflight-d5.txt |
| Schema baseline | unchanged: v4 caffd607e8eae291 (stage v751); `schema-snapshot --stage-version 796` reports nothing to write | releases/.schema-snapshot.json |

Not run, recorded in decision 85: d5-91 (the round trip; an early Alt+P during it would have published a half state), blind play, fresh eyes and the ui-designer finisher (all to Drop 5.1). Script Analysis is not readable through the MCP.

## Data

- **Schema v4,** unchanged since Drop 4.2. Drop 5 writes the fair, pennants and bests fields 4.2 added.
- **The undo is a Version History restore of v751:** the same schema, so saves stay readable and writable both ways. No purchase or price changes. Players who played Drop 5 keep their fair fields, which v751 carries untouched.

## After the release

- **Known and carried to Drop 5.1:** buglist #116 (a following duckling under the pond's water), #117 (an unread Balance row), #118 (the goal chip and the full card); the props' react hook (235 #1); the top-tier jitter tuning (decision 84); 232 #2 (GuessOpen in the pause).
- **Store text:** the experience description does not mention the fair's games yet. Changing it is Aiden's call; the GM can draft it.
- **Next:**
  - Drop 5.1: the Tractor Pull, Kite Hill's game, the cheer, the trailer ride, the gate-rail pennants, the duckling keepsake and about 25 polish fixes, plus blind play and fresh eyes;
  - ads 9 and 10 join the season-opening campaign on Mon 26 Oct (Aiden's Chrome, his OK);
  - the daily ad read.
