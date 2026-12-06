-- 54_v2_library.luau (VoxelWars slice 5, phase two part A). Send to execute_luau (Edit) with 50_v2_lib.luau concatenated in front of it,
-- or with the lib already loaded into _G.VW_V2.
-- Rebuilds ServerStorage.MapV2.IndexLibrary from scratch. The library keeps, as saved: PromptAnchor (-44, 203, -56), CameraPoint_IndexLibrary,
-- LibraryFloor. The old walls, roof slabs, shelves, tables, stools, chandelier, rug and the flat INDEX sign go at run time (nothing in them
-- is read by a script; the old Lectern was a 2-stud solid at (-52, -56) with no prompt). The library floor meets the leaderboard row's floor
-- at x -40, so the door at x -42 opens onto the row's west end. New: an arch door with INDEX over it, stone pillars with hanging lanterns,
-- low timber fences, tall bookshelves round the north, west and south sides (front inward), two reading lecterns with candles, benches,
-- book stacks, two gold rugs and two lantern posts outside. No fire in the library. No tag, attribute, script or kept name.
local V2 = V2 or _G.VW_V2
assert(V2, "54_v2_library: load 50_v2_lib first")

local ctx = V2.begin("IndexLibrary")
local FT = V2.FLOOR_TOP
local put, at = V2.put, V2.at

-- East frontage at x -42, fronts to +X (yaw 90), door on the prompt's row z -56 (opening z -59.8..-52.2).
put(ctx, "Frontage", "Arch_Timber", "LibraryArch", at(-42, FT, -56, 90))
put(ctx, "Frontage", "Pillar_Stone", "DoorPillar_North", at(-42, FT, -63.8, 0))
put(ctx, "Frontage", "Pillar_Stone", "DoorPillar_South", at(-42, FT, -48.2, 0))
put(ctx, "Frontage", "Fence_Timber", "FrontFence_North", at(-42, FT, -68, 90), { thicken = 1 })
put(ctx, "Frontage", "Fence_Timber", "FrontFence_South", at(-42, FT, -44, 90), { thicken = 1 })
put(ctx, "Words", "Word_INDEX", "IndexWord", at(-40.9, FT + 12.2, -56, 90))
put(ctx, "Lights", "Lantern_Hanging_A", "DoorLantern_North", at(-40.4, FT, -63.8, 90))
put(ctx, "Lights", "Lantern_Hanging_A", "DoorLantern_South", at(-40.4, FT, -48.2, 90))
put(ctx, "Lights", "Lantern_Post_A", "ApproachLamp_North", at(-37.5, FT, -63, 0))
put(ctx, "Lights", "Lantern_Post_A", "ApproachLamp_South", at(-37.5, FT, -49, 0))

-- Shelves round three sides, fronts inward: north row (front +Z, yaw 0), west row (front +X, yaw 90), south row (front -Z, yaw 180); the north-west corner is left open (the island edge is there).
for i = 1, 5 do
	put(ctx, "Shelves", "Bookshelf_Tall", "NorthShelf_" .. i, at(-73.2 + (i - 1) * 6.3, FT, -71.1, 0))
	put(ctx, "Shelves", "Bookshelf_Tall", "WestShelf_" .. i, at(-79.1, FT, -68.4 + (i - 1) * 6.3, 90))
end
for i = 1, 4 do
	put(ctx, "Shelves", "Bookshelf_Tall", "SouthShelf_" .. i, at(-73.2 + (i - 1) * 6.3, FT, -41.9, 180))
end

-- The reading floor: two lecterns with a candle cluster on each, benches facing them, two gold rugs, book stacks.
put(ctx, "Furniture", "Carpet_Gold", "ReadingRug_1", at(-58, FT, -56, 90))
put(ctx, "Furniture", "Carpet_Gold", "ReadingRug_2", at(-68, FT, -56, 90))
put(ctx, "Furniture", "Lectern_Open", "Lectern_1", at(-60, FT, -56, 90))
put(ctx, "Furniture", "Lectern_Open", "Lectern_2", at(-70, FT, -56, 90))
put(ctx, "Furniture", "Candle_Cluster", "LecternCandles_1", at(-60, FT + 3.95, -56, 0))
put(ctx, "Furniture", "Candle_Cluster", "LecternCandles_2", at(-70, FT + 3.95, -56, 0))
put(ctx, "Furniture", "Bench_Wood", "ReadingBench_1", at(-56, FT, -50, 90))
put(ctx, "Furniture", "Bench_Wood", "ReadingBench_2", at(-56, FT, -62, 90))
put(ctx, "Furniture", "Bench_Wood", "ReadingBench_3", at(-66, FT, -50, 90))
put(ctx, "Furniture", "Bench_Wood", "ReadingBench_4", at(-66, FT, -62, 90))
for i, p in ipairs({ { -75, -64 }, { -75, -48 }, { -52, -68 }, { -52, -45 }, { -62, -45.6 }, { -62, -66.6 } }) do
	put(ctx, "Furniture", "Book_Stack", "BookStack_" .. i, at(p[1], FT, p[2], i * 53))
end

V2.publish(ctx)
local walks = {
	{ "row to the door", Vector2.new(-36, -56), Vector2.new(-44, -56) },
}
local res = V2.verify("IndexLibrary", walks)
return string.format("IndexLibrary built: %d models\n%s", ctx.models, res:match('"issues":%b[]') .. " | tris " .. res:match('"tris":(%d+)') .. " | parts " .. res:match('"parts":(%d+)') .. " | lights " .. res:match('"lights":(%d+)') .. " | " .. res:match('"botWalks":%b{}') .. " | " .. res:match('"clear":%b{}') .. " | " .. res:match('"overlapsOtherZones":%b{}'))
