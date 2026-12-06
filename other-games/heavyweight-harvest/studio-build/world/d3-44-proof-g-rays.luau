assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-44-proof-g-rays.luau (world-builder, giant-pumpkin v2 drop 3, stage A; Edit, READ ONLY)  replaces world/v2-26-rays.luau
-- F Test 4 g: the weigh-in shot's ray report in the display's LOCAL frame. From each camera pose to ScalePlatform's top centre, ScaleDisplay's centre and its four
-- front-face corners (corners = display.CFrame * (+-hx, +-hy, -Size.Z / 2): the front face is the display's local -Z, Face Front), the distance from the segment to every
-- subject, measured to each part's oriented bounding box (a union's box is bigger than the union: conservative). Margin 2 studs.
-- Poses (WeighIn): D-12 = WeighCameraMark pulled back 6 studs along its look, D-4 = the mark itself, D-4b = pulled back 2.
-- Subjects: Podium, GrowerTrolleys, the Host and the growers (Fairgoer1-3), the Signpost, lanterns, bunting, and EVERY other visible part under Map within 400 studs of
-- the pose and inside the cone (the mark's look, +-35 degrees horizontally, any corner), except the stage structure the rays end on (WeighStage) and the floors and walks.
local map = workspace.Map
local hub = map.Hub
local stage = hub.WeighStage
local mark = stage.WeighCameraMark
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
local function inCone(p: BasePart, from: Vector3): boolean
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
local named, namedCount = {}, 0
for _, root in { hub.Podium, hub.GrowerTrolleys, hub.People.Host, hub.People.Fairgoer1, hub.People.Fairgoer2, hub.People.Fairgoer3, hub.Signpost } do
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			named[d] = true
			namedCount += 1
		end
	end
end
local out, worstAll = {}, math.huge
for _, pose in poses do
	local subjects = {}
	for _, d in map:GetDescendants() do
		if d:IsA("BasePart") and not skipped(d) and (named[d] or inCone(d, pose[2])) then
			table.insert(subjects, d)
		end
	end
	local worst, who, whoTarget = math.huge, "-", "-"
	for _, t in targets do
		local a, b = pose[2], t[2]
		local n = math.ceil((b - a).Magnitude / 0.25)
		for _, part in subjects do
			-- cheap reject: the box centre farther than its half-diagonal + margin from the whole segment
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
	table.insert(out, string.format("%s: camera (%.1f, %.1f, %.1f), %d subjects (%d in the named sets), closest approach %.2f studs (%s, ray to %s), margin 2.00: %s", pose[1], pose[2].X, pose[2].Y, pose[2].Z, #subjects, namedCount, worst, who, whoTarget, if worst >= 2 then "CLEAR" else "BLOCKED"))
end
table.insert(out, string.format("RESULT: overall closest %.2f studs -> %s", worstAll, if worstAll >= 2 then "PASS" else "FAIL"))
return table.concat(out, "\n")
