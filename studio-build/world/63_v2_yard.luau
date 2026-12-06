-- 63_v2_yard.luau (VoxelWars slice 5, phase two part B). Send to execute_luau (Edit) with 50_v2_lib.luau concatenated in front of it, or with
-- the lib already loaded into _G.VW_V2.
-- Rebuilds ServerStorage.MapV2.TrainingYard from scratch. The zone keeps, as saved: Dummy_1..4 (Models, attribute TrainingDummy, at
-- (52, -62), (68, -62), (52, -48), (68, -48): the yard's two dummy rows), YardFloor (40 x 36, x 40..80, z -72..-36) and
-- CameraPoint_TrainingYard. The old fences, gate posts and beam (GatePostN/S, GateBeam), hay, target stands and the sign go at run time.
-- TrainingService builds the Training gate AFTER HubDress (Main: HubDress.Run, then LobbyService.Init ... TrainingService.Init, which
-- spawns buildGate): a Model "TrainingGate" parented to Workspace.Map.TrainingYard, facing -X at (75, 201.5, -55): Log pillars at z -61 and
-- -49 (3 studs square, 12 tall), a Planks lintel row z -62.5..-47.5 at y 13.5, a 18 x 5 x 0.6 sign at y 17.5 (z -64..-46), a prompt
-- anchor at (75, 204.5, -55) with range 16. So its footprint is x 73.5..76.5, z -64..-46, up to y 220, and its approach is the lane
-- z -61..-49 from the dummy rows' middle toward +X. Nothing here stands in x 56..80, z -64..-46 except the east fence and hay BEHIND it
-- (x >= 77.4). No MapV2 child is named Dummy_n, YardFloor, CameraPoint_TrainingYard or TrainingGate.
-- New: a timber entrance arch on the west side (the old gate posts' gap, z -49..-37) with TRAINING over it, stone pillars either side,
-- a fence round the yard (corner posts, runs stretched to fit), four archery targets and a rack along the north fence, two training
-- posts, hay, lantern posts at the entrance and planting. The entrance lane (z -46..-40 to x 57, then to the middle lane) stays open.
-- No tag, attribute, script or kept name.
local V2 = V2 or _G.VW_V2
assert(V2, "63_v2_yard: load 50_v2_lib first")

local ctx = V2.begin("TrainingYard")
local FT = V2.FLOOR_TOP
local put, at = V2.put, V2.at
local rng = Random.new(6301)

local yard = workspace.Map.TrainingYard
assert(yard:FindFirstChild("Dummy_1") and yard.Dummy_4:GetAttribute("TrainingDummy") == true, "63_v2_yard: the dummies moved")

-- The arch on the entrance (x 40.5, front to -X, opening 7.6 wide on z -43) with stone pillars at +-7.8 and TRAINING 0.6 behind its plane,
-- above the pillars. A pillar at z -35.2 stands just past the floor's south edge (z -36), on the island's grass.
put(ctx, "Gate", "Arch_Timber", "YardArch", at(40.5, FT, -43, 270))
put(ctx, "Gate", "Pillar_Stone", "ArchPillar_North", at(40.5, FT, -50.8, 0))
put(ctx, "Gate", "Pillar_Stone", "ArchPillar_South", at(40.5, V2.GRASS_TOP, -35.2, 0))
put(ctx, "Words", "Word_TRAINING", "TrainingWord", at(41.1, FT + 12.3, -43, 270))

-- The fence: corner posts, then runs of Fence_Timber (8.8 wide; the east run is stretched to 10.5 to fit the 31.6 between its posts).
put(ctx, "Fence", "Building_Timber_Corner", "CornerPost_NorthWest", at(41.1, FT, -71, 0))
put(ctx, "Fence", "Building_Timber_Corner", "CornerPost_NorthEast", at(78.9, FT, -71, 0))
put(ctx, "Fence", "Building_Timber_Corner", "CornerPost_SouthEast", at(78.9, FT, -37.2, 0))
for i, x in ipairs({ 46.6, 55.4, 64.2, 73.0 }) do
	put(ctx, "Fence", "Fence_Timber", "NorthFence_" .. i, at(x, FT, -71, 0), { thicken = 1 })
end
for i, x in ipairs({ 46.4, 55.2, 64.0, 72.8 }) do
	put(ctx, "Fence", "Fence_Timber", "SouthFence_" .. i, at(x, FT, -37.2, 180), { thicken = 1 })
end
for i, z in ipairs({ -65.5, -56.7 }) do
	put(ctx, "Fence", "Fence_Timber", "WestFence_" .. i, at(40.5, FT, z, 90), { thicken = 1 })
end
for i, z in ipairs({ -64.6, -54.1, -43.6 }) do
	local run = put(ctx, "Fence", "Fence_Timber", "EastFence_" .. i, at(79.4, FT, z, 270), { thicken = 1 })
	V2.scaleTo(run, 1.197)
end

-- Along the north fence, facing the dummies: four targets and a rack between the middle two.
for i, x in ipairs({ 47.5, 55, 65, 72.5 }) do
	put(ctx, "Training", "Target_Archery", "FenceTarget_" .. i, at(x, FT, -68.9, 0))
end
put(ctx, "Training", "Weapon_Rack", "YardRack", at(60, FT, -69.6, 0))
put(ctx, "Training", "Training_Post", "YardPost_West", at(44.5, FT, -65.5, 20))
put(ctx, "Training", "Training_Post", "YardPost_East", at(76.5, FT, -68, 340))

-- Hay behind the gate against the east fence (not in the gate's footprint, x 73.5..76.5), and along the north fence's corners.
for i, z in ipairs({ -44.8, -40.6 }) do
	put(ctx, "Hay", "Hay_Bale", "YardHay_" .. i, at(77.4, FT, z, 90 + (i % 2) * 3))
end
put(ctx, "Hay", "Hay_Bale", "YardHay_3", at(43.5, FT, -68.2, 0))
put(ctx, "Hay", "Hay_Bale", "YardHay_4", at(47.9, FT, -66.6, 4))

-- Lantern posts just inside the arch's pillars.
put(ctx, "Lights", "Lantern_Post_A", "EntranceLamp_North", at(43.2, FT, -53.8, 0))
put(ctx, "Lights", "Lantern_Post_A", "EntranceLamp_South", at(43.2, FT, -38.6, 0))

-- Scatter (non-solid): not in the lanes (z -61..-37 from x 40 to 80), not on a solid, not within the dummies' bases.
local circles = { { 44.5, -65.5, 2.6 }, { 76.5, -68, 2.6 }, { 43.5, -68.2, 3 }, { 47.9, -66.6, 3 }, { 52, -62, 4 }, { 68, -62, 4 } }
local rects = { { 40, 80, -62.5, -36 }, { 40, 80, -72, -66.6 } }
local avoid = V2.avoider(circles, rects)
local n = 0
n += V2.scatter(ctx, "Planting", "Grass_Tuft", "GrassYard", 5, { 41, 79, -66.6, -62.5 }, FT, avoid, rng)
n += V2.scatter(ctx, "Planting", "Rock_Small", "RockSmall", 2, { 41, 79, -66.6, -62.5 }, FT, avoid, rng)
n += V2.scatter(ctx, "Planting", "Leaves_Pile", "LeavesYard", 2, { 41, 79, -66.6, -62.5 }, FT, avoid, rng)

V2.publish(ctx)
local walks = {
	{ "entrance to the middle of the yard", Vector2.new(46, -43), Vector2.new(57, -43) },
	{ "yard to the gate lane", Vector2.new(58, -46), Vector2.new(61, -55) },
	{ "gate lane", Vector2.new(61, -55), Vector2.new(71, -55) },
}
if not table.find(V2.WALK_DRESSED, "TrainingYard") then
	table.insert(V2.WALK_DRESSED, "TrainingYard")
end
return string.format("TrainingYard built: %d models (%d scatter)\n%s", ctx.models, n, V2.summary("TrainingYard", walks))
