assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-82-probe-signs-bales-site.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 113; Edit, READ ONLY apart from the dressing it switches, put back to "preopen" at the end; needs _G.D4Install and _G.D4B)
-- What the two jobs of this run stand on, before anything is built or moved:
--  1 the bed signs: the palette (B.C), each BedSign's colour, material, centre, size and facing, so the stakes can take a wood colour of the signs' own and stand under the board ends
--  2 Border.Bales (the hay bale pile by the entrance): where it stands now, and what is in its footprint and within 2 studs of it, in the pre-opening, open and Halloween dressings, once as it
--    stands (x 96..100) and once as it would stand 4 studs east (x 100..104, same z and y). Probes are never-collidable parts 0.1 stud inside the volume they test (a probe that merely touches a face
--    counts as a hit); every part reported is named with its CanCollide
local D = _G.D4Install
local B = _G.D4B
assert(D and B, "load d4-90-install and d4-10-lib first")
local map = workspace.Map
local ff = map.FestivalField
local out = {}
local function hex(c: Color3): string
	return "#" .. c:ToHex()
end
local pal = {}
for k, v in B.C do
	table.insert(pal, k .. " " .. (if typeof(v) == "Color3" then hex(v) else typeof(v)))
end
table.sort(pal)
table.insert(out, "1 palette B.C: " .. table.concat(pal, ", "))
for k = 1, 6 do
	local s = ff.PrizeBeds["Bed" .. k].BedSign :: any
	table.insert(out, string.format("   Bed%d.BedSign: %s %s %s UsePartColor %s, Color %s, centre (%.2f, %.2f, %.2f), size (%.1f, %.1f, %.1f), look (%.0f, %.0f, %.0f), x %.2f..%.2f, z %.2f..%.2f, cc %s cq %s ct %s", k, s.ClassName, s.Material.Name, if s:IsA("UnionOperation") then s.CollisionFidelity.Name else "-", tostring(if s:IsA("UnionOperation") then s.UsePartColor else "-"), hex(s.Color), s.Position.X, s.Position.Y, s.Position.Z, s.Size.X, s.Size.Y, s.Size.Z, s.CFrame.LookVector.X, s.CFrame.LookVector.Y, s.CFrame.LookVector.Z, s.Position.X - s.Size.X / 2, s.Position.X + s.Size.X / 2, s.Position.Z - s.Size.Z / 2, s.Position.Z + s.Size.Z / 2, tostring(s.CanCollide), tostring(s.CanQuery), tostring(s.CanTouch)))
end
local pb = ff.PrizeBeds
table.insert(out, string.format("   PrizeBeds: %s, D4 %s, children: %s", pb.ClassName, tostring(pb:GetAttribute("D4")), (function()
	local n = {}
	for _, c in pb:GetChildren() do
		table.insert(n, c.Name .. ":" .. c.ClassName)
	end
	return table.concat(n, ", ")
end)()))
local bed1 = pb.Bed1
local kids = {}
for _, c in bed1:GetChildren() do
	table.insert(kids, string.format("%s:%s", c.Name, c.ClassName))
end
table.insert(out, "   Bed1 holds: " .. table.concat(kids, ", "))

-- 2 the Bales site
local bales = ff.Border.Bales :: any
table.insert(out, string.format("2 Border.Bales: %s %s cc=%s cq=%s ct=%s, centre (%.3f, %.3f, %.3f), size (%.2f, %.2f, %.2f), look (%.3f, %.3f, %.3f), tags %s, ShowWhen %s, D4From %s, D4P_CanCollide %s", bales.ClassName, bales.CollisionFidelity.Name, tostring(bales.CanCollide), tostring(bales.CanQuery), tostring(bales.CanTouch), bales.Position.X, bales.Position.Y, bales.Position.Z, bales.Size.X, bales.Size.Y, bales.Size.Z, bales.CFrame.LookVector.X, bales.CFrame.LookVector.Y, bales.CFrame.LookVector.Z, table.concat(game:GetService("CollectionService"):GetTags(bales), ","), tostring(bales:GetAttribute("ShowWhen")), tostring(bales:GetAttribute("D4From")), tostring(bales:GetAttribute("D4P_CanCollide"))))
local op = OverlapParams.new()
local probe = Instance.new("Part")
probe.Name = "D4SiteProbe"
probe.Anchored = true
probe.CanCollide = false
probe.CanQuery = false
probe.Transparency = 1
probe.Parent = workspace
local function partsIn(x0: number, y0: number, z0: number, x1: number, y1: number, z1: number): { string }
	probe.Size = Vector3.new(x1 - x0, y1 - y0, z1 - z0)
	probe.CFrame = CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	local names = {}
	for _, p in workspace:GetPartsInPart(probe, op) do
		if p ~= probe and p ~= bales and p:IsDescendantOf(map) then
			table.insert(names, string.format("%s (cc %s)", (p:GetFullName():gsub("^Workspace%.Map%.", "")), tostring(p.CanCollide)))
		end
	end
	table.sort(names)
	return names
end
local ok, err = pcall(function()
	for _, state in { "preopen", "open", "halloween" } do
		D.dress(state)
		for _, site in { { "now (x 96..100)", 96 }, { "after the move (x 100..104)", 100 } } do
			local x0 = site[2] :: number
			local inside = partsIn(x0 + 0.1, 0.05, -72.6, x0 + 3.9, 6, -63.4)
			local near = partsIn(x0 - 2, 0.05, -74.7, x0 + 6, 6, -61.3)
			table.insert(out, string.format("   %s dressing, footprint %s: inside it %d %s; within 2 studs (x %.0f..%.0f, z -74.7..-61.3) %d %s", state, site[1], #inside, table.concat(inside, " | "), x0 - 2, x0 + 6, #near, table.concat(near, " | ")))
		end
	end
end)
probe:Destroy()
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
table.insert(out, D.dress("preopen"):split("\n")[1] .. "; probe removed: " .. tostring(workspace:FindFirstChild("D4SiteProbe") == nil))
return table.concat(out, "\n")
