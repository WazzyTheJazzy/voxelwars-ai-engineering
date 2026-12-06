# Game Master — bug #14 / #10 reproduction after the M1 fix round (cycle 4)

Build Order "M1 fix round" step 4, run by the Game Master before computer-player round 3.
Studio be87d6ba-5fed-4ac1-bb26-b39699f84a8d (HOLD FAST), one play session, player Partydude896.
Build: the reviewed round-5 scripts (mirror 2026-09-25T18:30:00Z), the world-builder's collision groups.

## Transport used (disclosed)
- Boarding: `AgentControl.teleport` to ship-local (3, 12, 24) at the berth (fallback; boarding itself
  was already verified by computer-player rounds 1-2 and is not what this checks).
- Helm: the real `HelmPedestal.HelmPrompt` (`InputHoldBegin`/`InputHoldEnd` on the Client).
- Helm commands: `Remotes.Helm_Command` fired from the Client with `Content.HelmCommandIndex`,
  exactly as the HelmPanel buttons do.
- Deck walks: `Humanoid:MoveTo(point, HullRoot)` from the Client (the Under-way walk transport).

## Results
| Check | Expected | Seen | Verdict |
|---|---|---|---|
| Collision groups at run time | Server "Characters", Client "LocalCharacter" | root `Characters` (Server), `LocalCharacter` (Client) | PASS |
| Helm exit #1, under way at 12 studs/s (LeaveHelm) | client local x 3 ± 1, y 11..12.5, z 24..30.5; standing | (3.06, 11.64, 27.30), Running, 0.01 stud drift over 3 s; AboardShipId held | PASS (bug #10) |
| Helm exit #2, under way | same | (2.78, 11.63, 27.39) | PASS |
| Helm exit #3, anchored | the exit point | (3.00, 11.64, 29.50) exactly | PASS |
| Stand at the stern lantern (0, 11, 30.5) under way, 10 s | hull speed 12 ± 1.5; AboardShipId set at every read | 11 reads: hull 12.00 studs/s every read; AboardShipId set 11/11; Server copy at local z 33.8-34.0 (4.2 studs aft, outside the raw AboardVolume, inside stern geometry) — no push | PASS (bug #14) |
| Same spot, anchored, 10 s | hull horizontal speed < 1 | max 0.01 studs/s; hull moved 0.01 studs in 10 s (before the fix: ~200 studs in 10 s at Speed 0) | PASS (bug #14) |
| Measured Speed (bug #13) | a pinned ship reads ~0 | pinned on FinishGate buoy (-50,-600) with sails set: 0.0; moored 0.006; under way 12.0 | PASS |
| Console | no errors, no "helm exit timed out" | only the disclosed AgentControl teleport line | PASS |

## Notes
- The first under-way standing sample was void: a port turn I gave to clear Gate3's buoy put the bow on
  the FinishGate buoy at (-50,-600) — a designed pin (P51), not a push. It was repeated on a clear line
  (x -212, heading about -2°, z -419 → -689).
- The steering chunk ("aim") did not converge in 50 s from the pinned position: Gate3 lay inside the
  ship's turning circle (radius ~115 studs at 12 studs/s, ~6°/s), so full rudder orbits it. Recoveries 0
  (the turn itself freed the bow). Not a game bug; a transport limitation to watch in round 3 (step 10's
  "gate" mode starts from the step-7 anchorage, which can put a gate behind and close).
- Studio stopped and confirmed in Edit afterwards.

VERDICT: bug #14 and bug #10 fixed in play; bug #13 confirmed.
