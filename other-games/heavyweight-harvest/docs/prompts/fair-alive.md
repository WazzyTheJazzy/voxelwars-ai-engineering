# Brief: the fair comes alive (Game Master, 2026-10-16)

## Aiden's request (verbatim, 2026-10-16, with a screenshot from the live game: Patch 1 at about 1,867 lbs heaviest, 550,215 coins, "Weigh-off in 6:49")

> let's add some interaction and liveliness with the NPCs. If someone is playing by themselves it feels calm in the environment but there is no sense of population. We also are starting to have a ton of assets loading in as the player loads in. Can we have some kind of loading screen showcasing each different ride/event?

## What this asks for

**1. A sense of population when you play alone.**
- The fair today has six named characters (`Workspace.Map.Hub.People`):
  - the Host;
  - the Keeper at the stall;
  - Fairgoers 1-4, who stand and turn.
- The countryside has its own movers: cows, the tractor, scarecrows (Client.FairLife and Client.CountrysideLife, all client-side).
- The growers Mabel, Theo and Fern exist as names on the podium and the race boards.
- Servers hold 6 players, and with 0 visits so far most early servers are solo. Fresh eyes (reports/v2/134) said "the Prize Pumpkin Field is rows of fenced, empty brown beds with one pumpkin in them", and that the podium rivals "look like computer characters ... there is no one real to beat".
- Aiden wants interaction and liveliness, not only more bodies: characters who notice you, answer, go about their day, and react to what happens at the fair.

**2. A loading screen that showcases each ride and event.**
- New players see the world pop in as its assets load: about 827 map parts, Terrain, voxel unions, 170+ image ids and the sounds.
- A loading screen should cover that, and use the time to show what is on at the fair:
  - today's season events: the Prize Pumpkin Season, this week's variety and race, the fair evenings, Halloween week's Lantern Nights, the Grand Weigh-Off on Sat 28 Nov;
  - from Drop 5, the rides and games: the Pumpkin Regatta, the Tractor Pull, Kite Hill, Guess the Weight, Lost Ducklings.

## Constraints (unchanged, live game)

- **A live public game.** Drop 4 (schema v3) went live on 2026-10-16. Never publish work in progress (Alt+P is Aiden's). Keep saves compatible; this should need no schema change. Leave purchases and ids alone, and keep the Minimal label.
- **Kid safety:**
  - characters speak only fixed lines, never player text;
  - no fear;
  - no gambling look;
  - no urgency beside a Robux price.
- **Performance, mobile first** (844x390 and 667x375):
  - client-local NPCs and their animation within a budget the architect sets;
  - the server untouched by ambient life;
  - the loading screen must never trap a player (a skip, and a hard time cap).
- **The world's conventions:** reserved names, decor that collides, the weigh-in camera cone, the Trail's no-jump corridors (architecture-v2-drop3 B5, drop4 decisions 25-26).
- **The timeline:**
  - The season opens Fri 23 Oct 16:00 UTC, when the ads would start (Aiden's spend).
  - Drop 5 "the fair's games" is planned for Thu 5 Nov (architecture-v2-drop5.md).
  - Which release carries this work is Aiden's call.
