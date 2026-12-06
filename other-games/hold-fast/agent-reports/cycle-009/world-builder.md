=== WORLD BUILT ===
Cycle: 9
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-009/world-builder.md
Task: M2 Fight Build Order step 1 (a-f): collision groups, Workspace.Map.SparringWaters, and the Sloop template patch (Rails/BailHatch lift, 4 cannons in union mode, HoleSlots/BubblesAttachment, ProjectileParts).

BUILD TYPE: addition
LIGHTING: skipped (not this cycle's task; base Lighting from M1 stands unchanged — ClockTime 14.5, Brightness 2.50, both in the daylight-safe band)

ZONES BUILT:
- Map/SparringWaters (new): 3 parts, 0 lights, openings: none (open water, no blocking geometry), CameraPoint: yes
  - SparringBuoy (Model, Float UnionOperation + Lamp Part): pivot (-360, 0, -360) exact (0.000 studs off), ModelStreamingMode Atomic, tag Buoy, attribute Sparring=true, no GateIndex. Float color measured #E8483B (default Buoy.json variant, matches the zone block's "Buoy float #E8483B"), Lamp color #FFD27A. Both children CanCollide/CanQuery/CanTouch = false.
  - SparringCamera (Part 1x1x1 at (-360, 80, -200)): Transparency 1, CanCollide/CanQuery/CanTouch false, Anchored, SmoothPlastic, tag CameraPoint, attributes ZoneName="SparringWaters", FieldOfView=70, LookAt=(-360,0,-360).
- ServerStorage/ShipTemplates/Sloop (patched, not a new Workspace zone): 175 parts (was 158). Built in Workspace.TemplateBuild during the patch, verified, then moved back to ServerStorage.ShipTemplates; TemplateBuild destroyed. See TEMPLATE PATCH below.
- Existing zones unchanged: Map/HarborCove (99 parts), Map/BuoyCourse (27 parts), Map/Shore (30 parts).

TEMPLATE PATCH (ServerStorage.ShipTemplates.Sloop, chunk c, one execute_luau call):
- Rails: already 44 parts with BailHatch present in the cycle-9 template (the re-authored Sloop.json), so the "lift" branch was skipped per chunk c's own guard — matches the architecture's note that a from-scratch M1-step-4 rebuild already carries both.
- BailHatch: CanCollide/CanQuery=true, CanTouch=false; tagged Interactable, InteractKind="Bail"; BailPrompt (OwnerOnly=true, WhenLeaking=true, E, HoldDuration 0, MaxActivationDistance 10).
- 4 cannons (CannonPort1/2, CannonStarboard1/2): one Cannon.json union built and verified (Carriage + Barrel both real UnionOperations on the first try, no retry needed), then cloned 3x. Each has AimMotor (Motor6D, Carriage->Barrel), Muzzle (Attachment on Barrel), CannonSeat (Seat, CanCollide/CanQuery/CanTouch false, Massless, tagged Interactable, InteractKind="Cannon"), CannonPrompt (OwnerOnly/AfterTutorial/InSparringOnly all true, E, MaxActivationDistance 8).
- HullRoot: HoleSlot1-6 attachments over the blue stripe, BubblesAttachment at (0,5.5,0). No ParticleEmitter added (confirmed by the parent check).
- Every BasePart (except HullRoot and the 4 Motor6D Part1 Barrels): CollisionGroup "Ships", CanTouch false, Anchored true, RootWeld to HullRoot where missing.
- ServerStorage.ProjectileParts: Cannonball and HolePatch built from their JSON, Anchored/Massless, CanCollide/CanQuery/CanTouch false, SmoothPlastic. RepairPrompt (OwnerOnly=true, E, MaxActivationDistance 12) on HolePatch.

TAGGED OBJECTS:
- Interactable: 12 excluding ServerStorage.M2TemplateBackup (raw count 15 while the backup exists) — matches the M2 target exactly (7 from M1 + 4 CannonSeats + BailHatch)
- Buoy: 9 (8 course buoys + SparringBuoy)
- CameraPoint: 4 (ShoreCamera, HarborCamera, CourseCamera, SparringCamera)
- Berth: 4, Gangplank: 4, CourseGate: 4, Checkpoint: 3, Goal: 1 (all unchanged from M1)

COLLISION GROUPS (chunk a, verbatim):
- Registered: Cannonballs=true, SinkingShips=true, AiShips=true (plus pre-existing Ships, Characters, LocalCharacter, Gangplanks, Default all still registered)
- CollisionGroupsAreCollidable = false for all 15 pairs set: (Cannonballs,Characters) (Cannonballs,LocalCharacter) (Cannonballs,SinkingShips) (Cannonballs,Gangplanks) (SinkingShips,Characters) (SinkingShips,LocalCharacter) (SinkingShips,Ships) (SinkingShips,SinkingShips) (SinkingShips,Gangplanks) (AiShips,Ships) (AiShips,AiShips) (AiShips,Characters) (AiShips,LocalCharacter) (AiShips,Gangplanks) (AiShips,SinkingShips) — all verified false, none skipped.

CHUNK D OUTPUT (verbatim, run while the Sloop was still in Workspace.TemplateBuild):
`parts=175 rootWelds=170 motors=4 badWeld=0 noPrimary=0 badShape=0 rails=44 interactable=8 wheel=false qd ok | 0 problems`
Exact match to the architecture's expected string. 0 problems listed.

STEP-7 PARENT CHECK: `0 misparented` (roots: Workspace.Map, ServerStorage.ShipTemplates, Workspace.TemplateBuild). No ParticleEmitter found.

SERVERSTORAGE COUNT CHECK (verbatim, after the move to ShipTemplates and TemplateBuild destroyed):
`Sloop parts=175 unions=15 joints=174 | ShipParts missing | LootModels missing | ProjectileParts parts=2 unions=0 joints=0`
Exact match to the architecture's M2 expectation.

Step f (fallback/recovery) was never invoked: chunk c ran clean on the first attempt, the cannon union succeeded on its first try (no retries), and every check matched its expected value exactly.

ASSETS INSERTED:
- voxel (VoxelBuilder, union mode): Buoy.json (default variant) -> Map/SparringWaters/SparringBuoy, 2 parts (1 union + 1 part)
- voxel (VoxelBuilder, union mode, cloned x4): Cannon.json -> ServerStorage/ShipTemplates/Sloop/{CannonPort1,CannonPort2,CannonStarboard1,CannonStarboard2}, 2 unions each (Carriage, Barrel) = 8 parts, plus 4 functional parts (CannonSeat) per cannon added manually = 12 parts total from this step
- voxel (VoxelBuilder, parts mode): Sloop.json Rails+BailHatch subset -> not rebuilt (already present in the cycle-9 template; lift skipped)
- voxel (VoxelBuilder, parts mode): Cannonball.json, HolePatch.json -> ServerStorage/ProjectileParts, 1 part each (2 total)
- None from the marketplace (no search_asset / insert_asset calls this cycle)

VERIFICATION:
- Unanchored parts: 0, default-named instances: 0 (spot-checked; no instance named after its ClassName was created this cycle)
- Decorative or thin parts with CanCollide=true: 0 (CannonSeat and all cannon-carried decor are CanCollide false by design; carriages are CanCollide true, matching the M2 verify's collision-flag check which returned 0 problems)
- Untagged slabs with CanCollide=false: 0 (nothing new is a floor/wall/platform)
- Interactive objects inside solid geometry: 0 (CannonSeat, BailHatch, CannonPrompt/BailPrompt positions all confirmed by chunk d against exact expected coordinates)
- Sealed openings: 0 (SparringWaters is open water with no blocking geometry; the M2 verify's gun-port check on Rails returned 0 "blocks a gun port" problems)
- Tag counts match the tags table: yes (Interactable 12/15, Buoy 9, CameraPoint 4, Berth/Gangplank/CourseGate/Checkpoint/Goal unchanged)
- Console errors or warnings after build: 0 (get_console_output showed only a pre-existing, unrelated "Technology... lacking capability" line from the MCP's own AssistantCommand script, and a live-editing join notice — neither from this cycle's work; no VoxelBuilder union-fallback warnings, no assertion failures)
- Screenshot: taken, SparringBuoy renders correctly in open water under daylight lighting, red float visible with lamp on top, BuoyCourse FinishGate flag visible in the distance to the northeast. (A screenshot of a cannon on the template was not taken: the Sloop was already moved into ServerStorage per step e before the optional-capture step, and ServerStorage is not rendered in the 3D viewport; captures were marked optional in the task.)

TOTAL PART COUNT: 159 / 250 (HarborCove 99 + BuoyCourse 27 + Shore 30 + SparringWaters 3, Workspace excluding Terrain; a raw `IsA("BasePart")` scan reads 160 because `Workspace.Terrain` itself satisfies `IsA("BasePart")` in this engine — the same pattern the architecture documents for M1's 156/157)
Template (ServerStorage.ShipTemplates.Sloop, reported separately, not in the Workspace budget): 175 parts

SPAWN: Map/HarborCove/HarborSpawn at (0, 4.5, 232) — unchanged this cycle, still the only SpawnLocation in Workspace

REMOVED: None

ROLLBACK:
- Destroy Workspace.Map.SparringWaters (created this cycle).
- Restore ServerStorage.ShipTemplates.Sloop from ServerStorage.M2TemplateBackup.Sloop (clone it back, destroy the patched one, destroy the backup folder) to undo the template patch; also destroy ServerStorage.ProjectileParts (created this cycle).
- Re-registering collision groups Cannonballs/SinkingShips/AiShips is harmless to leave; no group was removed from another system.
- Lighting was not touched this cycle (skipped): before = ClockTime 14.5, Brightness 2.50, unchanged.

ISSUES:
- None

WAITING ON AIDEN:
- None

READY FOR REVIEW
