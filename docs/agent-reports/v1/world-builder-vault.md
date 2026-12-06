=== WORLD BUILT ===
Cycle: VoxelWars one-shot, round voxel3d, slice 1
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/world-builder-vault.md
Task: Build ReplicatedStorage.Assets.Vault (the chest-opening cutscene room) from CONTRACT-voxel3d.md section 2, chunk world/40_vault.luau, idempotent. Deliberate exception to the Workspace.Map rule.

BUILD TYPE: detail (one specified model; lives in ReplicatedStorage.Assets, not Workspace.Map)
LIGHTING: skipped (the task forbids touching Lighting; confirmed unchanged: ClockTime 14.5, Brightness 3.00, Ambient and OutdoorAmbient 70,70,70)

ZONES BUILT:
- ReplicatedStorage/Assets/Vault: 258 parts (limit 300), 11 lights (6 Glow PointLights off, 4 RoomLight Lights off, 1 Key SpotLight on) plus 6 Flame emitters off, openings: none (fully enclosed, 3-stud shell all round), CameraPoint: n/a (five Cam_* parts instead)

Model space: Origin (PrimaryPart, 1 x 1 x 1, invisible) is the FLOOR-TOP centre (0, 0, 0): the floor surface is y = 0, so PivotTo(StagePosition) puts the floor at StagePosition.Y. Interior X -22.5..22.5 (45), Y 0..27, Z -16.5..16.5 (33). Looking +Z (every camera), screen-right is -X, so +X is screen-left.

Contract children, all direct children of the Vault (all Parts, invisible, 1 x 1 x 1 unless stated):
- Origin (0, 0, 0)
- Anchor_Chest (0, 0.6, 3), identity rotation, so the chest front faces -Z. Pedestal top is 0.6.
- Anchor_Character (6.5, 0, -0.8), feet position, facing (-1, 0, -1): 45 degrees between the camera and the chest. A 3 x 6 x 0.75 rig turned 45 degrees spans x 5.17..7.83, z -2.13..0.53, so its nearest corner is 2.4 studs from the chest's front-left corner and 0.17 clear of the lower step.
- Anchor_ItemRest (0, 8.6, 1.8): a 3.4-stud item spans y 6.9..10.3, 1.7 above the chest top, in front of the open lid.
- Cam_Wide, Cam_Medium, Cam_Close, Cam_Crane, Cam_End (table below), each with attribute FieldOfView = 70.
- Torch_1 .. Torch_6: the 0.9 Neon flame block (always glowing orange), each holding Flame (ParticleEmitter, Enabled false) and Glow (PointLight, warm 255,170,90, Range 26, Brightness 1.6, Enabled false). Stick and bracket are in Props (Torch_n_Stick, Torch_n_Bracket). Flame blocks: Torch_1/2 at (+-6.9, 8.85, 13.5) on the inner faces of the back pillars (between their gold bands), Torch_3/4 at (+-21.7, 10.65, 15.2) near the back corners, Torch_5/6 at (+-21.7, 10.65, 2.4) beside the pedestal; the last four are on the side walls.
- RoomLight_1 .. RoomLight_4 at (+-13, 14, -3) and (+-13, 14, 11), each with PointLight Light (Enabled false, Range 40, Brightness 2, neutral warm 255,236,205).
- ChestKey at (0, 22, -6) aimed at (0, 2, 3); SpotLight Key (Face Front, Angle 75, Range 48, Brightness 3, 255,232,200, Shadows false, Enabled true).
- FloorKick (Folder): FloorPlate_01 .. FloorPlate_12, 2.8 x 0.8 x 2.8, rest top at y 0.15, 0.65 of each sunk into the floor slab so a hop shows no gap underneath. Rings the pedestal; the two plates at the character's corner are left out.

Other folders: Shell (Floor, Ceiling, 4 walls, Plinth_*, GoldFrieze_*, Cornice_*, Course_* stone-brick courses, 4 CeilingBeam_*), Pillars (4 pillars: cream marble shaft, stone base and cap, 4 gold bands each; Pillar_BackPosX/NegX at (+-9.2, 13.5), Pillar_MidPosX/NegX at (+-15, 2)), VaultDoor (dark iron slab 12 x 15 in a gold frame on the back wall, iron wheel, 8 gold bolts), Shelves (Shelf_BackPosX/NegX and Shelf_SidePosX/NegX, 3 bays each with gold piles, loose bars and 1.9-stud banded crates), Props (Pedestal_LowerStep 10 x 8 x 0.3, Pedestal_UpperStep 8 x 6 top at y 0.6, 4 gold rim strips, FloorGold_* piles, FloorCrate_* stacks, torch sticks and brackets).

Materials (hub MaterialVariants, hub gold tints): VW_Quartz 98 parts (gold #FFC83D / #B8923A, cream marble), VW_Stone 38 (walls, courses, floor, plates), VW_Planks 42, VW_Obsidian 36 (door, crate bands, torch brackets), VW_Cobble 18 (plinth, cornice, ceiling, pedestal), VW_Log 6 (torch sticks), Neon 6 (flame blocks), SmoothPlastic 14 (the 14 invisible markers). Walls and floor are deliberately neutral grey-beige: coloured light reads truest on grey and the torches carry the warmth. No rarity colour exists anywhere in the model.

CAMERAS (all CFrame.lookAt(pos, at), vertical FOV 70, 16:9; chosen by a numeric search over NDC bounds, not by eye; NDC is -1..1, x negative = screen-left). Add Stage Y (5000) for world values when the Vault sits at StagePosition (0, 5000, 0).
- Cam_Wide pos (0, 7.5, -15.4) at (0, 9.0, 3): pitch +4.7. Shows the whole back wall (vault door, both back pillars with torches, both back shelf units), both mid pillars framing the sides, the pedestal with the chest in the lower third and the character at its left. Space above the pedestal: a point 21 studs above the chest sits at NDC y 0.88, so the drop is inside the frame. Chest x -0.15..0.15, y -0.74..-0.28; character x -0.48..-0.27, y -0.97..-0.25 (feet just inside); item at rest y -0.17..0.14.
- Cam_Medium pos (2.4, 4.6, -8.8) at (3.2, 3.0, 3): pitch -7.7, yaw 3.9 degrees toward +X. Chest and the whole character together: chest x 0.01..0.53, y -0.39..0.29; character x -0.54..-0.18, y -0.69..0.49. Pair centred, 54% of the width, headroom above the lid for the heave.
- Cam_Close pos (0, 3.0, -5.4) at (2.5, 4.5, 3): pitch +9.7, yaw 16.6 degrees toward +X (the character). Low and tight on the lid: lid x -0.12..0.72 (42% of the width), y -0.22..0.33; the character's upper body at the left edge, x -1.05..-0.39, y up to 0.52 (head in frame, legs below). Item at the mouth is x 0.03..0.5.
- Cam_Crane pos (2.6, 1.0, -9.5) at (3.0, 5.6, 3): pitch +20.2. Low, looking up past the chest. Lid x 0..0.46, y -0.29..0.05; whole character x -0.55..-0.17, y -0.75..0.34; item mid-rise (0, 5.6, 3) x 0.07..0.34, y -0.22..0.26; item at rest y 0.11..0.65; item at the raised hands (5.2, 7.4, -0.6) x -0.38..-0.04, y 0.09..0.76. Everything inside +-0.85 with margin.
- Cam_End pos (3.0, 3.0, -14.2) at (3.0, 4.5, 3): pitch +5.0. Character on the left (x -0.32..-0.12), open chest (x 0..0.32), item at rest above it (x 0.06..0.26, y 0.19..0.58). All content sits in y -0.49..0.58, so the top 21% (text) and the bottom 25% (two buttons) are free. The cluster is only about 32% of the width (the 11-stud-tall stack fixes the distance); nothing needs the side space.

TAGGED OBJECTS:
- None (the contract defines no tags). Attributes: FieldOfView (number, 70) on each of the five Cam_* parts.

ASSETS INSERTED:
- None. No inserted, generated or priced asset. The Flame emitters point at the engine's own sprite rbxasset://textures/particles/fire_main.dds (local engine content, not an uploaded asset, nothing for content/assets.json).

VERIFICATION:
- Unanchored parts: 0, default-named instances: 0, scripts inside: 0, MeshParts or SpecialMeshes: 0, non-Block parts: 0 (258 plain Parts)
- CanCollide, CanQuery, CanTouch true: 0 of 258 (all three false everywhere; the Vault is a visual set)
- CastShadow true on exactly Wall_PosZ, Wall_NegZ, Wall_PosX, Wall_NegX and Ceiling (5 parts). The contract says walls only; the Ceiling is the same shell and without it the sun shines in through the roof, so I kept it (ISSUES #2).
- Contract names present: Origin, Anchor_Chest, Anchor_Character, Anchor_ItemRest, Cam_x5, Torch_1..6 (Flame and Glow off), RoomLight_1..4 (Light off, Range 40), ChestKey (Key on), FloorKick (12 plates), PrimaryPart = Origin.
- Same-facing coplanar overlaps (z-fight) between visible parts: 0 that can be seen. 11 candidates remain, all hidden or same-material: the door wheel's spokes and ring share one colour and material, and the stone-course strips share a top plane with the door slab and frame at y 15 where the frame bar covers it.
- Free-volume clearance (axis-aligned test): the chest footprint x -3..3, z 1..5 is clear; the character's box is clear; the item at rest and at the raised hands are clear. A loose sweep of the lid's arc (z 0 to 8.5, y up to 11) touches only the two thin gold rim strips (0.15 high, at the pedestal edge, outside the footprint).
- All five cameras are outside every solid and have an unobstructed line to the chest centre, the lid, the character and the item at rest (segment-versus-box test against all visible parts).
- Framing: 16:9, vertical FOV 70, checked by projecting the chest, lid, character (3 x 6 x 0.75 at the anchor) and a 3.4-stud item at the mouth, at rest and at the raised hands (numbers in the camera list).
- Temporary clone: parented under Workspace.ZZ_VaultTest at (0, 5000, 0) with a 6 x 4.6 x 4 proxy chest at Anchor_Chest and a 6-stud blocky proxy at Anchor_Character; all of it destroyed. Workspace is back to Map, Terrain and Camera, Map still 2011 parts, no part above y 4000 left in Workspace, Lighting unchanged.
- Console errors or warnings caused by this work: none seen (the console is full of other agents' mirror-dump lines; the only error lines were two "is not a valid member of Workspace" from the Assistant's own commands).
- Screenshot: PARTLY. Two screen_capture images of the Wide camera came back real and lit (first build, before the neutral-grey retint, the door redesign and the camera retune): with the torch Glows on the room read warm and rich, gold-banded pillars, shelf stacks, door, proxy chest and character all legible; with only ChestKey and the global ambient the room was dark and bluish but legible. Then a capture timed out, and from then on every capture returned a white 3D viewport under the HUD. A Win32 query showed the Studio window minimized (IsIconic true; it stayed so for the rest of the run, RenderStepped still ticking). Per the task I did not request computer use or touch the window. The final cameras, retinted walls and the redesigned door were therefore NOT seen by an eye; they were verified by the numeric checks above. First two issues below say what to look at.

TOTAL PART COUNT: 258 / 300 (the Vault only; Workspace.Map is untouched at 2011)
SPAWN: n/a (the Vault has no SpawnLocation; the cutscene places the rig at Anchor_Character)

REMOVED: None

ROLLBACK:
- Destroy ReplicatedStorage.Assets.Vault (nothing else was created or changed in the place); delete T-Interactive/games/voxelwars/world/40_vault.luau. Re-running the chunk rebuilds the Vault from scratch.
- Lighting untouched. The editor camera had been left at the vault by the captures; I put it back over the hub at (0, 225, -60) looking at (0, 203, 0), CameraType Fixed (its original position was not recorded).

ISSUES:
#1 [MEDIUM]: Final cameras and the redesigned room were never looked at
Location: ReplicatedStorage.Assets.Vault (Cam_Wide, Cam_Medium, Cam_Close, Cam_Crane, Cam_End, VaultDoor, Shell)
Expected: a screen_capture per camera of a clone at (0, 5000, 0) with proxy chest and character
Actual: Studio's window was minimized from mid-run, so captures were white; only an early Wide image was seen
Impact: framing is proven by numbers, but colour balance, how the neutral stone reads, whether the door looks like a vault door and not a giant chest, and whether the torch flames show are unconfirmed by eye
Fix: game-master / experience-designer — with Studio restored on screen: clone Assets.Vault to Workspace, PivotTo (0, 5000, 0), enable the 6 Torch Glow and Flame objects, add a 6 x 4.6 x 4 proxy at Anchor_Chest and a 6-stud proxy at Anchor_Character, and capture each camera: camera_position = Cam position + (0, 5000, 0), look_at_position = pos + LookVector * 10. Then delete the clone.

#2 [LOW]: Ceiling casts shadows (contract says walls only)
Location: ReplicatedStorage.Assets.Vault.Shell.Ceiling
Expected: CastShadow true on walls only
Actual: true on the four walls and the ceiling
Impact: none for the player; it keeps the sun out of the room. Without it the interior would be sunlit through the roof and lose the dark-room read.
Fix: architect — accept, or confirm the contract wording.

#3 [LOW]: The room is lit only by the global Lighting plus what the script switches on
Location: ReplicatedStorage.Assets.Vault (lights)
Expected: the room and character visible in neutral light before the lid opens
Actual: with only ChestKey on (and the global Ambient 70 grey plus sky), the early capture was dark and bluish; the warm, readable look needs the six torch Glow lights (and ideally Flame) enabled at the Wipe, as the storyboard says
Impact: if the torches are not switched on the room is dim but visible; the Neon flame blocks stay lit regardless
Fix: luau-scripter — enable Torch_n.Glow and Torch_n.Flame one by one at Wipe; leave RoomLight_n off until Stage. Nothing in the Vault stores a rarity colour.

#4 [LOW]: Camera framing assumes vertical FieldOfView 70
Location: Cam_* parts
Expected: framing holds at the FOV the script uses
Actual: each Cam part carries FieldOfView = 70 as an attribute; the contract does not say where the script gets its FOV (Theme.Cutscene.CamMoves may set its own)
Impact: a different FOV shifts the framing (wider shows more room, narrower crops the character)
Fix: luau-scripter — use FieldOfView from the Cam part, or tell me the FOV and I retune.

#5 [LOW]: The character anchor was placed for the 3 x 6 x 0.75 Minecraft rig, not the real one
Location: ReplicatedStorage.Assets.Vault.Anchor_Character
Expected: rig footprint matches CharacterRig (torso 1.5 x 2.25 x 0.75, arms 0.75, PxStuds 0.1875)
Actual: I sized to that spec from ReplicatedStorage.Shared.Config (Character.Rig, 6.0 studs tall, 3.0 wide); the live rig was not in Edit mode to measure
Impact: low; a +-0.2 stud difference changes only the gap to the lower step
Fix: world-builder — re-check with a real clone in play mode if needed.

WAITING ON AIDEN:
- None

READY FOR REVIEW
