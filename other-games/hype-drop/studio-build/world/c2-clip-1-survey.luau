assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Cycle 2 (clip fix for the six new Meshy clips), chunk 1: READ-ONLY survey of ServerStorage.RBX_ANIMSAVES and the Workspace import models.
-- Lists every entry by its child index (entries 6-11 are the new imports, each an ObjectValue named "Scene" pointing at a Workspace model named
-- "Scene"), its Value, and every KeyframeSequence under it (name, keyframes, Length, Loop, Priority, AuthoredHipHeight). Also the Workspace children
-- and the Studio camera as found (the camera must be left as found).
local SS = game:GetService("ServerStorage")
local out = {}
local function add(line: string)
	table.insert(out, line)
end

local cam = workspace.CurrentCamera
add(string.format("camera as found: type %s, pos %s, look %s, fov %.1f", cam.CameraType.Name, tostring(cam.CFrame.Position), tostring(cam.CFrame.LookVector), cam.FieldOfView))

local saves = SS:FindFirstChild("RBX_ANIMSAVES")
assert(saves, "ServerStorage.RBX_ANIMSAVES is missing")
add("RBX_ANIMSAVES is a " .. saves.ClassName .. " with " .. #saves:GetChildren() .. " children")
for index, entry in saves:GetChildren() do
	local value = "-"
	if entry:IsA("ObjectValue") then
		value = if entry.Value then (entry.Value:GetFullName() .. " <" .. entry.Value.ClassName .. ">") else "nil"
	end
	local kids = {}
	for _, child in entry:GetChildren() do
		if child:IsA("KeyframeSequence") then
			local keyframes = child:GetKeyframes()
			local last = 0
			for _, keyframe in keyframes do
				last = math.max(last, keyframe.Time)
			end
			table.insert(kids, string.format("%s[%d kf, %.3f s, Loop %s, %s, hip %.3f]", child.Name, #keyframes, last, tostring(child.Loop), child.Priority.Name, child.AuthoredHipHeight))
		else
			table.insert(kids, child.Name .. "(" .. child.ClassName .. ")")
		end
	end
	add(string.format("%d. %s (%s) -> %s : %s", index, entry.Name, entry.ClassName, value, table.concat(kids, "; ")))
end

local names = {}
for _, child in workspace:GetChildren() do
	table.insert(names, child.Name .. "(" .. child.ClassName .. ")")
end
add("Workspace children: " .. table.concat(names, ", "))
return table.concat(out, "\n")
