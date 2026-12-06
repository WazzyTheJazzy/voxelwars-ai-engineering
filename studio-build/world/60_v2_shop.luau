-- 60_v2_shop.luau (VoxelWars slice 5, phase two part B). Send to execute_luau (Edit) with 50_v2_lib.luau concatenated in front of it, or with
-- the lib already loaded into _G.VW_V2.
-- Rebuilds ServerStorage.MapV2.ShopStall from scratch (destroys and rebuilds that zone only). The zone keeps, as saved: NpcSpot (HubNpcSpot,
-- the keeper at (50, 201.6, -14) facing -X), PromptAnchor (HubStation, (45, 202.5, -13)), CameraPoint_ShopStall and ShopFloor (40 x 28,
-- x 40..80, z -28..0). Everything else of the old stall (walls, roofs, counter, shelves, goods, awning rows, sign, lantern) goes at run time.
-- New: a two-bay timber stall facing the walkway (-X, yaw 270) with cheeks, awnings and SHOP on the ridge, weapon racks, barrels and sacks
-- under the awnings, a gold carpet from the walkway to the keeper, lantern posts at the lane's mouth, planters, a crate and hay yard and a
-- large orange tree behind, fireflies. Nothing within 3 studs of the keeper or the prompt; the lane (x 40..50, z -16..-10) stays open.
-- No tag, attribute, script or kept name.
local V2 = V2 or _G.VW_V2
assert(V2, "60_v2_shop: load 50_v2_lib first")

local ctx = V2.begin("ShopStall")
local FT = V2.FLOOR_TOP
local put, at = V2.put, V2.at
local rng = Random.new(6001)

local shop = workspace.Map.ShopStall
local anchorPos = shop.PromptAnchor.Position -- (45, 202.5, -13): where players press E
local keeperPos = shop.NpcSpot.Position -- (50, 201.6, -14): where Maple stands, facing -X

-- The stall: yaw 270 turns a kit piece's front (+Z) to -X. A bay's origin is its facade plane less 0.4: wall box x 53.55..54.85, awning to
-- x 49.6, ridge at x 58.5. Bays at z -20 and -8 run z -26..-2, centred on the keeper's row (z -14). End_L takes the north bay's outer end,
-- End_R the south bay's (local +X is world +Z at yaw 270).
local XO, YAW = 54, 270
local bayN, bayS = at(XO, FT, -20, YAW), at(XO, FT, -8, YAW)
put(ctx, "Stall", "Building_Timber_A", "StallBay_North", bayN)
put(ctx, "Stall", "Building_Timber_A", "StallBay_South", bayS)
put(ctx, "Stall", "Building_Timber_End_L", "StallCheek_North", bayN)
put(ctx, "Stall", "Building_Timber_End_R", "StallCheek_South", bayS)
put(ctx, "Stall", "Awning_Striped", "StallAwning_North", bayN)
put(ctx, "Stall", "Awning_Striped", "StallAwning_South", bayS)
put(ctx, "Words", "Word_SHOP", "ShopWord", at(XO + 4.5, FT + 15.2, -14, YAW))

-- Goods under the awnings, clear of the keeper (5 studs of open floor either side of z -14) and the prompt.
put(ctx, "Goods", "Weapon_Rack", "ShopRack_North", at(52.8, FT, -22.8, YAW))
put(ctx, "Goods", "Weapon_Rack", "ShopRack_South", at(52.8, FT, -5.2, YAW))
put(ctx, "Goods", "Barrel", "ShopBarrel_North", at(51.8, FT, -18.7, 0))
put(ctx, "Goods", "Barrel", "ShopBarrel_South", at(51.8, FT, -9.3, 0))
put(ctx, "Goods", "Sack_Grain", "ShopSack_North", at(51.2, FT, -21.2, 270))
put(ctx, "Goods", "Sack_Grain", "ShopSack_South", at(51.2, FT, -6.8, 90))

-- The welcome carpet runs from the walkway's edge to the keeper along the prompt's row; lantern posts mark the lane's mouth, planters
-- stand a little back.
put(ctx, "Ground", "Carpet_Gold", "WelcomeCarpet", at(45.2, FT, -13.5, 90))
put(ctx, "Lights", "Lantern_Post_A", "LaneLamp_North", at(41.8, FT, -20.4, 0))
put(ctx, "Lights", "Lantern_Post_A", "LaneLamp_South", at(41.8, FT, -6.6, 0))
put(ctx, "Furniture", "Planter_Box", "FrontPlanter_North", at(46.8, FT, -20.6, 90))
put(ctx, "Furniture", "Planter_Box", "FrontPlanter_South", at(46.8, FT, -6.4, 90))

-- Behind the stall: a market yard (crate stacks, hay) and the tree that shows over the ridge from the walkway.
put(ctx, "Yard", "Block_CrateStack", "YardCrates_North", at(63.5, FT, -24.8, 0))
put(ctx, "Yard", "Block_CrateStack", "YardCrates_South", at(63.5, FT, -3.2, 180))
put(ctx, "Yard", "Hay_Bale", "YardHay_1", at(75.5, FT, -25.2, 0))
put(ctx, "Yard", "Hay_Bale", "YardHay_2", at(75.5, FT, -22.5, 4))
put(ctx, "Yard", "Hay_Bale", "YardHay_3", at(75.5, FT, -5.5, 0))
put(ctx, "Yard", "Hay_Bale", "YardHay_4", at(75.5, FT, -2.8, 356))
put(ctx, "Trees", "Tree_Large_Orange", "ShopTree", at(69.5, FT, -14, 40))

-- Scatter (non-solid): not on the stall, the carpet, the keeper (5 studs), the prompt (4 studs) or a solid.
local circles = {
	{ keeperPos.X, keeperPos.Z, 5 },
	{ anchorPos.X, anchorPos.Z, 4 },
	{ 69.5, -14, 2.8 },
	{ 41.8, -20.4, 1.8 }, { 41.8, -6.6, 1.8 },
	{ 51.8, -18.7, 2 }, { 51.8, -9.3, 2 }, { 63.5, -24.8, 4.2 }, { 63.5, -3.2, 4.2 },
	{ 75.5, -24, 3.2 }, { 75.5, -4, 3.2 },
}
local rects = { { 49.4, 60, -27.6, -0.4 }, { 40, 51, -17, -10 }, { 45.5, 48.2, -22.4, -18.6 }, { 45.5, 48.2, -8.4, -4.6 } }
local avoid = V2.avoider(circles, rects)
local n = 0
n += V2.scatter(ctx, "Planting", "Grass_Tuft", "GrassFront", 3, { 41.5, 49, -27, -1 }, FT, avoid, rng)
n += V2.scatter(ctx, "Planting", "Grass_Tuft", "GrassBack", 4, { 60, 79, -27, -1 }, FT, avoid, rng)
n += V2.scatter(ctx, "Planting", "Flowers_Asters", "FlowersFront", 1, { 41.5, 49, -27, -1 }, FT, avoid, rng)
n += V2.scatter(ctx, "Planting", "Flowers_Asters", "FlowersBack", 1, { 60, 79, -27, -1 }, FT, avoid, rng)
n += V2.scatter(ctx, "Planting", "Leaves_Pile", "LeavesFront", 1, { 41.5, 49, -27, -1 }, FT, avoid, rng)
n += V2.scatter(ctx, "Planting", "Leaves_Pile", "LeavesBack", 1, { 60, 79, -27, -1 }, FT, avoid, rng)
n += V2.scatter(ctx, "Planting", "Pumpkin_Small", "PumpkinSmall", 2, { 59, 79, -27, -1 }, FT, avoid, rng)
n += V2.scatter(ctx, "Planting", "Rock_Small", "RockSmall", 2, { 59, 79, -27, -1 }, FT, avoid, rng)

V2.anchor(ctx, "Fx", "FxAnchor_Fireflies", at(68, 206, -14, 0), Vector3.new(12, 6, 18))

V2.publish(ctx)
local walks = {
	{ "walkway to the prompt", Vector2.new(38, -13), Vector2.new(45, -13) },
	{ "prompt to the keeper", Vector2.new(45, -13), Vector2.new(50, -14) },
}
if not table.find(V2.WALK_DRESSED, "ShopStall") then
	table.insert(V2.WALK_DRESSED, "ShopStall")
end
return string.format("ShopStall built: %d models (%d scatter)\n%s", ctx.models, n, V2.summary("ShopStall", walks))
