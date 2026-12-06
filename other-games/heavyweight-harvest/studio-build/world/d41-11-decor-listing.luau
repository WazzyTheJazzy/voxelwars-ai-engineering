assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-11-decor-listing.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY)
-- Hub.Decor, Hub.GrowerTrolleys (S1's TrolleyCard host: names only), FestivalField.Decor, .Entrance and .Border with positions, sizes and collision.
local out = {}
local map = workspace.Map
local function fmt(v) return string.format("(%.2f, %.2f, %.2f)", v.X, v.Y, v.Z) end
local function describe(c)
	local info = ""
	if c:IsA("BasePart") then info = string.format(" pos %s size %s cc=%s tr=%.1f", fmt(c.Position), fmt(c.Size), tostring(c.CanCollide), c.Transparency)
	elseif c:IsA("Model") then
		local cf, sz = c:GetBoundingBox()
		info = string.format(" bbox pos %s size %s", fmt(cf.Position), fmt(sz))
	end
	return c.Name .. " (" .. c.ClassName .. ")" .. info
end
table.insert(out, "== Hub.Decor")
for _, c in map.Hub.Decor:GetChildren() do table.insert(out, "   " .. describe(c)) end
table.insert(out, "== Hub.GrowerTrolleys")
for _, c in map.Hub.GrowerTrolleys:GetChildren() do
	table.insert(out, "   " .. describe(c))
	for _, d in c:GetDescendants() do
		if d:IsA("BasePart") then table.insert(out, "       " .. d.Name .. " (" .. d.ClassName .. ") " .. string.format("pos %s size %s cc=%s", fmt(d.Position), fmt(d.Size), tostring(d.CanCollide))) end
	end
end
table.insert(out, "== FestivalField.Decor")
for _, c in map.FestivalField.Decor:GetChildren() do table.insert(out, "   " .. describe(c)) end
table.insert(out, "== FestivalField.Entrance")
for _, c in map.FestivalField.Entrance:GetChildren() do table.insert(out, "   " .. describe(c)) end
table.insert(out, "== FestivalField.Border")
for _, c in map.FestivalField.Border:GetChildren() do table.insert(out, "   " .. describe(c)) end
return table.concat(out, "\n")
