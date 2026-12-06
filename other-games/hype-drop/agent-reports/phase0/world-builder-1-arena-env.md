=== WORLD BUILT ===
Cycle: 1 (HYPE DROP Phase 0: code and world build; world-builder run 1 of 2)
Studio: 8bd24564-0554-4884-ac3a-dc94a1856842 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/phase0/world-builder-1-arena-env.md
Report file (absolute): C:\Users\aiden\LifeIsRoblox\T-Interactive\games\drop\reports\phase0\world-builder-1-arena-env.md
Architecture: T-Interactive/games/drop/architecture.md (rev 2) + reports/06 (rev 3: A1 #21 #25-27, A2, C0, C3, Q19, D5) + reports/09 (rev 3.1: RB1, RB12) + reports/11 (Templates.Arena, -Z import facing)
Task: static environment and the shared arena: Lighting, StreamingEnabled, SoundService, ReplicatedStorage.Assets.Fx (12), Workspace.Map.Arena, Workspace.Map.Wings, default-scene clean-up (Map.Booths is run 2)

BUILD TYPE: fresh
LIGHTING: configured (ClockTime 23, Brightness 1.2, Ambient 90,74,128 = #5A4A80, OutdoorAmbient 110,92,156 = #6E5C9C; also ExposureCompensation 0.3, EnvironmentDiffuseScale 0.2, EnvironmentSpecularScale 0.5, GlobalShadows true, FogColor #1E1236, FogStart 300, FogEnd 900). Lighting.Technology = Future was NOT set: see ISSUES #1.

LIGHTING CHILDREN (exactly four now, read back):
- NightSky [Sky]: the place's default Sky renamed; StarCount 3000, CelestialBodiesShown false, default skybox textures untouched
- Atmosphere: Density 0.25, Offset 0, Color #1E1236, Decay #3A2860, Glare 0, Haze 1
- StageBloom [BloomEffect]: the default Bloom renamed; Intensity 0.6, Size 24, Threshold 1.6, Enabled
- VenueGrade [ColorCorrectionEffect]: new; Brightness 0.05, Contrast 0.12, Saturation 0.2, TintColor #FFF4E6 (luma 0.96, above the 0.85 floor), Enabled
- Removed: SunRays [SunRaysEffect], DepthOfField [DepthOfFieldEffect] (the place's defaults; their values are under ROLLBACK)
- Ambient luma 0.319 and OutdoorAmbient luma 0.394, as A:875 states
- Workspace.StreamingEnabled: true -> false (set fine from execute_luau, read back false)

SOUNDSERVICE (read back):
- DropMusic [Sound] SoundId "", Looped false, Volume 0.8; child BuildFilter [EqualizerSoundEffect] Enabled false (gains left at the engine defaults: MusicSync sets Sync.FilterLowGainDb / FilterMidGainDb when it turns the filter on)
- BeatClick [Sound] SoundId "rbxasset://sounds/electronicpingshort.wav" = Balance.Audio.BeatClickContent (A:680), a built-in path, so it was used; Looped false, Volume 0.5 (= Balance.Audio.BeatClickVolume). Typed PreloadAsync: Success, TimeLength 0.720 s
- CrowdBed [Sound] SoundId "" (set at runtime), Looped true, Volume 0.25 (= Balance.Audio.CrowdBedVolume)
- None of the three is playing

ASSETS.FX (ReplicatedStorage.Assets.Fx, 12 templates; nothing else under Assets was touched; names exactly as A:262 asserts):
- Shape (so StageFx can find things by name and class): a particle template is an Attachment named like the effect holding ParticleEmitters named by role; LaserBeams and LightCones are Beams; HeadlineBurst is a Frame. Every emitter ships Enabled false; burst emitters have Rate 0 and the intended default :Emit count in the number attribute BurstCount (all <= 40); built-in textures only (sparkles_main.dds, smoke_main.dds, SquareParticle.png); no sound, no rbxassetid.
- TapSpark [Attachment] > Sparks (gold, 10 per burst) | FizzleSpark > Sparks (grey, 6) | AuraWisp > Wisps (steady Rate 8, sparkles #FF3DA8 -> #8A5CFF, LightEmission 1) + PointLight AuraLight (#FF3DA8, Range 14, Brightness 1.2, Enabled FALSE) | Confetti > Pieces (five neon swatches, 40) | PyroBurst > Sparks (spark column, 30) + Glow (warm glow, 4) | PyroGlow > GlowColumn (steady Rate 10, Reduced Motion) | FogPuff > Puff (8) | HologramShimmer > Shimmer (24) | GearLand > DustRing (#C9C2E6, 28, a FLAT ring: EmissionDirection Front, SpreadAngle (0, 180); checked in the viewport, see ISSUES #5) | LaserBeams [Beam] (the Phase 2 LaserBeam style: Width 0.3, LightEmission 1, FaceCamera, Enabled false) | LightCones [Beam] (the LightCone style: Width 0.5 -> 6, Transparency 0.55 -> 0.9, Enabled false) | HeadlineBurst [Frame] (rev 3 Q19: the SurfaceGui ring as it starts: UICorner RingCorner + UIStroke RingStroke gold, Thickness 10)

ZONES BUILT:
- Map/Arena: 64 parts, 2 lights, openings: none (nothing walkable but the Floor, StageDeck and spawn pad; the player is anchored on a booth deck), CameraPoint: yes (WideShot, BoothIndex 0)
- Map/Wings: 4 parts, 2 lights, openings: none, CameraPoint: no (the tags table counts 9 CameraPoints: Booths 8 + Arena WideShot 1; none belongs to Wings)

STRUCTURE AND NAMES (exact; sizes and positions are part centres and were read back within 0.01 stud):
- Workspace.Map [Folder] > Arena [Folder], Wings [Folder] (Booths is run 2)
- Arena.Floor [Part] 256x2x200 at (0, -1, -20), top Y 0, #1E1236, SmoothPlastic, solid
- Arena.StageDeck [Part] 200x4x30 at (0, 2, -33), top Y 4, #2A1C4A, SmoothPlastic, solid
- Arena.SpawnLocation [SpawnLocation] 6x1x6 at (0, 0.5, 0), #3A2860, Neutral true, Duration 0, Enabled true, Orientation (0,0,0), solid
- Arena.Barricade [Folder] > Segment1..Segment25 [MeshPart] 8x3x1, centre (-96 + 8(k-1), 1.5, -16.5), front (the magenta rail) +Z; clones of Templates.Arena.Barricade.Segment (MeshId 129043945139014), PivotOffset reset to identity
- Arena.Trusses [Folder] > Truss0..Truss8 [Part] 2x32x2 at (-96 + 24j, 20, -45), y 4..36, Transparency 1, four Textures LatticeFront / LatticeBack / LatticeLeft / LatticeRight (clones of Templates.Arena.Lattice, rbxassetid://92324961338027, StudsPerTile 2x2)
- Arena.TopBeam [Folder] > TopBeam1..TopBeam4 [Part] 49x2x2 at x -73.5 / -24.5 / 24.5 / 73.5, y 37, z -45 (together 196x2x2 at (0, 37, -45)), Transparency 1, Lattice on Front/Back/Top/Bottom (+ Left on TopBeam1, Right on TopBeam4)
- Arena.SkyRigBody [Part] 192x1x2 at (0, 38.5, -45), Transparency 1, Lattice on all six faces (StudsPerTileV 1 on the 1-stud-high faces so a whole bay shows). Children: Attachments SkyLampL (-48, 35, -44) and SkyLampR (48, 35, -44), aimed at (-24, 0, -10) and (24, 0, -10), each with a SpotLight SkySpot (Face Front, Brightness 2, Range 60, Angle 90 default, #8A5CFF left / #FF3DA8 right, Shadows false, Enabled true). The lights sit in Attachments (as the booth FillAtt / HushAtt specs do), so they cost 0 parts
- Arena.SkyRig [Folder] > Head1..Head16 [MeshPart] 1.5x2x1.5 at (-90 + 12(n-1), 35.75, -43.75), resting upright, lens +Z (clones of Templates.Arena.SkyHead.Head, MeshId 133543386615991). Each Head<n> holds: Attachment Sky (the template's lens attachment, world (x, 35.329, -43.037)), Beam SkyBeam<n> (Attachment0 = Head<n>.Sky, Attachment1 = Floor.SkyTarget<n>, Enabled false, violet / magenta / cyan in turn, Width 0.25 -> 3, LightEmission 1), SurfaceAppearance
- Arena.Floor > Attachments SkyTarget1..SkyTarget16 at world (-90 + 12(n-1), 0, 20)
- Arena.HeadlineScreen [Part] 192x24x1 at (0, 22, -47.5), #0B0716, tag HeadlineScreen, SurfaceGui HeadlineGui (below)
- Arena.HeadlineFrame [Folder] > Top (194x1x1.2 at y 34.5), Bottom (y 9.5), Left (1x26x1.2 at x -96.5), Right (x 96.5), z -47.5, #4A4066, SmoothPlastic. The Top / Bottom bars overlap the Left / Right bars in four 1x1x1.2 corner blocks, as the C3 numbers give; same colour, so nothing shows
- Arena.WideShot [Part] 1x1x1, Transparency 1, no collide / query / touch, CFrame lookAt((0, 30, 100), (0, 16, -40)), tag CameraPoint, attribute BoothIndex 0 (number)
- Wings.WingL, Wings.WingR [Model] clones of Templates.Arena.WingTower, centres (-108, 12, -30) and (108, 12, -30), base on y 0, BOTH front +Z (the same rotation: C3's "WingR rotated 180" would face away from the crowd). Each holds Tower [MeshPart] 6.637x24x6.736 (PrimaryPart, MeshId 81748787389214) and WingLights [Part, Neon #2EF2FF] 0.22x17.5x0.22 with PointLight WingLight (Range 20, Brightness 1, Enabled true: ships on, as in the template). WingLights sits at (-105.48, 13.75, -27.56) and (110.52, 13.75, -27.56): the same side of the tower on both wings
- HeadlineGui [SurfaceGui] Face Back (+Z), SizingMode PixelsPerStud, PixelsPerStud 10 (canvas 1920x240 = 8:1, as the wall), LightInfluence 0, Brightness 1.2, AlwaysOnTop false, ZIndexBehavior Sibling, ClipsDescendants true. 38 descendants, all Scale-sized, BorderSizePixel 0, labels TextScaled false / RichText false / AutoLocalize false, Sarpanch Bold 34, #F2EEFF. Readable content is in the top band (Scale y 0..0.35 = world y 34..26). A booth camera sees about 84 of the wall's 192 studs at Camera.Fov 45 (95 at Fov 50), so the content is two blocks either side of the centre, which stays free for the boss portrait:
    Backlight (Frame 1x1, #0B0716, ZIndex 0; not in A:962, added like PanelGui / JumboGui have)
    CrowdLabel (TextLabel "CROWD · 6 DJs", pos .10,.04, size .34,.17), CrowdBar (Frame pos .10,.23 size .34,.075 #1E1236) > Fill (Frame size .35,1 #2EF2FF)
    TrackLabel (TextLabel "BOSS SET · Midnight Rush", pos .56,.04, size .34,.17), SongBar (Frame pos .56,.23 size .34,.075 #1E1236) > Fill (Frame size 0,1 #FFD34D)
    RivalPanel (Frame, AnchorPoint .5,0, pos .5,.04, size .075,.6 = 144x144 px, transparent, ZIndex 3) > UIAspectRatioConstraint SquareAspect (1), RivalView [ViewportFrame] (Size 1,1, transparent, Ambient #8A7CB0, LightColor #F2EEFF, LightDirection (-0.3, -1, -0.6); D5; StageFx adds the WorldModel and the Camera). No PixelGrid yet: StageFx builds the 144 pixel Frames (A:545, D5)
    VisualiserBars (Frame pos 0,.36 size 1,.29, transparent) > Bar01..Bar24 (Frame, AnchorPoint .5,.5, pos ((k-.5)/24, .5), size (.028, h_k), #2EF2FF, idle h_k = 0.30 + 0.55 sin(pi (k-.5)/24)); the band y .36..65 is the part of the wall that stays above the venue facades
    BurstLayer (Frame, AnchorPoint .5,.5, pos .5,.5, size .02,.2, transparent, ZIndex 5; invisible at rest through its UIStroke) > BurstCorner (UICorner 0.5), BurstStroke (UIStroke Border, Thickness 10, #FFD34D, Transparency 1)
- Not built, by design: Arena.SkyRigHeads (rev 2; the 16 Head MeshParts replace it), the Booths, any script

TAGGED OBJECTS:
- HeadlineScreen: 1 (Arena.HeadlineScreen, no attributes)
- CameraPoint: 1 (Arena.WideShot, BoothIndex 0; the 8 booth CameraPoints are run 2, total 9)

ASSETS INSERTED:
- None inserted (no search_asset / insert_asset). Cloned from the Phase 4 templates, no new id: Barricade.Segment 129043945139014, SkyHead.Head 133543386615991, WingTower.Tower 81748787389214 (+ their SurfaceAppearance maps) and Lattice 92324961338027. Typed PreloadAsync of Lattice, CrowdStrip1 (77098755812735), CrowdStrip2 (137370241017497) and a placed truss texture: all four Success from this session (the check Phase 4 issue #9 asked for; it is the owner's session, so it cannot show what other players see until moderation has finished)
- generated (generate_material, 3 calls, 4 variants each, in MaterialService.AssistantMaterials["Material: <id>"]): StageFloor (Concrete, "polished near-white light grey stage floor, smooth glossy surface with very subtle scuffs and fine scratches, uniform even tone, seamless"), StageDecking (WoodPlanks, "near-white light grey painted wooden stage decking, tight even planks, glossy finish, subtle scuffs, seamless, uniform tone"), FrameMetal (Metal, "brushed light grey metal, fine straight brushed grain, subtle wear, seamless, uniform tone"); plus StageFloor1..3, StageDecking1..3, FrameMetal1..3. NOT APPLIED to any part (see ISSUES #2). No script, Sound or Decal in anything inserted

VERIFICATION:
- Spec check (chunk 10): 68 BaseParts checked against the spec sizes and centres: 0 outside 0.01 stud; every Barricade segment and Head front +Z; SkyBeam1..16 each wired Head<n>.Sky -> Floor.SkyTarget<n> and Enabled false; every SkyTarget at (x, 0, 20); both Wing towers front +Z; HeadlineGui Face Back, LightInfluence 0, Brightness 1.2 and all named children, 24 bars
- Unanchored parts: 0
- Default-named instances: 0 unexplained. Two exemptions, both listed in ISSUES #8: the spawn pad is named SpawnLocation because A:1035 and the task name it so; 43 SurfaceAppearance children (25 barricade + 16 heads + 2 wing towers) keep the importer's name, identical to the templates
- Decorative or thin parts with CanCollide=true: 0 (the only CanCollide=true parts under Map: Arena.Floor, Arena.StageDeck, Arena.SpawnLocation); every MeshPart carries the A2 set (Anchored, CanCollide / CanQuery / CanTouch / CastShadow false, CollisionFidelity Box, RenderFidelity Automatic, DoubleSided false): 0 bad of 43
- Untagged slabs with CanCollide=false: 0
- Interactive objects inside solid geometry: 0 (the tagged parts are HeadlineScreen and WideShot; neither is inside a solid)
- Sealed openings: 0 (no openings in these zones)
- Spawn: exactly one SpawnLocation in the place (Map.Arena.SpawnLocation, Enabled, Neutral); Orientation (0,0,0), LookVector (0, 0, -1); dot(LookVector, (HeadlineScreen.Position - spawn.Position).Unit) = 0.911 > 0
- Tag counts match the tags table: yes for this run (HeadlineScreen 1 of 1; CameraPoint 1 of the 9 the table totals after run 2)
- Fx (chunk 15): 12 of 12 names, 10 emitters, 0 bad (all rbxasset textures, Enabled false, BurstCount <= 40), 2 Beams, 1 PointLight, 1 Frame ring
- Lighting read-back (chunk 15): Brightness 1.20, Ambient 90,74,128 (#5A4A80), OutdoorAmbient 110,92,156 (#6E5C9C), ClockTime 23.00; the four children above; Workspace.StreamingEnabled false
- Scripts under Workspace.Map: 0. Templates.Arena untouched (3 Models, same pivots and MeshIds; 3 Textures)
- Console errors or warnings after build: 0 script errors. Roblox lines only: many "ContentId ... Asset content representation is being generated" (the new-asset noise earlier phases saw; includes the generated variants' map ids and, once each, the Lattice and CrowdStrip2 ids, which preload as Success now), the old Phase 4 "ClubDanceTiles2 NormalMap NetFail" lines, and one pcall-caught "The current thread cannot read 'Technology' (lacking capability RobloxScript)" from chunk 1
- Screenshot: taken. screen_capture from the WideShot CFrame (camera (0, 30, 100) looking at (0, 16, -40), Camera.WideFov 60, set on the Studio camera for the capture and put back to Fov 70) at 1920x1002: the whole arena is in frame and nothing floats or clips. The LED wall reads as a dark panel with the top-band text "CROWD · 6 DJs" and "BOSS SET · Midnight Rush", the cyan Crowd bar filled to 35%, and the 24 cyan visualiser bars in the middle band; the violet-bordered frame, the lattice trusses (faint, vertical, every 24 studs) and the top beam with the 16 sky heads (blue lenses) are visible; the SkyRig lamps lay a violet pool on the left and a magenta pool on the right across the deck and barricade, whose magenta rail faces the camera; both Wing towers (cyan frame, grey line array) stand outside the deck ends facing the camera; the 6x6 spawn pad shows as a faint violet slab in front of the barricade. The open floor and the sky are near-black navy with faint stars (ISSUES #3). Also captured from booth-like cameras (-12, 13, 10) -> (-12, 13, -40) Fov 45 and from the wing: lattice trusses, frame, heads and WingL read correctly. A white ruler-and-dot overlay at the lower left of every capture is Studio's own viewport hover overlay, not part of the place. The first capture timed out because Studio was minimised (RenderStepped 0); I ran the repo's tools/front.ps1 once (restores and maximises the "music game" window, no keystrokes) and rendering resumed (87 RenderStepped in 1.5 s). Edit mode throughout; no play session
- WideShot projection at Fov 60 (fractions of the viewport, 0..1 inside), 16:9 | 844x390: wall top-left (0.179, 0.390) | (0.237, 0.390); wall top-right (0.821, 0.390) | (0.763, 0.390); top band bottom-left (0.181, 0.437) | (0.238, 0.437); WingL top outer (0.083, 0.454) | (0.157, 0.454); WingR top outer (0.917, 0.454) | (0.843, 0.454); deck ends (0.094 / 0.906, 0.602) | (0.167 / 0.833, 0.602); spawn pad (0.500, 0.660) both. RB11 criterion 5 (top band visible): yes. From a booth CameraPoint (cx, 13, 10) at Fov 45 the top band sits at y 0.06..0.23 (computed), and run 2 owns that check

TOTAL PART COUNT: 68 / 900 (BaseParts under Workspace.Map: Arena 64 = Floor 1, StageDeck 1, Barricade 25, Truss 9, TopBeam 4, HeadlineScreen 1, HeadlineFrame 4, SkyRigBody 1, Head 16, WideShot 1, SpawnLocation 1; Wings 4 = 2 x (Tower, WingLights). Exactly rev 3 B5's Arena 64 + Wings 4. Lights under Map: 4 = SkySpot x2, WingLight x2, matching the A:1220 lights budget rows SkyRig 2 and WingLights 2)
SPAWN: Map/Arena/SpawnLocation at (0, 0.5, 0)

REMOVED:
- Workspace.Baseplate (task item 7): Part 2048x16x2048 at (0, -8, 0), Plastic, Color (91,91,91). Destroyed after the Arena existed
- Workspace.SpawnLocation (the template spawn, task item 7): 12x1x12 at (0, 0.5, 0), Neutral, Duration 0. Destroyed; Map.Arena.SpawnLocation replaces it
- Lighting.SunRays (Intensity 0.010, Spread 0.100, Enabled true) and Lighting.DepthOfField (FarIntensity 0.100, FocusDistance 0.1, InFocusRadius 30, NearIntensity 0.750, Enabled false): the place's defaults, destroyed so only the four architecture children remain. Lighting.Sky and Lighting.Bloom were repurposed (renamed NightSky, StageBloom), not removed
- MOVED, not removed: Workspace.DJ_R15Rig -> ServerStorage.AuthoringRigs.DJ_R15Rig, unchanged (214 descendants before and after, pivot (200, 3.19, 0) identical), so players never see it. It goes back to Workspace only for DJ clip editing; ServerStorage.RBX_ANIMSAVES.DJ_R15Rig still points at the same instance (read back: ServerStorage.AuthoringRigs.DJ_R15Rig)
- Temporary and already destroyed: Workspace.P0_FxTest (Fx test clones on invisible anchors, chunk 13 / 13b / 14)
- Workspace now holds: Terrain, Camera, Map. Studio camera restored to (0, 14, 30), Fov 70, Scriptable

ROLLBACK:
- Destroy Workspace.Map (Arena and Wings), ReplicatedStorage.Assets.Fx, ServerStorage.AuthoringRigs (after moving DJ_R15Rig back to Workspace), SoundService.DropMusic (with BuildFilter), SoundService.BeatClick, SoundService.CrowdBed, and MaterialService.AssistantMaterials["Material: StageFloor"], ["Material: StageDecking"], ["Material: FrameMetal"] (all created this run)
- Lighting before this run: ClockTime 14.5, Brightness 3, Ambient 70,70,70, OutdoorAmbient 70,70,70
- Also changed in Lighting: ExposureCompensation 0, EnvironmentDiffuseScale 1, EnvironmentSpecularScale 1, FogColor 192,192,192, FogStart 0, FogEnd 100000 (GlobalShadows true, unchanged). Children before: Sky (StarCount 3000, CelestialBodiesShown true), Atmosphere (Density 0.30, Offset 0.25, Color 199,199,199, Decay 106,112,125, Glare 0, Haze 0), Bloom (Intensity 1, Size 24, Threshold 2), SunRays and DepthOfField as listed under REMOVED, no VenueGrade
- Workspace.StreamingEnabled back to true. Recreate Workspace.Baseplate (Part 2048x16x2048 at (0, -8, 0), Anchored, Plastic, (91,91,91)) and Workspace.SpawnLocation (12x1x12 at (0, 0.5, 0), Neutral, Duration 0) if the default scene is wanted again
- Nothing was saved or published: closing Studio without saving returns the place to the last save (gate #20's, with the Phase 4 templates and none of this run's changes)
- Repo: delete reports/phase0/world-builder-1-arena-env.md and world/p0-w1-*.luau (18 new, untracked)

ISSUES:
#1 [MEDIUM]: Lighting.Technology could not be set to Future
Location: Lighting.Technology
Expected: Future (rev 3 A1 #21), needed for PBR specular and emissive
Actual: execute_luau refuses both ways: write "The current thread cannot write 'Technology' (lacking capability RobloxScript)", read "The current thread cannot read 'Technology' (lacking capability RobloxScript)". Its value is unknown and untouched
Impact: SurfaceAppearance specular / emissive on the Meshy assets and any MaterialVariant render without the Future model until it is set; the colour and brightness judgements in captures (floor, frame, metal) are for the current technology
Fix: Game Master (gate #12, studio_ui) - set Lighting.Technology = Future in Studio's Properties window; then recapture the WideShot and re-run chunk 11 (ISSUES #2)

#2 [LOW]: the three generated MaterialVariants are not applied
Location: MaterialService.AssistantMaterials["Material: StageFloor" | "StageDecking" | "FrameMetal"] (4 variants each, the first of each name is the one the tool returned); chunk world/p0-w1-11-material-variants.luau
Expected: rev 3 C3 puts StageFloor on Arena.Floor, StageDecking on Arena.StageDeck, FrameMetal on Arena.HeadlineFrame
Actual: applied, captured before and after at (-12, 13, 10) -> (-12, 13, -40), Fov 45, then taken OFF (chunk 12): without Future the PBR variants made the Floor and StageDeck visibly darker (judged by eye, no pixel measurement) and the HeadlineFrame almost black (the Metal variant draws as unlit metal), although each was prompted as a near-white texture so that Part.Color keeps the hue. Floor, StageDeck and HeadlineFrame are SmoothPlastic with the architecture colours and no variant
Impact: none for play; the floor and deck lack the glossy scuffed look C3 wants
Fix: world-builder (a later run) - after ISSUES #1, run chunk 11 and judge it by capture; StageFloor1..3, StageDecking1..3 and FrameMetal1..3 are alternates (Game Master: keep or delete, as for Phase 4's ClubDanceTiles1 and 3)

#3 [LOW]: the open floor reads as near-black navy
Location: Workspace.Map.Arena.Floor (#1E1236) under Lighting.OutdoorAmbient #6E5C9C at ClockTime 23
Expected: "readable, never black" (A:872)
Actual: not black (the wall, neon, deck pools, wings and heads read in every capture; Ambient / OutdoorAmbient luma 0.32 / 0.39 as specified), but outside the two SkyRig pools the floor is a near-black navy and the 6x6 spawn pad (#3A2860) barely separates from it. At night there is no directional light, so Floor colour x ambient is all there is
Impact: the crowd floor and the spawn view are dim; avatars, fans and the neon should still contrast (playtester Test 4 and the G5 readability captures decide)
Fix: architect - only if a lighter floor is wanted: Floor colour or OutdoorAmbient is a one-line change. No change made: the values are the architecture's

#4 [LOW]: the heads' lens attachment is named Sky, not Sky1..16
Location: Workspace.Map.Arena.SkyRig.Head1..Head16.Sky
Expected: the task text says "Sky1..16 attachments" (rev 2 A:965); rev 3 C3 says one Attachment `Sky` at each lens and Beams SkyBeam1..16
Actual: rev 3 wins: each Head<n> has Sky, SkyBeam<n> (child of the head) and Floor.SkyTarget<n>
Impact: a StageFx lookup of Sky<n> finds nothing
Fix: luau-scripter - look up Head<n>.Sky and Head<n>.SkyBeam<n>; if StageFx wants Sky1..16, say so and it is one rename per head

#5 [LOW]: Fx template shapes and defaults StageFx should know
Location: ReplicatedStorage.Assets.Fx
Expected: A:925 gives the 12 names, a few looks, "built-in textures, bursts <= 40"; no shape
Actual: as listed under ASSETS.FX. Choices to confirm: the PointLight AuraLight ships Enabled FALSE (StageFx turns it on with the aura); emitters are fired with :Emit(BurstCount); HeadlineBurst is a Frame ring because rev 3 Q19 makes it a SurfaceGui layer (HeadlineGui.BurstLayer is the live copy: invisible at rest because its stroke Transparency is 1, size .02 x .2 centred; StageFx writes both ends of the tween); GearLand's flat ring needs SpreadAngle (0, 180) with EmissionDirection Front (the first guess, (180, 0), drew a vertical ring: chunks 13b / 3b); LaserBeams and LightCones carry no attachments (StageFx wires them)
Impact: a StageFx that expects another shape would find nothing or mis-fire
Fix: luau-scripter - read the template by name and class; send back any shape you want changed

#6 [LOW]: HeadlineGui layout is the world-builder's choice
Location: Workspace.Map.Arena.HeadlineScreen.HeadlineGui
Expected: A:962 + rev 3 name the children, not their positions
Actual: left block (CrowdLabel, CrowdBar) x .10..44, right block (TrackLabel, SongBar) x .56..90, boss portrait RivalPanel docked at the centre (x .5, y .04..64, 144x144 px), bars across the band y .36..65. A booth camera (CameraPoint (cx, 13, 10), Fov 45) sees about 84 of the wall's 192 studs, so the Crowd block shows from booths 1-5 and the Track block from booths 4-8; every booth sees some visualiser bars. RivalPanel's slide-in and any per-booth placement are StageFx's. Edit-mode captures did draw the SurfaceGui in this session
Impact: none known; the boss portrait is visible from the booths near the centre only unless StageFx re-docks it
Fix: architect - confirm or amend the positions; luau-scripter - StageFx may re-dock RivalPanel per local booth

#7 [LOW]: the WideShot leaves a lot of sky
Location: Workspace.Map.Arena.WideShot
Expected: lookAt((0, 30, 100), (0, 16, -40)), Camera.WideFov 60 (A:966): built as given
Actual: the whole arena is in frame at 16:9 and 844x390, but it sits in the middle band (wall y 0.39..0.53, deck front y 0.60) with the top third sky and the bottom third open floor
Impact: cosmetic; the lineup shot is small. The only stated criterion (top band visible) passes
Fix: architect - tighten only if wanted (lower the target or the camera, or raise the Fov rule); nothing changed

#8 [LOW]: default-name exemptions
Location: Map.Arena.SpawnLocation; 43 SurfaceAppearance children (Barricade.Segment1..25, SkyRig.Head1..16, Wings.WingL.Tower, Wings.WingR.Tower)
Expected: no instance named like its class
Actual: the spawn pad is named SpawnLocation because A:1035, the walkthrough (A:1260) and the task name it so; the SurfaceAppearance children keep the importer's name, as in every template
Impact: none; scripts that look the spawn up by name need exactly this name
Fix: none

#9 [LOW]: process note, test chunks without the assert
Location: execute_luau calls in this run
Expected: every writing chunk starts with the GameId / PlaceId assert
Actual: the ad hoc viewport experiments (the four GearLand test calls, chunk 13b) and the Studio camera Fov / CFrame set and restore calls did not carry it in the call itself. They touched only Workspace.P0_FxTest (destroyed) and the Studio camera, in the same open session (same studio_id; every real build chunk and the final verification carry the assert)
Impact: none
Fix: none

CHUNKS (T-Interactive/games/drop/world/, 18 files, all start with the assert except where ISSUES #9 says): p0-w1-1-lighting-streaming, 2-soundservice, 3-fx-templates (now with the GearLand fix folded in), 3b-fx-gearland-ring-fix, 4-arena-ground, 5-arena-structure, 6-arena-skyrig, 7-arena-headline-wideshot, 8-wings, 9-cleanup-default-scene, 10-verify-arena-wings (read-only), 11-material-variants (applied, then reverted by 12), 12-material-revert, 13-fx-visual-test, 13b-fx-ring-tests, 14-fx-visual-test-cleanup, 15-final-verify (read-only), 16-readonly-checks (read-only). Rebuild order: 1, 2, 3, 4, 5, 6, 7, 8, 9 (needs the Phase 4 templates). Re-verify any time with 10 and 15.

WAITING ON AIDEN:
- { "gate": "studio_ui", "ask": "Set Lighting.Technology to Future in Studio (Properties window, Lighting): the MCP refuses to read or write it from execute_luau (lacking capability RobloxScript). This is the open gate #12; revision 3 needs it for PBR specular and emissive, and the generated MaterialVariants wait on it.", "since": "2026-10-23" }
- { "gate": "studio_ui", "ask": "Save the place (Ctrl+S in the open 'music game' Studio session): Lighting, SoundService, Assets.Fx, Map.Arena, Map.Wings, ServerStorage.AuthoringRigs and the default-scene clean-up exist only in the open session. Nothing was saved or published by this run.", "since": "2026-10-23" }

READY FOR REVIEW
