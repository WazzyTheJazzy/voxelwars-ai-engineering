-- 52_v2_locker.luau (VoxelWars slice 5, Gate B sample; re-run in phase two so its two Tree_Small_Yellow clones take the T40 canopy: the kit's
-- Tree_Small_Yellow_CanopyLow is the re-imported mesh with the shaded-gold core). Send to execute_luau (Edit) with 50_v2_lib.luau
-- concatenated in front of it, or with the lib already loaded into _G.VW_V2.
-- Rebuilds ServerStorage.MapV2.LockerBooth from scratch (destroys and rebuilds that zone only): a two-bay timber stall facing the plaza
-- (+X) with roof, awnings, cheek walls and hanging lanterns, LOCKER on the ridge, a brick-walled courtyard open to the east, a carpet
-- to the keeper's prompt, a brazier pair at the lane's mouth, two small yellow trees behind the stall, harvest props, fog and fireflies.
-- The keeper spot (NpcSpot), the prompt (PromptAnchor), the floor and the camera point stay as they are in Workspace.Map: nothing here
-- stands on them or between the approach and them. Reads Workspace.Map, writes nothing there. No tag, attribute, script or kept name.
-- >>> 50_v2_lib.luau goes here when sent <<<
local V2 = V2 or _G.VW_V2
assert(V2, "52_v2_locker: load 50_v2_lib first")

local ctx = V2.begin("LockerBooth")
local FT = V2.FLOOR_TOP
local put, at = V2.put, V2.at
local rng = Random.new(5201)

local locker = workspace.Map.LockerBooth
local anchorPos = locker.PromptAnchor.Position -- (-44, 203, 52): where players press E
local keeperPos = locker.NpcSpot.Position -- (-48, 201.6, 64): where the keeper stands, facing +X

-- The stall: yaw 90 turns a kit piece's front (+Z) to +X. A bay's origin is its facade's front plane less 0.4: wall plane at XO - 0.25,
-- eave and awning reach 4 studs east of XO, the ridge stands 4.5 west of it. Bays at z 50 and 62 run z 44..68, centred on the floor.
local XO, YAW = -53, 90
local bayA, bayB = at(XO, FT, 50, YAW), at(XO, FT, 62, YAW)
put(ctx, "Stall", "Building_Timber_A", "StallBay_North", bayA)
put(ctx, "Stall", "Building_Timber_A", "StallBay_South", bayB)
put(ctx, "Stall", "Building_Timber_End_R", "StallCheek_North", bayA) -- End_R takes the bay at the right end (north when facing the stall)
put(ctx, "Stall", "Building_Timber_End_L", "StallCheek_South", bayB)
put(ctx, "Stall", "Awning_Striped", "StallAwning_North", bayA)
put(ctx, "Stall", "Awning_Striped", "StallAwning_South", bayB)
-- Hanging lanterns on the cheeks' front corners, clear of the awnings' ends.
put(ctx, "Lights", "Lantern_Hanging_A", "StallLantern_North", at(XO + 0.4, FT, 43.0, YAW))
put(ctx, "Lights", "Lantern_Hanging_A", "StallLantern_South", at(XO + 0.4, FT, 69.0, YAW))
-- LOCKER: its readable face +Z at yaw 0, so yaw 90 reads from the plaza. On the ridge, 1.2 studs deep, centred on the run.
put(ctx, "Words", "Word_LOCKER", "LockerWord", at(XO - 4.5, FT + 15.2, 56, YAW))

-- The courtyard: two brick walls (the kit's sign base, front +Z: yaw 0 on the north side, 180 on the south) with a timber post at
-- each east end. The lane from the spawn (z 48..56) runs between the posts.
put(ctx, "Courtyard", "Block_SignBase", "CourtyardWall_North", at(-57.5, FT, 41.5, 0))
put(ctx, "Courtyard", "Block_SignBase", "CourtyardWall_South", at(-57.5, FT, 70.5, 180))
put(ctx, "Courtyard", "Building_Timber_Corner", "GatePost_North", at(-42.5, FT, 41.5, 0))
put(ctx, "Courtyard", "Building_Timber_Corner", "GatePost_South", at(-42.5, FT, 70.5, 0))
put(ctx, "Courtyard", "Block_CrateStack", "CrateStack_North", at(-46.5, FT, 44.5, 0))

-- The welcome carpet runs east from under the awning along the prompt's row (z 52); braziers mark the lane's mouth, 5.5 studs either side
-- (6.8 studs of clear lane between their boxes, and the spawn-to-keeper walk stays 3 studs clear of them).
put(ctx, "Ground", "Carpet_Gold", "WelcomeCarpet", at(-45.2, FT, 52, 90))
put(ctx, "Lights", "Brazier_A", "LaneBrazier_North", at(-41.5, FT, 46.5, 0))
put(ctx, "Lights", "Brazier_A", "LaneBrazier_South", at(-41.5, FT, 57.5, 0))

-- Two small yellow trees behind the stall: their canopies top out at 16.3 above the floor, under the LOCKER word's base (15.2), so the
-- word stays against the sky. (The kit's yellow tree shows a brown patch up close: they stand where nobody looks from near.)
put(ctx, "Trees", "Tree_Small_Yellow", "TreeYellow_NorthWest", at(-66, FT, 48, 0))
put(ctx, "Trees", "Tree_Small_Yellow", "TreeYellow_SouthWest", at(-66, FT, 64, 90))
put(ctx, "Props", "Pumpkin_Large", "PumpkinStallNorth", at(-50.4, FT, 46.6, 0))

-- Scatter (non-solid): not on the stall, the lane, the carpet, the keeper (5 studs) or the prompt (4 studs), not on a solid.
local circles = {
	{ keeperPos.X, keeperPos.Z, 5 },
	{ anchorPos.X, anchorPos.Z, 4 },
	{ -66, 48, 2.5 }, { -66, 64, 2.5 }, { -46.5, 44.5, 4.2 }, { -50.4, 46.6, 2.4 }, { -41.5, 46.5, 3 }, { -41.5, 57.5, 3 },
	{ -42.5, 41.5, 2.5 }, { -42.5, 70.5, 2.5 },
}
local rects = { { -59, -48, 42, 70 }, { -52, -39, 47, 57 }, { -71.5, -43.5, 40.2, 43.2 }, { -71.5, -43.5, 69.2, 72 } }
local avoid = V2.avoider(circles, rects)
local n = 0
n += V2.scatter(ctx, "Props", "Grass_Tuft", "GrassBehindStall", 8, { -71, -60, 43.5, 68.5 }, FT, avoid, rng)
n += V2.scatter(ctx, "Props", "Grass_Tuft", "GrassFront", 5, { -52, -43, 43.5, 68.5 }, FT, avoid, rng)
n += V2.scatter(ctx, "Props", "Flowers_Asters", "FlowersBehindStall", 4, { -71, -60, 43.5, 68.5 }, FT, avoid, rng)
n += V2.scatter(ctx, "Props", "Flowers_Asters", "FlowersFront", 3, { -52, -43, 43.5, 68.5 }, FT, avoid, rng)
n += V2.scatter(ctx, "Props", "Leaves_Pile", "LeavesBehindStall", 4, { -71, -60, 43.5, 68.5 }, FT, avoid, rng)
n += V2.scatter(ctx, "Props", "Leaves_Pile", "LeavesFront", 2, { -52, -43, 43.5, 68.5 }, FT, avoid, rng)
n += V2.scatter(ctx, "Props", "Pumpkin_Small", "PumpkinSmall", 3, { -71, -43, 43.5, 68.5 }, FT, avoid, rng)
n += V2.scatter(ctx, "Props", "Rock_Small", "RockSmall", 3, { -71, -43, 43.5, 68.5 }, FT, avoid, rng)

-- Effect anchors: fog over the courtyard, fireflies among the yellow trees.
V2.anchor(ctx, "Fx", "FxAnchor_GroundFog", at(-56, 202.2, 56, 0), Vector3.new(30, 1.5, 24))
V2.anchor(ctx, "Fx", "FxAnchor_Fireflies", at(-64.5, 206, 56, 0), Vector3.new(12, 6, 16))

V2.publish(ctx)
return string.format("LockerBooth built: %d models (%d scatter)\n%s", ctx.models, n, V2.verify("LockerBooth"))
