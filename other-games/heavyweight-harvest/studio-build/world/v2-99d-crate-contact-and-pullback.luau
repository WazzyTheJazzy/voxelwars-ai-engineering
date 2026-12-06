-- v2-99d-crate-contact-and-pullback.luau  (world-builder, giant-pumpkin v2 drop 1)  READ ONLY (two independent studies in one chunk; each block can be run alone)
-- Study 1, crate contact: v2-99c's precise overlap probe reports StallBody for Crate1 and Crate4 (the outer counter crates). Rays from inside the free span show the cause:
--   the v1 StallBody has a counter-end block on each side whose inner face is at x = +3.000 / -3.000 (normal facing the crates), and the outer crate faces are at x = +3.000 / -3.000.
--   The faces touch; they do not intersect. GetPartsInPart reports the touch inside its contact tolerance; a probe inset by 0.1 stud per axis reports none.
-- Study 2, weigh camera pull-back: the camera a capture would use if the WeighCameraMark is pulled back along its look by k * D studs (D = pumpkin diameter), against the 844 x 390 and
--   390 x 844 frames, with a ray to the display and to the pumpkin centre. Architecture B4 pulls back by 16 + 1.5 D (22 .. 34 studs for D 4 .. 12).
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local out = {}

do -- study 1
	local stall = workspace.Map.Hub.SeedStall
	local sb = stall.StallBody
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { sb }
	for _, dir in ipairs({ 1, -1 }) do
		for _, y in ipairs({ 4.1, 4.75, 5.4 }) do
			for _, z in ipairs({ -15.9, -15.5, -15.1 }) do
				local r = workspace:Raycast(Vector3.new(dir * 1.6, y, z), Vector3.new(dir * 5, 0, 0), rp)
				out[#out + 1] = string.format("x%+d y=%.2f z=%.1f: StallBody inner face at x=%s", dir, y, z, r and string.format("%.3f", r.Position.X) or "none")
			end
		end
	end
	for _, n in ipairs({ "Crate1", "Crate4" }) do
		local c = stall.Crates[n]
		out[#out + 1] = string.format("%s x %.3f..%.3f y %.3f..%.3f z %.3f..%.3f", n, c.Position.X - c.Size.X / 2, c.Position.X + c.Size.X / 2, c.Position.Y - c.Size.Y / 2, c.Position.Y + c.Size.Y / 2, c.Position.Z - c.Size.Z / 2, c.Position.Z + c.Size.Z / 2)
	end
end

do -- study 2
	local T = math.tan(math.rad(35)) -- FieldOfView 70 (vertical)
	local function proj(cf, p, aspect)
		local rel = cf:PointToObjectSpace(p)
		if rel.Z >= -0.1 then return nil end
		return rel.X / (-rel.Z) / (T * aspect), rel.Y / (-rel.Z) / T
	end
	local function fits(cf, pts, aspect)
		local worst = 0
		for _, p in ipairs(pts) do
			local x, y = proj(cf, p, aspect)
			if not x then return false, 9 end
			worst = math.max(worst, math.abs(x), math.abs(y))
		end
		return worst <= 1, worst
	end
	local rp = RaycastParams.new()
	local function clear(from, to)
		local r = workspace:Raycast(from, to - from, rp)
		if not r then return true, nil end
		if (r.Position - to).Magnitude < 0.6 then return true, nil end
		return false, (r.Instance:GetFullName():gsub("Workspace.Map.", ""))
	end
	local stage = workspace.Map.Hub.WeighStage
	local mark, platform, display = stage.WeighCameraMark, stage.ScalePlatform, stage.ScaleDisplay
	local function pumpkinPts(D)
		local c = Vector3.new(0, platform.Position.Y + 0.5 + D / 2, 19)
		return { c + Vector3.new(-D / 2, 0, 0), c + Vector3.new(D / 2, 0, 0), c + Vector3.new(0, D / 2, 0), c + Vector3.new(0, -D / 2, 0) }
	end
	local dPts = {}
	for _, sx in ipairs({ -1, 1 }) do
		for _, sy in ipairs({ -1, 1 }) do
			table.insert(dPts, display.Position + Vector3.new(sx * display.Size.X / 2, sy * display.Size.Y / 2, -display.Size.Z / 2))
		end
	end
	local function mid(D)
		return (Vector3.new(0, platform.Position.Y + 0.5 + D / 2, 19) + display.Position) / 2
	end
	for _, D in ipairs({ 4, 8, 12 }) do
		for _, k in ipairs({ 0, 0.25, 0.5, 0.75, 1.0 }) do
			local pose = mark.Position - mark.CFrame.LookVector * (k * D)
			local cf = CFrame.lookAt(pose, mid(D))
			local pts = {}
			for _, p in ipairs(pumpkinPts(D)) do table.insert(pts, p) end
			for _, p in ipairs(dPts) do table.insert(pts, p) end
			local okL, wL = fits(cf, pts, 844 / 390)
			local okP, wP = fits(cf, pts, 390 / 844)
			local cD = clear(pose, display.Position + Vector3.new(0, 0, -display.Size.Z / 2))
			local cP, bP = clear(pose, Vector3.new(0, 4 + D / 2 + 0.5, 19))
			out[#out + 1] = string.format("D=%2d pull=%.2f*D (%5.1f studs) cam z=%6.1f: landscape %s worst %.2f | portrait %s worst %.2f | LOS display %s pumpkin %s%s", D, k, k * D, pose.Z, tostring(okL), wL, tostring(okP), wP, tostring(cD), tostring(cP), bP and (" blocked by " .. bP) or "")
		end
	end
end
return table.concat(out, "\n")
