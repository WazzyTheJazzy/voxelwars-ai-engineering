assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 4, world-builder run 5, chunk 1 (READ ONLY): survey for the story build.
--   (a) FanRig_B / FanRig_D facing at identity (task item 3, Story.RigYawOffset),
--   (b) the Volt rig template that StageFx.buildVolt clones into RivalView (task item 4, buglist #29).
-- Run through execute_luau (Edit). Writes nothing. Facing is read from the bones: the face points from the Head bone
-- toward the headfront bone; a Part's LookVector is always -Z at identity and says nothing about the mesh.
local RS = game:GetService("ReplicatedStorage")
local out = {}
local function f(v)
	return string.format("(%.3f, %.3f, %.3f)", v.X, v.Y, v.Z)
end
for _, name in ipairs({ "FanRig_B", "FanRig_D" }) do
	local m = RS.Assets.Crowd[name]
	local cf, size = m:GetBoundingBox()
	table.insert(out, name .. " PrimaryPart=" .. tostring(m.PrimaryPart and m.PrimaryPart.Name) .. " scale=" .. m:GetScale() .. " pivot " .. f(m:GetPivot().Position) .. " bboxC " .. f(cf.Position) .. " bboxSize " .. f(size))
	local head = m:FindFirstChild("Head", true)
	local front = m:FindFirstChild("headfront", true)
	if head and front then
		table.insert(out, "  face direction (headfront - Head) = " .. f(front.WorldPosition - head.WorldPosition))
	end
end
local volt = RS.Assets.Rigs.Volt
local cf, size = volt:GetBoundingBox()
table.insert(out, "Volt PrimaryPart=" .. tostring(volt.PrimaryPart and volt.PrimaryPart.Name) .. " pivot " .. f(volt:GetPivot().Position) .. " bboxC " .. f(cf.Position) .. " bboxSize " .. f(size) .. " scale " .. volt:GetScale())
local head = volt:FindFirstChild("Head", true)
local front = volt:FindFirstChild("headfront", true)
table.insert(out, "  face direction (headfront - Head) = " .. f(front.WorldPosition - head.WorldPosition))
for _, d in ipairs(volt:GetDescendants()) do
	if d:IsA("BasePart") then
		table.insert(out, "  " .. d.Name .. " pos " .. f(d.Position) .. " size " .. f(d.Size) .. " T=" .. d.Transparency .. " Anchored=" .. tostring(d.Anchored))
	elseif d:IsA("Bone") and (d.Name == "Hips" or d.Name == "Head" or d.Name == "neck" or d.Name == "LeftToeBase") then
		table.insert(out, "  bone " .. d.Name .. " world " .. f(d.WorldPosition))
	end
end
return table.concat(out, "\n")
