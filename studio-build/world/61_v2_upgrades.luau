-- 61_v2_upgrades.luau (VoxelWars slice 5, phase two part B). Send to execute_luau (Edit) with 50_v2_lib.luau concatenated in front of it, or
-- with the lib already loaded into _G.VW_V2.
-- Rebuilds ServerStorage.MapV2.UpgradesStall from scratch. The zone keeps, as saved: NpcSpot (the keeper Bram at (50, 201.6, 24) facing -X),
-- PromptAnchor (44, 203, 24), CameraPoint_UpgradesStall, UpgradesFloor (40 x 32, x 40..80, z 8..40) and the `Coals` part (5 x 1 x 5 Neon at
-- (70, 204, 24)) inside its old `Forge` model, which stays only as the coals' container: ForgeBase, the four rims and the chimney go at run
-- time, so Forge_Hearth (origin (70, 201.5, 24): its pocket floor is 2.0 above the origin, at the coals' base) replaces them. The old
-- Counter, walls, roofs, Anvil model and UpgradesSign go too. No MapV2 child is named Forge, Anvil, Coals, NpcSpot, PromptAnchor,
-- UpgradesFloor or CameraPoint_UpgradesStall.
-- New: a smithy yard. A two-bay timber building stands at the back (east end, facing the walkway, yaw 270) with UPGRADES on its ridge (the
-- word has no back face, so it stands on the ridge of the building that backs it, not free in the open), the forge in front of it on the
-- coals, an anvil, a grindstone, weapon racks, barrels, sacks and a crate stack, lantern posts at the lane's mouth, planters, a little
-- planting, ground fog. The keeper's lane (x 40..53, z 21..27) and the line to the forge stay open. No tag, attribute, script or kept name.
local V2 = V2 or _G.VW_V2
assert(V2, "61_v2_upgrades: load 50_v2_lib first")

local ctx = V2.begin("UpgradesStall")
local FT = V2.FLOOR_TOP
local put, at = V2.put, V2.at
local rng = Random.new(6101)

local up = workspace.Map.UpgradesStall
local anchorPos = up.PromptAnchor.Position -- (44, 203, 24)
local keeperPos = up.NpcSpot.Position -- (50, 201.6, 24)
local coals = up.Forge.Coals -- the kept coals: (70, 204, 24)
assert((coals.Position - Vector3.new(70, 204, 24)).Magnitude < 0.01, "61_v2_upgrades: the coals moved")

-- The building at the back: wall box x 74.55..75.85, back at x 79.5, ridge at x 79.5. Bays at z 18 and 30 run z 12..36 centred on z 24.
local XO, YAW = 75, 270
local bayN, bayS = at(XO, FT, 18, YAW), at(XO, FT, 30, YAW)
put(ctx, "Smithy", "Building_Timber_A", "SmithyBay_North", bayN)
put(ctx, "Smithy", "Building_Timber_A", "SmithyBay_South", bayS)
put(ctx, "Smithy", "Building_Timber_End_L", "SmithyCheek_North", bayN)
put(ctx, "Smithy", "Building_Timber_End_R", "SmithyCheek_South", bayS)
put(ctx, "Words", "Word_UPGRADES", "UpgradesWord", at(XO + 4.5, FT + 15.2, 24, YAW))

-- The forge on the kept coals, the anvil toward the keeper (horn east), the grindstone and racks round the yard.
-- The group is not named Forge: the saved Forge model stays in the zone as the coals' container. The hearth's four post boxes are
-- 0.9 x 4.3 x 0.9 in the kit (the thin-solid rule is 1 stud), so the clone's boxes are raised to 1.0 on both thin axes.
local hearth = put(ctx, "Hearth", "Forge_Hearth", "ForgeHearth", at(70, 201.5, 24, 0))
for _, box in ipairs(hearth:GetChildren()) do
	if box:IsA("BasePart") and string.match(box.Name, "^Collision_%d+$") and box.Size.X < 1 and box.Size.Z < 1 then
		box.Size = Vector3.new(1, box.Size.Y, 1)
	end
end
put(ctx, "Tools", "Anvil", "ForgeAnvil", at(60.6, FT, 24, 0))
put(ctx, "Tools", "Grindstone", "ForgeGrindstone", at(63.2, FT, 17.2, 270))
put(ctx, "Tools", "Weapon_Rack", "UpgradeRack_North", at(52.4, FT, 14.6, 270))
put(ctx, "Tools", "Weapon_Rack", "UpgradeRack_South", at(52.4, FT, 33.4, 270))
put(ctx, "Goods", "Barrel", "SmithyBarrel_North", at(72.4, FT, 13.6, 0))
put(ctx, "Goods", "Barrel", "SmithyBarrel_South", at(72.4, FT, 34.4, 0))
put(ctx, "Goods", "Sack_Grain", "SmithySack_North", at(72.2, FT, 16.6, 20))
put(ctx, "Goods", "Sack_Grain", "SmithySack_South", at(72.2, FT, 31.4, 340))
put(ctx, "Goods", "Block_CrateStack", "SmithyCrates", at(65.5, FT, 37.8, 0))

-- The lane's mouth: lantern posts, planters a little back.
put(ctx, "Lights", "Lantern_Post_A", "LaneLamp_North", at(41.8, FT, 17.4, 0))
put(ctx, "Lights", "Lantern_Post_A", "LaneLamp_South", at(41.8, FT, 30.6, 0))
put(ctx, "Furniture", "Planter_Box", "FrontPlanter_North", at(46.8, FT, 18.2, 90))
put(ctx, "Furniture", "Planter_Box", "FrontPlanter_South", at(46.8, FT, 29.8, 90))
put(ctx, "Ground", "Carpet_Gold", "WelcomeCarpet", at(45.2, FT, 24.5, 90))

-- Scatter (non-solid): clear of the keeper (5), the prompt (4), the forge, the lane and every solid.
local circles = {
	{ keeperPos.X, keeperPos.Z, 5 }, { anchorPos.X, anchorPos.Z, 4 }, { 70, 24, 6.5 }, { 60.6, 24, 3 }, { 63.2, 17.2, 3 },
	{ 72.4, 13.6, 2 }, { 72.4, 34.4, 2 }, { 72.2, 16.6, 2 }, { 72.2, 31.4, 2 }, { 65.5, 37.8, 4.4 },
	{ 41.8, 17.4, 1.8 }, { 41.8, 30.6, 1.8 }, { 52.4, 14.6, 3 }, { 52.4, 33.4, 3 },
}
local rects = { { 40, 56, 21, 27 }, { 74, 80.5, 11.5, 36.5 }, { 45.5, 48.2, 16.5, 20 }, { 45.5, 48.2, 28, 31.5 } }
local avoid = V2.avoider(circles, rects)
local n = 0
n += V2.scatter(ctx, "Planting", "Grass_Tuft", "GrassYard", 6, { 41.5, 79, 9, 39.5 }, FT, avoid, rng)
n += V2.scatter(ctx, "Planting", "Leaves_Pile", "LeavesYard", 2, { 41.5, 79, 9, 39.5 }, FT, avoid, rng)
n += V2.scatter(ctx, "Planting", "Rock_Small", "RockSmall", 3, { 41.5, 79, 9, 39.5 }, FT, avoid, rng)
n += V2.scatter(ctx, "Planting", "Flowers_Asters", "FlowersYard", 1, { 41.5, 79, 9, 39.5 }, FT, avoid, rng)

V2.anchor(ctx, "Fx", "FxAnchor_GroundFog", at(60, 202.2, 24, 0), Vector3.new(28, 1.5, 22))

V2.publish(ctx)
local walks = {
	{ "walkway to the prompt", Vector2.new(38, 24), Vector2.new(44, 24) },
	{ "prompt to the keeper", Vector2.new(44, 24), Vector2.new(50, 24) },
	{ "keeper to the forge", Vector2.new(50, 24), Vector2.new(63, 24) },
}
if not table.find(V2.WALK_DRESSED, "UpgradesStall") then
	table.insert(V2.WALK_DRESSED, "UpgradesStall")
end
return string.format("UpgradesStall built: %d models (%d scatter)\n%s", ctx.models, n, V2.summary("UpgradesStall", walks))
