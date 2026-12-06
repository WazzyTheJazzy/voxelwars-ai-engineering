assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, chunk 0f (read-only probes; run as separate execute_luau calls, merged here): (1) is Studio rendering? (RenderStepped must fire for
-- screen_capture to work; it read 0 while the window was covered and 22 in 1.5 s after tools/front.ps1 restored it), (2) what generate_material put in MaterialService,
-- (3) the Lighting values and the camera state (read only: Lighting is not part of this task).
local RunService = game:GetService("RunService")
local out = {}

-- 1. render probe
local n, h = 0, 0
local c1 = RunService.RenderStepped:Connect(function() n += 1 end)
local c2 = RunService.Heartbeat:Connect(function() h += 1 end)
task.wait(1.5)
c1:Disconnect()
c2:Disconnect()
out[#out + 1] = string.format("RenderStepped %d, Heartbeat %d in 1.5 s", n, h)

-- 2. MaterialService
local MS = game:GetService("MaterialService")
for _, c in ipairs(MS:GetDescendants()) do
	local line = c:GetFullName() .. " [" .. c.ClassName .. "]"
	if c:IsA("MaterialVariant") then
		line ..= string.format(" base=%s color=%s normal=%s rough=%s metal=%s tile=%.2f pattern=%s", tostring(c.BaseMaterial), c.ColorMap, c.NormalMap, c.RoughnessMap, c.MetalnessMap, c.StudsPerTile, tostring(c.MaterialPattern))
	end
	out[#out + 1] = line
end

-- 3. Lighting and camera
local L = game:GetService("Lighting")
local cam = workspace.CurrentCamera
local function c3(c) return string.format("%d,%d,%d", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255)) end
out[#out + 1] = string.format("Lighting: ClockTime %.1f Brightness %.1f Ambient %s OutdoorAmbient %s | camera %s pos (%.1f, %.1f, %.1f) fov %.0f",
	L.ClockTime, L.Brightness, c3(L.Ambient), c3(L.OutdoorAmbient), tostring(cam.CameraType), cam.CFrame.X, cam.CFrame.Y, cam.CFrame.Z, cam.FieldOfView)
return table.concat(out, "\n")
