assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 1, chunk 8: Workspace.Map.Wings (A:972-977; rev 3 C3).
--   WingL at (-108, 12, -30), WingR at (108, 12, -30): Models cloned from ServerStorage.Templates.Arena.WingTower (Tower MeshPart + WingLights Neon Part with PointLight WingLight).
--   Both face +Z toward the crowd with the SAME rotation: C3's "WingR is a clone rotated 180 degrees" would turn it away from the crowd (report 11 issue table).
--   The template pivot is the identity and the Tower centre is the pivot, so centre y 12 puts the tower base on y 0 (height 24).
-- Run through execute_luau (Edit). Idempotent.
local ServerStorage = game:GetService("ServerStorage")
local template = ServerStorage.Templates.Arena.WingTower

local map = workspace.Map
local wings = map:FindFirstChild("Wings")
if not wings then
	wings = Instance.new("Folder")
	wings.Name = "Wings"
	wings.Parent = map
end

for _, spec in ipairs({ { "WingL", -108 }, { "WingR", 108 } }) do
	local old = wings:FindFirstChild(spec[1])
	if old then
		old:Destroy()
	end
	local wing = template:Clone()
	wing.Name = spec[1]
	wing.Parent = wings
	wing:PivotTo(CFrame.new(spec[2], 12, -30))
end

local lines = {}
for _, wing in ipairs(wings:GetChildren()) do
	local tower, lights = wing.Tower, wing.WingLights
	lines[#lines + 1] = string.format("%s: Tower %s size (%.3f, %.3f, %.3f) LookVector (%.2f, %.2f, %.2f) | WingLights %s Material %s | light %s Range %.0f Enabled %s",
		wing.Name, tostring(tower.Position), tower.Size.X, tower.Size.Y, tower.Size.Z, tower.CFrame.LookVector.X, tower.CFrame.LookVector.Y, tower.CFrame.LookVector.Z,
		tostring(lights.Position), tostring(lights.Material), lights.WingLight.Name, lights.WingLight.Range, tostring(lights.WingLight.Enabled))
end
return table.concat(lines, "\n")
