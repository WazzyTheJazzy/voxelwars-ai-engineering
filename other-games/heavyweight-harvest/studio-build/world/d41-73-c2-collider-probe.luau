assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-73-c2-collider-probe.luau (world-builder, giant-pumpkin v2 drop 4.1 follow-up, report 145 item 3; Edit via execute_luau; READ ONLY)
-- The legs into the new C2 (20, -38) hit Hub.Decor.BuntingPoleColliders in the BODY test. What is that part and where is it: its class, CollisionFidelity, size, position, and which colliding parts a real-shape
-- probe finds in the 2 x 5 x 2 and 3 x 5 x 3 bodies at C2 (workspace:GetPartsInPart uses the probe's box against the others' real shapes; Blockcast does not report a part the shape starts inside, which is why
-- the candidate search of d41-72 did not see it).
-- (The first version of this chunk failed on table.insert(names, x:gsub(...)): gsub returns two values. This is the corrected text, run again.)
local out = {}
local bp = workspace.Map.Hub.Decor:FindFirstChild("BuntingPoleColliders")
if bp then
	local b = bp :: BasePart
	table.insert(out, string.format("BuntingPoleColliders %s fidelity %s size (%.1f, %.1f, %.1f) at (%.1f, %.1f, %.1f) cc=%s", b.ClassName, if b:IsA("TriangleMeshPart") then tostring((b :: any).CollisionFidelity) else "n/a", b.Size.X, b.Size.Y, b.Size.Z, b.Position.X, b.Position.Y, b.Position.Z, tostring(b.CanCollide)))
end
local params = OverlapParams.new()
params.RespectCanCollide = true
local people = workspace.Map.Hub:FindFirstChild("People")
if people then
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { people }
end
local function short(p: Instance): string
	return (p:GetFullName():gsub("^Workspace%.Map%.", ""))
end
local function probe(x: number, z: number, w: number, label: string)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.Transparency = 1
	p.Size = Vector3.new(w, 5, w)
	p.CFrame = CFrame.new(x, 1.0 + 0.6 + 2.5, z)
	p.Parent = workspace
	local hits = workspace:GetPartsInPart(p, params)
	p:Destroy()
	local names = {}
	for _, h in hits do
		table.insert(names, short(h))
	end
	table.insert(out, string.format("%s at (%.1f, %.1f): %d part(s) %s", label, x, z, #hits, table.concat(names, ", ")))
end
for _, w in { 2, 3 } do
	probe(20, -38, w, w .. "-wide body")
end
-- the colliding parts within 8 studs of C2 by bounding box, and the real-shape hits of a probe along the leg N3 -> C2 every 2 studs
local near = workspace:GetPartBoundsInRadius(Vector3.new(20, 3, -38), 8, params)
local nn = {}
for _, p in near do
	if p.CanCollide and not p:IsA("Terrain") then
		table.insert(nn, string.format("%s (%.1f, %.1f, %.1f) size (%.1f, %.1f, %.1f)", short(p), p.Position.X, p.Position.Y, p.Position.Z, p.Size.X, p.Size.Y, p.Size.Z))
	end
end
table.insert(out, "colliding parts within 8 studs of (20, -38) by bounding box: " .. #nn)
for _, s in nn do
	table.insert(out, "  " .. s)
end
for x = 3, 20, 2 do
	local z = -41.5 + (x - 3) / 17 * 3.5
	probe(x, z, 2, "leg N3>C2 sample")
end
return table.concat(out, "\n")
