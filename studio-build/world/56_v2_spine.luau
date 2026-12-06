-- 56_v2_spine.luau (VoxelWars slice 5, phase two part A). Send to execute_luau (Edit) with 50_v2_lib.luau concatenated in front of it,
-- or with the lib already loaded into _G.VW_V2.
-- Rebuilds ServerStorage.MapV2.Spine from scratch. The spine keeps, as saved: SpineFloor (8 x 40, x -4..4, z -48..-8) and
-- CameraPoint_Spine. The old curbs, posts, edge strips, end caps and the two voxel lamps go at run time (all CanCollide false but the
-- floor). The spine is the bots' corridor to waypoint 12 (the 06-12 line runs down its centre), so everything solid here is nudged to
-- where it blocks the fewest straight waypoint walks and nothing stands on the floor: two lantern posts and two benches on the verges,
-- a signpost at the plaza end, bushes, and low planting (grass, flowers, leaf piles, pumpkins; no collision) along both edges. No tag,
-- attribute, script or kept name.
local V2 = V2 or _G.VW_V2
assert(V2, "56_v2_spine: load 50_v2_lib first")

local ctx = V2.begin("Spine")
local G = V2.GRASS_TOP
local put, at = V2.put, V2.at
local rng = Random.new(5601)
local wc = V2.walkContext()

local placed, notes, circles = {}, {}, {}
local function onFloor(x, z)
	return math.abs(x) < 5.4 or z < -48 or z > -7
end
-- mode "optional": a piece that would still block a bot walk loses its kit Collision box and stays decoration; "decor": it never has one
-- (the signpost's post is 0.6 thick, under the thin-solid rule).
local function solid(groupName, kit, name, x, z, e, shift, yaw, mode)
	local nx, nz, hits = V2.nudge(wc, x, z, e, shift, onFloor, placed)
	local m = put(ctx, groupName, kit, name, at(nx, G, nz, yaw or 0))
	local dropped = mode == "decor" or (mode == "optional" and hits > 0)
	if dropped then
		for _, c in ipairs(m:GetChildren()) do
			if c:IsA("BasePart") and string.match(c.Name, "^Collision_%d+$") then
				c:Destroy()
			end
		end
	end
	table.insert(notes, string.format("%s (%.1f, %.1f) moved %.1f, blocks %d%s", name, nx, nz, math.sqrt((nx - x) ^ 2 + (nz - z) ^ 2), dropped and 0 or hits, dropped and ", box dropped" or ""))
	table.insert(circles, { nx, nz, e + 1.2 })
	return nx, nz
end

solid("Lights", "Lantern_Post_A", "SpineLamp_West", -6.4, -27, 0.6, 4, 0)
solid("Lights", "Lantern_Post_A", "SpineLamp_East", 6.4, -27, 0.6, 4, 0)
solid("Seats", "Bench_Wood", "SpineBench_West", -8.6, -34, 2.6, 4, 90, "optional")
solid("Seats", "Bench_Wood", "SpineBench_East", 8.6, -31, 2.6, 4, 270, "optional")
solid("Signs", "Signpost", "SpineSignpost", 7.6, -11, 0.6, 3, 0, "decor")
for i, p in ipairs({ { -8.5, -44 }, { 8.5, -44 }, { -9, -12 }, { 9, -23 } }) do
	solid("Planting", "Bush_Round", "SpineBush_" .. i, p[1], p[2], 1.6, 3, i * 70, "optional")
end

local avoid = V2.avoider(circles, {})
local function verge(groupName, kit, prefix, count)
	local n = V2.scatter(ctx, groupName, kit, prefix .. "West", math.floor(count / 2), { -9.5, -4.6, -47, -9 }, G, avoid, rng)
	return n + V2.scatter(ctx, groupName, kit, prefix .. "East", count - math.floor(count / 2), { 4.6, 9.5, -47, -9 }, G, avoid, rng)
end
local n = 0
n += verge("Planting", "Grass_Tuft", "GrassSpine", 16)
n += verge("Planting", "Flowers_Asters", "FlowersSpine", 8)
n += verge("Planting", "Leaves_Pile", "LeavesSpine", 4)
n += verge("Planting", "Pumpkin_Small", "PumpkinSpine", 4)
n += verge("Planting", "Rock_Small", "RockSpine", 2)

V2.anchor(ctx, "Fx", "FxAnchor_GroundFog", at(0, 201.9, -28, 0), Vector3.new(12, 1.5, 34))

V2.publish(ctx)
local walks = { { "plaza to the leaderboard row", Vector2.new(0, -6), Vector2.new(0, -50) } }
local res = V2.verify("Spine", walks)
return string.format("Spine built: %d models (%d scatter)\n%s\n%s", ctx.models, n, table.concat(notes, "\n"), res:match('"issues":%b[]') .. " | tris " .. res:match('"tris":(%d+)') .. " | parts " .. res:match('"parts":(%d+)') .. " | lights " .. res:match('"lights":(%d+)') .. " | " .. res:match('"botWalks":%b{}') .. " | " .. res:match('"overlapsOtherZones":%b{}'))
