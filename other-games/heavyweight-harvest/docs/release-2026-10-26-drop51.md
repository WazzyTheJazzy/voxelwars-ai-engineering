# Heavyweight Harvest (Giant Pumpkin v2) Drop 5.1 "the Tractor Pull and Kite Hill": release record

Status: **live since 2026-10-26 16:53:27 UTC (place version 867),** published by Aiden.

## How it went out

- Aiden asked for Drop 5.1 "asap" right after Drop 5 went live (2026-10-26 about 00:40 UTC; GM decision 87). The fast build ran through the day (decisions 88-92).
- **v867 went out during the read-only release steps**, as earlier drops did (the memory note aiden-publishes-on-gates-passed):
  - about 2 minutes after the one-chunk clean-up landed (about 16:51 UTC). The clean-up removed the helpers, parked the hats and switched Drop 5.1 on as its last write.
  - right after the mirror was written (16:52:40 UTC), during the mirror commit;
  - before the preflight's Studio read (about 16:54 UTC), its record (16:55:23 UTC), board v3 "Ready" (about 16:56 UTC), HQ's ready update (16:55:59 UTC) and the ready message (about 16:57 UTC).
  - Board v2 ("Not yet", with the two fixes before and after) had been up since about 16:50 UTC, so the board-first order held.
- **It is the build the preflight describes.** Nothing wrote to Studio after the clean-up chunk: the mirror dump, the preflight and the census only read. So reports/v2/preflight-d51.txt describes v867.
  - A read after the publish (about 17:03 UTC) found the same: Edit, 71 scripts at djb2 sum 154,561,682,487 (the preflight's), Balance 59,011 B djb2 2910003786 (DROP51_ENABLED true), no helpers, no Dev attribute.
- Aiden's words: "published" (about 17:02 UTC). He then said yes to the Chrome check.
- **An earlier publish, v855 (2026-10-26 14:36:51 UTC), was found only now.**
  - It came 34 s after the capture run's clean-up proof (14:36:17 UTC), mid-build.
  - It held the Drop 5.1 code with the release switch off (the designed early-press state), the old pull camera and rail layout, and the helper modules (inert on a live server).
  - With DROP51_ENABLED false, live players saw the new places (the pull lanes, the kite stand and rack, Board_Pull's faces off) with their games off.
  - Aiden played it and sent his feel notes (Drop 5.2). His "I am unable to play the kite game as well as the tractor game" was this state.
  - No Dev* attribute was in it: the capture run had cleared them 34 s before.

## Proof of what is live

- **Creator Hub's published-versions list** (`develop.roblox.com/v1/assets/94361761899405/published-versions`, read in Aiden's Chrome with his OK, 2026-10-26 about 17:05 UTC):
  - **v867, 2026-10-26T16:53:27.902Z, isEqualToCurrentPublishedVersion true,** by user 45671162.
  - Before it: v855 (14:36:51.062Z), v796 (00:13:32.632Z), v751.
- **v867's place file** (assetdelivery v2, read from the place's Version History tab for its chunk headers only):
  - 2,906,236 bytes, 123 classes, 10,572 instances, in chunks SSTR 1, INST 123, PROP 2,504, PRNT 1, END 1.
  - The script Source property chunks match the reviewed mirror at a33f84a to the byte, each found once:

    | Class | Predicted from the mirror manifest | Found in v867 |
    |---|---|---|
    | ModuleScript Source (68) | 15 + 4 × 68 + 2,082,015 = 2,082,302 | 2,082,302 (the file's largest property chunk) |
    | LocalScript Source (2: FairClient, LoadingScreen) | 15 + 4 × 2 + 66,475 = 66,498 | 66,498 |
    | Script Source (Main) | 15 + 4 + 27,849 = 27,868 | 27,868 |

  - 68 ModuleScripts means no AgentHelpers. The ModuleScript sum includes the released Balance (59,011 B, DROP51_ENABLED true); the dark Balance is one byte longer.
- **The public games API** (about 17:00 UTC): updated 2026-10-26T16:53:27.95Z, which matches the publish (it also moves on Studio saves, so it only corroborates; it moved at 15:16:56 UTC on the video session's save). 0 playing, so no older server needed a restart.

## What changed for a player

- **Two new fair games:**
  - **the Tractor Pull**: three lanes. Hold to pedal, keep the rev needle in the green, three pulls of one, two and three pumpkins; a full pull reaches the bunting at 50 ft.
  - **Kite Hill's game**: pick an unlocked kite with the Look button, follow the wind's green band on the slider, ride the gusts.
- **The Fair Card at four holes**, for five games. Its prize still pays once a day: a card full at three on the release day never pays twice (FairRules.cardFull).
- **The extras:**
  - the cheer at the regatta (Fair_Cheer);
  - the ride on the hay trailer;
  - pennants on the owner's gate rail, with the pop;
  - the keepsake duckling after seven full homecomings;
  - the props' reactions (pat a cow, the pond ducks, the scarecrows' hats);
  - the regatta's graded judge, the growers' bows;
  - about 25 polish fixes.
- **The pictures:** the loading programme's Tractor Pull and Kite Hill photos (Portraits.Loading.Pull and .Kite, new uploads).
- **Fixed before release** (the capture run 255):
  - the pull's camera now holds the whole run on every screen (report 257);
  - the gate rail's flags and rosettes sit clear of the posts (report 258).
- **The world:** the pull lanes, the kite stand, rack and sign, Board_Pull, the RideSpot; Map 886 of 900 parts.
- **The code:**
  - 4 new scripts (TractorPullService, KiteService, TractorPull, KiteHill) and 31 changed (preflight-d51 against v796);
  - 15 remotes (Fair_Cheer new), each with a rate limit and server checks.
- **Unchanged:** purchases, products, prices and ids; one ProcessReceipt; no TextBox; the Minimal label holds; saves stay schema v4 (schema-guard hash caffd607e8eae291, unchanged since v751, so no new snapshot).

## Checks behind it

| Check | Result | Where |
|---|---|---|
| Reviews | 244, 245 (waves 1-2), 248, 249 (wave 3); every fix installed as the reviewers' exact edits | GM decisions 89-90 |
| Script gate | mirror-gate 0 findings at a33f84a | reports/last-gate.json |
| UI finisher | 58 visual changes, phones checked | reports/v2/250 |
| Structural test | 8 of 8, open and dark | reports/v2/251 |
| Drills | 40 of 41 run and passed; D25 retired | reports/v2/252, decision 91 |
| Play-through | Level completed yes: CardHoles 4, CardPrizeDay 20764, the prize once | reports/v2/253 |
| Blind play | PASS: the pull found from the world, two rounds to a result | reports/v2/256 |
| Capture run | 11 real game states; two fixes before release | reports/v2/255, 257, 258 |
| Fresh eyes | PASS: the loop and next goal clear, the card read right, no gambling look, no pay pressure | reports/v2/259 |
| Release check | 71 of 71 scripts as the mirror; world checks 23 of 23; census 886 | reports/v2/preflight-d51.txt |

## Rollback

- **The undo is Version History:** restore v796 (Drop 5). Saves stay schema v4 (schema-guard unchanged), so it is a clean undo, with no purchase or price change, as the delta (239) designed and the reviews checked.
- Restoring v855 is not useful: it is 5.1 with its switch off.

## Next

- **Drop 5.2 "the player's feel"**, from Aiden's play notes (reports/v2/260, the architect's delta):
  - Guess the Weight far more often;
  - a regatta that feels like a sprint;
  - climbing onto bales to sit;
  - waving back at the fair folk;
  - lantern faces that sit right;
  - the clarity polish from blind play and fresh eyes.
- The store description draft (drafts/store-description-drop5.txt) still waits for Aiden's OK.
