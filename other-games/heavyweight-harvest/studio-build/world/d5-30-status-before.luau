assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-30-status-before.luau (world-builder, giant-pumpkin v2 drop 4 follow-up 125, trail fences; Edit, READ ONLY): the state this run starts from.
local SS = game:GetService("ServerStorage")
local out = {}
local map = workspace.Map
local parts = 0
for _, d in ipairs(map:GetDescendants()) do if d:IsA("BasePart") then parts += 1 end end
table.insert(out, string.format("Layout %s; Map BaseParts %d; FestivalField Status %s", tostring(map:GetAttribute("Layout")), parts, tostring(map.FestivalField:GetAttribute("Status"))))
table.insert(out, "_G.D4Install: " .. typeof((_G :: any).D4Install))
local pk = SS:FindFirstChild("SeasonParked")
local pkn = {}
if pk then for _, c in ipairs(pk:GetChildren()) do table.insert(pkn, c.Name) end end
table.insert(out, "SeasonParked: " .. #pkn .. " pieces: " .. table.concat(pkn, ", "))
table.insert(out, "Entrance children: " .. (function() local t = {} for _, c in ipairs(map.FestivalField.Entrance:GetChildren()) do table.insert(t, c.Name) end return table.concat(t, ", ") end)())
local cam = workspace.CurrentCamera
local c = { cam.CFrame:GetComponents() }
table.insert(out, string.format("Camera CFrame %s | Focus %s | FOV %d | %s", table.concat(c, ","), tostring(cam.Focus.Position), cam.FieldOfView, tostring(cam.CameraType)))
local f4 = map.Hub.People.Fairgoer4
table.insert(out, "Fairgoer4 pivot " .. tostring(f4:GetPivot()) .. " | attrs Role " .. tostring(f4:GetAttribute("Role")) .. " Home " .. tostring(f4:GetAttribute("Home")))
local cc = {}
for _, d in ipairs(f4:GetDescendants()) do if d:IsA("BasePart") then table.insert(cc, d.Name .. "=" .. tostring(d.CanCollide) .. (d.Anchored and "A" or "u")) end end
table.insert(out, "Fairgoer4 parts CanCollide: " .. table.concat(cc, " "))
return table.concat(out, "\n")
