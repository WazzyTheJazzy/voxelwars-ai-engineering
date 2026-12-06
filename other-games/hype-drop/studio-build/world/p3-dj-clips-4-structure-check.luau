assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3, DJ clips, chunk 4 (read-only, run after chunk 3): structure of what this run created and the DJ_Groove loop seam.
-- read-only: structure of what this run created
local ServerStorage = game:GetService("ServerStorage")
local out = {}
local function p(s) table.insert(out, s) end
local rig = workspace:FindFirstChild("DJ_R15Rig")
local scripts = 0
for _, d in rig:GetDescendants() do if d:IsA("LuaSourceContainer") then scripts += 1 end end
p(string.format("Workspace.DJ_R15Rig: %s, PrimaryPart %s, root %s, look %s, anchored %s, scripts inside %d, descendants %d",
	rig.ClassName, tostring(rig.PrimaryPart), tostring(rig.HumanoidRootPart.Position), tostring(rig.HumanoidRootPart.CFrame.LookVector),
	tostring(rig.HumanoidRootPart.Anchored), scripts, #rig:GetDescendants()))
local saves = ServerStorage.RBX_ANIMSAVES
local holders = {}
for _, c in saves:GetChildren() do
	table.insert(holders, c.ClassName .. ":" .. c.Name .. "->" .. tostring(c:IsA("ObjectValue") and c.Value and c.Value:GetFullName()))
end
p("RBX_ANIMSAVES children (" .. #saves:GetChildren() .. "): " .. table.concat(holders, " | "))
local holder = saves:FindFirstChild("DJ_R15Rig")
p("holder " .. holder:GetFullName() .. " " .. holder.ClassName .. " Value=" .. holder.Value:GetFullName() .. " children=" .. #holder:GetChildren())
for _, k in holder:GetChildren() do
	local frames, poses, maxT, easing, weights0 = 0, 0, 0, {}, 0
	local times = {}
	for _, kf in k:GetChildren() do
		if kf:IsA("Keyframe") then
			frames += 1
			maxT = math.max(maxT, kf.Time)
			table.insert(times, string.format("%.2f", kf.Time))
			for _, pose in kf:GetDescendants() do
				if pose:IsA("Pose") then
					poses += 1
					easing[tostring(pose.EasingStyle) .. "/" .. tostring(pose.EasingDirection)] = true
					if pose.Weight == 0 then weights0 += 1 end
				end
			end
		end
	end
	table.sort(times, function(a, b) return tonumber(a) < tonumber(b) end)
	local e = {}
	for key in easing do table.insert(e, key) end
	p(string.format("  %s: %s keyframes=%d times=[%s] length=%.2f Loop=%s Priority=%s AuthoredHipHeight=%.3f poses=%d (%.0f per keyframe, %d with Weight 0) easing=%s",
		k.Name, k.ClassName, frames, table.concat(times, ","), maxT, tostring(k.Loop), tostring(k.Priority), k.AuthoredHipHeight, poses, poses / frames, weights0, table.concat(e, ",")))
end
-- loop seam: DJ_Groove first and last keyframes must be equal pose by pose
local groove = holder.DJ_Groove
local first, last
for _, kf in groove:GetChildren() do
	if kf.Time == 0 then first = kf elseif math.abs(kf.Time - 1) < 1e-6 then last = kf end
end
local maxDiff = 0
for _, pose in first:GetDescendants() do
	if pose:IsA("Pose") then
		local other = last:FindFirstChild(pose.Name, true)
		local a, b = pose.CFrame, other.CFrame
		maxDiff = math.max(maxDiff, (a.Position - b.Position).Magnitude, (a.LookVector - b.LookVector).Magnitude, (a.UpVector - b.UpVector).Magnitude)
	end
end
p(string.format("DJ_Groove seam: t=0 vs t=1 max pose difference %.6f", maxDiff))
return table.concat(out, "\n")
