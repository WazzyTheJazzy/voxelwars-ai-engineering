# Heavyweight Harvest (Giant Pumpkin v2) Drop 5.2 step one (R-A): release record

Status: **published by Aiden on 2026-10-26** ("gotcha. I published."). The public games API's `updated` reads **19:34:18 UTC**. The version number is not read yet: it needs his Chrome.

## What went out

- **F1, the lantern faces sit on the pumpkin.**
  - Twelve surface unions with FaceFit "Surface" (world/d52-01, report 263).
  - SeasonService and GrowerBeds keep the plain face under each union as body-coloured FaceFill (report 261).
  - The old d4-31 unions are parked in ServerStorage.Undo52 for an in-place undo.
- **B1, the sit** (PropLife, reports 262 and 266):
  - It walks to the seat's front, hops and sits.
  - A heading more than 60 degrees off the aim lets the seat go (Prop.SitKeepDot 0.5).
- **M0, the 5.2 switch:** DROP52_ENABLED false. Everything else in 5.2 is dark.
- Scripts: Balance, Content, SeasonService, GrowerBeds and PropLife changed against v867. Saves stay schema v4. No remote, purchase or id change.

## Why the build is the reviewed one

- The public update (19:34:18 UTC) came about 1.5 min after scripter 266's play session cleared its attributes (19:32:51), and after the steer fix's install (19:23:20).
- No script changed after that. Review 267 passed with no code change. The release clean-up (cleanup-d52a, about 20:14) asserted the reviewed bytes and wrote nothing. The preflight (reports/v2/preflight-d52a.txt, about 20:15) read the same build: 71 of 71 equal to mirror 7834d1d.
- The only later Studio writes were the board capture's Dev attributes (20:11:58 to 20:13, cleared), and there was no later public update.

## Still to prove (next session, with Aiden's OK in his Chrome)

- Read published-versions for 94361761899405: the version at 2026-10-26 about 19:34 UTC, and whether it is current.
- Match the place file's Source PROP chunks to the mirror's predictions:

  | Class | Expected (mirror 7834d1d) |
  |---|---|
  | ModuleScript Source (68) | 15 + 4 x 68 + 2,098,111 = 2,098,398 |
  | LocalScript Source (2) | 15 + 4 x 2 + 66,475 = 66,498 |
  | Script Source (Main) | 15 + 4 + 27,849 = 27,868 |

## Checks behind it

Reviews 264 and 267 PASS; drills 265 at 20 of 21, with D43.3 fixed by 266 and re-drilled; the faces proof world/d52-02 PASS; mirror-gate 0 findings; preflight-d52a; board https://claude.ai/artifact/8m1JSd7LxnYLighe4n9BAN.

## Rollback

Restore v867 in Version History; saves are unchanged. In Studio: world/d52-01 (MODE "undo"), then the w1d, w1c and w1a undo chunks in that order.
