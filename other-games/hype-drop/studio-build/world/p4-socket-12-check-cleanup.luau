assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, chunk 12: destroys the temporary Workspace.P4_Check (the view clones of the arena templates used to find the pivot bug of chunk 11),
-- restores the Studio camera and reports what Workspace holds. Run through execute_luau (Edit).
local check = workspace:FindFirstChild("P4_Check")
if check then check:Destroy() end
local view = workspace:FindFirstChild("P4_View")
if view then view:Destroy() end
local cam = workspace.CurrentCamera
cam.FieldOfView = 70
cam.CFrame = CFrame.lookAt(Vector3.new(0, 14, 30), Vector3.new(0, 6, 0))
local left = {}
for _, c in ipairs(workspace:GetChildren()) do left[#left + 1] = c.ClassName .. " " .. c.Name end
table.sort(left)
return "Workspace now holds: " .. table.concat(left, " | ")
