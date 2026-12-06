-- v2-28-capture-strip.luau  (world-builder, giant-pumpkin v2 drop 2, step 3b)  READ ONLY at rest: each call makes a temporary 12-stud pumpkin clone (V2Capture_Pumpkin_Temp) and exact voxel-box proxies of my
-- new unions (V2Capture_Proxies_Temp: a union answers a ray as its bounding box, so the beam would draw as a solid wall), lets my own new inert plain parts answer rays (CanQuery true), renders its rows, then
-- destroys the clone and the proxies and puts every CanQuery back, all inside the same call, so nothing temporary survives between calls.
-- Studio's screen_capture draws a white 3D viewport in this session (the UI overlay draws, the world does not), so the picture is rendered with one ray per pixel from the D-12 weigh-in pose:
-- eye = WeighCameraMark pulled back 0.5 x 12 = 6 studs along its look (WeighIn.beginFull: CameraBaseStuds 0, CameraPerDiameterStuds 0.5), looking at the middle of the 12-stud pumpkin and the display, FieldOfView 70.
-- Each strip returns rows ROW0..ROW1-1 as 3 hex characters per pixel (4 bits each of R, G, B; flat colour of the part hit x a warm lambert light x distance haze). Misses are sky. Parts at Transparency >= 0.95, the two
-- bunting lines, the patch FenceRuns and the PlazaBorder trim are skipped (their unions would answer as solid boxes). world/v2-28-png.mjs decodes the strips into the PNG.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local VIEW = "d12" -- d12 | front | trolleyE | trolleyW | gate | gateBack | spawn
local ROW0, ROW1 = 0, 39
local V = {
	d12 = { 844, 390, 70 }, front = { 290, 110, 60 }, trolleyE = { 290, 110, 60 }, trolleyW = { 290, 110, 60 },
	gate = { 290, 110, 60 }, gateBack = { 290, 110, 60 }, spawn = { 290, 110, 70 },
}
local W, H, FOV = V[VIEW][1], V[VIEW][2], V[VIEW][3]
local map = workspace.Map
local hub = map.Hub
local function hex(h)
	return Color3.fromRGB(tonumber(h:sub(2, 3), 16), tonumber(h:sub(4, 5), 16), tonumber(h:sub(6, 7), 16))
end

local temp = Instance.new("Folder")
temp.Name = "V2Capture_Proxies_Temp"
temp.Parent = workspace
local excl, restore = {}, {}
local clone
if VIEW == "d12" then
	clone = game.ReplicatedStorage.Assets.PumpkinPreview:Clone()
	clone.Name = "V2Capture_Pumpkin_Temp"
	clone.Parent = workspace
	clone:ScaleTo(12 / 7)
	clone:PivotTo(CFrame.new(0, 4, 19))
	for _, d in ipairs(clone:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CanQuery = true
			table.insert(excl, d) -- its unions answer as boxes: the voxel proxies below stand in
		end
	end
end
-- exact voxel boxes of a model, standing in for its union (a union answers a ray as its bounding box)
local function proxy(spec, pivotCF, scale, override)
	local vs = spec.vs * (scale or 1)
	for _, part in ipairs(spec.parts) do
		local partOrigin = spec.origin * (scale or 1) + part.offset * vs
		for _, b in ipairs(part.boxes) do
			local size = Vector3.new(b[5], b[6], b[7]) * vs
			local minCorner = partOrigin + Vector3.new(b[2], b[3], b[4]) * vs
			local p = Instance.new("Part")
			p.Size = size
			p.CFrame = pivotCF * CFrame.new(minCorner + size / 2)
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = true
			p.Color = hex((override and override[b[1]]) or spec.palette[b[1]])
			p.Name = part.name .. "_proxy"
			p.Parent = temp
		end
	end
end
local SPEC_STEPS = { vs = 1, origin = Vector3.new(-9, 0, 0), palette = {["W"]="#8a5a35", ["D"]="#6e4527", ["C"]="#f3e3c3", ["w"]="#9d6b46", ["c"]="#dfcfb0", ["O"]="#ef7d22", ["o"]="#da6a00", ["T"]="#2aa89c", ["t"]="#00958a", ["K"]="#e3699b", ["k"]="#ce5689"}, parts = {
	{ name = "Step3", offset = Vector3.new(0, 0, 0), boxes = { {"k",0,0,0,1,1,1}, {"K",1,0,0,4,1,5}, {"k",5,0,0,1,1,1}, {"K",0,0,1,1,1,3}, {"K",5,0,1,1,1,3}, {"k",0,0,4,1,1,1}, {"k",5,0,4,1,1,1}, {"c",0,1,0,6,1,1}, {"c",0,1,1,1,1,4}, {"C",1,1,1,4,1,3}, {"c",5,1,1,1,1,4}, {"c",1,1,4,4,1,1} } },
	{ name = "Step1", offset = Vector3.new(6, 0, 0), boxes = { {"D",0,0,0,1,2,1}, {"W",1,0,0,4,1,5}, {"D",5,0,0,1,2,1}, {"W",0,0,1,1,1,3}, {"W",5,0,1,1,1,3}, {"D",0,0,4,1,2,1}, {"D",5,0,4,1,2,1}, {"w",1,1,0,4,1,5}, {"w",0,1,1,1,1,3}, {"w",5,1,1,1,1,3}, {"o",0,2,0,1,1,1}, {"O",1,2,0,4,1,5}, {"o",5,2,0,1,1,1}, {"O",0,2,1,1,1,3}, {"O",5,2,1,1,1,3}, {"o",0,2,4,1,1,1}, {"o",5,2,4,1,1,1}, {"c",0,3,0,6,1,1}, {"c",0,3,1,1,1,4}, {"C",1,3,1,4,1,3}, {"c",5,3,1,1,1,4}, {"c",1,3,4,4,1,1} } },
	{ name = "Step2", offset = Vector3.new(12, 0, 0), boxes = { {"D",0,0,0,1,1,1}, {"W",1,0,0,4,1,5}, {"D",5,0,0,1,1,1}, {"W",0,0,1,1,1,3}, {"W",5,0,1,1,1,3}, {"D",0,0,4,1,1,1}, {"D",5,0,4,1,1,1}, {"t",0,1,0,1,1,1}, {"T",1,1,0,4,1,5}, {"t",5,1,0,1,1,1}, {"T",0,1,1,1,1,3}, {"T",5,1,1,1,1,3}, {"t",0,1,4,1,1,1}, {"t",5,1,4,1,1,1}, {"c",0,2,0,6,1,1}, {"c",0,2,1,1,1,4}, {"C",1,2,1,4,1,3}, {"c",5,2,1,1,1,4}, {"c",1,2,4,4,1,1} } },
} }
local SPEC_BEAM = { vs = 1, origin = Vector3.new(-9, 0, 5), palette = {["W"]="#8a5a35", ["D"]="#6e4527"}, parts = {
	{ name = "Beam", offset = Vector3.new(0, 0, 0), boxes = { {"D",0,0,0,1,12,1}, {"D",17,0,0,1,12,1}, {"D",1,10,0,1,2,1}, {"D",16,10,0,1,2,1}, {"D",2,11,0,14,1,1}, {"W",0,12,0,18,1,1}, {"D",6,13,0,1,3,1}, {"D",11,13,0,1,3,1}, {"W",6,16,0,6,1,1} } },
} }
local SPEC_BELL = { vs = 0.5, origin = Vector3.new(-0.75, 14, 4.75), palette = {["D"]="#6e4527", ["B"]="#c9a13b", ["b"]="#b68e23", ["L"]="#ddb450"}, parts = {
	{ name = "Bell", offset = Vector3.new(0, 0, 0), boxes = { {"b",0,0,0,3,1,1}, {"b",0,0,1,1,1,2}, {"D",1,0,1,1,1,1}, {"b",2,0,1,1,1,2}, {"b",1,0,2,1,1,1}, {"B",0,1,0,3,1,3}, {"B",1,2,0,1,1,3}, {"B",0,2,1,1,1,1}, {"B",2,2,1,1,1,1}, {"L",1,3,1,1,1,1} } },
} }
local SPEC_CART = { vs = 0.5, origin = Vector3.new(-2, 0, -1.5), palette = {["W"]="#8a5a35", ["D"]="#6e4527", ["H"]="#e2c25a", ["h"]="#b8933a"}, parts = {
	{ name = "Cart", offset = Vector3.new(0, 0, 0), boxes = { {"D",1,0,0,2,2,1}, {"D",5,0,0,2,2,1}, {"D",1,0,5,2,2,1}, {"D",5,0,5,2,2,1}, {"D",0,1,0,1,1,6}, {"D",3,1,0,2,1,1}, {"D",7,1,0,1,1,6}, {"W",1,1,1,6,1,4}, {"D",3,1,5,2,1,1}, {"W",0,2,0,8,1,1}, {"W",0,2,1,1,1,5}, {"H",1,2,1,6,1,1}, {"W",7,2,1,1,1,5}, {"h",1,2,2,6,1,1}, {"H",1,2,3,6,1,1}, {"h",1,2,4,6,1,1}, {"W",1,2,5,6,1,1} } },
} }
local SPEC_PUMPKIN = { vs = 0.5, origin = Vector3.new(-3.5, 0, -3.5), palette = {["B"]="#f0841c", ["S"]="#7a6232", ["L"]="#5c9a3c", ["F"]="#ffd35c", ["b"]="#db7100"}, parts = {
	{ name = "Body", offset = Vector3.new(0, 0, 0), boxes = { {"B",5,0,5,4,9,4}, {"B",6,1,2,2,8,3}, {"B",3,1,3,2,8,2}, {"B",9,1,3,2,8,2}, {"B",2,1,6,3,8,2}, {"B",9,1,6,3,8,2}, {"B",3,1,9,2,8,2}, {"B",6,1,9,2,8,3}, {"B",9,1,9,2,8,2}, {"B",6,2,1,2,6,1}, {"B",3,2,2,1,4,1}, {"B",10,2,2,1,4,1}, {"B",2,2,3,1,6,1}, {"B",5,2,3,1,6,2}, {"B",8,2,3,1,6,2}, {"B",11,2,3,1,6,1}, {"B",3,2,5,2,6,1}, {"B",9,2,5,2,6,1}, {"B",1,2,6,1,6,2}, {"B",12,2,6,1,6,2}, {"B",3,2,8,2,6,1}, {"B",9,2,8,2,6,1}, {"B",5,2,9,1,6,2}, {"B",8,2,9,1,6,2}, {"B",2,2,10,1,6,1}, {"B",11,2,10,1,6,1}, {"B",3,2,11,1,6,1}, {"B",10,2,11,1,6,1}, {"B",6,2,12,2,6,1}, {"B",2,3,2,1,4,1}, {"B",4,3,2,2,4,1}, {"B",8,3,2,2,4,1}, {"B",11,3,2,1,4,1}, {"B",2,3,4,1,4,2}, {"B",11,3,4,1,4,2}, {"B",1,3,5,1,4,1}, {"B",12,3,5,1,4,1}, {"B",0,3,6,1,4,2}, {"B",13,3,6,1,4,2}, {"B",1,3,8,2,4,1}, {"B",11,3,8,2,4,1}, {"B",2,3,9,1,4,1}, {"B",11,3,9,1,4,1}, {"B",2,3,11,1,4,1}, {"B",4,3,11,2,4,1}, {"B",8,3,11,2,4,1}, {"B",11,3,11,1,4,1}, {"B",5,3,12,1,4,1}, {"B",8,3,12,1,4,1}, {"B",6,3,13,2,4,1}, {"B",6,4,0,2,3,1}, {"B",5,4,1,1,2,1}, {"B",8,4,1,1,2,1}, {"B",1,4,3,1,2,1}, {"B",12,4,3,1,2,1}, {"B",1,4,10,1,2,1}, {"B",12,4,10,1,2,1}, {"B",3,4,12,1,2,1}, {"B",10,4,12,1,2,1}, {"B",3,5,1,1,1,1}, {"B",10,5,1,1,1,1}, {"B",3,7,2,1,1,1}, {"B",10,7,2,1,1,1}, {"B",5,9,5,4,1,1}, {"B",5,9,6,1,1,3}, {"B",8,9,6,1,1,3}, {"B",6,9,8,2,1,1} } },
	{ name = "Ribs", offset = Vector3.new(0, 0, 0), boxes = { {"b",6,0,4,2,1,1}, {"b",4,0,6,1,1,2}, {"b",9,0,6,1,1,2}, {"b",6,0,9,2,1,1}, {"b",5,1,3,1,1,2}, {"b",8,1,3,1,1,2}, {"b",3,1,5,2,1,1}, {"b",9,1,5,2,1,1}, {"b",3,1,8,2,1,1}, {"b",9,1,8,2,1,1}, {"b",5,1,9,1,1,2}, {"b",8,1,9,1,1,2}, {"b",4,2,2,2,1,1}, {"b",8,2,2,2,1,1}, {"b",2,2,4,1,1,2}, {"b",11,2,4,1,1,2}, {"b",2,2,8,1,1,2}, {"b",11,2,8,1,1,2}, {"b",4,2,11,2,1,1}, {"b",8,2,11,2,1,1}, {"b",1,3,4,1,4,1}, {"b",12,3,4,1,4,1}, {"b",1,3,9,1,4,1}, {"b",12,3,9,1,4,1}, {"b",4,3,12,1,4,1}, {"b",9,3,12,1,4,1}, {"b",4,4,1,1,2,1}, {"b",9,4,1,1,2,1}, {"b",5,7,2,1,1,1}, {"b",8,7,2,1,1,1}, {"b",2,7,4,1,1,2}, {"b",11,7,4,1,1,2}, {"b",2,7,8,1,1,2}, {"b",11,7,8,1,1,2}, {"b",4,7,11,2,1,1}, {"b",8,7,11,2,1,1}, {"b",5,8,3,1,1,2}, {"b",8,8,3,1,1,2}, {"b",3,8,5,2,1,1}, {"b",9,8,5,2,1,1}, {"b",3,8,8,2,1,1}, {"b",9,8,8,2,1,1}, {"b",5,8,9,1,1,2}, {"b",8,8,9,1,1,2}, {"b",6,9,4,2,1,1}, {"b",4,9,6,1,1,2}, {"b",9,9,6,1,1,2}, {"b",6,9,9,2,1,1} } },
	{ name = "Face", offset = Vector3.new(0, 0, 0), boxes = { {"F",6,3,0,2,1,1}, {"F",4,3,1,2,1,1}, {"F",8,3,1,2,1,1}, {"F",3,4,1,1,1,1}, {"F",10,4,1,1,1,1}, {"F",4,6,1,2,1,1}, {"F",8,6,1,2,1,1}, {"F",3,6,2,1,1,1}, {"F",10,6,2,1,1,1}, {"F",4,7,2,1,1,1}, {"F",9,7,2,1,1,1} } },
	{ name = "Stem", offset = Vector3.new(0, 0, 0), boxes = { {"S",6,9,6,2,3,2}, {"S",7,12,6,2,1,2} } },
	{ name = "Leaf", offset = Vector3.new(0, 0, 0), boxes = { {"L",3,10,4,2,1,2}, {"L",5,10,5,1,1,2}, {"L",4,10,6,1,1,1} } },
} }
local SPEC_ROPE = { vs = 0.5, origin = Vector3.new(-4, -1, -0.25), palette = {["J"]="#c9a46a", ["j"]="#b69158"}, parts = {
	{ name = "Rope", offset = Vector3.new(0, 0, 0), boxes = { {"J",0,0,0,1,1,1}, {"J",15,0,0,1,1,1}, {"j",0,1,0,1,1,1}, {"j",15,1,0,1,1,1}, {"J",0,2,0,1,1,1}, {"J",15,2,0,1,1,1}, {"j",0,3,0,1,1,1}, {"j",15,3,0,1,2,1}, {"J",0,4,0,1,1,1}, {"j",1,4,0,1,1,1}, {"J",2,4,0,1,1,1}, {"j",3,4,0,1,1,1}, {"J",4,4,0,1,1,1}, {"j",5,4,0,1,1,1}, {"J",6,4,0,1,1,1}, {"j",7,4,0,1,1,1}, {"J",8,4,0,1,1,1}, {"j",9,4,0,1,1,1}, {"J",10,4,0,1,1,1}, {"j",11,4,0,1,1,1}, {"J",12,4,0,1,1,1}, {"j",13,4,0,1,1,1}, {"J",14,4,0,1,1,1} } },
} }

proxy(SPEC_STEPS, CFrame.new(19, 1, 18))
proxy(SPEC_BEAM, CFrame.new(19, 1, 18))
proxy(SPEC_BELL, CFrame.new(19, 1, 18))
if VIEW == "d12" then
	proxy(SPEC_PUMPKIN, CFrame.new(0, 4, 19), 12 / 7, { F = "#f0841c" }) -- the temporary 12-stud Patch Pumpkin on the platform, as the voxel model
end
local TROLLEYS = {
	{ 1, -15.65, 6.35, 0, 2.959 / 7, { B = "#e0661a", b = "#cb5300", F = "#e0661a" } },
	{ 2, 15.85, -6.65, 90, 4.228 / 7, { B = "#d8452b", b = "#c32f14", F = "#d8452b" } },
	{ 3, 21.35, -10.4, 90, 5 / 7, { B = "#7f98a8", b = "#6d8695", F = "#7f98a8" } },
}
for _, t in ipairs(TROLLEYS) do
	proxy(SPEC_CART, CFrame.new(t[2], 1, t[3]) * CFrame.Angles(0, math.rad(t[4]), 0))
	proxy(SPEC_PUMPKIN, CFrame.new(t[2], 2.5, t[3]), t[5], t[6])
end
for _, patch in ipairs(map.Patches:GetChildren()) do
	local rail = patch:FindFirstChild("Gate") and patch.Gate:FindFirstChild("RibbonRail")
	if rail then
		proxy(SPEC_ROPE, rail.RailBoard.CFrame)
	end
end
for _, d in ipairs(map:GetDescendants()) do
	if d:IsA("BasePart") then
		local n = d.Name
		if d.Transparency >= 0.95 or n:find("Bunting") or n == "FenceRun" or n == "PlazaBorder" then
			table.insert(excl, d)
		end
	end
end
for _, d in ipairs(map:GetDescendants()) do
	if d:IsA("BasePart") then
		local top = d:FindFirstAncestor("Podium") or d:FindFirstAncestor("GrowerTrolleys") or d:FindFirstAncestor("RibbonRail")
		if top then
			if d:IsA("UnionOperation") then
				table.insert(excl, d) -- answers as its bounding box; the proxies stand in
			elseif not d.CanQuery then
				d.CanQuery = true
				restore[#restore + 1] = d
			end
		end
	end
end

local cam
if VIEW == "d12" then
	local mark = hub.WeighStage.WeighCameraMark
	local eye = mark.Position - mark.CFrame.LookVector * (0 + 12 * 0.5)
	local centre = Vector3.new(0, 4, 19) + Vector3.new(0, 5 / 2 * (12 / 7), 0)
	cam = CFrame.lookAt(eye, (centre + hub.WeighStage.ScaleDisplay.Position) / 2)
elseif VIEW == "front" then
	cam = CFrame.lookAt(Vector3.new(19, 6.2, 3), Vector3.new(19, 6, 21))
elseif VIEW == "trolleyE" then
	cam = CFrame.lookAt(Vector3.new(8, 7.5, -1), Vector3.new(18, 3.5, -9))
elseif VIEW == "trolleyW" then
	cam = CFrame.lookAt(Vector3.new(-6, 7.5, 1), Vector3.new(-15, 3.5, 7.5))
elseif VIEW == "gate" then
	cam = CFrame.lookAt(Vector3.new(26, 5.5, -40), Vector3.new(36.4, 9, -40))
elseif VIEW == "gateBack" then
	cam = CFrame.lookAt(Vector3.new(46, 7, -40), Vector3.new(36.4, 10, -40))
else
	cam = CFrame.lookAt(Vector3.new(0, 6.2, 0), Vector3.new(19, 5, 20))
end
local FOV_T = math.tan(math.rad(FOV / 2))
local ASPECT = W / H
local SUN = Vector3.new(-0.5, 0.72, -0.45).Unit
local SKYLO, SKYHI = Vector3.new(207, 227, 242), Vector3.new(96, 154, 224)

local ok, result = pcall(function()
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = excl
	local rows = {}
	for j = ROW0, ROW1 - 1 do
		local ny = 1 - 2 * (j + 0.5) / H
		local row = table.create(W)
		for i = 0, W - 1 do
			local nx = 2 * (i + 0.5) / W - 1
			local dir = (cam.LookVector + cam.RightVector * (nx * FOV_T * ASPECT) + cam.UpVector * (ny * FOV_T)).Unit
			local r = workspace:Raycast(cam.Position, dir * 900, rp)
			local R, G, B
			if r then
				local col = r.Instance.Color
				local lit = 0.5 + 0.5 * math.max(0, r.Normal:Dot(SUN))
				local haze = math.clamp((r.Distance - 120) / 700, 0, 0.75)
				R = col.R * 255 * lit * 1.02
				G = col.G * 255 * lit * 0.96
				B = col.B * 255 * lit * 0.88
				R, G, B = R + (SKYLO.X - R) * haze, G + (SKYLO.Y - G) * haze, B + (SKYLO.Z - B) * haze
			else
				local t = math.clamp(dir.Y * 2.2, 0, 1)
				R, G, B = SKYLO.X + (SKYHI.X - SKYLO.X) * t, SKYLO.Y + (SKYHI.Y - SKYLO.Y) * t, SKYLO.Z + (SKYHI.Z - SKYLO.Z) * t
			end
			row[i + 1] = string.format("%x%x%x", math.clamp(math.floor(R / 17 + 0.5), 0, 15), math.clamp(math.floor(G / 17 + 0.5), 0, 15), math.clamp(math.floor(B / 17 + 0.5), 0, 15))
		end
		rows[#rows + 1] = table.concat(row)
	end
	return table.concat(rows, "\n")
end)
temp:Destroy()
if clone then clone:Destroy() end
for _, p in ipairs(restore) do
	p.CanQuery = false
end
if not ok then
	error(result)
end
return result
