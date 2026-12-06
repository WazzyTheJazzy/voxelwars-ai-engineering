-- v2-26-rays.luau  (world-builder, giant-pumpkin v2 drop 2, step 3b)  READ ONLY
-- The weigh-in shot's ray report (C1): from each camera pose to ScalePlatform's top centre, ScaleDisplay's centre and its four front-face corners, the distance from the segment to every new part
-- (Hub.Podium.*, Hub.GrowerTrolleys.*, and the Fairgoer rigs that carry GrowerIndex), measured to each part's oriented bounding box (a union's box is bigger than the union: conservative). The margin is 2 studs.
-- Poses: D-12 = WeighCameraMark pulled back 6 studs along its look (WeighIn: CameraBaseStuds 0 + 0.5 x 12); D-4 = the mark itself (the task's definition); D-4b = pulled back 2 (0.5 x 4, what the Balance rows give for a 4-stud pumpkin).
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local hub = workspace.Map.Hub
local stage = hub.WeighStage
local mark = stage.WeighCameraMark
local plat = stage.ScalePlatform
local disp = stage.ScaleDisplay
local poses = {
	{ "D-12", mark.Position - mark.CFrame.LookVector * 6 },
	{ "D-4", mark.Position },
	{ "D-4b", mark.Position - mark.CFrame.LookVector * 2 },
}
local fz = disp.Position.Z - disp.Size.Z / 2 -- the display's front face
local hx, hy = disp.Size.X / 2, disp.Size.Y / 2
local targets = {
	{ "platformTop", Vector3.new(plat.Position.X, plat.Position.Y + plat.Size.Y / 2, plat.Position.Z) },
	{ "displayCentre", disp.Position },
	{ "cornerTL", Vector3.new(disp.Position.X + hx, disp.Position.Y + hy, fz) },
	{ "cornerTR", Vector3.new(disp.Position.X - hx, disp.Position.Y + hy, fz) },
	{ "cornerBL", Vector3.new(disp.Position.X + hx, disp.Position.Y - hy, fz) },
	{ "cornerBR", Vector3.new(disp.Position.X - hx, disp.Position.Y - hy, fz) },
}
local subjects = {}
local function add(inst)
	for _, d in ipairs(inst:GetDescendants()) do
		if d:IsA("BasePart") then
			subjects[#subjects + 1] = d
		end
	end
	if inst:IsA("BasePart") then
		subjects[#subjects + 1] = inst
	end
end
for _, rootName in ipairs({ "Podium", "GrowerTrolleys" }) do
	local r = hub:FindFirstChild(rootName)
	if r then add(r) end
end
for _, rig in ipairs(hub.People:GetChildren()) do
	if rig:GetAttribute("GrowerIndex") ~= nil or rig.Name == "Host" then add(rig) end
end
local function boxDistance(p, part)
	local lp = part.CFrame:PointToObjectSpace(p)
	local h = part.Size / 2
	local d = Vector3.new(math.max(math.abs(lp.X) - h.X, 0), math.max(math.abs(lp.Y) - h.Y, 0), math.max(math.abs(lp.Z) - h.Z, 0))
	return d.Magnitude
end
local out = {}
local worstAll = math.huge
for _, pose in ipairs(poses) do
	local worstPose, worstWho = math.huge, ""
	for _, t in ipairs(targets) do
		local a, b = pose[2], t[2]
		local len = (b - a).Magnitude
		local n = math.ceil(len / 0.25)
		local best, bestPart = math.huge, nil
		for _, part in ipairs(subjects) do
			-- cheap reject: the part's farthest corner distance to the segment's bounding region
			local m = math.huge
			for i = 0, n do
				local p = a:Lerp(b, i / n)
				local d = boxDistance(p, part)
				if d < m then m = d end
			end
			if m < best then best, bestPart = m, part end
		end
		if best < worstPose then worstPose, worstWho = best, t[1] .. " vs " .. (bestPart and bestPart:GetFullName():gsub("^Workspace%.Map%.Hub%.", "") or "-") end
		out[#out + 1] = string.format("  %s -> %-13s nearest %-34s %.2f studs", pose[1], t[1], bestPart and bestPart:GetFullName():gsub("^Workspace%.Map%.Hub%.", "") or "-", best)
	end
	out[#out + 1] = string.format("%s: closest approach %.2f studs (%s), margin 2.00: %s", pose[1], worstPose, worstWho, worstPose >= 2 and "CLEAR" or "BLOCKED")
	worstAll = math.min(worstAll, worstPose)
end
out[#out + 1] = string.format("subjects checked: %d parts; overall closest %.2f", #subjects, worstAll)
return table.concat(out, "\n")
