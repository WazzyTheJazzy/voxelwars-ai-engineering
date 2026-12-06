-- 64_v2_island.luau (VoxelWars slice 5, phase two part B). Send to execute_luau (Edit) with 50_v2_lib.luau concatenated in front of it, or
-- with the lib already loaded into _G.VW_V2.
-- THE ONE WRITE TO Workspace.Map: Keep = true on the island's walkable top and its four invisible walls, because no HubDress rule keeps them:
--   HubIsland.GrassTop    160 x 2 x 144 at y 200 (top 201.0), the ground of the whole island outside the zone slabs. The floor rule keeps only
--                         slabs at most 1 stud thick, so a 2-thick top would be removed at run time and every player would fall.
--   HubIsland.EdgeWall_N  162 x 40 x 1 at z -72.5, EdgeWall_S at z 72.5, EdgeWall_E (1 x 40 x 146) at x 80.5, EdgeWall_W at x -80.5: the
--                         invisible CanCollide walls (Transparency 1) that keep players on the island. Nothing keeps them (no tag, no name).
-- Everything else of HubIsland is under the walking surface and goes at run time: Dirt, Stone1-3, HangingRock_1-8, EdgeKnob_1-12 (all
-- CanCollide, none standable: they hang below y 199), the 8 skirt steps, 26 root voxels and 23 grass tufts (non-colliding). CameraPoint_
-- HubIsland stays by its tag. The saved place keeps all of it; the Keep attribute is on the saved parts.
-- Rebuilds ServerStorage.MapV2.HubIsland from scratch: the island's underside as eight scaled hanging cliffs round the rim (Cliff_Hanging_A
-- and _C stretched to 1.8x, origins 0.4 up into GrassTop's 2-stud thickness, overhanging the rim by 5 studs as a ledge), one deep spur
-- under the middle (Cliff_Hanging_B), six rim rocks (Cliff_Edge_A) on the ledge outside the walls with their boxes taken off (nobody can
-- reach them), four hanging roots under the north and south ledges. Nothing here has a box: no cliff has one in the kit, and the rocks are
-- outside the invisible walls. No tag, attribute, script or kept name; no MapV2 child named GrassTop, EdgeWall_*, CameraPoint_HubIsland.
local V2 = V2 or _G.VW_V2
assert(V2, "64_v2_island: load 50_v2_lib first")

local island = workspace.Map.HubIsland
for _, name in ipairs({ "GrassTop", "EdgeWall_N", "EdgeWall_S", "EdgeWall_E", "EdgeWall_W" }) do
	local part = island:FindFirstChild(name)
	assert(part and part:IsA("BasePart"), "64_v2_island: no HubIsland." .. name)
	part:SetAttribute("Keep", true)
end

local ctx = V2.begin("HubIsland")
local put, at = V2.put, V2.at
local Y0 = 199.6 -- cliff origins: GrassTop's underside is 199.0, its top 201.0
local K = 1.8

local function cliff(group, kit, name, x, z, yaw, scale)
	local m = put(ctx, group, kit, name, at(x, Y0, z, yaw))
	V2.scaleTo(m, scale or K)
	return m
end

-- The rim: three along each of the north and south sides (z -+50), one each on the west and east (x -+58, turned a quarter), A and C
-- alternating so no two neighbours match, all stretched to 1.8x (A to 67 x 54 deep, C to 52 x 40 deep).
cliff("Rim", "Cliff_Hanging_A", "CliffNorth_West", -54, -50, 0)
cliff("Rim", "Cliff_Hanging_C", "CliffNorth_Middle", 0, -50, 180)
cliff("Rim", "Cliff_Hanging_A", "CliffNorth_East", 54, -50, 180)
cliff("Rim", "Cliff_Hanging_C", "CliffSouth_West", -54, 50, 0)
cliff("Rim", "Cliff_Hanging_A", "CliffSouth_Middle", 0, 50, 0)
cliff("Rim", "Cliff_Hanging_C", "CliffSouth_East", 54, 50, 180)
cliff("Rim", "Cliff_Hanging_A", "CliffWest", -58, 0, 90)
cliff("Rim", "Cliff_Hanging_A", "CliffEast", 58, 0, 270)
cliff("Spur", "Cliff_Hanging_B", "CliffSpur", 0, 0, 0, 1.9)

-- Rim rocks on the ledge outside the invisible walls (wall faces at +-72.5 / +-80.5), their fronts to the void. The kit's one box each is
-- taken off: nobody can stand there.
local rocks = {
	{ "RimRock_NorthWest", -34, -75.4, 180 }, { "RimRock_NorthEast", 34, -75.4, 180 },
	{ "RimRock_SouthWest", -34, 75.4, 0 }, { "RimRock_SouthEast", 34, 75.4, 0 },
	{ "RimRock_West", -83.4, 0, 270 }, { "RimRock_East", 83.4, 0, 90 },
}
for _, r in ipairs(rocks) do
	local m = put(ctx, "Ledge", "Cliff_Edge_A", r[1], at(r[2], Y0 + 0.4, r[3], r[4]))
	V2.stripBoxes(m)
end

-- Roots hanging off the north and south ledges.
for i, x in ipairs({ -14, 14 }) do
	V2.scaleTo(put(ctx, "Roots", "Roots_Hanging", "RootsNorth_" .. i, at(x, Y0, -78.2, 0)), 1.5)
	V2.scaleTo(put(ctx, "Roots", "Roots_Hanging", "RootsSouth_" .. i, at(x, Y0, 78.2, 180)), 1.5)
end

V2.publish(ctx)
if not table.find(V2.WALK_DRESSED, "HubIsland") then
	table.insert(V2.WALK_DRESSED, "HubIsland")
end
return string.format("HubIsland built: %d models\n%s", ctx.models, V2.summary("HubIsland", {}))
