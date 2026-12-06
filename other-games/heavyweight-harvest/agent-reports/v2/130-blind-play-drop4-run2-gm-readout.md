# Blind play run 2, Drop 4: the Game Master's read-out (2026-10-16)

The recorders ran inside the blind session (report 130), on the build after fix round 2 (reports 128-129, mirror 420b66a). Their summaries were computed in Studio. Then the session was stopped and ServerStorage's DevSeasonClock (1792771500, Fri 23 Oct 16:05 UTC) was removed. The player read none of this during play. One difference from run 1: the player was told to move in hops of 20 studs or less at normal speed and to aim at the farthest thing it could see (a thumb's walk). The game was not described.

## Server (`_G.BlindTrack`)

- samples 7000 (the cap), t 0.02 .. 1858.71 s
- TutorialStep/PumpkinsSold/PrizeTendDays: ts0 ps0 pd0 @0.0 | ts1 @115.3 | ts2 @131.3 | ts3 ps1 @165.2 | ts4 @372.3 | ts5 @546.7 | ts6 @550.7 | ts6 ps2 @682.1 | **ts6 ps2 pd1 @1540.8**
- milestones: first weigh-in 165.2 s, second 682.1 s, the field 1334.3 s, **the Prize tended (planted) 1540.8 s**
- walk from Patch1 to the field after the second weigh-in: 601.1 s. This includes the 5-minute tool hang at (47, -43) from about 934 to 1205 s (report 130, round 31), and the field entry to the tend took 206.5 s in 18-stud hops.
- the route (one point per 30 s): (-44,-71) arrival · (-34,-58) plot · (-42,-42) North Walk · (-40,-12) the stall's north end · (-43,-12) · (-37,-6) the CustomerMark porch · (-28,-21) · back to (-42,-49) Patch1 · (-40,-34) · (-22,-29) · (-5,-34) · (13,-39) · (30,-41) · (47,-43), the hang · (65,-44) · (78,-50) · (92,-58) the field's gate · (100,-74) · (96,-93) · (94,-110) the FieldPath · (108,-123) onto Bed1's north half · (113,-138) Bed1's tend spot
- player at the end: Coins 427, PumpkinsSold 2, TutorialStep 6, **PrizeTendDays 1, PrizeLbs 200**, PrizeTendsToday 1, PrizeReady false, PrizeNextTendAt 1792783856, SlotsUnlocked 2, Heaviest 101
- the Prize model: `Workspace.Runtime.Prize.Prize_45671162` at (116, 2.63, -129), 3.51 x 3.26 x 3.51, 5 parts all visible; Lbs 200, BedIndex 1, Medal 0, Face 0, OwnerUserId 45671162
- Bed1: Soil at (116, 0.5, -129), 24 x 1 x 24; the TendAnchor at (116, 2.5, -142), the bed's south edge, 13 studs from the pumpkin at the bed's centre

## Client (`_G.BlindHud`)

HUD log 28 lines; season HUD before the first weigh-in: **none (PASS)**.

```
0.5 ec=0 gk=FirstRibbon pb=0 st=1 tr=Workspace.Map.Patches.Patch1.Slot1 ps=0 ts=0
165.2 ec=0 gk=FirstRibbon pb=0 st=1 tr= ps=1 ts=3
169.5 ec=1 gk=FirstRibbon pb=0 st=1 tr= ps=1 ts=3
170.0 ec=1 gk=FirstRibbon pb=0 st=1 tr=Workspace.Map.Hub.SeedStall.CustomerMark ps=1 ts=3
172.1 ec=1 gk=Ribbon pb=0 st=1 tr=Workspace.Map.Hub.SeedStall.CustomerMark ps=1 ts=3
351.5 ec=0 gk=Ribbon pb=0 st=1 tr= ps=1 ts=3
372.5 ec=0 gk=Ribbon pb=0 st=1 tr=Workspace.Map.Patches.Patch1.Slot1 ps=1 ts=4
546.9 ec=1 gk=Ribbon pb=0 st=1 tr= ps=1 ts=5
551.0 ec=1 gk=Ribbon pb=0 st=1 tr= ps=1 ts=6
682.4 ec=0 gk=Ribbon pb=0 st=1 tr= ps=2 ts=6
689.1 ec=1 gk=Prize pb=0 st=1 tr=Workspace.Map.FestivalField.PrizeBeds.Bed1.TendAnchor ps=2 ts=6
1519.7 ec=0 gk=Prize pb=0 st=1 tr= ps=2 ts=6
1541.1 ec=0 gk=Prize pb=1 st=1 tr= ps=2 ts=6
1544.2 ec=0 gk=Prize pb=0 st=1 tr= ps=2 ts=6
1547.2 ec=0 gk=Plot pb=0 st=1 tr=Workspace.Map.Patches.Patch1.Slot2.PriceSign ps=2 ts=6
```

(Lines where only the event chip stepped aside or back are left out; the full log has 28 lines.)

- The Prize goal and the Trail to Bed1's TendAnchor came 7 s after the second weigh-in (689 s). The Trail hid on arrival (1519.7 s, within ArriveStuds). The banner "Your Prize Pumpkin!" showed for 3.1 s right after the tend (1541.1-1544.2 s). Then the chip moved to the next goal (a new plot).

## The planting moment, from the player's camera (Client, after the run)

- root (113.0, 4.6, -138.2); camera at (110.5, 9.4, -126.4), look (0.20, -0.26, -0.94): facing south, away from the bed's centre.
- The Prize at (116, 1, -129) is **not on screen**: viewport point (1970, 1597) on a 1153-tall view, depth 5.7. The camera hangs almost over it, so it falls below the frame.
- The Trail led the player across Bed1's north half to the TendAnchor on the bed's south edge. A player who follows it plants, and later tends, facing away from their own pumpkin. Signature moment 1 ("the sprout pops in your named bed") happens behind the camera.

## The stall's north end

- The player stopped at (-40.1, -12.1) and (-43.3, -12.0) at the stall's north end. The big seed-bag sign faces the North Walk there. Those spots are 13.1 and 14.6 studs flat from the CustomerMark, beyond OpenStuds 12, so there was no bubble and E did nothing, consistently since fix round 2. 3D they are 12.3 and 12.9 studs from the Counter, inside the prompt's 15-stud reach.
- Following the dots round to the porch, it got the bubble and the first-visit auto-open at (-37, -6).
- Both blind runs stopped first at this end, which reads as the stall's front from the patches.
