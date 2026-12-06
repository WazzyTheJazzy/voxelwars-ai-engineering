-- d5-98-final-state.luau (world-builder, giant-pumpkin v2 drop 5 step 0: the world audit, report 120). READ-ONLY (Edit). Writes nothing.
-- The state this audit leaves: workspace roots, Map layout and part count, the camera, lighting, ServerStorage roots, and that no probe, capture clone or test object exists anywhere.
local out = {}
local kids = {}
for _, c in ipairs(workspace:GetChildren()) do table.insert(kids, c.Name .. ":" .. c.ClassName) end
table.insert(out, "Workspace children: " .. table.concat(kids, ", "))
local parts = 0
for _, d in ipairs(workspace.Map:GetDescendants()) do if d:IsA("BasePart") then parts += 1 end end
table.insert(out, string.format("Map Layout %s, BaseParts under Map %d", tostring(workspace.Map:GetAttribute("Layout")), parts))
local cam = workspace.CurrentCamera
table.insert(out, string.format("Camera (%.1f, %.1f, %.1f) FOV %d %s", cam.CFrame.Position.X, cam.CFrame.Position.Y, cam.CFrame.Position.Z, cam.FieldOfView, tostring(cam.CameraType)))
local L = game:GetService("Lighting")
table.insert(out, string.format("Lighting ClockTime %.1f Brightness %.2f Ambient %s OutdoorAmbient %s", L.ClockTime, L.Brightness, tostring(L.Ambient), tostring(L.OutdoorAmbient)))
local ss = {}
for _, c in ipairs(game:GetService("ServerStorage"):GetChildren()) do table.insert(ss, c.Name .. ":" .. #c:GetDescendants()) end
table.insert(out, "ServerStorage: " .. table.concat(ss, ", "))
local stray = {}
for _, d in ipairs(game:GetDescendants()) do
	local n = d.Name
	if (string.find(n, "Probe") or string.find(n, "Capture") or string.find(n, "d5_") or string.find(n, "D5")) and not d:IsA("Script") and not d:IsA("ModuleScript") and not d:IsA("LocalScript") then table.insert(stray, d:GetFullName()) end
end
table.insert(out, "instances named like a probe or capture rig: " .. #stray .. (#stray > 0 and (" " .. table.concat(stray, "; ")) or ""))
local cg = game:GetService("CoreGui")
local ok, n = pcall(function() return #cg:GetChildren() end)
table.insert(out, "CoreGui children visible to this script: " .. tostring(ok and n or "not readable"))
return table.concat(out, "\n")
