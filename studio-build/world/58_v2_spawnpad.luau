-- 58_v2_spawnpad.luau (VoxelWars slice 5, phase two part A). Send to execute_luau (Edit) with 50_v2_lib.luau concatenated in front of it,
-- or with the lib already loaded into _G.VW_V2. Run AFTER 51_v2_plaza: it reads MapV2.Plaza.ModeStatues so nothing stands on a plinth.
-- Rebuilds ServerStorage.MapV2.SpawnPad from scratch. The pad keeps, as saved: SpawnLocation (0, 201.6, 56), PadFloor (32 x 24, z 40..64)
-- and CameraPoint_SpawnPad. The old gold tile ring, bevels, trims, corner pieces, arrows, four voxel lamps and their cages go at run time
-- (all CanCollide false but the floor). The first view from the spawn, toward PLAY down the gold carpet, stays clear: the statue gallery
-- (Plaza) flanks it, so here only: two lantern posts between the statue rows, two braziers and two pillars with gold banners behind and
-- beside the spawn, two planters, stepping stones onto the south strips, two small yellow trees at the back, low planting. The bots'
-- waypoint lines stop at z 52, so nothing at z 56 or beyond touches one; the pieces north of that are nudged. No tag, attribute, script or
-- kept name.
local V2 = V2 or _G.VW_V2
assert(V2, "58_v2_spawnpad: load 50_v2_lib first")

local ctx = V2.begin("SpawnPad")
local FT, G = V2.FLOOR_TOP, V2.GRASS_TOP
local put, at = V2.put, V2.at
local rng = Random.new(5801)
local wc = V2.walkContext()

-- The statues Plaza filed: their boxes are 5.2 squares (every solid keeps 1.4 studs off them).
local circles, placed, notes = {}, {}, {}
local statues = game:GetService("ServerStorage"):FindFirstChild("MapV2") and game.ServerStorage.MapV2:FindFirstChild("Plaza") and game.ServerStorage.MapV2.Plaza:FindFirstChild("ModeStatues")
assert(statues, "58_v2_spawnpad: run 51_v2_plaza first (MapV2.Plaza.ModeStatues)")
for _, m in ipairs(statues:GetChildren()) do
	local p = m:GetPivot().Position
	table.insert(circles, { p.X, p.Z, 4.6 })
	table.insert(placed, { p.X, p.Z, 2.6 })
end
local function padSpot(x, z) -- true where a solid must not stand: off the pad's floor, on the carpet lane or the spawn tile
	return z < 40.6 or z > 64.4 or math.abs(x) > 15.6 or (math.abs(x) < 4.5 and z < 61) or (math.abs(x) < 4.6 and z > 51.4 and z < 60.6)
end
local function solid(groupName, kit, name, x, z, e, shift, yaw, y, mode, avoid)
	local nx, nz, hits = V2.nudge(wc, x, z, e, shift, avoid or padSpot, placed)
	local m = put(ctx, groupName, kit, name, at(nx, y or FT, nz, yaw or 0))
	local dropped = mode == "optional" and hits > 0
	if dropped then
		for _, c in ipairs(m:GetChildren()) do
			if c:IsA("BasePart") and string.match(c.Name, "^Collision_%d+$") then
				c:Destroy()
			end
		end
	end
	table.insert(notes, string.format("%s (%.1f, %.1f) moved %.1f, blocks %d%s", name, nx, nz, math.sqrt((nx - x) ^ 2 + (nz - z) ^ 2), dropped and 0 or hits, dropped and ", box dropped" or ""))
	table.insert(circles, { nx, nz, e + 1.2 })
end

solid("Lights", "Lantern_Post_A", "PadLamp_West", -15.2, 45, 0.6, 3, 0, FT, "optional")
solid("Lights", "Lantern_Post_A", "PadLamp_East", 15.2, 45, 0.6, 3, 0, FT, "optional")
solid("Lights", "Brazier_A", "PadBrazier_West", -11.5, 63.3, 1.6, 1, 0, FT)
solid("Lights", "Brazier_A", "PadBrazier_East", 11.5, 63.3, 1.6, 1, 0, FT)
solid("Furniture", "Planter_Box", "PadPlanter_West", -14.6, 42.4, 2.2, 2, 90, FT, "optional")
solid("Furniture", "Planter_Box", "PadPlanter_East", 14.6, 42.4, 2.2, 2, 90, FT, "optional")

-- Pillars with gold banners on their north faces, just past the pad's south edge (grass, y 201.0): seen from the plaza and the lanes.
for _, side in ipairs({ -1, 1 }) do
	local px = side * 15
	put(ctx, "Banners", "Pillar_Stone", side < 0 and "BackPillar_West" or "BackPillar_East", at(px, G, 66, 0))
	put(ctx, "Banners", "Banner_Gold", side < 0 and "BackBanner_West" or "BackBanner_East", at(px, G + 0.4, 64.3, 180))
	table.insert(circles, { px, 66, 2.8 })
end
put(ctx, "Trees", "Tree_Small_Yellow", "BackTree_West", at(-8.5, G, 68.5, 0))
put(ctx, "Trees", "Tree_Small_Yellow", "BackTree_East", at(8.5, G, 68.5, 90))
table.insert(circles, { -8.5, 68.5, 2.8 })
table.insert(circles, { 8.5, 68.5, 2.8 })

-- Stepping stones on the south strips' lines (the Walkways slabs, top y 201.5): non-solid, pointing at the Locker lane and the crates.
put(ctx, "Paths", "Path_Stones", "StonesToLocker", at(-21, FT, 52, 90))
put(ctx, "Paths", "Path_Stones", "StonesToCrates", at(21, FT, 52, 90))

-- Low planting round the pad's edge and on the grass behind it; none on the carpet lane, the spawn tile or a solid.
local avoid = V2.avoider(circles, { { -4.8, 4.8, 40, 64 } })
local n = 0
n += V2.scatter(ctx, "Planting", "Grass_Tuft", "GrassPadSides", 8, { -15.8, 15.8, 40.5, 63.5 }, FT, avoid, rng)
n += V2.scatter(ctx, "Planting", "Grass_Tuft", "GrassBehind", 6, { -16, 16, 64.6, 70.5 }, G, avoid, rng)
n += V2.scatter(ctx, "Planting", "Flowers_Asters", "FlowersPad", 4, { -15.8, 15.8, 40.5, 63.5 }, FT, avoid, rng)
n += V2.scatter(ctx, "Planting", "Flowers_Asters", "FlowersBehind", 3, { -16, 16, 64.6, 70.5 }, G, avoid, rng)
n += V2.scatter(ctx, "Planting", "Leaves_Pile", "LeavesPad", 3, { -15.8, 15.8, 40.5, 63.5 }, FT, avoid, rng)
n += V2.scatter(ctx, "Planting", "Pumpkin_Small", "PumpkinPad", 3, { -16, 16, 62, 70.5 }, G, avoid, rng)

V2.anchor(ctx, "Fx", "FxAnchor_GroundFog", at(0, 201.9, 52, 0), Vector3.new(30, 1.5, 22))

V2.publish(ctx)
local walks = {
	{ "spawn to the carpet's far end", Vector2.new(0, 56), Vector2.new(0, 24) },
	{ "spawn west along the south strip", Vector2.new(0, 56), Vector2.new(-38, 52) },
	{ "spawn east along the south strip", Vector2.new(0, 56), Vector2.new(38, 52) },
}
local res = V2.verify("SpawnPad", walks)
return string.format("SpawnPad built: %d models (%d scatter)\n%s\n%s", ctx.models, n, table.concat(notes, "\n"), res:match('"issues":%b[]') .. " | tris " .. res:match('"tris":(%d+)') .. " | parts " .. res:match('"parts":(%d+)') .. " | lights " .. res:match('"lights":(%d+)') .. " | " .. res:match('"botWalks":%b{}') .. " | " .. res:match('"overlapsOtherZones":%b{}') .. " | " .. res:match('"walks":%b{}'))
