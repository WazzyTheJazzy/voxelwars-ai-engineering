assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, view chunk 5 (inspection only; run twice, before and after chunk 11): clones the arena templates into the temporary Workspace.P4_Check at z 250
-- with model:PivotTo(CFrame.new(x, y, z)), the way Phase 0 will place them, so screen_capture from +Z (camera at z 262 / 286) shows which side faces the crowd.
-- Before chunk 11 the sky head showed its back (a plain dark sphere) because the template pivot carried the 180 deg turn; after it the cyan lens, the barricade's magenta rail
-- and the tower's cyan WingLights strip face +Z. Destroyed by chunk 12.
local ServerStorage = game:GetService("ServerStorage")
local arenaT = ServerStorage.Templates.Arena
local old = workspace:FindFirstChild("P4_Check")
if old then old:Destroy() end
local view = Instance.new("Folder")
view.Name = "P4_Check"
view.Parent = workspace
local function put(model, name, pos)
	local c = model:Clone()
	c.Name = name
	c.Parent = view
	c:PivotTo(CFrame.new(pos))
	return c
end
put(arenaT.Barricade, "Barricade", Vector3.new(400, 85.5, 250))
put(arenaT.SkyHead, "SkyHead", Vector3.new(408, 86.5, 250))
put(arenaT.WingTower, "WingTower", Vector3.new(420, 96, 250))
workspace.CurrentCamera.FieldOfView = 50
return "check scene at z 250"
