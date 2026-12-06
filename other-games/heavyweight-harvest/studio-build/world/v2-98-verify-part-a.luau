-- v2-98-verify-part-a.luau  (world-builder, giant-pumpkin v2 drop 1)  READ ONLY, run after v2-01..04
-- Geometry proofs for part A:
--   * WeighCameraMark: a capture from it frames a 12-stud pumpkin (centre y 10, on the platform) AND the raised display, landscape 844x390 and portrait 390x844, with a clear line of sight;
--     and the camera poses B4 gives (the mark pulled back by 16 + 1.5 D) for D 4 and 12.
--   * Each patch: SpawnCameraMark looks at Slot1 (dot > 0), the ray camera -> Slot1's soil and pumpkin points is not blocked, Slot1 lands middle-right in an 844x390 frame, HostMark is in view,
--     ArrivalPoint is 20 degrees toward the interior and inside no solid, every PriceSign face looks at the gate (dot > 0) and not at a wall.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local out = {}
local patches = workspace.Map.Patches
local T = math.tan(math.rad(35)) -- FieldOfView 70 (vertical)
local function proj(cf, p, aspect)
	local rel = cf:PointToObjectSpace(p)
	if rel.Z >= -0.1 then
		return nil
	end
	return rel.X / (-rel.Z) / (T * aspect), rel.Y / (-rel.Z) / T -- NDC, 1 = the frame edge
end
local function fits(cf, pts, aspect)
	local worst = 0
	for _, p in ipairs(pts) do
		local x, y = proj(cf, p, aspect)
		if not x then
			return false, 9
		end
		worst = math.max(worst, math.abs(x), math.abs(y))
	end
	return worst <= 1, worst
end
local rp = RaycastParams.new()
local function clear(from, to, ignoreName)
	local r = workspace:Raycast(from, to - from, rp)
	if not r then
		return true, nil
	end
	if (r.Position - to).Magnitude < 0.6 then
		return true, nil
	end
	return false, (r.Instance:GetFullName():gsub("Workspace.Map.", ""))
end

-- ===== weigh camera =====
local stage = workspace.Map.Hub.WeighStage
local mark = stage.WeighCameraMark
local platform = stage.ScalePlatform
local display = stage.ScaleDisplay
local pumpkinPts = function(D)
	local c = Vector3.new(0, platform.Position.Y + 0.5 + D / 2, 19)
	return { c + Vector3.new(-D / 2, 0, 0), c + Vector3.new(D / 2, 0, 0), c + Vector3.new(0, D / 2, 0), c + Vector3.new(0, -D / 2, 0) }
end
local dPts = {}
for _, sx in ipairs({ -1, 1 }) do
	for _, sy in ipairs({ -1, 1 }) do
		table.insert(dPts, display.Position + Vector3.new(sx * display.Size.X / 2, sy * display.Size.Y / 2, -display.Size.Z / 2))
	end
end
local function weighLine(label, cf, D)
	local pts = {}
	for _, p in ipairs(pumpkinPts(D)) do
		table.insert(pts, p)
	end
	for _, p in ipairs(dPts) do
		table.insert(pts, p)
	end
	table.insert(pts, Vector3.new(-6, 4, 13))
	table.insert(pts, Vector3.new(6, 4, 13))
	local okL, wL = fits(cf, pts, 844 / 390)
	local okP, wP = fits(cf, pts, 390 / 844)
	local clearD, blockD = clear(cf.Position, display.Position + Vector3.new(0, 0, -display.Size.Z / 2))
	local clearP, blockP = clear(cf.Position, Vector3.new(0, 7, 19))
	return string.format("%s cam=(%.1f, %.1f, %.1f) D=%g: landscape fits=%s (worst NDC %.2f) portrait fits=%s (worst %.2f) LOS display=%s%s pumpkin=%s%s", label, cf.Position.X, cf.Position.Y, cf.Position.Z, D, tostring(okL), wL, tostring(okP), wP, tostring(clearD), blockD and (" blocked by " .. blockD) or "", tostring(clearP), blockP and (" blocked by " .. blockP) or "")
end
local mid = function(D)
	return (Vector3.new(0, platform.Position.Y + 0.5 + D / 2, 19) + display.Position) / 2
end
out[#out + 1] = "WeighCameraMark pos=" .. tostring(mark.Position) .. " look=" .. tostring(mark.CFrame.LookVector) .. " dot(look, toPlatform)=" .. string.format("%.3f", mark.CFrame.LookVector:Dot((platform.Position - mark.Position).Unit)) .. " collide=" .. tostring(mark.CanCollide) .. " query=" .. tostring(mark.CanQuery)
for _, D in ipairs({ 4, 12 }) do
	out[#out + 1] = weighLine("  capture from the mark (looking at the pumpkin/display midpoint)", CFrame.lookAt(mark.Position, mid(D)), D)
end
for _, D in ipairs({ 4, 12 }) do
	local pose = mark.Position - mark.CFrame.LookVector * (16 + 1.5 * D)
	out[#out + 1] = weighLine("  B4 pose (mark pulled back 16 + 1.5 D)", CFrame.lookAt(pose, mid(D)), D)
end

-- ===== patches =====
local PATCHES = { { 1, -1, -40 }, { 2, -1, 0 }, { 3, -1, 40 }, { 4, 1, -40 }, { 5, 1, 0 }, { 6, 1, 40 } }
for _, P in ipairs(PATCHES) do
	local idx, s, cz = P[1], P[2], P[3]
	local patch = patches["Patch" .. idx]
	local gate = patch.Gate
	local cam = gate.SpawnCameraMark
	local host = gate.HostMark
	local arrival = gate.ArrivalPoint
	local slot1 = patch.Slot1
	local soil = slot1.Soil
	local c1 = Vector3.new(soil.Position.X, 1, soil.Position.Z)
	local pts = { c1, c1 + Vector3.new(0, 2.5, 0), slot1.PromptAnchor.Position, c1 + Vector3.new(5, 0.05, 5), c1 + Vector3.new(-5, 0.05, 5), c1 + Vector3.new(5, 0.05, -5), c1 + Vector3.new(-5, 0.05, -5) } -- centre, pumpkin height, the prompt anchor, four soil corners
	local blocked = {}
	for _, p in ipairs(pts) do
		local ok, by = clear(cam.Position, p)
		if not ok then
			table.insert(blocked, by)
		end
	end
	local x1, y1 = proj(cam.CFrame, c1 + Vector3.new(0, 2.5, 0), 844 / 390)
	local hx, hy = proj(cam.CFrame, host.Position + Vector3.new(0, 3, 0), 844 / 390)
	local dotLook = cam.CFrame.LookVector:Dot((c1 - cam.Position).Unit)
	-- arrival: yaw toward the interior and not buried in a solid
	local interiorSign = s -- the interior is -X for the west patches (s = -1) and +X for the east ones
	local lookX = arrival.CFrame.LookVector.X
	local probe = Instance.new("Part") -- the standing character's volume at the arrival: 2 x 4.4 x 2, feet 0.1 above the aisle top
	probe.Anchored = true
	probe.CanCollide = false
	probe.Transparency = 1
	probe.Size = Vector3.new(2, 4.4, 2)
	probe.CFrame = CFrame.new(arrival.Position.X, 1.1 + 2.2, arrival.Position.Z)
	probe.Parent = workspace
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = { probe }
	local solids = {}
	for _, part in ipairs(workspace:GetPartsInPart(probe, op)) do
		if part.CanCollide then
			table.insert(solids, (part:GetFullName():gsub("Workspace.Map.", "")))
		end
	end
	probe:Destroy()
	-- signs
	local signNote = {}
	local gateCentre = Vector3.new(gate.GateArch.Position.X, 3.5, gate.GateArch.Position.Z)
	for k = 2, 5 do
		local sign = patch["Slot" .. k].PriceSign
		local look = sign.CFrame.LookVector
		table.insert(signNote, string.format("S%d %.2f/%.2f/%s", k, look:Dot((gateCentre - sign.Position).Unit), look:Dot((Vector3.new(arrival.Position.X, 3.5, arrival.Position.Z) - sign.Position).Unit), tostring(patch["Slot" .. k].PriceSign.SignGui.Face.Name)))
	end
	out[#out + 1] = string.format("Patch%d: cam dot(look,toSlot1)=%.2f Slot1 pumpkin on screen (%.2f, %.2f) host (%.2f, %.2f) rays blocked: %s | arrival %s yaw %.1f toward-interior=%s buried in: %s | signs dotGate/dotArrival/face: %s", idx, dotLook, x1 and (0.5 + 0.5 * x1) or -1, y1 and (0.5 - 0.5 * y1) or -1, hx and (0.5 + 0.5 * hx) or -1, hy and (0.5 - 0.5 * hy) or -1, #blocked == 0 and "none" or table.concat(blocked, ";"), tostring(arrival.Position), arrival.Orientation.Y, tostring((lookX * interiorSign) > 0), #solids == 0 and "none" or table.concat(solids, ";"), table.concat(signNote, " "))
end
return table.concat(out, "\n")
