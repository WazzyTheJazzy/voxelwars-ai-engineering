=== EXPERIENCE REPORT ===
Run: giant-pumpkin v2 drop 3 "room to breathe" (one-shot folder mode; the environment drop)
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/83-experience-designer-build-drop3.md (returned here; the Game Master files it)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop3.md (E.5, B2, C3, C4, F Test 5, decisions 1-20)
Mode: build

SUMMARY: Everything E.5 asks for is built, and two play sessions in the Drop 3 layout showed each script filling it:
- the arch title, the eight signpost faces (picture plus word), the "Players' best" tab on the Records Board and the re-laid plates with GrowerMark;
- ChimneySmoke, PondRipple and the Bird prop. The smoke and ripples were attached, and a flight of 7 birds flew BirdLoop.
The required 14 px lines pass at 844x390: plate names 14.2-15.1 px from the ViewMark, the sub-line 14.9-15.5 px at the board, the arch 14.1-27.6 px. Two lines cannot pass on parts this size (the signpost words and "Fair grower"; ISSUES #1, #2). The session ended with undo: ROUND TRIP EQUAL, and the Drop 2 board and plates draw exactly as before.

SPEC: T-Interactive/games/giant-pumpkin/reports/v2/76-experience-spec-drop3.md (input, unchanged)

BUILT:
- ScreenGuis: none new or changed. 9 new SurfaceGuis:
  - FairArch.SignBoard.SignGui (Face Front, 700x150);
  - Signpost.Board_Stall/Stage/Patches/Records.FrontGui and BackGui (360x140 each).
  Elements: 55 new GuiObjects plus 43 UI modifiers. 34 of the new instances are D3-marked children of Drop 2 pieces:
  - Records Board: SubTab, SubTabShadow, and a Drop3Scale on Title, RowStrip1-3 and Row1-3;
  - each plate: GrowerMark, plus Drop3Scale/Drop3Fit on NameLabel, LbsLabel and EmptyLabel, Drop3Shape on SunHat, and Plate3's hat scale.
  SubLabel is re-laid. 19 Drop 2 GuiObjects were re-anchored with their Drop 2 rectangles unchanged.
  FX templates: 2 (Assets.Fx.ChimneySmoke, Assets.Fx.PondRipple) and 1 prop (Assets.Props.Bird, a 1.5x0.5x1.5 voxel union with 44 triangles). Templates edited: none of the Drop 1/2 ones.
- Mobile check: 844x390 issues 2 (signpost words 6.0-10.7 px, GrowerMark 3.3-5.2 px), 1920x1080 issues 1 (Plate3 GrowerMark about 9 px), passes 3. Console clean: yes.
  - Pass 1: the names at 1.9 gave 13.8 px at a 20° pitch.
  - Pass 2: Plate3 re-stacked, and the board's room taken from the title instead of the rows.
  - Pass 3: all names at 2.0 (92 px).
  - There is no ScreenGui change, so the top-band and jump-zone checks do not apply. The console showed only "PlayerData: mode Memory" in Edit and in both play sessions.
- Method and proof:
  - Pasting the tools:
    - d3-12-terrain was pasted with MODE "clear".
    - d3-90-swap.luau and d3-01-inventory.luau were pasted inside hash checks before they ran (33,260 bytes / djb2 48576680 and 4,880 / 488376422).
  - Apply ran, then:
    - chunks ui/v2-d3-01 to 06c ran, each starting with the Place guard;
    - read-backs (inspect_instance on TitleLabel, a Board_Stage Picture, Plate3 GrowerMark and SubTab);
    - ui/v2-d3-99-verify.luau ended with 0 problems.
  - Undo staged 104 pieces: the 70 earlier ones plus my 34. Status: 303 staged parts, 484 under Map, 0 tags under ServerStorage, 0 bookkeeping attributes.
  - Inventory pages 1-4 assembled to 3,327 entries. Compare: ROUND TRIP: EQUAL (exit 0).
  - The round trip cannot see GUI properties. A before/after dump of the 58 Drop 2 plate and board GuiObjects showed 0 differences.
  - Nothing was saved or published. No script was touched. Studio is in Edit, and there are no XD3 leftovers.
- Captures (T-Interactive/games/giant-pumpkin/reports/v2/83-design-captures/):
  - Method: front.ps1 first. The viewport is 296x481, so the 844x390 frames use the rolled-camera crop at about 0.57x density. Raw JPGs sit beside them.
  - play-podium-from-viewmark-844x390.png: play, the real writes (Theo, Fern readable; the avatar covers 1st place).
  - play-signpost-from-the-green-844x390.png: play.
  - podium-from-viewmark-844x390.png: Edit, samples, no avatar.
  - plates-three-close-final-844x390.png: final sizes, samples.
  - close-plate1/2/3: portrait close-ups. Plate1's still shows the Edit HUD overlay.
  - records-board-wide-844x390.png: Drop 3 board with the tab.
  - records-board-from-the-green-bunting-pole-in-front.jpg: evidence for ISSUES #3.
  - signpost-wide-844x390.png.
  - arch-from-the-road / arch-sign-close-844x390.png: a temporary copy of the staged arch, previewed in the Drop 2 world, then deleted.
  - chimney-smoke-close-844x390.png, close-pond-ripple-duck1-edit.jpg, close-birds-from-below-edit.jpg: Edit previews on temporary holders, removed.

PRINCIPLES CHECK:
- 1 World first: PASS — All of it is world text on the fair's own pieces: the arch, the signpost, the board and the plates. No panel, no ScreenGui.
- 2 Show, don't tell: PASS — The signpost leads with pictures beside a red pointing tip with a chevron. The pictures show at 15-21 px from 6-10 studs: the seed bag, the bell (the weigh-off's HUD and podium mark), a plot and the board's own gold rosette. A grower's plate says "grower" first with the straw face and sun hat. The farm says "lived in" with smoke, wakes and birds.
- 3 Every action answers back: PASS — No new action. The plate medal keeps its PopScale. Drop 1/2 moments, sounds and FX are untouched.
- 4 One clear goal: PASS — No HUD change, and nothing competes with the goal chip.
- 5 The fair is alive: PASS — Seen in play: ChimneySmoke at the ChimneyTop, PondRipple on all three ducks at the waterline (world y 0.04) and a 7-bird flight on BirdLoop. ActiveMovers was 12.
- 6 Players' words: PASS — "Giant Pumpkin Weigh-Off", "Seeds", "Weigh-Off", "Patches", "Records", "Players' best", "Fair grower", lbs. No system numbers, no dates. Each sample equals the Content words the server writes.
- 7 Phone first: RISK — The required lines pass: names 14.2-15.1 px from the ViewMark, sub-line 14.9-15.5 px at the board, arch 14.1-27.6 px from 10-20 studs. The signpost words (6.0-10.7 px) and "Fair grower" (3.3-5.2 px) cannot reach 14 px on 1.4- and 2.5-stud parts. Player names longer than about 5 letters end in "..." on Drop 3 plates.
- 8 Calm, kind and honest: PASS — No countdowns, prices or dates. The smoke is soft warm grey and the birds are friendly. The patches picture is the plot art the Extra Plot pass card also uses (no price, no prompt; ISSUES #6 offers a plain plot).
- 9 Test hooks never shape the UI: PASS — Tests read Names, D3 marks and Visible:
  - SignGui.TitleLabel;
  - Board_*.FrontGui/BackGui.Picture/WordLabel;
  - BoardGui.SubLabel;
  - PlateGui.GrowerMark.
  No TextBox anywhere.

HANDOFF:
- T-Interactive/games/giant-pumpkin/reports/v2/84-experience-handoff-drop3.md (build): 13 elements, 0 moments, 4 open questions
- FairArch.SignBoard.SignGui.TitleLabel <- StageService.writeStaticSigns (Text.ArchTitle) : "Giant Pumpkin" / "Weigh-Off", Luckiest Guy 70, fair red, Front face (west) | motion none | sound none | fx none
- Signpost.Board_*.{FrontGui,BackGui}.WordLabel <- StageService.writeStaticSigns (Text.Signpost*) : Nunito Heavy 64 (Weigh-Off 48) beside the picture | motion none | sound none | fx none
- Signpost.Board_*.{FrontGui,BackGui}.Picture <- static : SeedBag, Bell, Pass_ExtraSlot, Rosette_Gold, 124 px next to the red tip that points at the place | motion none | sound none | fx none
- RecordsBoard.BoardFace.BoardGui.SubLabel (+ SubTab, SubTabShadow) <- StageService.writeStaticSigns (Text.BoardSubtitle) : "Players' best" on a cream tab under the band. Drop 3 only: the title is 85% and the rows 96% | motion none | sound none | fx none
- Podium.Plate1..3.PlateGui.GrowerMark <- Podium.writePlate (Copy.PlateGrowerMark; Visible on growers only) : "Fair grower" in red under the name, 32 px (Plate3 22) | motion with its plate | sound none | fx none
- PlateGui.NameLabel/LbsLabel/EmptyLabel/SunHat <- Podium.writePlate (unchanged) : Drop 3 sizes come from D3 children (name 92 px; lbs 45.6, Plate3 30; hat in the lbs row) | motion unchanged (medal PopScale) | sound unchanged | fx unchanged
- Assets.Fx.ChimneySmoke <- CountrysideLife.attachFx (Fx.attach at each ChimneyTop) : thin warm-grey wisp, Rate 2 | motion continuous | sound none | fx ChimneySmoke
- Assets.Fx.PondRipple <- CountrysideLife.attachFx (Fx.attach on each Duck part at the template CFrame (0, -0.46, 0)) : soft rings that stay put, a short wake, Rate 1 a duck | motion continuous | sound none (CountryQuack is the code's) | fx PondRipple
- Assets.Props.Bird <- CountrysideLife.buildBirds (7 clones, shown during flights) : one-part voxel bird, front -Z, inert, no shadow | motion the code's bob and roll | sound none | fx none

ISSUES:
#1 [MEDIUM]: Signpost words cannot reach 14 px on 3.6 x 1.4 boards
Location: Workspace.Map.Hub.Signpost.Board_*.{FrontGui,BackGui}.WordLabel
Expected: 14 px at 844x390 from the audience spot (Test 5).   Actual:
- 6.0-10.7 px from 6-10 studs in front of each face, with each word as large as its board allows (64 px; Weigh-Off 48).
- 14 px from 6 studs would need about 0.95-stud letters ("Weigh-Off" about 3.6 studs wide plus the picture), on a board about 6 x 2.
- The pictures read 15-21 px from the same spots.
Impact: on a phone the signpost is read by its pictures and pointing tips. The words confirm up close and on desktop (17-30 px at 1080p).
Fix: architect / Game Master — accept for Test 5 with the pictures as the sign (principle 2), or world-builder — boards about 6 x 2 studs, then I re-lay the faces.

#2 [MEDIUM]: "Fair grower" (GrowerMark) cannot reach 14 px on a 5-stud plate
Location: Workspace.Map.Hub.Podium.Plate1..3.PlateGui.GrowerMark
Expected: 14 px from the ViewMark (Test 5 lists GrowerMark).   Actual:
- 4.9-5.2 px (Plate1/2) and 3.3-3.5 px (Plate3); about 14 and 9 px on a 1920x1080 desktop.
- 14 px would need about 90 px text, which makes "Fair grower" 6.6 studs wide on a 5-stud plate. The name is the plate's 14 px line.
Impact: on phones the straw face and sun hat say "fair grower"; the words confirm on desktop and up close.
Fix: architect / Game Master — accept for Test 5 (the name is the 14 px line; the mark is a confirmation).

#3 [MEDIUM]: A bunting pole stands in front of the Records Board's centre
Location: Workspace.Map.Hub.Decor.BuntingLine_North and BuntingPoleColliders, pole at (-22, y, -38.5); the board face is at (-22, 6, -45)
Expected: the board's viewing line clear (B5 zone 4 spirit).   Actual:
- The pole stands 6.5 studs in front of the board, on its centre line.
- Rays from (-22, 6, -30.5 / -20 / -10 / 0) all hit the pole collider at z -38.
- From anywhere due south on the green it splits the board (capture records-board-from-the-green-bunting-pole-in-front.jpg).
Impact: a player who walks up to read the records has the pole across the title, the tab and the rows, and bumps into the collider.
Fix: world-builder — move that north-line pole off x -22 (for example x -32, keeping 4 studs from the Trail routes). Then re-run Test 4 b/d and B5 zone 4.

#4 [LOW]: Long player names end in "..." on Drop 3 plates
Location: PlateGui.NameLabel (92 px, 276 px wide)
Expected: whole names at 14 px.   Actual:
- About 5-6 letters show whole: Mabel 203 px; "Partydude896" becomes "Party...".
- This is the cost of 14 px from the ViewMark. Full names stay on the contest card, the mini podium and the host's line.
- Content.FairGrowers' comment ("9 characters ... beside the sun hat") is stale for Drop 3.
Impact: a long-named player recognises their plate by its first letters and medal.
Fix: luau-scripter — reword the FairGrowers comment and decision 14 #6's note to "5 letters whole on a Drop 3 plate" (handoff 6.1; comment only).

#5 [LOW]: Records rows stay under 14 px (pre-existing)
Location: BoardGui.Row1..3
Expected: 14 px.   Actual: 12.6-12.7 px at the board and 11.1-11.3 px from 4 studs. Drop 2 was about 13 px. In Drop 3 the rows are 4% smaller to fit the tab.
Impact: phone players read records better from the HUD's shouts than from the board.
Fix: architect — a later board pass (shorter row copy, bigger type); out of Drop 3 scope.

#6 [LOW]: Two signpost pictures are stand-ins
Location: Signpost.Board_Stage.{Front,Back}Gui.Picture (Bell), Board_Patches.{Front,Back}Gui.Picture (Pass_ExtraSlot)
Expected: a scale picture for the stage and a plain plot picture for the patches.   Actual:
- Portraits has no scale; the bell (the weigh-off's own mark) stands in.
- The only plot picture is the Extra Plot pass icon (it carries the pass's little sign).
Impact: small. The stage board reads as "weigh-off", and the patches picture echoes a store card.
Fix: Game Master — render and upload "Scale" and "Plot" (the bed with a sprout, no sign) if wanted. Then set Picture.Image on those 4 ImageLabels (no code).

#7 [LOW]: No play-mode device-view frame was possible
Location: tools/device-view-v2.luau on this machine (screen 1024x768, Studio viewport 296x481)
Expected: a 1:1 844x390 device-view frame (decision 16).   Actual:
- device-view-v2 needs a viewport at least 852 px wide.
- Text sizes come from the projection arithmetic (ui/v2-d3-99-verify.luau) plus rolled-camera play and Edit frames at about 0.57x density.
- Rendering itself was fine: RenderStepped about 25/s after front.ps1.
Impact: no human-density phone frame of the plates exists yet.
Fix: Game Master — take a device-view frame on a larger screen before release if wanted.

#8 [LOW]: From the ViewMark the avatar covers the 1st-place plate
Location: Hub.Podium.ViewMark (37, 1.1, -19), on the podium's centre line
Expected: all three plates visible from the watch spot.   Actual: with the camera facing the podium square on, the avatar stands in front of Plate1 (play frame). This is ordinary third-person occlusion; a small turn shows it.
Impact: a player who stops on the mark may see 2nd and 3rd but not the winner until they turn.
Fix: none proposed; noted for fresh eyes.

WAITING ON AIDEN:
- None

READY FOR REVIEW