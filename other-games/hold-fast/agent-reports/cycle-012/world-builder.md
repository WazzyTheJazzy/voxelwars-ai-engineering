=== WORLD BUILT ===
Cycle: 12
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-012/world-builder.md
Task: Build Order Charts step 1: HarborCove.ChartBoard, TreasureIsle.DigSpots (4 mounds), berth BoardPrompt ActionText (bug #37); Edit only, captures skipped.

BUILD TYPE: addition
LIGHTING: skipped (not part of this task; Lighting untouched)

ZONES BUILT:
- Map/HarborCove: 107 parts (105 before, +2: ChartBoard.Board, ChartBoard.Frame), 5 lights (unchanged), openings: none, CameraPoint: yes (HarborCamera, existing)
  - ChartBoard (Model, ModelStreamingMode Atomic, WorldPivot (10, 4, 222) turned 90 degrees about Y) holding Board (Part, 4 x 2.5 x 0.5 at (9.75, 7.75, 222), LookVector (-1, 0, 0)) and Frame (UnionOperation, 6 x 7 x 2 at (10, 7.5, 222), CollisionFidelity Box). Built once in union mode, 1 attempt, no fallback.
  - Board: SmoothPlastic, Anchored, CanCollide false, CanQuery true, CanTouch false; tags ChartBoard and Interactable; InteractKind = "Chart".
  - Frame: Anchored, CanCollide true, CanQuery true (engine default, unspecified), CanTouch false, UsePartColor false, CollisionGroup Default.
  - Board.ChartGui (SurfaceGui: Face Front, SizingMode PixelsPerStud, PixelsPerStud 50, LightInfluence 0) with IsleLabel (Pos 0.05,0.22, Size 0.9,0.36) and ChestLabel (Pos 0.05,0.60, Size 0.9,0.34): BackgroundTransparency 1, GothamBold, TextScaled, TextColor3 #23262A, Text "".
  - Board.ChartPrompt: ActionText "🗺 Take map" (U+1F5FA, no variation selector, PROVISIONAL), ObjectText "Today's chart", KeyboardKeyCode E, HoldDuration 0, MaxActivationDistance 8, RequiresLineOfSight false, attribute AfterTreasure = true, no OwnerOnly.
  - Berth1..4.Bollard.BoardPrompt.ActionText = "⚓ Board" (U+2693, 9 bytes; bug #37). 4 property writes; nothing else on those prompts changed (HoldDuration 0, MaxActivationDistance 10, OwnerOnly true still read back).
- Map/TreasureIsle: 54 parts (50 before, +4), 0 lights, openings: none, CameraPoint: yes (IsleCamera, existing)
  - DigSpots (Folder) holding DigSpot1..4: 4 identical UnionOperations, 4 x 1.5 x 4, SmoothPlastic, Anchored, CanCollide/CanQuery/CanTouch false, UsePartColor false, CollisionGroup Default, CollisionFidelity Box. DigSpot1 built once in union mode at pivot (-389, 6, -717) (1 attempt, no fallback), flattened out of VoxelBuilder's root Model (Model destroyed), then cloned 3 times and placed by centre (base + (0, 0.75, 0)); no PivotTo.
  - Centres: DigSpot1 (-389, 6.75, -717), DigSpot2 (-371, 6.75, -717), DigSpot3 (-399, 6.75, -723), DigSpot4 (-361, 6.75, -723).
  - Tag DigSpot; DigSpotId "Dig1".."Dig4".
  - Each DigPrompt: ActionText "⛏ Dig" (U+26CF, no variation selector, PROVISIONAL), ObjectText "", KeyboardKeyCode E, HoldDuration 1.5, MaxActivationDistance 6, RequiresLineOfSight false, attribute ForChartSpot = its own DigSpotId, no OwnerOnly.

TAGGED OBJECTS:
- Interactable: 17 raw (ServerStorage Sloop 9 + Workspace 8; 16 before, +1 ChartBoard.Board; InteractKind "Chart" on the new one). M4TemplateBackup is gone, so raw equals the architecture's 17.
- ChartBoard: 1 (HarborCove.ChartBoard.Board)
- DigSpot: 4 (DigSpotId Dig1-Dig4)
- ChestSpawn: 8, BankZone: 1, Landing: 1 (unchanged)
- CameraPoint: 5 (unchanged; no new CameraPoint this cycle)
- Berth 4, Gangplank 4, Buoy 9, CourseGate 4, Checkpoint 3, Goal 1 (unchanged)

ASSETS INSERTED:
- None from the Creator Store, and no generated assets.
- Voxel models built from ServerStorage.VoxelKit through VoxelBuilder (union mode): ChartBoard (asset #15) -> Map/HarborCove/ChartBoard, 2 parts; DigSpot (asset #31) -> Map/TreasureIsle/DigSpots/DigSpot1..4, 4 parts. Union fallbacks: 0. Scripts stripped: 0 (no inserted models; 0 LuaSourceContainers under Workspace.Map). Media ids: none.
- ServerStorage.VoxelKit left in place (VoxelBuilder + StringValues ChartBoard, DigSpot; 3 children) for the Game Master's step 4.9.

VERIFICATION:
- Unanchored parts: 0, default-named instances: 0 (zone audit, HarborCove and TreasureIsle)
- Decorative or thin parts with CanCollide=true: 0 (thinSolid empty in both zones; Frame's thinnest axis is 2)
- Untagged slabs with CanCollide=false: 0
- Interactive objects inside solid geometry: 0 unexpected. `buried` lists only the declared entries: Berth1..4.Bollard inside BollardTrim, ChartBoard.Board inside Frame, and TreasureIsle.IsleLanding.Bollard inside BollardTrim. The mounds are not listed (centres at Y 6.75 above the Tier3 top at 6).
- Sealed openings: 0 (no openings in this task)
- CanTouch true on any Map part other than HarborSpawn: 0 (canTouchTrue 0 in both zones), so every new part has CanTouch false
- missingAttr: empty in both zones (REQUIRED extended with DigSpot = {DigSpotId}, ChartBoard = {}; also checked Berth, Gangplank, Interactable InteractKind, Landing, CameraPoint)
- Chunk c12w (verbatim): `isle=54 total=221 digspots=4 berths=4 | 0 problems`
- Chunk m4w (verbatim): `isle=54 total=221 spawns=8 | 0 problems`
- Read back after the build: every prop, tag, attribute and prompt value listed above; ChartPrompt reads "🗺 Take map", DigPrompts read "⛏ Dig", berth BoardPrompts read "⚓ Board".
- Tag counts match the tags table: yes (ChartBoard 1, DigSpot 4, Interactable 17 raw, ChestSpawn 8, BankZone 1, Landing 1, CameraPoint 5)
- Start state matched the architecture before building: 215 parts, no ChartBoard/DigSpots, Interactable 16, berth ActionTexts "Board", VoxelKit with VoxelBuilder + ChartBoard + DigSpot.
- Console errors or warnings after build: none from this cycle's chunks. The console still shows older "StreamingTargetRadius / StreamingMinRadius / SignalBehavior is not a valid member of Workspace" errors from a prior AssistantCommand (pre-existing, not from these chunks).
- Screenshot: captures deferred: renderer asleep (step 1f skipped on the Game Master's instruction; no screen_capture or computer-use call made, so no human or model eye has seen the ChartBoard or mounds yet)

TOTAL PART COUNT: 221 / 250
SPAWN: Map/HarborCove/HarborSpawn at (0, 4.5, 232), unchanged (Neutral, Enabled; the template Workspace.SpawnLocation is absent, as before this cycle)

REMOVED: None

ROLLBACK:
- Destroy Workspace.Map.HarborCove.ChartBoard and Workspace.Map.TreasureIsle.DigSpots (both created this cycle); restore Berth1..4.Bollard.BoardPrompt.ActionText to "Board".
- Lighting: not touched. Current values, for reference only: ClockTime 14.5, Brightness 2.5, Ambient 110,122,135, OutdoorAmbient 154,175,194.

ISSUES:
- None
#1 [LOW]: Glyph choices are provisional (renderer asleep, no capture)
Location: Workspace.Map.HarborCove.ChartBoard.Board.ChartPrompt.ActionText; Workspace.Map.TreasureIsle.DigSpots.DigSpot1..4.DigPrompt.ActionText
Expected: glyphs confirmed by the step-0a capture. Actual: set to U+1F5FA and U+26CF with no variation selector on the Game Master's instruction, unconfirmed on screen. The ⚓ (U+2693) in the berth prompts is the architecture's own literal and was not captured either.
Impact: if a glyph draws as an empty box, the prompt shows a box beside "Take map" or "Dig". Text-only.
Fix: world-builder (or Game Master) — after the Studio restart and the glyph capture, swap the ActionText string only (plain "Take map" / "Dig" if a glyph fails). The scripter's ChartController MAP_GLYPH and Messages ChartReady must use the same choice.

WAITING ON AIDEN:
- None (the Studio restart for the renderer is already waiting as #28 in state.json)

READY FOR REVIEW
