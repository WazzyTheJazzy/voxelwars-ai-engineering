assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3, DJ clips, probe 0b (read-only, run once): how the Animation Editor wrote the pilot's Crowd_Cheer poses (root Weight, easing).
local saves = game:GetService("ServerStorage").RBX_ANIMSAVES
local kfs
for _, ov in saves:GetChildren() do
	local k = ov:FindFirstChild("Crowd_Cheer")
	if k then kfs = k break end
end
local out = {}
local function p(s) table.insert(out, s) end
local okH, hh = pcall(function() return kfs.AuthoredHipHeight end)
p("Crowd_Cheer AuthoredHipHeight: " .. tostring(okH and hh or ("unreadable: " .. tostring(hh))))
local first
for _, kf in kfs:GetChildren() do
	if kf:IsA("Keyframe") and (not first or kf.Time < first.Time) then first = kf end
end
p("first keyframe Time=" .. first.Time .. " Name=" .. first.Name .. " children=" .. #first:GetChildren())
local n = 0
local function walk(pose, depth)
	n += 1
	if n > 8 then return end
	p(string.rep("  ", depth) .. pose.ClassName .. " '" .. pose.Name .. "' W=" .. tostring(pose.Weight) .. " ease=" .. tostring(pose.EasingStyle) .. "/" .. tostring(pose.EasingDirection))
	for _, c in pose:GetChildren() do
		if c:IsA("Pose") then walk(c, depth + 1) end
	end
end
for _, c in first:GetChildren() do if c:IsA("Pose") then walk(c, 1) end end
return table.concat(out, "\n")
