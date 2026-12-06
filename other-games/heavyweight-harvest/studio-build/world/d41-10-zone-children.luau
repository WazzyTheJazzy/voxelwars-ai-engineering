assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-10-zone-children.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY)
-- The direct children of Hub, FairPaths, FestivalField and Ground (floor parts the FolkMarks go on, their positions and sizes). (A first version of this chunk threw on a precedence slip and read nothing.)
local out = {}
local map = workspace.Map
local function fmt(v) return string.format("(%.2f, %.2f, %.2f)", v.X, v.Y, v.Z) end
for _, zone in { "Hub", "FairPaths", "FestivalField", "Ground" } do
	local z = map[zone]
	table.insert(out, "== " .. zone .. " children:")
	for _, c in z:GetChildren() do
		local info = ""
		if c:IsA("BasePart") then info = string.format(" pos %s size %s cc=%s", fmt(c.Position), fmt(c.Size), tostring(c.CanCollide)) end
		local n = ""
		if c:IsA("Model") or c:IsA("Folder") then n = " [" .. #c:GetChildren() .. "]" end
		table.insert(out, "   " .. c.Name .. " (" .. c.ClassName .. ")" .. info .. n)
	end
end
return table.concat(out, "\n")
