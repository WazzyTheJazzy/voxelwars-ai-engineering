-- d5-01-baseline.luau (world-builder, giant-pumpkin v2 drop 5 step 0: the world audit, report 120). READ-ONLY (Edit).
-- Records: place ids, play state, the Map attributes, part counts per folder (and per second-level folder), lighting values,
-- the camera (so it can be restored), and the tag census. Writes nothing.
local CS = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local function plain(v)
	local t = typeof(v)
	if t == "string" or t == "number" or t == "boolean" then return v end
	return tostring(v)
end
local function attrs(inst)
	local o = {}
	for k, v in pairs(inst:GetAttributes()) do o[k] = plain(v) end
	return o
end
local function countParts(root)
	local n, u, m = 0, 0, 0
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") then
			n += 1
			if d:IsA("UnionOperation") then u += 1 elseif d:IsA("MeshPart") then m += 1 end
		end
	end
	return { parts = n, unions = u, meshparts = m }
end

local out = {}
out.ids = { GameId = game.GameId, PlaceId = game.PlaceId, isRunning = RunService:IsRunning(), isEdit = RunService:IsEdit() }
out.workspaceChildren = {}
for _, c in ipairs(workspace:GetChildren()) do table.insert(out.workspaceChildren, c.Name .. ":" .. c.ClassName) end

local map = workspace:FindFirstChild("Map")
if not map then return "NO Workspace.Map" end
out.mapAttrs = attrs(map)
out.mapTotal = countParts(map)
out.mapChildren = {}
for _, c in ipairs(map:GetChildren()) do
	local e = { name = c.Name, class = c.ClassName, attrs = attrs(c) }
	local cp = countParts(c)
	e.parts = cp.parts; e.unions = cp.unions; e.meshparts = cp.meshparts
	if c:IsA("BasePart") then e.parts = 1 end
	e.kids = {}
	for _, k in ipairs(c:GetChildren()) do
		local kc = countParts(k)
		table.insert(e.kids, k.Name .. ":" .. k.ClassName .. ":" .. (k:IsA("BasePart") and 1 or kc.parts))
	end
	table.insert(out.mapChildren, e)
end

local outside = 0
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("BasePart") and not d:IsDescendantOf(map) then outside += 1 end
end
out.basePartsOutsideMap = outside

out.lighting = {
	ClockTime = Lighting.ClockTime, Brightness = Lighting.Brightness,
	Ambient = tostring(Lighting.Ambient), OutdoorAmbient = tostring(Lighting.OutdoorAmbient),
	GlobalShadows = Lighting.GlobalShadows, FogStart = Lighting.FogStart, FogEnd = Lighting.FogEnd,
}
local atm = Lighting:FindFirstChildOfClass("Atmosphere")
if atm then out.atmosphere = { Density = atm.Density, Offset = atm.Offset, Haze = atm.Haze, Glare = atm.Glare } end
local ter = workspace.Terrain
out.terrain = { WaterColor = tostring(ter.WaterColor), WaterTransparency = ter.WaterTransparency, WaterWaveSize = ter.WaterWaveSize }

local cam = workspace.CurrentCamera
out.camera = {
	cf = { cam.CFrame:GetComponents() }, focus = { cam.Focus:GetComponents() }, fov = cam.FieldOfView,
	camType = tostring(cam.CameraType), subject = cam.CameraSubject and cam.CameraSubject:GetFullName() or "nil",
	viewport = tostring(cam.ViewportSize),
}

local census = {}
for _, tag in ipairs({ "Patch", "PatchSlot", "FreePatchDecor", "FairNpc", "GrowerPumpkin", "SeasonalDecor", "CameraPoint", "CountryMover", "PrizeBed" }) do
	census[tag] = #CS:GetTagged(tag)
end
out.tags = census
local spawns = {}
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("SpawnLocation") then table.insert(spawns, d:GetFullName() .. " enabled=" .. tostring(d.Enabled)) end
end
out.spawns = spawns
return HttpService:JSONEncode(out)
