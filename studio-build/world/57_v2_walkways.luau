-- 57_v2_walkways.luau (VoxelWars slice 5, phase two part A). Send to execute_luau (Edit) with 50_v2_lib.luau concatenated in front of it,
-- or with the lib already loaded into _G.VW_V2.
-- Rebuilds ServerStorage.MapV2.Walkways from scratch. The walkways keep, as saved: their four floor slabs West, East, SouthWest, SouthEast
-- (HubDress's Floors rule: 8 to 84 long, 0.5 thick, all top 201.5) and CameraPoint_Walkways, so no MapV2 child may be named East, West,
-- SouthWest or SouthEast. The old curbs, 26 curb posts, edge strips, 8 lamp bases and 8 voxel lamps go at run time (all CanCollide false).
-- The strips are the bots' roads (the 08-09 line runs down the East strip, 10-11 across the south), so every solid is nudged to where it
-- blocks the fewest straight waypoint walks, stays off the strips' walking lines, and a piece that would still block one loses its kit box:
-- lantern posts at the strips' edges (west end by the hall door, the East strip's west edge, the two south strips' north edges),
-- planters and benches on the verges, and low planting (no collision). No tag, attribute, script or kept name.
local V2 = V2 or _G.VW_V2
assert(V2, "57_v2_walkways: load 50_v2_lib first")

local ctx = V2.begin("Walkways")
local FT, G = V2.FLOOR_TOP, V2.GRASS_TOP
local put, at = V2.put, V2.at
local rng = Random.new(5701)
local wc = V2.walkContext()

-- Where a solid must not stand: on the middle of a strip (its walking line), 1.2 studs in from the strip's edge.
local strips = { { -40, -24, 4, 12 }, { 24, 40, -48, 36 }, { -40, -16, 48, 56 }, { 16, 40, 48, 56 } }
local function walkLine(x, z)
	for _, s in ipairs(strips) do
		if x > s[1] + 1.2 and x < s[2] - 1.2 and z > s[3] + 1.2 and z < s[4] - 1.2 then
			return true
		end
	end
	return false
end
local placed, notes, circles = {}, {}, {}
local function solid(groupName, kit, name, x, z, e, shift, yaw, y, mode)
	local nx, nz, hits = V2.nudge(wc, x, z, e, shift, walkLine, placed)
	local m = put(ctx, groupName, kit, name, at(nx, y, nz, yaw or 0))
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

-- Lantern posts: both edges of the west strip by the hall door, three on the East strip's west side, one on each south strip's north edge.
solid("Lights", "Lantern_Post_A", "WestLamp_North", -33, 2.4, 0.6, 3, 0, G)
solid("Lights", "Lantern_Post_A", "WestLamp_South", -33, 13.6, 0.6, 3, 0, G)
solid("Lights", "Lantern_Post_A", "EastLamp_1", 24.8, -38, 0.6, 3, 0, FT)
solid("Lights", "Lantern_Post_A", "EastLamp_2", 24.8, 12, 0.6, 8, 0, FT, "optional")
solid("Lights", "Lantern_Post_A", "EastLamp_3", 24.8, 28, 0.6, 3, 0, FT)
solid("Lights", "Lantern_Post_A", "SouthWestLamp", -35, 46.4, 0.6, 3, 0, G, "optional")
solid("Lights", "Lantern_Post_A", "SouthEastLamp", 33, 46.4, 0.6, 3, 0, G, "optional")
-- Planters at the west door and along the East strip's north verge, benches facing the East strip.
solid("Furniture", "Planter_Box", "WestPlanter_North", -37.5, 1.8, 2.2, 3, 0, G, "optional")
solid("Furniture", "Planter_Box", "WestPlanter_South", -37.5, 14.2, 2.2, 3, 180, G, "optional")
solid("Furniture", "Planter_Box", "EastPlanter_1", 22.6, -44, 2.2, 3, 90, G, "optional")
solid("Furniture", "Planter_Box", "EastPlanter_2", 22.6, -32, 2.2, 3, 90, G, "optional")
solid("Furniture", "Bench_Wood", "EastBench_1", 22.4, -24, 2.6, 3, 90, G, "optional")
solid("Furniture", "Bench_Wood", "EastBench_2", 22.4, -12, 2.6, 3, 90, G, "optional")

local avoid = V2.avoider(circles, {})
local n = 0
local verges = {
	{ "West", { -39, -25, -1.5, 3 } }, { "West2", { -39, -25, 13, 17.5 } }, { "East", { 19.5, 23.5, -47, -9 } },
	{ "SouthWest", { -39, -17, 44.5, 47.2 } }, { "SouthWest2", { -39, -17, 56.8, 59.5 } },
	{ "SouthEast", { 17, 39, 44.5, 47.2 } }, { "SouthEast2", { 17, 39, 56.8, 59.5 } },
}
for _, v in ipairs(verges) do
	n += V2.scatter(ctx, "Planting", "Grass_Tuft", "Grass" .. v[1], 2, v[2], G, avoid, rng)
	n += V2.scatter(ctx, "Planting", "Flowers_Asters", "Flowers" .. v[1], 1, v[2], G, avoid, rng)
end
n += V2.scatter(ctx, "Planting", "Grass_Tuft", "GrassEastLong", 4, { 19.5, 23.5, -47, -9 }, G, avoid, rng)
n += V2.scatter(ctx, "Planting", "Leaves_Pile", "LeavesWalkways", 4, { 19.5, 23.5, -47, -9 }, G, avoid, rng)
n += V2.scatter(ctx, "Planting", "Pumpkin_Small", "PumpkinWalkways", 4, { 19.5, 23.5, -47, -9 }, G, avoid, rng)

V2.publish(ctx)
local walks = {
	{ "west strip to the hall door", Vector2.new(-24, 8), Vector2.new(-40, 8) },
	{ "east strip end to end", Vector2.new(32, -46), Vector2.new(32, 34) },
	{ "south strips end to end", Vector2.new(-38, 52), Vector2.new(38, 52) },
}
local res = V2.verify("Walkways", walks)
return string.format("Walkways built: %d models (%d scatter)\n%s\n%s", ctx.models, n, table.concat(notes, "\n"), res:match('"issues":%b[]') .. " | tris " .. res:match('"tris":(%d+)') .. " | parts " .. res:match('"parts":(%d+)') .. " | lights " .. res:match('"lights":(%d+)') .. " | " .. res:match('"botWalks":%b{}') .. " | " .. res:match('"overlapsOtherZones":%b{}'))
