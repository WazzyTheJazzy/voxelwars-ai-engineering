assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 follow-up, chunk 14d: destroys this follow-up's temporary Workspace.P4_Banner and puts the Studio camera back to what it was when the follow-up started
-- (the Game Master's look setup: pos (780, 13, -8), looking down -Z with a 0.029 downward tilt, Fov 45, Scriptable). The Game Master's own Workspace.P4_Look is NOT touched.
local view = workspace:FindFirstChild("P4_Banner")
if view then view:Destroy() end
local cam = workspace.CurrentCamera
local pos = Vector3.new(780, 13, -8)
cam.CFrame = CFrame.lookAt(pos, pos + Vector3.new(0, -0.029, -1))
cam.FieldOfView = 45
local ws = {}
for _, c in ipairs(workspace:GetChildren()) do ws[#ws + 1] = c.ClassName .. " " .. c.Name end
table.sort(ws)
local look = workspace:FindFirstChild("P4_Look")
return string.format("Workspace now holds: %s | P4_Look still there with %d descendants | camera %s pos (%.2f, %.2f, %.2f) fov %.0f",
	table.concat(ws, " | "), look and #look:GetDescendants() or -1, tostring(cam.CameraType), cam.CFrame.X, cam.CFrame.Y, cam.CFrame.Z, cam.FieldOfView)
