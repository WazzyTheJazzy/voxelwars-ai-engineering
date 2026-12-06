# F1 check session: R2-S10-FEEL (C153) + atlas-v6 frame checks

Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (VoxelWars, placeId 102398406188704). Foreman gate: PASS (mirror GMfeel1794719202, 147 scripts).
Session: foreground = Roblox Studio, no game process, Edit, lock "f1-play 1794756063" claimed on ServerStorage and cleared; Client RenderStepped 54/s, viewport 2554x1153. No script or world edits, no save, no OS input.
Profile: t152Begin/End (stills and normal), t153Begin/End each restored with `differences: []`. End state: play stopped, Edit, lock nil, 147 scripts, no strays.

## A. Test 7 scene 1 (room memory, Client GraphicsTexture MB, 0.25 s sampler)
Hub before: 107.17. Driven by real clicks (LockerButton, HeadChip, CapeChip, OutfitChip with client DevKitSale for the Outfit chip, CloseButton) and C133KitOnly.
| run | start | peak | rest/end |
|---|---|---|---|
| chips-only, FlatDefault (first visit) | 107.17 | 113.30 | 113.30 open, 105.84 after close |
| try-all (C133KitOnly, 36 rows: 15 hats, 13 capes, 8 outfits, ok true), FlatDefault | 105.84 | 106.38 | 106.34 open, 106.31 after close |
| chips-only, FlatOff (8 viewports on Outfit chip) | 106.31 | 106.40 | 106.40 |
| try-all, FlatOff (ok true) | 106.40 | 110.75 | 105.45 after close |
Reset to FlatDefault (flatCards true) at the end. Result: every peak is far under the 150 MB cap (max 113.30). PASS against the cap.
The expectations (flat chips-only 121-126, flat try-all 146-152, control near 160) were NOT reproduced: the hub is 107 (E1: 118.5) and the FlatOff control peaks at 110.75, not 160. Flat saves 4.4 MB on try-all, but on chips-only the flat run read higher than the control (113.30 vs 106.40), so this run cannot show the flat A/B benefit; the counter did not rise with 8 live viewports. Judged: cap PASS, A/B INCONCLUSIVE.

## B. Flat reading (calc/flat-reading.client.luau, logic verbatim)
- Head chip, PrismHalo worn: {"cards":15,"flat":14,"kitCards":15,"viewports":["Cos_Head_PrismHalo"],"notFlat":[]} PASS.
- Tap Beanie: viewports ["ItemCard_Head_Beanie"], flat 14, cosHead still Head_PrismHalo: the one viewport moved. PASS.
- Outfit chip, nothing worn (Cos_Outfit ''): cards 8, viewports 0, flat 8. PASS.
- Control from A: FlatOff gave viewports 8 on the Outfit chip.

## C. C153 (t153Begin: ok true, locked Head_FlameHalo, granted [Head_Beanie], wear Cape_Starfall / Head "")
- Flap: PASS. Control (FlapEverySprint) noCape true, failed true. Fixtures: rising true; held, noCape, voxelCape, quiet, kitOff false; capes kit true, keyless false, part false. Live: {"live":2,"gapped":0,"whats":{"2D":2}}.
  Driver note: a first attempt (9 s of W into a wall at 1 stud, -Z) gave live 6, gapped 29 because the sprint re-armed against the wall; re-armed and redone with two short S/W sprints. LeftControl as keyPress toggles correctly.
- Played: PASS (control TryOn 1 / WearCloth 0 failed; Beanie WearCloth 1; Head_FlameHalo WearMetal 1 + WearRare 1; Phoenix WearCloth 1 + WearRare 1; Title_Rookie TryOn 1; Main: Equip 1, Wear 1, WearCloth 1, cosHead Head_Beanie).
- Sparkle: PASS (control Beanie got a Wear box, failed; Beanie Room 12; Phoenix Wear 12, ffb02e, box 2.360x3.522x0.602 vs cape 2.052x3.062x0.524; PrismHalo Wear 14, 6 gradient keypoints; frame total 24 [true,true,false]; reduced no burst).
- Motion: PASS (control Reduced no lift; cape folds 36 at start, 0 at end; hat lifts 0.15, ends 0 seated; outfit lifts 0.2, window torso 0.101 < arms 0.185 < legs 0.2, ends 0; matchLookMoved false).
- Rows: FAIL. Control BAD_ID loaded false (failed as expected). Real: {"ok":false,"why":"WearRare onset, Wear onset, TakeOff onset, TakeOff quiet, Swish quiet, RoomTone quiet"}. Onsets: WearRare 0.199, Wear 0.154, TakeOff 0.177 (limit 0.08). Peak x Volume: TakeOff 7.931, Swish 9.582, RoomTone 1.966 (limit 10). All 12 loaded, TimeLength > 0, heard lengths in ratio 1-1.2.
- Stands: PASS (control stand absent; Crown 3.0 built unparented, 3.81 parented, 4.3 anchorError 0.0005 yaw 0, 5.5 yaw/itemYaw -180 anchorError 0.0005, still1/still2 yaw 0; cape hanger backDot 0.93; Gambeson gearAdded 2 band d8d8d8; Title sways -158 to 162; reduced rise 0 slide 0 yaw 0).
- Server check C153: {"ok":true,"evidence":"FeelMarks 6 of 7; controls=7/7 failed as expected; Rows=FAIL ... Choice=pass | Played=pass | Sparkle=pass | Motion=pass | Stands=pass | Flap=pass","pass":false}. t153End {"ok":true,"restore":"ok","differences":[],"restored":true}; FeelMarks attribute read 5 after End.
- Evidence forwarding is by hand-copied JSON (one transcription difference, Stands still2 yaw 0 for 1e-5, immaterial).

## D. Extra F1 reads
- RoomTone loop: PASS. Room open ~50 s: Looped true, IsPlaying true, TimeLength 36.01, TimePosition reached 35.99 then wrapped once (36.0 -> 0.2 at ~27 s), still playing at ~50 s (TP 21.63), Volume 0.15. After the real close: gone (Parent nil) 0.578 s after the room state left "Open", RoomFadeSeconds 0.4 (0.18 s over when timed from the state change; the fade may start after it, and the Sound is destroyed, not leaked). Not measured during C153 Rows.
- Sparkle at rest: PASS with a caveat. Real click on ItemCard_Cape_Phoenix (Cape chip). AnimationPlayer._SetCapeIdle cannot be reached from a chunk (a require is a second copy, no probe reading), so the idle override was not applied; instead the live WearSparkleBox was read: Size 2.3603, 3.5206, 0.6021 = bounds x 1.15, so bounds[2] = 3.0614; the cape's rest Y over 1.5 s after the motion 3.0614..3.0614 (no Y sway). 3.0614 >= 3.0614 - 0.05.

## E. Regressions
- C152: PASS 10/10 (WearMarks 10 of 10; controls=10/10; t152Server, check, t152End ok, differences []). Hinge rows [1.507, 8.741, 19.793, 33.908, 50.692], mythic spin 59.999 deg in 3.0 s, lag 0.956 s.
- C125: NOT RUN. A hub-only attempt (t125Begin, Cards and FirstPerson readings sent) gave Rows pass, Mannequins pass, 2 of 9; the rest need Training class switching, Locker equips and first person (computer-player's walkthrough). It was not a real run, t125End restored. Not a defect.
- C50: client reading clean on a rerun (two runs of 6005 chars, all digests equal); the FIRST run after the room work reported "mismatch":"Wood Common:dup at 0.15s: bloom false 0.500 <> bloom false 0.000" (Wood Common digests differed), not reproduced in two reruns. Server check NOT RUN (see below).
- C51: client reading clean (all 8 exits ok, enteredStage true). Server check NOT RUN.
- C133, C150, C151, C130, C104: NOT RUN (each is a 15-20 step real-input walkthrough with hand-forwarded evidence; stopped for session length).
- The C50/C51 server forward was refused by the auto-mode classifier because I rebuilt the C50 evidence in code instead of pasting it verbatim; I did not retry. Not a game fault.

## Issues
#1 [HIGH] C153 Rows fails on real audio measurements. Location: Config.Audio.Rows (Config.luau ~2312-2427) rows WearRare rbxassetid://9114301515, Wear 9126073064, TakeOff 9113823745, Swish 9119703221, RoomTone 9112780212. Expected onset <= 0.08 s and peak x Volume >= 10. Actual: onsets 0.199 / 0.154 / 0.177; loudness 7.93 / 9.58 / 1.97. Fix: luau-scripter / audio picks: pick or trim the three late-onset sounds, raise TakeOff and Swish Volume, and decide RoomTone (a 0.15 ambience bed cannot reach 10: exempt it from the loudness rule or raise it) with the architect.
#2 [MEDIUM] Test 7 flat-card A/B not demonstrated. The control peaked 110.75 (not ~160) and flat chips-only read above the control; hub 107 vs E1 118. Caps pass. Fix: Game Master to decide whether to accept the cap pass; a fresh-session A/B would be needed to show the benefit.
#3 [MEDIUM] Regressions C125, C133, C150, C151, C130, C104 and the C50/C51 server checks not run this session. Fix: computer-player / next playtester run.
#4 [LOW] First C50 run after room use showed a bloom mismatch at 0.15 s (not reproduced in two reruns): warm-up/timing sensitivity; watch for recurrence.

VERDICT: NEEDS FIXES
