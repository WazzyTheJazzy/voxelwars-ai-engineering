=== WORLD BUILT ===
Cycle: giant-pumpkin v2 drop 4.1 "The fair comes alive", build step 1 (world-builder)
Studio: 754e0097-1180-41ce-9fb8-d2eb8a5377c0 (place "Giant Pumpkin Weigh-Off", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/141-world-builder-drop4-1-build.md (absolute: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\reports\v2\141-world-builder-drop4-1-build.md)
Task: Drop 4.1 world step 1: the four people templates (with S4's costume hats and the LanternFaces copies), every FolkMark with every B2 leg proved, buglist #64's torsos, the d4-90 refusal, the one-switch install world/d41-90-install.luau with its round trip, and the weigh-in and loading-card captures.
Other files written, all new and uncommitted: 59 chunk files world/d41-*.luau (every chunk this run sent to Studio, saved as run or with the difference said in its header; the ones that matter are named below), 12 JPEGs in reports/v2/141-world-captures/, and one edit to world/d4-90-install.luau (the refusal).

BUILD TYPE: addition (no Map part added: the world gains 79 Attachments, one ReplicatedStorage folder of rigs, one of faces, and ten property rows)
LIGHTING: skipped (not this cycle's task; untouched and verified: ClockTime 16.5, Brightness 2.2, six children, the baseline's values)

AT A GLANCE (what the Game Master and the next agents need first)
- Everything asked is built, proved and installed behind one switch, and the round trip is EQUAL to world/d4-1-baseline.json (4,190 entries). Map 827 / Hub 199 / FairNpc 6 are unchanged (Halloween dressing 838 measured).
- 79 FolkMarks, 126 B2 legs plus 2 optional ones proved in the preopen, open and Halloween dressings. All pass except two legs of Fern's own home (subject rule, section 4). The routes the scripter must use are NOT B2's drafts for the family, Bert, the board regular and the three growers' trips: the chains in section 4 are the proved ones.
- Four things need a decision or a one-line fix elsewhere (ISSUES): Fairgoer4's torsos still collide (#1), the walk track and pivot constants in the architecture's Balance rows are wrong for a Humanoid-less rig (#2), B2's X_Y1/X_Y2 and N6 to C7 legs cannot exist as drafted (#3), and the four H_ homes fail zone 3 restated because the rigs already stand there (#4).
- The PivotAboveFeet attributes are 3.19 (adults) and 2.57 (child), NOT 3.03: report 140's 3.03 is the distance to the foot's centre; the soles are 3.19 below the root. At floor + 3.19 the soles are within +0.006 of the floor in Idle. The attribute wins over Folk.PivotAboveFeetStuds (B7), so the templates are right whatever the Balance row says; the six adopted rigs need 3.19 too (issue #2).

=====================================================================================================
1. ZONES BUILT, TAGGED OBJECTS, ASSETS
=====================================================================================================
ZONES BUILT:
- Map/Hub: 0 parts, 0 lights, openings: none, CameraPoint: not applicable (no zone built or extended). 37 FolkMark attachments on Hub.GreenFloor (20) and Hub.StageYard (17); #64's ten property rows on Hub.People.
- Map/FairPaths: 0 parts, 0 lights, openings: none, CameraPoint: not applicable. 18 FolkMark attachments: NorthWalk 11, SouthWalk 5, FestivalPath 2.
- Map/FestivalField: 0 parts, 0 lights, openings: none, CameraPoint: not applicable. 10 FolkMark attachments, all on FieldPath.
- Workspace.Terrain (outside Map): 14 FolkMark attachments on the field's bare lawn (T2R T3R T4W T5W T6R X_B2 X_V2 X_V2b X_V2c X_V3 X_V4 X_V5a X_V5b X_V6; feet y 0.02).
- ReplicatedStorage.Assets.People (outside Map, not counted): 4 templates (Rosie, Bert, FolkParent, FolkChild) and, beside them, S4's 4 costume hats (RosieCostumeHat, BertCostumeHat, FolkParentCostumeHat, FolkChildCostumeHat).
- ReplicatedStorage.Assets.LanternFaces (outside Map): copies of the six faces of ServerStorage.Templates.LanternFaces (Face_smile, Face_wink, Face_stars, Face_kitty, Face_wow, Face_sleepy). ServerStorage is untouched (Templates 2 children, LanternFaces 6, SeasonParked 14 in the preopen dressing).

TAGGED OBJECTS:
- FolkMark: 79 (Attachment named Folk_<MarkId>; MarkId string, unique; Kind string: Walk 54, Stop 9, Gather 7, Tend 5, Home 4)
- FairNpc: 6 (unchanged, on Hub.People Fairgoer1, Fairgoer2, Fairgoer3, Fairgoer4, Host, Keeper; none on Assets.People)
- CameraPoint: 0 new (no zone built)
- No tag anywhere under ReplicatedStorage or ServerStorage (scanned: none).

ASSETS INSERTED:
- None from the Creator Store, nothing bought.
- generated in place (Players:CreateHumanoidModelFromDescription, the repo's voxel hat JSON fused with UnionAsync): 4 R15 templates -> ReplicatedStorage/Assets/People/{Rosie, Bert, FolkParent, FolkChild}, 17 BaseParts each (15 MeshParts + HumanoidRootPart + 1 hat Handle), 210 descendants each, scripts stripped 0 (none were ever in them), media ids: the same 32 Roblox default R15 body references (MeshIds, CageMeshIds) that Hub.People.Fairgoer1 carries, and the default face texture rbxasset://textures/face.png; no id the shipped rigs do not already carry (d41-97), no uploaded or third-party id
- generated in place: 4 costume hats -> ReplicatedStorage/Assets/People/{Rosie, Bert, FolkParent, FolkChild}CostumeHat, 1 BasePart each (3 descendants), media ids: none
- copied: 6 LanternFaces -> ReplicatedStorage/Assets/LanternFaces, 6 parts

=====================================================================================================
2. THE TEMPLATES (B7, S4)
=====================================================================================================
Built by world/d41-90-install.luau (the builder is d41-50 with the pivot constants of d41-53); installed copies verified by d41-92, d41-95 and the play measurements d41-71.

| Template | FolkTemplate | PivotAboveFeet | Scale | skin / shirt (torso and arms) / legs | everyday hat (Accessory, handle size) | costume hat (S4) |
|---|---|---|---|---|---|---|
| Rosie | "rosie" | 3.19 | 1.0 | #e8b88f / #e3699b / #55607a | SunHat: the voxel straw hat recoloured #f1dca0 with a #e3699b band, 3.5 x 1.5 x 3.5 | RosieCostumeHat: starry hat in #e3699b, handle 3.0 x 2.7 x 3.0 |
| Bert | "bert" | 3.19 | 1.0 | #b57a50 / #c9a46a / #6e4527 | FlatCap: blue #4a6fa5 and #2f4a73, 2.5 x 1.0 x 3.0 | BertCostumeHat: ears headband in #d9a21b, 2.5 x 1.65 x 1.6 |
| FolkParent | "parent" | 3.19 | 1.0 | #d9a47c / #b5532a / #3f3a33 | Beret: #7a3b5e with a #c9a13b top, 2.5 x 2.0 x 2.5 | FolkParentCostumeHat: starry hat in #3f7d3a, 3.0 x 2.7 x 3.0 |
| FolkChild | "child" | 2.57 | 0.8 (HeightScale, WidthScale, DepthScale, HeadScale; the hats are built at 0.8 too) | #f0c9a8 / #f2c230 / #3b7ec4 | KnitHat: teal #3bb3a3 with a #f3e3c3 band and bobble, 1.6 x 1.6 x 1.6 | FolkChildCostumeHat: pumpkin hat, 1.76 x 2.0 x 1.84 |

What is true of every template (all read back from the installed copies, d41-90 status and d41-95):
- R15 Blocky from a HumanoidDescription (colours and the child's 0.8 scales), the engine's default face, no Humanoid, an AnimationController with the Animator under it, PrimaryPart HumanoidRootPart.
- HumanoidRootPart Anchored; the other 16 BaseParts unanchored and Massless; every one of the 17 has CanCollide, CanQuery and CanTouch false (UpperTorso and LowerTorso included). 17 BaseParts (limit 19). 15 AnimationConstraints (the kinematic joints), no script, no AnimSaves, no clothing id, no tag.
- Attributes FolkTemplate (a string; the architecture names the attribute but not its type, so it is the id in the table) and PivotAboveFeet (number).
- The Humanoid fallback was NOT needed: in play, all six tracks drove all four installed templates under the AnimationController (section 2.2).
- Costume hats: an Accessory with one UnionOperation Handle (Massless, unanchored, CanCollide/CanQuery/CanTouch false), its own HatAttachment, a RigidConstraint named AccessoryRigidConstraint (Attachment0 the handle's attachment), and the attribute HeadOffset (the Handle's CFrame in the head's space). To wear one on a clone: parent a clone of the Accessory into the clone, set Handle.CFrame = clone.Head.CFrame * HeadOffset, point the constraint's Attachment1 at clone.Head.HatAttachment, and remove or hide the everyday hat. Measured on a clone in play: attachment drift 0.0000 at once and the Handle moved at most 0.0000 stud in the head's space over a Wave. The everyday hats are welded the same way (drift 0.0000 over a Wave).
- Moving a clone: workspace:BulkMoveTo({root}, {cframe}, Enum.BulkMoveMode.FireCFrameChanged) and Model:PivotTo both carried the whole rig with Idle playing (5 studs/s for 3 s: no measurable deviation of the head from where a rigid rig would have it, and the two calls agree), so the BulkMoveTo plan of B7 holds with no PivotTo fallback.
- Pose a clone on a mark: clone:PivotTo(mark.WorldCFrame * CFrame.new(0, clone:GetAttribute("PivotAboveFeet"), 0)). The mark's WorldCFrame is the feet and the yaw (the rig faces -Z in its own frame, so yaw 0 faces -Z, 90 faces -X, as the architecture says).

2.1 PivotAboveFeet: why 3.19 and 2.57 and not 3.03
- Measured as the root's height above the LOWEST BOUNDING-BOX CORNER of either foot: Idle in play (4 s, 181 frames): 3.185 for the adults and 2.567 for the child; the six Hub rigs 3.191 to 3.192 (90 frames each, d41-55). The bare rest pose is 3.19 / 2.55 (the child's Idle pose stands 0.017 taller on its legs, and the animated value is the one that counts), so the attribute is the Idle value rounded to 0.01.
- Report 140's 3.03 is the distance from the root to the foot part's CENTRE (3.035 measured in play; the foot is 0.31 tall). Posing at floor + 3.03 sinks the soles 0.157 into the floor; at floor + 3.19 they stand within +0.006 of it. The six Hub rigs already stand at floor + 3.19 (pivot y 4.19 on the 1.0 walks), their soles ON the floor: report 140 #8's "0.16 above" was the foot centre read as the sole.
- Consequence for Balance: Folk.PivotAboveFeetStuds 3.03 (the default for a rig without the attribute) would sink the adopted Hub rigs by 0.16; it should be 3.19 (issue #2).

2.2 What the tracks do to the soles (play, installed templates, client-local clones, 3 s per track; the offset is where the lowest sole stands relative to the floor when the root is at floor + PivotAboveFeet; 0.00 = on the floor, positive = hovering). Test 4's clause "every pose's soles within 0.05 of the floor":
| Track (id, length) | Rosie | Bert | FolkParent | FolkChild | within 0.05 |
|---|---|---|---|---|---|
| rest pose | -0.002 | -0.002 | -0.002 | +0.016 | yes |
| Idle 507766388 (3.77 s) | +0.005 .. +0.006 | +0.005 .. +0.006 | +0.005 .. +0.006 | +0.003 .. +0.005 | yes |
| Point 507770453 (1.79 s) | -0.034 .. -0.015 | -0.034 .. -0.015 | -0.034 .. -0.014 | -0.041 .. -0.014 | yes |
| Wave 507770239 (1.75 s) | -0.044 .. -0.014 | -0.045 .. -0.013 | -0.045 .. -0.014 | -0.049 .. -0.011 | yes (the child by 0.001) |
| Cheer 507770677 (2.50 s) | -0.163 .. +0.371 | -0.164 .. +0.368 | -0.163 .. +0.371 | -0.198 .. +0.407 | NO (a hop: crouch then lift) |
| WalkFresh 913402848 (0.62 s) | -0.026 .. +0.027 | -0.018 .. +0.027 | -0.029 .. +0.034 | -0.031 .. +0.025 | yes |
| WalkFolk 507777826 (0.67 s) | -0.239 .. +0.760 | -0.249 .. +0.760 | -0.249 .. +0.760 | -0.229 .. +0.670 | NO |
Worst over everything: 0.760 (WalkFolk). All six tracks load, play and drive the rig (a limb moves at least 0.5 stud on every emote and walk) on all four templates.

2.3 The walk: Balance.Folk.WalkAnimationId and WalkAnimStudsPerSecond
- A fresh R15 character's Animate script registers walk = 913402848 (run = 913376220) and plays it at speed / 16.0. The architecture's Folk.WalkAnimationId 507777826 is a different, older walk. The build-time check the architecture asked for ("checked against a fresh character's Animate") therefore says: they differ.
- Natural ground speed of the track at AdjustSpeed 1 (the speed at which a planted foot does not slide, measured on the foot's local Z in play): 913402848: 6.68 studs/s for Rosie (Bert and FolkParent are the same rig at the same scale), 5.39 for FolkChild. 507777826: 13.15 (Rosie), 10.57 (FolkChild).
- The stroll is Folk.StrollStudsPerSecond 5 (range 3.5 to 7): with 913402848 that is AdjustSpeed 5 / 6.68 = 0.75 (child 5 / 5.39 = 0.93), a natural pace; with 507777826 it would be 0.38, a slow-motion walk that also floats and sinks the soles by up to 0.76 (table 2.2).
- Recommendation (issue #2): Folk.WalkAnimationId = 913402848, Folk.WalkAnimStudsPerSecond = 6.7 for the adults (5.4 for FolkChild, or AdjustSpeed scaled by the template's 0.8).
- Balance.NpcAnimations has four rows (Idle, Wave, Cheer, Point); "five tracks" in the architecture is those four plus the walk.

=====================================================================================================
3. THE FOLKMARKS (79) - table 1
=====================================================================================================
Each is an Attachment named Folk_<MarkId> on the floor part under it (found by a ray from y 8, the Hub.People rigs excluded) or on Workspace.Terrain where the ground is bare; tag FolkMark; attributes MarkId and Kind; WorldCFrame = the feet and CFrame.Angles(0, rad(yaw), 0). Read back after the install: 79 tagged, 0 problems, worst deviation from the table 0.0000 (position and yaw). d41-47 checks that the 79 rows typed into the install equal the table the proofs ran on: 0 differences. The kinds: Walk (a point passed through), Stop (a pause of 8 s or less on the way: the 9 pauses of B2), Gather (stand still at the stage), Tend (a bed spot), Home (an adopted rig's home).

MarkIds the architecture's table did not name, added as connectors so that every leg proves (8): X_N3HB, X_N6C7b, X_N6C7c, X_V2a, X_V2b, X_V2c, X_V5a, X_V5b. Positions that differ from the architecture's table or report 140 (MarkIds kept): C6 (50, 25.5) -> (49, 25.5) moved 1.0; C7 (54, 29) -> (59, 32) moved 5.8; C8 (58, 32.5) -> (62, 35) moved 4.7; C9 (46, -29.5) -> (54.5, -30.5) moved 8.6; C10 (50, -30) -> (58.5, -32.5) moved 8.9 (the first comment in d41-35 says "1 to 7 studs"; these are the exact distances). Why: against the whole d4-98 set of required routes (84 stall and podium routes AND the 42 own-bed Prize-trail routes; report 140 measured the crowd against the first 84 only) the old C6 to C10 stood 3.4, 0.2, 3.6, 1.5 and 3.2 studs from a Prize-trail route; the new places meet every rule of report 140 2D as well. X_Y1 and X_Y2: the architecture's (62, 8) and (62, -35) lie behind the scale, inside the weigh-in frame (any crossing of the middle band east of the camera overlaps the pumpkin's rectangle in the 2D test), so they are (50, 30.5) and (52, -36.4), the exits of the south and north flanks. C2 and C5 stay; C1, C3 and C4 are not used.

| MarkId | Kind | x | z | y | yaw | on |
|---|---|---|---|---|---|---|
| C2 | Gather | 26.0 | -9.0 | 1.00 | -114.2 | Hub.GreenFloor |
| C5 | Gather | 46.5 | 22.0 | 1.00 | 1.3 | Hub.StageYard |
| C6 | Gather | 49.0 | 25.5 | 1.00 | 6.7 | Hub.StageYard |
| C7 | Gather | 59.0 | 32.0 | 1.00 | 22.1 | Hub.StageYard |
| C8 | Gather | 62.0 | 35.0 | 1.00 | 24.6 | Hub.StageYard |
| C9 | Gather | 54.5 | -30.5 | 1.00 | 164.4 | Hub.StageYard |
| C10 | Gather | 58.5 | -32.5 | 1.00 | 159.0 | Hub.StageYard |
| N1 | Walk | -30.0 | -41.5 | 1.00 | -90 | FairPaths.NorthWalk |
| N2 | Stop | -22.0 | -41.5 | 1.00 | 0 | FairPaths.NorthWalk |
| N3 | Walk | 3.0 | -41.5 | 1.00 | -90 | FairPaths.NorthWalk |
| N4 | Walk | 28.0 | -41.5 | 1.00 | -90 | FairPaths.NorthWalk |
| N5 | Stop | 43.0 | -41.5 | 1.00 | 0 | FairPaths.NorthWalk |
| N6 | Walk | 43.0 | -31.0 | 1.00 | 90 | Hub.StageYard |
| N7 | Walk | 18.0 | -31.0 | 1.00 | 90 | Hub.GreenFloor |
| N8 | Walk | -7.0 | -31.0 | 1.00 | 90 | Hub.GreenFloor |
| N9 | Walk | -30.0 | -31.0 | 1.00 | 0 | Hub.GreenFloor |
| P1 | Walk | -28.0 | -12.0 | 1.00 | 180 | Hub.GreenFloor |
| P2 | Stop | -28.0 | -3.5 | 1.00 | 90 | Hub.GreenFloor |
| P3 | Walk | -28.0 | 8.0 | 1.00 | -90 | Hub.GreenFloor |
| P4 | Walk | -10.0 | 8.0 | 1.00 | 0 | Hub.GreenFloor |
| P5 | Walk | -10.0 | -12.0 | 1.00 | 90 | Hub.GreenFloor |
| S1 | Walk | -30.0 | 41.5 | 1.00 | -90 | FairPaths.SouthWalk |
| S2 | Stop | -6.0 | 41.5 | 1.00 | 180 | FairPaths.SouthWalk |
| S3 | Walk | 18.0 | 41.5 | 1.00 | -90 | FairPaths.SouthWalk |
| S4 | Stop | 43.0 | 41.5 | 1.00 | 180 | FairPaths.SouthWalk |
| S5 | Walk | 43.0 | 31.0 | 1.00 | 90 | Hub.StageYard |
| S6 | Walk | 18.0 | 31.0 | 1.00 | 90 | Hub.GreenFloor |
| S7 | Walk | -7.0 | 31.0 | 1.00 | 90 | Hub.GreenFloor |
| S8 | Walk | -30.0 | 31.0 | 1.00 | 180 | Hub.GreenFloor |
| F1 | Walk | 34.0 | 20.0 | 1.00 | -125 | Hub.GreenFloor |
| F2 | Stop | 44.0 | 27.0 | 1.00 | -4 | Hub.StageYard |
| F3 | Walk | 54.0 | 34.0 | 1.00 | 125.5 | Hub.StageYard |
| F4 | Walk | 47.0 | 39.0 | 1.00 | 49.4 | Hub.StageYard |
| F5 | Walk | 40.0 | 33.0 | 1.00 | 45 | Hub.StageYard |
| F6 | Walk | 34.0 | 27.0 | 1.00 | 0 | Hub.GreenFloor |
| R1 | Stop | 89.0 | -62.0 | 1.00 | 0 | FestivalField.FieldPath |
| R2 | Walk | 89.0 | -92.0 | 1.00 | 0 | FestivalField.FieldPath |
| R3 | Walk | 89.0 | -122.0 | 1.00 | 0 | FestivalField.FieldPath |
| R4 | Walk | 89.0 | -140.0 | 1.00 | 0 | FestivalField.FieldPath |
| R5 | Walk | 91.5 | -140.0 | 1.00 | 180 | FestivalField.FieldPath |
| R6 | Walk | 91.5 | -122.0 | 1.00 | 180 | FestivalField.FieldPath |
| R7 | Walk | 91.5 | -92.0 | 1.00 | 180 | FestivalField.FieldPath |
| R8 | Walk | 91.5 | -62.0 | 1.00 | 180 | FestivalField.FieldPath |
| T4W | Tend | 102.0 | -165.0 | 0.02 | -90 | Workspace.Terrain |
| T5W | Tend | 132.0 | -165.0 | 0.02 | -90 | Workspace.Terrain |
| T2R | Tend | 146.0 | -115.0 | 0.02 | 0 | Workspace.Terrain |
| T3R | Tend | 176.0 | -115.0 | 0.02 | 0 | Workspace.Terrain |
| T6R | Tend | 176.0 | -179.0 | 0.02 | 180 | Workspace.Terrain |
| H_BOARD | Home | -12.5 | -45.5 | 1.00 | 69.4 | FairPaths.NorthWalk |
| H_FERN | Home | 58.0 | 14.0 | 1.00 | 90 | Hub.StageYard |
| H_THEO | Home | 58.0 | 20.0 | 1.00 | 90 | Hub.StageYard |
| H_MABEL | Home | 58.0 | 26.0 | 1.00 | 90 | Hub.StageYard |
| X_N1W | Stop | -44.0 | -41.5 | 1.00 | 0 | FairPaths.NorthWalk |
| X_S1W | Stop | -44.0 | 41.5 | 1.00 | 180 | FairPaths.SouthWalk |
| X_E1 | Walk | 60.0 | -41.5 | 1.00 | -90 | FairPaths.NorthWalk |
| X_E2 | Walk | 77.0 | -41.5 | 1.00 | -74.9 | FairPaths.NorthWalk |
| X_E3 | Walk | 90.0 | -45.0 | 1.00 | 0 | FairPaths.FestivalPath |
| X_G1 | Walk | 90.0 | -56.0 | 1.00 | 9.5 | FairPaths.FestivalPath |
| X_F4S4 | Walk | 45.0 | 40.25 | 1.00 | 122 | Hub.StageYard |
| X_S8P3 | Walk | -29.0 | 19.5 | 1.00 | -5 | Hub.GreenFloor |
| X_P1N9 | Walk | -20.0 | -25.0 | 1.00 | 59 | Hub.GreenFloor |
| X_C2N3 | Walk | 14.0 | -25.0 | 1.00 | 33.7 | Hub.GreenFloor |
| X_N3HB | Walk | -12.5 | -41.5 | 1.00 | 0 | FairPaths.NorthWalk |
| X_N6C7 | Walk | -9.0 | -10.0 | 1.00 | 175.5 | Hub.GreenFloor |
| X_N6C7b | Walk | -10.5 | 9.0 | 1.00 | 175.7 | Hub.GreenFloor |
| X_N6C7c | Walk | -12.0 | 29.0 | 1.00 | -111.8 | Hub.GreenFloor |
| X_Y1 | Walk | 50.0 | 30.5 | 1.00 | 94.1 | Hub.StageYard |
| X_Y2 | Walk | 52.0 | -36.4 | 1.00 | -57.5 | FairPaths.NorthWalk |
| X_B1 | Walk | 94.0 | -148.0 | 1.00 | -15.5 | FestivalField.FieldPath |
| X_V4 | Walk | 96.5 | -157.0 | 0.02 | -34.5 | Workspace.Terrain |
| X_V5a | Walk | 96.5 | -180.4 | 0.02 | -90 | Workspace.Terrain |
| X_V5b | Walk | 113.5 | -180.4 | 0.02 | -90 | Workspace.Terrain |
| X_B2 | Walk | 131.0 | -180.4 | 0.02 | -176.3 | Workspace.Terrain |
| X_V6 | Walk | 156.0 | -180.4 | 0.02 | -94 | Workspace.Terrain |
| X_V2a | Walk | 92.5 | -85.0 | 1.00 | -90 | FestivalField.FieldPath |
| X_V2b | Walk | 101.0 | -85.0 | 0.02 | -90 | Workspace.Terrain |
| X_V2c | Walk | 127.0 | -85.0 | 0.02 | -51.7 | Workspace.Terrain |
| X_V2 | Walk | 146.0 | -100.0 | 0.02 | 0 | Workspace.Terrain |
| X_V3 | Walk | 174.0 | -100.0 | 0.02 | -7.6 | Workspace.Terrain |

=====================================================================================================
4. THE LEGS - table 2 (every leg of every B2 route, plus two optional legs, proved)
=====================================================================================================
Method (report 140's, d41-30 to d41-36; the libraries are in the Edit VM as _G.D41, the final run is world/d41-36-routes-proof.luau):
- PLANNER: PathfindingService, agent radius 2, height 5, cannot jump, spacing 4; Success and a length of at most 1.03 x the straight leg. LEG: at most 30 studs. CROSSING: centre-line chord rays at +1.5, +3 and +4.5 studs hit nothing (chord < 0.5). BODY: a 2 x 5 x 2 Blockcast along the leg (RespectCanCollide, lifted 0.6) hits nothing. INSIDE: no leg end or planner waypoint inside a collidable part. DECOR: no non-colliding decor (visible, taller than 1.05 above the floor, with its bottom under 5.2) within 1.5 studs of the leg. SUBJECT: the 2 x 5.2 x 2 body of a person on the leg does not overlap, as a 2D rectangle, the pumpkin, the ScaleDisplay or the ScalePlatform in the real weigh-in shot (WeighIn.beginFull) for D 4, 8, 14 and 20 at 16:9 and 844 x 390, with near-plane clipping; on a leg at an H_ home the first 5 studs are left out (Fern's home itself overlaps the D 20 pumpkin's rectangle, section 5). A leg that starts or ends at an H_ mark leaves that grower's own trolley out of the DECOR test.
- Each dressing is set with the install's dress() (preopen, open, Halloween) and put back to preopen afterwards (asserted: 14 parked pieces, Map 827). Fairgoer4's torsos were set non-colliding for the run (the intended #64 world) and put back (true/true again).
- Field legs (a mark at x > 80 and z < -50) are skipped in preopen: the gate is shut. They are proved in open and Halloween.
- Results (final run): preopen 86 legs run (42 field legs skipped), 2 failing; open 128 legs, 2 failing; Halloween 128 legs, 2 failing; in all three the worst ratio is 1.000 (every planned path is the straight line), the longest leg 30.0 (25.0 in preopen, where the 30-stud field legs are skipped), the nearest decor 2.10 (rule: 1.5). The failures in every dressing are the same two, H_FERN>X_Y1 and X_Y1>H_FERN, on the SUBJECT rule only (section 5, issue #4).
- Every leg in the table: planner Success, ratio 1.000, chord 0.00, BODY clear, INSIDE 0. Columns: length in studs, planner waypoints, nearest non-colliding decor (open dressing; the Halloween dressing has the same nearest decor, 2.10, and the same two failures), the routes of the table below that use it.
- THE PLANNER IS DIRECTIONAL on the 1-stud floor steps: a leg proved A>B says nothing about B>A (a diagonal step onto the FieldPath slab plans 1.12 to 1.20 one way, the west lane's R3>R2 plans 1.16 backwards). Only the directed legs below are proved; a route that uses any other leg is unproved and FolkRoutes' compile must reject it or the scripter must send it back.
- The Halloween Jack piles (Pile 4 x 2.5 x 4, collidable, JackPile_1..4 at (131, -137), (161, -137), (131, -157), (161, -157), d41-34) close the walk-side mouths of the Bed4/Bed5 gap, and the open gate frame (GateOpen 10 x 3.5 x 0.5 at (83.75, 2.25, -63.5), collidable) is solid; the routes below are proved in the dressing where each applies.

THE ROUTES AS PROVED (the chains the scripter's FolkRoutes must use; "B2 draft" says what changed):
- family (parent; the child behind at the pairs): C5 F2 F3 F4 X_F4S4 S4 S3 S2 S1 X_S1W S1 S8 X_S8P3 P3 P2 P1 X_P1N9 N9 N1 X_N1W N1 N2 N3 N4 N5 N6 N7 N8 X_N6C7 X_N6C7b X_N6C7c S7 S6 S5 C7 C5. B2 draft: "... N6 -> X_N6C7 -> C7": N6 to C7 direct is 61 studs through the stage, so the chain N6 N7 N8 X_N6C7 X_N6C7b X_N6C7c S7 S6 S5 C7 crosses the green west of the weigh-in camera instead.
- family_child_anchor: C5 C6 C5. family_child_linger: C7 C8 C7.
- rosie: C9 N6 N5 X_E1 X_E2 X_E3 X_G1 R1 R2 R3 R4 X_B1 X_V4 T4W X_V4 X_B1 R5 R6 R7 R8 X_G1 X_E3 X_E2 X_E1 N5 N6 C9 (as B2). rosie_away: C9 N6 N5 N4 N3 N2 N1 N9 N8 N7 N6 C9 (as B2).
- bert: C10 N6 N5 X_E1 X_E2 X_E3 X_G1 R1 R2 R3 R4 X_B1 X_V4 X_V5a X_V5b X_B2 T5W X_B2 X_V5b X_V5a X_V4 X_B1 R5 R6 R7 R8 X_G1 X_E3 X_E2 X_E1 N5 N6 C10. B2 draft: "R4 -> X_B1 -> X_B2 -> T5W, back the same way": the Halloween Jack piles fill the Bed4/Bed5 gap 2 to 6 studs inside its walk-side mouth, so Bert enters the gap from its BACK mouth along the back lane (X_B2 is that mouth) and comes home by the east lane R5 to R8 as Rosie does (the west lane's R3>R2 plans 1.16 backwards).
- bert_away: C10 N6 N5 N4 N3 N4 N5 N6 C10 (as B2).
- bert_via_y2 (OPTIONAL, proved): C10 X_Y2 N6 and N6 X_Y2 C10 in place of the direct C10>N6 and N6>C10. The direct leg passes 1.6 studs from Rosie standing at C9 (the nearest-other-leg table below), which makes two bodies overlap; via X_Y2 the leg C10>X_Y2 passes 3.77 from C9 and X_Y2>N6 6.4. Recommended.
- board (Fairgoer4): C2 X_C2N3 N3 X_N3HB H_BOARD X_N3HB N3 X_C2N3 C2. B2 draft had no X_N3HB; the direct N3 to H_BOARD leg clips TrailFence_North's corner.
- trips (S1): trip_fern: H_FERN X_Y1 S5 S6 S7 X_N6C7c X_N6C7b X_N6C7 N8 N7 N6 X_Y2 X_E1 X_E2 X_E3 X_G1 R1 X_V2a X_V2b X_V2c X_V2 T2R; back: T2R X_V2 X_V2c X_V2b X_V2a R8 X_G1 X_E3 X_E2 X_E1 X_Y2 N6 N7 N8 X_N6C7 X_N6C7b X_N6C7c S7 S6 S5 X_Y1 H_FERN. trip_theo: H_THEO X_Y1 S5 S6 S7 X_N6C7c X_N6C7b X_N6C7 N8 N7 N6 X_Y2 X_E1 X_E2 X_E3 X_G1 R1 X_V2a X_V2b X_V2c X_V2 X_V3 T3R; back: T3R X_V3 X_V2 X_V2c X_V2b X_V2a R8 X_G1 X_E3 X_E2 X_E1 X_Y2 N6 N7 N8 X_N6C7 X_N6C7b X_N6C7c S7 S6 S5 X_Y1 H_THEO. trip_mabel: H_MABEL X_Y1 S5 S6 S7 X_N6C7c X_N6C7b X_N6C7 N8 N7 N6 X_Y2 X_E1 X_E2 X_E3 X_G1 R1 R2 R3 R4 X_B1 X_V4 X_V5a X_V5b X_B2 X_V6 T6R; back T6R X_V6 X_B2 X_V5b X_V5a X_V4 X_B1 R5 R6 R7 R8 X_G1 X_E3 X_E2 X_E1 X_Y2 N6 N7 N8 X_N6C7 X_N6C7b X_N6C7c S7 S6 S5 X_Y1 H_MABEL. B2 draft: "home -> X_Y1 -> X_Y2 -> X_E2 ...": X_Y1 to X_Y2 straight is a crossing of the middle band east of the camera, so the trips leave the south flank west, cross the green with the family's chain, and take the north flank out. Fern and Theo leave the field path at X_V2a (z -85, head-on to the lawn) and come back to R8.

LEGS (128 directed legs; routes abbreviated: fam = family, f_anchor, f_linger, ros = rosie, ros_away, bert, bert_away, via_y2 = bert_via_y2, board, tFern, tFern_b = trip_fern_back, tTheo, tTheo_b, tMabel, tMabel_b):
| Leg | Len | Wps | Decor | Used by |
|---|---|---|---|---|
| C10>N6 | 15.6 | 5 | 3.7 | bert, bert_away |
| C10>X_Y2 | 7.6 | 3 | 7.7 | via_y2 (optional) |
| C2>X_C2N3 | 20.0 | 7 | 2.1 | board |
| C5>C6 | 4.3 | 3 | 9.5 | f_anchor |
| C5>F2 | 5.6 | 3 | 11.7 | fam |
| C6>C5 | 4.3 | 3 | 9.5 | f_anchor |
| C7>C5 | 16.0 | 6 | 2.4 | fam |
| C7>C8 | 4.2 | 3 | 3.5 | f_linger |
| C8>C7 | 4.2 | 3 | 3.5 | f_linger |
| C9>N6 | 11.5 | 4 | 2.6 | ros, ros_away |
| F2>F3 | 12.2 | 5 | 7.1 | fam |
| F3>F4 | 8.6 | 4 | 7.1 | fam |
| F4>X_F4S4 | 2.4 | 2 | 9.0 | fam |
| H_BOARD>X_N3HB | 4.0 | 2 | 3.8 | board |
| H_FERN>X_Y1 | 18.3 | 6 | 12.5 | tFern - FAIL: SUBJECT only |
| H_MABEL>X_Y1 | 9.2 | 4 | 15.4 | tMabel |
| H_THEO>X_Y1 | 13.2 | 5 | 15.4 | tTheo |
| N1>N2 | 8.0 | 3 | 7.1 | fam |
| N1>N9 | 10.5 | 4 | 4.8 | ros_away |
| N1>X_N1W | 14.0 | 5 | 4.8 | fam |
| N2>N1 | 8.0 | 3 | 7.1 | ros_away |
| N2>N3 | 25.0 | 8 | 4.8 | fam |
| N3>N2 | 25.0 | 8 | 4.8 | ros_away |
| N3>N4 | 25.0 | 8 | 4.8 | bert_away, fam |
| N3>X_C2N3 | 19.8 | 6 | 3.5 | board |
| N3>X_N3HB | 15.5 | 5 | 4.8 | board |
| N4>N3 | 25.0 | 8 | 4.8 | ros_away, bert_away |
| N4>N5 | 15.0 | 5 | 4.8 | bert_away, fam |
| N5>N4 | 15.0 | 5 | 4.8 | ros_away, bert_away |
| N5>N6 | 10.5 | 4 | 3.9 | ros, bert, bert_away, fam |
| N5>X_E1 | 17.0 | 6 | 4.8 | ros, bert |
| N6>C10 | 15.6 | 5 | 3.7 | bert, bert_away |
| N6>C9 | 11.5 | 4 | 2.6 | ros, ros_away |
| N6>N5 | 10.5 | 4 | 3.9 | ros, ros_away, bert, bert_away |
| N6>N7 | 25.0 | 8 | 3.8 | fam, tMabel_b, tTheo_b, tFern_b |
| N6>X_Y2 | 10.5 | 4 | 3.9 | tMabel, tTheo, tFern, via_y2 (optional) |
| N7>N6 | 25.0 | 8 | 3.8 | ros_away, tMabel, tTheo, tFern |
| N7>N8 | 25.0 | 8 | 9.5 | fam, tMabel_b, tTheo_b, tFern_b |
| N8>N7 | 25.0 | 8 | 9.5 | ros_away, tMabel, tTheo, tFern |
| N8>X_N6C7 | 21.1 | 7 | 3.1 | fam, tMabel_b, tTheo_b, tFern_b |
| N9>N1 | 10.5 | 4 | 4.8 | fam |
| N9>N8 | 23.0 | 7 | 6.1 | ros_away |
| P1>X_P1N9 | 15.3 | 5 | 2.9 | fam |
| P2>P1 | 8.5 | 4 | 4.8 | fam |
| P3>P2 | 11.5 | 4 | 5.5 | fam |
| R1>R2 | 30.0 | 9 | 9.2 | ros, bert, tMabel |
| R1>X_V2a | 23.3 | 7 | 9.2 | tTheo, tFern |
| R2>R3 | 30.0 | 9 | 12.5 | ros, bert, tMabel |
| R3>R4 | 18.0 | 6 | 12.5 | ros, bert, tMabel |
| R4>X_B1 | 9.4 | 4 | 12.5 | ros, bert, tMabel |
| R5>R6 | 18.0 | 6 | 15.0 | ros, bert, tMabel_b |
| R6>R7 | 30.0 | 9 | 15.0 | ros, bert, tMabel_b |
| R7>R8 | 30.0 | 9 | 8.8 | ros, bert, tMabel_b |
| R8>X_G1 | 6.2 | 3 | 7.4 | ros, bert, tMabel_b, tTheo_b, tFern_b |
| S1>S8 | 10.5 | 4 | 4.8 | fam |
| S1>X_S1W | 14.0 | 5 | 4.8 | fam |
| S2>S1 | 24.0 | 7 | 4.8 | fam |
| S3>S2 | 24.0 | 7 | 4.8 | fam |
| S4>S3 | 25.0 | 8 | 4.8 | fam |
| S5>C7 | 16.0 | 6 | 3.5 | fam |
| S5>S6 | 25.0 | 8 | 3.8 | tMabel, tTheo, tFern |
| S5>X_Y1 | 7.0 | 3 | 8.6 | tMabel_b, tTheo_b, tFern_b |
| S6>S5 | 25.0 | 8 | 3.8 | fam, tMabel_b, tTheo_b, tFern_b |
| S6>S7 | 25.0 | 8 | 2.5 | tMabel, tTheo, tFern |
| S7>S6 | 25.0 | 8 | 2.5 | fam, tMabel_b, tTheo_b, tFern_b |
| S7>X_N6C7c | 5.4 | 3 | 2.3 | tMabel, tTheo, tFern |
| S8>X_S8P3 | 11.5 | 4 | 6.1 | fam |
| T2R>X_V2 | 15.0 | 5 | 62.2 | tFern_b |
| T3R>X_V3 | 15.1 | 5 | 44.0 | tTheo_b |
| T4W>X_V4 | 9.7 | 4 | 22.8 | ros |
| T5W>X_B2 | 15.4 | 5 | 19.6 | bert |
| T6R>X_V6 | 20.0 | 7 | 19.6 | tMabel_b |
| X_B1>R5 | 8.4 | 4 | 15.0 | ros, bert, tMabel_b |
| X_B1>X_V4 | 9.3 | 4 | 17.6 | ros, bert, tMabel |
| X_B2>T5W | 15.4 | 5 | 19.6 | bert |
| X_B2>X_V5b | 17.5 | 6 | 19.6 | bert, tMabel_b |
| X_B2>X_V6 | 25.0 | 8 | 19.6 | tMabel |
| X_C2N3>C2 | 20.0 | 6 | 2.1 | board |
| X_C2N3>N3 | 19.8 | 6 | 3.5 | board |
| X_E1>N5 | 17.0 | 6 | 4.8 | ros, bert |
| X_E1>X_E2 | 17.0 | 6 | 7.6 | ros, bert, tMabel, tTheo, tFern |
| X_E1>X_Y2 | 9.5 | 4 | 7.6 | tMabel_b, tTheo_b, tFern_b |
| X_E2>X_E1 | 17.0 | 6 | 7.6 | ros, bert, tMabel_b, tTheo_b, tFern_b |
| X_E2>X_E3 | 13.5 | 5 | 5.5 | ros, bert, tMabel, tTheo, tFern |
| X_E3>X_E2 | 13.5 | 5 | 5.5 | ros, bert, tMabel_b, tTheo_b, tFern_b |
| X_E3>X_G1 | 11.0 | 4 | 5.5 | ros, bert, tMabel, tTheo, tFern |
| X_F4S4>S4 | 2.4 | 2 | 8.7 | fam |
| X_G1>R1 | 6.1 | 3 | 7.4 | ros, bert, tMabel, tTheo, tFern |
| X_G1>X_E3 | 11.0 | 4 | 5.5 | ros, bert, tMabel_b, tTheo_b, tFern_b |
| X_N1W>N1 | 14.0 | 5 | 4.8 | fam |
| X_N3HB>H_BOARD | 4.0 | 2 | 3.8 | board |
| X_N3HB>N3 | 15.5 | 5 | 4.8 | board |
| X_N6C7>N8 | 21.1 | 7 | 3.1 | tMabel, tTheo, tFern |
| X_N6C7>X_N6C7b | 19.1 | 6 | 2.4 | fam, tMabel_b, tTheo_b, tFern_b |
| X_N6C7b>X_N6C7 | 19.1 | 6 | 2.4 | tMabel, tTheo, tFern |
| X_N6C7b>X_N6C7c | 20.1 | 7 | 4.6 | fam, tMabel_b, tTheo_b, tFern_b |
| X_N6C7c>S7 | 5.4 | 3 | 2.3 | fam, tMabel_b, tTheo_b, tFern_b |
| X_N6C7c>X_N6C7b | 20.1 | 7 | 4.6 | tMabel, tTheo, tFern |
| X_P1N9>N9 | 11.7 | 4 | 4.2 | fam |
| X_S1W>S1 | 14.0 | 5 | 4.8 | fam |
| X_S8P3>P3 | 11.5 | 4 | 4.5 | fam |
| X_V2>T2R | 15.0 | 5 | 62.2 | tFern |
| X_V2>X_V2c | 24.2 | 8 | 38.3 | tTheo_b, tFern_b |
| X_V2>X_V3 | 28.0 | 8 | 46.0 | tTheo |
| X_V2a>R8 | 23.0 | 7 | 8.8 | tTheo_b, tFern_b |
| X_V2a>X_V2b | 8.5 | 4 | 25.7 | tTheo, tFern |
| X_V2b>X_V2a | 8.5 | 4 | 25.7 | tTheo_b, tFern_b |
| X_V2b>X_V2c | 26.0 | 8 | 29.0 | tTheo, tFern |
| X_V2c>X_V2 | 24.2 | 8 | 38.3 | tTheo, tFern |
| X_V2c>X_V2b | 26.0 | 8 | 29.0 | tTheo_b, tFern_b |
| X_V3>T3R | 15.1 | 5 | 44.0 | tTheo |
| X_V3>X_V2 | 28.0 | 8 | 46.0 | tTheo_b |
| X_V4>T4W | 9.7 | 4 | 22.8 | ros |
| X_V4>X_B1 | 9.3 | 4 | 17.6 | ros, bert, tMabel_b |
| X_V4>X_V5a | 23.4 | 7 | 19.6 | bert, tMabel |
| X_V5a>X_V4 | 23.4 | 7 | 19.6 | bert, tMabel_b |
| X_V5a>X_V5b | 17.0 | 6 | 19.6 | bert, tMabel |
| X_V5b>X_B2 | 17.5 | 6 | 19.6 | bert, tMabel |
| X_V5b>X_V5a | 17.0 | 6 | 19.6 | bert, tMabel_b |
| X_V6>T6R | 20.0 | 7 | 19.6 | tMabel |
| X_V6>X_B2 | 25.0 | 8 | 19.6 | tMabel_b |
| X_Y1>H_FERN | 18.3 | 6 | 12.5 | tFern_b - FAIL: SUBJECT only |
| X_Y1>H_MABEL | 9.2 | 4 | 15.4 | tMabel_b |
| X_Y1>H_THEO | 13.2 | 5 | 15.4 | tTheo_b |
| X_Y1>S5 | 7.0 | 3 | 8.6 | tMabel, tTheo, tFern |
| X_Y2>C10 | 7.6 | 3 | 7.7 | via_y2 (optional) |
| X_Y2>N6 | 10.5 | 4 | 3.9 | tMabel_b, tTheo_b, tFern_b, via_y2 (optional) |
| X_Y2>X_E1 | 9.5 | 4 | 7.6 | tMabel, tTheo, tFern |
(126 B2 legs + C10>X_Y2 + X_Y2>C10 = 128 rows. The two failures: H_FERN>X_Y1 and X_Y1>H_FERN, SUBJECT at (55.8, 18.5) against the D 20 pumpkin at 16:9 and 844 x 390; planner, chord, body, inside and decor pass.)

A walker passing a person who stands still (the nearest leg that neither starts nor ends at the standing mark, any dressing):
| Mark | nearest other leg | studs |
|---|---|---|
| C2 | N3>X_C2N3 | 20.0 |
| C5 | F2>F3 | 5.6 |
| C6 | C7>C5 | 1.2 (the child stands at C6 only while the parent is at C5, never while the parent walks C7>C5) |
| C7 | F2>F3 | 5.4 |
| C8 | C7>C5 | 4.2 |
| C9 | C10>N6 | 1.6 (use bert_via_y2: 3.77) |
| C10 | C9>N6 | 4.5 |
| T4W | X_V4>X_V5a | 5.5 |
| T5W | X_B2>X_V6 | 15.4 |
| T2R | X_V2>X_V2c | 15.0 |
| T3R | X_V2>X_V3 | 15.1 |
| T6R | X_B2>X_V6 | 20.0 |
| H_BOARD | N2>N3 | 4.0 |
| H_FERN | H_THEO>X_Y1 | 6.0 |
| H_THEO | H_FERN>X_Y1 | 2.6 (a grower leaving home passes his neighbour at 2.6) |
| H_MABEL | H_THEO>X_Y1 | 3.6 |

=====================================================================================================
5. ZONE 3 RESTATED (every mark a person stands still on) - table 3
=====================================================================================================
Rules (architecture World Layout): 4 or more studs from every required Trail route (the d4-98 set re-planned in each dressing, with Fairgoer4's torsos non-colliding as in section 4: hub 84 routes and own-bed 42 are the required ones, 36 walk-start bed routes are the third column), off the lawn (|x| and |z| of 22 or less) and the flower borders (1.5 or more), outside the weigh-in cone (apex (19, 0), 35 degrees each side), 4 or more studs from a gate opening, and no overlap with the subjects in the real shot. Required routes re-planned: open hub 84 and bed 78 Success, 0 failed; Halloween hub 84 and bed 78 Success, 0 failed. The nearest distance over both dressings:
| Mark | Kind | (x, z) | nearest required route: hub / own-bed / walk-bed | lawn | flower | cone margin | gate | subject overlaps | verdict |
|---|---|---|---|---|---|---|---|---|---|
| C2 | Gather | (26.0, -9.0) | 4.5 / 8.5 / 7.2 | 4.0 | 1.5 | 3.4 | 41.3 | none | OK |
| C5 | Gather | (46.5, 22.0) | 7.4 / 4.3 / 3.4 | 24.5 | 22.0 | 2.2 | 26.5 | none | OK |
| C6 | Gather | (49.0, 25.5) | 8.8 / 4.3 / 5.7 | 27.0 | 24.5 | 3.7 | 23.0 | none | OK |
| C7 | Gather | (59.0, 32.0) | 16.5 / 4.3 / 6.1 | 37.0 | 35.3 | 3.3 | 18.8 | none | OK |
| C8 | Gather | (62.0, 35.0) | 18.5 / 8.2 / 10.1 | 40.0 | 38.9 | 4.0 | 18.1 | none | OK |
| C9 | Gather | (54.5, -30.5) | 13.1 / 5.1 / 4.4 | 32.5 | 30.6 | 4.6 | 18.6 | none | OK |
| C10 | Gather | (58.5, -32.5) | 16.3 / 5.0 / 4.8 | 36.5 | 34.9 | 4.0 | 18.1 | none | OK |
| T4W | Tend | (102, -165) | 93.5 / 18.2 / 18.2 | 143.0 | 160.5 | 87.6 | 127.6 | none | OK |
| T5W | Tend | (132, -165) | 113.2 / 17.4 / 17.4 | 143.0 | 176.9 | 70.3 | 142.5 | none | OK |
| T2R | Tend | (146, -115) | 100.7 / 15.7 / 15.7 | 124.0 | 151.5 | 21.4 | 116.8 | none | OK |
| T3R | Tend | (176, -115) | 129.8 / 27.0 / 27.0 | 154.0 | 176.5 | 4.2 | 142.5 | none | OK |
| T6R | Tend | (176, -179) | 156.2 / 27.0 / 27.0 | 157.0 | 216.4 | 56.6 | 181.4 | none | OK |
| H_BOARD | Home | (-12.5, -45.5) | 7.9 / 3.0 / 2.9 | 23.5 | 21.0 | behind | 7.2 | none | FAIL (own-bed route 3.0) |
| H_FERN | Home | (58, 14) | 20.7 / 1.5 / 2.2 | 36.0 | 33.5 | -10.9 (inside) | 35.4 | D20 16:9 and 844 x 390 pumpkin | FAIL |
| H_THEO | Home | (58, 20) | 18.9 / 0.2 / 0.3 | 36.0 | 33.5 | -6.0 (inside) | 29.6 | none | FAIL |
| H_MABEL | Home | (58, 26) | 17.2 / 1.3 / 2.8 | 36.0 | 33.5 | -1.1 (inside) | 23.9 | none | FAIL |
All 12 stand-still marks that are mine to place pass. The four H_ homes are the existing rigs' standing places (Fairgoer1 to 3 at (58, 14 / 20 / 26), Fairgoer4 at the Records Board): they cannot meet zone 3 where they are (issue #4).

=====================================================================================================
6. BUGLIST #64 AND THE d4-90 REFUSAL
=====================================================================================================
#64 (world/d41-20-torsos-64.luau, then part of d41-90): UpperTorso and LowerTorso CanCollide true -> false on Hub.People.Host, Keeper, Fairgoer1, Fairgoer2, Fairgoer3 (ten rows). The old value of every row was asserted true before the first change (d41-20 errors on a mixed state and reads all ten as true first), and the install's undo writes true back after finding false; each rig is handled on its own (both true = change, both false = left alone, mixed = an error before anything changes).
Fairgoer4 (checked, reported, NOT changed, as the task says): UpperTorso and LowerTorso CanCollide are still TRUE/TRUE, although reports 125 and 140 say false (issue #1). The proofs ran with them set false for the length of each run and restored. d41-90 has WITH_FAIRGOER4 = false; with true it adds Fairgoer4's two rows and the same undo covers them.

world/d4-90-install.luau (the retired Drop 4 install): MODE "apply" and MODE "undo" now refuse with an error before they touch anything once the install is finalized (no ServerStorage.Drop4Stage, no D4 attribute left under Map, SeasonParked or Templates: true today). "status", "dress" and "finalize" work as before; "status" prints `refusal armed (apply and undo are retired): true`, and D4Install.retired is exported. Only MODE "status" was run; apply and undo were NEVER run. The change is 35 inserted lines (git diff shows no other change).

=====================================================================================================
7. world/d41-90-install.luau AND THE ROUND TRIP
=====================================================================================================
One reversible switch for the 4.1 world pieces: MODE "status" (counts, flags, tags, deviation from the table), "apply" (torsos, faces, people, marks; each part idempotent: complete = left alone, half-there = an error before anything changes), "undo" (marks, people, faces, torsos back). Every chunk starts with the GameId and PlaceId assert. Later calls in the same Studio session: return _G.D41Install.run("undo"). It never touches Lighting, ServerStorage, a script, the Map's parts or the dressing. The file was run as saved with MODE "status" first (79 marks absent, People and LanternFaces absent, torsos as d41-20 had left them: five rigs false, Fairgoer4 true), then "apply" through the cached module; the apply was then improved (each rig's torsos handled on its own, the animated PivotAboveFeet constants 3.19 / 2.57 instead of the rest-pose measure, the Terrain marks listed in the status), the final text was run as saved with MODE "status" again, and the round trip below used that final text.

Round trip (world/d41-91-roundtrip.luau, one call so the undone world lasted 0.3 s):
1. d41-90 undo: marks 79 destroyed; Assets.People destroyed (8 children); Assets.LanternFaces destroyed (6); torsos 10 rows false -> true. Map 827 / Hub 199 / FairNpc 6 throughout.
2. A whole-Map inventory with world/d4-63-inventory-pages.luau of the undone world: 4,190 entries, 5 pages; assembled with node tools/d3-inventory.mjs and compared with world/d4-1-baseline.json: `baseline 4190 entries (2026-10-16T13:12:41Z, layout Drop4); current 4190 (2026-10-16T16:13:28Z, layout Drop4)` `ROUND TRIP: EQUAL`, exit 0 (the compare also reports Lighting, Atmosphere and Terrain differences: none).
3. d41-90 apply again: torsos 10 rows true -> false (Host, Keeper, Fairgoer1, Fairgoer2, Fairgoer3); LanternFaces 6 copies (6 parts); people: Rosie 17 parts PivotAboveFeet 3.19, Bert 17 / 3.19, FolkParent 17 / 3.19, FolkChild 17 / 2.57, each with its costume hat; marks 79 (14 on Workspace.Terrain, 65 on Map floor parts). LEFT APPLIED.
Counts after (d41-92): 79 FolkMark tagged, kinds Gather=7 Home=4 Stop=9 Tend=5 Walk=54, 0 problems; Map 827, Hub 199; a last whole-Map inventory is 4,255 entries = 4,190 + the 65 attachments under Map floor parts (the 14 on Terrain are outside Map); Halloween dressing Map 838, Hub 199 (d41-93; the dressing is back at preopen: Map 827, 14 parked pieces).

=====================================================================================================
8. CAPTURES (play mode, client's own render; GUIs, core GUI and the Roblox top bar off; camera held; 1:1 PrintWindow JPEG quality 88, 2556 x 1153, nothing resized or retouched)
=====================================================================================================
Folder: T-Interactive/games/giant-pumpkin/reports/v2/141-world-captures/ (absolute: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\reports\v2\141-world-captures\). The frame is 2.22:1 (a phone is 2.16:1, so it reads like 844 x 390); the 16:9 cut is the middle 2,050 px (x 253 to 2,303), the 844 x 390 cut is the whole frame. Tools: world/d4-62-capture-jpg.ps1 -Crop "10,174,2566,1327" after world/d4-93-front-studio.ps1 (layout read off a full-window capture first); the previous foreground window was put back each time. The first six frames carried the Roblox menu button and pill (TopBarApp is a Folder in today's Studio, my first kit looked for a ScreenGui); they were taken again with the fixed kit (world/d41-66-play-capture-kit.luau). Setup (all temporary): three capture play sessions under the DevPlayLock (the first, its retake after the top-bar fix, and the Evening one; each under 5 minutes; every Dev attribute removed and the lock cleared after each), ServerStorage.DevSeasonClock 1792773600 (Fri 23 Oct 16:40 UTC, field open, everyday dressing, no evening) or 1792772400 (16:20, Golden Hour); the player's character parked at y 600; the demo pumpkins are Templates.Pumpkin clones in the SERVER datamodel of the session (Workspace.WB141Demo, gone when play stops); the stand-ins are client-local clones of the installed templates with Idle playing (Workspace.WB141Stand). No real folk were in the world yet (ClientFx.People and Growers were empty).
| File | Shot | What it shows |
|---|---|---|
| 01a-weigh-d8-gather-C2-C5-C6-C9-C10.jpg | the game's own weigh-in camera for D 8 (WeighCameraMark pulled back 0.5 x D: eye (15.0, 14.1, 0) -> (49.2, 13.4, 0), FOV 70), stand-ins Bert on C2, FolkParent on C5, FolkChild on C6, Rosie on C9, Bert on C10 | C5 and C6 are small figures at the right edge beside the growers' row; none touches the pumpkin, the display or the platform. C2 (11 studs from the eye, 9 to the left) shows only the top of its head and blue flat cap, a blob about 345 x 130 px cut off by the bottom edge at the lower left. C9 and C10 are not visible: the podium group and its arch hide them. |
| 01b-weigh-d8-gather-C7-C8.jpg | the same shot, stand-ins on C7 (FolkParent) and C8 (FolkChild) only | two small figures beyond the growers' row at the right edge, reading as the row's fourth and fifth people; clear of the subject |
| 02a-weigh-d14-gather-C2-C5-C6-C9-C10.jpg | the weigh-in camera for D 14 (eye (12.0, 14.2, 0) -> (49.2, 14.5, 0)), the five stand-ins as in 01a | as 01a with the pumpkin larger; C2's cap is the large blue shape at the bottom edge (about 260 x 185 px of the 2556 x 1153 frame); C9 and C10 hidden behind the podium's first pumpkin |
| 02b-weigh-d14-gather-C7-C8.jpg | D 14, C7 and C8 only | as 01b |
| 02c-weigh-d14-all-seven-spots.jpg | D 14, all seven spots occupied | the whole crowd at once: four figures right of the growers' row, C2's cap at the lower left, C9 and C10 hidden |
| 03a-card-grow-patch3-giant-a.jpg | LOADING CARD "Grow": a D 10 giant on Patch3.Slot3's soil (55, 1.0, -72) as PumpkinLook.slotPivot poses it, facing the aisle; eye (43.5, 3.6, -62.5) -> (55, 6, -72), FOV 70; everyday dressing | a ripe giant in its bed, red and orange trees, hay, fences, a hot-air balloon in the blue sky; no text; the subject sits in the middle, so a 16:9 cut works |
| 03b-card-grow-patch3-giant-b.jpg | the same giant, closer and lower: eye (46.5, 2.6, -64.5) -> (55.5, 6.2, -72) | a hero frame of the pumpkin, the aisle edge and the fence; no text |
| 04a-card-evening-stage-a.jpg | LOADING CARD "Evening" candidates (Golden Hour, DevSeasonClock 1792772400, FairEvent 1 until 16:27:30), a D 10 pumpkin on the platform: eye (16, 4.5, 24) -> (50, 15, -6), FolkParent and FolkChild on C5 and C6 | the stage and display in warm low light, long shadows, lit lamps and drifting motes; oblique; the sky stays deep blue because the camera looks away from the sun |
| 04b-card-evening-stage-b.jpg | eye (30, 2.8, 10) -> (47, 17, 0) | a low-angle hero of the Host, the pumpkin and the display against deep blue sky; no sun |
| 04c-card-evening-west-sky.jpg | eye (58, 3.5, 12) -> (-30, 24, 4), no stand-ins | the sun disc (22 degrees up, low in the west-south-west, sun direction (-0.91, 0.37, 0.20)), bunting, lit lamps, the Host on the deck; cluttered foreground (the stage's own deck and a display brace) |
| 04d-card-evening-sun-stage.jpg | eye (64, 9, 22) -> (-30, 19, -2), FolkParent and FolkChild on C5 and C6 | the sun, bunting, the green and the Seed Stall far off, the pumpkin on the stage at the right, the folk in the middle; the Hub growers' shoulders and hats fill the lower right corner (the camera is 6 studs from their row) |
| 04e-card-evening-sun-high.jpg | eye (68, 15, 31) -> (-10, 18, -2), FolkParent and FolkChild on C5 and C6 | THE BEST EVENING FRAME: the whole fair at golden hour from above the growers' row, the sun at the upper left, bunting and lit lamps down the walks, the green and the stall in the middle, the stage with its pumpkin and Host at the right; the sun and the green stay inside the 16:9 cut |
What the weigh-in frames say about the crowd (against the 2D subject rule, which they confirm: no stand-in touches the pumpkin, the display or the platform at D 8 or D 14): C5, C6, C7, C8 are small figures on the lower right flank; C2's head fills a corner of the lower left; C9 and C10 are not seen at all (issue #7).

=====================================================================================================
9. NUMBERS FOR THE OTHERS
=====================================================================================================
- Torso colours of the growers (Hub.People.Fairgoer1 to 3; UpperTorso = LowerTorso = arms): Fern (Fairgoer1, GrowerIndex 1) #c8653a, Theo (Fairgoer2, 2) #6f8f3a, Mabel (Fairgoer3, 3) #d9b84a. Heads #8d5b3a, #f0c9a8, #b57a50; legs #4f3a28, #6e4527, #4f3a28. For completeness: Fairgoer4 torso #7f98a8 (head #e2b08a, legs #6e4527), Host #c8473a with #f3e3c3 arms, Keeper #f3e3c3.
- The child's PivotAboveFeet: 2.57 (Idle, 2.567 measured; rest pose 2.55). The adults 3.19.
- Walk natural speed: 913402848 = 6.68 studs/s (Rosie; same rig for Bert and FolkParent), 5.39 (FolkChild); 507777826 = 13.15 and 10.57. A fresh character's Animate script registers walk 913402848 (run 913376220) and plays it at speed / 16.0, NOT 507777826.
- S1 trolley parts and faces (names only), per grower: Fern: Workspace.Map.Hub.GrowerTrolleys.Trolley1 (GrowerIndex 1), part Cart, face Enum.NormalId.Left; Theo: Trolley2 (GrowerIndex 2), part Cart, face Left; Mabel: Trolley3 (GrowerIndex 3), part Cart, face Left. Left is the cart's -X face, which looks west at the stage and the plaza (the growers stand at x 58, the trolleys at x 61 behind them); it is 3.0 studs wide and 1.5 tall (the Cart is a 4.0 x 1.5 x 3.0 UnionOperation at (61, 1.75, 14 / 20 / 26), CanCollide and CanQuery false). Other face: Top (4.0 x 3.0, readable only from above). ShowPumpkin is the round show pumpkin, not a card surface. A card on a 1.5-stud face is about 10 px tall on a phone at the weigh-in camera's distance; it is for people close to the row (issue #11).
- Map 827 / Hub 199 / FairNpc 6 (unchanged); Halloween dressing Map 838 / Hub 199.
- Walk-through facts for FairFolk: every mark's Kind and yaw are in table 1; the nearest other leg to each standing mark in section 4; all legs in section 4 are walked at Folk.StrollStudsPerSecond 5 (3.5 to 7): the longest legs (30 studs) take 6 s.

=====================================================================================================
10. VERIFICATION
=====================================================================================================
- Unanchored parts: 0 added to the Map; default-named instances: 0 in the Map (the marks are Folk_<MarkId>, the templates Rosie, Bert, FolkParent, FolkChild). The templates' own 16 limb and hat parts are unanchored and Massless by B7's spec (the root is anchored); they are not Map parts.
- Decorative or thin parts with CanCollide=true: 0 added (0 parts added). Every BasePart of the templates and costume hats: CanCollide, CanQuery, CanTouch false (read back: 0 / 0 / 0 on 17 parts x 4).
- Untagged slabs with CanCollide=false: not applicable (no part added).
- Interactive objects inside solid geometry: 0 (each mark's feet are the top of the floor found by a ray; INSIDE 0 for every leg end and planner waypoint of the 128 legs in each dressing).
- Sealed openings: 0 (no wall built).
- Tag counts match the tags table: yes (FolkMark 79 against the table's "about 75, each MarkId once"; FairNpc 6; no tag on the templates or under ServerStorage; the 8 connectors beyond the table are listed in section 3).
- Console errors or warnings after build: 0 (the Output shows only the PlayerData Memory-mode line).
- Dev attributes left: none anywhere (ServerStorage, Workspace, ReplicatedStorage, Lighting, StarterGui, StarterPlayer, ServerScriptService scanned); DevPlayLock cleared; no WB* object in Workspace (the scratch folder of the rig trials was destroyed); no AgentHelpers; Studio in Edit; Lighting unchanged.
- Screenshot: taken (section 8: 12 frames, the weigh-in shots checked against the 2D subject rule).
- Play sessions: 5 under the DevPlayLock in all (the template, walk and hat tests; the first capture session; its retake; the Evening session; the soles-by-pose test), none longer than 5 minutes, each stopped by me, never a session I did not start. Edit calls were refused twice while the luau-scripter's session ran and were retried after it ended. Studio is in Edit.
- Scripts: none touched (the scripter's and the experience-designer's work in the same place was left alone).
- Reserved names (architecture World Layout): none used; the new names are Folk_<MarkId>, Rosie, Bert, FolkParent, FolkChild, their four CostumeHat accessories, and the six Face_* copies.

WHAT THIS STEP GIVES THE PLAYTESTER'S ROWS
- Test 1 (world part): Assets.People holds 4 templates (Models) with AnimationController and Animator, root Anchored, every BasePart CanCollide/CanQuery/CanTouch false, 17 BaseParts (at most 19), a PivotAboveFeet attribute, no AnimSaves, no tag, plus S4's 4 costume-hat Accessories beside them; every FolkMark once (79); a MarkId a FolkRoutes step names must be one of the 79 in table 1; Map 827; Hub 199; FairNpc 6; 1 SpawnLocation (Map.Hub.SpawnLocation).
- Test 4 (world part): every B2 leg proved (128 directed legs, two optional) in preopen, open and Halloween with 0 failures except the two SUBJECT legs of Fern's home; gather, tend and linger marks meet zone 3 restated (12 of 12; the four H_ homes do not, issue #4); the subject rule confirmed in the real shot (section 8); the soles clause holds for Idle, Point, Wave and the fresh walk and fails for Cheer and the old walk (issues #2 and #6); #64 on five of six rigs (issue #1); reserved names unused; no tag under ServerStorage. "The 126 required Trail routes re-run with all five giants at 20 studs and the people present" needs the scripter's clones and is the playtester's: this step re-planned the 126 required routes (hub 84, own-bed 42 and 36 walk-start routes) in the open and Halloween dressings with the five rigs' torsos as installed and Fairgoer4's set non-colliding for the run: 0 failed, 7,283 and 7,362 segments.

TOTAL PART COUNT: 827 / 880 (Map; 838 / 880 in the Halloween dressing; Hub 199; no part added by this step)
SPAWN: Map/Hub/SpawnLocation at (0, 1.5, 0), unchanged (the only SpawnLocation, enabled)

REMOVED: None (the scratch folder Workspace.WB141Scratch this run made for rig trials was destroyed; nothing of anyone else's)

ROLLBACK:
- Run world/d41-90-install.luau with MODE "undo" (or, in the same Studio session, return _G.D41Install.run("undo")): destroys the 79 FolkMark attachments (14 on Workspace.Terrain, 65 on Map floor parts), ReplicatedStorage.Assets.People (8 children), ReplicatedStorage.Assets.LanternFaces (6 copies), and writes UpperTorso and LowerTorso CanCollide back to true on Host, Keeper, Fairgoer1, Fairgoer2 and Fairgoer3. Proven: afterwards the Map inventory is EQUAL to world/d4-1-baseline.json (round trip, section 7). Fairgoer4 was never changed.
- The d4-90 refusal is a file edit only: git checkout -- T-Interactive/games/giant-pumpkin/world/d4-90-install.luau.
- Lighting: unchanged (ClockTime 16.5, Brightness 2.2, the baseline's). No Dev attribute, lock, demo object or stand-in remains (they were client-local or in the play sessions' own datamodels).
- The captures and chunk files are new files: delete reports/v2/141-world-captures/ and world/d41-*.luau, or revert the commit.
- Nothing was saved or published; Alt+P is Aiden's.

ISSUES:
#1 [MEDIUM]: Fairgoer4's torsos still collide, so "#64 on all six rigs" (Test 4) fails
Location: Workspace.Map.Hub.People.Fairgoer4.UpperTorso and .LowerTorso
Expected: CanCollide false on both (reports 125 and 140 say they are false; Test 4: "#64 on all six rigs"; B7 and #66's camera pull-in)
Actual: true / true today (read in d41-20 and again in d41-92); the task changed five rigs and asked only for a check on the sixth
Impact: a colliding torso on the board regular is shoved by or shoves a player's character when FairFolk turns or walks him, and keeps #66's camera pull-in alive for that rig
Fix: world-builder - on the Game Master's word set the two rows false: run world/d41-90-install.luau with WITH_FAIRGOER4 = true and MODE "apply" (per-rig idempotent: the five done rigs are left alone, only Fairgoer4's two rows change; the same undo then covers all twelve rows)

#2 [HIGH]: the architecture's walk id, walk speed and pivot constants are wrong for a rig without a Humanoid
Location: Balance.Folk.WalkAnimationId, Balance.Folk.WalkAnimStudsPerSecond, Balance.Folk.PivotAboveFeetStuds (architecture B7 / Balance table); the six adopted Hub rigs
Expected: soles on the floor in every walk frame (Test 4: "every pose's soles within 0.05 of the floor"), no foot slide at the 5 studs/s stroll
Actual: Folk.WalkAnimationId 507777826 moves the lowest sole from -0.24 to +0.76 stud and has a natural speed of 13.15 studs/s (AdjustSpeed 0.38 for a 5 studs/s stroll); the fresh character's own walk 913402848 stays within +-0.034 and walks at 6.68 studs/s (5.39 for the child), AdjustSpeed 0.75 (0.93). Folk.PivotAboveFeetStuds 3.03 is the root-to-foot-CENTRE: floor + 3.03 sinks the soles of a rig that has no attribute by 0.157 (the six Hub rigs stand at floor + 3.19 with their soles on the floor already; report 140 #8's "0.16 above" was the foot centre read as the sole)
Impact: with the architecture's constants every walker bobs through the floor by a quarter stud and floats by three quarters, in slow motion; the adopted Hub rigs sink 0.16 when FairFolk poses them
Fix: luau-scripter - Folk.WalkAnimationId = 913402848; Folk.WalkAnimStudsPerSecond = 6.7 (FolkChild 5.4, or its AdjustSpeed x 0.8); Folk.PivotAboveFeetStuds = 3.19 (the templates carry their own PivotAboveFeet 3.19 / 2.57, which wins); architect - correct B7 and the Templates table (3.03 -> 3.19, the child 2.57) and the walk row

#3 [MEDIUM]: B2's drafts for the stage crossing and the trips cannot be walked as written; FolkRoutes must use the proved chains
Location: architecture B2 routes table (family, bert, board, trip_fern/theo/mabel) and World Layout's X_Y1 (62, 8), X_Y2 (62, -35)
Expected: legs of at most 30 studs that plan at 1.03 or less, clear of the weigh-in subjects
Actual: N6 to C7 is 61 studs through the stage; X_Y1 and X_Y2 as placed lie behind the scale inside the weigh-in frame (the 2D subject rule fails along any leg between them) and X_Y1>X_Y2 crosses the middle band; the direct N3>H_BOARD leg clips TrailFence_North's corner; Bert's gap entry through the walk-side mouth is blocked by the Halloween Jack piles. Each was solved with connectors (8 new MarkIds, X_Y1 and X_Y2 moved to (50, 30.5) and (52, -36.4)) and re-proved: the step lists in section 4 are the ones that pass
Impact: a route compiled from B2's drafts has legs that were never proved (a walker through the stage, through a fence corner or a Jack pile)
Fix: luau-scripter - FolkRoutes rows from the "THE ROUTES AS PROVED" lists in section 4 only (every MarkId in them exists); architect - update B2's step lists to those chains

#4 [MEDIUM]: the four H_ homes fail zone 3 restated, and Fern's home overlaps the D 20 pumpkin's rectangle
Location: Workspace.Map.Hub.People.Fairgoer1..3 (homes (58, 14), (58, 20), (58, 26)) and Fairgoer4 ((-12.5, -45.5)); marks Folk_H_FERN, Folk_H_THEO, Folk_H_MABEL, Folk_H_BOARD
Expected: Test 4: homes at least 4 studs from every required route, outside the cone, no overlap with the subjects
Actual: own-bed Prize routes pass 1.5 (Fern), 0.2 (Theo), 1.3 (Mabel) and 3.0 (the board regular) studs away; the three growers are inside the cone by 10.9, 6.0 and 1.1 studs; Fern's first 5 studs of H_FERN>X_Y1 and back overlap the D 20 pumpkin's rectangle at (55.8, 18.5) (the person is behind the pumpkin in the real shot, which the 2D test counts as an overlap)
Impact: only on the rule: the rigs have stood there since Drop 4 and a walker leaving home passes the next grower at 2.6 to 3.6 studs; no leg or body fails apart from the D 20 subject test
Fix: architect - waive zone 3 for the four homes (they are fixed rigs, not tend or linger spots) and the D 20 overlap behind the pumpkin, or order the rigs moved; world-builder moves them only on that order (the marks follow)

#5 [LOW]: the Halloween Jack piles and the open gate are solid parked pieces that change the routes
Location: ServerStorage.SeasonParked JackPile_1..4 (Pile, collidable, 4 x 2.5 x 4 at (131, -137), (161, -137), (131, -157), (161, -157)) and GateOpen (10 x 3.5 x 0.5 at (83.75, 2.25, -63.5))
Expected: routes proved in the dressing where they run
Actual: unparked in Halloween and open, they close the walk-side mouths of the Bed4/Bed5 gap and fill the gate frame
Impact: Bert's and Mabel's gap entries use the back lane (X_V5a, X_V5b, X_B2); T5W is reached from the back mouth only (already in the proved chains)
Fix: none needed; recorded so that a later change to those pieces re-runs d41-36

#6 [LOW]: the Cheer track hops, so "every pose's soles within 0.05" cannot hold for it
Location: Balance.NpcAnimations.Cheer (507770677) on all four templates
Expected: Test 4: every pose's soles within 0.05 of the floor
Actual: -0.163 to +0.371 (child -0.198 to +0.407): a crouch then a hop. Idle (+0.006), Point (-0.034), Wave (-0.049 at worst) and the fresh walk (+-0.034) are inside
Impact: none for the player (a cheer is meant to hop); the test row would fail if read literally
Fix: architect - exempt Cheer from the soles clause, or say what height a cheer may reach

#7 [LOW]: in the real weigh-in shot C2's head fills the lower-left corner and C9 and C10 cannot be seen
Location: marks Folk_C2 (26, -9), Folk_C9 (54.5, -30.5), Folk_C10 (58.5, -32.5); captures 01a, 02a, 02c
Expected: the crowd reads as small figures on the flanks (memo: "as small figures in any weigh-in shot")
Actual: C2 is 11 to 14 studs from the eye and shows only the top of its head or cap, a blob of 345 x 130 px (D 8) to 260 x 185 px (D 14) cut off by the bottom edge; C9 and C10 are hidden behind the podium group and its arch in every D 8 to D 14 shot (the 2D rule measures rectangles, not what hides what); C5 to C8 read as intended
Impact: cosmetic: an out-of-focus foreground blob at weigh-ins while the board regular stands at C2; Rosie and Bert at C9 and C10 add nothing to the shot
Fix: architect and experience-designer - accept it, or keep C2's person off C2 while a weigh-in plays, or move C2 north and back; nothing breaks either way

#8 [LOW]: the six Hub rigs' parked Halloween CostumeHat Handles have CanCollide true
Location: ServerStorage.SeasonParked.CostumeHat (x6, ParkedFrom Map/Hub/People/Host, Keeper, Fairgoer1..4), Handle (UnionOperation)
Expected: decoration CanCollide false (rule: two-class CanCollide)
Actual: true on all six (read in d41-34); in the Halloween dressing each stands 7 to 9.5 studs up on a head
Impact: none for walking (above every body and the walks); a jumping character could knock a head's hat
Fix: world-builder - on the Game Master's word set the six Handles false (shipped Drop 4 content, so not touched here)

#9 [LOW]: the templates cannot be tapped as built (S2's tap needs a hit part)
Location: ReplicatedStorage.Assets.People.* (every BasePart CanQuery false by B7)
Expected: S2: tap to chat on a visitor (if the tap is a raycast or a ClickDetector rather than proximity)
Actual: no part of a clone answers a raycast or a ClickDetector (CanQuery false everywhere, as B7 says)
Impact: S2's tap cannot hit a visitor unless the scripter adds a surface to hit
Fix: luau-scripter - give each client-local clone one small CanQuery hit part when S2 is on (client-local: counts against the 205 line, not the Map)

#10 [LOW]: Bert's direct C10 to N6 leg passes through Rosie's standing place at C9
Location: legs C10>N6 and N6>C10 (and C9 standing)
Expected: two bodies 2 studs wide are 2 or more studs apart
Actual: the direct leg passes 1.6 studs from Rosie at C9 (the nearest-other-leg table in section 4)
Impact: Bert's body overlaps Rosie's for a moment whenever she stands there while he leaves or arrives
Fix: luau-scripter - use bert_via_y2 (C10 X_Y2 N6 and back: 3.77 studs from C9, both legs proved) for Bert's departures and arrivals

#11 [LOW]: the TrolleyCard's face is small
Location: Hub.GrowerTrolleys.Trolley1..3.Cart, face Left (3.0 x 1.5 studs)
Expected: "Back for the bell" readable from the stage
Actual: about 10 px tall on a phone at the weigh-in distance
Impact: the card reads only near the row
Fix: experience-designer - size the card for a 3.0 x 1.5 stud face, or use Top (4.0 x 3.0), or hang it as a BillboardGui; the world-builder reports the surface, the choice is the designer's

WAITING ON AIDEN:
- { "gate": "studio_ui", "ask": "The 4.1 world pieces (79 FolkMarks, the four templates and costume hats, the LanternFaces copies and the ten torso rows of #64) exist only in the open Studio session; nothing was saved or published. They ship with Aiden's Alt+P at the end of the drop (already known to the Game Master; recorded for completeness).", "since": "2026-10-16" }

READY FOR REVIEW
