# Blind play, Drop 3: the Game Master's read of the server and the recorder (2026-10-14)

- **Report:** reports/v2/93-blind-play-drop3.md (computer-player, blind).
- **Session:** Studio 73b7c827-a7bd-4eeb-b16d-89d18dce8cca, the Drop 3 layout applied (decision 49), a new Memory profile.
- **When:** the play session was left running for this read, and the Game Master stopped it afterwards (get_studio_state: Edit).

## Server, read at the end (serverNow 1791995418.7)

DataState Ready, PatchIndex 1, **TutorialStep 6**, **PumpkinsSold 2**, Coins 295, Heaviest 81, ContestEntered 1 (the weigh-off's +10 thank-you, report 93 #2), ContestEntryLbs 0, GiftReady false; Layout "Drop3".

Console: only the designed Studio-only "PlayerData: mode Memory" line, plus two lines from the MCP mouse tool's own script (TestAutomationUtils, "hits CoreGUI"). No game error or warning.

## The recorder (_G.BlindTrack, 3,407 samples at 0.27 s, 0-928 s)

- **TutorialStep timeline:** 0 → 1 at 82.3 s (plant) → 2 at 93.8 s (water) → 3 at 124.6 s (weigh) → 4 at 228.4 s (buy) → 5 at 269.3 s (replant) → 6 at 273.3 s.
- **First trip from Patch1's gate to the stall after the weigh-in: 3.0 s.**
  - The last sample inside the patch is 198.10 s at (−41.5, −50.3). The character then crossed the gate line and the north walk, cut over the lawn ring west of the green (three Terrain samples, 0.75 s) and stood at (−41.3, −13.4) at 201.10 s.
  - That spot is the stall's north side, 14.8 studs from CustomerMark, inside the shop prompt's range, and E opened the shop there (report 93 R10).
  - The pass line is 2x A6 = 6 s. **PASS** (arrival read as reaching the stall where E works; it never stood within 8 studs of CustomerMark).
- **Off the core floors (Hub, Patches, FairPaths) for more than 20 s:**
  - 441-490 s (49 s): Terrain in the east stubble field at about (119.5, −8). The agent walked there on purpose to look at "a big open sand yard" (R20-21).
  - 494-521 s (27 s): on top of HedgeStrip_23 at (24.1, −90), which the ray reads as "none" (R22).
  - 522-928 s: Terrain at the farm edge, (3.5, −100) and then (−15.5, −103). Up to about 690 s this is R23-R27; after that it is idle, because the session was left running for this read.
- **The architecture's "lost" rule** (never off the core floors for more than 20 s) fails as written. The round log shows each off-core stretch was deliberate exploring of what the world showed (the sand field, the hedge, the farm), not a player who could not find the way. The Game Master judges it: **not lost** (decision 54).
- **Where it went beyond the patch:** the stall, the stage (33, −8.6) at 383-440 s, the east field (119.5, −8.1), across Patch3 to the hedge top, then the farm edge. Farthest from the green's centre: about 120 studs.
