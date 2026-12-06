-- d41-165-edge-read.luau (world-builder, giant-pumpkin v2 drop 4.1 fix round 3, world part, report 159; Edit via execute_luau; READ ONLY: it writes nothing, so no place assert is needed but one is kept)
-- Where the FieldPath slab's top ends along the two legs the playtester named (report 154 issue #2): X_B1 (94, -148) to X_V4 (96.5, -157) and X_V2a (92.5, -85) to X_V2b (101, -85). Prints the slab's parts, then
-- walks each leg's line in 0.05-stud steps with a downward ray from y 8 (RespectCanCollide, the Hub.People rigs excluded: the install's floorAt) and reports every place where the first surface changes
-- (instance or height), refined by bisection to 0.0005 stud, with the part, its size and cframe; also the floor under each leg end.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
local MAP = workspace:WaitForChild("Map")
local out = {}
local function p(v: Vector3): string
	return string.format("(%.3f, %.3f, %.3f)", v.X, v.Y, v.Z)
end
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = { MAP.Hub:FindFirstChild("People") }
params.RespectCanCollide = true
local function floorAt(x: number, z: number): (number, Instance?)
	local r = workspace:Raycast(Vector3.new(x, 8, z), Vector3.new(0, -20, 0), params)
	if r then
		return r.Position.Y, r.Instance
	end
	return -math.huge, nil
end
local fp = MAP.FestivalField:FindFirstChild("FieldPath")
if fp then
	for _, d in fp:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(out, string.format("FieldPath part %s [%s] cframe %s size %s CanCollide %s", d:GetFullName():gsub("^Workspace%.Map%.FestivalField%.", ""), d.ClassName, p(d.Position), p(d.Size), tostring(d.CanCollide)))
		end
	end
	if fp:IsA("BasePart") then
		table.insert(out, string.format("FieldPath is itself a part: cframe %s size %s", p(fp.Position), p(fp.Size)))
	end
else
	table.insert(out, "no FestivalField.FieldPath")
end
local LEGS = {
	{ "X_B1>X_V4", Vector3.new(94, 0, -148), Vector3.new(96.5, 0, -157) },
	{ "X_V2a>X_V2b", Vector3.new(92.5, 0, -85), Vector3.new(101, 0, -85) },
}
for _, leg in LEGS do
	local name, a, b = leg[1], leg[2], leg[3]
	local len = (b - a).Magnitude
	local dir = (b - a).Unit
	local ya, ia = floorAt(a.X, a.Z)
	local yb, ib = floorAt(b.X, b.Z)
	table.insert(out, string.format("%s: length %.4f, direction (%.5f, %.5f); floor at the start %.3f on %s, at the end %.3f on %s", name, len, dir.X, dir.Z, ya, ia and ia.Name or "?", yb, ib and ib.Name or "?"))
	local prevY, prevI = ya, ia
	local step = 0.05
	local s = step
	while s <= len + 1e-9 do
		local pt = a + dir * s
		local y, inst = floorAt(pt.X, pt.Z)
		if math.abs(y - prevY) > 0.05 or inst ~= prevI then
			-- bisect between s - step (the previous sample) and s
			local lo, hi = s - step, s
			local ylo = prevY
			for _ = 1, 24 do
				local mid = (lo + hi) / 2
				local q = a + dir * mid
				local ym = floorAt(q.X, q.Z)
				if math.abs(ym - ylo) <= 0.05 then
					lo = mid
				else
					hi = mid
				end
			end
			local pl = a + dir * lo
			local ph = a + dir * hi
			local yl, il = floorAt(pl.X, pl.Z)
			local yh, ih = floorAt(ph.X, ph.Z)
			table.insert(out, string.format("  change at s %.4f..%.4f: (%.4f, %.4f) y %.3f on %s -> (%.4f, %.4f) y %.3f on %s", lo, hi, pl.X, pl.Z, yl, il and il.Name or "?", ph.X, ph.Z, yh, ih and ih.Name or "?"))
			if il then
				table.insert(out, string.format("    part before: %s cframe %s size %s yaw %.2f", il:GetFullName():gsub("^Workspace%.Map%.", ""), p(il.Position), p(il.Size), math.deg(math.atan2(-il.CFrame.LookVector.X, -il.CFrame.LookVector.Z))))
			end
			if ih and ih ~= il then
				table.insert(out, string.format("    part after: %s cframe %s size %s", ih:GetFullName():gsub("^Workspace%.Map%.", ""), p(ih.Position), p(ih.Size)))
			end
			prevY, prevI = yh, ih
		else
			prevY, prevI = y, inst
		end
		s += step
	end
end
return table.concat(out, "\n")
