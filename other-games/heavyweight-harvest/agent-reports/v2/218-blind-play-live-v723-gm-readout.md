# Blind play 218: the Game Master's read-out (2026-10-22)

Build: live v723, Drop 4.1.4 (mirror 2748546).

Setup by the Game Master, in one Edit chunk at 22:30:53 UTC:
- DevPlayLock "GM blind-play 218";
- DevSeasonClock 1792772400 (Fri 23 Oct 16:20 UTC, the season's opening day);
- a fresh Memory profile, with no DevSeedJson and no helpers.

What the session saw:
- Studio drew 26 frames a second at the player's first Client chunk, at 1651x1153.
- The phone view was not used, because device-view-v2 refuses a view taller than 965 px. Aiden chose to run at the current size; the phone check rides Drop 5's phone text sweep.
- The blind player ran 30 rounds, about 14.5 minutes, and left the session running.
- The Game Master read both recorders and stopped play at 22:51 UTC.
- The next Edit call cleared DevSeasonClock and DevPlayLock and found no Dev* attribute, no ClientFx and 55 scripts.

## The track (Server `_G.BlindTrack`, 4,046 samples over 1,100.8 s)

| Time | Where | What |
|---|---|---|
| 0 s | (-44, -72), Patch 1's arrival point | TutorialStep 0 |
| 143.0 s | (-32, -52) | TutorialStep 1: planted |
| 153.7 s | (-32, -52) | TutorialStep 2: watered |
| 192.3 s | (-32, -52) | TutorialStep 3 and PumpkinsSold 1: the first weigh-in, 3 min 12 s in |
| 456.1 s | (-44, -11), the stall's south side | TutorialStep 4: the buy, 7 min 36 s in |
| 491.3 / 495.1 s | (-33, -56) | TutorialStep 5, then 6: the replant |
| 591.5 s | (-33, -56) | PumpkinsSold 2: the second weigh-in, 108 lbs, the Green ribbon |

- **Floors:** Patches 0-340 s; FairPaths, Hub and Terrain (the stall trip) 340-474 s; Patches 475-651 s; then FairPaths and Hub to the end.
- **End state:** Coins 424, Heaviest 108, PrizeTendDays 0 (the Prize Field was not reached), SeasonState Open.

## The screen (Client `_G.BlindHud`, 231 lines)

- **The programme:** at the recorder's first sample (0.5 s), LoadingPhase was already "Done" with ClosedBy "Ready", and the LoadingGui was gone.
  - The programme had closed by itself before the blind player looked, because the harness's first calls take 10-20 s.
  - So THE FIRST SCREEN could not be judged in this run.
- **The trail:**
  - Slot1;
  - SeedStall.CustomerMark at 196.7 s, right after the first weigh-in;
  - Patch1.Slot1 at 456.2 s, after the buy;
  - FestivalField.PrizeBeds.Bed1.TendAnchor at 572.5 s, after Show me.
- **The stall opened at 435.4 s**, StallGui.Stall visible: 238.7 s after the trail pointed there.
  - The player had walked to the stall's south side, judged from the picture, not to the CustomerMark.
  - It opened when the player stood at (-43.4, -11.3).
- **The goal chip:** FirstRibbon, then Ribbon (198.8 s), then Prize (597.8 s).
- **The growers' giants:** 5 drawn throughout, with the season Open on the dev clock.
- **Marmalade:** an outing every 75 s, through Rise, HopDown, Walk, Stop, HopUp, Loaf (the pet outings), Stretch, Settle and Seat. The player noticed him once.
- **Say hello:** TagHello was never shown. The player never stood near a person.
- **The weigh-off:**
  - Gathered 5 from 525 s, and HostCall at 545.3 s;
  - the player's second weigh at 591.5 s, inside the round;
  - HostRibbon and Fern's FernBest line at 593.8 s;
  - LastCheer Best, then Podium at 606.9 s, the boundary ceremony.
- **The coins:** the 108-lb weigh's +218 is 108 for the sale, 100 for the Green ribbon, and 10 for the weigh-off's thank-you (Contest.ThanksMinCoins).

## The blind findings, triaged

| Blind # | Ruling |
|---|---|
| #1 MEDIUM, the stall shows no prompt from its south side | **Known class: buglist #85** (the west side, blind 171), now seen from the south. The stall opens and offers E only on the CustomerMark's approach, but a player walking to the stall they can see reaches its side. #85 is widened to both sides; it is on Drop 5's polish list (world-builder and luau-scripter). |
| #2 LOW, "E Seed stall" only turns the camera | **Buglist #65.** It is on Drop 5's polish list. |
| #3 LOW, Pip's walk-up line clipped by the awning | **Buglist #33's class** (the keeper's bubbles clipped by the booth). Added to Drop 5's polish list. |
| #4 LOW, the RIBBON banner half off the left edge | **Designed motion, not a bug.** WeighIn's banners slide in from X -0.5 (BANNER_FROM_X, Drop 2 #7), and capture 27 caught it mid-slide. |
| #5 LOW, a blank white bubble at the bottom-left | **New, buglist #115.** The owner is to identify it (an engine chat bubble clamped off-screen, or an empty ActionBubble), then fix. |
| #6 LOW, the daily gift opening over the watering | **Buglist #73.** It is on Drop 5's polish list. |
| #7 LOW, the five-box restock chip has no label | **Buglist #87.** It is on Drop 5's polish list. |
| #8 LOW, 73 lbs on the scale against 76 on the board | **Designed, not a bug.** The ScaleCount overlay counts up at a fixed speed (WeighIn), and capture 8 caught it at 73 on the way to 76. The sale paid 76 coins for 76 lbs. |
| The goal chip does nothing when tapped | **Buglist #31.** It is on Drop 5's polish list. |
| Stock moved on cards not bought | **Designed:** the cart's restock arrived while the panel was open (the header showed the cart rolling in). |

**Informational:**
- Say hello was never discovered: Pumpkin Play's errands intro brings the host to the player's gate.
- The Prize Field was not reached: the trail pointed there at 9.5 minutes, and the time box ended on the way.
- "None looked like a real player."
- "Would you come back: Yes."

## Verdict

- **No HIGH.** The core loop was found through the world: the first weigh-in came at 3 min 12 s, and the first ribbon at 9 min 52 s.
- The main friction is the stall's side approach (about 4 minutes).
- The live build plays clean on its opening day: no game-script error.
- Nothing in the place was changed by the run.
