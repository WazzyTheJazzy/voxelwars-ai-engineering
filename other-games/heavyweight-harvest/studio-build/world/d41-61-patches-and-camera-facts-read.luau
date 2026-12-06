assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-61-patches-and-camera-facts-read.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY)
-- For the capture plan: the children of Map, the Patches (the player's gardens: soil, anchors, gate), the weigh-in stage objects and the Lighting values.
local out = {}
local map = workspace.Map
local names = {}
for _, c in map:GetChildren() do table.insert(names, c.Name .. "(" .. c.ClassName .. "," .. #c:GetDescendants() .. ")") end
table.insert(out, "Map: " .. table.concat(names, " "))
local patches = map:FindFirstChild("Patches")
if patches then
	for _, p in patches:GetChildren() do
		local kids = {}
		for _, c in p:GetChildren() do table.insert(kids, c.Name) end
		table.sort(kids)
		table.insert(out, string.format("%s (%s) pivot (%.1f, %.1f, %.1f) attrs %s kids %s", p.Name, p.ClassName, p:GetPivot().X, p:GetPivot().Y, p:GetPivot().Z, game:GetService("HttpService"):JSONEncode(p:GetAttributes()):sub(1, 100), table.concat(kids, ",")):sub(1, 400))
		if p.Name == "Patch1" then break end
	end
end
local stage = map.Hub.WeighStage
for _, n in { "WeighCameraMark", "ScalePlatform", "ScaleDisplay" } do
	local p = stage:FindFirstChild(n) :: BasePart?
	if p then
		table.insert(out, string.format("WeighStage.%s %s pos (%.2f, %.2f, %.2f) size (%.2f, %.2f, %.2f) look (%.3f, %.3f, %.3f)", n, p.ClassName, p.Position.X, p.Position.Y, p.Position.Z, p.Size.X, p.Size.Y, p.Size.Z, p.CFrame.LookVector.X, p.CFrame.LookVector.Y, p.CFrame.LookVector.Z))
	end
end
local L = game:GetService("Lighting")
table.insert(out, string.format("Lighting ClockTime %.3f Brightness %.2f Ambient %s OutdoorAmbient %s GeoLat %.1f", L.ClockTime, L.Brightness, tostring(L.Ambient), tostring(L.OutdoorAmbient), L.GeographicLatitude))
local kids = {}
for _, c in L:GetChildren() do table.insert(kids, c.Name .. ":" .. c.ClassName) end
table.insert(out, "Lighting children: " .. table.concat(kids, ", "))
local folks = {}
for _, c in workspace:GetChildren() do table.insert(folks, c.Name .. ":" .. c.ClassName) end
table.insert(out, "Workspace children: " .. table.concat(folks, ", "))
return table.concat(out, "\n")
