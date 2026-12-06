assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-12-lanternfaces-and-tags.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY)
-- ServerStorage.Templates.LanternFaces (the six faces to copy for S4), ServerStorage.Templates, ReplicatedStorage.Assets, and every tag under ReplicatedStorage and ServerStorage (expected: none).
local out = {}
local CS = game:GetService("CollectionService")
local lf = game.ServerStorage.Templates.LanternFaces
local function fmt(v) return string.format("(%.3f, %.3f, %.3f)", v.X, v.Y, v.Z) end
table.insert(out, "LanternFaces: " .. #lf:GetChildren() .. " children; attrs " .. game:GetService("HttpService"):JSONEncode(lf:GetAttributes()) .. " tags " .. table.concat(CS:GetTags(lf), ","))
for _, c in lf:GetChildren() do
	local extra = ""
	if c:IsA("BasePart") then extra = string.format(" size %s mat %s cc=%s cq=%s ct=%s an=%s fid=%s color %s", fmt(c.Size), c.Material.Name, tostring(c.CanCollide), tostring(c.CanQuery), tostring(c.CanTouch), tostring(c.Anchored), c:IsA("UnionOperation") and c.CollisionFidelity.Name or "-", c.Color:ToHex()) end
	table.insert(out, "  " .. c.Name .. " (" .. c.ClassName .. ")" .. extra .. " attrs " .. game:GetService("HttpService"):JSONEncode(c:GetAttributes()) .. " tags [" .. table.concat(CS:GetTags(c), ",") .. "] children " .. #c:GetChildren())
end
local tpl = game.ServerStorage.Templates
table.insert(out, "Templates children: " .. table.concat((function() local t = {} for _, c in tpl:GetChildren() do table.insert(t, c.Name .. ":" .. c.ClassName) end return t end)(), ", "))
local assets = game.ReplicatedStorage.Assets
for _, c in assets:GetChildren() do table.insert(out, "Assets." .. c.Name .. " (" .. c.ClassName .. ") children " .. #c:GetChildren() .. " attrs " .. game:GetService("HttpService"):JSONEncode(c:GetAttributes())) end
-- tags on anything in RS or SS
local tagged = {}
for _, root in { game.ReplicatedStorage, game.ServerStorage } do
	for _, d in root:GetDescendants() do
		local t = CS:GetTags(d)
		if #t > 0 then table.insert(tagged, d:GetFullName() .. " [" .. table.concat(t, ",") .. "]") end
	end
end
table.insert(out, "tagged under RS/SS: " .. #tagged .. " " .. table.concat(tagged, "; "):sub(1, 400))
return table.concat(out, "\n")
