=== EXPERIENCE REPORT ===
Run: giant-pumpkin v2 drop 3 "room to breathe", fixes from fresh eyes run 1 and blind play (decision 53: W2, W3, W5)
Studio: 73b7c827-a7bd-4eeb-b16d-89d18dce8cca (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/96-experience-designer-drop3-fixes.md (returned here for the Game Master to file; I wrote no report file)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop3.md (A2, B2, E.5, decisions 24-31 and 49-55; Aiden's pick A "The Green"); my build reports/v2/83 and handoff 84; findings reports/v2/94, 93; world pass reports/v2/95
Mode: build

SUMMARY:
- W2: the Records Board's back now has its own painted face: planked wood with an ink border and nails, and a red roundel holding the gold rosette between two Patch Pumpkins. It is lit like the wood in shade and is clearly quieter than plot 1's glow on arrival.
- W3: both sides of the stall carry a seed-bag sign with a red tip pointing round the corner to the counter. No new words.
- W5: the trail dot is now a bigger warm-gold Neon core with an ink collar. It reads on sand, dark soil and the lawn, including where it crosses the new flower borders. No code changed and the part count is the same.

BUILT:
- ScreenGuis: none new or changed. 3 new SurfaceGuis, each with D3 = true set before it was parented:
  - Hub.RecordsBoard.BoardFrame.BackFaceGui (Right face, which looks north; 700x600; LightInfluence 1);
  - Hub.SeedStall.StallBody.SideGuiNorth (Right face, north) and SideGuiSouth (Left face, south) (350x550 each; LightInfluence 0.25, Brightness 1.05).
  Elements: 60 new instances under Map (32 + 14 + 14). FX templates: 0. Templates edited: ReplicatedStorage.Assets.Props.TrailDot (a 0.5-stud Part replaced by one UnionOperation).
- Mobile check: 844x390 issues 0, 1920x1080 issues 0, passes 2   Console clean: yes
  - No ScreenGui changed, so the top-band and jump-zone checks do not apply.
  - The new GUIs hold pictures only, so there is no 14 px text rule. Sizes from ui/v2-d3-99b's projection (pitch 10/15/20; 1920x1080 is about 2.77x these):
    - seed bag on the stall's side: 15.8-16.5 px from the nearest north-row and south-row gate fronts (the whole sign is 24 px); 28 px from fresh eyes 9's spot; 11.4-12.1 px from Patch2/Patch5's gates;
    - board-back roundel: 33-36 px from the Patch1/Patch2 arrivals, 50-53 px from plot 1;
    - trail-dot core: 9.5 / 7.0 / 4.6 / 3.2 px at 6 / 14 / 30 / 50 studs ahead, with the collar about 1.4x wider.
  - Pass 1 drew the seed bag at 13 px from a gate front. Pass 2 made the sign fill the lower wall, which brought it to 16 px.
- What each fix is:
  - W2: StallBody and BoardFrame are unions, so I raycast their faces first. The board's back is flat at z -47. The stall's sides are a lower wall (y 1..6) between corner posts, with an opening above where the keeper shows. Each sign paints only that lower wall, and the opening stays open.
  - W2 colour: a cream roundel was tried first, but the pale rosette did not read on cream. The red roundel echoes the front's red title band.
    - Measured in the arrival phone frame: the roundel's mean luminance is 0.18 against the wood's 0.10 (contrast 1.5).
    - Plot 1's glow ring is 0.59 against its soil's 0.14 (contrast 3.3), and the glow covers about 3x the area and pulses.
  - W5 choice: I put six candidates side by side on sand, lawn and soil at ClockTime 16.5 and judged them at phone pixel density (frames 00).
    - Today's cream dot vanishes on sand. Any bigger Neon gold reads, and the ink collar keeps it distinct on bright sand, straw and among the gold flower blocks.
    - Neon draws #ff8c1a as a deep gold.
    - Trail's own code works unchanged on a union copy: a clone took Position and Size x2 and back, and in play TrailSparkle attached and was enabled.
  - Flower borders: the dot spans 0.5..1.2 above the floor and the borders are 1.0 tall, so a dot standing inside a bed still shows its top. In play, 2 of 16 dots stood inside beds (East and West) and both show in frame 08. No HoverStuds lift and no lower borders are needed.
- Record and proof:
  - Chunks, each run as pasted from the file:
    - ui/v2-d3-07-board-back.luau (6,954 B, djb2 3049363710);
    - ui/v2-d3-08-stall-sides.luau (7,524 B, djb2 1355111747);
    - ui/v2-d3-09-trail-dot.luau (5,242 B, djb2 1419582464; MODE "undo" rebuilds the Drop 1 cube exactly);
    - ui/v2-d3-99b-verify-fixes.luau (read-only): PROBLEMS 0.
  - The board back and the side signs went through a trial. I destroyed my own trial copies and rebuilt both from the final files, so the place equals the files.
  - Every write chunk began with the place guard.
  - Swap check (the verify chunk):
    - the 3 SurfaceGuis are top-most D3 instances under Map (124 in all, 121 before), and no ancestor up to Map carries D3, so d3-90 undo stages exactly them;
    - no descendant carries its own mark, and there are 0 TextLabels, TextButtons or TextBoxes.
  - Final Edit state:
    - Layout "Drop3", 780 BaseParts under Map (unchanged), workspace holds only Map, Terrain and Camera (prototype folders XD3_TrailTest and XD3_DotProbe removed);
    - AgentHelpers left installed, Drop3Stage.New empty, 0 tags under ServerStorage, Lighting 16.5 / 2.2.
  - Two play sessions, both stopped; get_studio_state shows Edit. Phone frames used window.ps1 -Height 1150, device-view-v2, capture.ps1 and crop-device.py --min-hits 12, then window.ps1 -Maximize. Console: only "PlayerData: mode Memory".
  - Nothing saved or published. No script, part, Lighting or data touched.
- Which changes persist in both layouts:
  - The TrailDot template does (it lives in ReplicatedStorage, outside the swap).
  - The three SurfaceGuis do not: they are D3 pieces, staged in the Drop 2 layout.
  - No existing property of a Drop 2 piece was edited.
- Captures (reports/v2/96-design-captures/; 1:1 844x390 play frames unless named edit-):
  - 01-arrival-board-back-and-plot1-glow: the painted back beside the goal chip; the glow leads.
  - 02-plot1-board-back: blind #6's spot.
  - 03-trail-from-plot1-to-the-gate: the moment of fresh eyes 07.
  - 04-gate-front-trail-on-the-north-walk-and-the-stall: fresh eyes 08's spot; the dots are clear on the sand walk.
  - 05 and 09: the first, smaller signs.
  - 06-trail-across-the-green-from-the-east: looking into the low sun.
  - 07-the-green-from-fresh-eyes-frame-12-spot: W1.
  - 08-trail-over-both-flower-borders.
  - 10, 11, 12: the final signs from Patch1's gate front, fresh eyes 9's spot and the south approach.
  - 13-final-trail-dot-on-dark-soil-and-sand-phone-density: Edit, downscaled; also shows the board back and the stall's north sign in one view.
  - 00-* candidates at phone density, and edit-* before/after (board back, stall north and south, the dot candidates).
- W1 and W4, judged from the world-builder's captures and my frames:
  - The green reads as a dressed village green from frame 12's spot (frame 07): borders, the spawn ring with corner pumpkins, a picnic blanket, clusters and hay benches. It no longer reads as a bare lawn with a board on it.
  - The east field reads as a ploughed field (furrows, fence, hedge gateposts) from the weigh-in camera and overhead.
  - No GUI change is needed for either. The only geometric note is optional (HANDOFF).
- Rollback:
  - Destroy Map.Hub.RecordsBoard.BoardFrame.BackFaceGui and Map.Hub.SeedStall.StallBody.SideGuiNorth / SideGuiSouth.
  - Run ui/v2-d3-09-trail-dot.luau with MODE "undo".

PRINCIPLES CHECK:
- 1 World first: PASS — All three fixes are in the world, on the fair's own pieces and the trail's template. No panel, no ScreenGui.
- 2 Show, don't tell: PASS — The board's back says "prize records" with the gold rosette between two pumpkins. The stall's sides say "seeds, round this corner" with the seed bag and a red tip, the same picture-plus-tip grammar as the Signpost. The trail is a gold path. No words were added.
- 3 Every action answers back: PASS — No new action. The trail's pop on a Find seeds press and TrailSparkle are unchanged and work on the union copies (Size x2 and back proven on a clone; sparkle enabled in play).
- 4 One clear goal: PASS — No HUD change. The goal's path now shows where fresh eyes lost it: frames 03, 04, 06 and 08 against fresh eyes 07-09.
- 5 The fair is alive: PASS — The two set-backs that read as abandoned (the board's blank back, the stall's plain side) now have faces. W1 and W4 read as dressed in frame 07 and in the world-builder's captures.
- 6 Players' words: PASS — No new words at all (0 text objects in the 3 new GUIs).
- 7 Phone first: PASS — Measured and seen in 1:1 phone frames: the seed bag 16 px from the nearest gate fronts and 28 px at 16 studs, the roundel 33-36 px on arrival, the dots 7-10 px within 14 studs and still visible near 50 studs. The far, oblique Patch2/Patch5 gates (11-12 px) see the stall's front sign and the Signpost.
- 8 Calm, kind and honest: PASS — The back is painted in shade (LightInfluence 1), static, and measured quieter than the glow. The trail is warm gold with an ink rim: no red, no flashing (sparkle Rate 1 as before). No prices, prompts or countdowns.
- 9 Test hooks never shape the UI: PASS — Tests read Names, D3 marks and the attribute Look:
  - BackFaceGui.Rosette / .Medallion;
  - SideGuiNorth/South.Sign.Picture / .Tip;
  - Assets.Props.TrailDot (attribute Look).
  No text to hook, no TextBox.

HANDOFF:
- inline (build): 4 elements, 0 moments, 0 open questions. No Handoff out: line was given, so this block is the handoff. Nothing here needs new code.
- Hub.RecordsBoard.BoardFrame.BackFaceGui <- static (no script) : painted back; red roundel, gold rosette (rbxassetid://88928224188100), two Patch Pumpkins (rbxassetid://105287566497619), lit like the wood | motion none | sound none | fx none
- Hub.SeedStall.StallBody.SideGuiNorth / SideGuiSouth <- static (no script) : 4.6 x 4.2-stud cream sign on the lower wall, seed bag (rbxassetid://113306955136442), red tip pointing east to the counter | motion none | sound none | fx none
- ReplicatedStorage.Assets.Props.TrailDot <- Client.Trail (unchanged: clones up to Trail.MaxDots 16, lifts each by HoverStuds 0.5 + Size.Y/2) : 1.0 x 0.7 x 1.0 Neon union, core #ff8c1a, ink #4a2e1a collar; still 1 part a dot | motion the existing pop (pop/settle) | sound none | fx TrailSparkle (unchanged)
- luau-scripter: nothing to wire. No Balance or Content change requested; HoverStuds stays 0.5.
- world-builder: nothing required.
  - Optional, only if fresh eyes run 2 says the trail breaks at the lawn's edge: borders to 0.75 (the one constant in d3-59).
  - Optional, only if fresh eyes run 2 still sees a sand yard: Mud #8b6b45 furrows instead of Ground in EastStubble's rows.
- Game Master:
  - Re-baseline world/d3-drop3-inventory.json: +60 GUI entries under Map/Hub/RecordsBoard/BoardFrame/BackFaceGui and Map/Hub/SeedStall/StallBody/SideGui{North,South}. A later undo reports 124 staged pieces, not 121.
  - A Drop 2 hotfix under D.5 would ship the new TrailDot, which is layout-agnostic. Run v2-d3-09 MODE "undo" first if the hotfix must match v173 exactly.
  - A ui-designer finisher pass is optional: world GUIs only.

ISSUES:
#1 [LOW]: The applied inventory baseline lacks the 60 new GUI instances
Location: world/d3-drop3-inventory.json (3,829 entries) against Workspace.Map
Expected: the applied state equals the baseline.   Actual: +60 entries (BackFaceGui 32, SideGuiNorth 14, SideGuiSouth 14). BaseParts are unchanged at 780.
Impact: none for players; the next applied compare lists them as additions.
Fix: Game Master — re-run d3-01-inventory and re-baseline, or accept these 60 listed additions.

#2 [LOW]: The dots float a little higher over the green's middle
Location: Client.Trail waypoints near Hub.SpawnLocation (frames 06 and 08)
Expected: dot centres at floor + 0.85.   Actual: dots 5-11 of the east-to-stall route at y 1.93-2.45 instead of 1.85 (PathfindingService's navmesh heights near the spawn pad).
Impact: not noticeable at phone size; the line still reads.
Fix: none proposed (Trail and the navmesh are unchanged by request).

#3 [LOW]: On Patch1's arrival the goal chip covers the board back's upper half
Location: frame 01; HudGui goal chip over Hub.RecordsBoard.BoardFrame.BackFaceGui
Expected: n/a.   Actual: the roundel's lower half and the pumpkins show beside the chip.
Impact: none; the back is meant as a quiet accent and the glow leads.
Fix: none.

#4 [LOW]: The parked seed cart stands in front of the south sign's lower half
Location: FairPaths.CartRoute.CartStop (cart body x -52..-40, z 12.5..17.5), during each restock stop
Expected: south sign in view from the south walk.   Actual: hidden while the cart is parked.
Impact: brief; the cart's arrival is itself a signal for the stall.
Fix: none.

WAITING ON AIDEN:
- None

READY FOR REVIEW