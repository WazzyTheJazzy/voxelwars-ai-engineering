=== WORLD BUILT ===
Cycle: 15
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-015/world-builder.md
Task: TYPE B "M5 Open Sea", slice "M5b Harbors and friends", Build Order step 1: build the VoyageBoard template in ServerStorage.WorldTemplates (nothing added to Workspace)

BUILD TYPE: detail
LIGHTING: skipped (not this cycle's task; ClockTime, Brightness, Ambient and OutdoorAmbient untouched)

ZONES BUILT:
- ServerStorage.WorldTemplates.VoyageBoard (template, 2 parts): 2 parts (Board, Frame), 0 lights, openings: none, CameraPoint: none (a template is not a zone; HarborCove keeps its HarborCamera)
  - Folder `ServerStorage.WorldTemplates` is new (created this cycle); VoyageBoard is its only child.
  - Method: `Workspace.Map.HarborCove.ChartBoard:Clone()` renamed `VoyageBoard`, parented into the folder, then `PivotTo(CFrame.new(21, 4, 252))`. ModelStreamingMode Atomic carried over from the clone.
  - Removed from the clone: SurfaceGui `ChartGui` (with IsleLabel, ChestLabel), ProximityPrompt `ChartPrompt`, tag `ChartBoard`.
  - Kept: tag `Interactable`, attribute `InteractKind` now "Voyage". Added: tag `VoyageBoard`.
  - Added SurfaceGui `VoyageGui` (Face Front, SizingMode PixelsPerStud, PixelsPerStud 50, LightInfluence 0) holding TextLabel `VoyageLabel` (Text U+26F5, GothamBold, TextScaled, TextColor3 #23262A, BackgroundTransparency 1, Position (0.05, 0, 0.22, 0), Size (0.9, 0, 0.7, 0)).
  - Added ProximityPrompt `VoyagePrompt` (ActionText "U+26F5 Voyage", ObjectText "", KeyboardKeyCode E, HoldDuration 0, MaxActivationDistance 8, RequiresLineOfSight false, attribute AfterTreasure true, no OwnerOnly). Exclusivity and Style are the defaults, the same as ChartPrompt.
  - Board (4 x 2.5 x 0.5) centre (21, 7.75, 251.75), CanCollide false, CanQuery true, CanTouch false, Anchored. Frame (UnionOperation, 6 x 7 x 2) centre (21, 7.5, 252), CanCollide true, CanTouch false, Anchored. Footprint x 18..24, y 4..11.

TAGGED OBJECTS:
- VoyageBoard: 1 (template, Board; InteractKind Voyage on the same part; none inside Workspace)
- Interactable: 22 (21 in Workspace + the template's Board)
- CameraPoint: 5 (unchanged)
- Also read back, unchanged: Berth 8, Gangplank 8, SafeZone 1, BankZone 1, Buoy 9, ChartBoard 1 (the original only)

ASSETS INSERTED:
- None (no generated, inserted or VoxelKit assets; no UnionAsync; the union is the clone's existing Frame)

VERIFICATION:
- W2 (Edit, read-only, run exactly as written in Build Order step 1). Output verbatim:
  `parts=Board,Frame pivot=21,4,252 look=0,0,-1 atomic=true board=false,true,false frame=true tags=true,true kind=Voyage prompt=⛵ Voyage||E|0|8|false|true gui=Front,PixelsPerStud,50 label=⛵ leftover=0 ws=nil anchored=true,true ftouch=false`
  This equals the expected line character for character.
- Glyph bytes: VoyageLabel.Text is the single codepoint 9973 (U+26F5); VoyagePrompt.ActionText is 9973, 32, "Voyage".
- Workspace BaseParts: 306 under `Workspace.Map`, 306 in all (Terrain counts as a BasePart, so a raw `IsA("BasePart")` count over Workspace reads 307; excluding Terrain it is 306). Unchanged from D0.
- Original `Workspace.Map.HarborCove.ChartBoard` unchanged: Board tags ChartBoard + Interactable, InteractKind "Chart", ChartGui present, ChartPrompt present (ActionText "🗺 Take map", AfterTreasure true), pivot (10, 4, 222), 2 children, Atomic.
- No `VoyageBoard` in Workspace: W2's `ws=nil`, and the VoyageBoard tag has 0 instances inside Workspace.
- Prompt count reconciles with D0: 29 game-wide now (28 at D0 + the template's VoyagePrompt); Workspace holds 16 of them. No prompt was added to Workspace.
- Unanchored parts: 0, default-named instances: 0 (Board, Frame, VoyageGui, VoyageLabel, VoyagePrompt, VoyageBoard, WorldTemplates)
- Decorative or thin parts with CanCollide=true: 0 (Frame is the one solid, as on the ChartBoard; Board is false)
- Untagged slabs with CanCollide=false: 0 (the zone audit does not apply; nothing is in Workspace in Edit)
- Interactive objects inside solid geometry: Board sits inside Frame by design, like ChartBoard (the audit lists it under `buried` only when a lit session holds the clone); neither part moved
- Sealed openings: 0 (none)
- Tag counts match the tags table: yes (VoyageBoard 1 template, Interactable 22)
- Untouched: Lighting (ClockTime 14.5, Brightness 2.5, Ambient 110,122,135, OutdoorAmbient 154,175,194 read back, not written), every script, the rest of ServerStorage (ShipTemplates, ProjectileParts, ShipParts, LootModels unchanged), HarborSpawn (0, 4.5, 232, Enabled true, the only SpawnLocation)
- Console errors or warnings after build: 0 new (the log holds only lines from before this task: the PlayerData Memory-mode line, Assistant VirtualInput lines, and three old "Parent property ... is locked" lines naming AgentControl, GameStateBridge and AgentHelpers, which are not from this build)
- Screenshot: not taken. The template is in ServerStorage and is not rendered in Edit, so there is nothing for a camera to show. Geometry was checked by numbers (pivot, look vector, centres, footprint) instead.
- No play session started; none was running (get_studio_state read Edit). Nothing saved or published.

TOTAL PART COUNT: 306 / 320
SPAWN: HarborSpawn unchanged

REMOVED: None (the only things removed are ChartGui, ChartPrompt and the ChartBoard tag from the clone this cycle created; the original ChartBoard is untouched)

ROLLBACK:
- Destroy `ServerStorage.WorldTemplates` (created this cycle; it holds only VoyageBoard). No Workspace.Map folder was created and no spawn was changed, so there is nothing to re-enable.
- Lighting before this cycle (unchanged by it): ClockTime 14.5, Brightness 2.5, Ambient 110,122,135, OutdoorAmbient 154,175,194

ISSUES:
- None

WAITING ON AIDEN:
- None

READY FOR REVIEW
