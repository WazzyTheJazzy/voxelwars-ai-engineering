-- 00-probe.luau  (world-builder probe, cycle 1). Scratch only: builds Workspace.Probe_Temp, reports, then the next chunk destroys it.
-- Questions: does UnionAsync work from execute_luau (Edit)? Which CollisionFidelity keeps a hollow ring hollow?
-- Where does a union's Position sit (first part or bounding-box centre)? Can Workspace.StreamingEnabled be written?
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local out = {}
local scratch = workspace:FindFirstChild("Probe_Temp") or Instance.new("Folder")
scratch.Name = "Probe_Temp"
scratch.Parent = workspace

local function box(name, size, pos, color)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = CFrame.new(pos)
	p.Anchored = true
	p.Color = color or Color3.fromRGB(200, 100, 50)
	p.Material = Enum.Material.SmoothPlastic
	p.Parent = scratch
	return p
end

local function makeRing(tag, fidelity, cx)
	local parts = {
		box(tag .. "_N", Vector3.new(20, 4, 1), Vector3.new(cx, 2, -9.5)),
		box(tag .. "_S", Vector3.new(20, 4, 1), Vector3.new(cx, 2, 9.5)),
		box(tag .. "_W", Vector3.new(1, 4, 18), Vector3.new(cx - 9.5, 2, 0), Color3.fromRGB(50, 150, 220)),
		box(tag .. "_E", Vector3.new(1, 4, 18), Vector3.new(cx + 9.5, 2, 0), Color3.fromRGB(50, 220, 150)),
	}
	local t0 = os.clock()
	local ok, u = pcall(function()
		return parts[1]:UnionAsync({ parts[2], parts[3], parts[4] }, fidelity, Enum.RenderFidelity.Precise)
	end)
	local dt = os.clock() - t0
	for _, p in ipairs(parts) do
		p:Destroy()
	end
	if not ok then
		out[#out + 1] = tag .. ": UnionAsync FAILED: " .. tostring(u)
		return nil
	end
	u.Name = tag
	u.UsePartColor = false
	u.Anchored = true
	u.Parent = scratch
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { u }
	local down = workspace:Raycast(Vector3.new(cx, 30, 0), Vector3.new(0, -60, 0), rp)
	local throughWall = workspace:Raycast(Vector3.new(cx, 2, -30), Vector3.new(0, 0, 60), rp)
	local inside = workspace:Raycast(Vector3.new(cx - 5, 2, 0), Vector3.new(-30, 0, 0), rp)
	-- overlap test with a small probe part inside the empty middle (collision-geometry query)
	local probe = box(tag .. "_Probe", Vector3.new(2, 2, 2), Vector3.new(cx, 2, 0))
	probe.CanCollide = true
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Include
	op.FilterDescendantsInstances = { u }
	local hits = workspace:GetPartsInPart(probe, op)
	probe:Destroy()
	out[#out + 1] = string.format(
		"%s: ok %.2fs pos=%s size=%s fid=%s | downRay(interior)=%s wallRay=%s insideToWall=%s | probeInside overlaps=%d",
		tag, dt, tostring(u.Position), tostring(u.Size), tostring(u.CollisionFidelity),
		tostring(down and down.Instance.Name or "miss"), tostring(throughWall and throughWall.Instance.Name or "miss"),
		tostring(inside and inside.Instance.Name or "miss"), #hits)
	return u
end

makeRing("RingBox", Enum.CollisionFidelity.Box, 400)
makeRing("RingDefault", Enum.CollisionFidelity.Default, 440)
makeRing("RingPCD", Enum.CollisionFidelity.PreciseConvexDecomposition, 480)

-- L-shape: where does the union's Position sit?
local a = box("L_A", Vector3.new(10, 2, 2), Vector3.new(520, 1, 0))
local b = box("L_B", Vector3.new(2, 2, 10), Vector3.new(524, 1, 4))
local okL, lu = pcall(function()
	return a:UnionAsync({ b }, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise)
end)
if okL then
	lu.Parent = scratch
	out[#out + 1] = string.format("LShape: pos=%s size=%s (AABB centre would be 520,1,4; first part 520,1,0)", tostring(lu.Position), tostring(lu.Size))
else
	out[#out + 1] = "LShape FAILED: " .. tostring(lu)
end
a:Destroy()
b:Destroy()

-- StreamingEnabled writable from this context?
local okS, errS = pcall(function()
	workspace.StreamingEnabled = workspace.StreamingEnabled
end)
out[#out + 1] = "StreamingEnabled write: " .. tostring(okS) .. " " .. tostring(errS)
return table.concat(out, "\n")
