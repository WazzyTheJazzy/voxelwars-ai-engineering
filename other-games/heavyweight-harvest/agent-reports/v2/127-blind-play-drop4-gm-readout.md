# Blind play, Drop 4: the Game Master's read-out (2026-10-16)

The recorders ran inside the blind session (report 127). Their summary was computed in Studio by `blind-readout-server-d4.luau` and `blind-readout-client-d4.luau`, then the session was stopped and ServerStorage's DevSeasonClock (1792771500, Fri 23 Oct 16:05 UTC) was removed. The player read none of this during play.

## Server (`_G.BlindTrack`, 4 samples a second)

- samples 7000 (the cap), t 0.02 .. 1850.31 s
- TutorialStep/PumpkinsSold/PrizeTendDays: ts0 ps0 pd0 @0.0 | ts1 @90.2 | ts2 @107.8 | ts3 ps1 @136.1 | ts4 @372.1 | ts5 @426.1 | ts6 @430.3 | ts6 ps2 pd0 @529.2
- milestones (s since the recorder started): firstWeigh 136.1, step5 426.1, secondWeigh 529.2, field never, tended never
- walk Patch1 -> FestivalField after the second weigh-in: not made
- off-core runs: the long "Terrain" runs at (-36, -64) are the player's own plot (Patch1's grass is Terrain), not a lost player. The one real run off the fair: 115.7 s on Countryside/Terrain (675-791 s) at (119, -39), east of the North Walk's end.
- time per floor (s): Hub 1156, Terrain 397, FairPaths 109, Patches 88, Countryside 0
- farthest from the green's centre: 125 studs at (119, -39), t 677
- the trip east (trace, one point per 15 s): 562 (-42,-41) FairPaths, 577 (-42,-39), 593 (-27,-39), 623 (-11,-39), 638 (9,-39), 653 (29,-39), 669 (69,-40) FairPaths, 684 (119,-39) Terrain, held to 790 s, then 805 (-39,-11) Hub (back to the stall); 1849 (-39,-11) Hub
- player at the end: Coins 284, PumpkinsSold 2, TutorialStep 6, Heaviest 109 (patch), ContestEntered 2, ContestPlace 0, PrizeTendDays 0, PrizeLbs 0, PrizeReady true, Seeds_sugarpie 1, SlotsUnlocked 2, passes Growth2x, ExtraSlot and BrassCan (the test account owns them)
- season: SeasonState Open, SeasonWeek 1, FairEvent 0 (the Golden Hour evening had ended)

## Client (`_G.BlindHud`, on change; its own clock)

HUD log 27 lines; season HUD before the first weigh-in: **none (PASS)**.

```
0.5 ec=0 gk=FirstRibbon pb=0 st=1 tr=Workspace.Map.Patches.Patch1.Slot1 ps=0 ts=0
90.5 ec=0 gk=FirstRibbon pb=0 st=1 tr= ps=0 ts=1
107.9 ec=0 gk=FirstRibbon pb=0 st=1 tr= ps=0 ts=2
136.0 ec=0 gk=FirstRibbon pb=0 st=1 tr= ps=1 ts=3
139.6 ec=1 gk=FirstRibbon pb=0 st=1 tr= ps=1 ts=3
141.1 ec=1 gk=FirstRibbon pb=0 st=1 tr=Workspace.Map.Hub.SeedStall.CustomerMark ps=1 ts=3
143.2 ec=1 gk=Ribbon pb=0 st=1 tr=Workspace.Map.Hub.SeedStall.CustomerMark ps=1 ts=3
348.2 ec=0 gk=Ribbon pb=0 st=1 tr=Workspace.Map.Hub.SeedStall.CustomerMark ps=1 ts=3
372.2 ec=0 gk=Ribbon pb=0 st=1 tr=Workspace.Map.Patches.Patch1.Slot1 ps=1 ts=4
386.5 ec=1 gk=Ribbon pb=0 st=1 tr=Workspace.Map.Patches.Patch1.Slot1 ps=1 ts=4
411.1 ec=1 gk=Ribbon pb=0 st=1 tr= ps=1 ts=4
426.4 ec=1 gk=Ribbon pb=0 st=1 tr= ps=1 ts=5
430.0 ec=1 gk=Ribbon pb=0 st=1 tr= ps=1 ts=6
431.0 ec=0 gk=Ribbon pb=0 st=1 tr= ps=1 ts=6
493.4 ec=1 gk=Ribbon pb=0 st=1 tr=Workspace.Map.FestivalField.PrizeBeds.Bed1.TendAnchor ps=1 ts=6
494.0 ec=0 gk=Ribbon pb=0 st=1 tr=Workspace.Map.FestivalField.PrizeBeds.Bed1.TendAnchor ps=1 ts=6
503.2 ec=1 gk=Ribbon pb=0 st=1 tr=Workspace.Map.FestivalField.PrizeBeds.Bed1.TendAnchor ps=1 ts=6
529.2 ec=1 gk=Ribbon pb=0 st=1 tr=Workspace.Map.FestivalField.PrizeBeds.Bed1.TendAnchor ps=2 ts=6
529.7 ec=0 gk=Ribbon pb=0 st=1 tr=Workspace.Map.FestivalField.PrizeBeds.Bed1.TendAnchor ps=2 ts=6
532.8 ec=1 gk=Ribbon pb=0 st=1 tr=Workspace.Map.FestivalField.PrizeBeds.Bed1.TendAnchor ps=2 ts=6
535.9 ec=1 gk=Prize pb=0 st=1 tr=Workspace.Map.FestivalField.PrizeBeds.Bed1.TendAnchor ps=2 ts=6
752.7 ec=0 gk=Prize pb=0 st=1 tr=Workspace.Map.FestivalField.PrizeBeds.Bed1.TendAnchor ps=2 ts=6
766.5 ec=1 gk=Prize pb=0 st=1 tr=Workspace.Map.Hub.SeedStall.CustomerMark ps=2 ts=6
809.5 ec=0 gk=Prize pb=0 st=1 tr=Workspace.Map.Hub.SeedStall.CustomerMark ps=2 ts=6
825.4 ec=1 gk=Prize pb=0 st=1 tr=Workspace.Map.Hub.SeedStall.CustomerMark ps=2 ts=6
864.2 ec=0 gk=Prize pb=0 st=1 tr=Workspace.Map.Hub.SeedStall.CustomerMark ps=2 ts=6
1488.0 ec=0 gk=Prize pb=0 st=1 tr=Workspace.Map.FestivalField.PrizeBeds.Bed1.TendAnchor ps=2 ts=6
```

`ec` EventChip visible, `gk` GoalChip GoalKind, `pb` PrizeBanner visible, `st` the satchel's SeasonTab visible (a satchel tab, not the HUD), `tr` the Trail's Target, `ps` PumpkinsSold, `ts` TutorialStep. The `ec` flips during play are the chip stepping aside in moments and panels (by design).

## The stall (Client, in play, after the run)

- `Hub.SeedStall.Counter.ShopPrompt`: Enabled true, MaxActivationDistance 15, Style Custom (no prompt UI), RequiresLineOfSight false, HoldDuration 0, E. Its parent, the Counter, is at (-39, 2.5, 0).
- `Hub.SeedStall.CustomerMark` at (-35, 1.1, 0). The bubble's stall mode shows within `Balance.Stall.OpenStuds` (10) of it, flat (Client.ActionBubble chooseFocus). The Trail hides within `Trail.ArriveStuds` (8) of it.
- The blind player's spots: (-42.0, -14.9) 16.5 studs flat from the mark / 15.2 from the counter; (-40.6, -9.2) 10.8 / 9.6; (-44.5, -9.8) 13.6 / 11.4; (-39.2, -10.2) 11.0 / 10.4; (-38.7, -10.6) 11.2 / 10.8.
- So from about 10 to 15 studs, E opens the shop with nothing on screen, and the bubble never shows there. The player stood in that band.

## What the numbers say

- Drop 3's gates hold: TutorialStep 6 and PumpkinsSold 2 by 529 s, each step found through the world (report 127's FOUND THROUGH THE WORLD).
- No season HUD element before the first weigh-in: PASS. The event chip first shows at 139.6 s, 3.5 s after the first weigh-in.
- PrizeTendDays ≥ 1: **not reached**.
  - The Trail's target was Bed1's TendAnchor from 493 s (the Season page's Show me) to 752 s.
  - The player left the North Walk at (69, -40) with one 50-stud straight move to (119, -39), past the route's turn north-east into the field's gate (about (78, -48), (88, -53), (98, -57)).
  - There it stood on Countryside ground, with the route behind its camera, for 116 s.
  - With an empty bag it read "Plant your Prize Pumpkin" as needing a seed and went back to the stall (766 s on).
