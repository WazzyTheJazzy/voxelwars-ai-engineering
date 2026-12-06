# Giant Pumpkin Weigh-Off v2 Drop 4.1 "The fair comes alive": release record

Status: **live since 2026-10-17 15:35:32 UTC (place version 570),** published by Aiden.
- v570 is the reviewed, boot-checked build. Its scripts equal the mirror at e925dcb (review 177 PASS, boot check 178 PASS).
- It went out right after boot check 178's final sweep: about a minute before the board's v4 and two minutes before the second preflight.
- Nothing wrote to Studio between that sweep and the preflight, so the preflight (reports/v2/preflight-d41-2.txt) describes v570's state.

## Proof of what is live

- Creator Hub's published-versions list (`develop.roblox.com/v1/assets/94361761899405/published-versions`, read in Aiden's Chrome with his OK, 2026-10-17): **v570, 2026-10-17T15:35:32.271Z, isEqualToCurrentPublishedVersion true.**
- v570's place file (assetdelivery v2), read for its chunk headers only:
  - 1,552,595 bytes in 2,660 chunks: SSTR 1, INST 124, PROP 2,533, PRNT 1, END.
  - The script Source property chunks match the reviewed mirror at e925dcb to the byte:

    | Class | Predicted | Found in v570 |
    |---|---|---|
    | ModuleScript Source | 15 + 4 × 50 + 1,188,625 = 1,188,840 | 1,188,840 |
    | Script Source (Main) | 15 + 4 + 15,885 = 15,904 | 15,904 |
    | LocalScript Source (FairClient, LoadingScreen) | 15 + 4 × 2 + 59,242 = 59,265 | 59,265 |

  - The same prediction for 913f539 gives 961,108, 15,904 and 10,169, the sizes measured in v361, so the method still holds.
  - The two AgentHelpers modules would have added 2 ModuleScripts and 15,303 bytes of source, so no test tooling shipped.
- The public games API's `updated` reads 2026-10-17T15:35:32.315Z (corroboration only). It shows 0 playing, 0 visits and no public server, so no restart was needed.

## Two earlier publishes the same day, found in the same list

- **v543, 2026-10-17 11:17:03 UTC (07:17 Aiden's time):** the 4.1 build at a95dda4.
  - It was reviewed and preflighted at the time (reports/v2/preflight-d41.txt), and went out during that first preflight, about when the helpers came out. That is the pattern of Drop 4's v361.
  - Its chunk table differs from v570's only in the LocalScript and ModuleScript Source chunks: 54,218 and 1,187,352, a95dda4's predicted sizes. The world is unchanged.
  - It carried the loading screen that Aiden reported leaving in under a second. It was live for 3 h 46 min.
- **v565, 2026-10-17 15:03:19 UTC (11:03):** published during fix 7c, after Studio's crash and reopen (decision 51).
  - Its three script Source chunks equal e925dcb's.
  - Its chunk table differs from v570's by one more instance of one class: an INST chunk 4 bytes longer, that class's ten PROP chunks 1 to 28 bytes longer, and PRNT 8 bytes longer.
  - The sizes fit the stale StringValue lock DevPlayLock (a Name of 11 characters, a Value "luau-scripter <unix time>" of 24) that the scripter cleared after the reopen.
  - On a live server it is inert: no script reads it, and ServerStorage does not replicate.
  - No dev-clock attribute was in it (no other class's chunks differ). The dev clock is Studio-only in any case: SeasonService's readDevClock clears SeasonClockOffset at every live start.
  - It was live for 32 min.
- v570 replaced both, with 0 visits and no public server. Nothing needs repair.

## What changed for a player (Aiden's request and picks, 2026-10-16 and 2026-10-17)

- **People walk the fair.**
  - A family strolls the paths and stops at the stall and at your patch.
  - Rosie and Bert walk out to the field and back, and a regular reads the records board.
  - Up to six walk at once, and nobody blocks you.
  - Walkers turn their heads to you, and a standing person turns to you and waves.
- **You can say hello.** Near a person the action button shows Say hello: press it, or tap the person, for a line of their own.
- **The fair gathers for the weigh-off.** At the bell five people walk to the stage, stand on their marks, cheer the winners, then wander off.
- **The growers grow too.**
  - Fern, Theo, Rosie, Bert and Mabel each grow a giant in a free Prize bed, with their own sign, and tend it at set hours.
  - In Halloween week the giants wear lantern faces and the growers wear costume hats.
  - None of them is a fake player: name boards, never in the player list or on a board, and only on each player's own screen.
- **A programme while the fair loads,** "Today at the fair", following the calendar and never showing a price.
  - After Aiden's test it stays up at least 6 seconds and until the world's downloads go quiet (at most 3 seconds more).
  - Then it fades out over 3 seconds while input already passes through (Aiden's pick, "6 s plus a slow 3-s fade").
  - The cap is 15 seconds plus the fade, and Skip works after 1 second.
- **A live bug fixed:** after a new player's best weigh-in the host walked to their gate and waved in silence (buglist #84, live since Drop 4).
- Client only. The server is byte-identical to 913f539, no remote is new, saves stay schema v3, and nothing touches purchases, ids or prices.

## Gates

| Gate | Result | Evidence |
|---|---|---|
| Code review | 10 reviews to PASS: the build, the SHOULDs, then eight fix-round re-checks | reports/v2/147, 150, 153, 157, 161, 163, 166, 170, 175, 177 |
| Mirror gate | PASS, 0 findings, on every round; schema v3 63511b45536c0867 unchanged | gate-d41-*.json, the last gate-d41-fix7c.json |
| Structural playtest | 8 of 8 (report 154, re-check 164) | reports/v2/154, 164 |
| Boot checks | 176 NEEDS FIXES (the arrival still building after the screen, fixed by 7c); 178 PASS | reports/v2/176, 178 |
| Walkthroughs | 4.1 completed (167); Drop 4 re-run completed (168) | reports/v2/167, 168 |
| Blind player | PASS: found the loop | reports/v2/171 |
| Fresh eyes | PASS | reports/v2/172, 173 |
| Preflight | EQUAL: 53 of 53 scripts at e925dcb, the world as built | reports/v2/preflight-d41-2.txt (the first run, at a95dda4: preflight-d41.txt) |
| Before/after board | v5, ready (private) | https://claude.ai/artifact/JUXwNC9moKVJ1TkogiZkSc, art/review-drop4-1, tools/review/content-drop4-1.json |

## Data

- **Schema v3, unchanged.** Foreman's schema-snapshot for v570 at e925dcb wrote nothing: "v3 63511b45536c0867 is already the baseline (stage v361)".
- **The undo is a clean Version History restore of v361:** no saved data, purchase, price or server code changed.
- **Unchanged:** product and pass ids, prices, ProcessReceipt and its ledger.

## Known and carried

- **#92 (LOW):** on a computer the far right's trees and corn fill in during the first seconds after the curtain. That is the engine building the map's 530 unions. The levers are a longer Loading.FadeSeconds (Aiden's call) or a world pass on the unions.
- **#64 (MEDIUM, pre-existing since Drop 3):** the six Hub rigs' torsos collide, as in v361. The engine re-enables them on load, so 4.1's Edit-time fix could not hold. The fix is a runtime one, in a later drop.
- **The follow-ups:** #89 (the top bar over names on phones) first, then #85-#88, #90, #91 and #93.

## After the release

- Restart servers: not needed. There was no public server, and the game shows 0 playing and 0 visits.
- The season opens by itself on Fri 23 Oct at 16:00 UTC (12:00 PM Aiden's time).
- **Next:**
  - the phone top-bar follow-up (#89);
  - the storybook cast refresh Aiden picked for the ads;
  - Drop 4's build 2 (the Hall of Fame and the finale ceremony, by Fri 20 Nov);
  - Drop 5 "the fair's games" (planned Thu 5 Nov).
