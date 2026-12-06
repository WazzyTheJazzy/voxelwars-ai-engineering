=== WORLD BUILT ===
Cycle: 2 (HYPE DROP: sound, polish and "Showtime" moments), world-builder run 4, world fixes
Studio: 7a8d5654-fb4d-4b62-8b01-fef5151bc401 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/c2/world-builder-4-world-fixes.md (written; same text as below)
Task: buglist #4 (inset PlateGui on the 8 booths) and #16 (b) (optional WideShot retune)

BUILD TYPE: detail
LIGHTING: skipped (not part of this task; base Lighting untouched, read back after the run: ClockTime 23.0, Brightness 1.20, Ambient 90,74,128, OutdoorAmbient 110,92,156)

RESULT: #4 is fixed in Studio on all 8 booths (proved with exact occlusion numbers; no screenshot was possible, see VERIFICATION). #16 (b) was skipped on purpose: the requested framing cannot hold with every booth and the Wings in frame at 16:9 (ISSUES #1), so Arena.WideShot is unchanged. Edit mode throughout; no play session, no save, no publish.

ZONES BUILT:
- Map/Booths: 272 parts, 24 lights, openings: none, CameraPoint: yes (8, unchanged). Nothing built: no part, light, tag, attribute or instance added or removed. Only Position.X.Scale and Size.X.Scale of the four PlateGui TextLabels on each of Booth1..Booth8 changed (32 labels).
- Map/Arena: 64 parts, 2 lights, openings: none, CameraPoint: yes (WideShot, unchanged, not retuned)
- Map/Wings: 4 parts, 2 lights, openings: none, CameraPoint: no (unchanged)

CHANGES, #4 (identical on Booth1..Booth8; canvas 800 x 200 px = the 8 x 2 stud plate at PixelsPerStud 100; y, height and TextSize untouched):
  label        x / width before   px before   x / width after    px after   TextSize   alignment
  NameLabel    0.030 / 0.940      24..776      0.100 / 0.800      80..720    80         Center
  VenueLabel   0.040 / 0.300      32..272      0.130 / 0.290      104..336   48         Left
  FansLabel    0.360 / 0.320      288..544     0.420 / 0.245      336..532   48         Center
  TrophyLabel  0.700 / 0.260      560..768     0.665 / 0.205      532..696   48         Right
- The three bottom boxes tile 0.13..0.87 exactly (0.13 + 0.29 = 0.42, + 0.245 = 0.665, + 0.205 = 0.87), so they never overlap. The brief's 1 stud clearance holds: the closest bottom-label edge to a plate edge is 1.040 studs (read back on all 8). FansLabel's centre moved from 0.52 to 0.5425 (the longest venue name, "Space Stage", leaves no room to centre it on 0.5).
- Fit, measured with TextService:GetTextBoundsAsync on each label's own font (Sarpanch Bold) and TextSize before the write (the chunk refuses to run otherwise): VenueLabel 232 px holds "Space Stage" 226.4 px (slack 5.6); FansLabel 196 px holds the widest "999.9M" string 190.4 px (slack 5.6); TrophyLabel 164 px holds 4 digits with a comma (9,999) 159.2 px (slack 4.8). Every venue name and every fans string the old boxes showed in full still shows in full; the exceptions are trophy counts of 5 or more digits (for example 12,345 = 170.4 px, not realistic for boss clears) and some wide display names (ISSUES #3).
- Template / runtime copies: none exist. The only PlateGui and NamePlate instances in the whole DataModel are the eight booth ones (searched by name in every service). StageService only writes the four labels' .Text (script_grep: PlateGui, NamePlate, VenueLabel, TrophyLabel; it finds the labels by name, never lays them out, never clones a plate). Assets.ScreenGuis.booth = { NamePlate = "PlateGui" } is Main's existence / PixelsPerStud audit and is still satisfied (names, classes and PixelsPerStud 100 unchanged). No script touched. Nothing named Bar1..Bar3 or any other Neon-contract name was added (no instance added to Workspace.Map at all).
- The Phase 0 build chunk carried the old values, so a rebuild would bring #4 back; its label lines now hold the new values (world/p0-w2-1-booths-build.luau, with a comment), as that file already does for CameraPoint y 10.5.

PROJECTION NUMBERS, #4 (exact ray-versus-oriented-box test from Booth4's CameraPoint (cx, 10.5, 10), Fov 50, to sample points on the plate's Back face, on a temporary clone of Booth4 with the Club backdrop (Templates.Venues.club at (cx, 4, -42)) and the confetti gear (CannonL / CannonR on Anchor_confetti). Club-state sample texts: name "DJ_Player123", venue "Club", fans "12,345", trophies "99". The test is exact for boxes and conservative for the cannon meshes (their CanQuery is false, so a Raycast cannot see them); all 8 booths have the same geometry relative to cx):
- Hidden plate x (rows y 0.30 and 0.77): 0.000..0.120 by CannonL and 0.880..1.000 by CannonR, i.e. the outer 0.96 stud each side (the architect estimated about 0.8 stud by projection; the box test, which is conservative for the mesh, gives 0.96).
- BEFORE (old layout): VenueLabel "Club" text px 32..111, 66 px blocked (px 32..96, only "ub" left: reproduces #4). TrophyLabel text px 666..768, 64 px blocked (px 704..766, digits and the cup's right side). NameLabel 0 and FansLabel 0 blocked. Total 130 px of label text hidden.
- AFTER (new layout): VenueLabel text px 104..183 (fx 0.130..0.229): 0 blocked. FansLabel px 349..519: 0. TrophyLabel px 594..696 (fx 0.743..0.870): 0. NameLabel px 197..603: 0. Total 0 px hidden.
- Margin: the venue text starts 0.010 of the plate (8 px, 0.08 stud) clear of the hidden zone, the trophy text ends 0.08 stud clear. The booth camera's ShakeStuds 0.35 moves the zone edge by at most 0.052 stud on the plate plane (factor 1 - 32.5 / 28.3 = -0.148 for the cannon's front edge), so the shake does not bring it back. The NameLabel's box edges (0.10 / 0.90) reach 16 px into the zone, but its centred text only gets there when it is about 640 px wide (see ISSUES #3).
- Gear at the Club: venueMin 1 gear (lightbars, haze, speakers, confetti) and venueMin 2 gear (lasers, ledpanels, mirrorball) are available; the only piece that stands in front of the plate is the Confetti Cannon, so #4 is closed for Garage and Club. With all 11 gear pieces on their anchors (numeric test only, removed before the camera step) the Pyro Cannons (sparks, venueMin 3) add two more occluders: see ISSUES #2.

PROJECTION NUMBERS, #16 (b) (c2-w4-5, read-only, real part geometry; frame y 0 = top, 1 = bottom; Roblox's vertical FOV is fixed, so frame y is the same at 16:9 and 844x390; |ndcX| > 1 is outside the frame; must-stay-in-frame = every corner of Booth1 + Booth8's visible parts and all 36 fan cards, all 4 Wings parts, the HeadlineScreen):
  camera (WideFov 60)                                    pitch   wall y         deck front   16:9 outside / max|ndcX|                         844x390 outside / max|ndcX|
  CURRENT lookAt((0,30,100),(0,16,-40)), as built        5.71    0.390..0.531   0.602        none / 0.861                                      none / 0.707
  SPEC (wall .25..45, deck .62) lookAt((0,49.545,52.475),(0,6.528,-40))
                                                         24.95   0.251..0.451   0.621        Wings 32 of 32 corners, booths 218 of 432 / 1.315  Wings 14 of 32, booths 24 of 432 / 1.080
  NO-CROP best lookAt((0,41,82.5),(0,14.2475,-40))       12.32   0.359..0.517   0.620        none / 0.987                                      none / 0.811
- Why the numbers cannot hold: a wall that is 0.20 of the frame height fixes (distance x tan(WideFov / 2)) at 60 studs, so at 16:9 the half-width at the wall is about 107 studs (the wall's +-96 fits), but the deck front is 29 studs nearer, where the half-width shrinks to about 85-89 studs, while the outer booths reach +-95 (glow strip, fan slots) and the Wings +-111. Solved offline for WideFov 30..60 the deck-front half-width stays 85-91 studs at 16:9, so no WideFov in that range fixes it (the narrowest, 30, needs a camera near (0, 98, 149), over 200 studs from the wall).
- Decision: skipped, as the brief allows when the change hurts the framing of the booths. Old CFrame = new CFrame = lookAt((0, 30, 100), (0, 16, -40)) (position (0, 30, 100), look vector (0, -0.0995, -0.9950)), tag CameraPoint, BoothIndex 0, Camera.WideFov 60 unchanged.

TAGGED OBJECTS:
- None created or changed. Counts read after the run, all as the tags table: Booth 8 (BoothIndex 1-8), CameraPoint 9 (BoothIndex 0-8: 8 booth points + Arena.WideShot), CrowdFan 144, CrowdField 32, AgentMarker 8, HeadlineScreen 1
- CameraPoint: 9 (unchanged)

ASSETS INSERTED:
- None

VERIFICATION:
- Unanchored parts: 0 (0 of 340 under Workspace.Map), default-named instances: 0 (nothing created; the temporary stage was destroyed)
- Decorative or thin parts with CanCollide=true: 0 (no part created or changed)
- Untagged slabs with CanCollide=false: 0 (no part created or changed)
- Interactive objects inside solid geometry: 0 (no tagged object created or moved)
- Sealed openings: 0 (no openings in this zone set)
- Tag counts match the tags table: yes (unchanged, listed above)
- PlateGui read-back, fresh query after the run: all 32 labels inside the brief (Name 0.10..0.90; Venue / Fans / Trophy within 0.13..0.87, boxes disjoint), TextSize 80 / 48 / 48 / 48, y 0.04 / 0.6 and height 0.52 / 0.34 unchanged, TextTruncate AtEnd, no TextScaled / TextWrapped, X offsets 0; a property fingerprint (text, font, alignment, colour, ZIndex, Visible, Y, height, anchor) was identical before and after for every label
- Camera: Studio viewport camera restored EXACTLY from the stash taken before the first change (Scriptable, Fov 70, CFrame (0, 14, 30) looking down 18.4 degrees, Focus (0, 7.67543983, 11.0263405); max component difference 0 on both CFrame and Focus). Workspace is back to Map, Terrain, Camera; the BaseParts under Map are 340 as at the start; nothing named WB4 or ClubStage exists anywhere in the DataModel
- Console errors or warnings after build: 0 from this run. The console holds two older play-session lines (PlayerData Memory-mode notice and a DropClient "PlayerModule has not arrived after 10 s" warning), not from any chunk of this run
- Screenshot: timed out twice (screen_capture); no eye saw a live frame. Cause: Studio's viewport is not painting (RenderStepped 0 against Heartbeat 120 over 2 s in Edit mode; the known gotcha). The repo's PrintWindow tool (games/drop/tools/capture.ps1, read-only) returned a STALE frame of an earlier play session (HUD, TAP ring, fan crowd: not my camera) and was not used as evidence; front.ps1 (it restores, maximises and focuses the window) was not run because it changes the desktop. The proof of #4 is therefore the occlusion numbers above, not a picture

TOTAL PART COUNT: 340 / 900
SPAWN: Map/Arena/SpawnLocation at (0, 0.5, 0) (unchanged; the only SpawnLocation, Enabled, Neutral)

REMOVED: None (the temporary Workspace.WB4_TempStage clone of Booth4 was created and destroyed inside this run; nothing else removed)

ROLLBACK:
- No folder or instance created this cycle. To undo #4 on the 8 booths: re-run world/c2-w4-3-platesgui-inset.luau with LAYOUT = { NameLabel = { 0.03, 0.94 }, VenueLabel = { 0.04, 0.30 }, FansLabel = { 0.36, 0.32 }, TrophyLabel = { 0.70, 0.26 } } (its fit checks still pass for the larger boxes), and put the four label lines of world/p0-w2-1-booths-build.luau back to those values
- Lighting before this cycle (not changed): ClockTime 23.0, Brightness 1.20, Ambient 90,74,128, OutdoorAmbient 110,92,156
- Studio camera: restored to its original state (above); nothing to undo

ISSUES:
#1 [LOW]: WideShot retune (#16 b) skipped, the requested framing crops the outer booths and the Wings
Location: Workspace.Map.Arena.WideShot
Expected: LED wall at frame y 0.25..0.45 and deck front near 0.62 at 16:9 and 844x390, WideFov unchanged, every booth still framed
Actual: the camera that gives exactly those numbers, CFrame.lookAt(Vector3.new(0, 49.545, 52.475), Vector3.new(0, 6.528, -40)) (pitch 24.95 degrees down; wall 0.251..0.451, deck front 0.621), puts all 32 Wings corners and 218 of 432 corners of Booth1 + Booth8 outside the frame at 16:9 (max |ndcX| 1.315; the outer half of both outer booths, their outer fan slots and glow strips) and 14 of 32 Wings corners and the 24 outermost fan corners outside at 844x390. The best camera that keeps every booth and both Wings in frame at both aspect ratios, CFrame.lookAt(Vector3.new(0, 41, 82.5), Vector3.new(0, 14.2475, -40)), gives wall 0.359..0.517 (height 0.158) and deck front 0.620 (max |ndcX| 0.987 at 16:9), only a little better than the built 0.390..0.531 / 0.602
Impact: none for play; the lineup shot keeps its sky (top 0.39 of the frame) and open floor; the headline's gold WingLights stay in frame
Fix: architect - choose one: (a) keep the WideShot as built; (b) the no-crop camera above (a small gain: wall top 0.39 to 0.36); (c) accept cropping the Wings and the outer ends of booths 1 and 8 at 16:9 (the spec camera); or relax the wall numbers to what fits. world-builder applies the choice with one Arena.WideShot.CFrame line plus a read-back

#2 [LOW]: Pyro Cannon bases hide the lower plate row in two middle bands (a second occluder, not the cannons)
Location: ServerStorage.Templates.Gear.sparks.Base2 / Base3 (MeshParts 1.42 x 1.50 x 1.44 at Anchor_sparks x +-1.5, y 4..5.5, z -18.5), seen from Booth<i>.CameraPoint
Expected: the plate's bottom labels readable at every venue
Actual: with the Pyro Cannons owned (Content.Gear sparks, venueMin 3 = Festival and later) the two bases hide plate x 0.178..0.390 and 0.610..0.822 in the bottom row (rows y >= 0.65; the name row is clear), on top of the cannons' 0..0.120 and 0.880..1.000, so the only free bottom-row band is 0.39..0.61 (176 px). Numeric all-gear test (the state from the Festival on, with the Club sample texts): before the inset 144 px of label text hidden (Venue 66 by CannonL, Fans 14 by Base3, Trophy 64 by CannonR); after the inset 140 px (Venue 42 by Base2, Fans 32 by Base3, Trophy 66 by Base3). The inset is neutral there and fully fixes Garage and Club (130 px before, 0 after); no arrangement of three labels in x 0.13..0.87 can clear both gear sets. Oriented boxes, so conservative for the base meshes
Impact: at the Festival, Stadium and Space Stage the owner's venue name, fans and trophy count are partly hidden behind the Pyro bases from their own booth view
Fix: architect - decide the plate for venue 3+ (for example lift the bottom row above the bases' projection, which covers plate y below about 0.6 of its height, or move the sparks bases outward) or accept it; world-builder or luau-scripter implements

#3 [LOW]: NameLabel is narrower, so wide display names truncate earlier
Location: Workspace.Map.Booths.Booth1..8.NamePlate.PlateGui.NameLabel (0.10..0.90 = 640 px at TextSize 80; was 0.03..0.97 = 752 px)
Expected: the order's x 0.10..0.90 with TextSize unchanged
Actual: typical names are unaffected ("OPEN" 157.6 px, "DJ_Player123" 405.6 px, a 16-character mixed-case name 628 px still fit), but 14 wide capitals (728 px) fit in the old box and now end in "...". A name that fills the box also reaches 16 px (0.16 stud) into the cannon-hidden zone at each end
Impact: cosmetic, only for very wide names
Fix: architect - accept as ordered; if wanted, narrow the box to 0.125..0.875 (world-builder, one line) or have luau-scripter choose a smaller TextSize for names over a width

#4 [LOW]: no live screenshot could be taken (environment)
Location: Studio viewport (RenderStepped 0 in Edit mode)
Expected: the booth view captured before and after at Booth4's CameraPoint, Fov 50
Actual: screen_capture timed out twice; the PrintWindow fallback returned a stale play-session frame
Impact: #4 is proved by exact geometry, not by an image; the text glyph shapes in the engine were not eyeballed
Fix: Game Master - when eyes-on captures are wanted, bring the Studio window back to rendering (RenderStepped above 0) and re-capture the Club view; the stage chunk world/c2-w4-2-club-view-stage.luau rebuilds the view and c2-w4-4 removes it again

FILES (all under C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\world\): c2-w4-1-survey-platesgui.luau (read-only), c2-w4-2-club-view-stage.luau (temporary clone, run before and after), c2-w4-3-platesgui-inset.luau (the fix), c2-w4-4-club-view-cleanup.luau (stage removed, camera restored), c2-w4-5-wideshot-projection.luau (read-only), c2-w4-6-final-verify.luau (read-only), c2-w4-7-report-counts.luau (read-only); edited: p0-w2-1-booths-build.luau (label lines and a comment only). Report: C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\reports\c2\world-builder-4-world-fixes.md. Each write chunk starts with the place assert. Nothing under gamemaster/ or games/giant-pumpkin/ was read or written.

WAITING ON AIDEN:
- { "gate": "studio_ui", "ask": "The PlateGui inset on Booth1..Booth8 exists only in the open Studio session; this run cannot save or publish. Save the place (music game) so it persists.", "since": "2026-10-26" }

READY FOR REVIEW
