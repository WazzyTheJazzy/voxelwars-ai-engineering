assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-05-ray-tests.luau (world-builder, giant-pumpkin v2 drop 5 step 0: the world audit, report 120). READ-ONLY (Edit). Writes nothing, creates nothing.
-- Raycasts with an Include list of ONE piece at a time (so only that piece's own collision answers), as world/d4-77 does, for the pieces the open world bugs name:
--   #56  the Box gate unions of MorePatches.Plot7 / Plot8 / GlasshouseGarden (FarmGate.Posts, 12 x 5.5 x 0.5 across the whole gate line) and Near.FieldFences.Field_GatePosts_EastStubble:
--        a ray across the opening hits when the Box seals it. The field's own FarmGate.Posts (PreciseConvexDecomposition) and FieldArch are the controls.
--   the closed gate leaves: they must hit across the opening (they are the "closed" in "closed gate")
--   the Silo's Ladder and the Windmill's Door (what a player could try to climb or enter): solid or not
-- Also the collision of the Hub's Green_* decor and the Near hedges as the ENGINE reports it: GetPartBoundsInBox with a 1-stud box at the piece's middle, CollisionGroup default,
-- counting only the piece itself (the OverlapParams include list names it).
local map = workspace.Map
local out = {}
local V = Vector3.new

local function ray(piece: BasePart, from: Vector3, to: Vector3): boolean
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { piece }
	return workspace:Raycast(from, to - from, rp) ~= nil
end
local function find(path: string): Instance?
	local cur: Instance? = map
	for part in string.gmatch(path, "[^/]+") do
		if not cur then return nil end
		cur = cur:FindFirstChild(part)
	end
	return cur
end
local function row(label: string, piece: Instance?, rays: { { Vector3 } }): string
	if not piece or not piece:IsA("BasePart") then return label .. ": MISSING" end
	local hits = 0
	for _, r in ipairs(rays) do
		if ray(piece, r[1], r[2]) then hits += 1 end
	end
	local fid = if piece:IsA("TriangleMeshPart") then piece.CollisionFidelity.Name else "-"
	return string.format("%s: %s %s, %d of %d rays hit", label, piece.ClassName, fid, hits, #rays)
end

-- the three reserved districts' gates: rays across the 12-stud gate line, y 1.5 and 3.5, from the walk side to the field side
local function gateRays(cx: number, z: number, dir: number): { { Vector3 } }
	local rays = {}
	for _, dx in ipairs({ -5.5, -4, -2, 0, 2, 4, 5.5 }) do
		for _, y in ipairs({ 1.5, 3.5 }) do
			table.insert(rays, { V(cx + dx, y, z - dir * 3), V(cx + dx, y, z + dir * 3) })
		end
	end
	return rays
end
table.insert(out, row("#56 Plot7 FarmGate.Posts (12 x 5.5 x 0.5 line at z -48.5)", find("MorePatches/Plot7/Edge/FarmGate/Posts"), gateRays(-88, -48.5, -1)))
table.insert(out, row("   Plot7 FarmGate.Gate (the closed leaf)", find("MorePatches/Plot7/Edge/FarmGate/Gate"), gateRays(-88, -48.5, -1)))
table.insert(out, row("#56 Plot8 FarmGate.Posts (z 48.5)", find("MorePatches/Plot8/Edge/FarmGate/Posts"), gateRays(-88, 48.5, 1)))
table.insert(out, row("   Plot8 FarmGate.Gate", find("MorePatches/Plot8/Edge/FarmGate/Gate"), gateRays(-88, 48.5, 1)))
table.insert(out, row("#56 GlasshouseGarden FarmGate.Posts (z 58.5)", find("GlasshouseGarden/Edge/FarmGate/Posts"), gateRays(90, 58.5, 1)))
table.insert(out, row("   GlasshouseGarden FarmGate.Gate", find("GlasshouseGarden/Edge/FarmGate/Gate"), gateRays(90, 58.5, 1)))
-- the field's own entrance, the controls (the dressing is pre-opening: the leaf is closed)
table.insert(out, row("control: FestivalField FarmGate.Posts (Precise)", find("FestivalField/Entrance/FarmGate/Posts"), gateRays(90, -58.5, -1)))
table.insert(out, row("control: FestivalField closed Gate leaf", find("FestivalField/Entrance/Gate"), gateRays(90, -58.5, -1)))
-- Field_GatePosts_EastStubble: the posts at x 97, the opening along z; rays along x
do
	local rays = {}
	for _, z in ipairs({ -3, -2, -1, 0, 1, 2, 3 }) do
		for _, y in ipairs({ 1.0, 2.0 }) do
			table.insert(rays, { V(92, y, z), V(102, y, z) })
		end
	end
	local p = find("Countryside/Near/FieldFences/Field_GatePosts_EastStubble")
	table.insert(out, row("#56 East stubble Field_GatePosts_EastStubble (rays along x, z -3..3)", p, rays))
	if p and p:IsA("BasePart") then
		table.insert(out, string.format("   its box: size (%.2f, %.2f, %.2f) at (%.2f, %.2f, %.2f), CanCollide %s, CanQuery %s", p.Size.X, p.Size.Y, p.Size.Z, p.Position.X, p.Position.Y, p.Position.Z, tostring(p.CanCollide), tostring(p.CanQuery)))
	end
end

-- what a player could try to climb or enter
for _, path in ipairs({ "Countryside/Near/Farmstead/Silo/Ladder", "Countryside/Middle/Windmill/Door", "Countryside/Near/Farmstead/Farmhouse/Door", "Countryside/Near/Farmstead/Barn/Doors" }) do
	local p = find(path)
	if p and p:IsA("BasePart") then
		local c = p.Position
		-- a ray at the piece's middle from the side the player would come from (the part's own front: -Z in its frame)
		local from = (p.CFrame * CFrame.new(0, 0, -(p.Size.Z / 2 + 4))).Position
		local to = (p.CFrame * CFrame.new(0, 0, 0)).Position
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Include
		rp.FilterDescendantsInstances = { p }
		local hit = workspace:Raycast(from, to - from, rp)
		table.insert(out, string.format("%s: %s, CanCollide %s, CanQuery %s, size (%.1f, %.1f, %.1f), a ray from 4 studs in front %s", path, p.ClassName, tostring(p.CanCollide), tostring(p.CanQuery), p.Size.X, p.Size.Y, p.Size.Z, if hit then "hits" else "misses"))
	else
		table.insert(out, path .. ": MISSING")
	end
end

-- engine view of walk-through decor: parts inside a 1-stud box at the middle of each piece that are CanCollide (overlap uses collision geometry, RespectCanCollide on)
local function solidAtMiddle(piece: Instance?): string
	if not piece or not piece:IsA("BasePart") then return "MISSING" end
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Include
	op.FilterDescendantsInstances = { piece }
	op.RespectCanCollide = true
	local found = workspace:GetPartBoundsInBox(CFrame.new(piece.Position), V(0.6, 0.6, 0.6), op)
	return if #found > 0 then "SOLID" else "walk-through"
end
local checks = { "Hub/Decor/Green_PumpkinCluster_West", "Hub/Decor/Green_Picnic_North", "Hub/Decor/Green_SpawnRing", "Hub/Decor/HayBaleStack_01", "Hub/Decor/Scarecrow", "Hub/Decor/CornStalks_01",
	"Countryside/Near/Hedges/Hedge_EastStubble_W_N", "Countryside/Near/Hedges/Hedge_SouthCorn_E", "Countryside/Near/Rows/Bales_01", "Countryside/Near/PumpkinPile_01", "Countryside/Near/Animals/Cow_01/Body",
	"Countryside/Near/Animals/Scarecrow_01/Body", "Countryside/Near/Rows/Corn_E1/Corn", "FestivalField/Border/Bales", "FestivalField/Decor/HayBench_1", "FestivalField/Decor/PumpkinPile_1",
	"Patches/Patch1/FreeDecor/ShowPumpkin1", "Patches/Patch1/FreeDecor/Scarecrow", "Patches/Patch1/Decor/HayBaleStack", "Patches/Patch1/Decor/CornStalks_01", "Countryside/Near/FieldFences/FieldFence_EastStubble_N" }
for _, path in ipairs(checks) do
	table.insert(out, "engine collision at the middle of " .. path .. ": " .. solidAtMiddle(find(path)))
end
return table.concat(out, "\n")
