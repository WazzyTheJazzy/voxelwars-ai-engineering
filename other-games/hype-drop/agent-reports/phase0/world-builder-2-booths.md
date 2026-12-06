=== WORLD BUILT ===
Cycle: 1 (HYPE DROP Phase 0: code and world build; world-builder run 2 of 2)
Studio: 8bd24564-0554-4884-ac3a-dc94a1856842 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/phase0/world-builder-2-booths.md
Report file (absolute): C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\reports\phase0\world-builder-2-booths.md
Architecture: T-Interactive/games/drop/architecture.md (rev 2) + reports/06 (rev 3: A1 #28 #29, A2, C4, C5, D1-D4) + reports/09 (rev 3.1: RB3, RB4, RB5, RB11, walkthrough step 18) + reports/11 (the venue templates)
Task: Workspace.Map.Booths with Booth1..Booth8; the RB11 camera tune checked on Booth4 and applied to all 8 CameraPoints; one capture from Booth4's CameraPoint

BUILD TYPE: addition
LIGHTING: skipped (run 1 configured it; nothing on Lighting was touched)

RESULT IN BRIEF (for the Game Master)
- Booth1..Booth8 are built and read back: 5,816 checks, 0 mismatches (positions within 0.01 stud). Walkthrough step 18 for Booth4 passes.
- Counts: Booth 8, CrowdFan 144, AgentMarker 8, CameraPoint 9 (8 booths + Arena.WideShot), CrowdField 32. BaseParts under Workspace.Map: 340 / 900 (Arena 64, Wings 4, Booths 272).
- CAMERA: final CameraPoint = CFrame.lookAt((cx, 10.5, 10), (cx, 10.5, -40)) on all 8 booths, level, no pitch. FOV: 50, unchanged from the RB11 start, so Balance Camera.Fov = 50 needs no change; the only tuned number is the CameraPoint height (11 -> 10.5), and it lives in the world, not in a script.
- The RB11 start (y 11) failed criterion 1 under the literal reading (the full R15 torso box bottoms at 0.629, limit 0.62). y 10.5 passes all six criteria at 16:9 and 844x390 (and at 4:3 and 19.5:9, report-only). One clause of criterion 1 cannot hold literally for any camera: see ISSUES #1.
- Fan slot order, final camera numbers per criterion and the Booth4 capture are below.

RB11 CAMERA TUNE (Booth4, cx -12; the tune is applied to every booth)
How it was checked: projection with Camera:WorldToViewportPoint's maths at the exact aspect (Camera.FieldOfView is vertical), plus a ray scan through a pixel grid against query copies of the booth geometry to see occlusion. Scene (temporary, destroyed in the same call): the 11 gear templates cloned at the Booth4 anchors with StageService's rule PivotTo(Anchor_<id>.WorldCFrame) (level 1 = the template as built), the Booth4 deck, NamePlate, GlowStrip and Backdrop, and the DJ torso box. Fractions are of the full viewport, x 0 = left, y 0 = top; "pt" = fraction x 390.
DJ torso box: the root at DeckSpot + (0, Stage.RootHeightOffset 3, 0) = (-12, 7.5, -28), facing +Z. R15 default scale (ServerStorage.AuthoringRigs.DJ_R15Rig, BodyHeightScale 1): LowerTorso 1.991x0.401x1.004 at root (0, -0.8, 0) and UpperTorso 1.943x1.698x1.004 at root (0, 0.25, 0). The box used is Lower+Upper (the strict reading): x -12.996..-11.004, y 6.500..8.599, z -28.502..-27.498. UpperTorso alone is y 6.901..8.599.

Final camera: CameraPoint (cx, 10.5, 10) looking level at (cx, 10.5, -40), Fov 50.
| # | Criterion | 16:9 (1920x1080) | 844x390 | Result |
|---|---|---|---|---|
| 1a | torso inside x 0.45..0.55, y 0.45..0.62 | Lower+Upper x 0.484..0.516, y 0.553..0.614; UpperTorso alone y 0.553..0.603 | x 0.487..0.513, y 0.553..0.614; UpperTorso y 0.553..0.603 | PASS (margin 0.006 = 2.3 pt) |
| 1b | no mesh in front of the DJ crosses the window | 144 of 552 window samples (26.1%) are covered, all by the DJDeck (DeckBody 96, DeckLights 48); no gear piece is in the window. The torso box is 37.5% visible (24 of 64 samples); the rest is behind the console | 84 of 336 (25.0%), DeckBody 42, DeckLights 42. Torso box 33.3% visible (10 of 30) | Only the DJ's own console; not satisfiable literally, see ISSUES #1 |
| 2 | every gear piece (all 11 at level 1) shows >= 20 px of its own body at 844x390 | geometric min 145 px (lasers), ray-visible min 144 px | min 52 px (lasers). lightbars 132 (132x15), haze 198 (198x28), speakers 321 (321x112), confetti 125 (125x47), lasers 52 (52x31), ledpanels 170 (170x71), mirrorball 97 (21x97), sparks 292 (292x26), fireworks 76 (76x21), jumbotrons 207 (207x65), hologram 98 (60x98). Ray-visible equals geometric (within the 4 px step) for every piece except the hologram, 60 px visible because it stands behind the DJ and the console by design | PASS |
| 3 | no ledpanels / jumbotrons ScreenL/R above y 0.31 | highest edge 0.323: jumbotron screens top 126 pt (limit 121 pt), ledpanels screens 0.487 = 190 pt | the same (vertical fractions do not depend on aspect) | PASS |
| 4 | crowd heads along the bottom edge | head top..bottom: near row z -6 0.855..0.942, middle row z -10 0.784..0.854, back row z -14 0.737..0.795; Fan01-04 span x 0.225..0.775 | same y; Fan01-04 x 0.274..0.726 | PASS (all tops >= 0.70, near row head bottom <= 1.00) |
| 5 | HeadlineScreen top band y 26..34 visible | sy 0.058..0.208, inside the frame, entirely above the HUD row (0.31) | same | PASS (on phones it sits behind the HUD row; accepted by RB11) |
| 6 | Bass Stack outer edges (x cx +-11.25) span >= 40% (16:9) / >= 35% (844x390) | 46.3% (x 0.269..0.731) | 38.0% (x 0.310..0.690) | PASS |

Order of work per RB11 (1, 2, 4, 3): the start camera lookAt((cx, 11, 10), (cx, 11, -40)), Fov 50, passed 2 to 6 and failed 1a for the Lower+Upper box only. Start numbers (844x390 / 16:9): torso y 0.567..0.629 (OUTSIDE the 0.62 limit by 0.009; UpperTorso alone 0.567..0.617, inside), deck covers 18.8% / 17.4% of the window, jumbotron screens 130..181 pt (RB11 quotes 130..181: match), front row 38.0% / 46.3% (RB11 quotes 38% / 46%: match), Light Bar 11..26 pt (RB11 quotes 11-22; mine uses the Mount's whole depth). Sweep of the height at z 10, Fov 50: y 10.6 gives torso y 0.556..0.617, y 10.5 gives 0.553..0.614, y 10.4 gives 0.550..0.612; the full box fits for every y <= 10.697. I took 10.5 for a margin of 0.006. Only the height moved; z stays 10 and Fov stays 50. Effect of 11 -> 10.5 on the other criteria: C2 and C6 did not change (C2 by 1 px at most, C6 not at all); C3 went from 0.334 to 0.323 (130 -> 126 pt, still above 0.31 = 121 pt); C5 moved from 0.067..0.218 to 0.058..0.208; C4's heads moved up 0.03 (near row 0.889..0.976 -> 0.855..0.942), still in the bottom band and inside the frame.
Report-only aspects (RB11 risk "other aspects"), final camera: 4:3 (1024x768): torso x 0.479..0.521, y 0.553..0.614 inside; C3 0.323; C4 pass (Fan01-04 x 0.133..0.867); C5 0.058..0.208; C6 61.7%. 19.5:9 (2340x1080): the same numbers as 844x390 (C6 38.0%).

FAN SLOT ORDER (the architecture gives none)
Slots are exactly the A:1028-1029 lists: near row z -6 at x = cx - 10 + 4j, middle row z -10 at x = cx - 11 + 4j, back row z -14 at x = cx - 10 + 4j (j = 0..5). Card centre y 2.6 (base on y 0), identity orientation (card front -Z toward the stage, the Decal on Back faces the booth camera). Variant = A, B, C, D cycling with the fan number. Order: the four central slots of the near row (they sit along the bottom edge of the booth view and are the Garage's 4 friends), then each row's central pair and outer pair, rows in the order near, middle, back, so every even count is symmetric about cx. Slots were chosen so that no two neighbours on screen share a shirt colour.
| Fan | x offset from cx | z | Variant | Fan | x offset | z | Variant |
|---|---|---|---|---|---|---|---|
| 01 | -6 | -6 | A | 10 | -2 | -14 | B |
| 02 | -2 | -6 | B | 11 | -6 | -14 | C |
| 03 | +2 | -6 | C | 12 | +6 | -14 | D |
| 04 | +6 | -6 | D | 13 | +10 | -6 | A |
| 05 | -3 | -10 | A | 14 | -10 | -6 | B |
| 06 | +1 | -10 | B | 15 | -11 | -10 | C |
| 07 | +5 | -10 | C | 16 | +9 | -10 | D |
| 08 | -7 | -10 | D | 17 | -10 | -14 | A |
| 09 | +2 | -14 | A | 18 | +10 | -14 | B |
Fans 01-04 start visible (Decal Impostor Transparency 0), 05-18 hidden (Decal Transparency 1). The card Part stays Transparency 1 always, as rev 3 A4 `setFans` says (visible = Decal 0, Part 1 while the texture exists). BoothIndex 1..8, FanIndex 1..18.

ZONES BUILT:
- Map/Booths: 272 parts (8 booths x 34), 24 lights (8 FrontFill on, 8 HushSpot off, 8 BulbLight on), openings: none (nothing in Booths is solid or walkable), CameraPoint: yes (one per booth, 8)
  - per booth, 34 BaseParts: DJDeck 4 (DeckBody, JogL, JogR, DeckLights), NamePlate, GlowStrip, DeckSpot, CameraPoint, AnchorRoot, Backdrop 3 (Shell, Props, StringBulbs), Fan01..Fan18, CrowdField Row1..Row4

TAGGED OBJECTS:
- Booth: 8 (Model; BoothIndex 1-8, OwnerUserId 0, Venue 1, SwapBeat -1, DropStartBeat -1, DropEndBeat -1, FansVisible 4, Glow "magenta", Combo 0; numbers except Glow)
- CrowdFan: 144 (Part cards; BoothIndex 1-8, FanIndex 1-18, Variant "A".."D")
- CameraPoint: 9 (8 booth CameraPoints with BoothIndex 1-8, plus Arena.WideShot with BoothIndex 0 from run 1)
- AgentMarker: 8 (Booth<i>.DeckSpot, BoothIndex 1-8)
- CrowdField: 32 (Part rows, attribute Row 1-4)
- HeadlineScreen: 1 (run 1, unchanged)

ASSETS INSERTED:
- None inserted (no search_asset / insert_asset, no generate_*). Cloned from the Phase 2 and Phase 4 templates, no new id: ServerStorage.Templates.Booth.DJDeck (3 MeshParts), Templates.Venues.garage (3 parts, VenueId and BulbLight kept), Templates.Arena.CrowdStrip1 / CrowdStrip2 (Texture, ids 77098755812735 / 137370241017497). Four existing image ids used by the fan Decals, from content/assets.json rows crowd.ImpostorA_Sway .. D_Sway (all in the verified list): A 78689112652971, B 92155984319482, C 98616445444543, D 135679424270108. Nothing under ServerStorage.Templates was edited, moved or deleted (re-read after the build). Scripts stripped: none present. Sound, Decal, Texture ids carried: only those above.

STRUCTURE AND NAMES (exact; sizes and positions are part centres, read back within 0.01 stud)
Workspace.Map.Booths [Folder] > Booth1..Booth8 [Model, tag Booth, PrimaryPart AnchorRoot, 9 attributes]; each holds exactly:
- AnchorRoot [Part 1x1x1 at (cx, 4, -30), Transparency 1] with 24 Attachments:
  - Anchor_lightbars (cx, 34, -43), Anchor_haze (cx, 4, -19.25), Anchor_speakers (cx, 4, -21.25), Anchor_confetti (cx, 4, -19), Anchor_lasers (cx, 30, -41), Anchor_ledpanels (cx, 4, -36), Anchor_mirrorball (cx, 25, -45), Anchor_sparks (cx, 4, -18.5), Anchor_fireworks (cx, 15.5, -38.2), Anchor_jumbotrons (cx, 12, -38.2), Anchor_hologram (cx, 4, -33). All identity rotation, so a gear clone's front stays +Z.
  - LaserTarget1..6 at (cx - 10 + 4n, 0.5, -8), n = 0..5; ConeTarget1..5 at (cx - 8 + 4n, 0.5, -10), n = 0..4.
  - FillAtt, WorldCFrame lookAt((cx, 16, -8), (cx, 8, -27)), with SpotLight FrontFill (Face Front, Brightness 1.2, Range 30, Angle 70, #FFE6F4, Shadows false, Enabled true). HushAtt, lookAt((cx, 30, -22), (cx, 6, -28)), with SpotLight HushSpot (Face Front, Brightness 6, Range 36, Angle 28, #F2EEFF, Shadows false, Enabled false).
- DJDeck [Model, clone of Templates.Booth.DJDeck, PrimaryPart DeckBody, pivot (cx, 4, -24.5)]: DeckBody 8x4x3 at (cx, 6, -24.5) (x cx-4..cx+4, y 4..8, z -26..-23), JogL (cx - 2.28, 7.75, -24.5), JogR (cx + 2.28, 7.75, -24.5), and DeckLights [Neon Part 7x0.5x0.5 at (cx, 7.4, -22.75), #FF3DA8]
- NamePlate [Part 8x2x0.5 at (cx, 5, -22.75), #0B0716] > PlateGui [SurfaceGui, Face Back, PixelsPerStud 100 = 800x200, LightInfluence 0, Brightness 1.2] > NameLabel "OPEN" (TextSize 80), VenueLabel "Garage" (48), FansLabel "busts 0" (48), TrophyLabel "trophy 0" (48); Sarpanch Bold, TextScaled false, RichText false, TextTruncate AtEnd (glyphs U+1F465 and U+1F3C6; both render, see the capture)
- GlowStrip [Neon Part 22x0.5x0.5 at (cx, 3.75, -17.75), #FF3DA8]
- DeckSpot [Part 2x1x2 at (cx, 4.5, -28), Orientation (0, 180, 0), LookVector +Z, Transparency 1, tag AgentMarker, attribute BoothIndex]
- CameraPoint [Part 1x1x1, Transparency 1, CFrame lookAt((cx, 10.5, 10), (cx, 10.5, -40)), tag CameraPoint, attribute BoothIndex]
- Backdrop [Model, clone of Templates.Venues.garage, pivot (cx, 4, -42), VenueId "garage"]: Shell, Props, StringBulbs + PointLight BulbLight (Enabled true, which lightFloor() needs)
- Gear [Folder, empty]; no ClientFx (the client creates it)
- CrowdPit [Folder] > Fan01..Fan18 [Part 2.6x5.2x0.1, Transparency 1, Decal Impostor on Back with the variant's _Sway id, tag CrowdFan]
- CrowdField [Folder] > Row1..Row4 [Part 22 x (4.5 + 0.5k) x 0.1 at (cx, 0.5(k-1) + height/2, z), z = -2, 6, 14, 22, Transparency 1, tag CrowdField, attribute Row = k] each with Texture Strip (Face Back, CrowdStrip1 for odd k and CrowdStrip2 for even k, StudsPerTileU 8, StudsPerTileV 5 as in the templates, Transparency 1 because the Garage has crowdRows 0)
Every Part: Anchored, CanCollide / CanQuery / CanTouch false, CastShadow false. Every MeshPart (40: 5 per booth) carries the A2 set (Anchored; CanCollide, CanQuery, CanTouch, CastShadow false; CollisionFidelity Box; RenderFidelity Automatic; DoubleSided false), checked on all 40.

CHOICES WHERE THE ARCHITECTURE IS SILENT (the plainest option)
1. Booth<i>.PrimaryPart = AnchorRoot, so Booth:GetPivot() is always (cx, 4, -30), the A:983 "Position", however much Gear StageService adds (without a PrimaryPart the pivot would follow the bounding box).
2. CastShadow false on every Part (run 1's decorPart rule and the A2 spirit); there is no moon shadow at ClockTime 23 anyway.
3. The fan slot order and variant placement above.
4. PlateGui layout and initial text: NameLabel "OPEN" top, three small labels along the bottom (Garage / busts 0 / trophy 0), palette colours (ChromeWhite, PerfectGold, LaserCyan, PerfectGold); no Backlight frame because the plate Part is already #0B0716.
5. DJ torso box: root at DeckSpot.Y + 3 (Balance Stage.RootHeightOffset), R15 Lower+Upper at default scale.
6. The Texture Strip keeps the templates' StudsPerTileV 5 (the spec only gives U 8); it is invisible in the Garage.
7. The camera: only the height moved (see the tune), the lookAt target stays (cx, same y, -40).

VERIFICATION:
- Spec read-back, all 8 booths (world/p0-w2-2-booths-verify.luau, read-only): 5,816 checks, 0 mismatches. Covers the 9 booth attributes and their types, the exact child set, DJDeck parts against the template CFrames moved by the pivot, DeckBody AABB, Jogs, DeckLights, NamePlate + PlateGui, GlowStrip, DeckSpot, CameraPoint, all 24 attachments (world positions within 0.01 and rotations), both SpotLights, Backdrop (VenueId, pivot, part CFrames, BulbLight Enabled), A2 on all 40 MeshParts, 144 cards (slot on an A:1028-1029 position, size, y, facing -Z, tag, 3 attributes, Decal id, Face, Transparency) and 32 rows (size, position, tag, Row, Strip id by parity). The first pilot run had one false mismatch, my own check comparing Brightness 1.2 with its float32 storage 1.2000000477; I fixed the check, not the world.
- Unanchored parts: 0, default-named instances: 0 in Booths. In the whole map the only default-named instance is run 1's Arena.SpawnLocation (named by spec); 83 SurfaceAppearance children keep the importer's name (43 from run 1, 40 here, identical to the templates)
- Decorative or thin parts with CanCollide=true: 0 (nothing in Booths is solid; the map's only solids are run 1's Floor, StageDeck, SpawnLocation)
- Untagged slabs with CanCollide=false: 0
- Interactive objects inside solid geometry: 0 (192 tagged Parts checked against all 3 solids; the AnchorRoot centre (cx, 4, -30) lies on the StageDeck top surface, not inside it)
- Sealed openings: 0 (no openings: nothing in Booths blocks or is walkable; players never walk, A:870)
- Tag counts match the tags table: yes (Booth 8, CrowdFan 144, AgentMarker 8, CameraPoint 9, CrowdField 32, HeadlineScreen 1); every tagged instance has the class the table gives (Booth Model, the rest Part)
- Walkthrough step 18, Booth4: Anchor_speakers (-12, 4, -21.25), Anchor_mirrorball (-12, 25, -45), Anchor_fireworks (-12, 15.5, -38.2), Anchor_jumbotrons (-12, 12, -38.2); DJDeck pivot (-12, 4, -24.5); DeckLights (-12, 7.4, -22.75): all within 0.001 of the spec, PASS
- BaseParts under Workspace.Map: 340 / 900 (Arena 64, Wings 4, Booths 272); none in Workspace outside Map. Run 1's zones unchanged (Arena 64, Wings 4)
- Lights under Map: 28 (Arena and Wings 4 from run 1, Booths 24; 20 enabled). Scripts under Map: 0. TextBox under Map: 0
- Console errors or warnings after build: 0 from my chunks. Roblox lines only: "Asset content representation is being generated" (the new-asset noise earlier phases saw, including each of the four Sway image ids once on first use; the capture shows them drawn), Phase 4's ClubDanceTiles2 NetFail, run 1's pcall-caught 'Technology' read, and another agent's PlayerData harness lines
- Screenshot: taken (1920x1002, Studio camera set to Fov 50 and to Booth4's CameraPoint, restored afterwards). The capture shows Booth4's garage backdrop centred with Booth3's and Booth5's garages to its left and right (about four booths across at Fov 50), the headline wall's cyan visualiser blocks and the top band text ("DJs", "BOSS SET - Midnight R...") across the upper third, Booth4's deck (pale body, cyan trim line, magenta DeckLights bar on its front lip) with the black NamePlate below reading OPEN / Garage / a blue busts glyph 0 / a gold trophy glyph 0 (both emoji render, no empty boxes), the magenta GlowStrip bars across the stage front with a 2-stud gap between booths, the barricade with violet rails, and exactly four fans (variants A to D, arms up, heads at about y 0.86 to 0.94) along the bottom edge; fans 05-18 are not drawn. Nothing floats or clips. No gear and no DJ appear because both are runtime. A second capture from the Arena WideShot (Fov 60) shows all eight booths in a row under the LED wall with four fans each and both wing towers at the ends. A white ruler overlay in the corner is Studio's own
- Temporary objects: Workspace.P0_CamCheck was created in three calls and destroyed in each (absent after; Workspace holds Terrain, Camera, Map). The Studio camera was restored to what it was (Scriptable, Fov 70, CFrame (0, 14, 30) looking down 18.4 degrees, same Focus), read back equal
- Every writing chunk, temporary ones included, starts with the GameId / PlaceId assert. The first survey and rig-inspection calls were read-only probes and are not saved

TOTAL PART COUNT: 340 / 900 (BaseParts under Workspace.Map: Arena 64, Wings 4, Booths 272 = 8 x 34)
SPAWN: Map/Arena/SpawnLocation at (0, 0.5, 0) (run 1, unchanged; the only SpawnLocation in the place, enabled, Neutral)

REMOVED: None

ROLLBACK:
- Destroy Workspace.Map.Booths (the only instance created in the place by this run; Booth1..Booth8 inside it). Nothing else in the place changed: ServerStorage.Templates, Map.Arena, Map.Wings, Lighting, SoundService were not touched. The Studio camera was restored.
- Repo: delete reports/phase0/world-builder-2-booths.md and world/p0-w2-*.luau (8 new files, untracked)
- To change only the camera: world/p0-w2-4-camera-apply.luau with CAMERA_Y 11 puts the 8 CameraPoints back at the RB11 start

CHUNKS (T-Interactive/games/drop/world/, 8 files, all start with the assert): p0-w2-1-booths-build (the build; run three times with INDICES {1}, {2,3,4}, {5,6,7,8}; its CAMERA_Y is now 10.5, the final value, the first run built y 11 and chunk 4 moved it), 2-booths-verify (read-only), 3-camera-check (temporary scene, destroyed in-call; run three times: the start with rays, the y sweep with rays at 10.5, the report-only aspects), 4-camera-apply, 5-final-verify (read-only), 6-capture-camera and 7-camera-restore (Studio camera only), 8-hygiene (read-only). Rebuild order: 1 (INDICES 1..8), then verify with 2, 5, 8. Chunk 1 needs run 1's Arena (for the WideShot) and the Phase 2 to 4 templates.

ISSUES:
#1 [MEDIUM]: RB11 criterion 1, second clause, cannot hold literally for the DJ console; the camera height moved 11 -> 10.5 to fit the full R15 torso box
Location: Workspace.Map.Booths.Booth<i>.CameraPoint (all 8); Booth<i>.DJDeck.DeckBody and DeckLights
Expected: RB11 criterion 1: the DJ's torso projects inside x 0.45..0.55, y 0.45..0.62 and no mesh in front of the DJ crosses that box
Actual: the DJ stands at z -28, 2 studs behind DeckBody's back face (DeckBody z -26..-23, top y 7.65 with knobs to 8.0), so from any camera above the console its top edge projects about 0.03 above the torso box's bottom edge and always cuts the bottom strip of the window. At the RB11 start (y 11) the deck covered 17-19% of the window and the full Lower+Upper torso box bottomed at 0.629 (UpperTorso alone 0.617). At y 10.5 the full box fits (bottom 0.614) and the deck covers 25-26% of the window. No gear piece is in the window at either height; the torso box is 33-38% visible (the ray test uses the deck's collision box, top y 8, so the real mesh shows a little more)
Impact: a reviewer or the playtester reading the second clause literally fails criterion 1 whatever the camera; nothing breaks in play
Fix: architect - say which box counts (UpperTorso or Lower+Upper) and that the DJ's own console is exempt from "mesh in front of the DJ", or move the window bottom to 0.64. If UpperTorso is the intended box, keep y 11 (run p0-w2-4 with CAMERA_Y 11); it passes every other criterion too. No script change either way: Fov stays 50

#2 [LOW]: fan card size differs from rev 3 C4
Location: Workspace.Map.Booths.Booth<i>.CrowdPit.Fan01..Fan18 (2.6 x 5.2 x 0.1)
Expected: C4 "Card Part 2x4.5x0.1"
Actual: 2.6 x 5.2 x 0.1 on the Game Master's decision for this cycle (the baked impostor images are drawn at that scale, report 10)
Impact: none for the build or the budget; a script or audit that assumes 2 x 4.5 (CrowdFx near/mid clone offsets, AssetAudit) is off by 0.6 x 0.7 studs
Fix: architect - amend C4 to 2.6 x 5.2; luau-scripter - read the size from the card instead of a constant

#3 [LOW]: the nameplate's other three labels have an initial text the architecture does not give
Location: Workspace.Map.Booths.Booth<i>.NamePlate.PlateGui.VenueLabel / FansLabel / TrophyLabel
Expected: A:1001 gives only "OPEN" for the NameLabel; A:410 says clear(player) sets the nameplate to "OPEN"
Actual: "Garage", "busts 0", "trophy 0" (U+1F465 and U+1F3C6 + " 0"), the state of an unowned Garage booth
Impact: an emptied booth keeps the previous owner's venue, fans and trophy text unless clear() rewrites all four labels
Fix: luau-scripter - writeNamePlate and clear write all four labels (clear: "OPEN", "Garage", busts 0, trophy 0)

WAITING ON AIDEN:
- { "gate": "studio_ui", "ask": "Save the place (Ctrl+S in the open 'music game' Studio session): Workspace.Map.Booths (Booth1..8, 272 parts) exists only in the open session, in addition to run 1's Lighting, SoundService, Assets.Fx, Map.Arena and Map.Wings. Nothing was saved or published by this run.", "since": "2026-10-23" }

READY FOR REVIEW
