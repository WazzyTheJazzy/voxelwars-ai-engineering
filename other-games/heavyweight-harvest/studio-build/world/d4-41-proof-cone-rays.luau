assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-41-proof-cone-rays.luau (world-builder, giant-pumpkin v2 drop 4, build step 2; Edit; adds and removes its own test giants, needs _G.D4Install)
-- Test 4 zone 1 (the weigh-in cone) and g (the weigh-in rays) with the field applied in its worst-case dressing (open + Halloween) and a 20-stud TEST GIANT in each bed:
-- a clone of ServerStorage.Templates.Pumpkin scaled by 20 / 7 (its Body is 7 wide, so the Body is 20 studs across), base on the soil (y 1), centred on the bed. The giants live in
-- Map.FestivalField.D4TestGiants for the length of this chunk and are destroyed at its end (checked, also after an error), and the field goes back to its pre-opening dressing.
--  1 cone  from WeighCameraMark (look +X, +-35 degrees), within 300 studs nothing visible stands taller than 8 studs except the stage unit and the growers' row (d3-46 / d3-49 zone 1:
--          footprints sampled at 5% steps; the Middle and Far rings and Ground are not part of this field's change and are left out as in d3-49). Plus, per giant, how far its
--          bounding box's nearest corner is outside the cone's boundary line (the z gap at that x, and the perpendicular distance).
--  g rays  d3-44 unchanged: from D-12, D-4 and D-4b to the platform top and the display's centre and four corners, every subject at least 2 studs clear.
local D = _G.D4Install
assert(D, "run d4-90-install first")
local map = workspace.Map
local hub = map.Hub
local ff = map.FestivalField
local SS = game:GetService("ServerStorage")
local V2 = Vector2.new
local out = {}
table.insert(out, D.dress("halloween"))

local giants: Folder? = nil
local ok, err = pcall(function()
	local old = ff:FindFirstChild("D4TestGiants")
	if old then
		old:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = "D4TestGiants"
	folder.Parent = ff
	giants = folder
	local CENTRES = { { 116, -129 }, { 146, -129 }, { 176, -129 }, { 116, -165 }, { 146, -165 }, { 176, -165 } }
	local giantBoxes = {}
	for k, c in CENTRES do
		local g = SS.Templates.Pumpkin:Clone()
		g.Name = "TestGiant_" .. k
		for _, d in g:GetDescendants() do
			if d:IsA("BillboardGui") then
				d:Destroy()
			end
		end
		g:ScaleTo(20 / 7)
		g:PivotTo(CFrame.new(c[1], 1, c[2]))
		for _, p in g:GetDescendants() do
			if p:IsA("BasePart") then
				p.Anchored = true
				p.CanCollide = false
			end
		end
		g.Parent = folder
		local cf, size = g:GetBoundingBox()
		local lo, hi = cf.Position - size / 2, cf.Position + size / 2
		giantBoxes[k] = { lo, hi }
		table.insert(out, string.format("TestGiant_%d: Body %.1f studs across; bounding box x %.1f..%.1f, y %.1f..%.1f, z %.1f..%.1f", k, g.Body.Size.X, lo.X, hi.X, lo.Y, hi.Y, lo.Z, hi.Z))
	end

	-- ------------------------------------------------------------ 1 the cone
	local function xz(v: Vector3): Vector2
		return V2(v.X, v.Z)
	end
	local function corners2(p: BasePart): { Vector2 }
		local cf, h = p.CFrame, p.Size / 2
		local c = {}
		for _, s in { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } do
			c[#c + 1] = xz(cf:PointToWorldSpace(Vector3.new(h.X * s[1], 0, h.Z * s[2])))
		end
		return c
	end
	local function topOf(p: BasePart): number
		local cf, s = p.CFrame, p.Size
		return p.Position.Y + math.abs(cf.UpVector.Y) * s.Y / 2 + math.abs(cf.RightVector.Y) * s.X / 2 + math.abs(cf.LookVector.Y) * s.Z / 2
	end
	local mark = hub.WeighStage.WeighCameraMark
	local apex = xz(mark.Position)
	local look2 = xz(mark.CFrame.LookVector).Unit
	local function inCone(p: Vector2): boolean
		local d = p - apex
		return d.Magnitude <= 300 and (d.Magnitude < 1e-3 or math.deg(math.acos(math.clamp(d.Unit:Dot(look2), -1, 1))) <= 35)
	end
	local exemptRoots = { hub.WeighStage, hub.Podium, hub.People.Host, hub.People.Fairgoer1, hub.People.Fairgoer2, hub.People.Fairgoer3, hub.GrowerTrolleys }
	local offenders, checked, giantsChecked, fieldTall = {}, 0, 0, {}
	for _, d in map:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 and not d:IsDescendantOf(map.Ground) and not d:IsDescendantOf(map.Countryside.Middle) and not d:IsDescendantOf(map.Countryside.Far) then
			local exempt = false
			for _, e in exemptRoots do
				if d:IsDescendantOf(e) then
					exempt = true
				end
			end
			local top = topOf(d)
			if not exempt and top > 8 then
				checked += 1
				if d:IsDescendantOf(folder) then
					giantsChecked += 1
				elseif d:IsDescendantOf(ff) then
					table.insert(fieldTall, string.format("%s %.1f", d.Name, top))
				end
				local r = corners2(d)
				local inside = false
				for sx = 0, 1, 0.05 do
					for sz = 0, 1, 0.05 do
						if inCone(r[1]:Lerp(r[2], sx):Lerp(r[4]:Lerp(r[3], sx), sz)) then
							inside = true
						end
					end
				end
				if inside then
					table.insert(offenders, (d:GetFullName():gsub("^Workspace%.Map%.", "")) .. string.format(" (top %.1f)", top))
				end
			end
		end
	end
	table.insert(out, string.format("1 cone: %d visible parts above 8 studs checked outside the stage unit and the growers' row (%d are the giants' parts; the field's own tall pieces: %s); offenders in the cone: %d %s", checked, giantsChecked, table.concat(fieldTall, ", "):sub(1, 700), #offenders, table.concat(offenders, " | ")))
	local tan35 = math.tan(math.rad(35))
	local worstGap = math.huge
	for k, b in giantBoxes do
		local best, bz, bx2 = math.huge, 0, 0
		for _, x in { b[1].X, b[2].X } do
			for _, z in { b[1].Z, b[2].Z } do
				local gap = math.abs(z - apex.Y) - tan35 * (x - apex.X) -- positive = outside the cone
				if gap < best then
					best, bx2, bz = gap, x, z
				end
			end
		end
		worstGap = math.min(worstGap, best)
		table.insert(out, string.format("   TestGiant_%d: nearest corner (%.1f, %.1f) is %.2f studs outside the cone's boundary in z (%.2f perpendicular)", k, bx2, bz, best, best * math.cos(math.rad(35))))
	end
	table.insert(out, string.format("   closest of the six: %.2f studs in z (the architecture's own figure: 2.1) -> %s", worstGap, if worstGap > 0 and #offenders == 0 then "PASS" else "FAIL"))

	-- ------------------------------------------------------------ g the weigh-in rays (d3-44, unchanged)
	local stage = hub.WeighStage
	local disp = stage.ScaleDisplay
	local plat = stage.ScalePlatform
	local look = mark.CFrame.LookVector
	local poses = { { "D-12", mark.Position - look * 6 }, { "D-4", mark.Position }, { "D-4b", mark.Position - look * 2 } }
	local hx, hy, hz = disp.Size.X / 2, disp.Size.Y / 2, disp.Size.Z / 2
	local targets = {
		{ "platformTop", plat.Position + Vector3.new(0, plat.Size.Y / 2, 0) },
		{ "displayCentre", disp.Position },
		{ "cornerTL", disp.CFrame * Vector3.new(-hx, hy, -hz) },
		{ "cornerTR", disp.CFrame * Vector3.new(hx, hy, -hz) },
		{ "cornerBL", disp.CFrame * Vector3.new(-hx, -hy, -hz) },
		{ "cornerBR", disp.CFrame * Vector3.new(hx, -hy, -hz) },
	}
	local SKIP_NAME = { "^GreenFloor$", "^StageYard$", "^WestYard$", "^Lawn_%d$", "^NorthWalk$", "^SouthWalk$", "^FestivalPath$", "^GlasshousePath$", "^Aisle$" }
	local function skipped(p: BasePart): boolean
		if p:IsDescendantOf(stage) or p.Transparency >= 1 then
			return true
		end
		for _, pat in SKIP_NAME do
			if string.match(p.Name, pat) then
				return true
			end
		end
		return false
	end
	local function inConeFrom(p: BasePart, from: Vector3): boolean
		local cf, h = p.CFrame, p.Size / 2
		local flatLook = Vector3.new(look.X, 0, look.Z).Unit
		for _, sx in { -1, 1 } do
			for _, sy in { -1, 1 } do
				for _, sz in { -1, 1 } do
					local c = cf:PointToWorldSpace(Vector3.new(h.X * sx, h.Y * sy, h.Z * sz))
					local d = Vector3.new(c.X - from.X, 0, c.Z - from.Z)
					if d.Magnitude < 1e-3 then
						return true
					end
					if d.Magnitude <= 400 and math.deg(math.acos(math.clamp(d.Unit:Dot(flatLook), -1, 1))) <= 35 then
						return true
					end
				end
			end
		end
		return false
	end
	local function boxDistance(p: Vector3, part: BasePart): number
		local lp = part.CFrame:PointToObjectSpace(p)
		local h = part.Size / 2
		return Vector3.new(math.max(math.abs(lp.X) - h.X, 0), math.max(math.abs(lp.Y) - h.Y, 0), math.max(math.abs(lp.Z) - h.Z, 0)).Magnitude
	end
	local named = {}
	for _, root in { hub.Podium, hub.GrowerTrolleys, hub.People.Host, hub.People.Fairgoer1, hub.People.Fairgoer2, hub.People.Fairgoer3, hub.Signpost } do
		for _, d in root:GetDescendants() do
			if d:IsA("BasePart") and d.Transparency < 1 then
				named[d] = true
			end
		end
	end
	local worstAll = math.huge
	for _, pose in poses do
		local subjects = {}
		for _, d in map:GetDescendants() do
			if d:IsA("BasePart") and not skipped(d) and (named[d] or inConeFrom(d, pose[2])) then
				table.insert(subjects, d)
			end
		end
		local worst, who, whoTarget = math.huge, "-", "-"
		for _, t in targets do
			local a, b = pose[2], t[2]
			local n = math.ceil((b - a).Magnitude / 0.25)
			for _, part in subjects do
				local centre = part.Position
				local reach = part.Size.Magnitude / 2 + 6
				local ab = b - a
				local s = math.clamp((centre - a):Dot(ab) / ab:Dot(ab), 0, 1)
				if (centre - (a + ab * s)).Magnitude <= reach then
					local m = math.huge
					for i = 0, n do
						m = math.min(m, boxDistance(a:Lerp(b, i / n), part))
					end
					if m < worst then
						worst, who, whoTarget = m, (part:GetFullName():gsub("^Workspace%.Map%.", "")), t[1]
					end
				end
			end
		end
		worstAll = math.min(worstAll, worst)
		table.insert(out, string.format("g %s: camera (%.1f, %.1f, %.1f), %d subjects, closest approach %.2f studs (%s, ray to %s), margin 2.00: %s", pose[1], pose[2].X, pose[2].Y, pose[2].Z, #subjects, worst, who, whoTarget, if worst >= 2 then "CLEAR" else "BLOCKED"))
	end
	table.insert(out, string.format("g RESULT: overall closest %.2f studs -> %s", worstAll, if worstAll >= 2 then "PASS" else "FAIL"))
end)

-- clean up whatever happened: the giants go, the field goes back to its pre-opening dressing
if giants then
	giants:Destroy()
end
assert(ff:FindFirstChild("D4TestGiants") == nil, "the test giants are still there")
table.insert(out, "test giants destroyed; " .. D.dress("preopen"))
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
return table.concat(out, "\n")
