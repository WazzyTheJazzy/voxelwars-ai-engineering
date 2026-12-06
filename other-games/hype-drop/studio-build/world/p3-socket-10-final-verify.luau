assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 socketing, chunk 10 (read-only): final verification after the clean-up, fresh reads.
--   A. every character template: parts, bones, scripts, height, feet y, facing, MeshId, map ids, A2 flags
--   B. RBX_ANIMSAVES layout, Workspace leftovers, Lighting values, part count under Workspace.Map
--   C. typed ContentProvider:PreloadAsync on every template Body and SurfaceAppearance
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local ContentProvider = game:GetService("ContentProvider")
local Lighting = game:GetService("Lighting")
local out = {}
local function add(s) out[#out + 1] = s end

local function a2Part(p)
	local ok = p.Anchored and not p.CanCollide and not p.CanQuery and not p.CanTouch and not p.CastShadow
	if p:IsA("MeshPart") then
		ok = ok and p.CollisionFidelity == Enum.CollisionFidelity.Box and p.RenderFidelity == Enum.RenderFidelity.Automatic and p.DoubleSided == false
	end
	return ok
end
local function bone(model, name)
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("Bone") and d.Name == name then return d end
	end
end

local templates = {}
local assets = ReplicatedStorage.Assets
for _, n in ipairs({ "FanRig_A", "FanRig_B", "FanRig_C", "FanRig_D", "FanPose_A", "FanPose_B", "FanPose_C", "FanPose_D" }) do table.insert(templates, assets.Crowd[n]) end
table.insert(templates, assets.Rigs.Volt)

add("== A. templates ==")
local allA2, totalScripts = true, 0
for _, model in ipairs(templates) do
	local body, root = model.Body, model:FindFirstChild("Root")
	local sa = body:FindFirstChildOfClass("SurfaceAppearance")
	local parts, bones, scripts, bad = 0, 0, 0, {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			parts += 1
			if not a2Part(d) then table.insert(bad, d.Name) end
		end
		if d:IsA("Bone") then bones += 1 end
		if d:IsA("LuaSourceContainer") then scripts += 1 end
	end
	totalScripts += scripts
	if #bad > 0 then allA2 = false end
	local feetY = body.Position.Y - body.Size.Y / 2
	local face = "rigid (look " .. string.format("%.0f,%.0f,%.0f", body.CFrame.LookVector.X, body.CFrame.LookVector.Y, body.CFrame.LookVector.Z) .. ")"
	local head, front = bone(model, "Head"), bone(model, "headfront")
	if head and front then
		local d = front.TransformedWorldCFrame.Position - head.TransformedWorldCFrame.Position
		face = string.format("headfront-Head z=%.3f => faces %s", d.Z, d.Z > 0 and "+Z" or "-Z")
	end
	add(string.format("%s | parts=%d bones=%d scripts=%d a2Bad=%d | primary=%s | h=%.3f feetY=%.3f | %s", model:GetFullName():gsub("ReplicatedStorage%.Assets%.", ""), parts, bones, scripts,
		#bad, model.PrimaryPart.Name, body.Size.Y, feetY, face))
	add(string.format("    size=(%.3f,%.3f,%.3f) mesh=%s fidelity=%s | color=%s normal=%s rough=%q metal=%q", body.Size.X, body.Size.Y, body.Size.Z,
		body.MeshId:gsub("rbxassetid://", ""), body.CollisionFidelity.Name, sa.ColorMap:gsub("rbxassetid://", ""), sa.NormalMap:gsub("rbxassetid://", ""),
		sa.RoughnessMap:gsub("rbxassetid://", ""), sa.MetalnessMap:gsub("rbxassetid://", "")))
end
add("A2 flags clean on every part: " .. tostring(allA2) .. "; scripts in templates: " .. totalScripts)

add("== B. layout and leftovers ==")
local saves = ServerStorage.RBX_ANIMSAVES
for _, c in ipairs(saves:GetChildren()) do
	local value = c:IsA("ObjectValue") and (c.Value and c.Value:GetFullName() or "nil") or "-"
	local clips = {}
	for _, k in ipairs(c:GetChildren()) do table.insert(clips, k.Name) end
	add(string.format("RBX_ANIMSAVES.%s (%s) Value=%s | %s", c.Name, c.ClassName, value, table.concat(clips, ", ")))
end
add("Rigs.Volt.AnimSaves -> " .. (assets.Rigs.Volt.AnimSaves.Value and assets.Rigs.Volt.AnimSaves.Value:GetFullName() or "nil"))
local kids = {}
for _, c in ipairs(workspace:GetChildren()) do table.insert(kids, c.Name) end
add("Workspace children: " .. table.concat(kids, ", "))
local mapParts = 0
local map = workspace:FindFirstChild("Map")
if map then
	for _, d in ipairs(map:GetDescendants()) do
		if d:IsA("BasePart") then mapParts += 1 end
	end
end
add("BaseParts under Workspace.Map: " .. mapParts .. " (Map exists: " .. tostring(map ~= nil) .. ")")
add(string.format("Lighting: ClockTime=%.2f Brightness=%.2f Ambient=%s OutdoorAmbient=%s", Lighting.ClockTime, Lighting.Brightness, tostring(Lighting.Ambient), tostring(Lighting.OutdoorAmbient)))
local fx = {}
for _, c in ipairs(Lighting:GetChildren()) do
	local enabled = c:IsA("PostEffect") and tostring(c.Enabled) or "-"
	table.insert(fx, c.ClassName .. ":" .. enabled)
end
add("Lighting children: " .. table.concat(fx, ", "))
local cam = workspace.CurrentCamera
add(string.format("Camera: pos=%s FOV=%.1f type=%s", tostring(cam.CFrame.Position), cam.FieldOfView, cam.CameraType.Name))

add("== C. typed preload ==")
local list = {}
for _, model in ipairs(templates) do
	table.insert(list, model.Body)
	table.insert(list, model.Body:FindFirstChildOfClass("SurfaceAppearance"))
end
local statuses = {}
local finished = false
task.spawn(function()
	ContentProvider:PreloadAsync(list, function(id, status) statuses[id] = status.Name end)
	finished = true
end)
local t0 = os.clock()
while not finished and os.clock() - t0 < 30 do task.wait(0.25) end
local ids = {}
for id in pairs(statuses) do table.insert(ids, id) end
table.sort(ids)
local counts = { Success = 0, Failure = 0, Other = 0 }
for _, id in ipairs(ids) do
	local s = statuses[id]
	if s == "Success" then counts.Success += 1 elseif s == "Failure" then counts.Failure += 1 else counts.Other += 1 end
	if s ~= "Success" then add("  " .. id .. " -> " .. s) end
end
add(string.format("preload finished=%s after %.1fs: %d ids reported, Success=%d Failure=%d other=%d", tostring(finished), os.clock() - t0, #ids, counts.Success, counts.Failure, counts.Other))
return table.concat(out, "\n")
