# First-session diary: Giant Pumpkin Weigh-Off v1 (live v39), as a new player

Game Master, 2026-10-11 17:05-17:12 ET. Step 1 of the v2 run (`prompts/v2-player-first.md`).

## How this was captured

- **Build:** Studio place 94361761899405 at place version 39. All 14 scripts matched `src-mirror/` (commit `db7a338`, the
  published build) by bytes and djb2 before play started: 0 mismatches.
- **Player:** a fresh Memory profile (no `DevDataMode`), so the save is empty, like a first-time player. The avatar is
  Aiden's.
- **Device sizes:** emulated inside a live play session by `tools/device-view.luau`.
  - The live GUI is reparented into an 844x390 frame (phone landscape) or a 1920x1080 frame (desktop), scaled by a
    UIScale.
  - The camera FOV is widened so the frame shows the device's own view. Billboards are resized to the device's
    relative size.
  - The phone frame ghosts in the Roblox top bar, the thumbstick zone and the jump button.
  - Frames were cropped by `tools/crop-device.py`.
- **Limits:**
  - ProximityPrompts keep their desktop look; on a phone they become tap buttons.
  - Sound was checked by instance count, not by ear.
  - Times are from one run, rounded.
- **Frames:** `reports/v2/first-session/NN-<moment>-<device>.png`, 18 in all.

## Measured facts

| Fact | Value |
|---|---|
| Sound objects in the place (server, play) | **0**. `Balance.Audio.HarvestChimeId = 0`, so even the one planned chime is silent. |
| NPCs (non-player Humanoids) | **0** |
| Player's distance from the scale during their own first weigh-in | **75 studs**: the weigh-in is off-screen |
| Patches with an owner in a solo server | 1 of 6. The other 5 are empty soil and blank cream signs. |
| First harvest | 81 lbs, +81 coins, about 30 s after planting |
| Tutorial complete (step 6) | about 70 s after the first frame |
| Come-back cue | 600 s (`Ui.ComeBackCueSeconds`): only a player who stays 10 minutes sees one |

## Second by second

| t | What the player sees and hears | Frame | Where it hurts |
|---|---|---|---|
| 0 s | The character stands at its own patch gate. The camera sits behind it and the **gate post and a lantern fill the middle of the screen**. Two blank cream boards (the backs of the owner sign and a price sign) fill the right. HUD: "0" coins and "1" seed top-left; four brown menu buttons down the right (Shop, Index, Gift, Store); a gold pill **"Plant 🌱"** across the bottom; an arrow and "Plant" float over the character. Silence. | 01 phone, 01 desktop | The first view is a post. On a phone the **Store button sits under the jump button**, and the thumbstick zone covers the patch. The instruction is a text pill, not the world. |
| ~5 s | A few steps toward slot 1 change nothing: the post stays in view. The plot that should glow is hidden behind the character. | 02 | The glowing slot, the one world cue, is out of sight. |
| ~8 s | Tap Plant: a modal **"Plant in slot 1 🌱"** covers about 70% of the screen to offer one choice, "Patch Pumpkin · x1 · [Plant]". No picture. | 03 | A full-screen menu for a one-tap action. "Slot 1" is an engine word. No crop art. |
| ~10 s | Tap Plant: the modal closes and the seed count drops 1 → 0. **No sound, no sprout pop in view** (the sprout is behind the character). The pill becomes "Water 💧". | 04 | The first action answers with a number change in a corner. |
| ~13 s | Water: the tag jumps 34 → 66 lbs, readable only after turning the camera. **No splash, no sound.** The cue disappears. | 05 | Nothing answers back. For the next ~20 s nothing says what is happening or why to wait. |
| ~40 s | Ripe: the bar turns green; a **large arrow** and the pill "Harvest 🎃" appear. The arrow covers the pumpkin and its weight tag. | 06 | The arrow hides the thing that should be the star. |
| ~42 s | Harvest: the pumpkin **vanishes from the plot**. It flies to the stage 75 studs away, which the player never sees. A text card reads "81 lbs! / Patch Pumpkin / +81 🟡" for 4 s with a few square confetti bits. Coins jump 0 → 81 with no count-up and no sound. The pill becomes "Buy a seed at the stall 🌱" and the Shop button pulses. | 07, 08, 09 | **The game's title moment, the weigh-in, happens off-screen.** The result is a menu card. |
| ~50 s | Walk to the stall (about 6 s): a "SEEDS 🌱" sign, a big arrow over the counter, a "Seed Stall / Shop" prompt. No keeper, nothing on the counter. | 10 | An unattended booth. The arrow again covers the object. |
| ~57 s | The stall panel: two text rows ("Patch Pumpkin 20 🟡 x6 left [Buy]", "Jarrahdale 🌙 3,000 x1 left [Buy]") and a corner clock "Next delivery 0:03". | 11 | No pictures. "x6 left" and the m:ss clock are system words. A thumbstick ghost overlaps the row text. |
| ~60 s | Buy: coins 81 → 61, seeds 0 → 1. Meanwhile the window rolled over and the list changed under the finger (Jarrahdale became Sugar Pie; the clock now reads 4:47). | 12 | No buy feedback. The restock is a silent swap, not a delivery. |
| ~70 s | Walk back and replant. Four seconds later a toast "Pumpkins keep growing while you're away 🌙" shows at the top for 4 s. The tutorial is done. | 13 | The one hook ("it grows while you're away") passes as a 4 s toast. |
| after ~75 s | No goal on screen. The Index and Gift buttons pulse. The only sign in view reads **"3,000"** (slot 3). Slot 2's "300" sign is on the far side of the patch. | 13 | **Nothing to aim for.** The real next goal (slot 2 at 300) is not where the player is looking. |
| menus | Gift: seven text tiles and "Collect Day 1 🎁", found only by pressing a pulsing button. Index: "Index 3%" and a grid of small recoloured models; the Frosted, Golden and Moonlit columns look identical for every crop. Store: rows with "Watering adds +120 s". | 14, 15, 16 | Engine words ("+120 s", "3%"). The gift hides behind a button. The Index's cells don't look different, so it isn't a collection. |
| fair | The square: the scale display still reads "Partydude896 81 lbs"; the Fair Records board is small text on a far wall. No people, no sound, no movement. | 17 | **An empty fair.** |
| neighbours | Unclaimed patches: bare soil, a row of blank cream signs, "Welcome 🌱". | 18 | Five of six patches look abandoned in a solo server. |

## Against the four problems

1. **The UI was built for the agents.** Every step is a text pill or a centred modal row: "Plant in slot 1", "x6 left",
   "Next delivery 0:03", "Index 3%", "+120 s". Arrows cover the pumpkin and the stall. Four menu buttons stay on screen
   all session, one under the phone jump button. The harvest result is a card over the plot while the weigh-in plays
   75 studs away.
2. **No sound, motion or feel.** The session is completely silent: 0 Sound instances. Planting, watering, buying and
   harvesting change numbers with no pop, splash, count-up or chime. The motion that exists is the pumpkin's stepped
   growth (one size step per 5 s tick), UI stroke pulses and the harvest flight, which nobody sees.
3. **Nothing to aim for.** The guide ends at about 70 s and nothing replaces it. The next real goal (slot 2, 300 coins)
   is off-screen, and the price in view is 3,000. Records, the Index and the gift hide behind buttons. The only
   come-back beat appears after 10 minutes.
4. **An empty fair.** No people, no sound, no ambient motion. The square holds a stale scale display. Five empty
   patches with blank signs read as abandoned. The first view shows the backs of signs.

## Phone-specific

- The **Store button overlaps the jump button** (bottom-right). On a real phone, tapping Store risks a jump, and the
  jump button hides the Store label.
- The thumbstick zone (bottom-left) covers the left edge of panel rows and the near half of the patch.
- HUD pills and panel text are readable at 844x390. The problems are layout and meaning, not font size.

## What the 10 s / 60 s / 5 min test says today

- **10 s:** the player can follow the pill ("Plant 🌱"), but only by reading it. The world doesn't show what to do: the
  glow is hidden and the post blocks the view. FAIL against "knows what to do without reading".
- **60 s:** harvested once, yes. Felt it, no: it was silent, the pumpkin vanished and the weigh-in was off-screen. FAIL.
- **5 min:** no goal on screen and nothing to come back for unless the player opens the Index or waits 10 minutes.
  FAIL.
