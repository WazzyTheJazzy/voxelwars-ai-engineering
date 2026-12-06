assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-94-build-trail-fences.luau (world-builder, giant-pumpkin v2 drop 4 follow-up 125 "trail fences", decision 25; Edit via execute_luau)
-- Report 122 #1: the Prize goal's Trail (PathfindingService, radius 2, height 5, no jump) cut Patch2's side fence, the patch front fences and the 1.4-stud pocket between a gate's GatePosts and the
-- patch's lantern post, because the planner does not register thin things (a 1 x 1 post, a 1-stud fence) and cuts corners and slots by up to a stud (d5-33..d5-46). Invisible, collidable blockers (CanCollide true,
-- CanQuery false, Transparency 1, SmoothPlastic, no tag, anchored) fill the places no player body passes today, in as few unions as sensible:
--   FairPaths.TrailFence_North / TrailFence_South   one UnionOperation (PreciseConvexDecomposition) per row, 14 plan boxes each, y 0..10, the south row the north row mirrored in z:
--       per patch (cx -44, 0, 44):  gate ends  x cx+6..cx+10 and cx-10..cx-6, z -49..-45.5 (the gate post, the 1-stud slot, the lantern post and 0.5 stud past it; the 12-stud gate opening stays open)
--                                   slabs      x cx+6..cx+18 and cx-18..cx-6, z -51..-49 (2 studs behind each front fence, between the gate and the side fence; the aisle x cx-4..cx+4 stays open)
--       row ends: x -65..-61 and 61..65, z -51..-47 (the outer corners at the west end of Patch1 / Patch4 and the east end of Patch3 / Patch6)
--   FestivalField.TrailFence_PrizeBoardPost         one Part 3 x 10 x 3 round PrizeRaceBoard.Posts' south post (x 98.25..101.25, z -122.5..-119.5): 14 of the 126 required legs clip that post
-- The two unions are kept out of Workspace.Map.Patches (269 of its 270-part cap in d4-40) and carry no D4 attribute (they are outside the field: undo is d4-95). The guard is a field piece, so it is a D4 unit like every
-- Drop 4 field piece (attribute D4 true): d4-90's undo stages it in Drop4Stage.New, apply installs it again, finalize strips the mark. d4-95 removes all three either way.
-- Undo: world/d4-95-undo-trail-fences.luau. Part count: Map +3 (824 -> 827 pre-opening). Nothing else is written. Re-running is refused if a blocker exists.
local CS = game:GetService("CollectionService")
local MAP = workspace:WaitForChild("Map")
local FAIR = MAP:WaitForChild("FairPaths")
local FIELD = MAP:WaitForChild("FestivalField")
local CX = { -44, 0, 44 }
local Y0, Y1 = 0, 10 -- 10 tall: a player (jump apex about 6.4 studs over the walk, feet at y 7.4) can never land on top of one, and a phone's auto-jump reads it as a wall
local NOTE = "world-builder follow-up 125 (decision 25): invisible Trail blocker; built by world/d4-94-build-trail-fences.luau, undone by world/d4-95-undo-trail-fences.luau"

for _, parent in { FAIR, FIELD } do
	for _, name in { "TrailFence_North", "TrailFence_South", "TrailFence_PrizeBoardPost" } do
		assert(not parent:FindFirstChild(name), `{name} already exists under {parent:GetFullName()}: run d4-95 first`)
	end
end
local function partsIn(root: Instance): number
	local n = if root:IsA("BasePart") then 1 else 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end
local before = partsIn(MAP)

local north: { { number } } = {}
for _, cx in CX do
	table.insert(north, { cx + 6, -49, cx + 10, -45.5 })
	table.insert(north, { cx - 10, -49, cx - 6, -45.5 })
	table.insert(north, { cx + 6, -51, cx + 18, -49 })
	table.insert(north, { cx - 18, -51, cx - 6, -49 })
end
table.insert(north, { -65, -51, -61, -47 })
table.insert(north, { 61, -51, 65, -47 })
local south: { { number } } = {}
for _, b in north do
	table.insert(south, { b[1], -b[4], b[3], -b[2] })
end
assert(#north == 14 and #south == 14, "14 boxes a row")

local tmp = Instance.new("Folder")
tmp.Name = "D5Temp"
tmp.Parent = workspace
local function unionOf(boxes: { { number } }): BasePart
	local ps: { Part } = {}
	for i, b in boxes do
		local p = Instance.new("Part")
		p.Name = "TrailFenceBox" .. i
		p.Anchored = true
		p.Size = Vector3.new(b[3] - b[1], Y1 - Y0, b[4] - b[2])
		p.CFrame = CFrame.new((b[1] + b[3]) / 2, (Y0 + Y1) / 2, (b[2] + b[4]) / 2)
		p.Parent = tmp
		ps[i] = p
	end
	local first = table.remove(ps, 1) :: Part
	local u = first:UnionAsync(ps, Enum.CollisionFidelity.PreciseConvexDecomposition, Enum.RenderFidelity.Precise)
	first:Destroy()
	for _, p in ps do
		p:Destroy()
	end
	return u
end
local function finish(p: BasePart, name: string, parent: Instance)
	p.Name = name
	p.Anchored = true
	p.CanCollide = true
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	p.Material = Enum.Material.SmoothPlastic
	p:SetAttribute("Note", NOTE)
	p.Parent = parent
end

local made: { BasePart } = {}
local ok, err = pcall(function()
	local n = unionOf(north)
	finish(n, "TrailFence_North", FAIR)
	table.insert(made, n)
	local s = unionOf(south)
	finish(s, "TrailFence_South", FAIR)
	table.insert(made, s)
	local g = Instance.new("Part")
	g.Size = Vector3.new(3, Y1 - Y0, 3)
	g.CFrame = CFrame.new(99.75, (Y0 + Y1) / 2, -121)
	g:SetAttribute("D4", true)
	finish(g, "TrailFence_PrizeBoardPost", FIELD)
	table.insert(made, g)
	task.wait() -- a UnionOperation's CollisionFidelity applies after the script yields
	task.wait()
end)
tmp:Destroy()
if not ok then
	for _, p in made do
		p:Destroy()
	end
	error("build failed and rolled back: " .. tostring(err))
end

local out = {}
for _, p in made do
	assert(p.Anchored and p.CanCollide and not p.CanQuery and not p.CanTouch and p.Transparency == 1 and p.Material == Enum.Material.SmoothPlastic, p.Name .. ": a property did not take")
	assert(#CS:GetTags(p) == 0, p.Name .. ": a tag")
	assert(p:GetAttribute("D4") == (if p == made[3] then true else nil), p.Name .. ": D4 attribute is wrong (only the guard is a D4 unit)")
	if p:IsA("UnionOperation") then
		assert(p.CollisionFidelity == Enum.CollisionFidelity.PreciseConvexDecomposition, p.Name .. ": CollisionFidelity " .. p.CollisionFidelity.Name)
	end
	table.insert(out, string.format("%s: %s under %s, size (%.2f, %.2f, %.2f) at (%.2f, %.2f, %.2f), anchored, CanCollide true, CanQuery false, CanTouch false, Transparency 1, %s, no tag%s", p.Name, p.ClassName, p.Parent.Name, p.Size.X, p.Size.Y, p.Size.Z, p.Position.X, p.Position.Y, p.Position.Z, p.Material.Name, if p:IsA("UnionOperation") then ", " .. p.CollisionFidelity.Name else ""))
end
local after = partsIn(MAP)
assert(after == before + 3, `Map parts {before} -> {after}, expected +3`)
table.insert(out, `Map BaseParts {before} -> {after}; FairPaths {partsIn(FAIR)} (cap 35), FestivalField {partsIn(FIELD)} (cap 75)`)
-- what already stands round the guard
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Exclude
op.FilterDescendantsInstances = { made[3] }
op.RespectCanCollide = false
local near = {}
for _, p in workspace:GetPartBoundsInBox(CFrame.new(99.75, 3, -121), Vector3.new(5, 10, 5), op) do
	if p ~= workspace.Terrain then
		table.insert(near, `{(p:GetFullName():gsub("^Workspace%.Map%.", ""))} (cc {tostring(p.CanCollide)})`)
	end
end
table.sort(near)
table.insert(out, "round the guard (5 x 10 x 5): " .. (if #near == 0 then "nothing" else table.concat(near, ", ")))
return table.concat(out, "\n")
