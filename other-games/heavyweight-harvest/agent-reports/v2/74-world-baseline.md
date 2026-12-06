# Drop 3 baseline: the world as it stands (2026-10-13, live place version 173)

Game Master survey, read-only. Captures are in `reports/v2/74-world-baseline/`.

## Aiden's request (verbatim, 2026-10-13)

> "Start a worktree. However, I want to focus on the environment next. Take a look at the screenshots. Everything is
> in too close of proximity. Space it out. Add some more environmental visuals. It feels empty outside of our little
> space. We also need to account for future updates. What would be a good next step?"

His five screenshots (live v173, desktop, his account) are `aiden-01.webp` to `aiden-05.webp`:
1. **aiden-01:** the seed stall, the Fair Records board, the lantern gate and the stage all fit in one screen at the default zoom.
2. **aiden-02 to aiden-04:** in every view the Fair record display, The Weigh-Off podium, the stage and the stall overlap one another and the patches behind them.
3. **aiden-05:** zoomed out, the whole fair is a small rectangle on an empty green plane.

Studio captures (Edit camera only):
- `studio-overview.jpg`: three-quarter view from 300 studs;
- `studio-top.jpg`: top-down;
- `studio-edge.jpg`: player height at the south edge, looking out; it shows grass to the horizon and nothing else.

## Measurements

| What | Today |
|---|---|
| Ground | One Grass part, 2048 x 2048 studs. Terrain unused (0 cells) |
| Fair footprint | The Perimeter tree ring, 207 x 147 studs, centred on the origin |
| Plaza (Hub) | 65 x 74 overall on a 56 x 56 PlazaFloor. It holds WeighStage (20 x 42 at 0,12), SeedStall (16 x 12 at 0,-16), RecordsBoard (2 x 14 at 23,0), Podium (18 x 16 at 19,16), GrowerTrolleys (42 x 21), People (6 NPCs), Decor and the SpawnLocation (0,0) |
| Paths | WestPath and EastPath, 11 x 122 at x = +/-30. The SeedCart and its CartRoute run on the west path |
| Patches | Six 53 x 38 patches at x = +/-60, z = -40 / 0 / 40. Their inner edge (x = +/-33.5) is about 5 studs from the plaza floor (x = +/-28). Each Gate holds ArrivalPoint, SpawnCameraMark and HostMark (x = +/-44, +/-38, +/-40) |
| Perimeter | 24 trees and 6 pumpkin piles on one ring at x = +/-100, z = +/-70 |
| Beyond | Nothing until the fog (FogStart 300, FogEnd 900; Atmosphere density 0.28, haze 1.2; ClockTime 16.5) |
| Camera | Zoom 0.5 to 128 studs, so a zoomed-out player sees the empty plane (aiden-05) |
| Movement | Walk 16 studs/s: about 4 s across the plaza, and about 4 s from a patch gate to the stage |
| Parts | 484 under Map (architecture-v2 budget 520, hard limit 1,200). StreamingEnabled false. MaxPlayers 6, one patch each |
| Tags | Patch 6, PatchSlot 30, FairNpc 6, GrowerPumpkin 3, FreePatchDecor 6, SeasonalDecor 75, CameraPoint 5 |

## What moves with the layout

- **Scripts read world markers, not numbers:**
  - WeighCameraMark (stage, 0,14,-8);
  - ViewMark and PodiumMark (podium);
  - CustomerMark (stall);
  - one ArrivalPoint, SpawnCameraMark and HostMark per patch gate;
  - CartRoute (with RouteIndex), FairSfxSpot, PromptAnchor and the five CameraPoints;
  - the NPC `Home` attributes (Host = Stage, Keeper = Stall, Fairgoer1 and 2 = StageFront, Fairgoer3 = Board, Fairgoer4 = Square).
- **No script holds an absolute world position.** Every numeric Vector3 in the client is a size or a flatten mask (Podium 119/1220-1221, SeedCart 43/58, WeighIn 136, Trail 170, ActionBubble 165). A re-layout is therefore a world move that carries its markers.
- **Balance distances to re-check against the new spacing:**
  - Bubble ReachStuds 16, TagMaxDistance 150, PromptDistanceStuds 12;
  - RailInViewStuds 60, CardMiniPodiumBeyondStuds 60, CompactBeyondStuds 60, WatchRadiusStuds 45, NameDisplayStuds 40;
  - the stall's OpenStuds 10 and ShopPrompt 15 (decision 26);
  - Trail DotSpacing 4, Recompute 6 and Arrive 8;
  - sound roll-offs: Spot 90, Bell 250, GrowStepHear 30, RipeHear 60.
- **Saves are position-free.** A profile stores slots by key (`s1`-`s5`, PlayerSchema 49) and gets its patch by index at join. A re-layout is save-safe.

## Open buglist items that are about the world

These are folded into the plan where it touches them:
- **#2:** docs.
- **#13:** lantern posts cover slot corners; the cart route.
- **#17:** a gate post fills the arrival view.
- **#21:** the lantern-gate lintel fills the camera.
- **#23:** a fence union puts the avatar in Climbing.
- **#28:** the marker trail crosses the trolleys.
- **#30:** the stall's counter zone needs a cue.
- **#32:** players' records against this weigh-off.
- **#44:** the podium plates are unreadable on a phone.

## What future updates need from the world (for the plan to settle)

- **Reserved districts:** named plots for later drops, each with a path already leading to it and its own `Workspace.Map.<District>` folder and connection point, so a drop plugs in without moving the core again.
- **A phone budget:** parts, Terrain, draw distance, and whether to turn StreamingEnabled on as the world grows.
- **A build method that keeps the live layout publishable:** build the new layout beside the current one, then swap it in at release, so a Drop 2 hotfix stays possible meanwhile.
