assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 5, world-builder run 6, chunk 11: destroy every temporary instance of this run, restore the camera exactly as found (Scriptable, (0, 14, 30), FOV 70), prove the place is as found.
-- Start of run (chunk 0, inline): Workspace = Map, Terrain, Camera; Map 340 BaseParts; 38 LuaSourceContainers, 1,288,946 bytes (36 game scripts 1,273,643 + ServerStorage.AgentHelpers 15,303);
-- camera Scriptable CFrame (0,14,30, 1,0,0, 0,0.948683262,0.316228062, 0,-0.316228062,0.948683262), Focus (0,7.67543888,11.0263348), FOV 70.
for _, name in { "C5_W6_Capture", "C5_W6_View", "C5_W6_Scratch", "C5_PlayCheck", "C5_PlayCheck2" } do
	local o = workspace:FindFirstChild(name)
	if o then o:Destroy() end
end
for _, c in ipairs(game.ServerStorage:GetChildren()) do
	if c.Name == "C5W6Scene" then c:Destroy() end
end
local cam = workspace.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable
cam.FieldOfView = 70
cam.CFrame = CFrame.new(0, 14, 30, 1, 0, -0, -0, 0.948683262, 0.316228062, 0, -0.316228062, 0.948683262)
cam.Focus = CFrame.new(0, 7.67543888, 11.0263348, 1, 0, 0, 0, 1, 0, 0, 0, 1)
local out = {}
local kids = {}
for _, c in ipairs(workspace:GetChildren()) do table.insert(kids, c.ClassName .. " " .. c.Name) end
table.insert(out, "Workspace children: " .. table.concat(kids, ", "))
local mapParts = 0
for _, o in ipairs(workspace.Map:GetDescendants()) do if o:IsA("BasePart") then mapParts += 1 end end
table.insert(out, "Workspace.Map BaseParts: " .. mapParts)
local allParts = 0
for _, o in ipairs(workspace:GetDescendants()) do if o:IsA("BasePart") then allParts += 1 end end
table.insert(out, "Workspace BaseParts (incl. Terrain, which is a BasePart): " .. allParts)
table.insert(out, string.format("camera type %s cf %s fov %.1f", cam.CameraType.Name, tostring(cam.CFrame.Position), cam.FieldOfView))
local ss = {}
for _, c in ipairs(game.ServerStorage:GetChildren()) do table.insert(ss, c.ClassName .. " " .. c.Name) end
table.insert(out, "ServerStorage: " .. table.concat(ss, ", "))
local list = {}
local bytes = 0
for _, o in ipairs(game:GetDescendants()) do
	if o:IsA("LuaSourceContainer") then table.insert(list, o); bytes += #o.Source end
end
table.sort(list, function(a, b) return a:GetFullName() < b:GetFullName() end)
local h = 2166136261
local function feed(s: string)
	for i = 1, #s do
		h = bit32.bxor(h, string.byte(s, i))
		h = (h * 16777619) % 4294967296
	end
end
local game36, gameBytes = 0, 0
for _, o in ipairs(list) do
	feed(o:GetFullName())
	feed("\0")
	feed(o.Source)
	if not o:GetFullName():find("^ServerStorage.AgentHelpers") then game36 += 1; gameBytes += #o.Source end
end
table.insert(out, string.format("LuaSourceContainers %d, %d bytes (game scripts excluding ServerStorage.AgentHelpers: %d, %d bytes), FNV-1a(path NUL source, sorted by full name) %08x", #list, bytes, game36, gameBytes, h))
return table.concat(out, "\n")
