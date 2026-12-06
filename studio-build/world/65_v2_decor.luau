-- 65_v2_decor.luau (VoxelWars slice 5, phase two part B). Send to execute_luau (Edit) with 50_v2_lib.luau concatenated in front of it, or with
-- the lib already loaded into _G.VW_V2.
-- Rebuilds ServerStorage.MapV2.Decor from scratch. Decor (260 saved parts) is all decoration: ten AutumnTree_n (trunk 2 x 6 x 2 CanCollide,
-- canopy layers), ten Tree<n>_* canopy blobs, bushes, leaf piles, pumpkins and stems, rocks and the non-colliding edge fences (EdgeFence*,
-- PostCap_n). No script, remote or harness reads any of it by name (script_grep "Decor" finds only the Dress zone list and the harness's
-- zone list); the ten trunks are its only CanCollide parts. CameraPoint_Decor stays by its tag; everything else goes at run time. The
-- falling-leaf effect finds the NEW trees' *_CanopyLow meshes by name, so the old AutumnTree canopies are not missed.
-- New: framing trees where the old ones stood and the new zones left room: the east edge (between the yard and the shop, between the shop
-- and the smithy, the south-east corner) and the west edge between the hall and the Locker; bushes at their feet, rocks, leaf piles and
-- grass. Each trunk is nudged (V2.nudge, up to 3 studs) to where it blocks the fewest of the bots' straight waypoint walks. Bush and rock
-- boxes are taken off (edge planting nobody should snag on); the trees keep the kit's trunk box. No tag, attribute, script or kept name.
local V2 = V2 or _G.VW_V2
assert(V2, "65_v2_decor: load 50_v2_lib first")

local ctx = V2.begin("Decor")
local put, at = V2.put, V2.at
local rng = Random.new(6501)

-- The standing height: the top of the slab or grass under (x, z), tested against the walkable slabs only (not the old decoration, which
-- a ray would also hit).
local slabs = {}
for _, d in ipairs(workspace.Map:GetDescendants()) do
	if d:IsA("BasePart") and d.CanCollide and d.Size.Y <= 2 and d.Size.X >= 4 and d.Size.Z >= 4 and d.Position.Y > 199 and d.Position.Y < 202 then
		table.insert(slabs, d)
	end
end
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Include
rayParams.FilterDescendantsInstances = slabs
local function groundY(x, z)
	local hit = workspace:Raycast(Vector3.new(x, 240, z), Vector3.new(0, -60, 0), rayParams)
	return hit and hit.Position.Y or V2.GRASS_TOP
end

local wc = V2.walkContext()
local placed = {}
local trees = {
	{ "Tree_Large_Red", "TreeEast_Yard", 72, -29.5, 20 }, -- 10.3 from the yard's south-east corner post, so its canopy clears the post
	{ "Tree_Small_Yellow", "TreeEast_Gap", 74, 4, 150 },
	{ "Tree_Small_Yellow", "TreeEast_Corner", 78, 66, 60 }, -- 7.7 from the stage's east curtain pillar
	{ "Tree_Small_Yellow", "TreeWest_Walk", -32, -21, 200 }, -- where AutumnTree_8 stood: the one west spot part A's zones left free (the others hold the hall, library, garden and Locker trees)
}
local moved = {}
for _, t in ipairs(trees) do
	local x, z, blocks = V2.nudge(wc, t[3], t[4], 1.4, 3, nil, placed)
	table.insert(moved, string.format("%s (%.1f, %.1f) blocks %d", t[2], x, z, blocks))
	put(ctx, "Trees", t[1], t[2], at(x, groundY(x, z), z, t[5]))
end

-- Bushes at the trees' feet (boxes off), rocks and leaves, grass: round the same four spots.
local bushes = {
	{ "BushEast_Yard", 70.5, -35.4 }, { "BushEast_Gap", 70.2, 1.0 },
}
for _, b in ipairs(bushes) do
	V2.stripBoxes(put(ctx, "Planting", "Bush_Round", b[1], at(b[2], groundY(b[2], b[3]), b[3], rng:NextNumber(0, 360))))
end
local rocks = { { "RockEast_Corner", 77.5, 62.5 } }
for _, r in ipairs(rocks) do
	V2.stripBoxes(put(ctx, "Planting", "Rock_Medium", r[1], at(r[2], groundY(r[2], r[3]), r[3], rng:NextNumber(0, 360))))
end
local circles = { { 72, -29.5, 4 }, { 74, 4, 4 }, { 78, 66, 4 }, { -32, -21, 3 } }
local avoid = V2.avoider(circles, {})
local n = 0
for _, spot in ipairs({ { "East_Yard", 66, 79, -35.6, -28.4 }, { "East_Gap", 66, 79, 0.4, 7.6 }, { "East_Corner", 70, 79, 62, 71 }, { "West_Walk", -38, -27, -26, -16 } }) do
	local area = { spot[2], spot[3], spot[4], spot[5] }
	n += V2.scatter(ctx, "Planting", "Grass_Tuft", "Grass" .. spot[1], 1, area, V2.GRASS_TOP, avoid, rng)
	n += V2.scatter(ctx, "Planting", "Leaves_Pile", "Leaves" .. spot[1], 1, area, V2.GRASS_TOP, avoid, rng)
end

V2.publish(ctx)
if not table.find(V2.WALK_DRESSED, "Decor") then
	table.insert(V2.WALK_DRESSED, "Decor")
end
return string.format("Decor built: %d models (%d scatter)\nnudged: %s\n%s", ctx.models, n, table.concat(moved, "; "), V2.summary("Decor", {}))
