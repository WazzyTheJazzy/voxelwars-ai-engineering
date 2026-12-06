assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 4, world-builder run 5, chunk 12 (READ ONLY, already run): booth-relative world AABB (x relative to Booth4's cx = -12) of every gear template part at Booth4's
-- Anchor_<id> attachments, of the five venue backdrop templates pivoted at (cx, 4, -42), of Booth4's DJDeck / NamePlate / GlowStrip, and of the Arena parts near the pit
-- (Barricade segments sit at z -17..-16, y 0..3; StageDeck is x +-100, y 0..4, z -48..-18; HeadlineScreen z -48..-47). Clones are made under ServerStorage and destroyed in the same loop.
-- Results are the tables quoted in the report (gear z ranges, backdrop fronts: garage -41.85, club -40.45, festival -41.45, stadium -41.04, space -40.45).
local SS = game:GetService("ServerStorage")
local CX = -12
local b = workspace.Map.Booths.Booth4
local out = {}
local function aabb(p)
	local cf, s = p.CFrame, p.Size / 2
	local lo, hi = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
	for sx = -1, 1, 2 do for sy = -1, 1, 2 do for sz = -1, 1, 2 do
		local w = cf:PointToWorldSpace(Vector3.new(sx * s.X, sy * s.Y, sz * s.Z))
		lo = Vector3.new(math.min(lo.X, w.X), math.min(lo.Y, w.Y), math.min(lo.Z, w.Z))
		hi = Vector3.new(math.max(hi.X, w.X), math.max(hi.Y, w.Y), math.max(hi.Z, w.Z))
	end end end
	return lo, hi
end
local function fmt(lo, hi) return string.format("x[%.2f,%.2f] y[%.2f,%.2f] z[%.2f,%.2f]", lo.X - CX, hi.X - CX, lo.Y, hi.Y, lo.Z, hi.Z) end
for _, tmpl in ipairs(SS.Templates.Gear:GetChildren()) do
	local g = tmpl:Clone()
	g:PivotTo(b.AnchorRoot:FindFirstChild("Anchor_" .. tmpl.Name).WorldCFrame)
	g.Parent = SS
	table.insert(out, "GEAR " .. tmpl.Name)
	for _, p in ipairs(g:GetDescendants()) do
		if p:IsA("BasePart") then local lo, hi = aabb(p); table.insert(out, string.format("   %s T=%.1f %s", p.Name, p.Transparency, fmt(lo, hi))) end
	end
	g:Destroy()
end
for _, v in ipairs(SS.Templates.Venues:GetChildren()) do
	local g = v:Clone()
	g:PivotTo(CFrame.new(CX, 4, -42))
	g.Parent = SS
	table.insert(out, "VENUE " .. v.Name)
	for _, p in ipairs(g:GetDescendants()) do
		if p:IsA("BasePart") then local lo, hi = aabb(p); table.insert(out, string.format("   %s T=%.1f %s", p.Name, p.Transparency, fmt(lo, hi))) end
	end
	g:Destroy()
end
return table.concat(out, "\n")
