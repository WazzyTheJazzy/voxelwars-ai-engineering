# VoxelWars audio measure

Slice 4, 2026-11-05. Studio build 0.746, Play session, Client, one take of each of the 70 rows and 124 alternates (194 sounds).
Each sound was played once at its row's speed by AudioProbe's `MeasureStart`, and `Sound.PlaybackLoudness` was read every frame.

**This says whether a sound is there and how it is shaped. It cannot say whether a sound is any good. Nobody has heard these.**

## Does the reading work here

Yes, with three limits found by controls:

| Control | Result |
|---|---|
| A bad id (`rbxassetid://1`), parented | never loads, no reading at all |
| A known loud row (Victory) | peak 471 of 1000 |
| The low end | BlockBreakGrass's pick reads .85 across the whole file, so the reading does go near 0 on a real file |
| Same file at Volume 1 / .25 / 0 | 49.6 / 49.6 / 70.7 |
| Same file in a SoundGroup at Volume 0 | 101 |

1. **PlaybackLoudness does not follow Volume or the group.** It reads the file. So it cannot prove a mute, and `peak` below is the file's level. `peak x vol` multiplies in the row's Volume, which is the nearest thing to a heard level, and ignores the group and roll-off.
2. **It is noisy.** One file read 49.6, 70.7, 87.2 and 101 in four plays, because a short sound's top falls between frames. Treat anything under about 2x as no difference.
3. **Onset has a floor.** The first rows were read at Studio's throttled 26 fps (a frame is .038 s), and most read .077, two frames. From BlockPlaceStone on the frame was .017 s, and I do not know why it changed. So at the start .115 is one frame over the floor. I flag over .08 as you asked, and mark .15 and up as strong; only those are worth believing on their own.

## What the Game Master did with this (2026-11-05)

Six rows changed pick, on this table's evidence: **BowRelease** to `9126013382`, **BlockBreakGrass** to `9114515257`, **BlockBreakDirt** to `9114083260`, **LandHard** to `9113481839`, **ArrowHitBlock** to `9118598469`, **BlockPlaceStone** to `9118616114`. Each old pick moved into the alternate slot it swapped with, so the sound board still offers it. The table below is the measure as it was taken, so it shows the old picks as `pick`.

Spot check in a play session after the swap, reading a plain Sound with no group, each row's speed, and its StopAfter window: BowRelease new 188.6, control (the old pick) 0.0; BlockBreakGrass 198.5; BlockBreakDirt 46.7; LandHard 102.0; ArrowHitBlock 188.8; BlockPlaceStone 110.9. First signal .04 s or sooner on each new pick. C104 loaded all rows, with only its bad-id control failing.

StepWood1, StepWood2 and StepSand2 were not swapped. Their alternates are a robot footstep that may clank, or would break the pair, so those wait for Aiden's ears. **None of this says any of them sound right.**

## What I would swap (the scripter's suggestions, as written before the swaps above)

| Row | Why | Would take | Its reading |
|---|---|---|---|
| BowRelease | First signal at .854 s, and StopAfter .7 at speed 1.1 fades it at .636 s. **As configured it should be silent in play.** C108 proved the row starts on the cue, not that anything is heard. A1 has the same problem. | A2 `rbxassetid://9126013382` | peak 223, onset 0.115, falls 0.388; flags: slow onset |
| BlockBreakGrass | Peak .85 of 1000 across the file: silent for practical purposes. A1 is 2.4, also near silent. | A2 `rbxassetid://9114515257` | peak 183, onset 0.077, falls 0.738; flags: long tail 0.52 |
| BlockBreakDirt | First signal at .31 s on a block break. | A1 `rbxassetid://9114083260` | peak 50, onset 0.076, falls 0.543; flags: long tail 0.54 |
| LandHard | First signal at .193 s. | A1 `rbxassetid://9113481839` | peak 102, onset 0.077, falls 0.582 |
| ArrowHitBlock | Peak 11, a twentieth of the other impact rows. | A2 `rbxassetid://9118598469` | peak 267, onset 0.076, falls 0.310 |
| BlockPlaceStone | Peak 605: thirteen times the other place rows at their volumes. In a bridge of Clay this would stand out. | A1 `rbxassetid://9118616114` | peak 32, onset 0.067, falls 0.467 |
| StepWood1 | Peak 30 against about 200 for most steps, and StopAfter cuts it at .278. | A1 `rbxassetid://9125816969` | peak 210, onset 0.077, falls 0.466 |
| StepWood2 | Peak 21, same as StepWood1. | A1 `rbxassetid://9125817599` | peak 203, onset 0.076, falls 0.426 |
| StepSand2 | Its peak at .388 s falls after StopAfter's .304 s, and it reads a fifth of the family. | A1 `rbxassetid://9125965053` | peak 138, onset 0.077, falls 0.699 |

**Read directly, through the real row.** Playing the row through AudioMix, with its own StopAfter, and reading the live voice: BowRelease peak 0.00, 0.00, 0.00 in three plays, stopped at .76 s. BlockBreakGrass peak .83, .83, .81. The control on the same method, BlockBreakDirt, peak 106. So a bow shot makes no release sound today, and a grass block's break is close to silent. Those are measured facts about the reading, not about ears, but I would not wait for ears on BowRelease.

Listen before believing these, in this order: BowRelease, BlockBreakGrass, BlockPlaceStone, the wood and sand steps. If BowRelease A2 sounds wrong for a bow (the kit calls it a sword swish), the other way is to drop the row's StopAfter or trim the start, which needs an uploaded cut.

No clean alternate, so listen: **Jump** (pick onset .155; A2 `rbxassetid://9113534108` onset .077 but a different kind of sound), **BlockMineSand** (pick peak 4.4; A1 peak 15.7 with its peak cut), **StepSand1** (quiet; A1 is the same file as StepSand2's A1), **BlockMineWood**.

Hurt and Death's picks and first alternates all read 525 at the same shape: the kit points both rows at the same engine file. That is the kit's choice, and only worth saying because Aiden will hear it.

## Flags, how they were set

These numbers are mine, not the brief's, except onset .08.

- `silent`: never above 1 of 1000, or peak under 3.
- `silent in play`: first signal after the row's StopAfter fades it.
- `peak cut`: the loudest moment comes after StopAfter.
- `slow onset`: first signal over 0.08 s on steps, swings, hits, blocks, UI and other quick rows; `(strong)` from 0.15 s.
- `loud xN` / `quiet xN`: `peak x vol` over 3x or under 1/3 of the median of the family's picks. Families are by prefix (Step, BlockPlace, BlockBreak, BlockMine, Swing, Hit and ArrowHit, Ui, Equip, Land, Character).
- `long tail N`: what is heard (to the signal's fall, or StopAfter if sooner) over 4x the gap and over 0.5 s.

Columns: `cut` is StopAfter / speed, `falls` is when the signal last read above 1. Long files were read for at most 3 s.

## The table

| Row | Sound | Id | Secs | Vol | Peak | Peak x vol | Onset | Top at | Falls | Cut | Gap | Flags |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| MusicHub | pick | `1840449775` | 159.74 | 0.45 | 20.1 | 9.1 | 0.582 | 1.671 | 3.032 | - | 0.00 |  |
| MusicHub | A1 | `1839388492` | 96.75 | 0.45 | 522.6 | 235.2 | 0.038 | 0.271 | 3.032 | - | 0.00 |  |
| MusicHub | A2 | `9045766377` | 152.22 | 0.45 | 83.8 | 37.7 | 0.232 | 2.099 | 3.032 | - | 0.00 |  |
| MusicHub | A3 | `80175683173365` | 105.48 | 0.45 | 182.1 | 81.9 | 0.077 | 0.116 | 3.032 | - | 0.00 |  |
| MusicMatch | pick | `1842314686` | 149.89 | 0.38 | 123.5 | 46.9 | 0.271 | 0.349 | 3.032 | - | 0.00 |  |
| MusicMatch | A1 | `1840939562` | 207.07 | 0.38 | 57.9 | 22.0 | 0.777 | 2.215 | 3.032 | - | 0.00 |  |
| MusicMatch | A2 | `1840445372` | 123.90 | 0.38 | 80.6 | 30.6 | 0.271 | 2.877 | 3.032 | - | 0.00 |  |
| MusicMatch | A3 | `88606749349996` | 111.33 | 0.38 | 30.7 | 11.6 | 0.077 | 0.193 | 3.032 | - | 0.00 |  |
| AmbWind | pick | `9116258071` | 75.77 | 0.35 | 7.7 | 2.7 | 0.193 | 2.954 | 3.032 | - | 0.00 |  |
| AmbWind | A1 | `9116258282` | 87.38 | 0.35 | 6.4 | 2.3 | 0.038 | 0.038 | 0.038 | - | 0.00 |  |
| AmbWind | A2 | `9114057104` | 37.38 | 0.35 | 8.6 | 3.0 | 0.077 | 2.643 | 3.032 | - | 0.00 |  |
| AmbCrickets | pick | `9112764891` | 63.50 | 0.22 | 43.8 | 9.6 | 0.077 | 2.838 | 3.032 | - | 0.00 |  |
| AmbCrickets | A1 | `9112764558` | 36.01 | 0.22 | 4.5 | 1.0 | 0.116 | 1.243 | 3.033 | - | 0.00 |  |
| AmbCrickets | A2 | `9125485532` | 83.14 | 0.22 | 6.7 | 1.5 | 0.155 | 1.942 | 3.031 | - | 0.00 |  |
| AmbFire | pick | `9112780462` | 42.75 | 0.80 | 19.6 | 15.7 | 0.077 | 0.621 | 2.951 | - | 0.00 |  |
| AmbFire | A1 | `9112780193` | 36.01 | 0.80 | 21.9 | 17.5 | 0.029 | 0.296 | 3.002 | - | 0.00 |  |
| AmbFire | A2 | `9112780438` | 36.01 | 0.80 | 11.0 | 8.8 | 0.115 | 0.815 | 3.032 | - | 0.00 |  |
| AmbPortal | pick | `9125636597` | 27.02 | 0.70 | 375.8 | 263.0 | 0.037 | 0.543 | 3.032 | - | 0.00 |  |
| AmbPortal | A1 | `9116392411` | 36.01 | 0.70 | 92.7 | 64.9 | 0.077 | 0.466 | 3.032 | - | 0.00 |  |
| AmbPortal | A2 | `9125515916` | 45.73 | 0.70 | 51.4 | 36.0 | 0.077 | 2.060 | 3.032 | - | 0.00 |  |
| AmbGenerator | pick | `9116389876` | 21.25 | 0.60 | 118.7 | 71.2 | 0.077 | 1.904 | 3.032 | - | 0.00 |  |
| AmbGenerator | A1 | `9112889082` | 36.01 | 0.60 | 14.4 | 8.7 | 0.077 | 0.077 | 3.032 | - | 0.00 |  |
| AmbGenerator | A2 | `9116389843` | 18.02 | 0.60 | 117.7 | 70.6 | 0.077 | 2.876 | 3.032 | - | 0.00 |  |
| KeeperClink | pick | `9125361455` | 0.59 | 0.50 | 87.2 | 43.6 | 0.076 | 0.076 | 0.348 | - | 0.25 |  |
| KeeperClink | A1 | `9125361323` | 0.67 | 0.50 | 135.6 | 67.8 | 0.077 | 0.077 | 0.427 | - | 0.25 |  |
| KeeperClink | A2 | `9113133597` | 0.75 | 0.50 | 147.7 | 73.8 | 0.038 | 0.038 | 0.465 | - | 0.25 |  |
| StepGrass1 | pick | `engine:grass.mp3` | 0.60 | 0.30 | 213.1 | 63.9 | 0.115 | 0.115 | 0.465 | - | 0.15 | slow onset |
| StepGrass1 | A1 | `9120062960` | 0.43 | 0.30 | 28.5 | 8.6 | 0.077 | 0.077 | 0.193 | - | 0.15 | quiet x0.27 |
| StepGrass1 | A2 | `9120063512` | 0.57 | 0.30 | 18.8 | 5.6 | 0.077 | 0.077 | 0.427 | - | 0.15 | quiet x0.18 |
| StepGrass2 | pick | `engine:grass2.mp3` | 0.60 | 0.30 | 282.5 | 84.8 | 0.076 | 0.115 | 0.426 | - | 0.15 |  |
| StepGrass2 | A1 | `9120063512` | 0.57 | 0.30 | 18.8 | 5.6 | 0.077 | 0.077 | 0.388 | - | 0.15 | quiet x0.18 |
| StepGrass3 | pick | `engine:grass3.mp3` | 0.60 | 0.30 | 249.7 | 74.9 | 0.077 | 0.115 | 0.543 | - | 0.15 |  |
| StepGrass3 | A1 | `9120062960` | 0.43 | 0.30 | 21.0 | 6.3 | 0.077 | 0.077 | 0.194 | - | 0.15 | quiet x0.20 |
| StepStone1 | pick | `engine:stone.mp3` | 0.60 | 0.30 | 122.5 | 36.7 | 0.077 | 0.194 | 0.349 | - | 0.15 |  |
| StepStone1 | A1 | `9118249853` | 0.67 | 0.30 | 180.1 | 54.0 | 0.077 | 0.077 | 0.621 | - | 0.15 | long tail 0.62 |
| StepStone1 | A2 | `9118250616` | 0.66 | 0.30 | 157.4 | 47.2 | 0.077 | 0.077 | 0.543 | - | 0.15 |  |
| StepStone2 | pick | `engine:stone2.mp3` | 0.60 | 0.30 | 206.3 | 61.9 | 0.077 | 0.154 | 0.426 | - | 0.15 |  |
| StepStone2 | A1 | `9118250616` | 0.66 | 0.30 | 204.3 | 61.3 | 0.077 | 0.077 | 0.621 | - | 0.15 | long tail 0.62 |
| StepStone3 | pick | `engine:stone3.mp3` | 0.60 | 0.30 | 120.5 | 36.1 | 0.115 | 0.154 | 0.388 | - | 0.15 | slow onset |
| StepStone3 | A1 | `9118249853` | 0.67 | 0.30 | 180.1 | 54.0 | 0.077 | 0.077 | 0.582 | - | 0.15 |  |
| StepWood1 | pick | `9120880314` | 0.69 | 0.30 | 30.0 | 9.0 | 0.077 | 0.077 | 0.582 | 0.278 | 0.15 | quiet x0.28 |
| StepWood1 | A1 | `9125816969` | 0.54 | 0.30 | 209.9 | 63.0 | 0.077 | 0.077 | 0.466 | 0.278 | 0.15 |  |
| StepWood1 | A2 | `9125817599` | 0.55 | 0.30 | 206.4 | 61.9 | 0.076 | 0.076 | 0.465 | 0.278 | 0.15 |  |
| StepWood2 | pick | `9120880564` | 0.67 | 0.30 | 20.8 | 6.2 | 0.076 | 0.076 | 0.543 | 0.267 | 0.15 | quiet x0.20 |
| StepWood2 | A1 | `9125817599` | 0.55 | 0.30 | 202.8 | 60.8 | 0.076 | 0.076 | 0.426 | 0.267 | 0.15 |  |
| StepDirt1 | pick | `9118598279` | 0.38 | 0.26 | 166.7 | 43.3 | 0.077 | 0.077 | 0.271 | - | 0.15 |  |
| StepDirt1 | A1 | `9118598469` | 0.43 | 0.26 | 266.8 | 69.4 | 0.077 | 0.077 | 0.310 | - | 0.15 |  |
| StepDirt1 | A2 | `9114658169` | 0.61 | 0.26 | 154.8 | 40.3 | 0.116 | 0.349 | 0.582 | - | 0.15 | slow onset |
| StepDirt2 | pick | `9118598470` | 0.35 | 0.26 | 170.5 | 44.3 | 0.076 | 0.076 | 0.232 | - | 0.15 |  |
| StepDirt2 | A1 | `9118598729` | 0.35 | 0.26 | 306.0 | 79.6 | 0.077 | 0.077 | 0.154 | - | 0.15 |  |
| StepWool1 | pick | `9114523161` | 0.45 | 0.30 | 73.5 | 22.1 | 0.077 | 0.077 | 0.193 | - | 0.15 |  |
| StepWool1 | A1 | `9114523345` | 0.45 | 0.30 | 42.4 | 12.7 | 0.077 | 0.077 | 0.154 | - | 0.15 |  |
| StepWool1 | A2 | `9114523358` | 0.47 | 0.30 | 51.1 | 15.3 | 0.076 | 0.076 | 0.193 | - | 0.15 |  |
| StepWool2 | pick | `9114523351` | 0.46 | 0.30 | 52.9 | 15.9 | 0.038 | 0.038 | 0.154 | - | 0.15 |  |
| StepWool2 | A1 | `9114523345` | 0.45 | 0.30 | 41.5 | 12.4 | 0.077 | 0.077 | 0.193 | - | 0.15 |  |
| StepSand1 | pick | `9118768256` | 0.75 | 0.24 | 36.8 | 8.8 | 0.077 | 0.232 | 0.465 | 0.318 | 0.15 | quiet x0.28 |
| StepSand1 | A1 | `9125965053` | 0.78 | 0.24 | 142.4 | 34.2 | 0.077 | 0.193 | 0.738 | 0.318 | 0.15 |  |
| StepSand1 | A2 | `9114658169` | 0.61 | 0.24 | 154.8 | 37.2 | 0.115 | 0.349 | 0.582 | 0.318 | 0.15 | peak cut, slow onset |
| StepSand2 | pick | `9118768193` | 0.69 | 0.24 | 26.4 | 6.3 | 0.076 | 0.388 | 0.543 | 0.304 | 0.15 | peak cut, quiet x0.20 |
| StepSand2 | A1 | `9125965053` | 0.78 | 0.24 | 138.2 | 33.2 | 0.077 | 0.193 | 0.699 | 0.304 | 0.15 |  |
| StepGlass1 | pick | `engine:ice.mp3` | 0.60 | 0.22 | 65.1 | 14.3 | 0.115 | 0.115 | 0.271 | - | 0.15 | slow onset |
| StepGlass1 | A1 | `9114597147` | 0.75 | 0.22 | 82.0 | 18.0 | 0.115 | 0.115 | 0.349 | - | 0.15 | slow onset |
| StepGlass2 | pick | `engine:ice2.mp3` | 0.60 | 0.22 | 126.6 | 27.8 | 0.077 | 0.116 | 0.466 | - | 0.15 |  |
| StepGlass2 | A1 | `9114597147` | 0.75 | 0.22 | 82.0 | 18.0 | 0.116 | 0.116 | 0.349 | - | 0.15 | slow onset |
| Jump | pick | `engine:action_jump.mp3` | 0.34 | 0.22 | 35.2 | 7.7 | 0.155 | 0.155 | 0.271 | - | 0.20 | slow onset (strong), quiet x0.03 |
| Jump | A1 | `engine:action_get_up.mp3` | 0.57 | 0.22 | 38.0 | 8.4 | 0.115 | 0.271 | 0.543 | - | 0.20 | slow onset, quiet x0.03 |
| Jump | A2 | `9113534108` | 0.69 | 0.22 | 83.5 | 18.4 | 0.077 | 0.543 | 0.621 | - | 0.20 | quiet x0.07 |
| LandSoft | pick | `engine:action_jump_land.mp3` | 0.26 | 0.30 | 46.0 | 13.8 | 0.116 | 0.154 | 0.271 | - | 0.20 | slow onset |
| LandSoft | A1 | `9113480917` | 0.38 | 0.30 | 139.1 | 41.7 | 0.116 | 0.193 | 0.388 | - | 0.20 | slow onset |
| LandSoft | A2 | `9114523161` | 0.45 | 0.30 | 108.1 | 32.4 | 0.077 | 0.077 | 0.193 | - | 0.20 |  |
| LandHard | pick | `9113480917` | 0.38 | 0.55 | 196.8 | 108.2 | 0.193 | 0.193 | 0.427 | - | 0.25 | slow onset (strong) |
| LandHard | A1 | `9113481839` | 0.83 | 0.55 | 102.0 | 56.1 | 0.077 | 0.232 | 0.582 | - | 0.25 |  |
| LandHard | A2 | `9113477522` | 0.95 | 0.55 | 40.0 | 22.0 | 0.077 | 0.232 | 0.816 | - | 0.25 |  |
| Hurt | pick | `engine:ouch.ogg` | 0.33 | 0.50 | 525.2 | 262.6 | 0.038 | 0.116 | 0.349 | - | 0.35 |  |
| Hurt | A1 | `engine:oof.ogg` | 0.33 | 0.50 | 525.2 | 262.6 | 0.077 | 0.116 | 0.388 | - | 0.35 |  |
| Hurt | A2 | `9113520887` | 0.45 | 0.50 | 218.3 | 109.1 | 0.077 | 0.077 | 0.465 | - | 0.35 |  |
| Death | pick | `engine:uuhhh.mp3` | 0.33 | 0.60 | 525.2 | 315.1 | 0.077 | 0.116 | 0.388 | - | 0.00 |  |
| Death | A1 | `engine:oof.ogg` | 0.33 | 0.60 | 525.2 | 315.1 | 0.076 | 0.115 | 0.387 | - | 0.00 |  |
| Death | A2 | `9113481839` | 0.83 | 0.60 | 102.1 | 61.2 | 0.077 | 0.233 | 0.543 | - | 0.00 | quiet x0.23 |
| SwingSword | pick | `9126013644` | 0.46 | 0.45 | 132.5 | 59.6 | 0.115 | 0.193 | 0.388 | - | 0.15 | slow onset |
| SwingSword | A1 | `9126013382` | 0.48 | 0.45 | 190.2 | 85.6 | 0.116 | 0.155 | 0.427 | - | 0.15 | slow onset |
| SwingSword | A2 | `engine:swordslash.wav` | 0.65 | 0.45 | 314.5 | 141.5 | 0.465 | 0.505 | 0.621 | - | 0.15 | slow onset (strong), long tail 0.62 |
| SwingFist | pick | `9120729007` | 0.65 | 0.35 | 207.0 | 72.4 | 0.077 | 0.193 | 0.388 | - | 0.15 |  |
| SwingFist | A1 | `9120729339` | 0.72 | 0.35 | 280.8 | 98.3 | 0.077 | 0.154 | 0.466 | - | 0.15 |  |
| SwingFist | A2 | `9120728815` | 0.67 | 0.35 | 276.1 | 96.6 | 0.077 | 0.155 | 0.504 | - | 0.15 |  |
| HitSword | pick | `9113500009` | 0.83 | 0.75 | 94.5 | 70.9 | 0.076 | 0.076 | 0.737 | - | 0.05 | long tail 0.74 |
| HitSword | A1 | `9113500863` | 0.54 | 0.75 | 137.0 | 102.7 | 0.077 | 0.077 | 0.505 | - | 0.05 | long tail 0.51 |
| HitSword | A2 | `9119747120` | 0.68 | 0.75 | 271.9 | 203.9 | 0.076 | 0.076 | 0.309 | - | 0.05 |  |
| HitFist | pick | `9113520887` | 0.45 | 0.70 | 218.3 | 152.8 | 0.076 | 0.076 | 0.466 | - | 0.05 |  |
| HitFist | A1 | `9117969584` | 0.49 | 0.70 | 460.8 | 322.6 | 0.077 | 0.115 | 0.388 | - | 0.05 |  |
| HitFist | A2 | `9113534108` | 0.69 | 0.70 | 76.7 | 53.7 | 0.076 | 0.543 | 0.621 | - | 0.05 | long tail 0.62 |
| HitArmour | pick | `9119072660` | 0.74 | 0.60 | 621.5 | 372.9 | 0.077 | 0.077 | 0.504 | - | 0.05 | long tail 0.50 |
| HitArmour | A1 | `9119744718` | 0.40 | 0.60 | 99.9 | 59.9 | 0.077 | 0.077 | 0.232 | - | 0.05 |  |
| HitArmour | A2 | `9125426391` | 0.43 | 0.60 | 65.1 | 39.1 | 0.077 | 0.116 | 0.271 | - | 0.05 | quiet x0.26 |
| BowDraw | pick | `9125407249` | 1.04 | 0.45 | 72.7 | 32.7 | 0.076 | 0.621 | 0.932 | - | 0.50 |  |
| BowDraw | A1 | `9125407239` | 1.12 | 0.45 | 79.7 | 35.9 | 0.077 | 0.621 | 0.932 | - | 0.50 |  |
| BowDraw | A2 | `9125405163` | 0.75 | 0.45 | 85.2 | 38.3 | 0.076 | 0.426 | 0.660 | - | 0.50 |  |
| BowRelease | pick | `9113166206` | 2.57 | 0.55 | 50.5 | 27.8 | 0.854 | 1.010 | 1.477 | 0.636 | 0.10 | silent in play, slow onset (strong), long tail 0.64 |
| BowRelease | A1 | `9113166361` | 2.74 | 0.55 | 43.0 | 23.7 | 0.854 | 0.893 | 1.751 | 0.636 | 0.10 | silent in play, slow onset (strong), long tail 0.64 |
| BowRelease | A2 | `9126013382` | 0.48 | 0.55 | 222.9 | 122.6 | 0.115 | 0.155 | 0.388 | 0.636 | 0.10 | slow onset |
| ArrowHitBlock | pick | `9116189404` | 0.60 | 0.55 | 11.1 | 6.1 | 0.076 | 0.076 | 0.193 | - | 0.05 | quiet x0.04 |
| ArrowHitBlock | A1 | `9116189678` | 0.78 | 0.55 | 276.3 | 152.0 | 0.076 | 0.076 | 0.543 | - | 0.05 | long tail 0.54 |
| ArrowHitBlock | A2 | `9118598469` | 0.43 | 0.55 | 266.8 | 146.7 | 0.076 | 0.076 | 0.310 | - | 0.05 |  |
| ArrowHitPlayer | pick | `9113533810` | 1.01 | 0.70 | 215.8 | 151.0 | 0.077 | 0.077 | 0.582 | 0.455 | 0.05 |  |
| ArrowHitPlayer | A1 | `9113518407` | 0.59 | 0.70 | 470.3 | 329.2 | 0.077 | 0.077 | 0.543 | 0.455 | 0.05 |  |
| ArrowHitPlayer | A2 | `9113500863` | 0.54 | 0.70 | 137.0 | 95.9 | 0.077 | 0.077 | 0.504 | 0.455 | 0.05 |  |
| BlockPlaceGrass | pick | `9120062960` | 0.43 | 0.45 | 28.5 | 12.8 | 0.076 | 0.076 | 0.193 | - | 0.05 |  |
| BlockPlaceGrass | A1 | `9120063512` | 0.57 | 0.45 | 18.8 | 8.5 | 0.076 | 0.076 | 0.504 | - | 0.05 | long tail 0.50 |
| BlockBreakGrass | pick | `9114518233` | 0.93 | 0.60 | 0.8 | 0.5 | - | 0.465 | - | 0.522 | 0.05 | silent, quiet x0.01, long tail 0.52 |
| BlockBreakGrass | A1 | `9114518386` | 1.31 | 0.60 | 2.4 | 1.5 | 0.271 | 0.427 | 0.699 | 0.522 | 0.05 | silent, slow onset (strong), quiet x0.02, long tail 0.52 |
| BlockBreakGrass | A2 | `9114515257` | 1.27 | 0.60 | 182.7 | 109.6 | 0.077 | 0.193 | 0.738 | 0.522 | 0.05 | long tail 0.52 |
| BlockMineGrass | pick | `engine:grass3.mp3` | 0.60 | 0.32 | 264.8 | 84.7 | 0.077 | 0.115 | 0.466 | - | 0.22 | loud x4.0 |
| BlockMineGrass | A1 | `9120062960` | 0.43 | 0.32 | 25.9 | 8.3 | 0.077 | 0.077 | 0.155 | - | 0.22 |  |
| BlockPlaceDirt | pick | `9118598469` | 0.43 | 0.45 | 201.7 | 90.8 | 0.076 | 0.076 | 0.349 | - | 0.05 | loud x4.4 |
| BlockPlaceDirt | A1 | `9120950231` | 0.70 | 0.45 | 74.6 | 33.6 | 0.115 | 0.154 | 0.659 | - | 0.05 | slow onset, long tail 0.66 |
| BlockPlaceDirt | A2 | `9118616114` | 0.78 | 0.45 | 118.1 | 53.1 | 0.077 | 0.116 | 0.582 | - | 0.05 | long tail 0.58 |
| BlockBreakDirt | pick | `9114083746` | 0.76 | 0.60 | 123.4 | 74.0 | 0.310 | 0.349 | 0.427 | - | 0.05 | slow onset (strong) |
| BlockBreakDirt | A1 | `9114083260` | 0.90 | 0.60 | 50.0 | 30.0 | 0.076 | 0.388 | 0.543 | - | 0.05 | long tail 0.54 |
| BlockBreakDirt | A2 | `9114109952` | 1.26 | 0.60 | 54.0 | 32.4 | 0.077 | 0.077 | 1.165 | - | 0.05 | long tail 1.17 |
| BlockMineDirt | pick | `9118598729` | 0.35 | 0.32 | 212.0 | 67.8 | 0.077 | 0.077 | 0.154 | - | 0.22 | loud x3.2 |
| BlockMineDirt | A1 | `9118598279` | 0.38 | 0.32 | 159.5 | 51.0 | 0.076 | 0.076 | 0.271 | - | 0.22 |  |
| BlockMineDirt | A2 | `9114657970` | 1.00 | 0.32 | 135.2 | 43.3 | 0.076 | 0.232 | 0.778 | - | 0.22 |  |
| BlockPlaceStone | pick | `9118617342` | 0.86 | 0.45 | 605.5 | 272.5 | 0.077 | 0.157 | 0.635 | - | 0.05 | loud x13.1, long tail 0.64 |
| BlockPlaceStone | A1 | `9118616114` | 0.78 | 0.45 | 32.2 | 14.5 | 0.067 | 0.067 | 0.467 | - | 0.05 |  |
| BlockPlaceStone | A2 | `9118587494` | 1.39 | 0.45 | 34.7 | 15.6 | 0.184 | 0.451 | 1.052 | - | 0.05 | slow onset (strong), long tail 1.05 |
| BlockBreakStone | pick | `9118588165` | 1.15 | 0.60 | 152.0 | 91.2 | 0.017 | 0.083 | 0.950 | - | 0.05 | long tail 0.95 |
| BlockBreakStone | A1 | `9119050772` | 1.17 | 0.60 | 127.5 | 76.5 | 0.118 | 0.118 | 0.650 | - | 0.05 | slow onset, long tail 0.65 |
| BlockBreakStone | A2 | `9125869797` | 1.08 | 0.60 | 68.1 | 40.9 | 0.066 | 0.133 | 0.467 | - | 0.05 |  |
| BlockMineStone | pick | `9114084427` | 0.99 | 0.32 | 150.7 | 48.2 | 0.085 | 0.218 | 0.750 | 0.250 | 0.22 | slow onset |
| BlockMineStone | A1 | `9119596406` | 1.11 | 0.32 | 360.7 | 115.4 | 0.031 | 0.031 | 0.631 | 0.250 | 0.22 | loud x5.5 |
| BlockMineStone | A2 | `engine:stone3.mp3` | 0.60 | 0.32 | 130.8 | 41.9 | 0.086 | 0.086 | 0.286 | 0.250 | 0.22 | slow onset |
| BlockPlaceWood | pick | `9126267413` | 0.63 | 0.45 | 24.8 | 11.2 | 0.085 | 0.085 | 0.351 | - | 0.05 | slow onset |
| BlockPlaceWood | A1 | `9126266712` | 0.56 | 0.45 | 307.7 | 138.5 | 0.019 | 0.019 | 0.217 | - | 0.05 | loud x6.6 |
| BlockPlaceWood | A2 | `9120950231` | 0.70 | 0.45 | 52.2 | 23.5 | 0.070 | 0.135 | 0.534 | - | 0.05 | long tail 0.53 |
| BlockBreakWood | pick | `9120962910` | 0.83 | 0.60 | 139.2 | 83.5 | 0.017 | 0.085 | 0.751 | - | 0.05 | long tail 0.75 |
| BlockBreakWood | A1 | `9120962912` | 1.11 | 0.60 | 256.7 | 154.0 | 0.051 | 0.118 | 0.918 | - | 0.05 | long tail 0.92 |
| BlockBreakWood | A2 | `9120965373` | 1.03 | 0.60 | 226.1 | 135.7 | 0.029 | 0.161 | 0.895 | - | 0.05 | long tail 0.90 |
| BlockMineWood | pick | `9120813044` | 0.49 | 0.32 | 26.6 | 8.5 | 0.094 | 0.094 | 0.294 | - | 0.22 | slow onset |
| BlockMineWood | A1 | `9120809592` | 0.50 | 0.32 | 9.8 | 3.1 | 0.066 | 0.066 | 0.266 | - | 0.22 | quiet x0.15 |
| BlockMineWood | A2 | `9120811299` | 0.55 | 0.32 | 27.7 | 8.9 | 0.029 | 0.029 | 0.296 | - | 0.22 |  |
| BlockPlaceWool | pick | `9113534108` | 0.69 | 0.45 | 46.3 | 20.8 | 0.029 | 0.495 | 0.562 | - | 0.05 | long tail 0.56 |
| BlockPlaceWool | A1 | `9113533810` | 1.01 | 0.45 | 299.7 | 134.8 | 0.017 | 0.017 | 0.551 | - | 0.05 | loud x6.5, long tail 0.55 |
| BlockPlaceWool | A2 | `9114523345` | 0.45 | 0.45 | 7.8 | 3.5 | 0.068 | 0.068 | 0.134 | - | 0.05 | quiet x0.17 |
| BlockBreakWool | pick | `9113533383` | 0.85 | 0.60 | 26.0 | 15.6 | 0.018 | 0.018 | 0.350 | - | 0.05 | quiet x0.21 |
| BlockBreakWool | A1 | `9113533810` | 1.01 | 0.60 | 82.1 | 49.3 | 0.031 | 0.031 | 0.496 | - | 0.05 |  |
| BlockBreakWool | A2 | `9117373366` | 1.87 | 0.60 | 384.1 | 230.5 | 0.029 | 0.563 | 1.097 | - | 0.05 | loud x3.1, long tail 1.10 |
| BlockMineWool | pick | `9114523358` | 0.47 | 0.32 | 65.8 | 21.1 | 0.017 | 0.017 | 0.083 | - | 0.22 |  |
| BlockMineWool | A1 | `9114657218` | 0.93 | 0.32 | 14.7 | 4.7 | 0.051 | 0.184 | 0.251 | - | 0.22 | quiet x0.22 |
| BlockMineWool | A2 | `9113533383` | 0.85 | 0.32 | 1.5 | 0.5 | 0.084 | 0.284 | 0.351 | - | 0.22 | silent, slow onset, quiet x0.02 |
| BlockPlaceSand | pick | `9118768193` | 0.69 | 0.45 | 31.1 | 14.0 | 0.085 | 0.417 | 0.551 | - | 0.05 | slow onset, long tail 0.55 |
| BlockPlaceSand | A1 | `9125965053` | 0.78 | 0.45 | 125.2 | 56.3 | 0.051 | 0.185 | 0.717 | - | 0.05 | long tail 0.72 |
| BlockPlaceSand | A2 | `9114658169` | 0.61 | 0.45 | 152.2 | 68.5 | 0.118 | 0.316 | 0.584 | - | 0.05 | slow onset, loud x3.3, long tail 0.58 |
| BlockBreakSand | pick | `9118770616` | 1.97 | 0.60 | 161.2 | 96.8 | 0.084 | 0.484 | 1.817 | 0.700 | 0.05 | slow onset, long tail 0.70 |
| BlockBreakSand | A1 | `9118770617` | 2.38 | 0.60 | 109.1 | 65.5 | 0.067 | 0.934 | 2.266 | 0.700 | 0.05 | peak cut, long tail 0.70 |
| BlockBreakSand | A2 | `9118771226` | 1.21 | 0.60 | 25.7 | 15.4 | 0.068 | 0.268 | 0.668 | 0.700 | 0.05 | quiet x0.21, long tail 0.67 |
| BlockMineSand | pick | `9118768256` | 0.75 | 0.32 | 4.4 | 1.4 | 0.085 | 0.218 | 0.352 | 0.240 | 0.22 | slow onset, quiet x0.07 |
| BlockMineSand | A1 | `9118768193` | 0.69 | 0.32 | 15.7 | 5.0 | 0.017 | 0.352 | 0.418 | 0.240 | 0.22 | peak cut, quiet x0.24 |
| BlockPlaceGlass | pick | `9114597147` | 0.75 | 0.45 | 115.9 | 52.2 | 0.086 | 0.086 | 0.284 | - | 0.05 | slow onset |
| BlockPlaceGlass | A1 | `9116200093` | 1.13 | 0.45 | 74.2 | 33.4 | 0.201 | 0.267 | 0.935 | - | 0.05 | slow onset (strong), long tail 0.94 |
| BlockPlaceGlass | A2 | `engine:ice3.mp3` | 0.60 | 0.45 | 25.7 | 11.6 | 0.017 | 0.150 | 0.285 | - | 0.05 |  |
| BlockBreakGlass | pick | `9114593501` | 1.14 | 0.60 | 21.9 | 13.1 | 0.019 | 0.352 | 0.419 | - | 0.05 | quiet x0.18 |
| BlockBreakGlass | A1 | `engine:glassbreak.wav` | 1.58 | 0.60 | 373.3 | 224.0 | 0.068 | 0.201 | 1.534 | - | 0.05 | loud x3.0, long tail 1.53 |
| BlockBreakGlass | A2 | `9114591567` | 1.22 | 0.60 | 131.8 | 79.1 | 0.031 | 0.097 | 0.498 | - | 0.05 |  |
| BlockMineGlass | pick | `engine:ice3.mp3` | 0.60 | 0.32 | 20.0 | 6.4 | 0.018 | 0.086 | 0.220 | - | 0.22 | quiet x0.30 |
| BlockMineGlass | A1 | `9116200093` | 1.13 | 0.32 | 45.2 | 14.4 | 0.185 | 0.185 | 0.718 | - | 0.22 | slow onset (strong) |
| Eat | pick | `9113138343` | 1.62 | 0.50 | 121.2 | 60.6 | 0.017 | 0.751 | 1.417 | - | 1.00 |  |
| Eat | A1 | `9114225125` | 1.58 | 0.50 | 6.1 | 3.0 | 0.228 | 0.962 | 1.229 | - | 1.00 | slow onset (strong) |
| Eat | A2 | `9114224859` | 5.39 | 0.50 | 34.9 | 17.4 | 0.430 | 1.095 | 2.763 | - | 1.00 | slow onset (strong) |
| EquipSword | pick | `engine:unsheath.wav` | 0.73 | 0.35 | 245.0 | 85.7 | 0.085 | 0.352 | 0.618 | - | 0.08 | slow onset, long tail 0.62 |
| EquipSword | A1 | `9119744718` | 0.40 | 0.35 | 99.9 | 35.0 | 0.067 | 0.067 | 0.134 | - | 0.08 |  |
| EquipBlock | pick | `engine:snap.wav` | 0.42 | 0.28 | 326.0 | 91.3 | 0.084 | 0.152 | 0.351 | - | 0.08 | slow onset |
| EquipBlock | A1 | `9120917438` | 0.49 | 0.28 | 5.1 | 1.4 | 0.085 | 0.085 | 0.085 | - | 0.08 | slow onset, quiet x0.03 |
| EquipTool | pick | `9125426391` | 0.43 | 0.30 | 89.5 | 26.9 | 0.018 | 0.085 | 0.218 | - | 0.08 |  |
| EquipTool | A1 | `9113763590` | 0.86 | 0.30 | 105.8 | 31.7 | 0.018 | 0.484 | 0.684 | - | 0.08 | long tail 0.68 |
| EquipBow | pick | `9125405163` | 0.75 | 0.30 | 91.3 | 27.4 | 0.084 | 0.483 | 0.551 | - | 0.08 | slow onset, long tail 0.55 |
| EquipBow | A1 | `9125406749` | 0.79 | 0.30 | 29.6 | 8.9 | 0.017 | 0.418 | 0.484 | - | 0.08 | quiet x0.16 |
| GeneratorPickup | pick | `9126076030` | 0.88 | 0.40 | 34.5 | 13.8 | 0.084 | 0.084 | 0.551 | - | 0.08 | slow onset, long tail 0.55 |
| GeneratorPickup | A1 | `9119669225` | 0.50 | 0.40 | 414.4 | 165.7 | 0.031 | 0.097 | 0.296 | - | 0.08 |  |
| GeneratorPickup | A2 | `9113848518` | 0.87 | 0.40 | 9.8 | 3.9 | 0.067 | 0.334 | 0.735 | - | 0.08 | long tail 0.73 |
| UiHover | pick | `9119717523` | 0.23 | 0.14 | 115.5 | 16.2 | 0.018 | 0.018 | 0.085 | - | 0.06 |  |
| UiHover | A1 | `9119717529` | 0.23 | 0.14 | 4.6 | 0.6 | 0.068 | 0.068 | 0.136 | - | 0.06 | quiet x0.02 |
| UiHover | A2 | `engine:switch.wav` | 0.23 | 0.14 | 58.0 | 8.1 | 0.050 | 0.050 | 0.184 | - | 0.06 | quiet x0.25 |
| UiClick | pick | `9120917813` | 0.50 | 0.40 | 102.6 | 41.0 | 0.029 | 0.029 | 0.029 | - | 0.05 |  |
| UiClick | A1 | `9120917438` | 0.49 | 0.40 | 108.0 | 43.2 | 0.029 | 0.029 | 0.029 | - | 0.05 |  |
| UiClick | A2 | `engine:switch.wav` | 0.23 | 0.40 | 69.5 | 27.8 | 0.085 | 0.085 | 0.217 | - | 0.05 | slow onset |
| UiOpen | pick | `9120917813` | 0.50 | 0.45 | 51.9 | 23.4 | 0.085 | 0.085 | 0.085 | - | 0.10 | slow onset |
| UiOpen | A1 | `9119976006` | 0.74 | 0.45 | 7.0 | 3.2 | 0.050 | 0.050 | 0.118 | - | 0.10 | quiet x0.10 |
| UiOpen | A2 | `9126266458` | 0.51 | 0.45 | 74.3 | 33.4 | 0.050 | 0.050 | 0.250 | - | 0.10 |  |
| UiClose | pick | `9120917438` | 0.49 | 0.35 | 116.4 | 40.8 | 0.018 | 0.018 | 0.084 | - | 0.10 |  |
| UiClose | A1 | `9119976006` | 0.74 | 0.35 | 45.7 | 16.0 | 0.068 | 0.068 | 0.068 | - | 0.10 |  |
| UiClose | A2 | `9126266458` | 0.51 | 0.35 | 53.6 | 18.8 | 0.067 | 0.067 | 0.268 | - | 0.10 |  |
| UiTab | pick | `9120917438` | 0.49 | 0.32 | 101.1 | 32.3 | 0.019 | 0.019 | 0.019 | - | 0.05 |  |
| UiTab | A1 | `engine:switch.wav` | 0.23 | 0.32 | 7.4 | 2.4 | 0.069 | 0.069 | 0.134 | - | 0.05 | quiet x0.07 |
| UiTab | A2 | `9119717529` | 0.23 | 0.32 | 5.0 | 1.6 | 0.084 | 0.084 | 0.084 | - | 0.05 | slow onset, quiet x0.05 |
