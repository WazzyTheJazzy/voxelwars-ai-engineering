=== WORLD BUILT ===
Cycle: 14
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-014/world-builder.md
Task: TYPE B "M5 Open Sea", slice M5a Open Sea foundations, Build Order step 1: Pier2/Pier3, Berth5-8, LampPost5-8, BeachUnderPier2/3, six ShoreStep resizes, six ShoreStubs, HarborSafeZone, 16 course-buoy CanCollide writes

BUILD TYPE: addition
LIGHTING: skipped (the task says Lighting is not this cycle's; read back only, unchanged: ClockTime 14.5, Brightness 2.5, Ambient 110,122,135, OutdoorAmbient 154,175,194)

ZONES BUILT:
- Map/HarborCove (+77): 184 parts (was 107), 9 lights (was 5; +4 LampLight from LampPost5-8, BeamLight unchanged), openings: none (no walls; the four new gangways are the Gangplank parts cloned with the berths, all 6 wide at y 4.5), CameraPoint: yes (HarborCamera, unchanged)
  - Pier2 (Folder): PierSection01..06, clones of Pier.PierSection07..12 at dx +80, pivots (80,0,178+12(k-1)), decks x 68..92 z 172..244 top Y 4, 18 parts
  - Pier3 (Folder): the same six at dx -80, decks x -92..-68, 18 parts
  - Berth5..8 (Model each, 7 parts each, 28): Berth5 = Berth1 +80, Berth6 = Berth2 +80, Berth7 = Berth2 -80, Berth8 = Berth1 -80
    - ShipPivot (55,0,200) (105,0,200) (-55,0,200) (-105,0,200)
    - Bollard (70,5,192) (90,5,192) (-70,5,192) (-90,5,192)
    - Gangplank (68.5,4.5,200) (91.5,4.5,200) (-68.5,4.5,200) (-91.5,4.5,200)
    - BerthSign Board (69,7.5,208) (91,7.5,208) (-69,7.5,208) (-91,7.5,208)
    - The four rewrites were made and read back on each: Model name Berth<N>; Bollard BerthIndex = N; Gangplank BerthIndex = N; BerthSign.Board.BerthGui.BerthLabel.Text = "<N>"
    - Kept by the clone: BerthGui Face Right / Left / Left / Right for Berth5 / 6 / 7 / 8; Bollard tags Berth + Interactable, InteractKind "Board"; BoardPrompt "⚓ Board" with OwnerOnly true; Gangplank tag Gangplank and CollisionGroup Gangplanks; GangplankTrim CollisionGroup Gangplanks
  - LampPost5..8 (Model each, 3 parts each, 12): (69,4,238) (91,4,238) (-69,4,238) (-91,4,238), each with Lamp.LampLight (PointLight, Range 20, Brightness 1.5, #FFD27A)
  - HarborSafeZone (1 part): Part (520,200,560) at (0,52,120), so x -260..260, y -48..152, z -160..400. Transparency 1, CanCollide/CanQuery/CanTouch false, Anchored, SmoothPlastic, CastShadow false, tag SafeZone only, 0 attributes, not a BankZone
- Map/Shore (+8): 38 parts (was 30), 0 lights, openings: none, CameraPoint: yes (ShoreCamera, unchanged)
  - BeachUnderPier2 / BeachUnderPier3: clones of BeachUnderPier at (±80,-22.5,244), size (24,51,6), top 3 (2 parts)
  - ShoreStepWest1..3 / East1..3: Size X 100 -> 20, centre X ∓90 -> ∓130 (Size and CFrame writes only; Y and Z unchanged); now x ±(120..140)
  - ShoreStubWest1..3 / East1..3: clones of the same-numbered ShoreStep, then Size (4,51/50/49,4) at (∓40,-22.5/-23/-23.5,242/238/234), tops 3/2/1, x ±(38..42), sand #E8D39A, SmoothPlastic, Anchored, CanCollide true, CanQuery true, CastShadow true (the Shore setting), CanTouch false (6 parts)
- Map/BuoyCourse (16 property writes, 0 parts): the 8 `Float` unions and 8 `Lamp` Parts under Gate1..3 and FinishGate now CanCollide false (16 of 16 were true before). CanQuery stays true on all 16. Other BuoyCourse parts untouched.

TAGGED OBJECTS:
- Berth: 8 (BerthIndex 1-8, InteractKind "Board" on each; 4 new)
- Gangplank: 8 (BerthIndex 1-8; 4 new)
- Interactable: 21 (17 before; +4 Berth Bollards)
- SafeZone: 1 (HarborSafeZone; new)
- BankZone: 1 (unchanged)
- Buoy: 9 (unchanged)
- CameraPoint: 5 (unchanged; no new CameraPoint this cycle, OpenSeaCamera is M5e)

ASSETS INSERTED:
- None (no UnionAsync, no VoxelKit, no generated mesh or model, no inserted asset; every union is a clone, so there is no union fallback to report)

VERIFICATION:
- W1, run verbatim from the Build Order (execute_luau, Edit), output verbatim:
  `parts=306 | Berth=8 Gangplank=8 Interactable=21 SafeZone=1 BankZone=1 Buoy=9 CameraPoint=5 | berths=ok | courseBuoysColliding=0 | safe=true | steps West1=-130,20/-40,4 West2=-130,20/-40,4 West3=-130,20/-40,4 East1=130,20/40,4 East2=130,20/40,4 East3=130,20/40,4 | new=85 loose=0 | placed=ok | lanes=clear`
  It matches the expected line in the architecture character for character. The lane sweep reports all 8 lanes clear, so no lane is blocked and nothing was moved.
- Zone audit (the step-8 chunk, run on HarborCove, Shore and BuoyCourse):
  - Unanchored parts: 0, default-named instances: 0
  - Decorative or thin parts with CanCollide=true: 0 (thinSolid empty in all three zones)
  - Untagged slabs with CanCollide=false: 0 (phantomSlab empty)
  - Missing required attributes: 0 (Berth BerthIndex and InteractKind, Gangplank BerthIndex, Interactable InteractKind, CameraPoint set)
  - Sealed openings: 0 (the four new gangway centres sit in open air above the plank tops)
  - Interactive objects inside solid geometry: `buried` lists nine entries, all by design:
    - Berth1..4.Bollard inside BollardTrim (existing);
    - Berth5, Berth6, Berth7 and Berth8 .Bollard inside BollardTrim (new, by design as the layout says: RequiresLineOfSight false; neither part moved);
    - ChartBoard.Board inside Frame (existing, by design).
    - HarborSafeZone is not in the buried list.
  - HarborSafeZone is a functional volume beside BankZone: it is queried by `ShipMath.inBox` and never touched, hence CanQuery false, CanTouch false. BankZone (0,10,155, 280x40x190) lies wholly inside it, and the two tags stay separate (SafeZone 1, BankZone 1; HarborSafeZone carries no BankZone).
- Read-backs after each write: the 12 Pier sections (pivot, Deck size (24,1,12), Anchored, CanCollide, CanTouch false); the four berths (every field of the four rewrites, plus Face and prompt); the four lamp posts (pivot, LampLight); BeachUnderPier2/3, the six steps, the six stubs, HarborSafeZone; the 16 buoy parts (CanCollide true 0, CanQuery true 16).
- Every new part is Anchored, CanTouch false (`loose=0`; a separate scan of Pier2/3, Berth5-8 and LampPost5-8 found 0 with CanTouch true or unanchored). LampPost5-8 keep the CanCollide true that LampPost1-4 have (the clone rule keeps every property).
- Scripts: 38 in the place (unchanged, 0 under Workspace.Map); none touched. Sloop template, ServerStorage, Lighting and Berth1-4 / Pier were not written.
- Console errors or warnings after build: 0 from this cycle's chunks (every chunk returned its value with no error). The log also holds older lines I cannot timestamp and did not write: an AgentControl "(fallback movement)" line from a play session, and two Studio-assistant `AssistantCommand` errors (`StreamingMinRadius`/`StreamingTargetRadius is not a valid member of Workspace`, and `invalid argument #2 to 'insert'`); none names a Map instance.
- Screenshot: taken from HarborCamera (0,30,262) toward (0,4,180) and from a higher view (0,70,300) toward (0,0,200): Pier2 and Pier3 stand as full 72-stud piers to the east and west of the main pier, each with two bollards, two numbered sign boards and a lit lamp post; the lighting is daylit and legible, the materials match Pier1, and nothing floats or clips. The stubs show as pale slabs at the beach front beside the main pier's entrance.

TOTAL PART COUNT: 306 / 320
SPAWN: Map/HarborCove/HarborSpawn at (0, 4.5, 232), unchanged (Neutral true, Orientation Y 0; the only SpawnLocation in Workspace)

REMOVED: None (no SpawnLocation touched; nothing deleted)

ROLLBACK:
- Destroy in Workspace.Map.HarborCove: Pier2, Pier3, Berth5, Berth6, Berth7, Berth8, LampPost5, LampPost6, LampPost7, LampPost8, HarborSafeZone
- Destroy in Workspace.Map.Shore: BeachUnderPier2, BeachUnderPier3, ShoreStubWest1..3, ShoreStubEast1..3
- Restore the six Shore steps: ShoreStepWest1..3 to Size X 100 with centre X -90; ShoreStepEast1..3 to Size X 100 with centre X +90 (Y and Z unchanged)
- BuoyCourse: set CanCollide back to true on the 8 `Float` and 8 `Lamp` parts under Gate1..3 and FinishGate (all were true)
- No SpawnLocation was disabled, so nothing to re-enable
- Lighting was not written; the values it holds now are ClockTime 14.5, Brightness 2.5, Ambient 110,122,135, OutdoorAmbient 154,175,194

ISSUES:
- None
- Carried note from the layout, not a defect: beyond the arms (|x| > 260) HarborBounds lets a ship sit at z <= 160, within reach of Berth6 and Berth8, and HarborSafeZone does not cover it there. The layout calls this harmless in M5a (no player-ship damage) and hands M5c the re-proof.

WAITING ON AIDEN:
- { "gate": "studio_ui", "ask": "The cycle-14 world additions exist only in the open HOLD FAST Studio session; saving and publishing (Alt+P) are not possible through the MCP. Nothing new to decide, listed so the existing studio_ui entry stays open.", "since": "2026-09-30" }

READY FOR REVIEW
