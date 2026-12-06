-- HYPE DROP Phase 2 socketing, verify 6c (read-only): Part 2 of the geometric check. Same method as 6b (EditableMesh exact ray casts
-- against the built template parts). Covers: mirrorball, sparks, fireworks, hologram, haze, lasers, confetti.
assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351)

local AssetService = game:GetService("AssetService")
local SS = game:GetService("ServerStorage")
local gear = SS.Templates.Gear

local function loadMesh(part) return AssetService:CreateEditableMeshAsync(Content.fromUri(part.MeshId)) end
local function rayHit(em, part, originW, dirW)
	local sc = part.Size / part.MeshSize
	local oL = part.CFrame:PointToObjectSpace(originW)
	local dL = part.CFrame:VectorToObjectSpace(dirW)
	local face, pos = em:RaycastLocal(Vector3.new(oL.X / sc.X, oL.Y / sc.Y, oL.Z / sc.Z), Vector3.new(dL.X / sc.X, dL.Y / sc.Y, dL.Z / sc.Z))
	if not face then return nil end
	return part.CFrame:PointToWorldSpace(Vector3.new(pos.X * sc.X, pos.Y * sc.Y, pos.Z * sc.Z))
end
local function fmt(v) return v and string.format("%.3f", v) or "open" end
local out = {}

-- mirrorball: is the origin the sphere centre? rays outward from (0,0,0)
do
	local ball = gear.mirrorball.Ball
	local em = loadMesh(ball)
	local dmin, dmax, n = 1e9, 0, 0
	for _, elev in ipairs({ 0, 35, -35 }) do
		for k = 0, 15 do
			local az = k * math.pi / 8
			local e = math.rad(elev)
			local dir = Vector3.new(math.cos(e) * math.cos(az), math.sin(e), math.cos(e) * math.sin(az)) * 3
			local hit = rayHit(em, ball, Vector3.zero, dir)
			if hit then
				local d = hit.Magnitude
				dmin, dmax, n = math.min(dmin, d), math.max(dmax, d), n + 1
			end
		end
	end
	local eyelet = rayHit(em, ball, Vector3.new(0, 5, 0), Vector3.new(0, -5, 0))
	local chain = gear.mirrorball.Chain
	out[#out + 1] = string.format("mirrorball: surface distance from the origin over %d rays min %.3f max %.3f (sphere radius 0.426 x scale = %.3f); eyelet top y=%s; chain y %.2f..%.2f, CableTop y=%.2f",
		n, dmin, dmax, 0.426 * ball.Size.Y / ball.MeshSize.Y, fmt(eyelet and eyelet.Y), chain.Position.Y - chain.Size.X / 2, chain.Position.Y + chain.Size.X / 2, chain.CableTop.WorldCFrame.Position.Y)
	em:Destroy()
end

-- sparks: grille top at each base vs the Fx_Spark attachment
do
	local m = gear.sparks
	local em = loadMesh(m.Base1)
	local t = {}
	for i = 1, 4 do
		local base = m["Base" .. i]
		local a = base.Fx_Spark
		local hit = rayHit(em, base, Vector3.new(base.Position.X, 5, 0), Vector3.new(0, -5, 0))
		t[#t + 1] = string.format("Base%d x=%.1f grille top y=%s, Fx_Spark y=%.3f, CableTop y=%.3f", i, base.Position.X, fmt(hit and hit.Y), a.WorldCFrame.Position.Y, base.CableTop.WorldCFrame.Position.Y)
	end
	out[#out + 1] = "sparks: " .. table.concat(t, " | ")
	em:Destroy()
end

-- fireworks: top surface at the three shell emitters and at the six tubes
do
	local rack = gear.fireworks.Rack
	local em = loadMesh(rack)
	local t = {}
	for _, x in ipairs({ -3.4, -2.05, -0.7, 0, 0.7, 2.05, 3.4 }) do
		local best = nil
		for _, z in ipairs({ -0.3, 0, 0.3 }) do
			local hit = rayHit(em, rack, Vector3.new(x, 6, z), Vector3.new(0, -6, 0))
			if hit and (not best or hit.Y > best) then best = hit.Y end
		end
		t[#t + 1] = string.format("x=%+.2f:%s", x, fmt(best))
	end
	local shells = {}
	for _, d in ipairs(gear.fireworks:GetDescendants()) do
		if d:IsA("Attachment") and d.Name == "Fx_Shell" then shells[#shells + 1] = string.format("(%.2f,%.2f,%.2f)", d.WorldCFrame.Position.X, d.WorldCFrame.Position.Y, d.WorldCFrame.Position.Z) end
	end
	out[#out + 1] = "fireworks: highest surface under x (z -0.3..0.3): " .. table.concat(t, " ") .. " ; Fx_Shell at " .. table.concat(shells, " ") .. string.format(" ; rack top y=%.3f", rack.Position.Y + rack.Size.Y / 2)
	em:Destroy()
end

-- hologram: figure feet vs the projector top
do
	local m = gear.hologram
	local fig, proj = m.Figure, m.Projector
	local emF = loadMesh(fig)
	local sc = fig.Size / fig.MeshSize
	local lowest, highest = 1e9, -1e9
	for _, v in ipairs(emF:GetVertices()) do
		local p = emF:GetPosition(v)
		local w = fig.CFrame:PointToWorldSpace(Vector3.new(p.X * sc.X, p.Y * sc.Y, p.Z * sc.Z))
		lowest, highest = math.min(lowest, w.Y), math.max(highest, w.Y)
	end
	emF:Destroy()
	local emP = loadMesh(proj)
	local top = rayHit(emP, proj, Vector3.new(1.0, 3, 0.2), Vector3.new(0, -3, 0))
	local top2 = rayHit(emP, proj, Vector3.new(-0.6, 3, 0), Vector3.new(0, -3, 0))
	emP:Destroy()
	out[#out + 1] = string.format("hologram: figure lowest vertex y=%.3f (feet) highest y=%.3f; projector top surface y=%s / %s; CableTop y=%.3f", lowest, highest, fmt(top and top.Y), fmt(top2 and top2.Y), m.Figure.CableTop.WorldCFrame.Position.Y)
end

-- haze: the nozzle port tip vs the Nozzle attachments
do
	local m = gear.haze
	local unit = m.HazeL
	local em = loadMesh(unit)
	local sc = unit.Size / unit.MeshSize
	local maxZ, sx, sy, n = -1e9, 0, 0, 0
	for _, v in ipairs(em:GetVertices()) do
		local p = em:GetPosition(v)
		local w = unit.CFrame:PointToWorldSpace(Vector3.new(p.X * sc.X, p.Y * sc.Y, p.Z * sc.Z))
		if w.Z > maxZ then maxZ = w.Z end
	end
	for _, v in ipairs(em:GetVertices()) do
		local p = em:GetPosition(v)
		local w = unit.CFrame:PointToWorldSpace(Vector3.new(p.X * sc.X, p.Y * sc.Y, p.Z * sc.Z))
		if w.Z > maxZ - 0.01 then sx, sy, n = sx + w.X, sy + w.Y, n + 1 end
	end
	local nz = unit.Nozzle.WorldCFrame.Position
	out[#out + 1] = string.format("haze HazeL: port tip plane z=%.3f centre (x=%.3f, y=%.3f) from %d vertices; Nozzle at (%.3f, %.3f, %.3f); unit x[%.2f..%.2f] z[%.2f..%.2f]",
		maxZ, sx / n, sy / n, n, nz.X, nz.Y, nz.Z, unit.Position.X - unit.Size.Z / 2, unit.Position.X + unit.Size.Z / 2, unit.Position.Z - unit.Size.X / 2, unit.Position.Z + unit.Size.X / 2)
	em:Destroy()
end

-- lasers: the painted panel plane vs the Heads bar
do
	local m = gear.lasers
	local body, heads = m.Body, m.Heads
	local em = loadMesh(body)
	local t = {}
	for i = 1, 6 do
		local a = heads["Beam" .. i]
		local hit = rayHit(em, body, Vector3.new(a.WorldCFrame.Position.X, 0, 6), Vector3.new(0, 0, -12))
		t[#t + 1] = string.format("x=%+.2f:%s", a.WorldCFrame.Position.X, fmt(hit and hit.Z))
	end
	out[#out + 1] = string.format("lasers: body front plane z=%.3f; panel surface z at the 6 apertures (y 0): %s; Heads z[%.2f..%.2f] y[%.2f..%.2f] x[%.2f..%.2f]; Beam attachments z=%.2f",
		body.Position.Z + body.Size.Z / 2, table.concat(t, " "), heads.Position.Z - 0.25, heads.Position.Z + 0.25, heads.Position.Y - 0.25, heads.Position.Y + 0.25, heads.Position.X - 2.5, heads.Position.X + 2.5, heads.Beam1.WorldCFrame.Position.Z)
	em:Destroy()
end

-- confetti: funnel profile
do
	local can = gear.confetti.CannonL
	local em = loadMesh(can)
	local t = {}
	for _, r in ipairs({ 0, 0.3, 0.5, 0.65, 0.72 }) do
		local hit = rayHit(em, can, Vector3.new(can.Position.X + r, 6, 0), Vector3.new(0, -6, 0))
		t[#t + 1] = string.format("r=%.2f:%s", r, fmt(hit and hit.Y))
	end
	out[#out + 1] = string.format("confetti CannonL: top surface y by radius from the axis: %s ; Fx_Confetti y=%.3f ; part top y=%.3f", table.concat(t, " "), can.Fx_Confetti.WorldCFrame.Position.Y, can.Position.Y + can.Size.Y / 2)
	em:Destroy()
end

return table.concat(out, "\n")
