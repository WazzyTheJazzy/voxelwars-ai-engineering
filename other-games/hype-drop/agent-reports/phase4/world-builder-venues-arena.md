=== WORLD BUILT ===
Cycle: HYPE DROP Meshy Phase 4 (venues and arena), socketing run, 2026-10-23
Studio: 8bd24564-0554-4884-ac3a-dc94a1856842 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/phase4/world-builder-venues-arena.md
Report file (absolute): C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\reports\phase4\world-builder-venues-arena.md
Architecture: T-Interactive/games/drop/architecture.md (rev 2) + reports/06 (rev 3: A2, A3, C0, C2, C3) + reports/09 (rev 3.1: RB1, RB12, RB13)
Task: detail, templates only: turn the 15 imported Meshy models and 3 uploaded images into ServerStorage.Templates.Venues.<id> (garage, club, festival, stadium, space) and ServerStorage.Templates.Arena, then delete the raw imports

BUILD TYPE: detail
LIGHTING: skipped (not part of this task; read-only values, untouched: ClockTime 14.5, Brightness 3, Ambient 70,70,70, OutdoorAmbient 70,70,70)

ZONES BUILT:
- None. No Workspace.Map part was added (templates only; Workspace.Map still does not exist). The templates are listed under TEMPLATES BUILT.

TAGGED OBJECTS:
- None. The templates carry no CollectionService tags (the tags table has no row for them). Attribute VenueId (string) is on the five venue Models: "garage", "club", "festival", "stadium", "space".
- CameraPoint: 0 (no zone built)

TEMPLATES BUILT (template frame: venues = origin at the booth back centre (world (cx, 4, -42)), +Y up from the stage floor, front +Z; arena models = origin at the MeshPart centre, front +Z. Every import faces -Z natively, so every mesh is turned 180 deg about Y; each Model's PrimaryPart.PivotOffset is the inverse of the PrimaryPart CFrame, so GetPivot() is the identity (position AND rotation) and PivotTo(CFrame.new(x, y, z)) keeps the front on +Z (proved with a clone: every MeshPart LookVector is +Z after PivotTo). Sizes and positions are part centres, read back from Studio; every BasePart carries the A2 set: Anchored true, CanCollide / CanQuery / CanTouch / CastShadow false, MeshParts CollisionFidelity Box, RenderFidelity Automatic, DoubleSided false):
- ServerStorage.Templates.Venues.garage (3 BaseParts, 5,410 tris; VenueId "garage"; PrimaryPart Shell)
    Shell [MeshPart] 22.000 x 14.595 x 2.600 at (0.000, 7.298, -1.150); depth squashed 4.873 -> 2.6; MetalnessMap cleared. Front-most plane (shelf crates) z +0.15, toolboard front about -0.65, wall front about -0.97
    Props [MeshPart] 4.000 x 3.724 x 2.715 at (-6.000, 1.862, 1.000); feet on y 0, z -0.357..2.357, in front of the toolboard (which spans world x -8.8..-5.2), clear of it by about 0.3
    StringBulbs [MeshPart] 20.028 x 2.035 x 0.442 at (0.000, 12.017, -0.500); y 11.000..13.035 (under the roof slab, whose underside is y 13.06); Neon #FFD34D, no SurfaceAppearance, TextureID ""; child PointLight BulbLight Range 18 Brightness 2 #FFD34D (A:934), Shadows false, Enabled true
- ServerStorage.Templates.Venues.club (4 BaseParts, 5,339 tris + 2 box Parts; VenueId "club"; PrimaryPart Shell)
    Shell [MeshPart] 22.000 x 15.204 x 4.000 at (0.000, 7.602, -0.450); depth squashed 4.454 -> 4.0; MetalnessMap cleared. Speaker stacks are the front-most plane (z +1.55), chrome trim lip front about -0.38, wall front about -0.65
    NeonArch [MeshPart] 10.909 x 13.222 x 0.418 at (0.000, 6.611, -0.100); y 0..13.22, scale 1.1556 x 1.0078 x 1 from the 9.44 x 13.12 x 0.4185 import; Neon #FF3DA8, no SurfaceAppearance, TextureID ""
    BackGlow [Part] 20.000 x 0.500 x 0.500 at (0.000, 15.404, -0.450); Neon #8A5CFF, on top of the wall (coping top y 15.204, sunk 0.05)
    FloorTiles [Part] 22.000 x 0.200 x 4.000 at (0.000, 0.100, 0.000); Material CeramicTiles, MaterialVariant ClubDanceTiles (generate_material "glossy black-violet dance tiles"), Color white
- ServerStorage.Templates.Venues.festival (3 BaseParts, 5,905 tris; VenueId "festival"; PrimaryPart Shell)
    Shell [MeshPart] 22.000 x 16.060 x 2.998 at (0.000, 8.030, -0.951); natural depth (< 4, no squash); front plane z +0.548; keeps its MetalnessMap
    FestoonLights [MeshPart] 21.023 x 0.947 x 0.408 at (0.000, 16.123, 0.848); y 15.650..16.597 (RB12: bulbs at local y >= 15.6, with 0.05 margin); Neon #FFD34D, no SurfaceAppearance, TextureID ""; in front of the top truss
    Flags [MeshPart] 20.000 x 3.916 x 0.398 at (0.000, 13.442, 0.798); y 11.484..15.400 (cord ends at the top, hung under the festoon); MetalnessMap cleared; single-sided cloth, coloured side faces +Z
- ServerStorage.Templates.Venues.stadium (5 BaseParts, 5,860 tris + 2 thin cylinder Parts; VenueId "stadium"; PrimaryPart Shell)
    Shell [MeshPart] 22.000 x 15.254 x 3.412 at (0.000, 7.627, -0.744); natural depth (< 4, no squash); front plane z +0.963; keeps its MetalnessMap
    LampHousingL / LampHousingR [MeshPart] 3.000 x 2.627 x 1.521 at (-9.830, 16.513, -0.244) / (9.830, 16.513, -0.244); one MeshId (92223726123819) and one SurfaceAppearance set, mirrored placement, resting on the two chrome corner cubes (cube top y 15.2); y 15.200..17.827
    SpotLampL / SpotLampR [Part, Shape Cylinder] 0.120 x 1.400 x 1.400 at (-9.830, 16.808, 0.006) / (9.830, 16.808, 0.006), rotated -90 deg about Y so the disc faces +Z; Neon #F2EEFF; the lens sits 0.45 behind the housing rim inside its 1.5 wide opening; lens y 16.108..17.508 (RB12: >= 15.6)
    SpotLightL / SpotLightR (children of the lenses) Face Right (= world +Z, checked numerically), Angle 60, Range 40, Brightness 1.5, #F2EEFF, Shadows false, Enabled true (A:937 gives no numbers; these are my choice)
- ServerStorage.Templates.Venues.space (3 BaseParts, 5,459 tris + 1 invisible box Part; VenueId "space"; PrimaryPart ChromeArch)
    ChromeArch [MeshPart] 22.000 x 17.683 x 4.000 at (0.000, 8.842, -0.450); depth squashed 6.127 -> 4.0 (ring band z -1.30..+0.40, feet z -2.45..+1.55); keeps its MetalnessMap; opening 13.3 wide, crown y 14.4
    Planet [MeshPart] 4.600 x 2.737 x 2.000 at (0.000, 17.000, 1.420); y 15.631..18.369 (RB12: >= 15.6; the box caps y at 18.5), depth squashed 4.6 -> 2.0 and mounted in front of the crown band (z 0.42..2.42); keeps its MetalnessMap
    Stars [Part] 12.600 x 13.200 x 0.500 at (0.000, 7.400, -1.000); Transparency 1, inside the opening and the band's depth; child ParticleEmitter Fx_Stars: Texture rbxasset://textures/particles/sparkles_main.dds, Color #2EF2FF, Speed 0, Lifetime 10, Rate 2, LightEmission 1, Shape Box (volume), transparency 1 -> 0.1 -> 1 and size 0.2 -> 0.6 -> 0.2 over the life (twinkle), about 20 live
- ServerStorage.Templates.Arena (created; 4 BaseParts in 3 Models + 3 Textures)
    Barricade (Model, PrimaryPart Segment, pivot identity): Segment [MeshPart] 8.000 x 3.000 x 1.000 at the origin (centre pivot, as C3 "x -96 + 8(k-1), y 1.5, z -16.5"); the glTF ratio is 8 : 3.006 : 1.0005, so the non-uniform error is 0.2 %; the magenta rail faces +Z
    SkyHead (Model, PrimaryPart Head, pivot identity): Head [MeshPart] 1.500 x 2.000 x 1.500 at the origin (per-axis factors 2.088 / 2.094 / 2.156, within 3 % of uniform); lens glass faces +Z; Attachment Sky at the lens centre = template offset (0.000, -0.421, +0.713) (the glass disc is centred 0.421 BELOW the part centre, radius 0.44-0.46, front plane z +0.75)
    WingTower (Model, PrimaryPart Tower, pivot identity): Tower [MeshPart] 6.637 x 24.000 x 6.736 at the origin (uniform 25.2185 by height, so it does not fill 8 x 8, as the task allowed); WingLights [Part] 0.220 x 17.500 x 0.220 at (2.520, 1.750, 2.440), Neon #2EF2FF, a strip in front of the right front frame tube (tube front z +2.32); child PointLight WingLight Range 20 Brightness 1 #2EF2FF Shadows false Enabled true (A:974). The import's own texture already carries a magenta light line on the LEFT front tube, so the tower reads magenta left / cyan right
    Lattice [Texture] rbxassetid://92324961338027, StudsPerTileU 2, StudsPerTileV 2 (Face left at the default Front; Phase 0 clones it per face)
    CrowdStrip1 [Texture] rbxassetid://77098755812735, StudsPerTileU 8, StudsPerTileV 5
    CrowdStrip2 [Texture] rbxassetid://137370241017497, StudsPerTileU 8, StudsPerTileV 5
- How they place: StageService / Phase 0 call model:PivotTo(CFrame.new(cx, 4, -42)) for a venue and model:PivotTo(CFrame.new(x, y, z)) for an arena model (the MeshPart centre lands on the target; WingTower centre y 12 puts its base on y 0).
- Build chunks (all in C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\world\, 25 files): p4-socket-1-garage, 2-club, 3-festival, 4-stadium, 5-space, 6-arena (+ 11-arena-pivot-fix, folded into 6), 7-verify, 8-cleanup, 9-final-dump, 10-material-cleanup, 12-check-cleanup, 13-other-templates-untouched; inspection and view chunks 0-survey, 0a-stage-orientation, 0b-depthmaps, 0c-region-maps, 0d-club-arch-scans, 0e-profiles, 0f-probes, v1..v5 (.luau).

HOW EACH FIT WAS DECIDED (EditableMesh ray scans, chunks 0b-0e, plus captures at the game camera Fov 45 from 52 studs with the RB12 occluders cloned in):
- Facing: all 15 imports face -Z natively (garage roller door, club arch, lens, barricade rail, tower cabinets all on -Z), hence the 180 deg turn.
- RB12 occluders were cloned read-only from Templates.Gear (fireworks rack from the Festival on, jumbotron frames from the Stadium on, at the anchors of report 09 RB5) into a temporary scene: the festoon, both stadium lenses and the planet are all visible above or beside them in the captures. The originals were not touched (chunk 13).
- Back planes sit at z -2.45, not -2.5: the first run put them at -2.5 and the verify chunk flagged a floating-point overshoot of the A3 item 6 box; a 0.05 margin keeps an exact comparison in Main safe. Same reason for the festoon bottom at y 15.65 instead of 15.6.
- A pivot bug was caught and fixed in this cycle: the first run of the arena chunk gave the three arena Models PivotOffset = CFrame.new(), so their pivot carried the 180 deg turn and PivotTo(CFrame.new(x, y, z)) would have turned them back to face -Z (a view clone showed the sky head's back). Chunk 11 set PivotOffset to the inverse of the part CFrame (identity pivot), the fix is folded into chunk 6, and chunk 7 now fails any model whose pivot is not the identity or whose MeshPart front is not +Z after PivotTo. The venue Models never had the problem (identity pivot from the start, seen right in every view capture).

ASSETS INSERTED:
- No search_asset or insert_asset call. The Game Master's 15 imports were cloned into the templates (MeshId and all four map ids compared against the task table, 0 differences; destroyed afterwards). 0 scripts anywhere in the templates, 0 Sound / Decal ids.
  garage.Shell 120526636686901 -> Venues.garage.Shell (maps 96968963657668 / 90107769130081 / 93226465332608, MetalnessMap CLEARED); garage.Props 75913019868707 -> .Props (111292501238443 / 106251090482592 / 93763576339199 / 102462605401641); garage.StringBulbs 126770565305528 -> .StringBulbs (no maps)
  club.Shell 77611656363840 -> Venues.club.Shell (105768943344206 / 127445651019793 / 120155161153725, MetalnessMap CLEARED); club.NeonArch 132573994382821 -> .NeonArch (no maps)
  festival.Shell 133795973882616 -> Venues.festival.Shell (130837174901331 / 90640863856819 / 124160060014576 / 94841333341866); festival.Flags 108701021281525 -> .Flags (87368646654657 / 92673000820385 / 105543455749862, MetalnessMap CLEARED); festival.FestoonLights 118753059742304 -> .FestoonLights (no maps)
  stadium.Shell 103629464654716 -> Venues.stadium.Shell (90385463600417 / 128435204121765 / 117286478453678 / 133786021426220); stadium.LampHousing 92223726123819 -> .LampHousingL and .LampHousingR (92985129954491 / 111348830058284 / 85585400681273 / 85228472705497)
  space.ChromeArch 87449725093459 -> Venues.space.ChromeArch (86908046249951 / 75176435471113 / 98072371153393 / 80202772167170); space.Planet 91760968924484 -> .Planet (114564525535487 / 103501430071964 / 89959543453243 / 107439059574729)
  arena.Barricade 129043945139014 -> Arena.Barricade.Segment (109225383327177 / 96039258199407 / 115213571821717 / 93461527703832); arena.SkyHead 133543386615991 -> Arena.SkyHead.Head (90048286179009 / 87462409307507 / 72333742892331 / 132679705441057); arena.WingTower 81748787389214 -> Arena.WingTower.Tower (78314245943495 / 84148490248899 / 139289212033985 / 75168928365324, MetalnessMap KEPT, see ISSUES #3)
  Images: 92324961338027 (TrussLattice) -> Arena.Lattice; 77098755812735 (CrowdStrip1) -> Arena.CrowdStrip1; 137370241017497 (CrowdStrip2) -> Arena.CrowdStrip2 (all three rendered in the owner's Studio; two still log "content representation is being generated", ISSUES #9)
- generated (generate_material): "glossy black-violet dance tiles" (BaseMaterial CeramicTiles, id ClubDanceTiles) -> MaterialService.AssistantMaterials["Material: ClubDanceTiles"], used by Venues.club.FloorTiles. The tool made four variants; ClubDanceTiles (the name it returned, and the darkest black-violet mosaic) is used, ClubDanceTiles1 and ClubDanceTiles3 stay as unused alternates, ClubDanceTiles2 was destroyed (NormalMap HttpError NetFail, it rendered as a flat grey plate)

VERIFICATION:
- Unanchored parts: 0 (22 BaseParts checked: 18 in the venues, 4 in the arena models), default-named instances: 0 (the only names equal to their class are the importers' SurfaceAppearance children, kept as imported like the earlier templates)
- Decorative or thin parts with CanCollide=true: 0 (A2: every template part has CanCollide, CanQuery, CanTouch and CastShadow false; MeshParts CollisionFidelity Box read back in a separate call after the move, RenderFidelity Automatic, DoubleSided false)
- Untagged slabs with CanCollide=false: n/a (templates only; nothing walkable, FloorTiles and the arch are decoration over the StageDeck)
- Interactive objects inside solid geometry: 0 (none placed)
- Sealed openings: 0 (the club alcove and the space portal are open: the neon arch and the stars sit in front of / inside them)
- Tag counts match the tags table: yes (no tags; VenueId on 5 models)
- Ids against the task table: all 15 MeshIds, all map ids and the three CLEAR rows (garage.Shell, club.Shell, festival.Flags: MetalnessMap "") match; 3 image ids and StudsPerTile match; the three Neon meshes have no SurfaceAppearance and TextureID ""
- Per venue, BaseParts / bounding box (x, y, z) inside the A3 item 6 limits x +-11.5, y -0.5..18.5, z -2.5..2.5 (AABB from all parts, and Model:GetBoundingBox):
    garage 3 / x -11.000..11.000, y 0.000..14.595, z -2.450..2.358
    club 4 / x -11.000..11.000, y 0.000..15.654, z -2.450..2.000
    festival 3 / x -11.000..11.000, y 0.000..16.597, z -2.450..1.053
    stadium 5 / x -11.330..11.330, y 0.000..17.827, z -2.450..0.962
    space 3 / x -11.000..11.000, y 0.000..18.368, z -2.450..2.420   (all <= 6 parts; budgets 3 / 4 / 3 / 5 / 3 met exactly)
- Triangles per venue (glbcheck, each <= 8,000): garage 3,559 + 1,467 + 384 = 5,410; club 4,779 + 560 = 5,339 (+ 2 box Parts, 24); festival 4,393 + 972 + 540 = 5,905; stadium 4,892 + 2 x 484 = 5,860 (+ 2 thin cylinder Parts, a few hundred at most); space 4,001 + 1,458 = 5,459 (+ 1 invisible box)
- Sockets (RB13): garage StringBulbs, BulbLight; club NeonArch, BackGlow; festival FestoonLights; stadium SpotLampL, SpotLampR; space Stars, Fx_Stars: all present as descendants. Neon contract: BackGlow, SpotLampL, SpotLampR, WingLights are ClassName Part, Material Neon. Pulse parts (StringBulbs, NeonArch, BackGlow, FestoonLights, SpotLampL/R) are Material Neon with no SurfaceAppearance and (MeshParts) TextureID ""
- RB12 numeric check: festoon bottom y 15.65, both lens bottoms y 16.108, planet bottom y 15.631 (all >= 15.6). SpotLight directions are +Z (dot 1.0)
- Pivots: all 8 Models GetPivot() = identity in position and rotation; after PivotTo(CFrame.new(5, 6, 7)) all 16 MeshParts have LookVector +Z
- The templates that must not be touched are as they were: the 11 Templates.Gear models keep their part counts and pivots, Templates.Booth.DJDeck 3 parts, ReplicatedStorage.Assets 4 folders with 11 GearPreview models
- Workspace after the clean-up: Baseplate, SpawnLocation, DJ_R15Rig, Camera, Terrain only (the 15 imports and my temporary Workspace.P4_Stage, P4_View, P4_Check are destroyed; the Studio camera was put back to (0, 14, 30), Fov 70, Scriptable)
- Console errors or warnings after build: 0 script errors. Roblox lines only: about 130 "ContentId ... Asset content representation is being generated" (the same noise earlier cycles saw for newly uploaded assets and my EditableMesh reads; two of the ids are my images 92324961338027 and 137370241017497); one "HttpError: NetFail / Unable to generate ... ClubDanceTiles2" from the unused alternate (destroyed)
- Screenshot: taken (screen_capture). At the game camera (Fov 45, 52 studs, with the rack and jumbotron frames cloned in) all five venues read: garage roller door with the table in front of the toolboard and golden bulbs; club arch with the magenta neon on the chrome trim and the violet glow bar on the wall; festival scaffold with bunting and gold lights on top; stadium truss with the two white floodlights on the corner cubes above the frames; space portal with the ringed planet on its crown and cyan stars twinkling in the opening. The arena templates were captured from +Z (lens, rail and cyan strip facing the camera) and the three textures render (lattice bays, two crowd strips)
- Studio rendering stopped mid-cycle (RenderStepped 0, screen_capture timed out five times in a row). I ran the repo's T-Interactive/games/drop/tools/front.ps1 once (it restores and maximizes the "music game" window, no keystrokes; the window was not iconic, foreground returned False) and rendering resumed (22 RenderStepped in 1.5 s). No play session was ever started; Studio stayed in Edit

TOTAL PART COUNT: 0 / 900 (BaseParts under Workspace.Map: 0, the folder does not exist yet; the new templates hold 18 venue BaseParts + 4 arena BaseParts in ServerStorage, outside Map)
SPAWN: unchanged, not part of this task (Workspace.SpawnLocation untouched, still enabled)

REMOVED: the 15 raw imports from Workspace (arena.Barricade, arena.SkyHead, arena.WingTower, garage.Shell, garage.Props, garage.StringBulbs, club.Shell, club.NeonArch, festival.Shell, festival.Flags, festival.FestoonLights, stadium.Shell, stadium.LampHousing, space.ChromeArch, space.Planet), as the task ordered, after the templates verified (the MeshParts live on in the templates; every id is in this report); my temporary Workspace.P4_Stage, P4_View, P4_Check; the broken unused variant MaterialService.AssistantMaterials["Material: ClubDanceTiles"].ClubDanceTiles2

ROLLBACK:
- Nothing was saved or published. Closing Studio without saving returns the place to the last save, which has none of this cycle's templates or MaterialService variants.
- Piecemeal: destroy ServerStorage.Templates.Venues and ServerStorage.Templates.Arena (both created this cycle) and MaterialService.AssistantMaterials["Material: ClubDanceTiles"]. The 15 imports are gone: to get them back re-import art/meshy/glb (ids above); rebuilding needs them in Workspace, then chunks 1-6 in world/.
- Repo: delete reports/phase4/world-builder-venues-arena.md and world/p4-socket-*.luau (new, untracked).
- Lighting before this cycle (unchanged): ClockTime 14.5, Brightness 3, Ambient 70,70,70, OutdoorAmbient 70,70,70

ISSUES:
#1 [LOW]: Stadium floodlights sit on the corner cubes, not on the grille lamp plates
Location: ServerStorage.Templates.Venues.stadium.LampHousingL / LampHousingR / SpotLampL / SpotLampR
Expected: housings on the shell's top-corner lamp plates (task) and lit lenses at local y >= 15.6 or |x| 4.4..7.1 (RB12)
Actual: the plates are 1.6 x 1.4 grille panels at |x| 7.05..8.65, y 11.35..12.75, behind the jumbotron frames (x 7.25..11.75, y 8..15.32, z +3.3..+4.45) in the booth view, so the housings stand on the two chrome corner cubes (x +-9.83, base y 15.2, lens centre y 16.81). The plates stay bare and are partly hidden by the frames
Impact: none for the player; the lamps are visible and lit. If the architect wants them on the plates, RB12 has to be relaxed for the Stadium
Fix: architect — confirm, or amend RB12

#2 [LOW]: Space planet is depth-squashed and mounted on the arch crown
Location: ServerStorage.Templates.Venues.space.Planet
Expected: Planet at local y >= 15.6 or |x| 4.4..7.1 below that, "may be scaled to fit"
Actual: 4.600 x 2.737 x 2.000 at (0, 17.0, 1.42): the box top y 18.5 leaves 2.9 studs above y 15.6, and a planet that deep would not fit in front of the band inside z +-2.5, so the depth went from 4.6 to 2.0
Impact: reads as a ringed planet on the portal from the booth camera; its ring looks flattened only from the side
Fix: none needed (architect — relax RB12 or the z box only if a bigger planet is wanted)

#3 [LOW]: WingTower keeps its MetalnessMap although RB8 says to clear it for the wing tower
Location: ServerStorage.Templates.Arena.WingTower.Tower.SurfaceAppearance.MetalnessMap (rbxassetid://75168928365324)
Expected: report 09 RB8 note and report 06 B3 ("Wing tower ... metalness no") say clear at socketing
Actual: kept, because the task table lists the id for arena.WingTower and marks CLEAR only for garage.Shell, club.Shell and festival.Flags
Impact: negligible (one 256 map; the chrome frame reads better with it)
Fix: Game Master — say if it should be cleared (one line: MetalnessMap = "") and update meshes.json either way

#4 [LOW]: "WingR is a clone rotated 180 deg" would face WingR away from the crowd
Location: ServerStorage.Templates.Arena.WingTower; report 06 C3 line 359
Expected: both towers face the lineup (front +Z)
Actual: the template front is +Z; a 180 deg turn about Y makes WingR face -Z
Impact: if Phase 0 follows the line literally, WingR shows its back
Fix: world-builder — in Phase 0 place WingR with the same rotation as WingL (front +Z), unless the architect states a mirror

#5 [LOW]: TextureID does not exist on Part, only on MeshPart
Location: ServerScriptService.Main AssetAudit, A3 item 5 (pulse parts: Neon, no SurfaceAppearance, TextureID "")
Expected: the check reads TextureID on every pulse part
Actual: BackGlow, SpotLampL and SpotLampR must be ClassName Part (Neon contract, item 4), so part.TextureID is not a valid member for them
Impact: an unguarded read errors or fails the boot assert
Fix: luau-scripter — read TextureID only when part:IsA("MeshPart")

#6 [LOW]: venue and wing lights ship Enabled true
Location: Venues.garage.StringBulbs.BulbLight, Venues.stadium.SpotLampL/R.SpotLightL/R, Arena.WingTower.WingLights.WingLight
Expected: lights budget (A:1220): on Low every light outside your booth is disabled locally except the SkyRig
Actual: the gear templates ship their lights Enabled false; these are steady backdrop lights (A:988) and ship true
Impact: if StageFx does not gate them with the quality radius, Low devices keep up to 3 extra lights per booth
Fix: luau-scripter — include the venue lights (and WingLight) in the StageFx quality gate

#7 [LOW]: generate_material left unused variants
Location: MaterialService.AssistantMaterials["Material: ClubDanceTiles"]
Expected: one MaterialVariant for the club floor
Actual: the tool made four; the club uses ClubDanceTiles; ClubDanceTiles1 and ClubDanceTiles3 (brighter violet) remain; ClubDanceTiles2 failed to load its NormalMap and was destroyed
Impact: none (unused variants cost nothing at runtime)
Fix: Game Master — keep or delete ClubDanceTiles1 and 3; a brighter look is a one-line change of FloorTiles.MaterialVariant

#8 [LOW]: festival bunting is partly hidden by the fireworks rack in the booth view
Location: Venues.festival.Flags (y 11.5..15.4)
Expected: bunting across the upper scaffold
Actual: the rack hangs in front (x +-4.25, y 11.5..13.61, z +2.66..+4.94 local), so the centre flags show only above y about 14; both ends and the cord stay visible
Impact: cosmetic; the flags are not lit parts, so RB12 does not apply
Fix: none

#9 [MEDIUM]: two of the three uploaded images may still be in moderation
Location: Templates.Arena.Lattice (92324961338027) and CrowdStrip2 (137370241017497)
Expected: Success on a typed PreloadAsync
Actual: Studio logs "Asset content representation is being generated" for both; all three images rendered correctly in the owner's session (lattice bays, crowd silhouettes)
Impact: other players could see nothing on the truss lattice or the crowd rows until moderation finishes
Fix: Game Master — typed PreloadAsync check (ImageLabel) on all three ids before marking them verified in meshes.json and content/assets.json

#10 [LOW]: NeonArch follows the chrome trim to about 0.5 stud, not exactly
Location: Venues.club.NeonArch
Expected: fitted to the alcove's chrome trim
Actual: the neon mesh top is a semicircle and the alcove top is flatter (opening half-width 5.05 up to y 9.2, crown y 12.55, rounded shoulders), so with legs and crown on the trim (scale 1.1556 x 1.0078) the shoulders sit up to about 0.5 stud inside it
Impact: cosmetic; the arch reads cleanly in the booth capture
Fix: none

WAITING ON AIDEN:
- { "gate": "studio_ui", "ask": "Save the place (Ctrl+S in the open 'music game' Studio session) so the Phase 4 templates (ServerStorage.Templates.Venues x5, Templates.Arena) and the generated MaterialVariant survive a Studio restart. Nothing was saved or published by this cycle.", "since": "2026-10-23" }

FOLLOW-UP (Game Master review, same Studio session): stadium BannerPanel
- Why: the imported stadium.Shell banner has only thin, stretched UV islands (smeared paint, diagonal seam, washed-out upper-left half; a retexture keeps the UVs). One Part now hides it. Nothing else in the template or the place was touched (signature of the other 10 instances of the template identical before and after: a0da4dabc903888c); Workspace.P4_Look is untouched (95 descendants), the Studio camera is back at its pre-follow-up state (780, 13, -8), Fov 45.
- Measured (chunk 14a, EditableMesh ray scans on the template's Shell; template frame): the banner is one flat plane, front-most point z -0.764 (spread 0.010 over the middle; the whole opening spans z -0.777..-0.755); the opening inside the bezel runs x -8.38..+8.38 (16.76 wide, at y 7) and y 1.42..12.36 (10.94 tall, at x 0), aspect 1.532 against the image's 1.488 (about 3 % stretch). The bezel lips stand only 0.06-0.07 (sides), 0.08 (bottom) and 0.15-0.21 (top) in front of the plane; the two grille lamp plates stand 1.26 in front of it at |x| 7.05..8.38, y 11.1..12.4 and cover the panel's top corners (intended).
- Added: Venues.stadium.BannerPanel [Part] size 16.900 x 11.000 x 0.020 at (0.000, 6.890, -0.735): x -8.450..8.450, y 1.390..12.390, z -0.745..-0.725; SmoothPlastic, Color 28,18,54, Anchored true, CanCollide / CanQuery / CanTouch / CastShadow false. It covers the opening with about 0.07 left/right and 0.03 bottom/top under the bezel lips; its front face is 0.030..0.052 in front of the banner surface (back face 0.010..0.032), so no coincident surfaces. Child Decal "Banner": Texture rbxassetid://121345486595023, Face Back (+Z), no other property changed.
- Verified (chunk 14b in its own call, then chunk 7 re-run over all templates): stadium BaseParts 6 (BannerPanel, Shell, LampHousingL/R, SpotLampL/R); bounding box unchanged, AABB and Model:GetBoundingBox x -11.330..11.330, y 0.000..17.827, z -2.450..0.962 (inside x +-11.5, y -0.5..18.5, z -2.5..2.5); A2 set on all 6 parts; decal face direction (0, 0, 1), dot +Z = 1.0000, also after PivotTo(CFrame.new(5, 6, 7)); a 9,801-ray scan of the Shell across the panel finds 0 surfaces inside the panel's thickness, 9,239 banner samples behind its back face and 562 (bezel, plates) in front of its front face (nearest 0.054 in front); typed PreloadAsync of the image: Success; chunk 7: FAILS none (it now expects 6 stadium parts and checks the decal). Triangles: stadium 5,860 + 2 cylinder lenses + 1 box (12) is still far below 8,000.
- Seen: at the booth camera (Fov 45, 52 studs, rack and jumbotron frames cloned in) the banner now shows the clean equaliser (14 violet and teal LED bars with peak caps) between the frames, and the close view shows it filling the opening edge to edge. In Edit mode a decal needs a few seconds to load: the first capture right after the build showed the plain dark violet panel, one taken 3 s later showed the bars.
- Totals now: venue BaseParts 19 (garage 3, club 4, festival 3, stadium 6, space 3) + 4 in the arena models = 23 in ServerStorage; Workspace.Map still 0 / 900.
- Chunks (world/): p4-socket-14-stadium-banner (the build), 14a-banner-measure, 14b-stadium-banner-verify, 14c-banner-look, 14d-banner-look-cleanup; p4-socket-7-verify updated (stadium 6 parts, decal check).
- Rollback of this follow-up: destroy Venues.stadium.BannerPanel (the template is then exactly the earlier 5-part version).

READY FOR REVIEW
