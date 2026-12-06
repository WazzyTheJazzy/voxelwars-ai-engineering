-- 59_v2_leaderboard.luau (VoxelWars slice 5, phase two part A). Send to execute_luau (Edit) with 50_v2_lib.luau concatenated in front of it,
-- or with the lib already loaded into _G.VW_V2.
-- Rebuilds ServerStorage.MapV2.LeaderboardRow from scratch. The row keeps, as saved: the three Board_* Models (TopKills x -24, BestStreak
-- x 0, FastestWin x 24: screen, frame, title band, podium 8 x 3 x 8, plate, posts and the tagged StatueSlot at (x, 205, -56) where
-- LeaderboardService builds the #1 player's statue), CameraPoint_LeaderboardRow and RowFloor (80 x 24, z -72..-48). The old banner poles
-- and cloths, board lamps, floor trim and row corners go at run time (all CanCollide false). Nothing is placed in front of a board's face
-- (z -68, front +Z) or within 5 studs of a statue slot: lantern posts stand in the 3-stud gaps between the boards, pillars with banners
-- at the row's ends, braziers, benches facing the boards and planters along the front, two small yellow trees at the ends. No tag,
-- attribute, script or kept name.
local V2 = V2 or _G.VW_V2
assert(V2, "59_v2_leaderboard: load 50_v2_lib first")

local ctx = V2.begin("LeaderboardRow")
local FT = V2.FLOOR_TOP
local put, at = V2.put, V2.at
local rng = Random.new(5901)

local circles = {}
local function mark(x, z, r)
	table.insert(circles, { x, z, r })
end
for _, x in ipairs({ -24, 0, 24 }) do
	mark(x, -56, 6.5) -- the statue slot's column, and the podium
end

-- Lantern posts in the gaps between the boards (x +-12, 2 studs in front of the frames), braziers between the podiums.
put(ctx, "Lights", "Lantern_Post_A", "BoardLamp_West", at(-12, FT, -65.5, 0))
put(ctx, "Lights", "Lantern_Post_A", "BoardLamp_East", at(12, FT, -65.5, 0))
put(ctx, "Lights", "Brazier_A", "RowBrazier_West", at(-12, FT, -57.5, 0))
put(ctx, "Lights", "Brazier_A", "RowBrazier_East", at(12, FT, -57.5, 0))
mark(-12, -65.5, 1.6)
mark(12, -65.5, 1.6)
mark(-12, -57.5, 2.8)
mark(12, -57.5, 2.8)

-- Stone pillars with a gold banner on their south faces at the row's two ends, small yellow trees inside them.
for _, side in ipairs({ -1, 1 }) do
	local tag = side < 0 and "West" or "East"
	put(ctx, "Ends", "Pillar_Stone", "EndPillar_" .. tag, at(side * 38.2, FT, -70, 0))
	put(ctx, "Ends", "Banner_Gold", "EndBanner_" .. tag, at(side * 38.2, FT + 0.2, -68.4, 0))
	put(ctx, "Ends", "Tree_Small_Yellow", "EndTree_" .. tag, at(side * 35.6, FT, -51.5, side < 0 and 0 or 90))
	mark(side * 38.2, -70, 2.8)
	mark(side * 35.6, -51.5, 2.6)
end

-- Benches facing the boards (fronts to -Z), planters along the front edge.
for _, x in ipairs({ -24, 24 }) do
	put(ctx, "Furniture", "Bench_Wood", "ViewingBench_" .. (x < 0 and "West" or "East"), at(x, FT, -46.8, 180))
	mark(x, -46.8, 3)
end
for i, x in ipairs({ -33, -28.5, 28.5, 33 }) do
	put(ctx, "Furniture", "Planter_Box", "FrontPlanter_" .. i, at(x, FT, -49.3, 0))
	mark(x, -49.3, 2.6)
end

-- Low planting at the row's ends and along the front corners; none near a board, podium or statue slot.
local avoid = V2.avoider(circles, { { -35, 35, -70, -52 } })
local n = 0
n += V2.scatter(ctx, "Planting", "Grass_Tuft", "GrassRow", 10, { -39.5, 39.5, -71.4, -48.6 }, FT, avoid, rng)
n += V2.scatter(ctx, "Planting", "Flowers_Asters", "FlowersRow", 5, { -39.5, 39.5, -71.4, -48.6 }, FT, avoid, rng)
n += V2.scatter(ctx, "Planting", "Leaves_Pile", "LeavesRow", 3, { -39.5, 39.5, -71.4, -48.6 }, FT, avoid, rng)
n += V2.scatter(ctx, "Planting", "Pumpkin_Small", "PumpkinRow", 3, { -39.5, 39.5, -71.4, -48.6 }, FT, avoid, rng)

V2.anchor(ctx, "Fx", "FxAnchor_GroundFog", at(0, 201.9, -58, 0), Vector3.new(70, 1.5, 14))

V2.publish(ctx)
local walks = {
	{ "spine mouth to the middle plate", Vector2.new(0, -44), Vector2.new(0, -50) },
	{ "spine mouth to the west viewing spot", Vector2.new(0, -46), Vector2.new(-14, -50) },
	{ "spine mouth to the east viewing spot", Vector2.new(0, -46), Vector2.new(14, -50) },
}
local res = V2.verify("LeaderboardRow", walks)
return string.format("LeaderboardRow built: %d models (%d scatter)\n%s", ctx.models, n, res:match('"issues":%b[]') .. " | tris " .. res:match('"tris":(%d+)') .. " | parts " .. res:match('"parts":(%d+)') .. " | lights " .. res:match('"lights":(%d+)') .. " | " .. res:match('"botWalks":%b{}') .. " | " .. res:match('"overlapsOtherZones":%b{}') .. " | " .. res:match('"walks":%b{}'))
