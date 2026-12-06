assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, clean-up chunk: destroys the 15 raw Meshy imports (their MeshParts are now in the templates) and this cycle's own temporary
-- scenes Workspace.P4_Stage and Workspace.P4_View, then restores the Studio camera. Guarded: nothing is deleted unless all five venue templates and the three
-- arena models exist. Leaves Workspace with Baseplate, SpawnLocation, DJ_R15Rig, Camera and Terrain only. Run through execute_luau (Edit).
local ServerStorage = game:GetService("ServerStorage")
local templates = ServerStorage.Templates
for _, v in ipairs({ "garage", "club", "festival", "stadium", "space" }) do
	assert(templates.Venues:FindFirstChild(v), "venue template missing: " .. v)
end
for _, a in ipairs({ "Barricade", "SkyHead", "WingTower", "Lattice", "CrowdStrip1", "CrowdStrip2" }) do
	assert(templates.Arena:FindFirstChild(a), "arena template missing: " .. a)
end

local IMPORTS = { "arena.Barricade", "arena.SkyHead", "arena.WingTower", "garage.Shell", "garage.Props", "garage.StringBulbs", "club.Shell", "club.NeonArch",
	"festival.Shell", "festival.Flags", "festival.FestoonLights", "stadium.Shell", "stadium.LampHousing", "space.ChromeArch", "space.Planet" }
local removed = {}
for _, n in ipairs(IMPORTS) do
	local inst = workspace:FindFirstChild(n)
	if inst then
		inst:Destroy()
		removed[#removed + 1] = n
	end
end
for _, n in ipairs({ "P4_Stage", "P4_View" }) do
	local inst = workspace:FindFirstChild(n)
	if inst then
		inst:Destroy()
		removed[#removed + 1] = n
	end
end

local cam = workspace.CurrentCamera
cam.FieldOfView = 70
cam.CFrame = CFrame.lookAt(Vector3.new(0, 14, 30), Vector3.new(0, 6, 0))

local left = {}
for _, c in ipairs(workspace:GetChildren()) do left[#left + 1] = c.ClassName .. " " .. c.Name end
table.sort(left)
return "removed " .. #removed .. ": " .. table.concat(removed, ", ") .. "\nWorkspace now holds: " .. table.concat(left, " | ")
