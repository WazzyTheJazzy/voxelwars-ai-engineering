=== WORLD BUILT ===
Cycle: HYPE DROP Phase 2 (Meshy gear), socketing
Studio: e7d8fe4e-4e6b-4213-ab9d-e5a49056a49b (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/phase2/world-builder-sockets.md
Task: Socket the 14 imported Meshy meshes into templates only: ServerStorage.Templates.Gear.<id> for ten gear ids (+ identical ReplicatedStorage.Assets.GearPreview copies), Templates.Booth.DJDeck, Assets.Accessories.DJHeadphones. No Map, no booths, no scripts.

BUILD TYPE: detail
LIGHTING: skipped (not part of this task; read-only values, left as found: ClockTime 14.5, Brightness 3, Ambient 70,70,70, OutdoorAmbient 70,70,70)

ZONES BUILT:
(no Workspace.Map zones this cycle; templates only. Every BasePart in the gear templates, their previews and the DJDeck: Anchored, CanCollide/CanQuery/CanTouch false, CastShadow false; MeshParts CollisionFidelity Box (re-read after moving back), RenderFidelity Automatic, DoubleSided false. Every model: PrimaryPart = first part listed, PrimaryPart.PivotOffset puts the pivot at the template origin, GetPivot() = (0,0,0) identity.)
- ServerStorage.Templates.Gear.lightbars: 4 parts (Mount, Bar1..3), 0 lights, openings: none, CameraPoint: n/a (template). Children: Cone1..5, LightCone1..5 (Beams, Attachment0 set, Attachment1 nil, Enabled false), CableTop
- ServerStorage.Templates.Gear.haze: 2 parts (HazeL, HazeR), 0 lights. Children per unit: Nozzle > Fx_Haze, CableTop; FogHiss (Sound, SoundId "") in HazeL
- ServerStorage.Templates.Gear.confetti: 2 parts (CannonL, CannonR), 0 lights. Children per cannon: Fx_Confetti (Attachment) > Fx_Confetti (ParticleEmitter), CableTop
- ServerStorage.Templates.Gear.lasers: 2 parts (Body, Heads), 1 light (LaserSpot, SpotLight, Face Front, Enabled false). Children: Heads > Beam1..6, LaserBeam1..6; Body > CableTop
- ServerStorage.Templates.Gear.ledpanels: 4 parts (FrameL, FrameR, ScreenL, ScreenR), 0 lights. Children: PanelGui (SurfaceGui, Back, LightInfluence 0, Brightness 1.2) on each screen with Bar01..Bar12 Frames; CableTop on each frame
- ServerStorage.Templates.Gear.mirrorball: 2 parts (Ball, Chain), 1 light (BallLight, PointLight, Enabled false). Children: Ball > Fx_Sparkle (Attachment) > Fx_Sparkle (emitter); Chain > CableTop
- ServerStorage.Templates.Gear.sparks: 4 parts (Base1..4), 0 lights. Children per base: Fx_Spark (Attachment) > Fx_Spark (emitter), CableTop
- ServerStorage.Templates.Gear.fireworks: 1 part (Rack), 0 lights. Children: 3 x Fx_Shell (Attachment) > Fx_Shell (emitter), CableTop
- ServerStorage.Templates.Gear.jumbotrons: 4 parts (FrameL, FrameR, ScreenL, ScreenR), 0 lights. Children: JumboGui (SurfaceGui, same settings) on each screen with DisplayName and Combo (TextLabels), Headshot (ImageLabel); CableTop on each frame
- ServerStorage.Templates.Gear.hologram: 2 parts (Figure, Projector), 0 lights. Children: CableTop on Figure
- ReplicatedStorage.Assets.GearPreview.<the same ten ids>: identical copies (same counts; a property signature of every part, attachment, emitter and beam compared equal)
- ServerStorage.Templates.Gear.speakers and GearPreview.speakers: untouched (4 parts each)
- ServerStorage.Templates.Booth.DJDeck: 3 parts (DeckBody, JogL, JogR), no attachments, no lights
- ReplicatedStorage.Assets.Accessories.DJHeadphones: Accessory (AccessoryType Hat) > Handle (MeshPart, Anchored false, CanCollide false, Massless true) > HatAttachment

MEASURED NUMBERS vs C1 (template frame: origin = the gear anchor, +Y up, front +Z; studs). Measured with exact EditableMesh ray casts (AssetService:CreateEditableMeshAsync + RaycastLocal, which read the imported mesh vertices and cast rays against the true triangles) and, for painted features, the Color map texture and Meshy's preview render. All gear is scaled uniformly into its C1 envelope unless marked.
- lightbars: C1 Mount 16.5x1.5x1.5 hanging y -1.5..0 -> built 16.500 x 1.361 x 1.387, y -1.361..0 (scale 17.232, turned 180). The three lamp housings are open rectangular tunnels (lens windows 1.3 wide x 0.3 tall, front plane z +0.694) centred at x -4.95 / 0 / +4.95, window centre y -1.0. C1 said Bars at x -6/0/6: ray check at y -1.0 is OPEN at x -4.95, 0, +4.95 and hits solid tube (z 0.525) at x +-6. Bar1..3 (Neon Part 4x0.5x0.5, #FF3DA8) built at (-4.95/0/+4.95, -1.0, +0.75), so they overhang the 1.3-wide windows and sit in front of the housings (z 0.5..1.0). Cone1..5 at x -8..8 step 4, y -1.0, z +1.05. CableTop (0,0,0).
- haze: C1 each 2.5x2x2, nozzle "(front)" -> the mesh has its black round nozzle ports on the two +-X ENDS of the box (long axis), the front face is plain. The unit is turned -90 deg about Y so the native +X port faces +Z, and scaled to fit C1's 2.0 depth: Size 2.000 (z) x 1.540 (y) x 1.393 (x) at x +-6, base y 0 (scale 2.0888). Port tip plane z 1.000, centre (x +-0.02, y 0.738); Nozzle at (+-6, 0.755, 1.020), emitter direction world +Z (side-view capture confirms the plume flies toward +Z). CableTop (+-6, 1.540, 0) on the carry handle.
- confetti: C1 1.5x3x1.5 -> 1.453 x 3.000 x 1.442 at x +-3.5, base y 0. The funnel rim is the top (y 3.0), the funnel floor is at y 2.45 (0.55 deep); Fx_Confetti at (+-3.5, 2.96, 0) emitting up. CableTop (+-3.5, 3.0, 0).
- lasers: C1 6.5x2.5x3.5 -> 6.167 x 2.491 x 3.500 (Z-limited, scale 6.4397), pivot = the BODY CENTRE (voxel asset map: "Anchor_lasers = the centre of the body"; rev3 C1 does not say). Painted dark panel plane z +1.65..+1.675 with six round apertures at x +-0.41 / +-1.23 / +-2.05 (spacing 0.82), row centre y 0 (read from the Color map and Meshy's preview; geometry is flat there). Heads (Neon Part 5x0.5x0.5, #2EF2FF) at (0, 0, 1.9), spanning z 1.65..2.15 so its back face meets the panel; Beam1..6 at z 2.15, LaserBeam1..6 alternate #2EF2FF / #FF3DA8, Width 0.3. CableTop (0, 1.245, 0).
- ledpanels: C1 frame 4.5x8.5x1.2, Screen 4x8x0.5 -> frame 4.500 x 7.668 x 1.113 at x +-7, base y 0 (the mesh is wider-proportioned: 8.5 tall is not reachable uniformly). The screen opening is 3.40 wide x 6.44 tall (not 4 x 8), floor recessed 0.21 behind the front plane (floor z +0.349, bezel lip z +0.49). ScreenL/R Part 3.400 x 6.440 x 0.500 at (+-7, 3.834, +0.147): front face z 0.397, 0.048 in front of the floor; the screen's four corners are hidden under the bezel's rounded inner corners (ray z 0.493). PanelGui canvas 340 x 644. CableTop (+-7, 7.668, 0).
- jumbotrons: C1 frame 4.5x7.5x1.2, Screen 4x7x0.5 -> frame 4.500 x 7.322 x 1.146 at x +-9.5, base y 0, frame back plane z -0.5 (frame centre z +0.073, backs rest on the truss fronts per the voxel asset map); the top 0.36 is the hanging eyelet. Opening 3.40 x 5.84 (centre 0.12 below the frame centre), floor recessed 0.42. ScreenL/R 3.380 x 5.780 x 0.500 at (+-9.5, 3.541, +0.026), front 0.049 in front of the floor (top corners tuck under the chrome corner brackets). JumboGui canvas 338 x 578. CableTop (+-9.5, 7.322, 0.073) on the eyelet.
- mirrorball: C1 ball 3x3x3, chain y +1.5..+8 -> Ball 2.663 x 3.000 x 2.680 (scale 3.151; the top 0.34 is the hanging eyelet, so the sphere is not at the bbox centre). Sphere centre is the pivot: part centre lifted +0.158; ray check from the origin: surface 1.315..1.350 (radius 1.342). Eyelet top y 1.652. Chain (Cylinder Part 0.4 x 6.5, Metal, #4A4066) y 1.5..8.0 unchanged, CableTop (0, 8, 0) on it. BallLight in Ball (Range 16, Brightness 1.5, #F2EEFF).
- sparks: C1 1.5^3 -> 1.423 x 1.500 x 1.443 at x -9, -1.5, 1.5, 9, base y 0. The round grille (diameter about 1.0) is the top face, flush with the cage top y 1.500 (ray check); Fx_Spark at (x, 1.48, 0) emitting up.
- fireworks: C1 8.5x2.5x2.5 -> 8.500 x 2.111 x 2.288, base y 0. The rack has SIX hollow shell tubes (rims at y 2.11, bore open down to y 0.485) at x +-0.67 / +-2.02 / +-3.37; C1 and the voxel map ask for three Fx_Shell: placed at x -2.05, 0, +2.05 at y 2.111 (the outer two sit in tube bores, the middle one between tubes 3 and 4). CableTop (0, 2.111, 0).
- hologram: C1 Figure about 6x10x2, Projector 4x0.5x4 -> Figure 6.001 x 9.231 x 2.254 (uniform 9.7; against about 6x10x2: height -8%, depth +13%), Projector 3.969 x 0.480 x 4.000. Figure feet y 0.461 on the Projector top y 0.465 (ray check); toes point to +Z after the 180 deg turn (side silhouette). Figure Neon #2EF2FF Transparency 0.35, no SurfaceAppearance, TextureID "". CableTop (0, 9.692, 0) on the Figure (PrimaryPart = Figure, first listed).
- DJDeck: DeckBody exactly 8 x 4 x 3 (per-axis factors 8.363 / 8.389 / 7.150, all within 15% of uniform), origin = bottom centre. The real top surface is y 3.58..3.65 (plateau 3.64-3.65); the 4.0 bbox top is only the mixer knobs and faders. Two round wells (openings 1.91 x 1.54 after the Z squash, floor y 2.80) centred x +-2.28, z 0 (C1 said +-2.5; C4's world z -25 is 0.5 behind the deck centre, the wells are centred on it). JogL/JogR 2.000 x 0.183 x 2.004 (scale 2.0888) at (-2.28 / +2.28, 3.75, 0): 0.1 above the 3.65 plateau (C4's "0.1 above the top surface"); the 2.0 disc is wider than the well opening, so it rests on the surface over the well (ray check: disc bottom 3.659, highest surface under it 3.648).
- DJHeadphones: C1 "about 1.3 wide" -> Handle 1.900 x 1.096 x 0.541 with per-axis scale (2.1, 1.15, 1.15) (the only non-uniform scale besides the deck; see issue #2). HatAttachment Handle-local (0, +0.394, 0). Worn on a default R15 dummy (Head 1.159 x 1.182 x 1.161, HatAttachment (0, 0.5896, 0)): Handle centre 0.196 above the head centre, band underside 0.06 above the crown, cups at ear height, left cup spans |x| 0.412..0.950 against the head side 0.579 (about 0.37 beyond the head).

TAGGED OBJECTS:
- None. The gear templates carry no CollectionService tags and no attributes; the tags table has no row for them. The sockets are the names above (Mount, Bar1..3, Cone1..5, LightCone1..5, Nozzle, Fx_Haze, FogHiss, Fx_Confetti, Beam1..6, LaserBeam1..6, LaserSpot, PanelGui, Bar01..12, JumboGui, DisplayName, Combo, Headshot, BallLight, Fx_Sparkle, Fx_Spark, Fx_Shell, CableTop).
- CameraPoint: 0

ASSETS INSERTED:
(the 14 meshes were imported by the Game Master; each was cloned into its template and the import model was then moved out of Workspace. MeshIds and all 52 texture map ids are unchanged: compared against the imports before they were removed.)
- 72650550301816 "lightbars.Mount" -> ServerStorage.Templates.Gear.lightbars.Mount (+ GearPreview copy), 1 part, scripts stripped: 0, media ids: none
- 138342776730280 "haze.HazeUnit" -> Templates.Gear.haze.HazeL and HazeR (one MeshId), 2 parts, scripts stripped: 0, media ids: FogHiss SoundId "" (empty)
- 107963655950972 "confetti.Cannon" -> Templates.Gear.confetti.CannonL and CannonR, 2 parts, scripts stripped: 0, media ids: none
- 96274498930661 "lasers.Body" -> Templates.Gear.lasers.Body, 1 part, scripts stripped: 0, media ids: none
- 134515020022084 "ledpanels.LedFrame" -> Templates.Gear.ledpanels.FrameL and FrameR, 2 parts, scripts stripped: 0, media ids: none
- 97989768667689 "mirrorball.Ball" -> Templates.Gear.mirrorball.Ball, 1 part, scripts stripped: 0, media ids: none
- 98412571611442 "sparks.SparkBase" -> Templates.Gear.sparks.Base1..Base4, 4 parts, scripts stripped: 0, media ids: none
- 119992859088245 "fireworks.Rack" -> Templates.Gear.fireworks.Rack, 1 part, scripts stripped: 0, media ids: none
- 106764168073845 "jumbotrons.JumboFrame" -> Templates.Gear.jumbotrons.FrameL and FrameR, 2 parts, scripts stripped: 0, media ids: none
- 102221686363651 "hologram.Figure" (untextured) -> Templates.Gear.hologram.Figure, 1 part, scripts stripped: 0, media ids: none
- 104684936613940 "hologram.Projector" -> Templates.Gear.hologram.Projector, 1 part, scripts stripped: 0, media ids: none
- 118873045391514 "deck.DeckBody" -> Templates.Booth.DJDeck.DeckBody, 1 part, scripts stripped: 0, media ids: none
- 84529716427820 "deck.Jog" -> Templates.Booth.DJDeck.JogL and JogR, 2 parts, scripts stripped: 0, media ids: none
- 80029806379599 "accessories.DJHeadphones" -> ReplicatedStorage.Assets.Accessories.DJHeadphones.Handle, 1 part, scripts stripped: 0, media ids: none
- generated: none. Particle textures are built-in rbxasset paths only: smoke_main.dds (haze), sparkles_main.dds (spark, shell, sparkle), SquareParticle.png (confetti).
Texture maps in use (SurfaceAppearance, Color / Normal / Roughness / Metalness; the headphones, deck and jog included, the Figure has none):
  lightbars.Mount 73302641836519 / 140398781992280 / 77874762391419 / 130118879642377
  haze.HazeUnit 96504585360025 / 96761828908334 / 81012679844837 / 120776383933410
  confetti.Cannon 136616382311251 / 94611971001840 / 87464955319033 / 83205049728506
  lasers.Body 88887899588197 / 81703924255667 / 75074893339109 / 88239130404929
  ledpanels.LedFrame 94779316939323 / 101986792549390 / 85174694822388 / 129774210862699
  mirrorball.Ball 101193724069547 / 115154054640831 / 85519493056592 / 125014460512491
  sparks.SparkBase 81388589868111 / 135618273664488 / 135401477785796 / 114857439914575
  fireworks.Rack 108270336597981 / 89104351193183 / 83249175831544 / 79900486852095
  jumbotrons.JumboFrame 71385390772140 / 140167714294300 / 130887485501334 / 92735360935030
  hologram.Projector 95691340694137 / 102245693297952 / 137434778269849 / 104948868425859
  deck.DeckBody 114477594462112 / 119085637246395 / 99298002485951 / 125653926167417
  deck.Jog 119342066179244 / 75359740309599 / 106377601483681 / 108034114517471
  accessories.DJHeadphones 108550226996622 / 88775966410470 / 85662297766504 / 136123069620330
  Typed PreloadAsync: all 14 mesh ids Success (probed as MeshParts), the three particle textures Success, all 52 map ids Success (probed as ImageLabels).

VERIFICATION:
- Unanchored parts: 0 in the ten gear templates, their previews and DJDeck. The DJHeadphones Handle is unanchored by design (task: Anchored false). Default-named instances: 0, except 38 importer-created "SurfaceAppearance" children under the imported MeshParts, kept as imported (the speakers template does the same; renaming could break name-based lookups)
- Decorative or thin parts with CanCollide=true: 0 (every BasePart in the templates is CanCollide false by the A2 rule; this includes DeckBody and the jogs)
- Untagged slabs with CanCollide=false: not applicable to templates (the per-zone Map slab check does not apply; no Map zone was built)
- Interactive objects inside solid geometry: 0 (not applicable; no tagged objects)
- Sealed openings: 0 (not applicable). Sockets checked against the real mesh with ray casts: lens windows OPEN under Bar1..3; Screens seated 0.048 / 0.049 in front of the recess floors; Heads back face on the laser panel; haze Nozzle on the port tip (0.02); sparks grille tops at y 1.500; mirrorball origin within 0.03 of the sphere centre; hologram feet 0.004 from the disc top; jogs rest on the deck surface
- Structure check (p2-socket-6a): fails = [] for all ten templates and previews, DJDeck and DJHeadphones: part counts (4,2,2,2,4,2,4,1,4,2 = 27, plus speakers 4 = the 31 per booth of C1; DJDeck 3), A2 properties, Box fidelity, PrimaryPart and pivot, 85 required name-and-count checks (run on the template and on its preview), Neon contract (Bar1..3 and Heads are Parts with Material Neon), Screens are Parts with a SurfaceGui, hologram Figure untextured Neon, no scripts and no TextBox inside, every emitter/beam/light Enabled false, Beam Attachment1 nil, no emitter with an empty Texture, emission directions in world space (haze +Z, confetti/sparks/shells +Y), template equals preview, speakers untouched
- Tag counts match the tags table: yes (no tags)
- Console errors or warnings after build: 0 from the built content. The log shows only (a) "The execute_luau changed camera type" notices from my camera moves, (b) over 100 "Asset content representation is being generated / pending moderation" lines for 14 ids that are not among the 14 meshes or 52 maps (they came from the EditableMesh reads and resolved: every read succeeded), (c) "Asset 123480233606534 is not allowed to be forked" from my one failed CreateEditableMeshAsync on the default R15 head mesh
- Screenshot: taken after Studio rendered again (details below). Lightbars: three magenta Neon bars across the three housings, five violet cone beams fan to the targets. Haze: round black nozzles face the camera; fog flies toward +Z. Confetti: upright cannons, squares burst up (after the texture fix, issue #8). Lasers: cyan Heads bar centred on the front panel, six alternating cyan/magenta beams. Ledpanels and jumbotrons: dark screens seated in the openings, jumbotron eyelets on top. Mirrorball hangs from its chain with the PointLight halo. Sparks: four caged cubes, upward columns from the grilles. Fireworks: six shells on the rack, three columns rise from the top. Hologram: cyan DJ on the disc facing +Z. DJDeck: jogs centred over the wells, mixer between them. Headphones on a default R15 dummy: band over the head, cups at the ears. NO EYE SAW the SurfaceGui content (PanelGui bars, JumboGui labels): SurfaceGuis do not render in the Edit-mode capture (a control board with a default SurfaceGui, bright Frame and TextLabel showed nothing either), so those are verified structurally only
- Studio window: mid-cycle the viewport went white (the Studio window was minimized). I called open_application once, which launched a second empty Studio instance (id dd8a55e7..., closed again; it is finding 24 of report 08), then asked for File Explorer access to use the taskbar; the user denied it and I did not retry. By my next capture attempt the window rendered again. Studio is still in Edit mode and no play session was run

TOTAL PART COUNT: 0 / 900 (Workspace.Map does not exist yet; the hard limit in revision 3 B5 is 900. The templates live outside the static budget: 27 gear BaseParts + 4 speakers = 31 per booth, DJDeck 3, headphones 1. Workspace itself holds only Terrain, Baseplate, SpawnLocation)
SPAWN: none built (templates only; Workspace.SpawnLocation untouched)

REMOVED: The 14 imported model instances moved out of Workspace as the task asked, after the templates verified: lightbars.Mount, haze.HazeUnit, confetti.Cannon, lasers.Body, ledpanels.LedFrame, mirrorball.Ball, sparks.SparkBase, fireworks.Rack, jumbotrons.JumboFrame, hologram.Figure, hologram.Projector, deck.DeckBody, deck.Jog, accessories.DJHeadphones (destroyed, not parked: every id is in this report and in the chunk headers, and the templates carry the same MeshParts). Also my own temporary scenes Workspace.P2_Inspect and Workspace.P2_Preview (no P2_ instance is left anywhere). Not touched: speakers templates, Assets.Crowd.FanRig_A, ServerStorage.RBX_ANIMSAVES. Note: Workspace.RBX_MICROBONE_NODES (the Animation Editor's helpers) was present at my survey and gone at my cleanup; I did not touch it (the editor was probably closed)

ROLLBACK:
- Destroy ServerStorage.Templates.Gear.{lightbars, haze, confetti, lasers, ledpanels, mirrorball, sparks, fireworks, jumbotrons, hologram} (keep speakers), ReplicatedStorage.Assets.GearPreview.{the same ten} (keep speakers), ServerStorage.Templates.Booth (DJDeck), ReplicatedStorage.Assets.Accessories (DJHeadphones). The 14 imports can be re-imported from art/meshy/glb (ids above); rebuilding needs them in Workspace and then chunks 1, 2, 3, 4, 5 in world/
- Lighting before this cycle (untouched, so identical now): ClockTime 14.5, Brightness 3, Ambient 70,70,70, OutdoorAmbient 70,70,70
- Chunk files (rebuild order): T-Interactive/games/drop/world/p2-socket-1-lightbars-haze-confetti.luau (+ 1b patch, already folded into 1), p2-socket-2-lasers-ledpanels-jumbotrons.luau, p2-socket-3-mirrorball-sparks-fireworks-hologram.luau, p2-socket-4-djdeck.luau, p2-socket-5-djheadphones.luau; checks p2-socket-6a-verify-structure, 6b-verify-geometry, 6c-verify-geometry; p2-socket-7-preview, 7b-emitter-checks, p2-socket-8-cleanup. Nothing was committed or saved

ISSUES:
#1 [MEDIUM]: Screen sizes differ from C1 (the frame openings are smaller than 4x8 and 4x7)
Location: ServerStorage.Templates.Gear.ledpanels.ScreenL/ScreenR and jumbotrons.ScreenL/ScreenR (+ GearPreview copies)
Expected: ScreenL/R 4x8x0.5 (ledpanels), 4x7x0.5 (jumbotrons)   Actual: 3.40x6.44x0.5 and 3.38x5.78x0.5, sized to the measured openings (3.40x6.44 and 3.40x5.84); the ledpanels frame is 4.500 x 7.668 x 1.113 because the mesh cannot reach 8.5 tall uniformly
Impact: PanelGui and JumboGui canvases are 340x644 and 338x578 (aspect 1:1.89 and 1:1.71). A script or UI spec that assumes 1:2 or 4:7 (the 12 equaliser bars, the headshot square) will be off
Fix: architect — update C1 and the UI brief to these screen sizes; ui-designer styles PanelGui and JumboGui for them

#2 [MEDIUM]: DJHeadphones needed a per-axis scale to fit a head
Location: ReplicatedStorage.Assets.Accessories.DJHeadphones.Handle
Expected: uniform scale, about 1.3 wide   Actual: Size 1.900 x 1.096 x 0.541 from per-axis factors (2.1, 1.15, 1.15)
Impact: the mesh is tall and narrow for a head (cup-to-cup gap 0.42 mesh units against a 1.16-stud head, crown-to-ear 0.65). Uniform 1.3 wide would bury the cups' inner 0.28 inside the head (only about 0.07 of each 0.35-thick cup would show) and any bigger uniform scale lifts the band off the crown. The cup ring texture is stretched 1.8x along X, which matters for the EmissiveTint ring. HatAttachment is lifted 0.06 so the band clears the crown
Fix: architect — accept this fit, or send back for a wider-opening headphone mesh; if uniform is required, say whether buried cups are acceptable

#3 [MEDIUM]: SurfaceGui content has not been seen
Location: PanelGui and JumboGui on ledpanels.ScreenL/R and jumbotrons.ScreenL/R
Expected: a visual check of the equaliser bars and the name, combo and headshot labels   Actual: structure verified only (Face Back, LightInfluence 0, Brightness 1.2, Bar01..12, DisplayName, Combo, Headshot); the Edit-mode screen_capture does not draw SurfaceGuis (a minimal control board shows nothing either)
Impact: unknown placeholder look until someone sees it in a play session
Fix: ui-designer — look at them in a play session and style them; roblox-playtester or computer-player can capture it

#4 [LOW]: haze unit is turned 90 degrees and its envelope differs from C1
Location: ServerStorage.Templates.Gear.haze.HazeL/HazeR
Expected: each 2.5x2x2 facing +Z   Actual: the nozzle ports are on the +-X ends of the mesh, so each unit is turned -90 deg about Y: 1.393 (x) x 1.540 (y) x 2.000 (z), z -1.0..+1.0 around the anchor (front at world z -18.25 for Anchor_haze z -19.25), x +-0.70 around +-6
Impact: the nozzle faces the crowd as the concept intended, but the footprint is narrower and shorter than C1; no overlap with the speaker stacks (gap 0.05 in x)
Fix: architect — update C1 (or ask for a regenerate with the nozzle on the front face)

#5 [LOW]: lightbars Bars cannot sit inside the real lens windows
Location: ServerStorage.Templates.Gear.lightbars.Bar1..Bar3
Expected: 4x0.5x0.5 Neon in the lens slots at x -6/0/6   Actual: the windows are 1.3x0.3 at x -4.95/0/+4.95; Bars kept at 4x0.5x0.5 and centred on the housings at (+-4.95/0, -1.0, 0.75), overhanging each 1.6-wide housing by about 1.2 on each side and standing 0.3 proud of the front plane
Impact: reads as a three-segment neon strip across the lower tube; the housings' own windows are hidden behind it. Bars 1..3 are separated by 0.95 gaps
Fix: architect — keep, or shrink the Bars to about 1.3x0.3x0.3 to seat them in the windows (Neon contract names stay)

#6 [LOW]: jog and deck seats differ from C1 and C4
Location: ServerStorage.Templates.Booth.DJDeck.JogL/JogR
Expected: x -2.5 / +2.5, y 0.1 above a top at deck-local y 4, world z -25 (0.5 behind the deck centre)   Actual: x -2.28 / +2.28, y 3.75, z 0: the deck's real top surface is 3.65 (knobs and faders reach 4.0), the wells are centred on the deck's z centre
Impact: the architecture's world top of 8.0 (deck y 4..8) is really 7.65 (4 + 3.65), 0.35 lower, with only the knobs and faders reaching 8.0. If the DeckLights, NamePlate or DeckSpot positions were set against 8.0 they sit 0.35 high; nothing collides (DeckBody is CanCollide false)
Fix: architect — update C4 numbers; luau-scripter spins JogL/JogR about their own Y axis (the part centres are on the disc axes)

#7 [LOW]: fireworks Rack has six shell tubes, the spec has three emitters
Location: ServerStorage.Templates.Gear.fireworks.Rack
Expected: 3 Fx_Shell at the tube mouths   Actual: 3 Fx_Shell at x -2.05, 0, +2.05; the outer two sit in tube bores (tubes at x +-2.02), the middle one is between tubes 3 and 4 (+-0.67)
Impact: none functional; shells are fired with :Emit and all three are valid emit points
Fix: architect — accept, or move the middle emitter to a real tube (x +-0.67) and lose the left/centre/right symmetry

#8 [LOW]: findings for luau-notes (Studio viewport) and a texture fix
Location: ServerStorage.Templates.Gear.confetti (Fx_Confetti, fixed); the Studio Edit viewport
Expected: confetti with the "default square texture"   Actual: an empty ParticleEmitter.Texture renders NOTHING (tested: invisible); the built-in square is rbxasset://textures/particles/SquareParticle.png, now set on all four Fx_Confetti emitters (chunk 1 and the 1b patch). Also: Edit-mode particles only simulate while the emitter is in the camera view (hold workspace.CurrentCamera on the view with task.wait before screen_capture, see 7b); SurfaceGuis never render in the Edit capture; CreateEditableMeshAsync(Content.fromUri(meshId)) reads the mesh vertices and RaycastLocal gives exact ray hits (it fails on Roblox-owned meshes such as the R15 head)
Impact: any scripter or world-builder who leaves a Texture empty ships an invisible effect
Fix: world-builder — done (chunks 1 and 1b); for the Game Master: add these findings to luau-notes KNOWN GOTCHAS

#9 [LOW]: texture detail and unused metalness maps
Location: the imported SurfaceAppearances (all 13 textured meshes)
Expected: Metalness only on metal classes (B3: lightbars, lasers, mirrorball, deck, jogs); sharp painted detail   Actual: every textured mesh arrived with a MetalnessMap (52 map ids = 13 x 4), including haze, confetti, ledpanels, sparks, fireworks, jumbotrons, Projector and the headphones; nothing was changed (hard rule: never change a texture id). At 512 px the painted laser apertures are about 7 texels per stud, and in the captures the fireworks front glass panel and the deck front show a soft, blurry diagonal seam
Impact: a little texture memory (one small map per mesh) and soft close-ups; the lasers' apertures are hidden behind the neon Heads anyway
Fix: architect — decide whether to clear the unused MetalnessMaps as the pilot did for FanRig_A and whether to re-check the 844x390 readability captures (G5) once the booth is built

#10 [LOW]: sparks overlap the speaker stacks slightly in world space
Location: gear anchors Anchor_sparks (cx, 4, -18.5) and Anchor_speakers (cx, 4, -21)
Expected: no overlap   Actual: Base1 and Base4 (x +-9, z back plane -19.22) overlap the stack front plane (z -19.06) by 0.16 studs over the lowest 1.5 studs of the stack; the haze (x +-6.7..-5.3) just clears the stack (gap 0.05)
Impact: cosmetic only
Fix: architect — nudge Anchor_sparks 0.2 toward +z, or accept

#11 [LOW]: sockets the scripter should know about
Location: all gear templates
Expected: n/a   Actual: (1) pivots: floor gear (haze, confetti, ledpanels, sparks, fireworks, jumbotrons, hologram) pivot at the base centre; lightbars at the TOP centre of the Mount (hangs y -1.361..0); lasers at the BODY CENTRE; mirrorball at the SPHERE CENTRE (Ball spins about Y without moving the pivot). (2) Attachment and emitter share the name where both documents name them (Fx_Confetti, Fx_Spark, Fx_Sparkle, Fx_Shell x3; haze is Nozzle > Fx_Haze), all emit through EmissionDirection Front on an attachment whose -Z is the intended direction (upward, haze +Z); burst emitters have Rate 0 (call :Emit), Fx_Haze Rate 3 and Fx_Sparkle Rate 6 are the base rates to scale by tier. (3) The hologram PrimaryPart is the Figure (first listed): scaling its Size moves GetPivot, so pulse by Size with a CFrame correction on the clone. (4) LightCone beams are in Mount, LaserBeam beams in Heads, both with Attachment1 nil. (5) DeckBody and the jogs are CanCollide false by A2. (6) Fx.LightCones style as built: Width0 0.5 to Width1 6, #8A5CFF, Transparency 0.55 to 0.9
Impact: avoids guessing in StageFx and StageService
Fix: luau-scripter — use the template children by name; never place parts from the C1 numbers

WAITING ON AIDEN:
- { "gate": "studio_ui", "ask": "Save the 'music game' place after review: the ten gear templates, GearPreview copies, DJDeck and DJHeadphones exist only in the open Studio session (the MCP cannot save)", "since": "2026-10-22" }

READY FOR REVIEW
